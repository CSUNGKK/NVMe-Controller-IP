import sys
from pathlib import Path

from pyslang import driver


def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parents[2]).resolve()
    rtl_root = root / "20_RTL"
    exts = {".v", ".sv"}
    header_exts = {".svh", ".vh"}

    headers = [
        p for p in sorted(rtl_root.rglob("*"))
        if p.suffix in header_exts and "BFM_INC" not in p.as_posix()
    ]
    prelude = []
    for p in headers:
        text = p.read_text(errors="ignore")
        define_count = sum(1 for line in text.splitlines() if line.strip().startswith("`define"))
        if define_count >= 10:
            prelude.append(p)

    incdirs = sorted({
        str(p.parent) for p in rtl_root.rglob("*")
        if p.suffix in exts or p.suffix in header_exts
    })

    checked = 0
    failed = []
    for p in sorted(rtl_root.rglob("*")):
        if not (p.is_file() and p.suffix in exts):
            continue
        checked += 1
        drv = driver.Driver()
        drv.addStandardArgs()
        opts = driver.CommandLineOptions()
        opts.ignoreProgramName = True
        opts.ignoreDuplicates = True
        args = ["--single-unit", "--ignore-unknown-modules"]
        for d in incdirs:
            args.append(f"-I{d}")
        for h in prelude:
            args.append(f'"{h.as_posix()}"')
        args.append(f'"{p.as_posix()}"')
        ok = drv.parseCommandLine(" ".join(args), opts)
        if ok:
            ok = drv.processOptions() and drv.parseAllSources()
        errors = drv.diagEngine.numErrors if drv.diagEngine else 1
        if not ok or errors:
            rel = p.relative_to(root).as_posix()
            failed.append(rel)
            print(f"FAIL {rel} errors={errors}")

    print(f"files checked: {checked}, failures: {len(failed)}")
    return 1 if failed or checked == 0 else 0


if __name__ == "__main__":
    raise SystemExit(main())