# How each metrics column is worked out

Fill one row per reporting period in `is-metrics-template.csv`, using only the
real `vuln/vulnerability-and-escalation-log.csv` and the control logs. No values
are provided in this repo.

| Column | How to calculate |
|---|---|
| period | The reporting period label, for example a week or a month. |
| vulns_open | Log rows whose status is not closed at the end of the period. |
| vulns_closed | Log rows moved to closed during the period. |
| critical_open | Open rows with severity critical at the end of the period. |
| high_open | Open rows with severity high at the end of the period. |
| avg_days_to_close | For rows closed in the period: average of (remediation_date or close date minus found_date), in days. |
| sla_met_percent | Of rows closed in the period, the share closed within the target in `vuln/severity-and-sla-guide.md`, times 100. |
| incidents_escalated | Rows with an escalation_date inside the period. |
| escalations_acknowledged_in_sla | Of those escalations, how many were acknowledged within the agreed response time. |
| controls_checked | Number of checks completed from `controls/control-operation-runbook.md` in the period. |
| exceptions_open | Approved exceptions still active at the end of the period. |

Notes:
- If the log has no closed rows for a period, leave the average and percent empty
  instead of writing zero.
- Keep the calculation the same every period so the trend means something.
