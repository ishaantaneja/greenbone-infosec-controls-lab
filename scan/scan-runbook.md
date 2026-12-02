# Scan runbook: Greenbone Community Edition

How to set up and run one unauthenticated network scan of the lab VM from the
Greenbone Security Assistant (GSA) web UI, then read and log the report. Menu names
can shift slightly between GSA releases; follow the closest match.

## Safe scanning rules

- Scan only the Ubuntu VM you own, at the address in `SCAN_TARGET_IP`.
- Keep the VM on a VirtualBox host-only or NAT network.
- Never enter another machine, a work network, a public IP or a range you do not own.
- Take a VM snapshot before the first scan so you can roll back.
- Wait until the feed has finished loading. Scans started before that can be incomplete.

## 1. Check the feed is ready

1. Log in to GSA at https://127.0.0.1.
2. Open Administration > Feed Status.
3. Continue only when every feed shows as current rather than updating.

## 2. Create a port list (optional)

The built-in "All IANA assigned TCP" list is fine for the lab. To make a smaller one:

1. Configuration > Port Lists > New Port List.
2. Name it `lab-common-tcp`, add the ranges you want (for example `T:22,80,443`).
3. Save.

## 3. Create the target

1. Configuration > Targets > New Target.
2. Name: `lab-ubuntu-vm`.
3. Hosts: Manual, enter the VM IP only (a single address, not a range).
4. Port list: the built-in list or `lab-common-tcp`.
5. Alive test: leave the default, or "Consider Alive" if the VM blocks ping.
6. Leave credentials empty for this lab. Save.

## 4. Create and start the task

1. Scans > Tasks > New Task.
2. Name: `lab-ubuntu-vm full and fast`.
3. Scan targets: `lab-ubuntu-vm`.
4. Scanner: OpenVAS Default. Scan Config: Full and fast.
5. Save, then press the start (play) button on the task row.
6. Watch the progress column. Do not change the VM during the scan.

## 5. Read the report

1. When the task status is Done, open the newest report from the task.
2. Sort the Results tab by severity, highest first.
3. For each result note: name, severity score, host and port, the detection
   method, the solution text, and any CVE references.
4. Treat Quality of Detection (QoD) below 70 as a hint to verify by hand before
   acting on it.
5. Export the report (for example as CSV or PDF) into a local `exports/` folder.
   Exports are git-ignored on purpose; keep them off GitHub.

## 6. Log it

- Add one row per real finding to `vuln/vulnerability-and-escalation-log.csv`.
- Rate it with `vuln/severity-and-sla-guide.md`.
- If it meets `escalation/escalation-criteria.md`, write a note from
  `escalation/escalation-note-template.md`.

## 7. Retest

After a fix, re-run the same task (same target, same scan config) so the results
can be compared, and fill `retest_date` and `retest_result` in the log.
