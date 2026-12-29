# Testquote messen

`testquote.ps1` zählt in Quelltextdateien die nicht-leeren Zeilen ohne reine Zeilenkommentare, getrennt nach
Tests und Produktivcode, und bildet die Testquote = Testzeilen / Codezeilen. Änderungen zählen netto
(hinzugefügt minus entfernt). Die Regel dazu steht in `konventionen.md` › Test-Ökonomie › Testquote
(Codex: `AGENTS.md` „Test-Ökonomie“).

```bash
pwsh -NoProfile -File "$HOME/.claude/ai-sdlc/tools/testquote.ps1" -Key IS-042            # Einheit + Issue, Urteil
pwsh -NoProfile -File "$HOME/.claude/ai-sdlc/tools/testquote.ps1" -Key IS-042 -NurCommits -Bestand   # Abschluss
pwsh -NoProfile -File "$HOME/.claude/ai-sdlc/tools/testquote.ps1" -Bestand -Detail       # Bestand je Verzeichnis
pwsh -NoProfile -File "$HOME/.claude/ai-sdlc/tools/testquote.ps1" -Verlauf -Seit 2026-11-16   # Quote je Issue
```

- **Einheit:** uncommittete Änderungen (Index, Arbeitskopie, neue unversionierte Dateien) gegen HEAD; mit
  Dateiliste nur diese Pfade. **Issue:** alle Commits, deren Betreff mit dem Key beginnt (`IS-042: …`,
  `ISSUE-0170 S44: …`), plus Einheit. **Bestand:** alle versionierten Dateien.
- **Urteil** in der Schlusszeile `TESTQUOTE: <OK|UEBER|KLEIN|LEER|FEHLER> …`: `UEBER`, wenn die Einheit netto
  mindestens den Mindestumfang an Testzeilen hinzufügt und sowohl ihre Quote als auch die des Issues samt
  Einheit über der Schwelle liegt. So tragen reine Testeinheiten (z. B. Integrationstests am Planende) und
  kleine Fixes mit Regressionstest das Issue nicht allein über die Schwelle. Exitcode 0 = gemessen, 1 = Fehler.
- **Projektwerte** in `.ai-sdlc/testquote.json` (jeder Schlüssel ersetzt den Standard; `-Konfig <datei>`
  probiert eine Datei aus, ohne das Projekt zu ändern):

  ```json
  {
    "schwelle": 2.5,
    "mindestTestzeilen": 30,
    "tests": ["/tests/", "/conftest.py"],
    "ausschluss": ["/spikes/"]
  }
  ```

  Ohne `tests` erkennt das Werkzeug Testdateien an üblichen Ordnern (`test/`, `tests/`, `__tests__/`, `spec/`)
  und Namen (`test_*.py`, `*_test.go`, `*.test.ts`, `*Tests.cs` …); `code` beschränkt den Produktivcode auf
  passende Pfade, `ausschluss` (Standard `node_modules/`, `vendor/`, `third_party/`, `dist/`) zählt nie,
  `endungen` ersetzt die Liste der Quelltext-Endungen. Muster wie in `.gitignore`, führendes `/` ab Wurzel.
  Die Abgrenzung entscheidet über die Zahl: Wegwerf- oder Spike-Code ausschließen, getesteten Code außerhalb
  von `src/` (Skripte, Deploy, Migrationen) mitzählen.

# Verbrauch nachmessen

`verbrauch_auswerten.py` wertet die Claude-Code-Transkripte unter `~/.claude/projects/<projekt>/` aus:
Kosten (API-Äquivalent zu Listenpreisen, nicht Abo-Verbrauch) je Hauptsession, Agententyp und Workflow,
Kostenkomponenten, Modelle und Effort, `reviewer-kritisch` je Workflow-Phase, die Hauptsession nach
Kontextgröße und die **Workflow-Serien**: je Prüfgegenstand (Workflow-Name ohne Rundensuffix wie `-r3`)
Läufe ≈ Runden, Agenten und Anteil der Verify-Agenten. Die Serienbildung ist eine Namensheuristik; sie
trifft nur Workflows, die nach `review-gate.md` als `<gegenstand>-r<N>` benannt sind, verlässlich.

