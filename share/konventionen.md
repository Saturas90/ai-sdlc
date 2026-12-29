# Konventionen (Single Source of Truth)

Diese Datei enthält die geteilten Regeln des Workflows. Sie wird von allen Skills und
Sub-Agenten referenziert — **nirgends duplizieren**, nur hier ändern. Ausnahme: knappe Kurzfassungen in
den Agenten-Bodies (Reviewer-Prüfpunkte, Lese-, Fix- und Testregeln), damit nicht jeder Spawn diese Datei lesen
muss. Definiert die Projekt-CLAUDE.md eigene Regeln, haben diese Vorrang.

## Verzeichnis- & Namensschema (im Zielprojekt)

```
projektplan.md
issues/
  IS-<NNN>-<kurz-slug>/
    issue.md
    kontext.md          # Kontextpaket: Einstieg für alle Agenten dieses Issues (kein Freigabe-Artefakt)
    architektur.md      # nur wenn Issue "Architekturplan nötig: ja" markiert
    impl-plan.md
    zusammenfassung.md
```

## Issue-Keys

- Standard-Key: `IS-` + dreistellige Nummer (`IS-001`, `IS-002`, …), fortlaufend, im Projektplan vergeben.
- Weicht ein bestehendes Projekt vom Key ab: den **vorhandenen** Key des Projekts übernehmen.

## Review-Kategorien

- **kritisch** — Blockiert Freigabe/Betrieb: falsch, unsicher, Datenverlust/Fehlfunktion oder Widerspruch zum Issue.
- **hoch** — Deutlicher Mangel, muss vor Freigabe behoben werden: fehlende Abdeckung eines Akzeptanzkriteriums, Lücke, echter Interpretationsspielraum (zwei plausible Lesarten mit unterschiedlichem Ergebnis).
- **mittel** — Sollte behoben werden, blockiert aber nicht: Verständlichkeit, Redundanz, kleinere Robustheit, eine Lücke, die nur zu einem sicheren Abbruch führt.
- **niedrig** — Optional/kosmetisch: Stil, Formulierung.

**Gate-Regel:** Ein Artefakt ist erst dann freigabereif, wenn **keine kritisch/hoch-Findings** mehr offen sind. Ablauf, Prüftiefe und Abschluss ohne Bestätigungsrunde: `review-gate.md`.

## Dokument-Grundregeln (Issue, Architektur, Impl-Plan)

- **Offene Fragen** stehen — falls vorhanden — als **letzter** Abschnitt, jeweils als Checkbox `- [ ]`, und müssen vom Menschen beantwortet werden (`- [x]` + Antwort; Ausnahme: Mandat, „Freigabe-Prinzip“), **bevor** die nächste Phase beginnt. Keine offenen Fragen ⇒ Abschnitt weglassen. Solange eine offene `- [ ]` im Abschnitt steht, ist das Gate **nicht** passierbar. Fragen, die schon im Entwurf stehen, klärt der Mensch **vor** dem ersten Review — ihre Antworten ändern das Artefakt.
- **Out of Scope**: jeder Punkt referenziert entweder ein **konkretes zukünftiges Issue** (aus dem Projektplan) **oder** wird als **dauerhaft abgelehnt** markiert. Nichts Schwebendes. Für Mängel gilt „Nebenfunde und Folge-Issues“; ein abgetrennter Teil des Issues (Scope-Schnitt, Budget) ist kein Nebenfund und bekommt mit Freigabe des Menschen ein eigenes Issue.
- **Kein Scope-Creep**: Es wird ausschließlich geplant/umgesetzt, was im Issue dokumentiert ist.

## Nebenfunde und Folge-Issues

**Nebenfund** = ein Mangel, den Review, Umsetzung, Gate-Kette oder Abschluss aufdecken, den der Gegenstand aber
nicht verursacht hat und den das Issue nicht deckt. Er bekommt während des Issues nur eine Zeile in `kontext.md` ›
Vertagt; nur die erste Tabellenzeile wird sofort geprüft und behandelt. Neue Issues legt erst der Abschluss an,
einmal und dedupliziert, auch für vertagte Mittel/Niedrig-Findings. Sofort melden nur, was nicht warten kann (akute Sicherheitslücke, drohender
Datenverlust, roter Hauptbranch). Es gilt die erste passende Zeile:

