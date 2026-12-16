#Requires -Version 7
[CmdletBinding()]
param()

# Black-Box-Test für share/tools/testquote.ps1. Arbeitet nur in Wegwerf-Repos unter $env:TEMP (Pfad mit
# Leerzeichen) und prüft je Fall Exitcode und Schlusszeile „TESTQUOTE: <STATUS> …“, dazu einzelne Zählzeilen.

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$skript = Join-Path (Split-Path -Parent $PSScriptRoot) 'share\tools\testquote.ps1'
if (-not (Test-Path -LiteralPath $skript -PathType Leaf)) { throw "testquote.ps1 fehlt: $skript" }
$utf8 = [Text.UTF8Encoding]::new($false)

$tempPrefix = [IO.Path]::GetFullPath($env:TEMP).TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
$testPath = [IO.Path]::GetFullPath((Join-Path $env:TEMP ('testquote smoke ' + [guid]::NewGuid().ToString('N').Substring(0, 8))))
if (-not ($testPath.StartsWith($tempPrefix, [StringComparison]::OrdinalIgnoreCase) -and
        ([IO.Path]::GetFileName($testPath) -cmatch '^testquote smoke [0-9a-f]{8}$'))) {
    throw 'Unzulässiges Testziel'
}
$repo = Join-Path $testPath 'repo'
$fehler = [Collections.Generic.List[string]]::new()
$faelle = 0

function Invoke-Git([string]$Ort, [string[]]$A) {
    $aus = @(& git -C $Ort @A 2>&1)
    if ($LASTEXITCODE -ne 0) { throw "git $($A -join ' ') scheiterte: $($aus -join ' | ')" }
}

function Set-Datei([string]$Rel, [string]$Inhalt, [string]$Wurzel = $repo) {
    $voll = Join-Path $Wurzel $Rel
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $voll) | Out-Null
    [IO.File]::WriteAllText($voll, $Inhalt, $utf8)
}

function Get-Zeilen([int]$N, [string]$Praefix) {
    return ((1..$N | ForEach-Object { "$Praefix$_ = $_" }) -join "`n") + "`n"
}

function New-Commit([string]$Nachricht) {
    Invoke-Git $repo @('add', '-A')
    Invoke-Git $repo @('commit', '-q', '-m', $Nachricht)
}

function Reset-Repo {
    Invoke-Git $repo @('reset', '-q', '--hard')
    Invoke-Git $repo @('clean', '-q', '-fdx')
}

function Invoke-Tq([string[]]$A, [string]$Ort = $repo) {
    $aus = @(& pwsh -NoProfile -File $skript -Repo $Ort @A 2>&1 | ForEach-Object { "$_" })
    return [pscustomobject]@{ Code = $LASTEXITCODE; Zeilen = $aus; Schluss = $(if ($aus.Count) { $aus[-1] } else { '' }) }
}

function Test-Fall([string]$Name, [string[]]$A, [int]$Code, [string]$Muster, [string[]]$Zeilen = @(), [string]$Ort = $repo) {
    $script:faelle++
    $r = Invoke-Tq $A $Ort
    if ($r.Code -ne $Code -or $r.Schluss -notmatch $Muster) {
        $fehler.Add("${Name}: Exit $($r.Code), Schluss '$($r.Schluss)' – erwartet Exit $Code und /$Muster/")
    }
    foreach ($z in $Zeilen) {
        if (-not ($r.Zeilen | Where-Object { $_ -match $z })) { $fehler.Add("${Name}: keine Zeile passt zu /$z/") }
    }
}

