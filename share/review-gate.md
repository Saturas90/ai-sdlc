# Review-Gate — Ablauf

Von jeder Phase verwendet. Kategorien-Definitionen: Severity-Schema der Projekt-CLAUDE.md, falls
vorhanden, sonst `konventionen.md`; weicht das Projektschema ab, bildet die Hauptsession vor Runde 1 alle hier
verwendeten Stufen darauf ab (Blocker = „blockierend“ des Projekts, mittel, niedrig) und fragt bei unklarer
Abbildung den Menschen; die Abbildung gehört ins Prüfpaket und in den „Stand“, Reviewer melden in den
Stufen des Projekts. Regelt die Projekt-CLAUDE.md
Teile des Ablaufs selbst (z. B. Rundenumfang, Kaltreview, Freigabe vor Korrekturen), gilt jeweils diese
Teilregel; alles Übrige hier gilt weiter. Abschnitte 1–5 gelten immer, Abschnitt 6 nach einem
Rebase-Konflikt im Arbeitsbaum-Modus (`arbeitsbaeume.md`), Abschnitt 7 nur, wenn der Mensch das Gegenreview
erlaubt hat; die Workflow-Muster nur bei Prüftiefe M/L lesen —
bei einem bestrittenen Blocker in Stufe S auch Muster 1 und 3, vor der Lösch-Einheit eines Aufräum-Issues
Muster 6.

## 1. Prüftiefe (vor Runde 1 festlegen)

| Stufe | Gegenstand | Form |
|-------|------------|------|
| **S** | Projektplan, Issue, Impl-Plan ohne `[K]`, normale Impl-Einheit, Zusammenfassung | **ein** Reviewer-Spawn je Runde, kein Workflow, kein Verify (Ausnahme: bestrittener Blocker, Abschnitt 2) |
| **M** | Architekturplan, Impl-Plan mit `[K]`, `[K]`-Einheit | Workflow: höchstens 2 Linsen + Verify der Blocker (Muster 2–5) |
| **L** | Einheit mit `Prüftiefe: L` im freigegebenen Impl-Plan (Sicherheit, Datenverlust, Migration, Recovery; schließt `[K]` ein) oder auf ausdrücklichen Wunsch des Menschen | Workflow: höchstens 4 Linsen + Verify + Mutationsphase (Muster 6, ab Runde 2 nur Delta); ohne Code und Tests entfällt sie mit Begründung per `log()` |

Reviewer nach Gegenstand, nie schwächer als der erzeugende Sub-Agent (Modell **und** Effort):
Architekturplan oder ADR im Gegenstand → `reviewer-architektur` (opus, xhigh), auch in Stufe S; `[K]`,
`Prüftiefe: L` oder sicherheits-/datenkritischer Inhalt → `reviewer-kritisch` (opus, high); sonst
`reviewer` (sonnet, high). Einheiten von `implementierer-kritisch` (opus, xhigh) prüft `reviewer-kritisch` mit
`effort: xhigh`, nach einer max-Eskalation (Abschnitt 4) mit `effort: max`, auch eine vorher normale Einheit —
jeder Spawn zur Einheit (Reviewer, Linsen, Stimmen, Fixcheck, Rebase-Review) mit explizitem `effort`-Parameter
im Agent-Tool bzw. `agent()`. Die Mutationsphase (`mutations-pruefer`) bleibt bei xhigh: Sie misst die
Testwirksamkeit, nicht die Lösung des Autors.
Erzeugnisse der Hauptsession (Projektplan, Zusammenfassung) prüft `reviewer`.
Haiku reviewt nie. Eine höhere Stufe als die Tabelle nur mit Begründung im Chat bzw. per `log()` —
allgemeine Gründlichkeitsvorgaben heben die Stufe nicht an.

## 2. Runde

1. **Prüfpaket** übergeben statt Gesprächsverlauf: Gegenstand (Pfade bzw. Diff-Bereich) mit Rev (HEAD bei
   Rundenbeginn), Runde, Bezug (Issue mit AK-IDs, ggf. Architektur/Plan-Schritte), `kontext.md`, Nachbarn,
   gegen die der Gegenstand Annahmen trifft, freigegebene Entscheidungen (nicht neu verhandeln); bei
   Impl-Einheiten die Schlusszeile `TESTQUOTE:` (bei Rundenbeginn von der Hauptsession gemessen,
   `konventionen.md` › Test-Ökonomie › Testquote) samt Begründung des Autors; ab Runde 2
   die offenen Findings der Vorrunde als Tabelle (ID, Datei:Zeile, ein Satz, Status) und den Fix-Diff gegen den
   gesicherten Stand der Vorrunde. Für den Fixcheck statt Vorrunden-Tabelle und Vorrunden-Fix-Diff: die eingearbeiteten
   Findings der Runde mit ID, das Fix-Protokoll mit Fundstellen je ID und den Fix-Diff gegen den gesicherten
   Stand; Bezug, `kontext.md`, Nachbarn und freigegebene Entscheidungen bleiben im Paket. Keine Rohberichte.
