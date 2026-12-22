# NVMC IP Architectural Scenario Test Matrix

This document gives the mapping between NVMC IP architectural-level test scenarios and testcases. Scenarios follow IP usage flows and combine queue management, command and data paths, encryption and PMR protection, Boot Namespace isolation, power-loss protection, dual-port quota, media backend arbitration, media job management, reservation persistence, and CMB/PMR access control into executable self-checking chains.

## 1 Scenario Coverage Matrix

| Scenario | Architectural scenario | Combined modules | Corresponding testcase | Coverage |
|---|---|---|---|---|
| S01 | Queue configuration, doorbell, completion writeback, and MSI-X interrupt | `nvmc_pcie6_cq_csr_2048`, `nvmc_pcie6_cq_map_2048`, `nvmc_pcie6_cq_wr_2048`, `nvmc_pcie6_msix_2178` | `tc10_arch_cq_completion_msix` | Queue field configuration and readback, doorbell tail pointer, completion entry address and payload, write mask, head increment, queue full detection, interrupt vector output, MSI-X table read/write and PBA pending |
| S02 | I/O read encryption lookup, PMR target check, and health gating | `nvmc_media_aes_cfg`, `nvmc_pmr_health_decode`, `nvmc_dma_pmr_target` | `tc11_arch_io_read_encrypt_pmr` | LBA range hit and upper/lower boundaries, AES/SM4 algorithm selection, key and mode fields, PMR data range, AXCMB pass-through, PMR health error gating, I/O path overall enable |
| S03 | Dual-port Boot Namespace configuration and access isolation | `nvmc_boot_ns` | `tc12_arch_boot_ns_isolation` | Dual-port Boot Namespace configuration, port range hit, end-address overflow, zero-length rejection, peer NSID access detection, configuration overlap error, zero-length configuration error |
| S04 | Power-loss protection drain, flush, recovery, and abort | `nvmc_plp` | `tc13_arch_plp_powerfail` | Power-fail event synchronization and latching, host stop, dual-port drain request, drain acknowledge, per-region flush, flush complete, power recovery, insufficient-energy abort, drain timeout entering flush |
| S05 | Dual-port QoS quota and shared pool management | `nvmc_media_quota` | `tc14_arch_media_quota` | Local quota allocation, shared quota allocation, shared limit occupancy, credit exhaustion, overflow flag, release replenishment, single-port reset isolation, shared usage statistics |
| S06 | NAND/DRBB multi-channel round-robin arbitration | `nvmc_drbb_arb16`, `nvmc_arb_rot`, `nvmc_arb_rr`, `nvmc_arb_sel` | `tc15_arch_drbb_channel_arb` | 16-channel round-robin, multi-request ordered grant, pointer wrap, owner hold with no request, highest channel grant, owner hold when arbitration disabled, continue rotation after re-enable |
| S07 | CMB/PMR PF/VF access window protection | `nvmc_pcie6_cmb_pmr_guard` | `tc16_arch_cmb_pmr_guard` | PF port window hit and boundary, port window selection, VF access blocking, VF CMB/PMR prohibition, window-disabled blocking, combined CMB/PMR allow and hit check |
| S08 | Basic resource and port reset chain | `nvmc_sync_fifo`, `nvmc_arb_rr`, `nvmc_port_reset`, `bfm_prio_enc32` | `tc01_sync_fifo`, `tc02_arb_rr`, `tc05_port_reset`, `tc06_bfm_prio_enc32` | Synchronous FIFO empty/full and ordered read/write, round-robin arbitration, FLR and PERST reset recovery, priority encoding |
| S09 | PCIe6 queue and MSI-X unit chain | `nvmc_pcie6_cq_map_2048`, `nvmc_pcie6_cq_csr_2048`, `nvmc_pcie6_msix_2178` | `tc07_pcie6_cq_map`, `tc08_pcie6_cq_csr`, `tc09_pcie6_msix` | Doorbell and tail pointer check, queue field configuration, MSI-X table address window and PBA behavior |
| S10 | Media request overlap detection, quota, and weighted arbitration | `nvmc_media_ovlp`, `nvmc_media_quota`, `nvmc_media_arb` | `tc17_arch_media_overlap_quota_arb` | Write conflict and read/write parallelism, old sequence bypass, new sequence wait, release and port reset table clear, full-table abort, local and shared quota limits, release replenishment, credit exhaustion, weighted round-robin and credit blocking, zero-weight error |
| S11 | Media job tracking and L2P update queue | `nvmc_job_track`, `nvmc_l2p_owner` | `tc18_arch_media_job_l2p` | Task allocation and full queue, release and round-robin, empty queue completion error, port reset isolation, L2P dual-port update enqueue, back-to-back arbitration switching, ack consumption, full queue stall and port reset clear |
| S12 | Namespace reservation and persistent replay | `nvmc_ns_subsys`, `nvmc_resv_persist_store` | `tc19_arch_ns_resv_persist` | Ownership and Boot visibility, ANA state and error, register/acquire/preempt/preempt-abort/release/report, state and key conflict, persistent record and CRC, post-reset replay recovery |
| S13 | PCIe6 function mapping, CMB/PMR window, and error handling | `nvmc_pcie6_function_map`, `nvmc_pcie6_cmb_pmr_regs`, `nvmc_pcie6_cmb_pmr_guard`, `nvmc_pcie6_error` | `tc20_arch_pcie6_func_cmbpmr_error` | VF/PF/IO/Admin queue mapping, window registers and enable, PF window boundary, VF blocking, window disable, W1C error status, fatal summary, AER propagation, FLR ack port isolation |

