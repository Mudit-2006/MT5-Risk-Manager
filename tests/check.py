"""Offline checks. Run from any directory with Python 3.9+ and g++."""
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def read(path):
    return (ROOT / path).read_text(encoding="utf-8-sig")


def part(module, start, end=None):
    text = read(f"Include/{module}.mqh")
    at = text.index(start)
    return text[at:text.index(end, at) if end else None]


def check_source():
    files = [ROOT / "RiskManager.mq5", *ROOT.glob("*.mqh"), *ROOT.glob("Include/*.mqh")]
    source = "\n".join(read(f) for f in files)
    blocked = r"\b(OrderSend\w*|CTrade|WebRequest|Socket\w+|SendFTP|SendMail|SendNotification|TradeRequest|MqlTradeRequest|ShellExecute\w*)\b|#import"
    assert not re.search(blocked, source, re.I), "Review read-only contract"
    includes = set(re.findall(r'#include "([^"]+)"', source))
    assert {f.relative_to(ROOT).as_posix() for f in files[1:]} == {s.replace("\\", "/") for s in includes}
    version = read("VERSION").strip()
    assert version in read("RiskManager.mq5") and f'#define RM_VERSION "{version}"' in source
    assert 'bool PopupAlerts=false;' in source
    print("Passed include, version and read-only source guards", flush=True)


def run_tests():
    production = "\n".join([
        part("Settings", "struct PlanInputs", "PlanInputs draft;"),
        part("RiskCalculator", "enum PlanStatus"),
        part("MarketMonitor", "bool FreshTick", "int SessionState"),
        part("Statistics", "enum ReportWindow"),
        part("DrawdownManager", "struct Watermark", "string StatePath"),
        part("AccountMonitor", "struct PositionLine", "bool ReadAccount").replace(
            "PositionLine positions[];", "std::vector<PositionLine> positions;"),
        part("AccountMonitor", "bool ReadExposure", "AccountView account;").replace(
            "ZeroMemory(e);", "e=Exposure{};"),
    ])
    math = read("tests/risk.cpp")
    broker = math.split("int main()")[0] + read("tests/broker.stub").replace("// EA_FUNCTIONS", production)
    cxx = os.environ.get("CXX", "g++")
    flags = ["-std=c++17", "-Wall", "-Wextra", "-Werror"]
    # Old 32-bit MinGW otherwise evaluates intermediate products in x87 extended precision.
    machine = subprocess.check_output([cxx, "-dumpmachine"], text=True)
    if re.match(r"(i.86|mingw32)", machine):
        flags += ["-msse2", "-mfpmath=sse"]
    with tempfile.TemporaryDirectory() as temp:
        for name, code in [("risk", math), ("broker", broker)]:
            src = Path(temp) / f"{name}.cpp"
            src.write_text(code, encoding="utf-8")
            exe = src.with_suffix(".exe" if os.name == "nt" else ".out")
            subprocess.run([cxx, *flags, "-I", str(ROOT / "tests"), str(src), "-o", str(exe)], check=True)
            subprocess.run([str(exe)], check=True)


if __name__ == "__main__":
    check_source()
    run_tests()