| Fund | Ziel |
|------|------|
| dasselbe Fehlermuster wie im Issue an einer weiteren Stelle (nicht in Sammel-Issues) | **laufendes Issue**, sofort (nächster Punkt) |
| Fehlverhalten, Sicherheits- oder Datenrisiko, verletzter Vertrag — **belegt** durch Reproduktion, roten Test oder einen Codepfad mit echtem Aufrufer | **Folge-Issue**; gibt es dazu schon ein Issue, das weder freigegeben noch in Arbeit ist, dort ergänzen, sonst im Folge-Issue darauf verweisen |
| Kleinkram mit benennbarem Nutzen (Texte, Doku, Benennung) | eine Zeile im **Sammel-Issue** des Bereichs; Testballast ins Aufräum-Issue (Test-Ökonomie › Bestand) |
| alles Übrige, z. B. „könnte man härten“ ohne Beleg | **dauerhaft abgelehnt**, Grund in einem Halbsatz |

- **Fehlerklasse statt Einzelstelle:** Ein Fehler-Issue beschreibt das Fehlermuster. `issue-autor` sucht es per
  Grep im ganzen Repo, trägt die Fundstellen in `kontext.md` ein und formuliert die Akzeptanzkriterien für die
  Klasse. Taucht eine weitere Stelle erst später auf und decken die Akzeptanzkriterien sie, ergänzt die
  Hauptsession den passenden offenen Plan-Schritt um die Stelle, ohne Rückfrage; ist er schon `[x]`, hängt sie einen
  neuen Schritt gleicher Prüftiefe an (auch im Abschluss: zurück zu `/implementieren`). Decken sie sie nicht, ist das eine
  Scope-Änderung (Mensch bzw. Mandat). Braucht die Stelle eine andere Lösung, eine eigene
  Architekturentscheidung oder eine höhere Prüftiefe, wird sie ein Folge-Issue.
- **Sammel-Issue:** je Bereich (Modul, Dokumentgruppe) höchstens ein nicht freigegebenes, Titel
  `Sammel: <Bereich>`, am Ende der Issue-Liste, damit der Orchestrator es zuletzt wählt; neue andere Issues davor
  eintragen. Die Funde stehen als Liste in seinem `issue.md` (Entwurf), das der Abschluss anlegt bzw. ergänzt und
  mitcommittet. Ab der Freigabe kommt nichts mehr dazu; spätere Funde eröffnen das nächste. Den Beleg eines
  Folge-Issues trägt die Zusammenfassung des Ursprungs, `issue-autor` liest ihn dort.
- **Generation:** Ein ursprüngliches Issue hat Generation 0, ein Folge-Issue die seines Ursprungs plus 1, ein
  Sammel-Issue immer 1; fehlt die Angabe bei einem erkennbaren Folge-Issue, gilt 1. Projektplan-Zeile und `issue.md` nennen die Herkunft (`aus <KEY>, Generation <n>`).
  Ab **Generation 2** und für jeden Fund aus einem Sammel-Issue entscheidet der Mensch, ob ein Issue oder ein
  Sammel-Eintrag entsteht; was in die letzte Tabellenzeile fällt, lehnt die Session auch hier selbst ab. Er bekommt dazu die Kette der Vorgänger, die belegte Wirkung und eine Empfehlung
  (umsetzen, Ursache grundsätzlich lösen, ablehnen). Kleinkram aus einem gewöhnlichen Folge-Issue geht ohne
  Entscheidung ins Sammel-Issue. Bis zu seiner Entscheidung steht der Fund als „wartet auf
  Entscheidung“ in Zusammenfassung, Abschlussmeldung und Projektplan (Abschnitt „Wartet auf Entscheidung“);
  das laufende Issue schließt trotzdem ab.

## Korrektur nach Review (alle erzeugenden Agenten)

- Nur die übergebenen Findings, je Finding minimal und lokal; nichts drumherum umformulieren.
- Vorgeschlagene Formulierungen aus Findings nicht ungeprüft übernehmen: Prämissen und jede neue
  Sachaussage gegen Code bzw. Quelle prüfen; keine Behauptungen über das Finding hinaus.
