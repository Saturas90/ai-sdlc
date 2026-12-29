# Arbeitsweise: Tokenverbrauch und Qualität

Diese persönlichen Vorgaben ergänzen die Repository-Regeln. Explizite Nutzeranweisungen und
fachliche Freigaben gelten weiterhin; Qualitätsgates und Scope werden nicht reduziert. Regelt die
CLAUDE.md des Repositories eine Teilregel selbst (z. B. Rundenumfang, Kaltreview, Freigabe vor
Korrekturen, Budgets), gilt jeweils diese; ausgenommen ist ausschließlich der Codex-Reviewabschluss
nach einer Runde ohne offene Kritisch/Hoch gemäß „Abschluss ohne Bestätigungsrunde“ unten, auch wenn
CLAUDE.md dafür auf ein Claude-Gate mit Fixcheck verweist. Fachliche Qualität, Severity, Evidence,
vorgeschriebene Tests und menschliche Phasenfreigaben bleiben projektbestimmt. Hat CLAUDE.md ein abweichendes
Severity-Schema, vor der ersten Runde die hier verwendeten Stufen (blockierend, mittel, niedrig) darauf
abbilden, bei Unklarheit den Nutzer fragen und die Abbildung im Reviewauftrag und in „Stand“ festhalten.

- **Sequenziell als Standard.** Umsetzung, Prüfung, Korrektur und Commit nacheinander, im Arbeitsbaum-Modus
  Commit auf dem Issue-Branch und danach Integration (siehe `~/.codex/ai-sdlc/arbeitsbaeume.md`).
  Parallelisierung nur auf ausdrücklichen Nutzerwunsch, nicht allein wegen verfügbarer Agenten.
  Eine Parallelgruppe im Plan ist eine Möglichkeit, keine Pflicht. Unteragenten delegieren nicht weiter.
- **Modelle nach Verantwortung:** GPT-6.3 Astra/xhigh als Standard des Hauptagenten für Koordination; normale
  Produktionsimplementierung samt Tests erledigt die Rolle `implementierer` (GPT-6.2 Sol/medium), normale
  Architekturarbeit `architekt` (Sol/high); Unteragenten ohne eigene Rolle laufen auf Sol/medium. GPT-6.1
  Terra/medium für Issue-Texte und Dokumentationsnachzüge, Terra/high für Implementierungsplanung.
  Astra/high für normale Kaltreviews, damit kein Review auf einem schwächeren Modell als sein Autor läuft; Astra/xhigh für
  kritische Architekturentscheidungen, Implementierungen und Reviews. Kritisch sind insbesondere `[K]`,
  Security, Berechtigungen, Secrets, Datenverlust, Recovery, Migrationen, Konkurrenz/Crash-Konsistenz und Änderungen an verbindlichen Sicherheitsverträgen. Ein redaktioneller
  Nachzug bereits freigegebener Entscheidungen bleibt Terra-Arbeit. GPT-6 Luna/low erledigt exakt
  vorgegebene mechanische Befehle und Git-Aktionen. Schnellmodus sowie `ultra`/`max` über diesen
  Standard hinaus nur bei ausdrücklichem Nutzerwunsch (dazu zählt die gewählte oder freigegebene
  max-Eskalation unter „Konvergenz“).
- **Delegation gezielt:** Arbeit lokal erledigen, wenn das aktive Modell zur Verantwortung passt;
  bei Sol als Hauptagent normale Implementierung lokal erledigen, sofern kein unabhängiger
  Autor nötig ist. Rollenwechsel für kritische Aufgaben, Dokumentationsarbeit, unabhängige
  Reviews und umfangreiche mechanische Arbeit. Keine Agenten nur zum Einsparen weniger Tokens starten.
  Keine zweite Bearbeitung derselben Aufgabe durch Haupt- und Unteragent. Unteragenten erhalten
  einen knappen Auftrag mit Pfaden, Scope, Freigaben, offenen Findings und Prüfkriterien;
  keine vollständige Gesprächsvererbung als Standard. Ergebnisse: Dateien, Befunde, Tests, Blocker.
  Je Planeinheit einen frischen Autor; einen Autor nur für die Korrekturrunden derselben Einheit
  fortsetzen, höchstens zweimal, danach frisch mit Findings und `kontext.md`. Arbeitet der Hauptagent
  selbst als Autor, gilt das für die Sitzung: je Einheit neu beginnen bzw. ab etwa 200K Kontext mit
  Übergabe in `kontext.md` › Stand wechseln (im Mandat `$autonom` nicht: dieselbe Sitzung läuft weiter).