```bash
PYTHONUTF8=1 python ~/.claude/ai-sdlc/tools/verbrauch_auswerten.py --seit 2026-09-23 --bis 2026-09-30
```

`--seit` ist inklusive, `--bis` exklusive (ISO-Datum oder -Zeitstempel). Ohne `--projekt` wird der
Projektordner aus dem aktuellen Verzeichnis abgeleitet (jedes Zeichen außer A-Z/a-z/0-9 → `-`, wie
Claude Code ihn anlegt); sonst den Ordnernamen unter `~/.claude/projects/` angeben.

## Baseline

Vor einer Änderung an Agenten, Modellen oder Effort die Ausgabe für einen Referenzzeitraum als Textdatei
sichern — **außerhalb** von `~/.claude/ai-sdlc/`, z. B. unter `~/.claude/ai-sdlc-baselines/`, da
`install.ps1` dieses Verzeichnis ersetzt (eigene Dateien sichert es nach `~/.claude/ai-sdlc-backups/`)
bzw. bei Symlink-Installation ins Repo schreibt.

Referenz vor der Umstellung auf Prüftiefe, Fixcheck und Verify nur für Blocker (BMS, 23.09.–02.10.2026,
Werte dieses Skripts): gesamt 5.086 $, Workflow-Reviewer 56 % (`reviewer-kritisch` 31 %,
`reviewer-architektur` 25 %), Hauptsession 18 %; Workflow-Serien: 78 Serien, 148 Läufe, 4.893 Agenten,
davon 85 % Verify. Aus einer gesonderten Agenten-Auswertung von 39 Mehrrunden-Serien (20.09.–02.10.):
im Mittel 4,6 Runden je Serie, 17 % der Review-Tokens nach dem ersten grünen Gate.

Referenz vor der Beschränkung des Fixchecks auf Stufe L und Gate-Fixes und vor dem Delta ab Runde 2 (BMS;
Fundraten aus 51 von 90 Zusammenfassungen seit 20.11.2026, die ihre Runden zählbar notieren): Runden mit
mindestens einem Blocker — Issue R1 18 von 29, R2 5 von 21; Plan R1 9 von 23, R2 3 von 11; Code R1 23 von 104,
R2 1 von 27; Abschluss R1 11 von 31. Fixcheck: 86 Läufe, kein Blocker, 34 Mittel, 165 Niedrig. Von fünf
nachgelesenen R2-Blockern gingen vier auf einen R1-Fix oder ein nicht behobenes R1-Finding zurück, einer ließ sich
nicht zuordnen. Gate-Fix-Commits: 8 seit 01.12. Folge-Issues ab ISSUE-0380: 54 von 85, Ketten bis Tiefe 8.
Verbrauch 08.–29.12.2026 gesamt 6.045 $, davon Reviewer rund 36 % und Hauptsession 32 %.

## Was vergleichen

Erst Zeiträume ab einem Session-Neustart nach der Änderung messen — geänderte Agenten greifen erst dann.
Beim Vergleich auf gleiche Arbeitsart achten (Planungs- vs. Implementierungswochen) und Anteile statt
Absolutwerte vergleichen:

- Anteil der Verify-Agenten an den Workflow-Agenten und Runden je Serie (Workflow-Serien).
- Anteil und Kosten je Spawn von `reviewer-kritisch` (effort high; Architekturpläne gehen an
  `reviewer-architektur`).
- Anteil `workflow:workflow-subagent` und `agent:general-purpose` (untypisierte Spawns; sollten durch die
  `agentType`-Pflicht und `rechercheur` gegen null gehen).
- Gate-Fix-Commits und Bugs, die auf einen Mittel/Niedrig-Fix ohne Fixcheck zurückgehen (Rückweg in
  `review-gate.md` Abschnitt 3), und Blocker, die erst nach dem Abschluss auffallen.
- Folge-Issues: Anteil an den neuen Issues, größte Generation, Umfang der Sammel-Issues.
- Hauptsession: Anteil der Kosten in Requests über 300K bzw. 500K Kontext (Session-Schnitt).
- Turns je Spawn von `implementierer` und `impl-planer` (Kontext-Anker im Plan, frischer Autor je Einheit).
- Output je Spawn beim Wechsel der Modellversion hinter einem Alias (z. B. `opus`) — neuere Modelle
  können je Effort-Stufe mehr denken.