2. **Bewerten** (bestätigte Findings, ohne Verify die gemeldeten; Dubletten erst nach dem Urteil
   zusammengefasst):
   - ≥ 1 kritisch/hoch → geprüften Stand sichern (Punkt 5), dann Korrektur durch den Erzeuger: Blocker und
     Mittel der Runde, Niedrig nach Ermessen, als deduplizierte Liste (Kategorie, Datei:Zeile, Maßnahme);
     Regeln: „Korrektur nach Review“ in `konventionen.md`. Dann nächste Runde (Abschnitt 4). Das Artefakt
     **nicht** komplett neu erzeugen.
   - nur mittel/niedrig → **Gate erfüllt** → Abschnitt 3.
   - **Nebenfunde** (eigene Liste der Reviewer, ohne Severity) zählen nicht für das Gate: „gleiches Fehlermuster“
     sofort behandeln, alles andere nach `kontext.md` › Vertagt (`konventionen.md` › Nebenfunde und Folge-Issues).
   - Ein Vorrunden-Blocker mit Status unzureichend oder Regression bleibt offen und zählt für das Gate mit;
     maßgeblich ist die neu gemeldete Severity des verbleibenden Mangels (in M/L nach Verify), ohne neue Meldung
     die bisherige. Wurde sein Fix umgesetzt (Fix-Protokoll) und ist der Rest nur noch mittel/niedrig oder
     widerlegt Verify die Neumeldung, gilt er als Blocker behoben; der Rest läuft wie jedes
     Mittel/Niedrig-Finding. Bestrittene und gemeldete Blocker regelt der nächste Punkt.
   - **Bestrittener Blocker:** Bestreitet der Erzeuger einen Blocker mit Beleg, prüfen ihn Stimmen nach
     Muster 3 — auch in Stufe S, ohne Beleg und Urteil des Erzeugers; das Ergebnis bestimmt Muster 3
     (widerlegt erst, wenn zwei Stimmen widerlegen). Einen schon per Verify bestätigten Blocker kippt nur der
     Mensch. Ein gemeldeter Blocker-Fix (Scope, Vertrag, Entscheidung) bleibt offener Blocker, bis der Mensch
     entschieden hat; von sich aus vertagt die Session Blocker nie.
3. **Vollständigkeit:** Ist ein Reviewer, eine Linse oder der Fixcheck ausgefallen oder ohne gültiges
   Ergebnis zurückgekommen, gibt es dafür kein Urteil — einmal wiederholen, sonst abbrechen und dem Menschen
   melden. Ein fehlendes Review ist nie „keine Findings“. Ausgefallene Verify-Stimmen regelt Muster 3 (das
   Finding hält).
4. **Session-Wechsel mitten im Gate:** Am Ende jeder Runde und vor Diff-Abgleich bzw. Fixcheck schreibt die Hauptsession
   „Stand“ in `kontext.md` (bzw. die dort verwiesene projekteigene Übergabe-Ablage): Gegenstand, Prüftiefe,
   Runde, Gate-Schritt (Review / Korrektur / Diff-Abgleich / Fixcheck), offene Findings (als Tabelle oder Verweis auf eine
   Datei in der Gate-Ablage), Unterordner der jüngsten Sicherung, in Stufe L die Ordner der
   Mutationsergebnisse (Muster 6), vor einer Lösch-Einheit die Löschentscheidung (bleibt bis zu deren
   Commit), ggf. die Stufen-Abbildung und die max-Eskalation (ab Runde, gewählte Runden, Freigabe-Grundlage). Eine neue Session
   setzt dort fort, statt den Entwurf neu zu erzeugen (im Arbeitsbaum-Modus: Fortsetzung nach
   `arbeitsbaeume.md` Abschnitt 2).
5. **Gate-Ablage und Sicherung:** Sicherungen, Findings-Tabellen und Fix-Protokoll liegen in einem
   gitignorierten Projektordner, Standard `.gate-logs/<issue>/` (ohne Issue `<gegenstand>`); eine Projektregel
   hat Vorrang. Nie Scratchpad, Temp oder Issue-Ordner (das Sicherungsverzeichnis der Mutationsphase regelt
   Muster 6). Fehlt der Ignore-Eintrag, ihn in der Datei aus `git rev-parse --git-path info/exclude` ergänzen;
   erfasst ein Test-, Lint- oder Build-Werkzeug die Ablage dennoch, dem Menschen melden, statt die
   Projektkonfiguration zu ändern. Jede Sicherung kommt in einen neuen Unterordner `<gegenstand>-r<N>/` (bei
   Wiederholung mit Suffix, nie überschreiben): Kopie aller uncommitteten Dateien und `manifest-vor.txt`
   (HEAD-Rev; je Datei aus `git status --porcelain -uall` Pfad, Status, mtime und Inhalts-Hash per
   `git hash-object`, bei gelöschten Dateien `-`). Basis für Fix-Diff und Rücknahmen ist die jüngste Sicherung
   des Gegenstands, nie HEAD. Im Arbeitsbaum-Modus gibt der Projektwert `gateAblage` den Ordner vor (Standard
   `.gate-logs`); die Ablage liegt im Issue-Worktree (`wt start` legt sie an und ignoriert sie), `wt finish`
   übernimmt sie nach dem Abschluss in den Hauptcheckout. Nach einem Rebase im Worktree (auch durch
   `wt integrate` vor einem roten Gate) beginnt eine neue Sicherung mit dem rebasten HEAD; Fix-Diffs nur gegen
   sie.