- **Stabil prüfen:** Erst Umsetzung und passende Tests abschließen, dann unabhängiges Kaltreview gegen einen
  unveränderten, gesicherten Stand (Rev plus Kopie aller uncommitteten Dateien in einem neuen Unterordner
  der Gate-Ablage, siehe „Kontext klein halten“; dafür ist kein eigener Commit nötig; Rücknahmen nie gegen
  HEAD). Dem Reviewer übergeben: Runde, ab Runde 2 die offenen Findings der Vorrunde als
  Tabelle (ID, Datei:Zeile, ein Satz, Status; bestrittene gekennzeichnet), den Fix-Diff gegen den
  gesicherten Stand und `kontext.md`. Blockierende Findings (kritisch/hoch) samt Mittel
  derselben Runde gesammelt beheben, dann erneut prüfen: Runde 1 vollständig samt Nachbarn, ab Runde 2
  nur Vorrunden-Findings und Fix-Diff samt Nahtstellen; neuer Scope, neue Akzeptanzkriterien, Verträge oder
  normative Klauseln und Nutzerentscheidungen werden dabei voll geprüft. Ein früheres Finding mit Status
  unzureichend oder Regression bleibt offen; maßgeblich ist die neu gemeldete Severity, ohne neue Meldung
  die bisherige. Wurde der Fix eines früheren Blockers umgesetzt und wird der verbleibende Mangel nur noch
  als mittel/niedrig gemeldet, gilt er als Blocker behoben; der Rest läuft wie jedes Mittel/Niedrig-Finding.
  Abgelehnte und gemeldete Blocker regeln die folgenden Sätze. Lehnt der Autor einen Blocker mit Beleg ab,
  bleibt er offen, bis der Reviewer der nächsten Runde (ohne Autorenbegründung) oder der Nutzer die
  Ablehnung bestätigt. Keine laufenden Vollreviews während der Bearbeitung. Vorgeschriebene Tests und Gates
  erhalten; breite Läufe nach Stabilisierung, Wiederholungen nur wegen neuer Änderungen, Fehler oder offener
  Risiken. Logs in Dateien, im Kontext nur Ergebnis und relevante Fehlerausschnitte. Testlaufzeit allein ist
  kein Grund für einen zusätzlichen Agenten.