- Nahtstellen: dieselbe Regel, Zahl oder Benennung an allen Fundstellen gleichziehen (Grep).
- **Melden statt umsetzen** — immer: Fixes, die Scope oder Akzeptanzkriterien, Schnittstellen/Verträge,
  freigegebene Entscheidungen oder die Schrittstruktur ändern oder eine Entscheidung des Menschen brauchen.
  Zusätzlich nach einer Runde ohne Blocker (`review-gate.md` Abschnitt 3): Fixes, die eine neue Regel,
  Variante oder einen neuen Ablaufschritt einführen — also das Ergebnis eines schon eindeutig geregelten Falls ändern, ohne dass eine vorrangige
  Quelle es so vorgibt (Projekt-CLAUDE.md, freigegebenes Artefakt, Entscheidung des Menschen, normatives
  Dokument), oder eine Fallunterscheidung einführen, die andere Stellen mitbeachten müssen. Widersprechen sich
  zwei Stellen ohne klare Rangfolge: melden. Nicht darunter fallen Korrekturen (Angleichen an eine solche vorrangige Quelle, auch bei Zahlen; die Quelle
  an eine abweichende Kopie anzugleichen ist keine Korrektur) und Präzisierungen bestehender Aussagen,
  Verweise, Wortlaut, die Gliederung des Dokuments und lokale Robustheits-Fixes im Code ohne Vertragsänderung, die durch Tests abgedeckt sind (z. B. Validierung,
  Fehlerbehandlung).
  Gemeldete Mittel/Niedrig-Fixes werden standardmäßig vertagt (`kontext.md` › Vertagt). Ein gemeldeter Fix
  zu einem kritisch/hoch-Finding und alles mit Entscheidungsbedarf gehen an den Menschen; der Blocker bleibt
  bis zu seiner Entscheidung offen.
- Nicht zutreffende Findings mit Beleg ablehnen, statt sie irgendwie einzubauen.
- Rückgabe: Fix-Protokoll je Finding `umgesetzt (Fundstellen Datei:Zeile) | abgelehnt (Grund) | gemeldet (Grund)`
  — die Fundstellen brauchen Diff-Abgleich und Fixcheck für Zuordnung und Rücknahme (`review-gate.md` Abschnitt 3).

## Kontext-Ökonomie (große Projekte)

- **Kontextpaket:** Je Issue `kontext.md` (Vorlage `vorlagen/kontext.md`, ≤ 8 KB): relevante Stellen als
  Anker (Datei:Symbol bzw. Datei:Zeilen), tragende Normauszüge mit Quelle, Tests, bewusst Irrelevantes,
  Vertagtes, Stand. `issue-autor` legt es an, `architekt` und `impl-planer` ergänzen, die Hauptsession pflegt
  „Vertagt“ und „Stand“. Fehlt es bei einem laufenden Issue, legt die erste Phase es an, die es braucht; eine
  bloße Aufzählung der Ordnerinhalte in der Projekt-CLAUDE.md schließt es nicht aus. Jeder Agent liest es
  zuerst, öffnet die Anker plus gezielte Suchen und trägt neue relevante Stellen nach; Reviewer begrenzt es nicht.
- **Lesen:** Dateien über 20 KB nie ganz — erst Gliederung (`grep -n '^#'`) bzw. Grep, dann den Abschnitt
  (offset/limit). Normdokumente (Constraints, Glossar, Archive, große ADRs) nur gezielt; tragende Normtexte
  als Auszug ins Kontextpaket statt „vollständig lesen“. Nach einem Edit nicht erneut lesen; unabhängige
  Edits und Reads in einer Antwort bündeln.
- **Budgets** (Projektwerte haben Vorrang): Issue ≤ 12 KB, Architektur ≤ 20 KB, Impl-Plan ≤ 20 KB,
  Zusammenfassung ≤ 6 KB, Kontextpaket ≤ 8 KB, jedes weitere geprüfte Dokument (Runbook, Verfahren,
  Vertrag, ADR) ≤ 25 KB. Gesprengtes Budget ⇒ Scope schneiden bzw. Dokument teilen, nicht weiterschreiben;
  beim Kontextpaket zuerst Anker und Schrittkarten kürzen — „Vertagt“ und „Stand“ werden nie gekürzt.
  Review-Historie gehört nicht ins Artefakt, sondern als Ergebniszeile in die Zusammenfassung.