## 3. Abschluss nach einer Mittel/Niedrig-Runde — keine Bestätigungsrunde

Die Review-Schleife endet mit der Runde, die nur noch mittel/niedrig liefert:
1. Geprüften Stand sichern (Abschnitt 2, Punkt 5); `manifest-vor.txt` ist der Parallel-Check vor dem
   Fix-Durchgang: Zeigt es außerhalb der Ablage-Dateien (Punkt 2 dieses Abschnitts) eine Änderung nach Beginn
   der Runde oder einen neuen Commit, arbeitet eine andere Session im selben Arbeitsbaum — vor dem
   Fix-Durchgang dem Menschen melden. Kein Meldegrund ist ein neuer Commit, wenn die Basis (HEAD bei
   Rundenbeginn, im Prüfpaket als Rev festgehalten; beim Fixcheck nach rotem Gate der HEAD der neuen
   Sicherung) Vorfahr des HEAD in `manifest-vor.txt` ist und die neuen Commits keine eigenen Pfade berühren
   (Gegenstand, die zum Gegenstand gehörenden gesicherten Dateien und vom Erzeuger gemeldete Dateien — nicht
   Entwürfe anderer Sessions): `git merge-base --is-ancestor <Basis> <manifest-vor-HEAD>` und
   `git diff --quiet <Basis> <manifest-vor-HEAD> -- <eigene Pfade>`. Für Dateien, die diese Commits geändert
   haben, zählt als Fix-Diff nur, was über ihren Stand im neuen HEAD hinausgeht. Der
   Erzeuger arbeitet Mittel ein, Niedrig nach Ermessen („Korrektur nach
   Review“ in `konventionen.md`; dort steht auch, welche Fixes nicht hierher gehören — sie werden gemeldet,
   standardmäßig vertagt und nur mit regulärer Runde umgesetzt). Bei seiner Rückgabe legt die Hauptsession
   `manifest-nach.txt` gleichen Formats in dieselbe Sicherung (Parallel-Check nach dem Fix-Durchgang).
