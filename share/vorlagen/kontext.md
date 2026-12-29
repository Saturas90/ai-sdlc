# IS-<NNN> — Kontext

> Arbeitsdatei, kein Freigabe-Artefakt: keine Statuszeile, kein Review-Gate. Einstieg für **jeden**
> Agenten dieses Issues — erst diese Datei, dann die genannten Anker plus gezielte Suchen; Reviewer begrenzt
> sie nicht. Budget ≤ 8 KB. Wer weitere relevante Stellen findet, ergänzt sie hier (eine Zeile, mit Anker),
> statt sie den nächsten Agenten erneut suchen zu lassen.

## Relevante Stellen
| Anker | Warum relevant |
|-------|----------------|
| `<pfad/datei.py>:<Klasse.methode>` (Z. <n>) | <ein Halbsatz> |
| `<docs/norm.md>#<abschnitt>` (Z. <von>–<bis>) | <ein Halbsatz> |

## Normen & Entscheidungen
- <Constraint/ADR/Regel, Quelle:Zeilen> — <tragender Satz wörtlich oder Kern in einem Satz; nur was dieses Issue berührt>

## Schrittkarten
<Optional, vom impl-planer: je Plan-Schritt, wenn die Angaben für den Plan zu lang sind.>
- S<n>: <Symbol — Datei:Zeile, Ist-Signatur> · Aufrufer/Fakes: <Datei:Zeile> · Tests: <Dateien>

## Tests & Prüfbefehle
- Gezielt: `<befehl für die betroffenen Tests>`
- Schnelle Gates (je Einheit und Fix-Durchgang; Formatter anwendend, ohne Arbeitsbaum-Modus nur auf eigene Dateien; Lint und Typcheck über das ganze Projekt, ohne Arbeitsbaum-Modus nur prüfend): `<befehl>`
- Wächter-Set (aus der Projekt-CLAUDE.md): `<befehl>` <!-- führt das Projekt keins, diese Zeile löschen -->
- Gate-Kette (nur prüfend, Formatter im Prüfmodus; einmal je Einheit nach Review und Fixes vor dem Commit; im Arbeitsbaum-Modus einmal je Integration): `<befehl>`

## Bewusst nicht relevant
- <Bereich/Dokument> — <warum nicht lesen>

## Vertagt
<Hauptsession: je vertagtem Mittel/Niedrig-Finding und je Nebenfund eine Zeile — Phase, Fund (Datei:Zeile, ein
Satz, bei Nebenfunden die belegte Wirkung), vorgesehenes Ziel (Folge-Issue, Sammel-Issue oder abgelehnt; dasselbe Fehlermuster kommt nicht hierher, sondern sofort in den Plan). Blocker stehen hier nur nach Entscheidung des Menschen. Der
Abschluss übernimmt die Liste in die Zusammenfassung. Wird bei vollem Budget nie gekürzt.>

## Stand
<Nur die Hauptsession, ≤ 1 KB, wird bei vollem Budget nie gekürzt. Vor jedem Commit überschreiben und
mitcommitten: nächster Schritt, offene Entscheidungen. Mitten im Gate am Ende jeder Runde und vor
Diff-Abgleich bzw. Fixcheck: Gegenstand, Prüftiefe, Runde, Gate-Schritt (Review / Korrektur / Diff-Abgleich / Fixcheck), offene Findings
(Tabelle oder Verweis auf eine Datei in der Gate-Ablage, Standard `.gate-logs/<issue>/`), Unterordner der
jüngsten Sicherung, in Stufe L die Ordner der Mutationsergebnisse, vor einer Lösch-Einheit die
Löschentscheidung (bleibt bis zu deren Commit), ggf. die Stufen-Abbildung und die max-Eskalation (ab Runde,
gewählte Runden, Freigabe-Grundlage). Im Mandat (`/autonom`) der Pfad der Mandatsdatei. Hat das Projekt eine eigene Übergabe-Ablage, steht hier nur
der Verweis darauf.>
