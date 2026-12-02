# Escalation criteria

Use this list to decide whether a finding stays with L1 or goes to L2 or the
system owner. If any line in "Escalate now" is true, escalate.

## Escalate now (to L2 and the system owner)

- Severity is critical, or high on a service reachable from outside the lab network.
- There are signs the weakness may already have been used (odd accounts, unknown
  processes, changed files).
- The fix needs a change L1 is not allowed to make (reboot of a shared system,
  firewall change, application code change).
- A remediation target from the severity guide has been missed.

## Escalate to the system owner (normal priority)

- Medium findings that need a patch or config change on a system L1 does not run.
- A risk acceptance or exception is being requested.
- The same finding has come back after it was closed.

## Keep with L1

- Low or info findings with a documented, approved standard fix.
- Results that a manual check shows are false positives (record the evidence).

## Every escalation

- Use `escalation-note-template.md`.
- Log `escalated_to` and `escalation_date` in the vulnerability log.
- Record when the receiver acknowledged it, for the metrics sheet.