2. **Diff-Abgleich statt Runde:** Die Hauptsession liest den Fix-Diff und ordnet jede Änderung über das
   Fix-Protokoll einem umgesetzten Finding zu (Regeln und Folgen unten). Fix-Diff sind alle Änderungen dieses
   Fix-Durchgangs gegen den gesicherten Stand, auch außerhalb des Gegenstands (Nahtstellen); nicht dazu gehören
   Ablage-Dateien des Workflows (`kontext.md`, Gate-Ablage, Übergaben) und Änderungen anderer Sessions. Der
   Abgleich ist kein Review und bewertet die Fixes nicht neu; fällt dabei ein fehlerhafter Fix auf, zählt das
   als Befund ab mittel. Änderungen unklarer Herkunft werden nie zurückgenommen, sondern dem Menschen gemeldet.

   **Fixcheck** zusätzlich nur bei Prüftiefe L und für Fixes nach roter Gate-Kette (Findings `G1`, `G2`, …):
   **ein** Spawn des Reviewer-Typs der Runde prüft denselben Fix-Diff auf neue Fehler, falsche Sachaussagen und
   Widersprüche zu freigegebenen Entscheidungen oder Nachbarstellen. Kein Re-Scan, keine Linsen, kein Verify. Er
   gibt Befunde und eine Zuordnungsliste zurück:
   - **Zuordnung:** jede Änderung im Fix-Diff (zusammenhängende geänderte Zeilen) → Finding-ID(s) oder „ohne
     Auftrag“. Stellen, die das Fix-Protokoll nicht nennt (z. B. eine vergessene Nahtstelle), zählen zum Fix
     dieser Finding-ID, sofern das Protokoll das Finding als umgesetzt führt; eine Änderung zu einem
     abgelehnten oder gemeldeten Finding gilt als „ohne Auftrag“. Die Hauptsession gleicht Liste und Diff ab:
     Fehlt eine Änderung in der Liste, gilt sie als „ohne Auftrag“; zugeordnete Stellen trägt sie ins
     Protokoll nach. Ohne Fixcheck ordnet sie selbst nach diesen Regeln zu.
   - **Befunde:** je Befund die Finding-ID des verursachenden Fixes (auch an einer Nachbarstelle, die der Fix
     verursacht hat), „ohne Auftrag“ (Befund in einer Änderung ohne Auftrag) oder „außerhalb der Fixes“ — das
     sind nur Befunde an Stellen, die keine Änderung im Fix-Diff verursacht hat, wohl aber der Gegenstand selbst;
     ein Mangel, den auch der Gegenstand nicht verursacht hat, ist ein Nebenfund.

   Folgen (zurückgenommen wird nur bei klarer Herkunft, letzter Absatz dieses Punkts):
   - Änderung ohne Auftrag → der Erzeuger nimmt sie auch ohne Befund auf den gesicherten Stand zurück, nur
     diese Zeilen; lässt sie sich von einem Fix nicht trennen, geht dieser mit zurück und wird vertagt.
     Befunde darin sind damit erledigt. Protokoll: „zurückgenommen, ohne Auftrag“.
   - Befund ab mittel an einem Fix → der Erzeuger nimmt alle Änderungen dieses Fixes (laut Fix-Protokoll
     samt Zuordnung) gemeinsam zurück, sodass der Bereich wieder dem gesicherten Stand entspricht; gehört
     eine Änderung zu mehreren Fixes, gehen diese mit zurück. Die betroffenen Findings werden vertagt; keine
     weitere Runde. Niedrig → nur ins Fix-Protokoll.
   - Befund außerhalb der Fixes: ab hoch → Gate nicht erfüllt, der Mensch entscheidet (reguläre Runde,
     vertagen oder bewusst akzeptieren); darunter → nach `kontext.md` › Vertagt.

   **Herkunft vor Rücknahmen:** Vor der ersten Rücknahme prüft die Hauptsession: HEAD unverändert oder nur um
   Commits vorgerückt, die nach Punkt 1 kein Meldegrund sind (Prüfung wie dort, mit `<manifest-vor-HEAD>` als
   Basis gegen den aktuellen HEAD); Dateien dieser Commits gleicht die Hauptsession statt zwischen den
   Manifesten mit ihrem Stand im aktuellen HEAD ab: unverändert oder nur vom Erzeuger gemeldete Änderungen.
   Im Übrigen unterscheiden sich `manifest-vor.txt` und `manifest-nach.txt` nur bei Dateien, die der
   Erzeuger gemeldet hat (Rückgabe samt Fix-Protokoll), und bei Ablage-Dateien, und außer den Ablage-Dateien
   entspricht alles noch dem zweiten Manifest. Dann ist die Herkunft klar. Sonst oder im Zweifel wird nichts zurückgenommen:
   Jede fällige Rücknahme geht samt ihren Befunden an den Menschen, ein Befund ab hoch darin hält das Gate bis
   zu seiner Entscheidung. Protokoll: „gemeldet, unklare Herkunft“. Fremde Änderungen in Dateien, die auch der
   Erzeuger geändert hat, erkennt kein Manifest; deshalb kopiert die Hauptsession vor der ersten Rücknahme
   jede betroffene Datei in ihrem aktuellen Stand unter ihrem repo-relativen Pfad nach `vor-ruecknahme/` in
   derselben Sicherung — so bleibt jede Rücknahme umkehrbar.
3. Bei Code laufen nach Fixes und Rücknahmen die betroffenen Tests und die schnellen Gates erneut grün; die
   Gate-Kette läuft danach einmal vor dem Commit (`konventionen.md` › Tests & Gates; im Arbeitsbaum-Modus in
   der Integration).
4. Das Fix-Protokoll (umgesetzt / abgelehnt mit Grund / gemeldet, auch „unklare Herkunft“ / zurückgenommen,
   auch „ohne Auftrag“) geht in die Freigabe-Anfrage. Vertagtes steht in `kontext.md` › Vertagt (eine Zeile je
   Finding mit Ziel) und geht beim Abschluss in die Zusammenfassung.

Jeder Blocker-Fix wird damit weiter von einer regulären Runde geprüft. Mittel/Niedrig-Fixes sichern
Diff-Abgleich, Tests und Gate-Kette, in Stufe L zusätzlich der Fixcheck. **Rückweg:** Gehen in vier Wochen zwei
Gate-Fixes oder Bugs auf einen Mittel/Niedrig-Fix zurück, den kein Fixcheck gesehen hat, dem Menschen
vorschlagen, ihn für die betroffene Stufe wieder einzuführen (Messbasis: `tools/README.md`).

## 4. Folgerunden und Konvergenz

- **Umfang:** Runde 1 ist immer ein voller Kaltreview: der ganze Gegenstand samt Nachbarn, zitierte Fakten
  gegen Code bzw. Quelle. Ab Runde 2 **Delta:** Vorrunden-Findings verifizieren (erledigt / unzureichend /
  Regression), dann den Fix-Diff samt Nahtstellen prüfen (gleiche Regel an anderen Stellen, Aufrufer, Verweise,
  in Dokumenten jede Stelle, die sich auf die geänderte stützt); neue Fakten auch hier gegen Code bzw. Quelle.
  Kamen seit der Vorrunde neuer Scope, neue
  Akzeptanzkriterien, Verträge oder normative Klauseln oder Entscheidungen des Menschen hinzu, prüft die
  Runde diese Teile voll wie in Runde 1, samt Nahtstellen zum Rest. Auch die Mutationsphase in Stufe L läuft
  ab Runde 2 als Delta (Muster 6).
