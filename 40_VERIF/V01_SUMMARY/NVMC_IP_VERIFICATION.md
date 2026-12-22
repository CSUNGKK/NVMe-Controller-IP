# NVMC IP Verification Description

## 1 Verification Scope

The delivery package includes the following verification checks:

| Check item | Result |
|---|---|
| RTL source completeness | All 295 RTL files and 10 header files are included; file list path check passed |
| File list completeness | All source files and include directories in `nvmc_product.f` exist |
| RTL compile check | `V02_SCRIPT/run_compile_check.py` performs per-file syntax and semantic compile checks; 295/295 passed |
| Functional tests | `V02_SCRIPT/run_testcases.py` executes 20 module self-checking testcases; 20/20 passed |
| Top-level integration test | `V02_SCRIPT/run_top_testcases.py` compiles and runs `tc21_top_arch_bringup` with the complete `nvmc_top`; 1/1 passed |
| Architectural scenario coverage | All 14 scenarios S01-S14 have executable test chains; see `V03_TESTCASE/NVMC_IP_ARCH_SCENARIOS.md` |
| Code format check | RTL and SDC source comment count is 0; directory encoding and file naming checks passed |

## 2 Testcase List

| Testcase | Module under test | Verification content |
|---|---|---|
| `tc01_sync_fifo` | `nvmc_sync_fifo` | Reset empty/full state, sequential write, full-write ignore, sequential read, clear operation |
| `tc02_arb_rr` | `nvmc_arb_rr`, `nvmc_arb_sel` | Fixed-pointer arbitration, pointer stepping round-robin, wrap-around round-robin, no-request output |
| `tc03_media_aes_cfg` | `nvmc_media_aes_cfg` | LBA range hit and boundary, read/write permission and algorithm field lookup, configuration readback, range overlap detection, range error clear, configuration lock |
| `tc04_pmr_health_target` | `nvmc_pmr_health_decode`, `nvmc_dma_pmr_target` | PMR health state decode, PMR data and metadata block range check, AXCMB pass-through, boundary and disable conditions |
| `tc05_port_reset` | `nvmc_port_reset` | FLR trigger, drain handshake, isolation output, reset release, drain timeout, PERST trigger |
| `tc06_bfm_prio_enc32` | `bfm_prio_enc32` | Lowest-set-bit priority encoding, byte selection, highest bit and zero input |
| `tc07_pcie6_cq_map` | `nvmc_pcie6_cq_map_2048` | Queue enable and size limit, doorbell write pulse, tail pointer update, disabled queue/out-of-range/duplicate tail pointer error codes |
| `tc08_pcie6_cq_csr` | `nvmc_pcie6_cq_csr_2048` | CQ base address, size, vector, control ID, threshold, and enable field write and readback |
| `tc09_pcie6_msix` | `nvmc_pcie6_msix_2178` | Dual-port MSI-X table read/write, invalid address response, PBA set and clear, pending status and PBA readback |
| `tc10_arch_cq_completion_msix` | `nvmc_pcie6_cq_csr_2048`, `nvmc_pcie6_cq_map_2048`, `nvmc_pcie6_cq_wr_2048`, `nvmc_pcie6_msix_2178` | Queue configuration, doorbell, completion writeback payload and address, head increment, queue full detection, interrupt vector, MSI-X table read/write and PBA pending |
| `tc11_arch_io_read_encrypt_pmr` | `nvmc_media_aes_cfg`, `nvmc_pmr_health_decode`, `nvmc_dma_pmr_target` | I/O read encryption lookup, LBA range boundary, AES/SM4 field selection, PMR target range, AXCMB pass-through, health gating and overall path enable |
| `tc12_arch_boot_ns_isolation` | `nvmc_boot_ns` | Dual-port Boot Namespace configuration, range hit, out-of-range reject, zero-length reject, peer NSID reject, overlap and zero-length configuration error |
| `tc13_arch_plp_powerfail` | `nvmc_plp` | Power-fail latch, host stop, dual-port drain, per-region flush, flush complete, power recovery, insufficient-energy abort, drain timeout |
| `tc14_arch_media_quota` | `nvmc_media_quota` | Dual-port local quota, shared quota, shared limit, credit exhaustion, overflow, release replenishment, port reset isolation |
| `tc15_arch_drbb_channel_arb` | `nvmc_drbb_arb16`, `nvmc_arb_rot`, `nvmc_arb_rr`, `nvmc_arb_sel` | 16-channel round-robin, multi-request grant order, pointer wrap, owner hold, highest channel grant, arbitration enable control |
| `tc16_arch_cmb_pmr_guard` | `nvmc_pcie6_cmb_pmr_guard` | PF port window hit and boundary, port window selection, VF block, VF CMB/PMR prohibition, window disable |
| `tc17_arch_media_overlap_quota_arb` | `nvmc_media_ovlp`, `nvmc_media_quota`, `nvmc_media_arb` | Read/write overlap detection and read/write parallelism, old sequence bypass, new sequence wait, full-table abort, port reset table clear, quota shared limit and release recovery, weighted round-robin arbitration, credit blocking, zero-weight error |
| `tc18_arch_media_job_l2p` | `nvmc_job_track`, `nvmc_l2p_owner` | Task allocation and full queue, release and round-robin, empty queue completion error, port reset isolation, L2P update enqueue and back-to-back arbitration, ack consumption, full queue stall, port reset clear |
| `tc19_arch_ns_resv_persist` | `nvmc_ns_subsys`, `nvmc_resv_persist_store` | Namespace ownership and Boot visibility, ANA state and error, reservation register/acquire/preempt/preempt-abort/release/report, error state and key conflict, persistent record write and CRC readback, post-reset replay recovery |
| `tc20_arch_pcie6_func_cmbpmr_error` | `nvmc_pcie6_function_map`, `nvmc_pcie6_cmb_pmr_regs`, `nvmc_pcie6_cmb_pmr_guard`, `nvmc_pcie6_error` | VF/PF/IO/Admin queue mapping, CMB/PMR window register configuration, PF window boundary and VF block, window disable, W1C error status, fatal summary, AER propagation, FLR ack port isolation |
| `tc21_top_arch_bringup` | `nvmc_top` top level | Top-level reset and interrupt default state, NVMe configuration APB read/write, CAP/VS reset value readback, AQA/CC field readback, fatal sticky status W1C clear, Media AES sideband configuration and APB staged commit/range error/clear/lock, APB ID and control status readback, dual-port FLR request/completion handshake, dual-port AER propagation |

