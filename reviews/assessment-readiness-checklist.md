# Assessment readiness checklist

Preparation list for an internal or external security assessment or audit. This is
a checklist to get ready; it is not an audit report and records no results.

## Scope and contacts

- [ ] Systems in scope listed, with owners
- [ ] Assessment contact named for each control area
- [ ] Assessor's request list received and assigned

## Policy and procedure references

- [ ] Vulnerability management procedure: `procedures/vulnerability-management-procedure.md`
- [ ] Severity and remediation targets: `vuln/severity-and-sla-guide.md`
- [ ] Escalation criteria: `escalation/escalation-criteria.md`
- [ ] Control operation runbook: `controls/control-operation-runbook.md`
- [ ] Security awareness material: `awareness/awareness-one-pager.md`
- [ ] Each document has an owner and a last-reviewed date

## Evidence to gather (real records only)

| Evidence | Where it comes from | Owner | Gathered (Y/N) |
|---|---|---|---|
| Recent scan reports | Greenbone report exports (kept outside the repo) | | |
| Vulnerability log | `vuln/vulnerability-and-escalation-log.csv` | | |
| Escalation notes | Copies of `escalation/escalation-note-template.md` | | |
| Firewall configuration | `sudo ufw status verbose` output from the VM | | |
| Header check | `curl -I` output from the VM | | |
| Control check log | `controls/control-operation-runbook.md` log table | | |
| Exceptions with approvals | Exceptions table in the control runbook | | |
| Metrics | `metrics/is-metrics-template.csv` | | |
| Security reviews | Copies of `reviews/security-review-template.md` | | |

## Before the assessor arrives

- [ ] Every open finding has an owner and a target date
- [ ] Missed targets have an escalation note or an approved exception
- [ ] Evidence is labelled with the system and the date it was collected
- [ ] Known gaps are written down, with a plan, rather than hidden
- [ ] People who will be interviewed know which documents they own