- **Tests & Gates:** gezielt (Plan-Feld `Tests:`), im Vordergrund mit Zeitlimit; Ausgabe in eine Datei, im
  Kontext nur Status und bei Fehler der Tail (≤ 40 Zeilen). Keine eigenen Mutationsläufe der Implementierer —
  Testwirksamkeit belegt die Mutationsphase (`review-gate.md`).
  - *Schnelle Gates* fahren Implementierer, Fix-Durchgänge und die Hauptsession bei trivialen Einheiten, dazu
    gezielte Tests. Befehl: im Arbeitsbaum-Modus der Projektwert `schnelleGates`; fehlt er, ist er leer oder
    ohne Modus die Zeile in `kontext.md` › Tests & Prüfbefehle bzw. die Verifikationsstrategie des Impl-Plans.
    Den Formatter anwenden — ohne Arbeitsbaum-Modus nur auf die eigenen Dateien; Lint und Typcheck über das
    ganze Projekt, ohne Arbeitsbaum-Modus nur prüfend. Befunde allein in fremden uncommitteten Dateien oder auch
    auf HEAD ohne die eigenen Dateien (fremde Ursache) nicht beheben, sondern dem Menschen melden.
  - *Gate-Kette:* einmal je Einheit nach Review-Gate und Fixes vor dem Commit, in einem Aufruf und nur prüfend
    (Formatter im Prüfmodus; verändert sie Dateien, gilt sie als rot), von der Hauptsession im Hintergrund
    gestartet (nicht `mechaniker`). Zeigt `git status --porcelain -uall` uncommittete Dateien außerhalb der
    eigenen Pfade, läuft sie auf HEAD plus den eigenen Dateien in einem eigenen Worktree — außerhalb des Repos an
    kurzem Pfad oder im Repo unter einem eigenen Ordner mit Punkt, den die versionierte `.gitignore` ausschließt
    (z. B. `.claude/worktrees/`; nie in Build-, Abhängigkeits- oder Ausgabeordnern; erfasst ein Test-, Lint- oder
    Build-Werkzeug ihn dennoch: melden; eine Projektregel hat Vorrang); gitignorierte Laufzeitvoraussetzungen dort
    bereitstellen (fehlen sie: melden); Abbau wie bei den
    Gate-Worktrees von `wt`: Junctions und Symlinks darin zuerst als Links entfernen, nie ihre Ziele (scheitert
    das bei einem Link oder ist der Worktree nicht vollständig lesbar: stehen lassen, nichts weiter löschen,
    melden), dann `git worktree remove --force`. Ebenso die Nachprüfung der Drift-Prüfung; die Gegenprobe auf HEAD ohne die
    eigenen Dateien läuft immer in einem solchen Worktree. Den geprüften HEAD (Gate-Basis bzw. Stand der letzten
    grünen Drift-Prüfung) gibt die Hauptsession dem `mechaniker` mit. Im Arbeitsbaum-Modus läuft die Kette
    stattdessen einmal je Integration (`arbeitsbaeume.md` Abschnitt 4).
  - *Planungs-, Doku- und Abschluss-Commits* außerhalb einer Impl-Einheit, die weder Code noch Tests noch
    Konfiguration ändern, fahren statt der Kette die Tests und Gate-Schritte, die die committeten Dateien lesen —
    auch über Ordner oder Glob und bei Umbenennung für den alten Pfad (z. B. die Doku-Leser des Wächter-Sets).
    Rot allein durch fremde uncommittete Dateien oder schon auf HEAD (fremde Ursache): nicht beheben, sondern dem
    Menschen melden.
- **Wächter-Set:** Tests, die Quellbaum, Repository oder Doku als Daten lesen (Architektur- und
  Import-Scanner, Repo-Scanner, Doku- und Verzeichnisleser), ohne Tests mit Docker, Datenbank oder geteilten
  Sperren. Den Befehl führt die Projekt-CLAUDE.md, `kontext.md` übernimmt ihn; ein neuer solcher Test gehört
  ins Set.
- **Drift-Prüfung** (vor dem Commit einer Impl-Einheit, ohne Arbeitsbaum-Modus; ihre Nachprüfung nutzt auch der
  Push im Mandat, Bedingungen dort: `/autonom` › Push): Steht HEAD unmittelbar vor dem
  Commit nicht mehr auf der Gate-Basis (HEAD beim Start der grünen Kette), weil fremde Commits hinzukamen — auch
  während einer Drift-Prüfung —, läuft die Kette nicht erneut, wenn (1) die fremden Commits keine eigenen Pfade
  berühren (sonst anhalten und dem Menschen melden, wie in `review-gate.md` 3.1), (2) weder sie noch die eigene
  Änderung Infrastruktur berühren — Testkonfiguration und -hilfen (z. B. conftest), per Konfiguration geladene
  Test-Plugins, Abhängigkeits-Manifeste und Lockfiles, Migrationen samt neuer Nummern, CI-Workflows,
  Gate-Skripte, Build- und Formatter-Konfiguration, Container-Konfiguration der Tests; eine Pfadliste der
  Projekt-CLAUDE.md hat Vorrang — und (3) auf dem neuen HEAD plus den eigenen Dateien grün laufen (Nachprüfung):
  die schnellen Gates (Formatter nur prüfend), die gezielten Tests der Einheit, die von den fremden Commits
  geänderten oder neuen Tests und das Wächter-Set. Sonst die Kette auf dem neuen Stand erneut; ohne Wächter-Set
  immer. Der Commit nennt im Text `Gate-Basis: <rev>`, `Drift-über: <revs>` und `Drift-Prüfung: grün`. Zeigt eine
  spätere Kette rote Tests, die zu einem solchen Commit passen, behebt dessen Issue sie vorrangig (Bug-Issue).
  Solange main bekannt rot ist, keine Commits per Drift-Prüfung. Markierung: `main-rot.md` direkt in der Wurzel
  der Gate-Ablage des Hauptcheckouts (Standard `.gate-logs/main-rot.md`, nicht im Issue-Unterordner; Rev, rote
  Tests, Verursacher); an legt sie, wer die Kette auch auf HEAD ohne die eigenen Dateien rot sieht, entfernt, wer
  sie dort wieder grün sieht oder den Fix der roten Tests mit grüner Kette committet hat — nur, wenn sie seit dem
  Start dieser Kette unverändert ist, sonst melden —, oder der Mensch.
