"""Build two reproducible source archives using explicit public file lists."""
from hashlib import sha256
from pathlib import Path
import posixpath
import re
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"
VERSION = (ROOT / "VERSION").read_text(encoding="utf-8").strip()
if not re.fullmatch(r"\d+\.\d+\.\d+(?:-(?:beta|rc)\.\d+)?", VERSION):
    raise ValueError("Check VERSION")
NAME = "MT5-Risk-Manager-v" + VERSION

HEADERS = """AccountMonitor AlertManager Dashboard DrawdownManager Languages MarketMonitor
ReportExporter RiskCalculator Settings Statistics""".split()
INSTALL = ["RiskManager.mq5", "RiskMath.mqh", "LICENSE", "VERSION"] + [
    f"Include/{module}.mqh" for module in HEADERS]
PROJECT = INSTALL + """
.gitattributes .gitignore .github/ISSUE_TEMPLATE/bug.md .github/ISSUE_TEMPLATE/demo.md
.github/ISSUE_TEMPLATE/feature.md .github/PULL_REQUEST_TEMPLATE.md .github/workflows/check.yml
CHANGELOG.md CODE_OF_CONDUCT.md CONTRIBUTING.md GITHUB.md INSTALLATION.md README.md ROADMAP.md
SECURITY.md TESTING.md assets/calculator.png assets/gujarati.png assets/hindi.png
docs/AUDIT.md docs/COMMUNITY.md docs/OSS_READINESS.md docs/RELEASE_CHECKLIST.md
docs/RESULTS.md docs/USER_MANUAL.md tests/NativeChecks.mq5 tests/broker.stub tests/check.py
tests/check_csv.py tests/compile.ps1 tests/package.py tests/risk.cpp tests/run-native.ps1
""".split()


def validate():
    assert len(PROJECT) == len(set(PROJECT))
    for name in PROJECT:
        path = ROOT / name
        assert path.is_file() and path.resolve() == path and path.stat().st_size > 0, name
        if name.endswith(".md"):
            body = path.read_text(encoding="utf-8")
            assert "§" not in body
            if name in ("README.md", "CHANGELOG.md", "docs/RESULTS.md", "docs/USER_MANUAL.md"):
                assert VERSION in body, name
            links = re.findall(r'\]\(([^)]+)\)|<img src="([^"]+)"', body)
            for a, b in links:
                ref = (a or b).split("#")[0]
                if not ref or ref.startswith("https://"):
                    continue
                destination = posixpath.normpath(posixpath.join(posixpath.dirname(name), ref))
                assert destination in PROJECT, (name, destination)
    includes = re.findall(r'#include "([^"]+)"', (ROOT / "RiskManager.mq5").read_text(encoding="utf-8-sig"))
    assert {f.replace("\\", "/") for f in includes} == {f for f in INSTALL if f.endswith(".mqh")}
    print("Passed local documentation links, version and package manifest")


def package(suffix, folder, files):
    archive = DIST / (NAME + suffix + ".zip")
    paths = {folder + "/" + name: ROOT / name for name in sorted(files)}
    with ZipFile(archive, "w") as bundle:
        for name, path in paths.items():
            item = ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
            item.create_system = 3
            item.external_attr = 0o100644 << 16
            item.compress_type = ZIP_DEFLATED
            bundle.writestr(item, path.read_bytes())
    with ZipFile(archive) as bundle:
        assert bundle.testzip() is None and bundle.namelist() == list(paths)
        for name, path in paths.items():
            assert bundle.read(name) == path.read_bytes(), name
    digest = sha256(archive.read_bytes()).hexdigest()
    print(f"Verified {len(paths)} files in {archive.name}")
    return f"{digest}  {archive.name}\n"


if __name__ == "__main__":
    validate()
    DIST.mkdir(exist_ok=True)
    result = package("", NAME, PROJECT)
    result += package("-MT5", "RiskManager-" + VERSION, INSTALL)
    (DIST / "SHA256SUMS.txt").write_bytes(result.encode("ascii"))
