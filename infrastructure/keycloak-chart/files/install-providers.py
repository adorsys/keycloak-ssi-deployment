import hashlib
import json
import os
from pathlib import Path
from urllib.parse import quote, urlparse
from urllib.request import Request, urlopen


def install_provider(repository, prefix, version):
    filename = f"{prefix}-{version}.jar"
    api_url = f"https://api.github.com/repos/{repository}/releases/tags/{quote('v' + version, safe='')}"
    headers = {"Accept": "application/vnd.github+json", "User-Agent": "keycloak-provider-installer"}
    with urlopen(Request(api_url, headers=headers), timeout=30) as response:
        release = json.load(response)

    assets = [asset for asset in release["assets"] if asset["name"] == filename]
    if len(assets) != 1:
        raise ValueError(f"Expected one release asset named {filename}")
    asset = assets[0]
    digest = asset.get("digest") or ""
    download_url = asset["browser_download_url"]
    if not digest.startswith("sha256:") or len(digest) != 71:
        raise ValueError(f"No SHA-256 digest published for {filename}")
    if urlparse(download_url).scheme != "https" or urlparse(download_url).hostname != "github.com":
        raise ValueError(f"Unexpected download URL for {filename}")

    destination = Path(os.environ.get("PROVIDER_DIR", "/providers")) / filename
    temporary = destination.with_suffix(".jar.part")
    checksum = hashlib.sha256()
    try:
        with urlopen(Request(download_url, headers={"User-Agent": headers["User-Agent"]}), timeout=60) as response:
            with temporary.open("wb") as output:
                while chunk := response.read(1024 * 1024):
                    checksum.update(chunk)
                    output.write(chunk)
        if checksum.hexdigest() != digest.removeprefix("sha256:"):
            raise ValueError(f"SHA-256 mismatch for {filename}")
        temporary.chmod(0o644)
        temporary.replace(destination)
    finally:
        temporary.unlink(missing_ok=True)
    print(f"Installed {filename}", flush=True)


Path(os.environ.get("PROVIDER_DIR", "/providers")).mkdir(parents=True, exist_ok=True)
install_provider("ADORSYS-GIS/keycloak-oid4vp-plugin", "keycloak-oid4vp-plugin", os.environ["OID4VP_VERSION"])
install_provider("ADORSYS-GIS/token-status-link", "keycloak-token-status-plugin", os.environ["TOKEN_STATUS_VERSION"])
