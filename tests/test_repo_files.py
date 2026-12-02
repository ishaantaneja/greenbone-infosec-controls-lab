"""Offline checks for the repo files. No network, Docker or VM needed."""
import csv
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

VULN_HEADER = (
    "id,cve,asset,port_or_service,cvss,severity,found_date,owner,status,"
    "escalated_to,escalation_date,remediation_action,remediation_date,"
    "retest_date,retest_result,notes"
).split(",")
METRICS_HEADER = (
    "period,vulns_open,vulns_closed,critical_open,high_open,avg_days_to_close,"
    "sla_met_percent,incidents_escalated,escalations_acknowledged_in_sla,"
    "controls_checked,exceptions_open"
).split(",")

TEXT_SUFFIXES = {".md", ".sh", ".conf", ".csv", ".py", ".example", ".gitignore", ""}


def repo_text_files():
    for path in ROOT.rglob("*"):
        if not path.is_file():
            continue
        parts = set(path.relative_to(ROOT).parts)
        if parts & {".git", "__pycache__", ".pytest_cache"}:
            continue
        if path.suffix in TEXT_SUFFIXES or path.name.startswith("."):
            yield path


def read_csv(rel):
    with open(ROOT / rel, newline="", encoding="utf-8") as fh:
        return [row for row in csv.reader(fh) if row]


def test_vuln_log_header_only():
    rows = read_csv("vuln/vulnerability-and-escalation-log.csv")
    assert rows[0] == VULN_HEADER
    assert len(rows) == 1, "vulnerability log must have zero data rows"


def test_metrics_header_only():
    rows = read_csv("metrics/is-metrics-template.csv")
    assert rows[0] == METRICS_HEADER
    assert len(rows) == 1, "metrics template must have zero data rows"


def test_nginx_snippet_headers():
    text = (ROOT / "config/nginx-security-headers.conf").read_text(encoding="utf-8")
    active = "\n".join(l for l in text.splitlines() if not l.strip().startswith("#"))
    for header in (
        "X-Content-Type-Options",
        "X-Frame-Options",
        "Referrer-Policy",
        "Content-Security-Policy",
    ):
        assert re.search(rf"^\s*add_header\s+{header}\b", active, re.M), header
    assert re.search(r"^\s*server_tokens\s+off;", active, re.M)
    # HSTS is present but commented out as HTTPS only
    assert re.search(r"^\s*#\s*add_header\s+Strict-Transport-Security", text, re.M)
    assert "HTTPS ONLY" in text


def test_ufw_script_safety():
    text = (ROOT / "scripts/apply-ufw-baseline.sh").read_text(encoding="utf-8")
    assert "set -euo pipefail" in text
    assert "ufw disable" not in text
    assert "ufw reset" not in text
    assert "--yes" in text and "Dry run" in text
    assert 'if [ "$APPLY" -ne 1 ]' in text
    assert "SSH_ALLOW_FROM" in text
    assert "console" in text.lower()


def test_setup_script_downloads_upstream_compose():
    text = (ROOT / "scripts/setup-greenbone.sh").read_text(encoding="utf-8")
    assert "set -euo pipefail" in text
    assert "https://greenbone.github.io/docs/latest/_static/compose.yaml" in text
    assert "docker compose" in text and " pull" in text and "up -d" in text
    assert "--new-password" not in text, "setup script must not set passwords"


def test_no_compose_file_committed():
    names = {p.name for p in ROOT.rglob("*") if ".git" not in p.parts}
    assert not names & {"compose.yaml", "compose.yml", "docker-compose.yml", "docker-compose.yaml"}


def test_readme_sentence_and_length():
    text = (ROOT / "README.md").read_text(encoding="utf-8")
    assert "These files have not been run." in text
    assert len(text.splitlines()) <= 30


def test_no_long_dashes():
    bad = []
    for path in repo_text_files():
        text = path.read_text(encoding="utf-8")
        if "\u2014" in text or "\u2013" in text:
            bad.append(str(path.relative_to(ROOT)))
    assert not bad, f"long dashes found in: {bad}"


def test_env_example_placeholders_and_gitignore():
    env = (ROOT / ".env.example").read_text(encoding="utf-8")
    values = dict(
        line.split("=", 1) for line in env.splitlines()
        if line and not line.startswith("#")
    )
    assert values.get("GVM_ADMIN_PASSWORD") == "CHANGE_ME"
    assert values.get("SCAN_TARGET_IP") == ""
    ignore = (ROOT / ".gitignore").read_text(encoding="utf-8").splitlines()
    assert ".env" in ignore
    assert "greenbone-community-edition/" in ignore
    assert "*.pdf" in ignore


SECRET_PATTERNS = [
    re.compile(r"AKIA[0-9A-Z]{16}"),
    re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----"),
    re.compile(r"gh[pousr]_[A-Za-z0-9]{30,}"),
    re.compile(r"xox[baprs]-[A-Za-z0-9-]{10,}"),
    re.compile(r"(?i)(password|secret|token)\s*[:=]\s*['\"]?[A-Za-z0-9!@#%^&*]{12,}"),
]


def test_no_obvious_secrets():
    hits = []
    for path in repo_text_files():
        if path.name == "test_repo_files.py":
            continue
        text = path.read_text(encoding="utf-8")
        for pat in SECRET_PATTERNS:
            if pat.search(text):
                hits.append(f"{path.relative_to(ROOT)}: {pat.pattern}")
    assert not hits, hits


def test_no_other_tools_named():
    banned = ["wazuh", "splunk", "servicenow", "nessus", "qualys", "tenable",
              "rapid7", "nuclei", "elastic", "owasp zap"]
    hits = []
    for path in repo_text_files():
        if path.name == "test_repo_files.py":
            continue
        low = path.read_text(encoding="utf-8").lower()
        hits += [f"{path.relative_to(ROOT)}: {b}" for b in banned if b in low]
    assert not hits, hits