- **Konvergenz-Stopp:** Bestätigt Runde 3 oder eine spätere Runde noch Blocker, nicht weiter feilen. Dem
  Menschen einen Konvergenzbericht vorlegen (je Runde erhoben / bestätigt / widerlegt, Anteil Regressionen
  eigener Fixes, wiederkehrende Themen) mit Optionen: Grundsatzentscheidung statt Wortlaut-Feilen, Variante
  streichen, Scope schneiden bzw. Issue teilen, bewusst weitere Runden (mit Anzahl), bei Impl-Einheiten die
  max-Eskalation (nächster Punkt, mit Anzahl der Runden). Weiter erst nach seiner Entscheidung (Ausnahme:
  automatische max-Eskalation, nächster Punkt); nach den gewählten Runden gilt der Stopp erneut.
- **max-Eskalation (nur Impl-Einheiten):** Ein frischer `implementierer-kritisch` mit `effort: max` übernimmt
  die offenen Blocker (Übergabe: deduplizierte Findings, wiederkehrende Themen aus dem Konvergenzbericht,
  `kontext.md`) und ist ab dann Autor der Einheit — auch für Fixcheck-Einarbeitung, Gate-Fehler und jeden
  frischen Spawn. Ab dann prüft jeden Review-Spawn zur Einheit `reviewer-kritisch` mit `effort: max`, auch bei
  einer vorher normalen Einheit (Abschnitt 1); Prüftiefe und Rundenzählung bleiben. Eine Einheit eskaliert
  höchstens einmal; danach bleiben die übrigen Optionen.
  Automatisch statt als Option nur mit **Eskalations-Freigabe** (opt-in; erteilt wie die stehende Freigabe in
  `konventionen.md`: Projekt-CLAUDE.md, gespeicherte Nutzervorgabe/Memory oder ausdrücklich in der Session)
  und nur, wenn alle offenen Blocker technisch sind (Fehlverhalten, rote Tests, ungelöste Randfälle) — nie,
  wenn ein Blocker Scope, Akzeptanzkriterien, Verträge, freigegebene Entscheidungen oder den Plan betrifft
  oder ein gemeldeter Fix eine Entscheidung braucht; dann zwei Runden, danach gilt der Stopp erneut (ohne
  weitere Eskalation, der Mensch entscheidet). Konvergenzbericht und Eskalation nennt die Hauptsession dem
  Menschen trotzdem (Chat und „Stand“).
- **Findings-Flut:** Mehr als 10 Blocker oder mehr als 40 Findings in einer Runde (Dubletten grob
  zusammengefasst) heißen: Gegenstand zu groß oder unreif. Nicht einzeln verifizieren und abarbeiten,
  sondern dem Menschen melden und schneiden bzw. grundsätzlich überarbeiten.

## 5. Freigabe

- **Planungsartefakte:** Prüftiefe, Runden, Ergebnis der letzten Runde, ggf. Fixcheck und Fix-Protokoll kurz
  nennen (offene Mittel/Niedrig und Vertagtes auflisten), dann um explizite Freigabe bitten — bei stehender
  Freigabe oder Mandat (`konventionen.md`) direkt freigeben. Erst danach weiter.
- **Impl-Einheiten:** kein Human-Gate pro Einheit. Nach erfülltem Gate und abgeschlossenem Abschnitt 3
  (Diff-Abgleich, ggf. Fixcheck, Rücknahmen, Tests grün, keine offene Meldung „unklare Herkunft“) und grüner Gate-Kette (ggf.
  Drift-Prüfung, `konventionen.md` › Drift-Prüfung) abhaken + committen (an `mechaniker` (haiku) delegieren);
  im Arbeitsbaum-Modus ohne Kette auf dem Issue-Branch, danach Integration nach `arbeitsbaeume.md` Abschnitt 2
  (bei „am Ende“ erst nach der letzten Einheit).

## 6. Rebase-Konflikte (Arbeitsbaum-Modus)

Hält ein Rebase mit Konflikt an — auch wenn rerere eine frühere Auflösung eingespielt hat —, ist die
Auflösung neuer, ungeprüfter Inhalt. Nach `rebase --continue` prüft **ein** Spawn des Reviewer-Typs der
Einheit (Abschnitt 1; bei mehreren Einheiten auf dem Branch der stärkste der betroffenen) nur das
Rebase-Delta: `git range-diff --creation-factor=100 <ALTE_BASIS>..<ALTER_TIP> <neue Basis>..HEAD` samt den
Konfliktdateien (`ALTE_BASIS`, `ALTER_TIP` aus der Ausgabe von `wt integrate`, `wt start` bzw. `wt sync`).
Fragen: Ist eine Änderung des Hauptbranchs verloren gegangen oder verfälscht? Widerspricht die Auflösung
Issue, Plan oder der erkennbaren Absicht der fremden Änderung? Befund ab mittel → Auflösung korrigieren (die
Hauptsession committet per `git commit --amend --no-edit -- <Dateien>`, bei mehreren Commits auf dem Branch
`mechaniker` als eigenen Commit `<KEY>: Konfliktkorrektur`), erneut prüfen; Sachkonflikt (zwei unvereinbare
Absichten) → Mensch. Ergebnis ins Fix-Protokoll.
Ein Rebase ohne Konflikt braucht kein Review.