- **Agenten:** immer typisiert aufrufen (`subagent_type` bzw. `agentType`), nie `general-purpose` für
  SDLC-Arbeit; Erhebung und Recherche → `rechercheur`. Je Plan-Einheit ein frischer `implementierer`
  (`[K]` und `Prüftiefe: L`: `implementierer-kritisch`; max-Eskalation: `review-gate.md` Abschnitt 4);
  triviale Einheiten (eine Datei, keine Logikänderung) erledigt die Hauptsession selbst. Einen
  Autor-Agenten nur für die Fixrunden derselben Einheit fortsetzen, höchstens zweimal (sein Kontext wächst
  je Runde um 100–200K) — danach frisch, mit Findings und `kontext.md` als Übergabe.
- **Übergaben kompakt:** Findings an Autoren dedupliziert, je Zeile Kategorie, Datei:Zeile, Maßnahme —
  keine Linsen-Rohberichte, keine Verify-Protokolle. Agenten- und Workflow-Rückgaben knapp, Details in Dateien.
- **Sessions:** eine Session je Phase bzw. Impl-Einheit; der Zustand liegt in Dateien (Statuszeilen,
  Häkchen, „Stand“ in `kontext.md`; mitten im Gate zusätzlich die Angaben aus `review-gate.md` 2.4; im
  Arbeitsbaum-Modus liegt beides für ein Issue mit Worktree dort, siehe `wt status`). Ab geschätzt ~200K
  Kontext am nächsten Einheits- bzw. Rundenende übergeben und eine neue Session vorschlagen; über ~300K
  keine neue Einheit beginnen. Im Mandat (`/autonom`) läuft eine Session über alle Phasen weiter und setzt nach
  einer Kontext-Verdichtung bei Mandatsdatei und „Stand“ an.

## Test-Ökonomie

Tests sichern Verhalten ab, keine Codezeilen. Jeder Test kostet Laufzeit in jeder Gate-Kette, Kontext und
Aufwand bei jedem Umbau; ein neuer Test braucht deshalb einen Grund. Testregeln der Projekt-CLAUDE.md gehen vor.
„Einheit“ meint hier die getestete Klasse bzw. das getestete Modul, nicht die Plan-Einheit.

- **Gegenstand:** beobachtbares Verhalten an der Grenze der getesteten Einheit — Ergebnis, Zustand (auch nach
  Abbruch oder Crash), Fehler, Port-Aufrufe und ihre Reihenfolge mit fachlicher Wirkung —, abgeleitet aus
  Akzeptanzkriterien, Verträgen und Fehlerpfaden mit eigener Wirkung. Nicht: interne Zwischenschritte, private Hilfen, Aufrufreihenfolgen ohne
  fachliche Bedeutung, bloßes Durchreichen von Feldern oder Parametern, Standardwerte ohne Vertragsrang.
- **Ein Test je Verhalten:** Varianten desselben Verhaltens parametrisieren. Vor einem neuen Test prüfen, ob
  ein bestehender den Fall per Parameter oder Assertion aufnimmt — dann ihn erweitern.
- **Verdrahtung** (Bootstrap, Composition Root, Fabriken): ein Smoke-Test je Einstiegspunkt über die echte
  Zusammensetzung, kein Test je Abhängigkeit oder Parameter.
- **Wortlaut:** Tests, die Doku, Meldungen oder Quelltext als Text prüfen, nur wo der Wortlaut Vertrag ist
  (normative Doku, Ausgabeformat für Dritte) oder ein Scanner bzw. Leser eine Architektur-, Import-, Projekt-
  oder Doku-Regel durchsetzt (Wächter-Set). Dass eine Ausgabe bestimmte Inhalte nicht enthält (z. B.
  Geheimnisse), ist Verhalten, kein Wortlaut.
