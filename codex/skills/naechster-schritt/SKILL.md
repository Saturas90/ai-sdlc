---
name: naechster-schritt
description: "Bestimmt token-sparsam die nächste zulässige SDLC-Phase aus CLAUDE.md, Projektplan, Artefakten, Freigaben und Checkboxen. Explizit mit $naechster-schritt verwenden, wenn der Workflow-Stand unklar ist; stößt genau eine Phase an und überschreitet kein menschliches Gate."
---

# Nächster Schritt

Mit Terra/medium direkt routen, ohne parallele Rechercheagenten. Nur die gewählte Phase lädt ihre Detailregeln; ein kritischer Folgeschritt wird dort an Astra übergeben.

1. Repository-Root bestimmen und `CLAUDE.md` als normative Quelle für Phasen, Pfade, Statusmarker und Freigaben verwenden. Fehlt sie, anhalten; keine Marker oder Namensschemata aus `~/.claude` annehmen. Für den Codex-Reviewabschluss gilt die Ausnahme in `AGENTS.md`, auch bei einem Claude-Fixcheck-Verweis.
2. Nur die Workflow- und Navigationsabschnitte aus `CLAUDE.md` sowie die minimale Steuerinformation des dort benannten Projektplans lesen. Große Dokumente nicht vollständig laden.
3. Das aktive Issue und seinen Stand ausschließlich anhand der normativen Statusquelle, der erwarteten Artefakte, exakten Freigabemarker, offenen Fragen, Plan-Checkboxen und des Abschlussartefakts bestimmen, im Arbeitsbaum-Modus (`~/.codex/ai-sdlc/arbeitsbaeume.md`; `wt` = `pwsh -NoProfile -File "$HOME/.codex/ai-sdlc/tools/wt.ps1"`, nie das Programm `wt`; Ergebnis nur mit `WT:`-Schlusszeile werten) zusätzlich anhand von `wt status`: Hat das Issue einen Worktree, zählen Häkchen und `kontext.md` dort (Pfad aus `wt status`); in einem Issue-Worktree ist dessen Issue das aktive, sonst bei parallelen Sitzungen das ausdrücklich genannte, ohne Angabe das erste nicht erledigte, an dem keine andere Sitzung arbeitet. Uncommittete Dateien oder Änderungen der letzten 30 Minuten im Worktree, bei Issues in Planung im Issue-Ordner des Hauptcheckouts → nachfragen, ob dort eine Sitzung läuft. Aus `kontext.md` des Issues höchstens den Abschnitt „Stand“ lesen bzw. die dort verwiesene projekteigene Übergabe; ein laufendes Gate dort fortsetzen; widerspricht der Stand den Markern, nachfragen.
4. Genau eine nächste Aktion wählen:
   - fehlender oder zu aktualisierender Projektplan → `$projektplan`
   - fehlendes oder ungeklärtes Issue → `$issue`
   - erforderliche, noch nicht freigegebene Architektur → `$architektur`
   - fehlender oder noch nicht freigegebener Implementierungsplan → `$impl-plan`
   - nicht integrierte Commits auf dem Issue-Branch (Arbeitsbaum-Modus) → `$implementieren` (integriert zuerst; bei `**Integration:** am Ende` erst nach dem letzten Schritt als Schlussintegration, vorher weiter mit dem nächsten offenen Schritt)
   - offene freigegebene Planschritte → `$implementieren`
   - vollständig implementiertes, noch nicht abgeschlossenes Issue (im Arbeitsbaum-Modus erst, wenn `wt status` den Branch als integriert zeigt) → `$abschluss`
5. Die gewählte Skill-Phase anstoßen oder dem Nutzer eindeutig nennen. Niemals mehrere Phasen in einem Lauf überspringen. Einträge des Projektplans unter „Wartet auf Entscheidung“ dem Nutzer in einem Satz nennen; sie halten kein Issue auf.
6. An jedem menschlichen Gate anhalten; ein Issue ohne Halt bis zum Abschluss bearbeitet nur `$autonom <KEY>`, das der Nutzer selbst aufruft. Sind laut Projektplan alle Issues abgeschlossen, nichts verändern und den Projektabschluss melden.
