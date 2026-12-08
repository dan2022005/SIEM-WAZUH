# Testing and validation

The original report documents four lab scenarios. The following acceptance criteria are proposed for repeatable testing, not new measured results.

| Scenario | Safe test | Acceptance criteria |
|---|---|---|
| FIM | Create/modify a harmless file in a dedicated monitored folder | Correct path, event type and endpoint shown |
| SSH authentication | Controlled failed logins against an authorized lab account | Expected rule fires; any temporary block is verified and expires |
| Network detection | Authorized lab traffic or benign recorded fixture | EVE event maps to the expected alert and source IP |
| YARA | Harmless file containing a unique test marker | Expected signature and path reported; no execution needed |

Record timestamp, versions, rule ID, event evidence, expected and observed outcome, response duration, rollback status and limitations. Redact credentials and identifiers from screenshots. Do not claim detection accuracy until a labeled test set has been evaluated.
