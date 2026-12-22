# RIFF — the design choice, the evidence, the trade-off

Agent-written (Claude Code), 2026-12-12, run 7. Riff only on inspected evidence: the GDD's lines, the logs in
`evidence/`, and film 1's captures (whose frames were viewed for that film). Liam narrates as Liam, in for Bear.
Judgements of feel, fairness and worth are Zhefan's; the film quotes Zhefan only where a committed record does.

| Beat | Design choice | Evidence | Trade-off / why it matters |
|---|---|---|---|
| B02 | Six labels for every claim | `GDD.md:144-147` | A passing test is not a human verdict, and a plan is not a feature; the labels keep a reader from merging them |
| B03 | Two rooms instead of two to three levels | test_session; the playtest | Scope shrank so the boss could be finished; whether the feeling survived is a human call |
| B04 | "Every failure is fair" became a 45-tick, two-colour warning | R2 at three rates | A pillar is only checkable once it becomes a number |
| B07 | Doubled interval, an added dash, a rock that stops both sides | revisions 4–6; test_dash, test_rock_hiding | Each change came from Zhefan's play, not from a test failing |
| B09–B11 | A behaviour tree, then an audit of Zhefan's own prediction | the run-2 and run-3 audit logs | The audit found what the A9 tests missed (sight through the rock from inside it); a prediction that fails is still evidence |
| B14 | HD-2D kept as a backdrop | section 15's fallback; FRICTIONAL EI | The identity was kept by giving up the risky part (3D bodies), not the look |
| B17–B19 | The ledger item by item | CHANGE-BRIEF section 6 | Dropped items are named with a reason; added items are named as not in the pitch |
| B20–B21 | "No save" revised to one saved number, rules before code | commit order; seven save suites; the real folder hashes | A small save written to rules is checkable; the real folder was never at risk |
| B22 | The rock is safe; the best time rewards risk | Zhefan's words; run-5 audit; the peek-out fight ticks | Zhefan's observation first, scripted numbers beside it: a script that hides never wins, one that peeks wins slower than the film's skill route |
| B23 | Export-ready, played by a person | pack listing; SHA-256; Zhefan's play | The pack listing caught two wrong packs before release |
| B25 | D1 left open | `GDD.md:287` | The film does not answer a question Zhefan has not answered |