## 7. Gegenreview durch einen anderen Hersteller (Pilot, opt-in)

Nur in Stufe L, nur in Runde 1 und nur, wenn der Mensch es für das Projekt erlaubt hat (Projekt-CLAUDE.md,
gespeicherte Nutzervorgabe oder in der Session): Gegenstand und Kontext gehen dabei an einen anderen Anbieter.
Das Gegenreview ersetzt eine der höchstens 4 Linsen und übernimmt deren Leitfrage. Die Hauptsession schreibt den
Auftrag (Prüfpaket nach 2.1, Leitfrage, Rückgabeformat der Reviewer-Agenten) in eine Datei der Gate-Ablage und
startet es neben dem Workflow im Hintergrund, aus Git Bash:

```bash
codex exec --ephemeral --no-subagents -s read-only -C "<Arbeitsbaum>" -m gpt-6.3-astra --effort xhigh \
  -o "<Gate-Ablage>/<gegenstand>-r1-gegenreview.md" - < "<Gate-Ablage>/<gegenstand>-r1-gegenreview-auftrag.md"
```

Seine Blocker prüfen Stimmen nach Muster 3, danach zählen sie wie die der anderen Linsen. Ist `codex` nicht
aufrufbar oder das Ergebnis ungültig, übernimmt `reviewer-kritisch` die Linse; das ist nie „keine Findings“. Nach
der Runde hält die Hauptsession in `kontext.md` › Vertagt in einer Zeile fest, welche bestätigten Findings nur das
Gegenreview fand und welche widerlegt wurden; der Abschluss übernimmt sie in die Zusammenfassung. Nach zehn Läufen entscheidet der Mensch anhand dieser Zeilen, ob es bleibt.

## Workflow-Muster (Prüftiefe M/L)

Gilt für jedes Workflow-Skript mit Review-, Verify-, Fixcheck- oder Widerlegen-Stufen. Workflow-Namen:
`<gegenstand>-r<N>` (N = Runde), ein eigener Fixcheck-Workflow `<gegenstand>-r<N>-fixcheck` — die
Verbrauchsauswertung gruppiert danach.

1. **`agentType` ist Pflicht** — im Workflow `agentType`, im Agent-Tool `subagent_type`. Ohne erbt der
   Spawn Hauptmodell, Effort (xhigh) und den vollen Tool-Satz (gemessen 09/2026: ~50K statt ~26K Tokens
   Start-Prompt); `general-purpose` nie für SDLC-Arbeit.

   | Rolle | `agentType` |
   |---|---|
   | Linse, Fixcheck, Verify-Stimme (auch Bündel) | `reviewer-kritisch`; Nicht-[K]-Artefakte von Sonnet-Erzeugern auch `reviewer`; `effort` laut Abschnitt 1 |
   | **Gegenstand Architekturplan** — alle Linsen, Stimmen und der Fixcheck (Vorrang vor der Zeile darüber) | `reviewer-architektur` |
   | Mutation (Testwirksamkeit) — immer allein in eigener serieller Phase, nie parallel zu lesenden Linsen | `mutations-pruefer` |
   | Überarbeiten, Fixen | der erzeugende Agent (`issue-autor`, `architekt`, `impl-planer`, `implementierer`, `implementierer-kritisch`) |
   | Erheben, Recherche in Repo **oder Web** | `rechercheur`; reine Dateisuche auch `Explore` mit explizitem `effort`; Fragen zu Claude Code: `claude-code-guide` |
   | Abhaken, Committen | `mechaniker` |

   Enthält der Gegenstand `architecture.md` oder ein ADR, laufen alle Linsen und Stimmen dazu über
   `reviewer-architektur`, auch bei gemischtem Gegenstand. Passt keine Rolle: `model` **und** `effort`
   explizit setzen und per `log()` begründen. Skripte leiten „Blockierend“ aus den Severities ab. Neue oder
   geänderte Agenten wirken erst nach einem Session-Neustart; ist ein `agentType` unbekannt, bricht das
   Skript ab statt auf einen anderen Typ auszuweichen.
2. **Linsen schlank.** Jede Linse mit eigener Leitfrage; ab Runde 2 (Delta) genügt in M eine Linse, in L
   genügen zwei, eine davon ist die Vorrunden-Linse.
   Vorrunden-Infos als kompakte Tabelle (ID, Datei:Zeile, ein Satz, Status), keine Berichtsdateien. Große
   Gegenstände nach Dateien auf die Linsen verteilen, statt jede Linse alles lesen zu lassen; Normdokumente
   nur abschnittsweise. Fokussiert arbeiten (Richtwert ≤ 30 Turns je Linse). Vor dem Verify nichts
   zusammenführen: Findings derselben Datei und Nachbarschaft (±100 Zeilen bzw. gleicher Abschnitt) landen
   im selben Bündel, die Stimme urteilt je Finding und kennzeichnet Dubletten. Erst nach dem Urteil fasst der
   Koordinator Dubletten (gleiche Stelle, gleiche Maßnahme) für die Übergabe an den Erzeuger zusammen.