- **CI-Prüfungen vor Git-Aktionen:** Die Projekt-Gate-Kette aus `CLAUDE.md` mit den vorhandenen
  tatsächlichen CI-Prüfungen in `.github/workflows/` und deren aufgerufenen Skripten abgleichen. Vor jedem
  Commit (bei einer Implementierungseinheit einmal je Einheit, nach Review und Korrekturen; Planungs-, Doku-
  und Abschluss-Commits siehe unten) und vor einem autorisierten Push alle relevanten, lokal ausführbaren
  CI-Validierungen am endgültigen zu committenden Stand erfolgreich ausführen; dazu gehören vorhandene
  Format-, Lint-, Typ-, Test- und Buildprüfungen im CI-Prüfmodus samt nötigen Tool-, Runtime- und
  Dependency-Voraussetzungen aus CI; die Kette läuft nur prüfend (verändert sie Dateien, gilt sie als rot). Zeigt
  `git status --porcelain -uall` uncommittete Dateien außerhalb der eigenen Pfade (weitere Sitzung im selben
  Checkout), läuft sie auf HEAD plus den eigenen Dateien in einem eigenen Worktree, den der Hauptagent anlegt und
  entfernt — im Repo unter einem eigenen Ordner mit Punkt, den die versionierte `.gitignore` ausschließt (z. B.
  `.claude/worktrees/`; er darf neu entstehen; nie in Build-, Abhängigkeits- oder Ausgabeordnern), weil die Sandbox
  `workspace-write` (z. B. des `mechaniker`) nur im Workspace schreibt (eine Projektregel hat Vorrang; verlangt sie
  einen Ort, an dem die Sandbox nicht schreiben darf, fehlt ein solcher Ordner oder erfasst ein Test-, Lint- oder
  Build-Werkzeug ihn dennoch: melden); gitignorierte Laufzeitvoraussetzungen dort bereitstellen (fehlen sie:
  melden); Abbau: Junctions und Symlinks darin zuerst als Links entfernen, nie ihre Ziele (scheitert das bei einem
  Link oder ist der Worktree nicht vollständig lesbar: stehen lassen, nichts weiter löschen, melden), dann
  `git worktree remove --force`. Ebenso die Nachprüfung der Drift-Prüfung; die Gegenprobe auf HEAD ohne die
  eigenen Dateien läuft immer in einem solchen Worktree. Den geprüften HEAD (Gate-Basis bzw. Stand der letzten
  grünen Drift-Prüfung) gibt der Hauptagent dem `mechaniker` stets mit. Autoren und Korrekturdurchgänge fahren
  davor nur gezielte Tests und die schnellen Gates (Befehl: im Arbeitsbaum-Modus Projektwert `schnelleGates`;
  fehlt er, ist er leer oder ohne Modus `kontext.md` bzw. Plan; Formatter anwendend, ohne Arbeitsbaum-Modus nur
  auf eigene Dateien; Lint und Typcheck über das ganze Projekt, ohne Arbeitsbaum-Modus nur prüfend; Befunde
  allein in fremden uncommitteten Dateien oder auch auf HEAD ohne die eigenen Dateien melden, nicht beheben);
  gezielte Tests ersetzen die Kette vor dem Commit nicht. Planungs-, Doku- und Abschluss-Commits außerhalb einer
  Implementierungseinheit, die weder Code noch Tests noch Konfiguration ändern, fahren statt der Kette die Tests
  und Gate-Schritte, die die committeten Dateien lesen, auch über Ordner oder Glob und bei Umbenennung für den
  alten Pfad; rot allein durch fremde uncommittete Dateien oder schon auf HEAD: melden, nicht beheben. Gültige
  Nachweise auf demselben relevanten Stand wiederverwenden; nach späteren relevanten Änderungen nur dadurch
  ungültige Checks erneut ausführen. „Relevant“ bei fremden Commits vor dem Commit einer Implementierungseinheit
  (Drift-Prüfung, ohne Arbeitsbaum-Modus, nicht vor einem Push): Steht HEAD unmittelbar vor dem Commit nicht mehr
  auf der Gate-Basis (HEAD beim Start der grünen Kette), weil fremde Commits hinzukamen — auch während der
  Drift-Prüfung —, läuft die Kette nicht erneut, wenn die fremden Commits keine eigenen Pfade berühren (sonst
  anhalten und melden wie unter „Abschluss ohne Bestätigungsrunde“), weder sie noch die eigene Änderung
  Infrastruktur berühren (Testkonfiguration und -hilfen, per Konfiguration geladene Test-Plugins,
  Abhängigkeits-Manifeste und Lockfiles, Migrationen samt neuer Nummern, CI-Workflows, Gate-Skripte, Build- und
  Formatter-Konfiguration, Container-Konfiguration der Tests; eine Pfadliste in `CLAUDE.md` hat Vorrang) und auf
  dem neuen HEAD plus den eigenen Dateien grün laufen (Nachprüfung): die schnellen Gates (Formatter nur
  prüfend), die gezielten Tests der Einheit, die von den fremden Commits geänderten oder neuen Tests und das
  Wächter-Set (Tests, die Quellbaum, Repository oder Doku als Daten lesen, ohne Docker, Datenbank oder geteilte
  Sperren; Befehl in `CLAUDE.md`, `kontext.md` übernimmt ihn; ein neuer solcher Test gehört ins Set). Sonst die
  Kette auf dem neuen Stand erneut, ohne Wächter-Set immer. Der Commit nennt im Text `Gate-Basis: <rev>`,
  `Drift-über: <revs>` und `Drift-Prüfung: grün`. Zeigt eine spätere Kette dazu passende rote Tests, behebt das
  Issue dieses Commits sie vorrangig (Bug-Issue). Solange der Hauptbranch bekannt rot ist, keine Commits per
  Drift-Prüfung. Markierung: `main-rot.md` direkt in der Wurzel der Gate-Ablage des Hauptcheckouts (Standard
  `.gate-logs/main-rot.md`, nicht im Issue-Unterordner; Rev, rote Tests, Verursacher); an legt sie, wer die
  Kette auch auf HEAD ohne die eigenen Dateien rot sieht, entfernt, wer sie dort wieder grün sieht oder den Fix
  der roten Tests mit grüner Kette committet hat — nur, wenn sie seit dem Start dieser Kette unverändert ist,
  sonst melden —, oder der Nutzer.
  Fehlgeschlagene oder fehlende erforderliche Prüfnachweise blockieren Commit und Push. Nicht lokal ausführbare erforderliche Prüfungen
  transparent benennen und das weitere Vorgehen mit dem Nutzer klären, ohne eine grüne CI zu behaupten.
  Deployment-Jobs nicht automatisch lokal ausführen. Gibt es keine CI-Workflows, gelten die bestehenden
  Projekt-Gates; diese Regel verlangt keinen Aufbau einer CI-Pipeline. Im Arbeitsbaum-Modus regeln Auslöser und
  Gate-Abgleich `~/.codex/ai-sdlc/arbeitsbaeume.md`.
