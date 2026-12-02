# RUN.md

Step by step guide for running this lab yourself. Everything is local, costs $0 and
needs no cloud account. Nothing here has been run yet; the logs and metrics files
start empty and should only ever hold what you actually observe.

## Requirements

**Greenbone Community Containers** (hardware requirements from Greenbone's container
docs, https://greenbone.github.io/docs/latest/22.4/container/):

| Component | Minimal | Recommended |
|---|---|---|
| CPU Cores (Compute) | 2 | 4 |
| Random-Access Memory (RAM) | 4 GB | 8 GB |
| Available Storage | 20 GB | 60 GB |

The first start downloads and loads the Greenbone Community Feed. This can take from
several minutes to hours, and scans run before it finishes give incomplete results.

**Target VM:** Ubuntu 24.04 LTS in VirtualBox with 1 vCPU, 2 GB RAM and 15 GB disk.

**Practical total:** about 8 to 10 GB RAM free on the host.

**Software on the host:** Docker Engine with the Compose plugin
(https://docs.docker.com/engine/install/), VirtualBox (https://www.virtualbox.org/),
and curl.

**Network and scope:** put the VM on a host-only or NAT network. Scan only this VM,
which you own. Never scan any other machine or network.

## 1. Prepare the VM

1. Install Ubuntu 24.04 LTS Server in VirtualBox with the sizes above.
2. Use a host-only adapter (for example the 192.168.56.0/24 network) or NAT with port
   forwarding.
3. Note the VM IP address.
4. Take a snapshot named `clean-baseline` before changing anything.

## 2. Set local variables

```bash
cp .env.example .env
# edit .env: SCAN_TARGET_IP, SSH_ALLOW_FROM and your new GVM_ADMIN_PASSWORD
```

`.env` is git-ignored. Do not commit it.

## 3. Start Greenbone Community Edition

```bash
./scripts/setup-greenbone.sh
```

The script downloads Greenbone's official `compose.yaml` from
https://greenbone.github.io/docs/latest/_static/compose.yaml into
`$HOME/greenbone-community-edition`, then runs `docker compose pull` and
`docker compose up -d`. The compose file belongs to Greenbone and is not stored in
this repo. Watch progress with:

```bash
docker compose -f "$HOME/greenbone-community-edition/compose.yaml" logs -f
```

## 4. Change the admin password and log in

Greenbone's docs state the containers create a user `admin` with password `admin`.
Change it before logging in (use single quotes around the password):

```bash
docker compose -f "$HOME/greenbone-community-edition/compose.yaml" \
  exec -u gvmd gvmd gvmd --user=admin --new-password='YOUR_NEW_PASSWORD'
```

Open https://127.0.0.1 in a browser on the host. The upstream file binds the web
ports to 127.0.0.1; keep it that way so the UI is not reachable from the network.

## 5. Wait for the feed

In the web UI open Administration > Feed Status and wait until all feeds are current.

## 6. Run the first scan

Follow `scan/scan-runbook.md`: create the target (VM IP only), create a task with the
Full and fast scan config, start it, and export the report into a local `exports/`
folder (git-ignored).

## 7. Log real findings

For each real result, add a row to `vuln/vulnerability-and-escalation-log.csv`.
Rate it with `vuln/severity-and-sla-guide.md`. If the scan finds nothing worth
logging, leave the file as it is and note that in your own records.

## 8. Escalate one real finding

Pick one logged finding that meets `escalation/escalation-criteria.md` (or, if none
does, the highest rated one) and write a note from
`escalation/escalation-note-template.md`. Fill `escalated_to` and `escalation_date`.

## 9. Apply the controls on the VM

Keep the VirtualBox console window open while doing this, in case SSH is cut off.

```bash
# on the VM, from a copy of this repo
SSH_ALLOW_FROM=<your-host-ip> ./scripts/apply-ufw-baseline.sh --web   # dry run, read the plan
SSH_ALLOW_FROM=<your-host-ip> ./scripts/apply-ufw-baseline.sh --web --yes
```

Then the nginx headers:

```bash
sudo apt update && sudo apt install -y nginx
sudo cp config/nginx-security-headers.conf /etc/nginx/snippets/security-headers.conf
# add this line inside the server { } block of /etc/nginx/sites-available/default:
#   include /etc/nginx/snippets/security-headers.conf;
sudo nginx -t && sudo systemctl reload nginx
curl -I http://<vm-ip>/     # from the host; confirm the headers are present
```

## 10. Rescan and record the retest

Re-run the same task in Greenbone. Fill `remediation_action`, `remediation_date`,
`retest_date` and `retest_result` for each row you fixed.

## 11. Update the metrics sheet

Add one row to `metrics/is-metrics-template.csv` calculated from your real log, as
described in `metrics/metrics-notes.md`.

## 12. Fill the proof of concept template

Complete `poc/poc-evaluation-template.md` on paper or in a copy, comparing one
on-premise option and one cloud free-tier option from public docs. No account needed.

## 13. Shut down and clean up

```bash
docker compose -f "$HOME/greenbone-community-edition/compose.yaml" down -v
```

`-v` removes the Greenbone volumes, including feed data and scan results, so export
anything you want to keep first. Power off the VM, and restore `clean-baseline` if
you want to start over.

## Troubleshooting

- **Feed not ready / scan configs missing:** the feed is still loading. Wait, and
  check `docker compose ... logs -f gvmd ospd-openvas` for progress.
- **Low memory / containers restarting:** close other programs, lower the VM to 2 GB,
  and check `docker stats`. Below the minimal figures above, expect failures.
- **Port clash on 443 or 9392:** another program on the host already uses the port.
  Stop it, or check with `sudo ss -ltnp | grep -E ':(443|9392)'`.
- **SSH lost after UFW:** use the VirtualBox console, then
  `sudo ufw allow from <your-host-ip> to any port 22 proto tcp`.

## What you may say on your resume after this

Only after you have done the steps, and only for the steps you actually did:

- You ran Greenbone Community Edition scans against a local Ubuntu VM you own.
- You logged the real findings with severity and owner in the vulnerability log.
- You escalated one finding with an escalation note.
- You applied the UFW baseline and nginx security headers and checked them with
  `curl -I` and a rescan, and recorded the retest.
- You updated the metrics sheet from your own log.
- You completed one written on-premise versus cloud proof of concept comparison.

Leave out anything you skipped. Until then, describe this work as files you wrote.
