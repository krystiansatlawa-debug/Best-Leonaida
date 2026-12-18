"""Embed the locally credited reference images in the offline Phone Kit page."""
from pathlib import Path
import base64
import json

root = Path(__file__).resolve().parents[1]
data = json.loads((root / "media/catalog.json").read_text())
for group in ("cars", "shops"):
    for item in data[group]:
        raw = (root / item["file"]).read_bytes()
        item["image"] = "data:image/jpeg;base64," + base64.b64encode(raw).decode()
template = (root / "ui/index.template.html").read_text()
output = root / "scripts/phone_kit/apps/bvdealers/index.html"
output.write_text(template.replace("__DATA__", json.dumps(data, ensure_ascii=False).replace("<", "\\u003c")))
print(output)