- **Wächter** (Tests des Wächter-Sets) fangen versehentliche Verstöße gegen ihre Regel auf den im Projekt
  üblichen Wegen (z. B. direkter Import, Aufruf, Attributzugriff). Absichtliche Umgehung (dynamischer Zugriff
  per `getattr`, `globals` oder `importlib`, Sternimport, Alias- und Zuweisungsketten, Namen als String,
  Introspektion) decken sie erst ab, wenn eine solche Umgehung im Projekt belegt ist oder ein freigegebenes
  Artefakt es mit Begründung verlangt; Code im Diff, der eine Wächter-Regel absichtlich umgeht, ist ein
  Review-Befund nach seiner Wirkung. Kein Pin von Quelltext (wörtlich oder AST-gleich), außer der Wortlaut ist
  Vertrag (z. B. ausgelieferte Migrationen, veröffentlichte Schemas); was sonst in genau dieser Form bleiben
  muss, sichern Verhaltenstests und Review. Braucht eine Regel eine eigene Namens- oder Importauflösung, legt ein freigegebenes Artefakt (Architektur
  oder Impl-Plan) mit Begründung fest, ob eine Linter- bzw. Typprüfer-Regel, das Review oder ein so
  ausgebauter Wächter sie durchsetzt.
- **Regressionsfall zu einem Finding** nur, wenn es ein Fehlverhalten belegt, das unbemerkt zurückkehren
  kann — als Erweiterung eines bestehenden Tests, sonst als neuer Test. Findings zu Gliederung, Benennung oder
  Stil bekommen keinen.
- **Dichte nach Risiko:** Plan-Einheiten mit `[K]` oder `Prüftiefe: L` und sicherheits- oder datenkritischer
  Code testen die Grenz- und Fehlerpfade ihrer kritischen Kanten gründlich; sonst der Hauptpfad und die
  Fehlerpfade mit eigener Wirkung.
- **Testquote (Begründungsschwelle):** Testzeilen je Codezeile netto, gemessen mit
  `pwsh -NoProfile -File "$HOME/.claude/ai-sdlc/tools/testquote.ps1" -Key <KEY>` (Einheit = uncommittete
  Änderungen, Issue = Commits mit dem Key plus Einheit; Abgrenzung von Test- und Produktivcode, Schwelle
  — Standard 2,5 — und Mindestumfang — Standard 30 Testzeilen — in `.ai-sdlc/testquote.json` des Projekts,
  `tools/README.md`). Keine Obergrenze und kein Ziel: Die Schwelle rechtfertigt nie, Tests für
  Akzeptanzkriterien, Verträge oder kritische Kanten wegzulassen, Tests auf weniger Zeilen zu pressen oder
  Bestandstests anzufassen (Punkt „Bestand“). Meldet die Schlusszeile `TESTQUOTE: UEBER` (Einheit und Issue
  samt Einheit über der Schwelle), prüft der Autor vor der Rückgabe seine neuen Tests gegen die Punkte oben
  (zusammenlegen, parametrisieren, streichen), misst erneut und begründet den verbleibenden Überhang: je neuem
  Testfall über Hauptpfad und Fehlerpfade mit eigener Wirkung hinaus das abgesicherte Verhalten
  (Akzeptanzkriterium, Vertrag, kritische Kante oder `Tests:`-Feld des freigegebenen Plans). Jede Rückgabe
  eines Autors mit Code- oder Teständerung nennt die Schlusszeile. Der Plan wählt den Testumfang so, dass das
  Issue unter der Schwelle bleiben kann; mehr nur für Akzeptanzkriterien, Verträge und kritische Kanten, je
  Fall benannt. Die Hauptsession misst bei Rundenbeginn selbst (Prüfpaket, `review-gate.md` 2.1), der Abschluss
  mit `-NurCommits -Bestand` für die Zusammenfassung. Aufräum-Issues sind ausgenommen.
- **Mutationsbefunde** (grün gebliebene Mutationen der Mutationsphase, `review-gate.md` Muster 6) sind
  kritisch/hoch nur, wenn die Mutation Verhalten aus einem Akzeptanzkriterium, einem Vertrag (in Issue,
  Architektur, ADR oder normativer Doku festgelegte Schnittstelle oder Zusicherung) oder einer kritischen
  Kante (Haupt-, Grenz- oder Fehlerpfad) ändert; sonstiges Verhalten nach „Gegenstand“ höchstens
  mittel; Wege, die diese Regeln nicht zu testen verlangen (z. B. absichtliche Umgehung eines Wächters), und
  äquivalente Mutationen niedrig. Geschlossen wird ein Befund zuerst per Assertion oder Parameter in dem
  bestehenden Test, der die Stelle durchläuft.
