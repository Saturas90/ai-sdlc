---
name: abschluss
description: Schließt ein Issue ab: erstellt eine kurze Zusammenfassung (zusammenfassung.md) und gleicht Issue ↔ Architektur ↔ Impl-Plan ↔ Implementierung ab (Scope-Treue).
---

# Skill: Abschluss

Voraussetzung: alle Impl-Plan-Schritte `[x]`. Im Arbeitsbaum-Modus (`~/.claude/ai-sdlc/arbeitsbaeume.md`;
`wt` = `pwsh -NoProfile -File "$HOME/.claude/ai-sdlc/tools/wt.ps1"`, nie das Programm `wt`, Ergebnis nur mit
Schlusszeile `WT: …` werten) zusätzlich: `wt status` zeigt den Issue-Branch vollständig integriert
(Worktree-Zeile mit `integriert` bzw. „Branch integriert, ohne Worktree“); erst dann läuft der Abschluss im
Hauptcheckout, Commits per `wt commit`. Zum Schluss `wt finish -Key <KEY>` aus dem Hauptcheckout, nachdem
Fenster, Prozesse und aus dem Worktree gestartete Programme beendet sind (`arbeitsbaeume.md` Abschnitt 8).

1. Steht in `kontext.md` oder im Diff noch eine Stelle desselben Fehlermusters offen, die nach `konventionen.md` › Nebenfunde und Folge-Issues ins laufende Issue gehört: Plan-Schritt anhängen, committen (im Arbeitsbaum-Modus per `wt commit`, sonst verweigert `wt start`) und zurück zu `/implementieren`, bevor hier etwas geschrieben wird; taucht sie erst später auf, ebenso, dabei den ganzen Issue-Ordner committen. Dann: Vorlage `~/.claude/ai-sdlc/vorlagen/zusammenfassung.md`. Kontext: `issue.md`, ggf. `architektur.md`, `impl-plan.md`, `kontext.md`, Commits des Issues (Liste und Diff-Statistik; Volltext nur gezielt).
2. Kurze **Zusammenfassung** schreiben: was wurde getan (bewusst knapp), Review-Ergebnis je Phase in einer Zeile, jeder Eintrag aus `kontext.md` › Vertagt mit seinem Ziel, Folge-Issues mit Beleg (Tabelle in `konventionen.md` › Nebenfunde und Folge-Issues: Folge-Issue, Sammel-Issue, abgelehnt oder „wartet auf Entscheidung“; neue Nummern im Arbeitsbaum-Modus vorher reservieren, `arbeitsbaeume.md` Abschnitt 5), im Mandat (`/autonom`) die Entscheidungen der Session, die Testquote von Issue und Bestand aus `pwsh -NoProfile -File "$HOME/.claude/ai-sdlc/tools/testquote.ps1" -Key <KEY> -NurCommits -Bestand` (`konventionen.md` › Test-Ökonomie › Testquote).
3. **Scope-Abgleich:** jedes Akzeptanzkriterium erfüllt? Architektur eingehalten? Impl-Plan vollständig? Nichts umgesetzt, was nicht im Issue stand? Abweichungen explizit benennen.
4. Review-Gate mit Prüftiefe S (`reviewer`) auf Zusammenfassung und Scope-Abgleich (`~/.claude/ai-sdlc/review-gate.md`); Runde mit nur mittel/niedrig → einarbeiten + Diff-Abgleich (`review-gate.md` Abschnitt 3), keine weitere Runde. Was dabei vertagt wird, direkt in der Zusammenfassung nachtragen.
5. Bei Abweichung (umgesetzt ohne Issue-Deckung): **melden** und mit dem Nutzer klären — nicht stillschweigend akzeptieren.
6. Im `projektplan.md` den Status dieses Issues auf `erledigt` setzen (via `mechaniker`) — sonst terminiert der Orchestrator nicht und könnte das Issue erneut wählen. Im selben Zug die Zeilen neuer Folge- und Sammel-Issues mit Herkunft eintragen (`aus <KEY>, Generation <n>`; Sammel-Issues ans Ende, alle anderen davor; nicht doppelt nach einer Reservierung), Funde mit „wartet auf Entscheidung“ in den gleichnamigen Abschnitt und die Funde der Sammel-Issues in deren `issue.md` (Entwurf; fehlt es, anlegen nach Vorlage). Im Arbeitsbaum-Modus vorher `git diff --quiet -- projektplan.md` (zeigt es fremde Änderungen, anhalten und den Menschen fragen) und direkt danach Schritt 7.
7. Commit (via `mechaniker`): `IS-<NNN>: Abschluss & Zusammenfassung`, samt geänderten Sammel-Issues. Vorher statt der Gate-Kette die Tests und Gate-Schritte, die die committeten Dateien lesen (`~/.claude/ai-sdlc/konventionen.md` › Tests & Gates); ändert der Abschluss Code, Tests oder Konfiguration, läuft stattdessen die Gate-Kette.

Danach dem Nutzer die Funde mit „wartet auf Entscheidung“ samt Empfehlung nennen; `/naechster-schritt` für das nächste Issue.
