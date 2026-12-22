import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


def find_verilator():
    configured = os.environ.get("VERILATOR")
    if configured:
        return configured
    direct = shutil.which("verilator")
    if direct:
        return direct
    for candidate in (
        "/home/user/tools/oss-cad/bin/verilator",
        "/usr/local/bin/verilator",
        "/usr/bin/verilator",
    ):
        if Path(candidate).exists():
            return candidate
    return None


def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parents[2]).resolve()
    rtl_root = root / "20_RTL"
    test_root = root / "40_VERIF" / "V03_TESTCASE"
    tb_path = test_root / "tc21_top_arch_bringup_tb.sv"
    sram_path = test_root / "nvmc_sram_sim_models.sv"
    top_name = "tc21_top_arch_bringup_tb"
    verilator = find_verilator()
    if not verilator:
        print("verilator not found")
        return 2
    if not tb_path.exists() or not sram_path.exists():
        print("FAIL top testbench or sram model missing")
        return 2
    rtl_files = sorted(
        str(p)
        for p in rtl_root.rglob("*")
        if p.is_file() and p.suffix in (".v", ".sv")
    )
    inc_dirs = sorted({"-I" + str(p) for p in rtl_root.rglob("*") if p.is_dir()})
    jobs = os.environ.get("VERILATOR_JOBS", "2")
    with tempfile.TemporaryDirectory(prefix="nvmc_top_tc_") as tmp:
        build_dir = Path(tmp) / "obj"
        cmd = [
            verilator,
            "--cc",
            "--exe",
            "--main",
            "--timing",
            "--verilate-jobs",
            "1",
            "-O0",
            "--output-split",
            "4000",
            "-Wno-fatal",
            "-Wno-lint",
            "-Wno-style",
            "-Wno-USEBEFOREDECL",
            "-Wno-MULTIDRIVEN",
            "-Wno-ALWNEVER",
            "-Wno-BLKANDNBLK",
            "--Mdir",
            str(build_dir),
            "--top-module",
            top_name,
            *inc_dirs,
            *rtl_files,
            str(sram_path),
            str(tb_path),
        ]
        compiled = subprocess.run(cmd, capture_output=True, text=True, timeout=int(os.environ.get("NVMC_TOP_COMPILE_TIMEOUT", "1200")))
        if compiled.returncode != 0:
            print("FAIL top compile")
            print(compiled.stdout[-8000:])
            print(compiled.stderr[-8000:])
            return 1
        build = subprocess.run(
            [
                "make",
                "-f",
                f"V{top_name}.mk",
                "-j",
                jobs,
                "OPT_FAST=-O0",
                "OPT_SLOW=-O0",
                f"V{top_name}",
            ],
            cwd=str(build_dir),
            capture_output=True,
            text=True,
            timeout=int(os.environ.get("NVMC_TOP_BUILD_TIMEOUT", "3600")),
        )
        if build.returncode != 0:
            print("FAIL top build")
            print(build.stdout[-8000:])
            print(build.stderr[-8000:])
            return 1
        binary = build_dir / f"V{top_name}"
        ran = subprocess.run([str(binary)], capture_output=True, text=True, timeout=int(os.environ.get("NVMC_TOP_RUN_TIMEOUT", "300")))
        output = ran.stdout + ran.stderr
        if ran.returncode == 0 and "TEST_PASS" in output:
            print(f"PASS {top_name}")
            print(output.strip())
            return 0
        print("FAIL top run")
        print(output[-8000:])
        return 1


if __name__ == "__main__":
    raise SystemExit(main())