- **Bestand:** Bestehende Tests nur anpassen, soweit das Issue ihr geprüftes Verhalten oder die genutzte
  Schnittstelle ändert oder entfernt; nie nebenbei löschen, zusammenlegen oder umschreiben — erlaubt sind das
  Erweitern um Fälle und das Korrigieren einer nachweislich falschen oder wirkungslosen Assertion zum selben
  Verhalten. Testballast (Tests gegen die Punkte oben) wird nur in eigenen Aufräum-Issues abgebaut.
  Zusammenlegen oder Umschreiben heißt dort Ersetzen: neue oder erweiterte Tests in vorangehenden
  Plan-Einheiten, das Löschen in einer eigenen Plan-Einheit, die nur löscht und nie gebündelt wird
  (Lösch-Einheit); der Plan nennt je zu löschendem Test jedes Verhalten, das er prüft. Vor der Lösch-Einheit
  läuft auf dem committeten Stand davor die Mutationsphase (`review-gate.md` Muster 6): je Verhalten die
  feinste Mutation, die den zu löschenden Test rot macht, und dieselbe Mutation gegen die verbleibenden Tests
  (zu löschende abgewählt). Welche Tests die Lösch-Einheit löscht, entscheidet der Mensch anhand dieses
  Protokolls (Gate-Ablage); ohne seine Entscheidung wird nichts gelöscht. Der Commit der Lösch-Einheit nennt
  den Protokollordner (relativ zur Gate-Ablage) und die gelöschten Tests.
- **Review:** Testballast in neu hinzugefügten Tests bzw. Testfällen ist mittel/niedrig, in bestehenden Tests
  höchstens niedrig mit Hinweis auf ein Aufräum-Issue. Steht `TESTQUOTE: UEBER` im Prüfpaket, ist jeder neue
  Testfall ohne tragende Begründung mittel, ebenso eine fehlende Begründung; eine Quote unter der Schwelle
  ist weder ein Befund noch ein Freibrief für Testballast. Fehlt einem Wächter die Abdeckung absichtlicher
  Umgehung, ist das höchstens niedrig, außer die Umgehung ist im Projekt belegt oder ein freigegebenes
  Artefakt verlangt sie mit Begründung. Bestehende Tests gelöscht, zusammengelegt oder
  umgeschrieben, ohne dass das Issue ihr Verhalten oder ihre Schnittstelle ändert (die erlaubten Fälle oben
  ausgenommen), ist hoch — außer in der Lösch-Einheit eines Aufräum-Issues für Tests, deren Löschung der
  Mensch anhand des Mutationsprotokolls entschieden hat; im Plan-Review genügen die Verhaltensliste je zu
  löschendem Test und die eigene Lösch-Einheit.

## Freigabe-Prinzip

An jedem Planungs-Gate (Issue, Architektur, Impl-Plan) gibt **der Mensch** explizit frei. Der Agent fragt aktiv nach Freigabe und arbeitet nicht eigenmächtig über ein Gate hinaus.

**Stehende Freigabe (opt-in):** Hat der Mensch sie erteilt (Projekt-CLAUDE.md, gespeicherte
Nutzervorgabe/Memory oder ausdrücklich in der Session), gilt ein Planungsartefakt als freigegeben, sobald das
Review-Gate erfüllt, sein Abschluss (`review-gate.md` Abschnitt 3) durchlaufen ist und keine Entscheidung des
Menschen aussteht (kein offener oder gemeldeter Blocker, kein Fix mit Entscheidungsbedarf, keine offene Meldung
„unklare Herkunft“, kein Fixcheck-Befund ab hoch außerhalb der Fixes): Statuszeile setzen, Prüftiefe, Runden,
Ergebnis, offene Mittel/Niedrig und Vertagtes transparent nennen, committen. Offene Fragen beantwortet immer
der Mensch.

**Mandat (`/autonom <KEY>`, je Aufruf):** Ruft der Mensch den Skill auf, ist das seine ausdrückliche Freigabe,
genau dieses Issue ohne Rückfragen bis zum Abschluss zu bearbeiten. Wo Skills oder Regeln dann eine Freigabe,
Antwort oder Entscheidung des Menschen verlangen, gilt die Zuständigkeitstabelle des Skills
(`~/.claude/skills/autonom/SKILL.md`): Die Session entscheidet und protokolliert, oder sie hält an.
Review-Gates, Gate-Kette, Test- und Scope-Regeln bleiben unverändert. Das Mandat endet mit der Schlusszeile
`AUTONOM: fertig` oder auf Zuruf und ruht an einem Haltepunkt; kein Agent erteilt, erweitert oder verlängert es selbst.