3. **Verify nur für Blocker der Linse.** Nur Findings, die eine Linse als kritisch/hoch einstuft, werden
   adversarial verifiziert. Mittel/Niedrig gehen ohne Verify an den Erzeuger; er prüft beim Einarbeiten jede
   Stelle und lehnt Unzutreffendes mit Beleg ab.
   - **Erste Stimme gebündelt:** höchstens 5 Findings je Spawn, deterministisch nach Datei bzw. Abschnitt
     (±100 Zeilen) gruppiert; mehr als 5 in einer Nachbarschaft nach Zeilennummer in Fünferblöcke teilen,
     Dubletten über Bündelgrenzen prüft der Koordinator nach dem Urteil. Eine **zweite Stimme** (einzeln) nur, wenn die erste widerlegt oder unter hoch
     herabstuft. Jede Stimme erhält nur Finding und Gegenstand, **keine** Urteile vorheriger Stimmen und
     nicht die Linsen-Severity.
   - **Keine Hochstufung:** Verifizierer bestätigen, stufen herab oder widerlegen. Liegt die Severity einer
     Stimme über der Linsen-Severity, übernimmt das Skript sie nicht, sondern meldet sie samt Begründung als
     Hinweis an den Koordinator (gemessen 09/2026: von 331 nachgeprüften Hochstufungen hielt eine).
   - **Ergebnis je Finding:** hält, solange nicht alle Stimmen widerlegen; Severity = Maximum der haltenden
     Stimmen, höchstens die Linsen-Severity. Eine ausgefallene oder ungültige Stimme zählt **nie** als
     Widerlegung: einmal wiederholen, sonst hält das Finding mit der Linsen-Severity. Fehlende, doppelte oder
     widersprüchliche IDs im Bündel gelten als ausgefallene Stimme für genau diese Findings.
4. **Verify-Prompt kompakt.** Eigener Kontextblock (Richtwert ≤ 1,5 KB) statt des Linsen-Kontexts: Repo/Rev,
   zitierte Dateien und Zeilen, nur die für das Finding relevanten Entscheidungen als Einzeiler, das Schema.
   Keine Liste aller Prüfgegenstände, keine Anweisungen zur Volllektüre, keine weitergereichte
   Nutzeranfrage. Lese-Budget: zuerst die Fundstelle ±30 Zeilen, dann höchstens 5 weitere gezielte Aufrufe;
   Volllektüre nur mit Begründung. Schema je Finding: `{id, haelt, severity, beleg (Datei:Zeile),
   begruendung (≤ 3 Sätze), dublette_von?}`, im Bündel als Liste `urteile`.
5. **Rückgabe kompakt.** Das Skript gibt nur bestätigte Findings (ID, Severity, Datei:Zeile, Titel
   ≤ 120 Zeichen, Maßnahme ≤ 2 Sätze), Zähler je Severity (erhoben / bestätigt / widerlegt) und die Nebenfunde
   (Datei:Zeile, Wirkung in einem Satz, ggf. „gleiches Fehlermuster“; dedupliziert, ohne Severity und Verify)
   zurück — keine Rohstimmen, keine Linsentexte. Beim Fixcheck je Befund zusätzlich die Kennzeichnung (Finding-ID, „ohne Auftrag“ oder „außerhalb
   der Fixes“) und die Zuordnungsliste (Änderung → Finding-ID(s) oder „ohne Auftrag“, ohne Severity).
