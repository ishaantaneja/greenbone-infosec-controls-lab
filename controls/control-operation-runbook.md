# Control operation runbook

Recurring checks for the lab controls. Each check has a blank log below it. Fill a
row only when you actually do the check.

## Daily

| Check | How |
|---|---|
| Firewall is active | On the VM: `sudo ufw status verbose` shows active with default deny incoming. |
| No unexpected allow rules | Compare the rule list with the baseline in `scripts/apply-ufw-baseline.sh`. |
| Scanner feed is current | GSA: Administration > Feed Status shows current feeds. |

## Weekly

| Check | How |
|---|---|
| Pending OS updates | On the VM: `sudo apt update && apt list --upgradable`. |
| Security headers still sent | `curl -I http://<vm-ip>/` shows the headers from `config/nginx-security-headers.conf`. |
| Open findings past target | Filter the vulnerability log for open rows older than the targets in the severity guide. |

## Monthly

| Check | How |
|---|---|
| Scheduled rescan | Re-run the lab scan task and compare with the previous report. |
| Patch backlog review | Apply pending updates, reboot if needed, note what changed. |
| Container image refresh | Re-run `scripts/setup-greenbone.sh` to pull current upstream images and compose file. |
| Exceptions review | Confirm each open exception still has an owner, a reason and an expiry. |
| Metrics row | Add one row to `metrics/is-metrics-template.csv` per `metrics/metrics-notes.md`. |

## Check log (blank)

| Date | Check | Result (pass / fail) | Action taken | Checked by |
|---|---|---|---|---|
| | | | | |

## Exceptions list (blank)

| Exception ID | Log ID | Control or finding | Reason | Compensating control | Approved by | Expiry |
|---|---|---|---|---|---|---|
| | | | | | | |
