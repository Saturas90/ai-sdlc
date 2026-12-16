#Requires -Version 7
<#
testquote.ps1 – Testquote (Testzeilen je Codezeile) für die Test-Ökonomie im ai-sdlc-Workflow.

Zweck: Zählt in Quelltextdateien die nicht-leeren Zeilen ohne reine Zeilenkommentare, getrennt nach Tests und
Produktivcode, und bildet daraus die Testquote = Testzeilen / Codezeilen. Änderungen zählen netto
(hinzugefügte minus entfernte Zeilen). Regeln: ~/.claude/ai-sdlc/konventionen.md › Test-Ökonomie (Claude Code)
bzw. ~/.codex/AGENTS.md „Test-Ökonomie“ (Codex).

Aufruf:
  pwsh -NoProfile -File testquote.ps1 [-Key K [-NurCommits]] [-Basis rev] [-Bestand] [-Verlauf [-Seit datum]]
                                      [-Detail] [-Repo pfad] [-Konfig datei] [dateien…]

Messungen:
  Einheit   uncommittete Änderungen (Index, Arbeitskopie, neue unversionierte Dateien) gegen HEAD bzw. -Basis;
            mit Dateiliste nur diese Pfade (relativ zur Repo-Wurzel). Entfällt mit -NurCommits (Abschluss im
            geteilten Hauptcheckout: fremde uncommittete Arbeit zählt dann nicht mit).
  Issue     mit -Key K: alle Commits bis HEAD bzw. -Basis ohne Merges, deren Betreff mit K beginnt (danach
            weder Buchstabe noch Ziffer: "IS-042: …", "ISSUE-0170 S44: …"), plus die Einheit.
  Bestand   mit -Bestand: alle versionierten Dateien im Arbeitsbaum.
  Verlauf   mit -Verlauf: Quote je Key am Betreffanfang (BUCHSTABEN-ZIFFERN), Issue mit dem ältesten Commit
            zuerst; -Seit begrenzt auf Commits ab diesem Datum (z. B. 2026-11-16).
  -Detail   je Messung die größten Posten (Dateien, beim Bestand Verzeichnisse).

Urteil: UEBER, wenn die Einheit netto mindestens mindestTestzeilen Testzeilen hinzufügt, ihre Quote über der
Schwelle liegt (Code netto ≤ 0 gilt als unendlich) und – mit -Key – auch die Quote des Issues samt Einheit.
Ohne uncommittete Änderungen gilt dasselbe für das Issue allein. Sonst OK bzw. KLEIN (unter dem
Mindestumfang); LEER, wenn es nichts zu urteilen gibt.

Projektwerte (optional, .ai-sdlc/testquote.json in der Repo-Wurzel; jeder Schlüssel ersetzt den Standard):
  schwelle (2.5), mindestTestzeilen (30), endungen (Quelltext-Endungen), tests (Muster für Testdateien),
  code (nur passende Nicht-Test-Dateien zählen als Code; Standard: alle), ausschluss (zählt nie).
  Muster wie in .gitignore: ohne '/' (außer am Ende) in jeder Tiefe, führendes '/' ab der Wurzel, '*' und '?'
  innerhalb eines Pfadteils, '**' über Verzeichnisse, abschließendes '/' für alles darunter. Muster mit
  Großbuchstaben unterscheiden Groß-/Kleinschreibung, alle anderen nicht. -Konfig liest die Projektwerte aus
  einer anderen Datei (zum Ausprobieren, ohne das Projekt zu ändern).

