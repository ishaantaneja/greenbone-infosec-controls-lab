# greenbone-infosec-controls-lab

Files and templates for a small, local information security lab: one vulnerability
scanner, one firewall control, one web header control, and the paperwork that goes
around them (logging, escalation, metrics, reviews and a proof of concept comparison).

These files have not been run. They are written to be followed step by step in RUN.md.

## Stack

- Greenbone Community Edition (OpenVAS scanner and GVM) using Greenbone's official
  community containers and the free Greenbone Community Feed. The compose file is
  upstream and is downloaded at run time by `scripts/setup-greenbone.sh`; it is not
  stored in this repo.
- Ubuntu 24.04 LTS VM in VirtualBox as the only scan target
- UFW on that VM (`scripts/apply-ufw-baseline.sh`)
- nginx security headers on that VM (`config/nginx-security-headers.conf`)
- Markdown and CSV files for logs, metrics, escalation, reviews and procedures

## Start here

Read [RUN.md](RUN.md). Everything runs locally at no cost and needs no cloud account.

License: MIT