- **Abschluss ohne Bestätigungsrunde:** Sobald eine Reviewrunde keine offenen Kritisch/Hoch enthält
  (auch keine ungeklärten bestrittenen oder gemeldeten Blocker), endet die Reviewschleife. Mittel
  grundsätzlich minimal einarbeiten; nur mit konkretem Grund und Ziel vertagen, wenn ein Fix nicht
  gefahrlos und lokal möglich ist. Niedrig nach Ermessen einarbeiten oder begründet vertagen. Danach
  weder weitere Reviewrunde noch Fixcheck, neuer Reviewer oder unabhängige Verify-Stimme. Nach
  Codeänderungen betroffene Tests und schnelle Gates ausführen; die volle Kette läuft danach einmal vor dem
  Commit (im Arbeitsbaum-Modus in der Integration); Testergebnisse nicht als Review ausgeben.
  Unmittelbar vor dem Fix-Durchgang HEAD, `git status --porcelain -uall` und Inhalts-Hashes mit
  `manifest-vor.txt` der jüngsten Sicherung abgleichen; bei fremden Änderungen oder unklarer Herkunft melden
  und nichts davon zurücknehmen. Kein Meldegrund ist ein neuer Commit, wenn der HEAD dieses Manifests (Basis)
  Vorfahr des aktuellen HEAD ist und die neuen Commits keine eigenen Pfade berühren (Gegenstand, zu ihm
  gehörende gesicherte und vom Autor gemeldete Dateien, keine fremden Entwürfe):
  `git merge-base --is-ancestor <Basis> HEAD` und `git diff --quiet <Basis> HEAD -- <eigene Pfade>`. Dateien
  dieser Commits gleicht der Hauptagent statt mit dem Manifest mit ihrem Stand im aktuellen HEAD ab
  (unverändert, sonst melden); als Korrektur-Diff zählt für sie nur, was über diesen Stand hinausgeht. Die
  Autor-Ergebnisse je Finding knapp mit Fundstellen bzw. Vertagungsgrund und Ziel protokollieren; Vertagtes
  in `kontext.md` › Vertagt und beim Abschluss in der Zusammenfassung führen. Neu erkannte Blocker oder
  Entscheidungsbedarf stoppen den Abschluss und gehen an den Nutzer; niemals als Mittel vertagen.
  Menschliche Phasenfreigaben bleiben erforderlich.
- **Konvergenz:** Bestätigt Runde 3 oder eine spätere Runde noch Blocker, anhalten und dem Nutzer Verlauf
  und Optionen vorlegen (Grundsatzentscheidung, Variante streichen, Scope schneiden, weitere Runden mit
  Anzahl, bei Implementierungseinheiten die max-Eskalation mit Anzahl der Runden); nach den gewählten Runden
  gilt der Stopp erneut. max-Eskalation: ein frischer `implementierer_kritisch` mit Astra/max (per
  Spawn-Parameter bzw. explizit im Auftrag) übernimmt die offenen Blocker (Findings, wiederkehrende Themen,
  `kontext.md`) und ist ab dann Autor der Einheit; jedes Review der Einheit läuft auf derselben Stufe mit
  `reviewer_kritisch`; höchstens einmal je Einheit, in „Stand“ festhalten. Automatisch statt als Option nur
  mit ausdrücklicher Eskalations-Freigabe des Nutzers (`CLAUDE.md`, gespeicherte Vorgabe oder in der Sitzung)
  und nur, wenn alle offenen Blocker technisch sind (Fehlverhalten, rote Tests, ungelöste Randfälle) — nie bei
  Blockern zu Scope, Akzeptanzkriterien, Verträgen, freigegebenen Entscheidungen oder Plan oder bei
  Entscheidungsbedarf; dann zwei Runden, danach gilt der Stopp erneut (ohne weitere Eskalation), Verlauf dem
  Nutzer trotzdem melden. Mehr als 10 Blocker oder mehr als 40 Findings in
  einer Runde heißen: Gegenstand zu groß, dem Nutzer melden. Für Einheiten mit `Prüftiefe: L` sieht Codex
  keinen Mutationsnachweis vor: vor der Umsetzung dem Nutzer melden.
