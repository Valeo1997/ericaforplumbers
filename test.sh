#!/usr/bin/env bash
# Local, read-only validation. Never submits leads or calls external APIs.
set -euo pipefail
cd "$(dirname "$0")"

python3 - <<'PY'
from pathlib import Path

required = [
    "index.html", "how-it-works.html", "contact.html", "fit-check.html", "support.js",
    "_ds/industry-3aea3141-efc1-4b55-9c2c-a430dc95eefe/styles.css",
    "_ds/industry-3aea3141-efc1-4b55-9c2c-a430dc95eefe/_ds_bundle.js",
]
for name in required:
    path = Path(name)
    assert path.is_file() and path.stat().st_size > 0, f"Missing or empty: {name}"

for name in required:
    if name.endswith(".html"):
        text = Path(name).read_text(encoding="utf-8")
        assert 'name="viewport"' in text, f"Missing viewport meta: {name}"
        assert "(555) 019-2884" not in text, f"Placeholder phone remains: {name}"
        assert 'action="/api/lead"' not in text, f"Dead form endpoint remains: {name}"

for name in ["contact.html", "fit-check.html"]:
    text = Path(name).read_text(encoding="utf-8")
    assert "https://n8n.ericka-ai.com/webhook/website-lead" in text, f"Lead webhook missing: {name}"
    assert 'name="website"' in text, f"Honeypot missing: {name}"
    assert 'name="sms_consent"' in text, f"SMS consent field missing: {name}"
    assert "https://ericka-ai.com/privacy.html" in text, f"Privacy link missing: {name}"
    assert "https://ericka-ai.com/terms.html" in text, f"Terms link missing: {name}"

print("Static checks passed: pages, forms, consent, phone, and legal links.")
PY
