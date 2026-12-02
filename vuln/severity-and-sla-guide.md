# Severity and remediation target guide

## CVSS score to severity

Uses the CVSS v3.x qualitative bands. Greenbone shows a severity score per result;
use that score unless a manual check shows it is wrong, and note why in the log.

| CVSS base score | Severity | Write in the `severity` column |
|---|---|---|
| 9.0 to 10.0 | Critical | critical |
| 7.0 to 8.9 | High | high |
| 4.0 to 6.9 | Medium | medium |
| 0.1 to 3.9 | Low | low |
| 0.0 | None / log only | info |

## Remediation targets (SAMPLE ONLY)

These numbers are samples for a practice lab. They are not a policy from any
organisation. A real team would take them from its own approved policy.

| Severity | SAMPLE target to remediate or accept risk | SAMPLE escalate if not started within |
|---|---|---|
| critical | SAMPLE: 7 days | SAMPLE: 1 day |
| high | SAMPLE: 30 days | SAMPLE: 5 days |
| medium | SAMPLE: 90 days | SAMPLE: 30 days |
| low | SAMPLE: next maintenance window | not required |
| info | no action unless useful | not required |

## Adjusting the rating

Move a rating up or down one level only with a written reason, for example:
- Up: the service is reachable from outside the lab network, or a public exploit exists.
- Down: the affected service is not running, or a compensating control blocks access.