## 2 Scenario Flow Descriptions

### S01 Queue Configuration, Doorbell, Completion Writeback, and MSI-X Interrupt

1. Configure queue 3 base address, size, vector, control ID, threshold, and enable bit through CQ CSR and check readback.
2. Write queue 3 doorbell tail pointer and check doorbell pulse and tail pointer update.
3. Write and read back MSI-X vector 5 table entry.
4. Inject a valid completion entry and check completion writeback address, 128-bit completion payload, write mask, last, and reqid.
5. Check completion head increment, interrupt valid, port, and vector outputs; then write that vector into MSI-X pending and check PBA status.
6. Inject a second completion entry and check address steps by completion entry size; set tail pointer equal to current head, inject a completion entry, and check queue full flag.

### S02 I/O Read Encryption Lookup, PMR Target Check, and Health Gating

1. Write a read encryption entry covering LBA 100 to 103 into the Media AES configuration table, selecting AES, key, mode, and type fields.
2. Set PMR target range to 0x1000 to 0x1FFF and request a data block within range starting at 0x1000 with length 0x1000.
3. Check LBA range hit, AES field selection, PMR target hit, PMR health normal, and I/O path overall enable.
4. Separately check path blocking for LBA below range, above range, end boundary, data block out of bounds, AXCMB pass-through, PMR health not ready, PMR error, and read request disabled.

### S03 Dual-Port Boot Namespace Configuration and Access Isolation

1. Configure different Boot Namespace, base address, and size for port 0 and port 1 respectively.
2. Check each port's Boot Namespace value and non-overlapping configuration validity.
3. Check port 0 in-range access pass, end-address overflow reject, zero-length reject, and peer NSID access producing peer flag and deny output.
4. Check port 1 in-range access and out-of-range reject.
5. Write overlapping range and zero-length range and check configuration error output.

### S04 Power-Loss Protection Drain, Flush, Recovery, and Abort

1. Inject power-fail event in idle state; check power-fail latch, host stop, dual-port drain request, and state entering drain.
2. Return dual-port drain acknowledge; check entering per-region flush, region number increment, flush complete after last region, and request deassertion.
3. Trigger recovery in idle state after reset, return recovery acknowledge per region, and check recovery region increment, recovery complete, and state returning to idle.
4. Inject power-fail event under insufficient-energy condition and check abort output, flush request deassertion, and host stop.
5. Wait for drain timeout without returning drain acknowledge and check automatic entry into flush.

### S05 Dual-Port QoS Quota and Shared Pool Management

1. Set dual-port local quotas and shared limit; check usage and credit status after reset.
2. Port 0 and port 1 allocate until local quotas are exhausted and then enter shared quota.
3. Continue allocating to shared limit; check credit exhaustion and overflow flag; usage does not increase on overflow.
4. Release port 0 quota; check local usage, shared count, and credit recovery.
5. Reset port 0; check port 0 usage and overflow clear, port 1 usage unchanged, shared usage released synchronously; then release port 1 so shared usage returns to zero.

### S06 NAND/DRBB Multi-Channel Round-Robin Arbitration

