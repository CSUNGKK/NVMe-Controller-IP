# NVMC IP Testcase Description

The testcases are located in the current directory, all use self-checking testbenches, print `TEST_PASS <testcase_name>` on pass, and print `TEST_FAIL <check_item>` on failure.

| Testcase | Testbench file | Top module | Dependent RTL |
|---|---|---|---|
| `tc01_sync_fifo` | `tc01_sync_fifo_tb.sv` | `tc01_sync_fifo_tb` | `31_COMMON/31_02_COMMON/31_02_01_COMMON_RTL/nvmc_sync_fifo.v` |
| `tc02_arb_rr` | `tc02_arb_rr_tb.sv` | `tc02_arb_rr_tb` | `31_COMMON/31_01_ARB/31_01_01_ARB_RTL/nvmc_arb_rr.v`, `nvmc_arb_sel.v` |
| `tc03_media_aes_cfg` | `tc03_media_aes_cfg_tb.sv` | `tc03_media_aes_cfg_tb` | `23_CMD_PATH/23_02_SQ/23_02_03_MEDIA_AES/23_02_03_01_MEDIA_AES_RTL/nvmc_media_aes_cfg.sv` |
| `tc04_pmr_health_target` | `tc04_pmr_health_target_tb.sv` | `tc04_pmr_health_target_tb` | `24_DATA_PATH/24_01_DMA/24_01_02_DMA_RTL/nvmc_pmr_health_decode.sv`, `nvmc_dma_pmr_target.sv` |
| `tc05_port_reset` | `tc05_port_reset_tb.sv` | `tc05_port_reset_tb` | `22_PORT/22_01_PORT_RTL/nvmc_port_reset.v` |
| `tc06_bfm_prio_enc32` | `tc06_bfm_prio_enc32_tb.sv` | `tc06_bfm_prio_enc32_tb` | `25_RESOURCE_MGMT/25_01_BFM/25_01_02_BFM_RTL/bfm_prio_enc32.sv` |
| `tc07_pcie6_cq_map` | `tc07_pcie6_cq_map_tb.sv` | `tc07_pcie6_cq_map_tb` | `21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cq_map_2048.v` |
| `tc08_pcie6_cq_csr` | `tc08_pcie6_cq_csr_tb.sv` | `tc08_pcie6_cq_csr_tb` | `21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cq_csr_2048.v` |
| `tc09_pcie6_msix` | `tc09_pcie6_msix_tb.sv` | `tc09_pcie6_msix_tb` | `21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_msix_2178.v` |
| `tc10_arch_cq_completion_msix` | `tc10_arch_cq_completion_msix_tb.sv` | `tc10_arch_cq_completion_msix_tb` | `21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cq_csr_2048.v`, `nvmc_pcie6_cq_map_2048.v`, `nvmc_pcie6_cq_wr_2048.v`, `nvmc_pcie6_msix_2178.v` |
| `tc11_arch_io_read_encrypt_pmr` | `tc11_arch_io_read_encrypt_pmr_tb.sv` | `tc11_arch_io_read_encrypt_pmr_tb` | `23_CMD_PATH/23_02_SQ/23_02_03_MEDIA_AES/23_02_03_01_MEDIA_AES_RTL/nvmc_media_aes_cfg.sv`, `24_DATA_PATH/24_01_DMA/24_01_02_DMA_RTL/nvmc_pmr_health_decode.sv`, `nvmc_dma_pmr_target.sv` |
| `tc12_arch_boot_ns_isolation` | `tc12_arch_boot_ns_isolation_tb.sv` | `tc12_arch_boot_ns_isolation_tb` | `25_RESOURCE_MGMT/25_02_BOOT_NS/25_02_01_BOOT_NS_RTL/nvmc_boot_ns.v` |
| `tc13_arch_plp_powerfail` | `tc13_arch_plp_powerfail_tb.sv` | `tc13_arch_plp_powerfail_tb` | `29_PLP/29_01_PLP_RTL/nvmc_plp.v` |
| `tc14_arch_media_quota` | `tc14_arch_media_quota_tb.sv` | `tc14_arch_media_quota_tb` | `27_MEDIA/27_01_MEDIA_RTL/nvmc_media_quota.v` |
| `tc15_arch_drbb_channel_arb` | `tc15_arch_drbb_channel_arb_tb.sv` | `tc15_arch_drbb_channel_arb_tb` | `24_DATA_PATH/24_02_DRBB/24_02_02_DRBB_RTL/nvmc_drbb_arb16.sv`, `31_COMMON/31_01_ARB/31_01_01_ARB_RTL/nvmc_arb_rot.v`, `nvmc_arb_rr.v`, `nvmc_arb_sel.v` |
| `tc16_arch_cmb_pmr_guard` | `tc16_arch_cmb_pmr_guard_tb.sv` | `tc16_arch_cmb_pmr_guard_tb` | `21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_cmb_pmr_guard.v` |
| `tc17_arch_media_overlap_quota_arb` | `tc17_arch_media_overlap_quota_arb_tb.sv` | `tc17_arch_media_overlap_quota_arb_tb` | `27_MEDIA/27_01_MEDIA_RTL/nvmc_media_ovlp.v`, `nvmc_media_quota.v`, `nvmc_media_arb.v` |
| `tc18_arch_media_job_l2p` | `tc18_arch_media_job_l2p_tb.sv` | `tc18_arch_media_job_l2p_tb` | `27_MEDIA/27_01_MEDIA_RTL/nvmc_job_track.v`, `nvmc_l2p_owner.v` |
| `tc19_arch_ns_resv_persist` | `tc19_arch_ns_resv_persist_tb.sv` | `tc19_arch_ns_resv_persist_tb` | `25_RESOURCE_MGMT/25_04_NS/25_04_01_NS_RTL/nvmc_ns_subsys.v`, `nvmc_ns_mgr.v`, `nvmc_ns_owner.v`, `nvmc_resv_mgr.v`, `nvmc_resv_persist_replay.v`, `nvmc_resv_persist_store.v`, `nvmc_resv_crc32.v` |
| `tc20_arch_pcie6_func_cmbpmr_error` | `tc20_arch_pcie6_func_cmbpmr_error_tb.sv` | `tc20_arch_pcie6_func_cmbpmr_error_tb` | `21_TOP/21_03_PCIE6/21_03_01_PCIE6_RTL/nvmc_pcie6_function_map.v`, `nvmc_pcie6_cmb_pmr_regs.v`, `nvmc_pcie6_cmb_pmr_guard.v`, `nvmc_pcie6_error.v` |
| `tc21_top_arch_bringup` | `tc21_top_arch_bringup_tb.sv` | `tc21_top_arch_bringup_tb` | All RTL under `20_RTL` and `nvmc_sram_sim_models.sv` |

