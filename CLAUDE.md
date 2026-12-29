# ai-sdlc — Toolkit-Repo

Quell-Repo für einen dateibasierten SDLC-Workflow (Claude Code und Codex).
Wird nach `~/.claude/` und `~/.codex/` installiert und dann in **anderen** Projekten genutzt.

- Claude Code: `.claude/skills/` und `.claude/agents/`.
- Codex: `codex/AGENTS.md`, `codex/agents/`, `codex/skills/` und
  `codex/config.defaults.toml` (nur Modell-Standardwerte in einer vorhandenen Config).
- Geteilte Wissensbasis (Konventionen, Review-Gate, Vorlagen): `share/` → installiert nach `~/.claude/ai-sdlc/`.
- **DRY:** Fachliche Claude-Regeln in `share/konventionen.md`, Review-Ablauf in
  `share/review-gate.md`, Codex-Modellrouting und -Reviewschleife in `codex/AGENTS.md` und den
  benannten Rollen pflegen. Ausnahmen: Die Review-Prüfpunkte stehen bewusst im Body von `reviewer`,
  `reviewer-kritisch` und `reviewer-architektur` — Änderungen sinngemäß in allen drei nachziehen (siehe
  `share/review-checkliste.md`). `implementierer` trägt Kurzfassungen von „Kontext-Ökonomie“ und
  „Korrektur nach Review“; `implementierer-kritisch` hat denselben Body plus die Absätze zu kritischen Kanten
  und zur max-Eskalation — Änderungen in beiden nachziehen. `rechercheur` trägt die Leseregeln aus „Kontext-Ökonomie“ (spart je Spawn das Lesen
  der Konventionen); `architekt`, `impl-planer` und `issue-autor` lesen `konventionen.md` als Grundlage —
  bei Änderungen dort mitziehen. Auf der Codex-Seite tragen die Autor-Rollen die Kurzfassung von
  „Korrekturen minimal“ aus `codex/AGENTS.md`.
- **Arbeitsbaum-Modus (opt-in):** Claude-Regeln in `share/arbeitsbaeume.md`, Codex-Regeln vollständig in
  `codex/arbeitsbaeume.md` (Codex liest `~/.claude` nicht), Mechanik in `share/tools/wt.ps1` für beide (Test:
  `tests/wt-smoke.ps1`). Exitcodes, Befehle und Projektwerte in allen drei gleich halten. Kurzfassungen der
  Modus-Regeln tragen `implementierer`, `implementierer-kritisch`, `mechaniker`, `mutations-pruefer`, die Skills `implementieren`,
  `naechster-schritt`, `abschluss`, `issue`, `projektplan`, `architektur` und `impl-plan`, `konventionen.md`
  (Tests & Gates, Sessions, Arbeitsbäume, Commit-Konvention), `review-gate.md` (Einleitung, 2.4, 2.5, 3.3, 5,
  6, Muster 6), die Vorlagen `kontext.md` (Zeile „Schnelle Gates“) und `impl-plan.md` (Zeile
  `**Integration:**`), in `codex/AGENTS.md` die Punkte „Sequenziell als Standard“, „CI-Prüfungen vor
  Git-Aktionen“ (Verweis, Befehlsquelle `schnelleGates`, Abgrenzungen „ohne Arbeitsbaum-Modus“), „Abschluss
  ohne Bestätigungsrunde“, „Kontext klein halten“ und „Arbeitsbäume (opt-in)“ sowie die Codex-Rollen und -Skills — bei Änderungen an den Modus-Regeln alle mitziehen.
- **Gate-Zeitpunkte:** Claude-Regeln in `share/konventionen.md` › Tests & Gates (schnelle Gates, eine Kette je
  Einheit, Planungs-/Doku-Commits, Wächter-Set, Drift-Prüfung), Codex-Regeln vollständig in `codex/AGENTS.md`
  „CI-Prüfungen vor Git-Aktionen“ (dazu „Lange Läufe abwarten statt pollen“). Kurzfassungen tragen
  `implementierer`, `implementierer-kritisch`, `mechaniker` (Drift-Vermerk, HEAD-Abgleich; Codex: Polling), `impl-planer`, die Skills `implementieren`, `issue`, `architektur`, `impl-plan`, `projektplan`,
  `abschluss` und `naechster-schritt`, `review-gate.md` (3.3, 5), `arbeitsbaeume.md` (4), die Vorlagen
  `kontext.md` und `impl-plan.md`, in `codex/AGENTS.md` „Abschluss ohne Bestätigungsrunde“,
  `codex/arbeitsbaeume.md` sowie die Codex-Rollen
  `implementierer`, `implementierer_kritisch`, `mechaniker`, `impl_planer`, die Codex-Skills und der
  Codex-Absatz im README — bei Änderungen alle mitziehen.
- **max-Eskalation:** Claude-Regel in `share/review-gate.md` Abschnitt 4 (Reviewer-Effort in Abschnitt 1),
  Codex-Regel vollständig in `codex/AGENTS.md` „Konvergenz“. Kurzfassungen tragen `implementierer-kritisch`,
  die Skills `implementieren` und `review`, `konventionen.md` › Agenten, `arbeitsbaeume.md` (Fall 10), die
  Vorlage `kontext.md` (Stand), `review-gate.md` 2.4, das README, auf der Codex-Seite „Modelle nach
  Verantwortung“, `codex/arbeitsbaeume.md` (Fall 10), `implementierer_kritisch` und der Codex-Skill
  `implementieren` — bei Änderungen alle mitziehen.