1. Check default owner after reset.
2. Simultaneously request channel 2 and channel 5, continuously enable arbitration, and check grants in order 2, 5, 2.
3. Deassert requests and check owner hold.
4. Request channel 15 and check highest channel grant.
5. Disable arbitration enable and change requests; check owner hold; re-enable and request channel 0 and channel 1, checking grants in order 0, 1.

### S07 CMB/PMR PF/VF Access Window Protection

1. Set CMB/PMR windows and enables for port 0 and port 1; check PF port 0 window start/end hit and out-of-window miss.
2. Check PF port 1 independent window hit.
3. Switch to VF function number; check VF flag, window allow output low, VF block output high, and both CMB and PMR hits low.
4. Disable port 0 window enable; check PF access allow and hit outputs both low; re-enable and check allow recovers.

### S10 Media Request Overlap Detection, Quota, and Weighted Arbitration

1. Port 0 submits a write request and occupies quota; port 1 submits an overlapping read request; check hit index, owning port, sequence number, and wait result.
2. Submit non-overlapping read request, read-read overlapping request, and older-sequence write request; check read/write parallelism, old sequence bypassing wait, and new sequence write waiting.
3. Release table entry and reset both ports respectively; check media overlap table clears per port and returns to empty state.
4. Fill overlap table and submit new request; check table-full and abort result; after release check quota local usage, shared usage, and credit recovery.
5. In weighted arbiter check 2:1 round-robin order, credit blocking, no grant without credit, and zero-weight configuration error.

### S11 Media Job Tracking and L2P Update Queue

1. Inject completion signal to empty task queue and check completion error output.
2. Dual ports allocate and complete tasks; check release index, round-robin order, alternating release when both ports complete simultaneously, and port reset isolation.
3. Fill port task queue; check full flag and additional allocation ignored.
4. Write dual-port entries into L2P update queue; check write-port arbitration, ack consumption, back-to-back switching, and queue drain.
5. Fill port update queue; check full flag, ready deassertion, and stall output; then reset port and check queue clear and ready recovery.

### S12 Namespace Reservation and Persistent Replay

1. Configure non-Boot and Boot Namespace ownership; check port visibility, peer isolation, illegal Boot ownership, and out-of-range NSID error.
2. Configure ANA state and group number; check readback and inaccessible state blocking commands, and check illegal state configuration error.
3. Execute register, acquire, duplicate-key register, holder-conflict acquire, preempt, preempt-abort, release, and report commands; check state transitions, preempt outputs, abort pulse, and generation increment.
4. Check persistent storage write count, overflow, and drop count; read all records and check CRC and replay error count.
5. Reset Namespace state, then start storage read and replay; check final registration, holder, type, generation, and key recovery.

### S13 PCIe6 Function Mapping, CMB/PMR Window, and Error Handling

1. Check VF function number port and local number, IO queue base address, IO queue number maximum decode, and queue attribute classification and port mapping.
2. Configure dual-port CMB/PMR window registers and enable; check register readback and port-independent windows.
3. Check PF window start/end hit, out-of-window miss, VF blocking, and window disable; verify CMB and PMR allow and hit relationships respectively.
4. Inject error status; check W1C per-bit clear, fatal summary, and AER output propagation.
5. Trigger dual-port FLR request and completion respectively; check port-isolated ack pulse and clear.

### S14 Top-Level External Interface Integration

1. Apply active-low system reset to `nvmc_top` and release; check fatal status, fatal summary, dual-port FLR ack, and interrupt output default states.
2. Read CAP low word, CAP high word, and version register through top-level APB slave; check reset values and read-only responses; write and read back AQA and CC configuration fields.
3. Check Media AES sideband configuration reset state; read ID and CONTROL status registers through sideband; directly write table entry and check sideband readback and enable gating.
4. Stage and commit overlapping entries word-by-word through Media AES APB slave; check staging status, overlapping commit error response, range error and fatal sticky status, clear-bit recovery, and top-level fatal status W1C clear.
5. Lock configuration through Media AES APB control register; check lock output, post-lock write rejection, and status readback.
6. Trigger dual-port FLR request and completion handshake respectively; check ack remains low before completion, ack valid after completion, and release after request deassertion; switch dual-port AER input and check AER output propagation.

## 3 Scenario Execution

```bash
export NVMC_IP_ROOT=<package root>
python3 $NVMC_IP_ROOT/40_VERIF/V02_SCRIPT/run_testcases.py $NVMC_IP_ROOT
python3 $NVMC_IP_ROOT/40_VERIF/V02_SCRIPT/run_top_testcases.py $NVMC_IP_ROOT
```