$alteKodierung = [Console]::OutputEncoding
[Console]::OutputEncoding = $utf8
try {
    New-Item -ItemType Directory -Force -Path $repo | Out-Null
    Invoke-Git $repo @('init', '-q', '-b', 'main')
    Invoke-Git $repo @('config', 'user.name', 'Smoke')
    Invoke-Git $repo @('config', 'user.email', 'smoke@example.invalid')
    Invoke-Git $repo @('config', 'core.autocrlf', 'false')

    # Grundstand: Code 100 + 1 (js) + 1 (sql) + 20 (spikes) + 5 (CRLF) + 10 (Leerzeichen/Umlaut) = 137, Tests 50
    Set-Datei 'src/app.py' ((Get-Zeilen 100 'a') + "`n`n`n    # kommentar`n# k`n#!x`n  #y`n")
    Set-Datei 'tests/test_app.py' ((Get-Zeilen 50 't') + "`n`n")
    Set-Datei 'docs/readme.md' (Get-Zeilen 30 'd')
    Set-Datei 'src/x.js' "// k`n/* b`n * m`n */`nconst a = 1;`n`n"
    Set-Datei 'db/m.sql' "-- c`nselect 1;`n"
    Set-Datei 'spikes/s.py' (Get-Zeilen 20 's')
    Set-Datei 'src/crlf.py' (((1..5 | ForEach-Object { "c$_ = 1" }) -join "`r`n") + "`r`n`r`n")
    Set-Datei 'src/größe datei.py' (Get-Zeilen 10 'g')
    New-Commit 'IS-001: Grundstand'

    Test-Fall 'Hilfe' @('-Hilfe') 0 '^TESTQUOTE: OK Hilfe$'
    Test-Fall 'leer' @() 0 '^TESTQUOTE: LEER keine Änderungen'
    Test-Fall 'Bestand' @('-Bestand') 0 '^TESTQUOTE: LEER .*; Bestand 0,36 \(50/137\)$' @('^Bestand \(versionierte Dateien, 7 gezählt\): Tests 50 · Code 137 · Quote 0,36$')

    Set-Datei 'tests/test_klein.py' (Get-Zeilen 10 'k')
    Test-Fall 'klein' @() 0 '^TESTQUOTE: KLEIN Einheit ∞ \(\+10/0\), Schwelle 2,5$'
    Reset-Repo

    # Einheit über der Schwelle; Binärdatei und Doku zählen nicht
    Set-Datei 'tests/test_neu.py' (Get-Zeilen 40 'n')
    [IO.File]::WriteAllBytes((Join-Path $repo 'tests/bin.py'), [byte[]](0x61, 0x00, 0x0A, 0x62, 0x0A))
    Set-Datei 'tests/notiz.md' (Get-Zeilen 40 'm')
    [IO.File]::AppendAllText((Join-Path $repo 'src/app.py'), (Get-Zeilen 10 'z'), $utf8)
    Test-Fall 'ueber' @() 0 '^TESTQUOTE: UEBER Einheit 4,00 \(\+40/\+10\), Schwelle 2,5$' @('^Einheit \(uncommittet gegen HEAD [0-9a-f]{7}\): Tests \+40/-0 = \+40 · Code \+10/-0 = \+10 · Quote 4,00$')
    Test-Fall 'Dateiliste' @('tests/test_neu.py') 0 '^TESTQUOTE: UEBER Einheit ∞ \(\+40/0\)'
    Test-Fall 'Konfig extern' @('-Konfig', (Join-Path $testPath 'extern.json')) 1 '^TESTQUOTE: FEHLER Konfigurationsdatei fehlt'
    Set-Datei 'extern.json' '{ "schwelle": 10 }' $testPath
    Test-Fall 'Konfig extern ok' @('-Konfig', (Join-Path $testPath 'extern.json')) 0 '^TESTQUOTE: OK Einheit 4,00 \(\+40/\+10\), Schwelle 10,0$'
    Reset-Repo

    # Mindestumfang: 30 Testzeilen netto prüfen, 29 nicht
    Set-Datei 'tests/test_neu.py' (Get-Zeilen 30 'n')
    [IO.File]::AppendAllText((Join-Path $repo 'src/app.py'), (Get-Zeilen 10 'z'), $utf8)
    Test-Fall 'Mindest 30' @() 0 '^TESTQUOTE: UEBER Einheit 3,00 \(\+30/\+10\)'
    Set-Datei 'tests/test_neu.py' (Get-Zeilen 29 'n')
    Test-Fall 'Mindest 29' @() 0 '^TESTQUOTE: KLEIN Einheit 2,90 \(\+29/\+10\)'
    Reset-Repo

    # Issue IS-002: zwei Commits; IS-0020 und PROJEKT gehören nicht dazu
    Set-Datei 'src/mod.py' (Get-Zeilen 200 'm')
    Set-Datei 'tests/test_mod.py' (Get-Zeilen 100 'u')
    New-Commit 'IS-002 S1: Modul'
    Set-Datei 'tests/test_fremd.py' (Get-Zeilen 500 'f')
    New-Commit 'IS-0020: Fremd'
    Set-Datei 'docs/plan.md' (Get-Zeilen 10 'p')
    New-Commit 'PROJEKT: Doku'

    Set-Datei 'tests/test_neu.py' (Get-Zeilen 40 'n')
    [IO.File]::AppendAllText((Join-Path $repo 'src/mod.py'), (Get-Zeilen 10 'z'), $utf8)
    Test-Fall 'Issue gleicht aus' @('-Key', 'IS-002') 0 '^TESTQUOTE: OK Einheit 4,00 \(\+40/\+10\), Issue 0,67 \(\+140/\+210\), Schwelle 2,5$' @('^Issue IS-002 \(1 Commits \+ Einheit\): ')
    Reset-Repo

    Set-Datei 'tests/test_mod2.py' (Get-Zeilen 400 'v')
    New-Commit 'IS-002: Tests'
    Set-Datei 'tests/test_neu.py' (Get-Zeilen 40 'n')
    Test-Fall 'NurCommits an der Schwelle' @('-Key', 'IS-002', '-NurCommits') 0 '^TESTQUOTE: OK Issue 2,50 \(\+500/\+200\), Schwelle 2,5$' @('^Issue IS-002 \(2 nur Commits\): ')
    [IO.File]::AppendAllText((Join-Path $repo 'src/mod.py'), (Get-Zeilen 10 'z'), $utf8)
    Test-Fall 'Issue über der Schwelle' @('-Key', 'IS-002') 0 '^TESTQUOTE: UEBER Einheit 4,00 \(\+40/\+10\), Issue 2,57 \(\+540/\+210\), Schwelle 2,5$'
    Test-Fall 'NurCommits mit Dateiliste' @('-Key', 'IS-002', '-NurCommits', 'src/mod.py') 1 '^TESTQUOTE: FEHLER -NurCommits misst keine Dateiliste$'
    Reset-Repo

    # Netto: 20 Codezeilen weniger in app.py, x.js gelöscht (1 Zeile)
    Set-Datei 'src/app.py' (Get-Zeilen 80 'a')
    Remove-Item -LiteralPath (Join-Path $repo 'src/x.js')
    Test-Fall 'netto entfernt' @() 0 '^TESTQUOTE: KLEIN Einheit – \(0/-21\)' @('Code \+\d+/-\d+ = -21 · Quote –$')
    Reset-Repo

    # Pfad mit Leerzeichen und Umlaut, CRLF-Datei
    [IO.File]::AppendAllText((Join-Path $repo 'src/größe datei.py'), "neu = 1`n", $utf8)
    [IO.File]::AppendAllText((Join-Path $repo 'src/crlf.py'), "d = 2`r`n`r`n", $utf8)
    Test-Fall 'Sonderpfade' @('-Detail') 0 '^TESTQUOTE: KLEIN Einheit 0,00 \(0/\+2\)' @('^\s+code\s+\+1\s+src/größe datei\.py$', '^\s+code\s+\+1\s+src/crlf\.py$')
    Reset-Repo

    Test-Fall 'Verlauf' @('-Verlauf') 0 '^TESTQUOTE: LEER' @(
        '^\s+IS-001\s+1\s+\+50\s+\+137\s+0,36\s*$',
        '^\s+IS-002\s+2\s+\+500\s+\+200\s+2,50\s*$',
        '^\s+IS-0020\s+1\s+\+500\s+0\s+∞ >$',
        '^\s+\(ohne Key\)\s+1\s+0\s+0\s+–\s*$',
        '^\s+Summe\s+5\s+\+1050\s+\+337\s+3,12\s*$')

    # Projektwerte: Tests nur /tests/ und *.js, Code nur /src/, spikes ausgeschlossen
    Set-Datei '.ai-sdlc/testquote.json' '{ "schwelle": 5, "tests": ["/tests/", "*.js"], "code": ["/src/"], "ausschluss": ["/spikes/"] }'
    Test-Fall 'Projektwerte' @('-Bestand') 0 '^TESTQUOTE: LEER .*; Bestand 3,34 \(1051/315\)$' @('^Schwelle 5,0 · Mindestumfang 30 Testzeilen netto · Projektwerte: \.ai-sdlc/testquote\.json$')
    Set-Datei '.ai-sdlc/testquote.json' '{ "schwelle": "x" }'
    Test-Fall 'Projektwerte ungültig' @() 1 "^TESTQUOTE: FEHLER .*'schwelle' muss eine Zahl"
    Set-Datei '.ai-sdlc/testquote.json' '{ "schwele": 3 }'
    Test-Fall 'Projektwerte Tippfehler' @() 1 "^TESTQUOTE: FEHLER .*unbekannter Schlüssel 'schwele'"
    Set-Datei '.ai-sdlc/testquote.json' '{ "tests": "tests/" }'
    Test-Fall 'Projektwerte Liste' @() 1 "^TESTQUOTE: FEHLER .*'tests' muss eine Liste"
    Reset-Repo

    Test-Fall 'Key ungültig' @('-Key', 'x y') 1 "^TESTQUOTE: FEHLER ungültiger Key 'x y'"
    Test-Fall 'Seit ohne Verlauf' @('-Seit', '2026-01-01') 1 '^TESTQUOTE: FEHLER -Seit nur zusammen mit -Verlauf$'
    Test-Fall 'unbekannter Schalter' @('-Gibtsnicht') 1 "^TESTQUOTE: FEHLER unbekannter Parameter '-Gibtsnicht'$"
    New-Item -ItemType Directory -Force -Path (Join-Path $testPath 'kein repo') | Out-Null
    Test-Fall 'kein Repo' @() 1 '^TESTQUOTE: FEHLER kein Git-Arbeitsbaum' @() (Join-Path $testPath 'kein repo')

    # Repo ohne Commit: Basis ist der leere Stand
    $leer = Join-Path $testPath 'leer'
    New-Item -ItemType Directory -Force -Path $leer | Out-Null
    Invoke-Git $leer @('init', '-q', '-b', 'main')
    Set-Datei 'tests/test_a.py' (Get-Zeilen 40 'a') $leer
    Set-Datei 'src/a.py' (Get-Zeilen 10 'b') $leer
    Test-Fall 'ohne Commit' @('-Key', 'IS-001') 0 '^TESTQUOTE: UEBER Einheit 4,00 \(\+40/\+10\), Issue 4,00 \(\+40/\+10\)' @('^Einheit \(uncommittet gegen leeren Stand\)') $leer
} finally {
    [Console]::OutputEncoding = $alteKodierung
    if (Test-Path -LiteralPath $testPath) {
        $resolved = (Resolve-Path -LiteralPath $testPath).Path
        if ($resolved.StartsWith($tempPrefix, [StringComparison]::OrdinalIgnoreCase) -and
            ([IO.Path]::GetFileName($resolved) -cmatch '^testquote smoke [0-9a-f]{8}$')) {
            Remove-Item -LiteralPath $resolved -Recurse -Force
        }
    }
}

if ($fehler.Count -gt 0) {
    $fehler | ForEach-Object { Write-Output "FEHLER  $_" }
    throw "testquote-Smoke-Test: $($fehler.Count) von $faelle Fällen fehlgeschlagen"
}
Write-Output "testquote-Smoke-Test: OK ($faelle Fälle)"