- **Test-Ökonomie:** Claude-Regel in `share/konventionen.md` › Test-Ökonomie, Codex-Regel vollständig in
  `codex/AGENTS.md` „Test-Ökonomie“. Kurzfassungen tragen `impl-planer`, `implementierer`,
  `implementierer-kritisch` (dazu Grenz- und Fehlerpfade der kritischen Kanten), die drei Reviewer (Prüfpunkt
  Tests; `reviewer-architektur` nur zur Teststrategie), `mutations-pruefer` (Leitfrage, Delta, Lösch-Einheit,
  Einstufung der Mutationsbefunde, `äquivalent`, `ergebnis.tsv`), `review-gate.md` (Einleitung, Tabelle in
  Abschnitt 1, 2.4, Abschnitt 4 Umfang, Muster 6), die Skills `impl-plan` und `implementieren`
  (Lösch-Einheit), die
  Vorlagen `impl-plan.md` und `kontext.md` (Stand: Mutationsordner), das README, die Codex-Rollen
  `impl_planer`, `implementierer`, `implementierer_kritisch`, `reviewer`, `reviewer_kritisch` und die
  Codex-Skills `impl-plan` und `implementieren` — bei Änderungen alle mitziehen.
- **Testquote (Begründungsschwelle):** Regel in `share/konventionen.md` › Test-Ökonomie › Testquote,
  Codex-Regel vollständig in `codex/AGENTS.md` „Test-Ökonomie“, Messung in `share/tools/testquote.ps1` für
  beide (Test: `tests/testquote-smoke.ps1`; `install.ps1` kopiert es nach `~/.codex/ai-sdlc/tools/`).
  Kurzfassungen tragen `implementierer`, `implementierer-kritisch`, `impl-planer`, `reviewer` und
  `reviewer-kritisch` (nicht `reviewer-architektur`), die Skills `implementieren` und `abschluss`,
  `review-gate.md` (2.1 Prüfpaket), die Vorlage `zusammenfassung.md`, `share/tools/README.md`, das README,
  die Codex-Rollen `implementierer`, `implementierer_kritisch`, `impl_planer`, `reviewer`,
  `reviewer_kritisch` und die Codex-Skills `implementieren` und `abschluss`. Schalter, Schlusszeile
  `TESTQUOTE:` und Standardwerte (Schwelle 2,5, Mindestumfang 30) in Skript, Regeln und Smoke-Test gleich
  halten — bei Änderungen alle mitziehen.
- **Reviewrunden und Fixcheck:** Claude-Regel in `share/review-gate.md` Abschnitte 3 und 4 (Gegenreview: Abschnitt 7),
  Codex-Regel in `codex/AGENTS.md` „Stabil prüfen“ und „Abschluss ohne Bestätigungsrunde“ (Codex hat keinen Fixcheck;
  „Gegenreview durch Claude“). Kurzfassungen tragen die Claude-Skills `abschluss`, `architektur`, `impl-plan`,
  `implementieren`, `issue` und `projektplan`, die drei Reviewer (Absatz „Lesen“), `konventionen.md` (Korrektur nach
  Review, stehende Freigabe), `arbeitsbaeume.md` (Abschnitt 2, Fall 11), `share/review-checkliste.md`,
  `share/tools/README.md` (Messbasis), die Vorlagen `kontext.md` und `zusammenfassung.md`, das README,
  `codex/arbeitsbaeume.md` (Fall 11), die Codex-Rollen `reviewer` und `reviewer_kritisch` und die Codex-Skills
  `review` und `implementieren` — bei Änderungen alle mitziehen.
- **Nebenfunde und Folge-Issues:** Claude-Regel in `share/konventionen.md`, Codex-Regel vollständig in
  `codex/AGENTS.md`. Kurzfassungen tragen die drei Reviewer, `implementierer`, `implementierer-kritisch`,
  `issue-autor`, `review-gate.md` (2.2, Abschnitt 3, Muster 5), `share/review-checkliste.md`, `share/tools/README.md`,
  die Skills `issue`, `implementieren`, `abschluss` und `naechster-schritt`, die Vorlagen `issue.md`, `kontext.md`,
  `projektplan.md` und `zusammenfassung.md`, das README, die Codex-Rollen `reviewer`, `reviewer_kritisch`,
  `implementierer`, `implementierer_kritisch` und `issue_autor` und die Codex-Skills `issue`, `implementieren`,
  `abschluss` und `naechster-schritt` — bei Änderungen alle mitziehen.
- **Mandat (`autonom`):** Regeln vollständig in `.claude/skills/autonom/SKILL.md` und
  `codex/skills/autonom/SKILL.md` (Tabelle, Push, Fertig-Kriterien und Schlusszeile gleich halten, Unterschied nur: Codex
  fährt vor dem Push immer die volle Kette; beide tragen auch Regeln aus Arbeitsbaum-Modus, Gate-Zeitpunkte und
  max-Eskalation; nur der Nutzer löst ihn aus: `disable-model-invocation` bzw. `agents/openai.yaml`). Verweise tragen `konventionen.md`
  (Freigabe-Prinzip, Marker, Sessions, Offene Fragen, Drift-Prüfung), `review-gate.md` 5, beide `arbeitsbaeume.md`, die Skills
  `issue`, `architektur`, `impl-plan`, `implementieren`, `abschluss` und `naechster-schritt`, die Vorlagen `kontext.md`
  und `zusammenfassung.md`, `codex/AGENTS.md`, die Codex-Skills `implementieren`, `abschluss` und `naechster-schritt` und das README.
- Nach Änderungen: `install.ps1` erneut ausführen. Codex-Dateien mit abweichendem Inhalt
  werden vorher unter `~/.codex/ai-sdlc-backups/` gesichert, eigene Dateien in kopierten
  Claude-Verzeichnissen unter `~/.claude/ai-sdlc-backups/`.

Details & Modellwahl: `README.md`.
