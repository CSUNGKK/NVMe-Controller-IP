import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


def find_tool(name, env_name):
    configured = os.environ.get(env_name)
    if configured:
        return configured
    direct = shutil.which(name)
    if direct:
        return direct
    candidates = [
        f"/home/user/tools/iverilog11/usr/bin/{name}",
        f"/home/user/tools/iverilog12/usr/bin/{name}",
        f"/home/user/tools/iverilog/usr/bin/{name}",
        f"/home/user/tools/iverilog/bin/{name}",
    ]
    for candidate in candidates:
        if Path(candidate).exists():
            return candidate
    return None


def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parents[2]).resolve()
    rtl_root = root / "20_RTL"
    test_root = root / "40_VERIF" / "V03_TESTCASE"

    cases = [
        (
            "tc01_sync_fifo",
            "tc01_sync_fifo_tb.sv",
            "tc01_sync_fifo_tb",
            ["31_COMMON/31_02_COMMON/31_02_01_COMMON_RTL/nvmc_sync_fifo.v"],
        ),
        (
            "tc02_arb_rr",
            "tc02_arb_rr_tb.sv",
            "tc02_arb_rr_tb",
            [
                "31_COMMON/31_01_ARB/31_01_01_ARB_RTL/nvmc_arb_rr.v",
                "31_COMMON/31_01_ARB/31_01_01_ARB_RTL/nvmc_arb_sel.v",
            ],
        ),
        (
            "tc03_media_aes_cfg",
            "tc03_media_aes_cfg_tb.sv",
            "tc03_media_aes_cfg_tb",
            ["23_CMD_PATH/23_02_SQ/23_02_03_MEDIA_AES/23_02_03_01_MEDIA_AES_RTL/nvmc_media_aes_cfg.sv"],
        ),
        (
            "tc04_pmr_health_target",
            "tc04_pmr_health_target_tb.sv",
            "tc04_pmr_health_target_tb",
            [
                "24_DATA_PATH/24_01_DMA/24_01_02_DMA_RTL/nvmc_pmr_health_decode.sv",
                "24_DATA_PATH/24_01_DMA/24_01_02_DMA_RTL/nvmc_dma_pmr_target.sv",
            ],
        ),
        (
            "tc05_port_reset",
            "tc05_port_reset_tb.sv",
            "tc05_port_reset_tb",
            ["22_PORT/22_01_PORT_RTL/nvmc_port_reset.v"],
        ),
        (
            "tc06_bfm_prio_enc32",
            "tc06_bfm_prio_enc32_tb.sv",
            "tc06_bfm_prio_enc32_tb",
            ["25_RESOURCE_MGMT/25_01_BFM/25_01_02_BFM_RTL/bfm_prio_enc32.sv"],
        ),
        (
            "tc07_pcie6_cq_map",
            "tc07_pcie6_cq_map_tb.sv",
            "tc07_pcie6_cq_map_tb",
            ["21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cq_map_2048.v"],
        ),
        (
            "tc08_pcie6_cq_csr",
            "tc08_pcie6_cq_csr_tb.sv",
            "tc08_pcie6_cq_csr_tb",
            ["21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cq_csr_2048.v"],
        ),
        (
            "tc09_pcie6_msix",
            "tc09_pcie6_msix_tb.sv",
            "tc09_pcie6_msix_tb",
            ["21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_msix_2178.v"],
        ),
        (
            "tc10_arch_cq_completion_msix",
            "tc10_arch_cq_completion_msix_tb.sv",
            "tc10_arch_cq_completion_msix_tb",
            [
                "21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cq_csr_2048.v",
                "21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cq_map_2048.v",
                "21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cq_wr_2048.v",
                "21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_msix_2178.v",
            ],
        ),
        (
            "tc11_arch_io_read_encrypt_pmr",
            "tc11_arch_io_read_encrypt_pmr_tb.sv",
            "tc11_arch_io_read_encrypt_pmr_tb",
            [
                "23_CMD_PATH/23_02_SQ/23_02_03_MEDIA_AES/23_02_03_01_MEDIA_AES_RTL/nvmc_media_aes_cfg.sv",
                "24_DATA_PATH/24_01_DMA/24_01_02_DMA_RTL/nvmc_pmr_health_decode.sv",
                "24_DATA_PATH/24_01_DMA/24_01_02_DMA_RTL/nvmc_dma_pmr_target.sv",
            ],
        ),
        (
            "tc12_arch_boot_ns_isolation",
            "tc12_arch_boot_ns_isolation_tb.sv",
            "tc12_arch_boot_ns_isolation_tb",
            ["25_RESOURCE_MGMT/25_02_BOOT_NS/25_02_01_BOOT_NS_RTL/nvmc_boot_ns.v"],
        ),
        (
            "tc13_arch_plp_powerfail",
            "tc13_arch_plp_powerfail_tb.sv",
            "tc13_arch_plp_powerfail_tb",
            ["29_PLP/29_01_PLP_RTL/nvmc_plp.v"],
        ),
        (
            "tc14_arch_media_quota",
            "tc14_arch_media_quota_tb.sv",
            "tc14_arch_media_quota_tb",
            ["27_MEDIA/27_01_MEDIA_RTL/nvmc_media_quota.v"],
        ),
        (
            "tc15_arch_drbb_channel_arb",
            "tc15_arch_drbb_channel_arb_tb.sv",
            "tc15_arch_drbb_channel_arb_tb",
            [
                "24_DATA_PATH/24_02_DRBB/24_02_02_DRBB_RTL/nvmc_drbb_arb16.sv",
                "31_COMMON/31_01_ARB/31_01_01_ARB_RTL/nvmc_arb_rot.v",
                "31_COMMON/31_01_ARB/31_01_01_ARB_RTL/nvmc_arb_rr.v",
                "31_COMMON/31_01_ARB/31_01_01_ARB_RTL/nvmc_arb_sel.v",
            ],
        ),
        (
            "tc16_arch_cmb_pmr_guard",
            "tc16_arch_cmb_pmr_guard_tb.sv",
            "tc16_arch_cmb_pmr_guard_tb",
            ["21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cmb_pmr_guard.v"],
        ),
        (
            "tc17_arch_media_overlap_quota_arb",
            "tc17_arch_media_overlap_quota_arb_tb.sv",
            "tc17_arch_media_overlap_quota_arb_tb",
            [
                "27_MEDIA/27_01_MEDIA_RTL/nvmc_media_ovlp.v",
                "27_MEDIA/27_01_MEDIA_RTL/nvmc_media_quota.v",
                "27_MEDIA/27_01_MEDIA_RTL/nvmc_media_arb.v",
            ],
        ),
        (
            "tc18_arch_media_job_l2p",
            "tc18_arch_media_job_l2p_tb.sv",
            "tc18_arch_media_job_l2p_tb",
            [
                "27_MEDIA/27_01_MEDIA_RTL/nvmc_job_track.v",
                "27_MEDIA/27_01_MEDIA_RTL/nvmc_l2p_owner.v",
            ],
        ),
        (
            "tc19_arch_ns_resv_persist",
            "tc19_arch_ns_resv_persist_tb.sv",
            "tc19_arch_ns_resv_persist_tb",
            [
                "25_RESOURCE_MGMT/25_04_NS/25_04_01_NS_RTL/nvmc_ns_subsys.v",
                "25_RESOURCE_MGMT/25_04_NS/25_04_01_NS_RTL/nvmc_ns_mgr.v",
                "25_RESOURCE_MGMT/25_04_NS/25_04_01_NS_RTL/nvmc_ns_owner.v",
                "25_RESOURCE_MGMT/25_04_NS/25_04_01_NS_RTL/nvmc_resv_mgr.v",
                "25_RESOURCE_MGMT/25_04_NS/25_04_01_NS_RTL/nvmc_resv_persist_replay.v",
                "25_RESOURCE_MGMT/25_04_NS/25_04_01_NS_RTL/nvmc_resv_persist_store.v",
                "25_RESOURCE_MGMT/25_04_NS/25_04_01_NS_RTL/nvmc_resv_crc32.v",
            ],
        ),
        (
            "tc20_arch_pcie6_func_cmbpmr_error",
            "tc20_arch_pcie6_func_cmbpmr_error_tb.sv",
            "tc20_arch_pcie6_func_cmbpmr_error_tb",
            [
                "21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_function_map.v",
                "21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cmb_pmr_regs.v",
                "21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cmb_pmr_guard.v",
                "21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_error.v",
            ],
        ),
    ]

    iverilog = find_tool("iverilog", "IVERILOG")
    vvp = find_tool("vvp", "VVP")
    if not iverilog or not vvp:
        print("iverilog or vvp not found")
        return 2

    failed = 0
    passed = 0
    with tempfile.TemporaryDirectory(prefix="nvmc_tc_") as tmp:
        tmp_path = Path(tmp)
        for name, tb_name, top_name, sources in cases:
            tb_path = test_root / tb_name
            source_paths = [rtl_root / source for source in sources]
            missing = [str(p) for p in source_paths + [tb_path] if not p.exists()]
            if missing:
                print(f"FAIL {name} missing={missing}")
                failed += 1
                continue
            sim_path = tmp_path / f"{name}.vvp"
            compile_cmd = [
                iverilog,
                "-g2012",
                "-s",
                top_name,
                "-o",
                str(sim_path),
                *[str(p) for p in source_paths],
                str(tb_path),
            ]
            compiled = subprocess.run(compile_cmd, capture_output=True, text=True, timeout=120)
            if compiled.returncode != 0:
                print(f"FAIL {name} compile")
                print(compiled.stdout)
                print(compiled.stderr)
                failed += 1
                continue
            run_cmd = [vvp, str(sim_path)]
            ran = subprocess.run(run_cmd, capture_output=True, text=True, timeout=60)
            output = ran.stdout + ran.stderr
            if ran.returncode == 0 and "TEST_PASS" in output:
                print(f"PASS {name}")
                passed += 1
            else:
                print(f"FAIL {name} run")
                print(output)
                failed += 1

    print(f"testcases passed: {passed}, failed: {failed}")
    return 0 if failed == 0 and passed > 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())