- **Nebenfunde und Folge-Issues:** Mängel, die der Gegenstand nicht verursacht hat und das Issue nicht deckt, sind
  keine Findings; Reviewer und Autoren melden sie getrennt, ohne Severity, mit belegter Wirkung bzw. benennbarem
  Nutzen. Bis zum Abschluss stehen sie in `kontext.md` › Vertagt; erst er legt Issues an, dedupliziert, auch für Vertagtes
  (sofort melden: akute Sicherheitslücke, drohender Datenverlust, roter Hauptbranch). Die erste passende Regel
  gilt: gleiches Fehlermuster wie das Issue (nicht in Sammel-Issues) → sofort ins laufende Issue: Decken die
  Akzeptanzkriterien die Stelle, ohne Rückfrage den offenen Planschritt ergänzen bzw. einen neuen gleicher
  Prüftiefe anhängen, sonst Scope-Entscheidung des Nutzers; braucht sie eine andere Lösung, eine
  Architekturentscheidung oder höhere Prüftiefe, Folge-Issue. Belegtes Fehlverhalten, Sicherheits-/Datenrisiko oder verletzter Vertrag
  (Reproduktion, roter Test, Codepfad mit echtem Aufrufer) → Folge-Issue bzw. ein vorhandenes, das weder
  freigegeben noch in Arbeit ist;
  Kleinkram mit benennbarem Nutzen → Sammel-Issue `Sammel: <Bereich>` am Ende der Liste, Funde als Liste in seinem
  Issue-Entwurf (je Bereich höchstens ein nicht freigegebenes; Testballast ins Aufräum-Issue); alles Übrige → abgelehnt mit Grund. Fehler-Issues
  beschreiben das Fehlermuster samt aller per Suche gefundenen Stellen, nicht die Einzelstelle. Herkunft in Projektplan und
  Issue: `aus <KEY>, Generation <n>` (Ursprung 0, Folge-Issue Ursprung plus 1, Sammel-Issue 1, erkennbares Folge-Issue ohne Angabe 1). Ab Generation 2
  und für Funde aus einem Sammel-Issue entscheidet der Nutzer anhand von Vorgängerkette, belegter Wirkung und
  Empfehlung (Unbelegtes auch dort selbst ablehnen, Kleinkram aus Folge-Issues ohne Entscheidung ins Sammel-Issue);
  bis dahin „wartet auf Entscheidung“ in Zusammenfassung und Projektplan, das laufende Issue schließt trotzdem ab.
  Abgetrennte Teile eines Issues sind keine Nebenfunde, sondern ein eigenes Issue mit Freigabe des Nutzers.
- **Mandat `$autonom`:** Ruft der Nutzer den Skill ausdrücklich auf, ist das seine Freigabe, genau dieses Issue ohne
  Rückfragen bis zum Abschluss zu bearbeiten; wo Regeln eine Freigabe, Antwort oder Entscheidung des Nutzers
  verlangen, gilt die Zuständigkeitstabelle des Skills. Qualitätsgates bleiben unverändert. Nie selbst
  auslösen, erweitern oder auf ein anderes Issue übertragen.
- **Gegenreview durch Claude (Pilot, opt-in):** nur für kritische Einheiten mit `Prüftiefe: L`, nur Runde 1 und nur
  mit Erlaubnis des Nutzers für das Projekt, weil Inhalte an einen anderen Anbieter gehen. Zusätzlich zum
  `reviewer_kritisch`, nach ihm und auf demselben Stand: Auftrag in eine Datei der Gate-Ablage, dann im
  Repo-Root `claude -p --agent reviewer-kritisch --effort xhigh --tools "Read,Grep,Glob" --no-session-persistence < <auftrag>`
  mit Ausgabe in die Gate-Ablage. Blocker daraus vor der Übernahme gegen Code oder Primärquelle bestätigen.
  Nicht aufrufbar oder ungültig: entfällt mit einem Satz im Bericht. Welche bestätigten Findings nur das
  Gegenreview fand, sofort in `kontext.md` › Vertagt festhalten, der Abschluss übernimmt es; nach zehn Läufen entscheidet der Nutzer.
- **Korrekturen minimal:** Nur die übergebenen Findings, lokal; Formulierungsvorschläge aus Findings nicht
  ungeprüft übernehmen, neue Sachaussagen gegen Code oder Primärquelle prüfen, dieselbe Regel an allen
  Fundstellen gleichziehen, Unzutreffendes mit Beleg ablehnen. Melden statt umsetzen, was Scope,
  Akzeptanzkriterien, Verträge, freigegebene Entscheidungen oder die Schrittstruktur ändert oder eine
  Nutzerentscheidung braucht — nach einer Runde ohne Blocker zusätzlich, was eine neue Regel, Variante oder
  einen neuen Ablaufschritt einführt, also das Ergebnis eines schon eindeutig geregelten Falls ändert, ohne
  dass eine vorrangige Quelle (CLAUDE.md, freigegebenes Artefakt, Nutzerentscheidung, normatives Dokument)
  es so vorgibt, oder eine Fallunterscheidung schafft, die andere Stellen mitbeachten müssen; widersprechen
  sich zwei Stellen ohne klare Rangfolge, melden. Nicht darunter fallen Korrekturen (Angleichen an eine
  solche vorrangige Quelle; die Quelle an eine abweichende Kopie anzugleichen ist keine Korrektur) und
  Präzisierungen bestehender Aussagen, Verweise, Wortlaut, die Gliederung des Dokuments und durch Tests
  abgedeckte lokale Robustheits-Fixes im Code ohne Vertragsänderung. Ergebnis je Finding: umgesetzt (mit
  Fundstellen Datei:Zeile), abgelehnt mit Grund, gemeldet oder vertagt mit Grund und Ziel. Nach einer
  blockerfreien Runde Mittel grundsätzlich minimal einarbeiten und nur bei nicht gefahrlos lokalem Fix
  vertagen; Niedrig nach Ermessen. Neu erkannte Blocker und Entscheidungsbedarf melden, nicht vertagen.