Die letzte Ausgabezeile lautet TESTQUOTE: <OK|UEBER|KLEIN|LEER|FEHLER> <details>.
Exitcodes: 0 gemessen (auch UEBER) · 1 FEHLER
#>
[CmdletBinding(PositionalBinding = $false)]
param(
    [string]$Key,
    [string]$Basis,
    [switch]$NurCommits,
    [switch]$Bestand,
    [switch]$Verlauf,
    [string]$Seit,
    [switch]$Detail,
    [string]$Repo,
    [string]$Konfig,
    [switch]$Hilfe,
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Dateien
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

class TqExit : System.Exception {
    [int]$Code
    [string]$Status
    TqExit([int]$code, [string]$status, [string]$details) : base($details) {
        $this.Code = $code
        $this.Status = $status
    }
}

$script:Utf8 = [System.Text.UTF8Encoding]::new($false)
$script:De = [System.Globalization.CultureInfo]::GetCultureInfo('de-DE')
$script:KeyMuster = '^[A-Za-z]+-[0-9]+$'
$script:KonfigRel = '.ai-sdlc/testquote.json'
$script:Marke = 'TQCOMMIT'
$script:OhneKey = '(ohne Key)'
$script:Wurzel = $null

$script:Standard = [ordered]@{
    schwelle          = 2.5
    mindestTestzeilen = 30
    endungen          = @(
        '.py', '.pyi', '.js', '.jsx', '.mjs', '.cjs', '.ts', '.tsx', '.mts', '.cts', '.vue', '.svelte',
        '.java', '.kt', '.kts', '.scala', '.groovy', '.cs', '.fs', '.vb', '.go', '.rs', '.c', '.h', '.cc',
        '.cpp', '.cxx', '.hpp', '.hh', '.m', '.mm', '.swift', '.rb', '.php', '.pl', '.pm', '.lua', '.r',
        '.dart', '.ex', '.exs', '.erl', '.hs', '.clj', '.sql', '.sh', '.bash', '.zsh', '.ps1', '.psm1')
    tests             = @(
        'test/', 'tests/', '__tests__/', 'spec/', 'specs/',
        '*.Tests/', '*.Test/', '*.UnitTests/', '*.IntegrationTests/',
        'test_*.py', '*_test.py', 'conftest.py', '*_test.go', '*.test.*', '*.spec.*',
        '*Test.java', '*Tests.java', '*Test.kt', '*Tests.kt', '*Test.cs', '*Tests.cs',
        '*_spec.rb', '*_test.rb', '*.Tests.ps1')
    code              = @()
    ausschluss        = @('node_modules/', 'vendor/', 'third_party/', 'dist/')
}

# Zeilenkommentar-Zeichen je Endung; Blockkommentare und Docstrings zählen als Code
$script:KommentarArt = @{}
foreach ($e in '.py', '.pyi', '.rb', '.sh', '.bash', '.zsh', '.ps1', '.psm1', '.pl', '.pm', '.r', '.ex', '.exs') {
    $script:KommentarArt[$e] = 'hash'
}
foreach ($e in '.js', '.jsx', '.mjs', '.cjs', '.ts', '.tsx', '.mts', '.cts', '.vue', '.svelte', '.java', '.kt',
    '.kts', '.scala', '.groovy', '.cs', '.fs', '.go', '.rs', '.c', '.h', '.cc', '.cpp', '.cxx', '.hpp', '.hh',
    '.m', '.mm', '.swift', '.php', '.dart') {
    $script:KommentarArt[$e] = 'slash'
}
foreach ($e in '.sql', '.lua', '.hs') { $script:KommentarArt[$e] = 'dash' }

# Eine zählende Zeile: erstes Nicht-Leerzeichen ist kein Zeilenkommentar
$opt = [System.Text.RegularExpressions.RegexOptions]'Multiline, Compiled, CultureInvariant'
$script:ZeilenRegex = @{
    ''      = [regex]::new('^(?>[ \t]*)\S', $opt)
    'hash'  = [regex]::new('^(?>[ \t]*)(?!#)\S', $opt)
    'slash' = [regex]::new('^(?>[ \t]*)(?!//|/\*|\*(?:[ \t\r]|/|$))\S', $opt)
    'dash'  = [regex]::new('^(?>[ \t]*)(?!--)\S', $opt)
}

# ---------------------------------------------------------------- Grundfunktionen

function Stop-Tq([int]$Code, [string]$Status, [string]$Details) {
    throw [TqExit]::new($Code, $Status, $Details)
}

function Write-Zeile([string]$Zeile = '') {
    # direkt auf stdout, damit keine Stream-Einstellung die Ausgabe unterdrückt
    [Console]::Out.WriteLine($Zeile.TrimEnd())
}

function New-GitProzess([string]$Dir, [string[]]$GitArgs) {
    $psi = [System.Diagnostics.ProcessStartInfo]::new()
    $psi.FileName = 'git'
    $psi.UseShellExecute = $false
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = $script:Utf8
    $psi.StandardErrorEncoding = $script:Utf8
    foreach ($a in @('-C', $Dir, '-c', 'core.quotepath=false', '-c', 'core.longpaths=true')) { $psi.ArgumentList.Add($a) }
    foreach ($a in $GitArgs) { $psi.ArgumentList.Add($a) }
    $u = $psi.Environment
    $u['LC_ALL'] = 'C'
    $u['GIT_TERMINAL_PROMPT'] = '0'
    $u['GIT_LITERAL_PATHSPECS'] = '1'
    $u['GIT_OPTIONAL_LOCKS'] = '0'
    foreach ($n in @('GIT_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE', 'GIT_COMMON_DIR', 'GIT_PREFIX',
            'GIT_OBJECT_DIRECTORY', 'GIT_NAMESPACE', 'GIT_EXTERNAL_DIFF', 'GIT_DIFF_OPTS')) {
        [void]$u.Remove($n)
    }
    try {
        $p = [System.Diagnostics.Process]::Start($psi)
    } catch {
        Stop-Tq 1 'FEHLER' "git nicht startbar: $($_.Exception.Message)"
    }
    $p.StandardInput.Close()
    return $p
}

function Invoke-Git([string]$Dir, [string[]]$GitArgs) {
    $p = New-GitProzess $Dir $GitArgs
    try {
        $ausTask = $p.StandardOutput.ReadToEndAsync()
        $errTask = $p.StandardError.ReadToEndAsync()
        $p.WaitForExit()
        $aus = $ausTask.GetAwaiter().GetResult()
        $err = $errTask.GetAwaiter().GetResult()
        $code = $p.ExitCode
    } finally {
        $p.Dispose()
    }
    $zeilen = @($aus -split "`n" | ForEach-Object { $_.TrimEnd("`r") } | Where-Object { $_ -ne '' })
    return [pscustomobject]@{ Code = $code; Out = $aus; Err = $err.Trim(); Lines = $zeilen }
}

function Invoke-GitOk([string[]]$GitArgs) {
    $r = Invoke-Git $script:Wurzel $GitArgs
    if ($r.Code -ne 0) {
        Stop-Tq 1 'FEHLER' ("git {0} fehlgeschlagen: {1}" -f $GitArgs[0], ($r.Err -split "`n" | Select-Object -First 1))
    }
    return $r
}

# ---------------------------------------------------------------- Konfiguration und Einordnung

function ConvertTo-MusterRegex([string]$Muster) {
    $m = $Muster.Trim().Replace('\', '/')
    $verankert = $m.StartsWith('/')
    $m = $m.TrimStart('/')
    $verzeichnis = $m.EndsWith('/')
    $m = $m.TrimEnd('/')
    if (-not $m) { Stop-Tq 1 'FEHLER' "leeres Muster '$Muster' in der Konfiguration" }
    $ueberall = (-not $verankert) -and (-not $m.Contains('/'))
    $sb = [System.Text.StringBuilder]::new()
    for ($i = 0; $i -lt $m.Length; $i++) {
        $c = $m[$i]
        if ($c -eq [char]'*') {
            if ($i + 1 -lt $m.Length -and $m[$i + 1] -eq [char]'*') {
                if ($i + 2 -lt $m.Length -and $m[$i + 2] -eq [char]'/') { [void]$sb.Append('(?:[^/]*/)*'); $i += 2 }
                else { [void]$sb.Append('.*'); $i += 1 }
            } else {
                [void]$sb.Append('[^/]*')
            }
        } elseif ($c -eq [char]'?') {
            [void]$sb.Append('[^/]')
        } else {
            [void]$sb.Append([regex]::Escape([string]$c))
        }
    }
    $vorn = if ($ueberall) { '^(?:[^/]*/)*' } else { '^' }
    $hinten = if ($verzeichnis) { '/' } else { '(?:/|$)' }
    $optionen = if ($Muster -cmatch '[A-Z]') { 'CultureInvariant' } else { 'IgnoreCase, CultureInvariant' }
    return [regex]::new($vorn + $sb.ToString() + $hinten, [System.Text.RegularExpressions.RegexOptions]$optionen)
}

function Get-Liste($Wert, [string]$Name) {
    if ($Wert -is [string] -or $Wert -isnot [System.Collections.IEnumerable]) {
        Stop-Tq 1 'FEHLER' "$($script:KonfigRel): '$Name' muss eine Liste von Zeichenketten sein"
    }
    $liste = @()
    foreach ($w in $Wert) {
        if ($w -isnot [string] -or -not $w.Trim()) {
            Stop-Tq 1 'FEHLER' "$($script:KonfigRel): '$Name' enthält einen leeren oder ungültigen Eintrag"
        }
        $liste += $w.Trim()
    }
    return , $liste
}

function Read-Konfig {
    $werte = [ordered]@{}
    foreach ($k in $script:Standard.Keys) { $werte[$k] = $script:Standard[$k] }
    $script:KonfigQuelle = 'Standardwerte'
    $pfad = Join-Path $script:Wurzel $script:KonfigRel
    if ($Konfig) {
        $pfad = [IO.Path]::GetFullPath($Konfig, (Get-Location).ProviderPath)
        if (-not [IO.File]::Exists($pfad)) { Stop-Tq 1 'FEHLER' "Konfigurationsdatei fehlt: $pfad" }
        $script:KonfigRel = $pfad
    }
    if ([IO.File]::Exists($pfad)) {
        try {
            $json = [IO.File]::ReadAllText($pfad, $script:Utf8) | ConvertFrom-Json -AsHashtable
        } catch {
            Stop-Tq 1 'FEHLER' "$($script:KonfigRel) ist kein gültiges JSON: $($_.Exception.Message)"
        }
        if ($json -isnot [System.Collections.IDictionary]) {
            Stop-Tq 1 'FEHLER' "$($script:KonfigRel) muss ein JSON-Objekt sein"
        }
        foreach ($k in $json.Keys) {
            if (-not $script:Standard.Contains($k)) {
                Stop-Tq 1 'FEHLER' "$($script:KonfigRel): unbekannter Schlüssel '$k' (erlaubt: $($script:Standard.Keys -join ', '))"
            }
        }
        if ($json.Contains('schwelle')) {
            $s = $json['schwelle']
            if (($s -isnot [double] -and $s -isnot [long] -and $s -isnot [int]) -or $s -le 0) {
                Stop-Tq 1 'FEHLER' "$($script:KonfigRel): 'schwelle' muss eine Zahl größer 0 sein"
            }
            $werte['schwelle'] = [double]$s
        }
        if ($json.Contains('mindestTestzeilen')) {
            $m = $json['mindestTestzeilen']
            if (($m -isnot [long] -and $m -isnot [int]) -or $m -lt 0) {
                Stop-Tq 1 'FEHLER' "$($script:KonfigRel): 'mindestTestzeilen' muss eine ganze Zahl ab 0 sein"
            }
            $werte['mindestTestzeilen'] = [int]$m
        }
        foreach ($k in 'endungen', 'tests', 'code', 'ausschluss') {
            if ($json.Contains($k)) { $werte[$k] = Get-Liste $json[$k] $k }
        }
        foreach ($e in $werte['endungen']) {
            if (-not $e.StartsWith('.')) { Stop-Tq 1 'FEHLER' "$($script:KonfigRel): Endung '$e' muss mit '.' beginnen" }
        }
        $script:KonfigQuelle = $script:KonfigRel
    }
    $script:Schwelle = [double]$werte['schwelle']
    $script:Mindest = [int]$werte['mindestTestzeilen']
    $script:Endungen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($e in $werte['endungen']) { [void]$script:Endungen.Add($e) }
    $script:TestMuster = @($werte['tests'] | ForEach-Object { ConvertTo-MusterRegex $_ })
    $script:CodeMuster = @($werte['code'] | ForEach-Object { ConvertTo-MusterRegex $_ })
    $script:AusMuster = @($werte['ausschluss'] | ForEach-Object { ConvertTo-MusterRegex $_ })
    $script:ArtCache = [System.Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
}

function Test-Muster([string]$Pfad, $Liste) {
    foreach ($r in $Liste) { if ($r.IsMatch($Pfad)) { return $true } }
    return $false
}

function Get-Art([string]$Pfad) {
    # 'test', 'code' oder '' (zählt nicht)
    $art = $null
    if ($script:ArtCache.TryGetValue($Pfad, [ref]$art)) { return $art }
    $art = ''
    if ($script:Endungen.Contains([IO.Path]::GetExtension($Pfad)) -and -not (Test-Muster $Pfad $script:AusMuster)) {
        if (Test-Muster $Pfad $script:TestMuster) { $art = 'test' }
        elseif ($script:CodeMuster.Count -eq 0 -or (Test-Muster $Pfad $script:CodeMuster)) { $art = 'code' }
    }
    $script:ArtCache[$Pfad] = $art
    return $art
}

function Get-ZeilenRegex([string]$Pfad) {
    $k = $script:KommentarArt[[IO.Path]::GetExtension($Pfad).ToLowerInvariant()]
    if (-not $k) { $k = '' }
    return $script:ZeilenRegex[$k]
}

function Read-Quelltext([string]$Rel) {
    $voll = Join-Path $script:Wurzel $Rel
    if (-not [IO.File]::Exists($voll)) { return $null }
    $bytes = [IO.File]::ReadAllBytes($voll)
    if ([Array]::IndexOf($bytes, [byte]0, 0, [Math]::Min($bytes.Length, 8000)) -ge 0) { return $null }
    return $script:Utf8.GetString($bytes)
}

# ---------------------------------------------------------------- Zählen

function New-Summe {
    return [pscustomobject]@{
        TestPlus = 0; TestMinus = 0; CodePlus = 0; CodeMinus = 0; Commits = 0
        Dateien = [System.Collections.Generic.Dictionary[string, int[]]]::new([StringComparer]::Ordinal)
    }
}

function Get-Topf($Summen, [string]$K) {
    if (-not $Summen.Contains($K)) { $Summen[$K] = New-Summe }
    return $Summen[$K]
}

function Add-Datei($Summe, [string]$Pfad, [string]$Art, [int]$Plus, [int]$Minus) {
    if ($Plus -eq 0 -and $Minus -eq 0) { return }
    if ($Art -eq 'test') { $Summe.TestPlus += $Plus; $Summe.TestMinus += $Minus }
    else { $Summe.CodePlus += $Plus; $Summe.CodeMinus += $Minus }
    $e = $null
    if (-not $Summe.Dateien.TryGetValue($Pfad, [ref]$e)) {
        $e = [int[]]::new(2)
        $Summe.Dateien[$Pfad] = $e
    }
    $e[0] += $Plus
    $e[1] += $Minus
}

function Get-DiffPfad([string]$Kopf, [string]$Praefix) {
    # Pfad aus einer Zeile '--- a/…' bzw. '+++ b/…'; /dev/null → $null; C-Quoting von git auflösen. Bei
    # Pfaden mit Leerzeichen hängt git einen Tabulator an.
    $p = $Kopf.TrimEnd("`r").TrimEnd("`t")
    if ($p -eq '/dev/null') { return $null }
    if ($p.StartsWith('"') -and $p.EndsWith('"') -and $p.Length -ge 2) {
        $inner = $p.Substring(1, $p.Length - 2)
        $bytes = [System.Collections.Generic.List[byte]]::new()
        for ($i = 0; $i -lt $inner.Length; $i++) {
            $c = $inner[$i]
            if ($c -eq [char]'\' -and $i + 1 -lt $inner.Length) {
                $n = $inner[$i + 1]
                if ($n -ge [char]'0' -and $n -le [char]'7' -and $i + 3 -lt $inner.Length) {
                    $bytes.Add([Convert]::ToByte($inner.Substring($i + 1, 3), 8)); $i += 3; continue
                }
                $ersatz = switch ($n) { 'n' { "`n" } 't' { "`t" } 'r' { "`r" } default { [string]$n } }
                $bytes.AddRange($script:Utf8.GetBytes($ersatz)); $i += 1; continue
            }
            $bytes.AddRange($script:Utf8.GetBytes([string]$c))
        }
        $p = $script:Utf8.GetString($bytes.ToArray())
    }
    if ($p.StartsWith($Praefix)) { $p = $p.Substring($Praefix.Length) }
    return $p
}

function Read-GitDiff([string[]]$GitArgs, $Summen, [string]$FesterKey, [string]$NurKey) {
    # Liest eine Diff- bzw. Log-Ausgabe zeilenweise. FesterKey: alles in diesen Topf (Einheit). Sonst trennt
    # die Marke TQCOMMIT<TAB>sha<TAB>Betreff die Commits: nur Betreffs mit "NurKey:" bzw. (Verlauf) je Key.
    $p = New-GitProzess $script:Wurzel $GitArgs
    $errTask = $p.StandardError.ReadToEndAsync()
    try {
        $leser = $p.StandardOutput
        $topf = $null
        if ($FesterKey) { $topf = Get-Topf $Summen $FesterKey }
        $pfadAlt = $null; $pfad = $null; $art = ''; $rx = $null; $imHunk = $false; $plus = 0; $minus = 0
        $markeTab = $script:Marke + "`t"
        $abschliessen = {
            if ($null -ne $topf -and $art -and ($plus -ne 0 -or $minus -ne 0)) { Add-Datei $topf $pfad $art $plus $minus }
            $plus = 0; $minus = 0
        }
        while ($null -ne ($z = $leser.ReadLine())) {
            if ($z.Length -eq 0) { continue }
            $c = $z[0]
            if ($imHunk -and ($c -eq [char]'+' -or $c -eq [char]'-')) {
                if ($art -and $null -ne $topf -and $rx.IsMatch($z.Substring(1))) {
                    if ($c -eq [char]'+') { $plus++ } else { $minus++ }
                }
                continue
            }
            if ($z.StartsWith('diff --git ')) {
                . $abschliessen
                $imHunk = $false; $art = ''; $pfadAlt = $null; $pfad = $null
                continue
            }
            if ($z.StartsWith($markeTab)) {
                . $abschliessen
                $imHunk = $false; $art = ''
                $teile = $z.Split("`t", 3)
                $betreff = if ($teile.Count -ge 3) { $teile[2] } else { '' }
                if ($NurKey) {
                    $passt = $betreff.StartsWith($NurKey, [StringComparison]::Ordinal) -and
                        ($betreff.Length -eq $NurKey.Length -or -not [char]::IsLetterOrDigit($betreff[$NurKey.Length]))
                    $topf = if ($passt) { Get-Topf $Summen $NurKey } else { $null }
                } elseif (-not $FesterKey) {
                    $mt = [regex]::Match($betreff, '^([A-Za-z]+-[0-9]+)(?![0-9A-Za-z])')
                    $topf = Get-Topf $Summen $(if ($mt.Success) { $mt.Groups[1].Value } else { $script:OhneKey })
                }
                if ($null -ne $topf) { $topf.Commits++ }
                continue
            }
            if ($imHunk) { continue }
            if ($z.StartsWith('--- ')) { $pfadAlt = Get-DiffPfad $z.Substring(4) 'a/'; continue }
            if ($z.StartsWith('+++ ')) {
                $pfadNeu = Get-DiffPfad $z.Substring(4) 'b/'
                $pfad = if ($pfadNeu) { $pfadNeu } else { $pfadAlt }
                $art = if ($pfad) { Get-Art $pfad } else { '' }
                $rx = if ($art) { Get-ZeilenRegex $pfad } else { $null }
                continue
            }
            if ($z.StartsWith('@@')) { $imHunk = $true; continue }
        }
        . $abschliessen
        $p.WaitForExit()
        $err = $errTask.GetAwaiter().GetResult().Trim()
        if ($p.ExitCode -ne 0) {
            Stop-Tq 1 'FEHLER' ("git {0} fehlgeschlagen: {1}" -f $GitArgs[0], ($err -split "`n" | Select-Object -First 1))
        }
    } finally {
        if (-not $p.HasExited) { try { $p.Kill() } catch { } }
        $p.Dispose()
    }
}

function Get-GitDateien([string[]]$GitArgs) {
    $r = Invoke-GitOk $GitArgs
    return @($r.Out.Split([char]0) | Where-Object { $_ })
}

function Add-GanzeDateien($Summe, [string[]]$Pfade) {
    foreach ($rel in $Pfade) {
        $art = Get-Art $rel
        if (-not $art) { continue }
        $text = Read-Quelltext $rel
        if ($null -eq $text) { continue }
        Add-Datei $Summe $rel $art ((Get-ZeilenRegex $rel).Matches($text).Count) 0
    }
}

# ---------------------------------------------------------------- Ausgabe

function Get-QuoteWert([int]$T, [int]$C) {
    if ($C -gt 0) { return [double]$T / $C }
    if ($T -gt 0) { return [double]::PositiveInfinity }
    return 0.0
}

function Format-Quote([int]$T, [int]$C) {
    if ($C -gt 0) { return ([double]$T / $C).ToString('0.00', $script:De) }
    if ($T -gt 0) { return '∞' }
    return '–'
}

function Format-Zahl([int]$N) { return $N.ToString('+0;-0;0', $script:De) }

function Get-Netto($S) {
    return [pscustomobject]@{ Test = $S.TestPlus - $S.TestMinus; Code = $S.CodePlus - $S.CodeMinus }
}

function Format-Summe($S) {
    $n = Get-Netto $S
    return ('Tests +{0}/-{1} = {2} · Code +{3}/-{4} = {5} · Quote {6}' -f $S.TestPlus, $S.TestMinus,
        (Format-Zahl $n.Test), $S.CodePlus, $S.CodeMinus, (Format-Zahl $n.Code), (Format-Quote $n.Test $n.Code))
}

function Write-Posten($S, [int]$Anzahl = 15) {
    $posten = @($S.Dateien.GetEnumerator() | Sort-Object { - [Math]::Abs($_.Value[0] - $_.Value[1]) }, Key |
        Select-Object -First $Anzahl)
    foreach ($p in $posten) {
        Write-Zeile ('    {0,-5} {1,7}  {2}' -f (Get-Art $p.Key), (Format-Zahl ($p.Value[0] - $p.Value[1])), $p.Key)
    }
}

function Write-Hilfe {
    Write-Zeile 'testquote.ps1 – Testquote (Testzeilen je Codezeile) für die Test-Ökonomie (ai-sdlc)'
    Write-Zeile 'Aufruf: pwsh -NoProfile -File testquote.ps1 [-Key K] [-Basis rev] [-Bestand] [-Verlauf [-Seit datum]] [-Detail] [-Repo pfad] [-Konfig datei] [dateien…]'
    Write-Zeile '  ohne Schalter  Einheit: uncommittete Änderungen gegen HEAD (bzw. -Basis), mit Dateiliste nur diese'
    Write-Zeile '  -Key K         zusätzlich das Issue: Commits, deren Betreff mit K beginnt, plus Einheit'
    Write-Zeile '  -NurCommits    mit -Key: nur die Commits, ohne uncommittete Änderungen (Abschluss)'
    Write-Zeile '  -Bestand       zusätzlich alle versionierten Dateien'
    Write-Zeile '  -Verlauf       Quote je Key aus den Commit-Betreffs, -Seit ab Datum'
    Write-Zeile '  -Detail        größte Posten je Messung'
    Write-Zeile "Projektwerte: $($script:KonfigRel) (schwelle, mindestTestzeilen, endungen, tests, code, ausschluss)"
    Write-Zeile 'Schlusszeile: TESTQUOTE: <OK|UEBER|KLEIN|LEER|FEHLER> <details> · Exitcodes: 0 gemessen, 1 FEHLER'
}

# ---------------------------------------------------------------- Ablauf

function Invoke-Testquote {
    if ($Hilfe) {
        Write-Hilfe
        Stop-Tq 0 'OK' 'Hilfe'
    }
    $dateiListe = @()
    foreach ($d in @($Dateien | Where-Object { $_ })) {
        if ($d.StartsWith('-')) { Stop-Tq 1 'FEHLER' "unbekannter Parameter '$d'" }
        $n = $d.Replace('\', '/')
        while ($n.StartsWith('./')) { $n = $n.Substring(2) }
        $dateiListe += $n
    }
    if ($Key -and $Key -notmatch $script:KeyMuster) {
        Stop-Tq 1 'FEHLER' "ungültiger Key '$Key' (Muster BUCHSTABEN-ZIFFERN, z. B. IS-042)"
    }
    if ($Seit -and -not $Verlauf) { Stop-Tq 1 'FEHLER' '-Seit nur zusammen mit -Verlauf' }
    if ($NurCommits -and -not $Key) { Stop-Tq 1 'FEHLER' '-NurCommits nur zusammen mit -Key' }
    if ($NurCommits -and $dateiListe.Count -gt 0) { Stop-Tq 1 'FEHLER' '-NurCommits misst keine Dateiliste' }

    $start = if ($Repo) { $Repo } else { (Get-Location).ProviderPath }
    if (-not [IO.Directory]::Exists($start)) { Stop-Tq 1 'FEHLER' "Verzeichnis fehlt: $start" }
    $r = Invoke-Git $start @('rev-parse', '--show-toplevel')
    if ($r.Code -ne 0 -or $r.Lines.Count -eq 0) { Stop-Tq 1 'FEHLER' "kein Git-Arbeitsbaum: $start" }
    $script:Wurzel = $r.Lines[0]
    Read-Konfig

    # Basis der Einheit
    $basisName = if ($Basis) { $Basis } else { 'HEAD' }
    $r = Invoke-Git $script:Wurzel @('rev-parse', '--verify', '--quiet', "$basisName^{commit}")
    $hatCommit = $r.Code -eq 0 -and $r.Lines.Count -gt 0
    if ($hatCommit) {
        $basisSha = $r.Lines[0]
        $basisText = '{0} {1}' -f $basisName, $basisSha.Substring(0, 7)
    } elseif ($Basis) {
        Stop-Tq 1 'FEHLER' "Basis '$Basis' ist kein Commit"
    } else {
        $basisSha = (Invoke-GitOk @('hash-object', '-t', 'tree', '--stdin')).Lines[0]
        $basisText = 'leeren Stand'
    }

    $diffArgs = @('--no-color', '--no-ext-diff', '--no-textconv', '--no-renames', '-U0', '--src-prefix=a/', '--dst-prefix=b/')
    $pfadArgs = if ($dateiListe.Count -gt 0) { @('--') + $dateiListe } else { @() }

    # Einheit
    $einheit = New-Summe
    if (-not $NurCommits) {
        $summen = [ordered]@{}
        Read-GitDiff (@('diff') + $diffArgs + @($basisSha) + $pfadArgs) $summen 'Einheit' $null
        $einheit = $summen['Einheit']
        Add-GanzeDateien $einheit (Get-GitDateien (@('ls-files', '--others', '--exclude-standard', '-z') + $pfadArgs))
    }

    # Issue
    $issue = $null
    if ($Key) {
        $issueSummen = [ordered]@{}
        if ($hatCommit) {
            Read-GitDiff (@('log', '--no-merges', '--no-show-signature', '--reverse', '-p') + $diffArgs +
                @("--format=$($script:Marke)%x09%H%x09%s", "--grep=^$Key", $basisSha)) $issueSummen $null $Key
        }
        $issue = Get-Topf $issueSummen $Key
        $issue.TestPlus += $einheit.TestPlus; $issue.TestMinus += $einheit.TestMinus
        $issue.CodePlus += $einheit.CodePlus; $issue.CodeMinus += $einheit.CodeMinus
    }

    # Verlauf
    if ($Verlauf) {
        $verlaufSummen = [ordered]@{}
        if ($hatCommit) {
            $logArgs = @('log', '--no-merges', '--no-show-signature', '--reverse', '-p') + $diffArgs +
                @("--format=$($script:Marke)%x09%H%x09%s")
            if ($Seit) { $logArgs += "--since=$Seit" }
            Read-GitDiff ($logArgs + @($basisSha)) $verlaufSummen $null $null
        }
        $titel = if ($Seit) { "Verlauf (Commits ab $Seit bis $basisText, ältestes Issue zuerst; > über Schwelle):" }
                 else { "Verlauf (alle Commits bis $basisText, ältestes Issue zuerst; > über Schwelle):" }
        Write-Zeile $titel
        Write-Zeile ('  {0,-14} {1,7} {2,12} {3,12} {4,8}' -f 'Key', 'Commits', 'Tests netto', 'Code netto', 'Quote')
        $gesamt = New-Summe
        foreach ($k in $verlaufSummen.Keys) {
            $s = $verlaufSummen[$k]
            $n = Get-Netto $s
            $ueber = $k -ne $script:OhneKey -and $n.Test -ge $script:Mindest -and (Get-QuoteWert $n.Test $n.Code) -gt $script:Schwelle
            Write-Zeile ('  {0,-14} {1,7} {2,12} {3,12} {4,8} {5}' -f $k, $s.Commits, (Format-Zahl $n.Test),
                (Format-Zahl $n.Code), (Format-Quote $n.Test $n.Code), $(if ($ueber) { '>' } else { '' }))
            foreach ($f in 'TestPlus', 'TestMinus', 'CodePlus', 'CodeMinus', 'Commits') { $gesamt.$f += $s.$f }
        }
        $n = Get-Netto $gesamt
        Write-Zeile ('  {0,-14} {1,7} {2,12} {3,12} {4,8}' -f 'Summe', $gesamt.Commits, (Format-Zahl $n.Test),
            (Format-Zahl $n.Code), (Format-Quote $n.Test $n.Code))
    }

    # Bestand
    $bestandText = ''
    if ($Bestand) {
        $best = New-Summe
        $dateien = Get-GitDateien @('ls-files', '-z')
        Add-GanzeDateien $best $dateien
        $bestandText = '; Bestand {0} ({1}/{2})' -f (Format-Quote $best.TestPlus $best.CodePlus), $best.TestPlus, $best.CodePlus
        Write-Zeile ('Bestand (versionierte Dateien, {0} gezählt): Tests {1} · Code {2} · Quote {3}' -f $best.Dateien.Count,
            $best.TestPlus, $best.CodePlus, (Format-Quote $best.TestPlus $best.CodePlus))
        if ($Detail) {
            $gruppen = [System.Collections.Generic.Dictionary[string, int[]]]::new([StringComparer]::Ordinal)
            foreach ($e in $best.Dateien.GetEnumerator()) {
                $teile = $e.Key.Split('/')
                $g = if ($teile.Count -le 1) { '.' } elseif ($teile.Count -eq 2) { $teile[0] } else { $teile[0] + '/' + $teile[1] }
                $w = $null
                if (-not $gruppen.TryGetValue($g, [ref]$w)) { $w = [int[]]::new(2); $gruppen[$g] = $w }
                if ((Get-Art $e.Key) -eq 'test') { $w[0] += $e.Value[0] } else { $w[1] += $e.Value[0] }
            }
            Write-Zeile ('    {0,-44} {1,9} {2,9}' -f 'Verzeichnis', 'Tests', 'Code')
            foreach ($g in @($gruppen.GetEnumerator() | Sort-Object { - ($_.Value[0] + $_.Value[1]) }, Key | Select-Object -First 20)) {
                Write-Zeile ('    {0,-44} {1,9} {2,9}' -f $g.Key, $g.Value[0], $g.Value[1])
            }
        }
    }

    # Einheit und Issue ausgeben
    $pfadText = if ($dateiListe.Count -gt 0) { ", $($dateiListe.Count) Pfade" } else { '' }
    if (-not $NurCommits) {
        Write-Zeile ("Einheit (uncommittet gegen $basisText$pfadText): " + (Format-Summe $einheit))
        if ($Detail) { Write-Posten $einheit }
    }
    if ($Key) {
        $umfang = if ($NurCommits) { 'nur Commits' } else { 'Commits + Einheit' }
        Write-Zeile ("Issue $Key ($($issue.Commits) $umfang): " + (Format-Summe $issue))
        if ($Detail) { Write-Posten $issue }
    }
    $schwelleText = $script:Schwelle.ToString('0.0#', $script:De)
    Write-Zeile ("Schwelle $schwelleText · Mindestumfang $($script:Mindest) Testzeilen netto · Projektwerte: $($script:KonfigQuelle)")

    # Urteil
    $e = Get-Netto $einheit
    $eText = 'Einheit {0} ({1}/{2})' -f (Format-Quote $e.Test $e.Code), (Format-Zahl $e.Test), (Format-Zahl $e.Code)
    $iText = ''
    $iQuote = 0.0
    if ($Key) {
        $i = Get-Netto $issue
        $iQuote = Get-QuoteWert $i.Test $i.Code
        $iText = ', Issue {0} ({1}/{2})' -f (Format-Quote $i.Test $i.Code), (Format-Zahl $i.Test), (Format-Zahl $i.Code)
    }
    $sText = ", Schwelle $schwelleText"
    $einheitLeer = ($einheit.TestPlus + $einheit.TestMinus + $einheit.CodePlus + $einheit.CodeMinus) -eq 0
    if (-not $einheitLeer) {
        if ($e.Test -lt $script:Mindest) { Stop-Tq 0 'KLEIN' ($eText + $iText + $sText) }
        $ueber = (Get-QuoteWert $e.Test $e.Code) -gt $script:Schwelle -and (-not $Key -or $iQuote -gt $script:Schwelle)
        Stop-Tq 0 $(if ($ueber) { 'UEBER' } else { 'OK' }) ($eText + $iText + $sText)
    }
    if ($Key -and ($issue.TestPlus + $issue.TestMinus + $issue.CodePlus + $issue.CodeMinus) -gt 0) {
        $iText = $iText.Substring(2)
        if ($i.Test -lt $script:Mindest) { Stop-Tq 0 'KLEIN' ($iText + $sText) }
        Stop-Tq 0 $(if ($iQuote -gt $script:Schwelle) { 'UEBER' } else { 'OK' }) ($iText + $sText)
    }
    Stop-Tq 0 'LEER' ('keine Änderungen an Test- oder Codedateien' + $bestandText)
}

# ---------------------------------------------------------------- Einstieg

$script:ExitCode = 1
$alteKodierung = $null
try {
    $alteKodierung = [Console]::OutputEncoding
    [Console]::OutputEncoding = $script:Utf8
} catch {
    $alteKodierung = $null
}
try {
    Invoke-Testquote
    Stop-Tq 1 'FEHLER' 'ohne Ergebnis beendet'
} catch [TqExit] {
    $x = $_.Exception
    Write-Zeile ('TESTQUOTE: {0} {1}' -f $x.Status, (($x.Message -replace '\s*\r?\n\s*', ' ').Trim()))
    $script:ExitCode = $x.Code
} catch {
    $fehler = $_
    $meldung = ($fehler.Exception.Message -replace '\s*\r?\n\s*', ' ').Trim()
    if ($fehler.InvocationInfo -and $fehler.InvocationInfo.ScriptLineNumber) {
        Write-Zeile "Unerwarteter Fehler bei Zeile $($fehler.InvocationInfo.ScriptLineNumber): $($fehler.InvocationInfo.Line.Trim())"
    }
    Write-Zeile "TESTQUOTE: FEHLER unerwarteter Fehler: $meldung"
    $script:ExitCode = 1
} finally {
    [Console]::Out.Flush()
    if ($null -ne $alteKodierung) {
        try { [Console]::OutputEncoding = $alteKodierung } catch { }
    }
}
exit $script:ExitCode
