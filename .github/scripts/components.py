"""Print the release's "What's inside" table: every pinned component version.

Read from the Terraform of the macOS setup (local-k8s/scripts/macos), so the
table is always what this tag actually installs.
"""
import re
from pathlib import Path

TF = Path(__file__).resolve().parents[2] / "local-k8s/scripts/macos"


def default(var: str) -> str:
    text = (TF / "infra/variables.tf").read_text()
    m = re.search(r'variable\s+"%s"\s*{[^}]*?default\s*=\s*"?([^"\n]+)"?' % var, text)
    return m.group(1).strip() if m else "?"


rows = [("Kubernetes (kubeadm, kubelet)", default("kube_version"), "apt package"),
        ("Ubuntu on the VMs", default("ubuntu_image"), "Multipass image")]
for path in sorted((TF / "apps").glob("*.tf")):
    for block in re.findall(r'^resource\s+"helm_release"\s+"\w+"\s*{(.*?)^}', path.read_text(), re.S | re.M):
        chart = re.search(r'^\s*chart\s*=\s*"([^"]+)"', block, re.M)
        version = re.search(r'^\s*version\s*=\s*"([^"]+)"', block, re.M)
        if chart and version:
            rows.append((f"{chart.group(1)} chart", version.group(1), f"apps/{path.name}"))

print("\n## What's inside\n")
print("| Component | Version | Defined in |")
print("| --- | --- | --- |")
for name, version, where in rows:
    print(f"| {name} | `{version}` | {where} |")