## 3 Architectural Scenario Coverage

The architectural scenario matrix is defined in `40_VERIF/V03_TESTCASE/NVMC_IP_ARCH_SCENARIOS.md`:

| Scenario | Architectural scenario | Testcase(s) |
|---|---|---|
| S01 | Queue configuration, doorbell, completion writeback, and MSI-X interrupt | `tc10_arch_cq_completion_msix` |
| S02 | I/O read encryption lookup, PMR target check, and health gating | `tc11_arch_io_read_encrypt_pmr` |
| S03 | Dual-port Boot Namespace configuration and access isolation | `tc12_arch_boot_ns_isolation` |
| S04 | Power-loss protection drain, flush, recovery, and abort | `tc13_arch_plp_powerfail` |
| S05 | Dual-port QoS quota and shared pool management | `tc14_arch_media_quota` |
| S06 | NAND/DRBB multi-channel round-robin arbitration | `tc15_arch_drbb_channel_arb` |
| S07 | CMB/PMR PF/VF access window protection | `tc16_arch_cmb_pmr_guard` |
| S08 | Basic resource and port reset chain | `tc01_sync_fifo`, `tc02_arb_rr`, `tc05_port_reset`, `tc06_bfm_prio_enc32` |
| S09 | PCIe6 queue and MSI-X unit chain | `tc07_pcie6_cq_map`, `tc08_pcie6_cq_csr`, `tc09_pcie6_msix` |
| S10 | Media request overlap detection, quota, and weighted arbitration combination | `tc17_arch_media_overlap_quota_arb` |
| S11 | Media job tracking and L2P update queue management | `tc18_arch_media_job_l2p` |
| S12 | Namespace reservation commands and persistent replay | `tc19_arch_ns_resv_persist` |
| S13 | PCIe6 function mapping, CMB/PMR window, and error handling | `tc20_arch_pcie6_func_cmbpmr_error` |
| S14 | Top-level external interface integration: APB CSR, Media AES sideband/APB, FLR/AER, reset defaults | `tc21_top_arch_bringup` |

## 4 Integration-Phase Verification Items

The following verification is completed in the integration project based on the target process and system environment:

- Gate-level simulation and chip correlation testing;
- Logic synthesis, static timing analysis, and power signoff;
- CDC/RDC signoff and formal verification;
- DFT scan chain and low-power mode verification;
- Commercial VIP random stress and SoC-level system integration.

## 5 Compile Check

Run in a Linux or Windows environment with pyslang installed:

```bash
export NVMC_IP_ROOT=<package root>
python3 40_VERIF/V02_SCRIPT/run_compile_check.py "$NVMC_IP_ROOT"
```

The script iterates over all `.v/.sv` files under `20_RTL` and performs per-file syntax and semantic compile checks with the global macro header pre-included. Result: all 295 RTL files passed, 0 failed.

## 6 Functional Tests

Run in a Linux or Windows environment with iverilog installed:

```bash
export NVMC_IP_ROOT=<package root>
python3 40_VERIF/V02_SCRIPT/run_testcases.py "$NVMC_IP_ROOT"
```

The script compiles and runs each module self-checking testcase in `V03_TESTCASE` and checks the `TEST_PASS` marker in simulation output. Result: all 20 module testcases passed, 0 failed.

Run the top-level integration test in a Linux environment with Verilator installed:

```bash
export NVMC_IP_ROOT=<package root>
python3 40_VERIF/V02_SCRIPT/run_top_testcases.py "$NVMC_IP_ROOT"
```

The script uses all RTL under `20_RTL`, `nvmc_sram_sim_models.sv`, and `tc21_top_arch_bringup_tb.sv` to compile the complete `nvmc_top` top-level simulation program. All stimulus is applied from top-level external pins, and the test checks the `TEST_PASS` marker in simulation output. Result: 1 top-level integration testcase passed, 0 failed.