6. **Mutationsphase** (Stufe L zusätzlich zu den Linsen bzw. auf Wunsch; vor jeder Lösch-Einheit eines
   Aufräum-Issues unabhängig von der Stufe). In Stufe L wählt der `mutations-pruefer` die Mutationen nur in
   Runde 1 frei. Außer vor einer Lösch-Einheit (siehe unten) kopiert die Hauptsession vor dem Abräumen alle
   `mut-NNN.diff` samt `ergebnis.tsv` aus dem Sicherungsverzeichnis in die Gate-Ablage (Abschnitt 2, Punkt 5) unter `<gegenstand>-r<N>-mutation/` und
   nennt den Ordner in „Stand“. Ab Runde 2 (Delta) erhält der `mutations-pruefer` diesen Ordner, den Fix-Diff
   und die Liste dessen, was seit der Vorrunde neu ist (Scope, Akzeptanzkriterien, Verträge, normative
   Klauseln; Abschnitt 4): Er fährt die grün gebliebenen Mutationen außer `äquivalent` erneut, ebenso rot
   gewordene, deren rot machende Tests der Fix-Diff ändert, und mutiert neu nur im Fix-Diff am Produktivcode
   und im genannten Neuen. Die Mutationsphase vor einer Lösch-Einheit läuft immer voll, nie als Delta.
   Einstufung der Befunde: `konventionen.md` › Test-Ökonomie › Mutationsbefunde. Vor einer
   Lösch-Einheit (`konventionen.md` › Test-Ökonomie) auf
   dem committeten Stand davor, die Verhaltensliste des Plans als Faktenliste, immer ohne Workflow: Die
   Hauptsession spawnt `mutations-pruefer` direkt und legt vor dem Abräumen seine Rückgabe als `protokoll.md`
   samt allen `mut-NNN.diff` und `ergebnis.tsv` aus dem Sicherungsverzeichnis im Ordner
   `<einheit>-loeschprotokoll/` der Gate-Ablage ab (Abschnitt 2, Punkt 5; bei Wiederholung mit Suffix, nie
   überschreiben) — nie als Mutationsordner, er löst kein Delta aus; das Protokoll legt sie dem Menschen zur
   Löschentscheidung vor. Was unten ein Skript per `log()` protokolliert, hält sie dann in `protokoll.md`
   fest. Ablauf: Die Hauptsession gibt
   ein frisches, leeres Sicherungsverzeichnis und den Arbeitsbaum
   vor — committeter Gegenstand in eigenem Worktree außerhalb des Repos an kurzem Pfad; sonst vorher
   Parallel-Check auf **jede** aktive Session im selben Arbeitsbaum (mtimes aller Dateien aus
   `git status --porcelain -uall`, jüngster Commit), bei Aktivität oder im Zweifel erst nach ausdrücklicher
   Bestätigung des Menschen; im Arbeitsbaum-Modus ist der Issue-Worktree exklusiv und gilt selbst als
   Arbeitsbaum (Einbaum-Modus: kein zusätzlicher Worktree, kein Parallel-Check, Baseline nur dieses Baums) — und
   das Skript protokolliert beides per `log()`. Vor dem Start legt sie eine **Offen-Markierung** an (existiert
   schon eine: keine Phase starten, Menschen fragen): Memory `mutation-offen.md`, im Arbeitsbaum-Modus
   `mutation-offen-<key>.md`, weil das Auto-Memory über alle Worktrees geteilt wird (Session-ID, Startzeit,
   Sicherungsverzeichnis, Arbeitsbaum) mit Index-Zeile `mutation-offen (Session <id>): nicht anfassen,
   Menschen fragen`. Die Markierung sehen nur Sessions, die danach starten; laufende schützt allein der
   Parallel-Check. Den Abgleich fährt nur die anlegende Hauptsession, Subagenten nie. Findet eine andere
   Session die Markierung, fasst sie nichts im genannten Arbeitsbaum und Sicherungsverzeichnis an und fragt
   den Menschen, ob die Besitzer-Session beendet ist; erst nach seiner Bestätigung fährt sie den Abgleich.
   Markierung ohne Sicherungsverzeichnis: nur melden. Nach Ende des Workflows bzw. des direkten Spawns, auch nach Abbruch oder Fehler, prüft die **Hauptsession selbst** je
   Datei die jüngste Zeile aus `manifest.tsv` (Format siehe `mutations-pruefer`):
   - `restored`, `orig` oder `mut` mit Platte = `orig`-Hash: in Ordnung. `restored`/`orig` mit anderer
     Platte: nur melden.
   - `mut`: nur wenn Platte = `mut`-Hash, Sicherung = `orig`-Hash **und** der mit denselben Labels neu
     erzeugte Diff Sicherung → Platte per `cmp` byte-gleich zur Diff-Datei der Zeile ist, in einem
     Bash-Aufruf per `cp -p` zurückschreiben und Hash + Bytes gegen `orig` prüfen; sonst nur melden.
   - Sicherungsdateien ohne `orig`-Zeile (außer `baseline/`, `manifest.tsv`, `ergebnis.tsv`, `mut-*.diff`):
     melden.
   - Mutation in HEAD/Index: alle Befehle mit `git -C <arbeitsbaum>`; je mutiertem Pfad (repo-relativ per
     `git ls-files --full-name -- <abs>`; leer = untrackt, dann entfällt diese Prüfung) den Index-Blob
     (`git ls-files -s`) und für jeden Commit aus `git log --format=%H <baseline-HEAD>..HEAD -- <relpfad>`
     den Blob `<commit>:<relpfad>` gegen die `git-blob`-Werte der `mut`-Zeilen prüfen; ein Treffer oder ein
     Fehler-Returncode ist zu melden.
   Danach die Baseline-Befehle selbst wiederholen und mit `baseline/` vergleichen. Gemeldete Abweichungen
   entscheidet der Mensch; nie überschreiben. Abräumen erst, wenn alles in Ordnung bzw. zurückgeschrieben und
   die Baseline identisch ist oder jede Abweichung entschieden wurde: den eigens angelegten Worktree per
   `git worktree remove <pfad>` ohne `--force` (im Haupt-Tree-Modus entfällt das), das Sicherungsverzeichnis
   nur über den protokollierten, nicht leeren Pfad außerhalb des Repos; zuletzt die Offen-Markierung entfernen.