The mapping between architectural scenarios and testcases and scenario flows are provided in `NVMC_IP_ARCH_SCENARIOS.md` in the current directory.

## Execution Methods

```bash
export NVMC_IP_ROOT=<package root>
python3 $NVMC_IP_ROOT/40_VERIF/V02_SCRIPT/run_testcases.py $NVMC_IP_ROOT
python3 $NVMC_IP_ROOT/40_VERIF/V02_SCRIPT/run_top_testcases.py $NVMC_IP_ROOT
```

`run_top_testcases.py` uses Verilator to compile `tc21_top_arch_bringup_tb` with the complete `nvmc_top` RTL into an executable simulation program. All stimulus is applied from `nvmc_top` top-level external pins, and the top-level test result is determined by `TEST_PASS tc21_top_arch_bringup`.

## Coverage Points

| Testcase | Coverage points |
|---|---|
| `tc01_sync_fifo` | Reset empty/full state, sequential write, full-write ignore, sequential read, clear |
| `tc02_arb_rr` | Fixed-pointer arbitration, pointer stepping, pointer wrap, no-request output |
| `tc03_media_aes_cfg` | LBA range boundary, permission and algorithm fields, configuration readback, range overlap, error clear, configuration lock |
| `tc04_pmr_health_target` | Health state decode, data and metadata range check, AXCMB pass-through, boundary and disable conditions |
| `tc05_port_reset` | FLR trigger and drain, isolation and reset release, drain timeout, PERST trigger |
| `tc06_bfm_prio_enc32` | Lowest-set-bit priority encoding, byte selection, high bit and zero input |
| `tc07_pcie6_cq_map` | Queue enable and size limit, doorbell pulse, tail pointer update, error codes |
| `tc08_pcie6_cq_csr` | CQ base address, size, vector, control ID, threshold, and enable fields |
| `tc09_pcie6_msix` | Dual-port table read/write, invalid address response, PBA set and clear, pending status |
| `tc10_arch_cq_completion_msix` | Queue configuration, doorbell tail pointer, completion entry payload and address, head increment, queue full, interrupt output, MSI-X table and PBA pending |
| `tc11_arch_io_read_encrypt_pmr` | I/O read LBA range hit and boundary, AES and SM4 selection, PMR target and AXCMB, health error gating, path enable |
| `tc12_arch_boot_ns_isolation` | Dual-port Boot Namespace configuration, range hit and out-of-range, zero-length reject, peer NSID detection, overlap and zero-length configuration error |
| `tc13_arch_plp_powerfail` | Power-fail latch and host stop, dual-port drain, per-region flush and completion, power recovery, insufficient-energy abort, drain timeout |
| `tc14_arch_media_quota` | Local and shared quota, shared limit, credit exhaustion, overflow, release replenishment, port reset isolation, shared usage |
| `tc15_arch_drbb_channel_arb` | 16-channel round-robin, multi-request grant order, pointer wrap, no-request hold, highest channel, arbitration enable and disable |
| `tc16_arch_cmb_pmr_guard` | PF window hit and boundary, port window selection, VF block, VF CMB and PMR prohibition, window disable |
| `tc17_arch_media_overlap_quota_arb` | Read/write overlap detection and read/write parallelism, old sequence bypass, new sequence wait, full-table abort, port reset table clear, quota shared limit and release recovery, weighted round-robin arbitration, credit blocking, zero-weight error |
| `tc18_arch_media_job_l2p` | Task allocation and full queue, release and round-robin, empty queue completion error, port reset isolation, L2P enqueue and arbitration switch, ack consumption, full queue stall, port reset clear |
| `tc19_arch_ns_resv_persist` | Namespace ownership and Boot isolation, ANA state and error, register/acquire/preempt/abort/release/report, key and state error, persistent record and CRC, post-reset replay recovery |
| `tc20_arch_pcie6_func_cmbpmr_error` | VF/PF/IO/Admin mapping, window registers and enable, PF window boundary, VF blocking, window disable, W1C error status, fatal summary, AER propagation, FLR ack port isolation |
| `tc21_top_arch_bringup` | Top-level reset and interrupt default state, NVMe configuration APB read/write, CAP/VS reset value readback, AQA/CC field readback, fatal sticky status W1C clear, Media AES sideband configuration and APB staged commit/range error/clear/lock, APB ID and control status readback, dual-port FLR request/completion handshake, dual-port AER propagation |