## Status- & Freigabe-Marker (maschinell prüfbar)

Damit der Orchestrator Gates nicht überspringt, hängen Freigabe, offene Fragen und
Projektfortschritt an eindeutigen Textmarkern statt an Interpretation:

- **Freigabe:** Jedes Planungsartefakt trägt genau **eine** Statuszeile. Im Entwurf: `**Status:** Entwurf`.
  Erst nach menschlicher Freigabe (auch als stehende Freigabe oder Mandat) ersetzt der zuständige Skill sie
  durch `**Status:** Freigegeben`.
  „Freigegeben“ = **exakt diese Zeile**, nicht das bloße Vorkommen des Wortes.
- **Offene Fragen:** immer als Checkbox `- [ ]` (nie Freitext). Offene `- [ ]` im Abschnitt „Offene Fragen“ ⇒ Gate gesperrt.
- **Issue-Fortschritt:** Der Projektplan führt je Issue eine Status-Spalte (`offen` → `erledigt`).
  Der Abschluss-Skill setzt sie auf `erledigt`. „Nächstes offenes Issue“ = erste Zeile mit Status ≠ `erledigt`.
  Sind **alle** Issues `erledigt`, ist das Projekt fertig — der Orchestrator terminiert.

## Arbeitsbäume (opt-in)

Enthält die Projekt-CLAUDE.md den Abschnitt `## Arbeitsbäume (ai-sdlc)`, gilt `arbeitsbaeume.md`
(Arbeitsbaum-Modus): Implementierung je Issue im eigenen Worktree auf einem kurzlebigen Branch, Integration
je Einheit (per Plan-Zeile auch erst am Ende) per `wt integrate` (Rebase, eine Gate-Kette, Fast-Forward nach
main); Planung, Abschluss und S-Bugfixes bleiben im Hauptcheckout. Ohne den Abschnitt bleibt alles wie
hier beschrieben.

## Commit-Konvention

- Format: `IS-<NNN>: <kurz, was getan wurde>`
- Ein Commit je freigegebenem Planungsartefakt (Issue / Architektur / Impl-Plan), jeweils mit `kontext.md`.
- Ein Commit je review-gesichertem (Bündel von) Implementierungsschritt(en); im Arbeitsbaum-Modus auf dem
  Issue-Branch, eine Einheit bleibt ein Commit (Nachbesserung per `--amend` vor der Integration). Ausnahme bei
  mehreren Commits auf dem Branch (Integration am Ende): Korrekturen aus einem Konflikt-Review als eigener
  Commit `IS-<NNN>: Konfliktkorrektur`, ein Fix nach rotem Gate als eigener Commit `IS-<NNN>: Gate-Fix`
  (`arbeitsbaeume.md` Abschnitt 2).
- Projektweite Artefakte ohne Issue-Bezug: `PROJEKT: <kurz>`.
- Nur mit expliziter Dateiliste committen (`git commit -m … -- <dateien>`; neue Dateien vorher
  `git add -N -- <datei>`, bei Umbenennung alter und neuer Pfad, keine Verzeichnisse), nie `git add -A` oder
  `commit -a` — in einem geteilten Arbeitsbaum nähmen sie fremde Arbeit mit. Im Arbeitsbaum-Modus über
  `wt commit`; dort zusätzlich Reservierungs-Commits für neue Issue-Nummern (`IS-<NNN>: registriert`).
- **Alle** Commits und das Abhaken im Impl-Plan werden an den `mechaniker`-Sub-Agenten (haiku) delegiert — reine Mechanik, kein teures Modell.
  Im Arbeitsbaum-Modus führt die Hauptsession `git rebase <hauptbranch>`, `rebase --continue`,
  `rebase --abort`, `commit --amend`, `wt integrate` und `wt commit -Gate` selbst aus (`arbeitsbaeume.md`
  Abschnitt 1).

## Abschluss

Nach vollständiger Implementierung + Reviews: kurze **Zusammenfassung** (was wurde getan, Review-Ergebnis
je Phase in einer Zeile) + **Scope-Abgleich** Issue ↔ (Architektur) ↔ Impl-Plan ↔ Implementierung. Nichts
darf umgesetzt sein, das nicht im Issue dokumentiert war. Vertagtes und Nebenfunde bekommen hier ihr Ziel
(„Nebenfunde und Folge-Issues“).