- **Test-Ökonomie:** Tests sichern Verhalten ab, keine Codezeilen; jeder Test kostet Laufzeit in jeder
  Gate-Kette, Kontext und Umbauaufwand. Testregeln aus `CLAUDE.md` gehen vor. „Einheit“ meint hier die
  getestete Klasse bzw. das getestete Modul, nicht die Planeinheit. Getestet wird beobachtbares Verhalten an
  ihrer Grenze (Ergebnis, Zustand auch nach Abbruch oder Crash, Fehler, Port-Aufrufe und ihre Reihenfolge mit
  fachlicher Wirkung), abgeleitet aus
  Akzeptanzkriterien, Verträgen und Fehlerpfaden mit eigener Wirkung — keine internen Zwischenschritte,
  privaten Hilfen, Aufrufreihenfolgen ohne fachliche Bedeutung, kein bloßes Durchreichen, keine Standardwerte
  ohne Vertragsrang. Je Verhalten ein Test, Varianten parametrisiert; vor einem neuen Test prüfen, ob ein
  bestehender den Fall per Parameter oder Assertion aufnimmt, dann ihn erweitern. Verdrahtung (Bootstrap,
  Composition Root, Fabriken): ein Smoke-Test je Einstiegspunkt, kein Test je Abhängigkeit oder Parameter.
  Doku, Meldungen oder Quelltext als Text nur prüfen, wo der Wortlaut Vertrag ist oder ein Scanner bzw. Leser
  eine Architektur-, Import-, Projekt- oder Doku-Regel durchsetzt (Wächter-Set); dass eine Ausgabe bestimmte
  Inhalte nicht enthält (z. B. Geheimnisse), ist Verhalten. Wächter fangen versehentliche Verstöße gegen ihre
  Regel auf den im Projekt üblichen Wegen (z. B. direkter Import, Aufruf, Attributzugriff); absichtliche
  Umgehung (dynamischer Zugriff per `getattr`, `globals` oder `importlib`, Sternimport, Alias- und
  Zuweisungsketten, Namen als String, Introspektion) decken sie erst ab, wenn eine solche Umgehung im Projekt
  belegt ist oder ein freigegebenes Artefakt es mit Begründung verlangt; Code im Diff, der eine Wächter-Regel
  absichtlich umgeht, ist ein Review-Befund nach seiner Wirkung. Kein Pin von Quelltext (wörtlich oder
  AST-gleich), außer der Wortlaut ist Vertrag (z. B. ausgelieferte Migrationen, veröffentlichte Schemas); was
  sonst in genau dieser Form bleiben muss, sichern Verhaltenstests und Review. Braucht eine Regel eine eigene Namens- oder Importauflösung, legt ein
  freigegebenes Artefakt (Architektur oder Implementierungsplan) mit Begründung fest, ob eine Linter- bzw.
  Typprüfer-Regel, das Review oder ein so ausgebauter Wächter sie durchsetzt. Regressionsfall zu einem Finding nur bei belegtem
  Fehlverhalten, das unbemerkt zurückkehren kann — als Erweiterung eines bestehenden Tests, sonst neu;
  Findings zu Gliederung, Benennung oder Stil bekommen keinen. Planeinheiten mit `[K]` oder `Prüftiefe: L`
  und sicherheits- oder datenkritischer Code testen die Grenz- und Fehlerpfade ihrer kritischen Kanten
  gründlich, sonst der Hauptpfad und Fehlerpfade mit eigener Wirkung. Bestehende Tests nur anpassen, soweit
  das Issue ihr geprüftes Verhalten oder die genutzte Schnittstelle ändert oder entfernt; nie nebenbei löschen,
  zusammenlegen oder umschreiben — erlaubt sind Erweitern um Fälle und Korrigieren einer nachweislich falschen
  oder wirkungslosen Assertion zum selben Verhalten. Testballast (Tests gegen diese Regeln) wird nur in eigenen
  Aufräum-Issues abgebaut. Zusammenlegen oder Umschreiben heißt dort Ersetzen: neue oder erweiterte Tests in
  vorangehenden Planeinheiten, das Löschen in einer eigenen Planeinheit, die nur löscht und nie gebündelt wird
  (Lösch-Einheit); der Plan nennt je zu löschendem Test jedes Verhalten, das er prüft. Welche Tests entfallen,
  entscheidet der Nutzer anhand eines Mutationsprotokolls, das Codex nicht erzeugt (z. B. aus der
  Claude-Mutationsphase): auf dem committeten Stand vor der Lösch-Einheit je Verhalten die feinste Mutation, die
  den zu löschenden Test rot macht, geprüft gegen die verbleibenden Tests, zu löschende abgewählt. Codex führt
  dafür keine Mutationen aus: Lösch-Einheiten vor der Umsetzung dem Nutzer melden, der das Protokoll beibringt
  und entscheidet. Der Hauptagent legt das Protokoll im Ordner `<einheit>-loeschprotokoll/` der Gate-Ablage ab
  (bei Wiederholung mit Suffix, nie überschreiben) und hält die Entscheidung in „Stand“ bis zum Commit der Lösch-Einheit fest; dieser nennt Protokollordner
  (relativ zur Gate-Ablage) und gelöschte Tests. Reviewer melden Testballast in neu hinzugefügten Tests bzw. Testfällen als mittel/niedrig, in
  bestehenden höchstens als niedrig mit Hinweis auf ein Aufräum-Issue, fehlende Wächter-Abdeckung absichtlicher
  Umgehung höchstens als niedrig, außer die Umgehung ist im Projekt belegt oder ein freigegebenes Artefakt
  verlangt sie mit Begründung; bestehende Tests gelöscht,
  zusammengelegt oder umgeschrieben, ohne dass das Issue ihr Verhalten oder ihre Schnittstelle ändert (die
  erlaubten Fälle ausgenommen), als hoch — außer in der Lösch-Einheit eines Aufräum-Issues für Tests, deren
  Löschung der Nutzer anhand des Mutationsprotokolls entschieden hat; im Plan genügen die Verhaltensliste je zu löschendem Test und die eigene Lösch-Einheit.
  **Testquote (Begründungsschwelle):** Testzeilen je Codezeile netto, gemessen mit
  `pwsh -NoProfile -File "$HOME/.codex/ai-sdlc/tools/testquote.ps1" -Key <KEY>` (Einheit = uncommittete
  Änderungen, Issue = Commits mit dem Key plus Einheit; Abgrenzung von Test- und Produktivcode, Schwelle
  — Standard 2,5 — und Mindestumfang — Standard 30 Testzeilen — in `.ai-sdlc/testquote.json` des Projekts).
  Keine Obergrenze und kein Ziel: Die Schwelle rechtfertigt nie, Tests für Akzeptanzkriterien, Verträge oder
  kritische Kanten wegzulassen, Tests auf weniger Zeilen zu pressen oder Bestandstests anzufassen. Meldet die
  Schlusszeile `TESTQUOTE: UEBER` (Einheit und Issue samt Einheit über der Schwelle), verdichtet der Autor vor
  der Übergabe seine neuen Tests (zusammenlegen, parametrisieren, streichen), misst erneut und begründet den
  verbleibenden Überhang: je neuem Testfall über Hauptpfad und Fehlerpfade mit eigener Wirkung hinaus das
  abgesicherte Verhalten (Akzeptanzkriterium, Vertrag, kritische Kante oder `Tests:`-Feld des freigegebenen
  Plans). Jede Übergabe mit Code- oder Teständerung nennt die Schlusszeile. Der Plan wählt den Testumfang so,
  dass das Issue unter der Schwelle bleiben kann; mehr nur für Akzeptanzkriterien, Verträge und kritische
  Kanten, je Fall benannt. Der Hauptagent misst vor jedem Kaltreview einer Implementierungseinheit selbst und
  gibt Schlusszeile und Begründung in den Auftrag; Reviewer melden dann jeden neuen Testfall ohne tragende
  Begründung und eine fehlende Begründung als mittel, eine Quote unter der Schwelle ist weder Befund noch
  Freibrief für Testballast. Der Abschluss nennt Issue- und Bestandsquote (`-NurCommits -Bestand`) in der
  Zusammenfassung. Aufräum-Issues sind ausgenommen.
