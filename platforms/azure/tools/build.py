import json
import subprocess
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DEFINITIONS = (
    ROOT / "policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/azurepolicy.json",
    ROOT / "policyDefinitions/Foundry/Network/DisablePublicNetwork/azurepolicy.json",
)


def write_json(path: Path, value: object) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


for definition_path in DEFINITIONS:
    properties = json.loads(definition_path.read_text())["properties"]
    write_json(definition_path.with_name("azurepolicy.rules.json"), properties["policyRule"])
    write_json(definition_path.with_name("azurepolicy.parameters.json"), properties["parameters"])

subprocess.run(
    ["az", "bicep", "build", "--file", str(ROOT / "templates/azuredeploy.bicep")],
    check=True,
)