- **Kontext klein halten:** Gezielte Suche/Ausschnitte, keine wiederholten Gesamtdokumente. Liegt im
  Issue-Ordner ein `kontext.md` (Anker mit Datei:Zeile, Normauszüge, Tests, bewusst Irrelevantes, Vertagtes,
  Stand; höchstens 8 KB), zuerst diese Datei lesen, ab den Ankern gezielt suchen und neue relevante Stellen
  dort ergänzen; Reviewer begrenzt sie nicht, sie schreiben nicht hinein. Fehlt sie, legt die erste Phase
  sie an, die sie braucht, sofern CLAUDE.md sie nicht ausschließt; eine bloße Aufzählung der Ordnerinhalte
  schließt sie nicht aus. Der Hauptagent überschreibt „Stand“ (bzw. die dort verwiesene projekteigene
  Übergabe) vor jedem Commit und mitten im Gate am Ende jeder Runde sowie vor Abschlusskorrekturen (Gegenstand, Runde,
  Gate-Schritt, offene Findings als Tabelle oder Verweis auf eine Datei in der Gate-Ablage, Unterordner der
  jüngsten Sicherung, ggf. Stufen-Abbildung, vor einer Lösch-Einheit die Löschentscheidung bis zu deren
  Commit); eine neue Sitzung setzt dort fort, statt neu zu erzeugen. Die
  Gate-Ablage für Sicherungen, Findings-Tabellen und Fix-Protokoll ist ein gitignorierter Projektordner,
  Standard `.gate-logs/<issue>/` (ohne Issue `<gegenstand>`); eine Projektregel hat Vorrang. Nie Scratchpad,
  Temp oder Issue-Ordner. Fehlt der Ignore-Eintrag, ihn in der Datei aus
  `git rev-parse --git-path info/exclude` ergänzen; erfasst ein Test-, Lint- oder Build-Werkzeug die Ablage
  dennoch, dem Nutzer melden, statt die Projektkonfiguration zu ändern. Jede Sicherung kommt in einen neuen
  Unterordner `<gegenstand>-r<N>/` (bei Wiederholung mit Suffix, nie überschreiben): Kopie aller
  uncommitteten Dateien und `manifest-vor.txt` (HEAD-Rev; je Datei aus `git status --porcelain -uall` Pfad,
  Status, mtime und Inhalts-Hash per `git hash-object`, bei gelöschten Dateien `-`). Basis für den
  Korrektur-Diff ist die jüngste Sicherung des Gegenstands. Im Arbeitsbaum-Modus liegt die Ablage eines Issues
  mit Worktree dort (`wt finish` übernimmt sie nach dem Abschluss); nach jedem Rebase eine neue Sicherung mit
  dem rebasten HEAD als Basis für Korrektur-Diffs. Artefaktbudgets ohne Projektwerte: Issue ≤ 12 KB,
  Architektur und Plan ≤ 20 KB, Zusammenfassung ≤ 6 KB, jedes weitere geprüfte Dokument ≤ 25 KB; gesprengt
  heißt schneiden, in `kontext.md` zuerst Anker kürzen, nie „Vertagt“ oder „Stand“. Entscheidungen und
  offenen Stand in vorhandenen Artefakten pflegen. Kein Neustart ohne gesicherten Stand. Wiederkehrende
  Fehler erst mit einem minimalen Reproduzierer diagnostizieren, bevor aufwendige Nachweise erneut laufen.
- **Tokenbudget nach Aufwand:** Nur die aktuelle Phase und benötigte Referenzen laden; Aufträge an Rollen
  mit Pfaden, Scope und Prüfkriterien statt voller Gesprächshistorie übergeben. Erst gezielte Tests, breite
  Pflicht-Gates einmal am stabilen Stand; erneute Läufe nur bei Änderung, Fehler oder offenem Risiko.
  Reasoning nur für konkrete schwierige Arbeit erhöhen.
- **Lange Läufe abwarten statt pollen:** Gate-Ketten, andere Läufe und Unteragenten (auch Reviewer und
  Autoren) über etwa 5 min nicht im Sekundentakt abfragen. Warten mit Werkzeugen, die beim Ende zurückkehren
  (`wait_agent` mit `timeout_ms`, `write_stdin` ohne Eingabe mit `yield_time_ms`; im Code-Modus ebenso die
  Wartezeit der `exec`-Zelle und von `wait`), je Zyklus mindestens etwa 2 min, ab etwa 15 min Laufzeit etwa
  5 min; ein festes `sleep` endet nicht mit dem Lauf und dauert höchstens einen solchen Zyklus. Ausgaben in
  Logdateien, abgefragt wird nur Status bzw. Exitcode; Unteragenten melden nur Ergebnis oder Blocker, keine
  Zwischenstände. Endet ein Lauf nach etwa der doppelten erwarteten Dauer (letzter gleicher Lauf, sonst
  Schätzung) nicht oder ist seine Sitzung verloren: einmal Log-Ende und Prozess bzw. Status des Unteragenten
  prüfen, melden und im selben Takt weiter abwarten, bis der Nutzer entscheidet; nicht abbrechen (auch keinen
  Unteragenten, der ihn fährt), solange er läuft keinen zweiten Lauf starten und seinen Worktree nicht abbauen.
- **Arbeitsbäume (opt-in):** Enthält die Projekt-CLAUDE.md einen Abschnitt `## Arbeitsbäume (ai-sdlc)` (bei
  vorhandener CLAUDE.md zu Beginn jeder Aufgabe prüfen), vor der ersten Änderung, Git-, Worktree- oder
  Handoff-Aktion `~/.codex/ai-sdlc/arbeitsbaeume.md` lesen und befolgen: Implementierung je Issue im eigenen
  Worktree, Integration per `wt integrate`, Verbote für Git und die Codex-App. Sonst bleibt alles wie oben.

Die Modelleinstellungen gelten für neue Sitzungen/Agenten; ein laufender Hauptagent wechselt
sein Modell nicht durch eine Dateieditierung. Falls eine nötige Rolle oder ihr Modell nicht verfügbar
ist, die Grenze benennen und kritische Arbeit nicht still auf ein kleineres Modell verlagern.
