# NVMC IP Software/Hardware Interaction Flow

## 1 Scope and Roles

This document describes the interaction flows among host software, SoC firmware, and the NVMC IP during initialization, queue management, I/O commands, media encryption, CMB/PMR, error handling, FLR/PERST, power-loss protection, and dual-port resource management.

| Role | Responsibility |
|---|---|
| Host software | Initializes controller registers, creates Admin/I/O queues, submits commands, processes completions and interrupts, handles Namespace and reservation operations, and configures CMB/PMR |
| SoC firmware | Manages power-on/off, Boot Namespace, firmware mailbox, AEN, PLP, and error recovery; coordinates with host software through registers and doorbells |
| NVMC IP | Executes hardware flows for queue fetch, command parsing, DMA, media encryption, DRBB scheduling, completion writeback, interrupts, error aggregation, and reset isolation |
| PCIe controller / SoC interconnect | Provides Host BAR, AXI/APB access, MSI-X and error sideband signals, and system-level clock/reset/power signals |

Channels:

- Configuration channel: APB CSR (`apb_sl_*`), AXI configuration slave (`axi_s_cfg`), Host BAR slave (`axi_s`), MSI-X slave (`axi_s_msix`), and Media AES sideband APB (`media_aes_apb_*`).
- Data channel: `dp0_axi_m_h_*`, `dp1_axi_m_h_*`, and `cmb_axi_m_h_*`.
- Control/status sideband: FLR, AER, fatal summary, low-power, PLP, FW mailbox, AEN, and Media AES direct interface.

## 2 Power-On and Reset Sequence

```mermaid
sequenceDiagram
    participant FW as SoC Firmware
    participant HW as NVMC IP
    participant HOST as Host Software
    FW->>HW: Assert sys_rst_n low >= 16 core cycles
    FW->>HW: Release sys_rst_n synchronously to clk
    HW->>HW: Clear CSR, queue state, DMA, DRBB, PLP, and error state
    HW->>HW: Keep Media AES range table intact; clear lock and error state only on secure reset
    HOST->>HW: Read Host BAR CAP/VS/CSTS
    HOST->>HW: Configure CC.EN=0, AQA, ASQ, ACQ, CC fields
    HOST->>HW: Set CC.EN=1
    HW->>HW: Initialize Admin queue, set CSTS.RDY=1
    HOST->>HW: Poll CSTS.RDY
    HOST->>HW: Submit Admin commands to create I/O queues and configure features
```

Steps:

1. Firmware asserts `sys_rst_n` low and holds it for at least 16 core clock cycles.
2. Firmware releases `sys_rst_n` synchronously to `clk`.
3. After reset, the IP reads and writes registers with reset defaults; all queue enables, interrupts, DMA state, DRBB state, and error state are cleared.
4. Firmware may assert `media_aes_secure_rst_n` low to clear Media AES lock and error state; range-table entries are preserved.
5. Host software reads `CAP` and `VS`, confirms `VS = 0x0002_0300`, and checks controller capabilities.
6. Host software writes `CC.EN = 0`, waits for `CSTS.RDY = 0`, configures `AQA`, `ASQ`, `ACQ`, and `CC`, then sets `CC.EN = 1`.
7. Host software polls `CSTS.RDY` until 1. If `CSTS.CFS` is set, it performs controller recovery.
8. Host software submits Admin commands to create I/O CQ/SQ pairs and configure features.

## 3 PCIe, CMB, and PMR Configuration

### 3.1 CMB Configuration

1. Host software reads `CAP.CMBS` and checks CMB support.
2. Host software configures `CMBLOC` with BAR indicator, offset, and queue/PRP/SGL attributes.
3. Host software reads `CMBSZ` to determine CMB size and supported capabilities.
4. Host software writes `CMBMSC` with `CRE`, `CMSE`, and 64-bit CMB base address.
5. Host software reads `CMBSTS.CBAI` until CMB is accessible.
6. NVMC `nvmc_pcie6_cmb_pmr_guard` checks function number, port number, window base/end, and VF access permission on each CMB access.

### 3.2 PMR Configuration

1. Host software reads `PMRCAP` and `PMRSTS` to confirm PMR support and health state.
2. Host software writes `PMRCTL` to enable PMR only when `PMRSTS` reports ready and healthy.
3. Host software configures `PMRMSCL`/`PMRMSCU` to define PMR memory space access.
4. NVMC `nvmc_pmr_health_decode` and `nvmc_dma_pmr_target` gate PMR data transfers; unhealthy or disabled PMR causes accesses to be rejected and error status to be set.

## 4 Admin Queue Initialization

1. Host software configures `AQA.ASQS` and `AQA.ACQS` to the Admin queue depth minus one.
2. Host software writes page-aligned 64-bit `ASQ` and `ACQ` base addresses.
3. Host software configures `CC.IOSQES` and `CC.IOCQES` and sets `CC.EN = 1`.
4. Hardware reads Admin SQ entries and writes Admin CQ entries using `axi_m_m_cmd_*` or internal command access channels according to integration configuration.
5. Host software submits `Identify Controller`, `Identify Namespace`, and `Set Features` commands to discover capabilities and configure interrupts.
6. After processing completions, host software writes the Admin CQ Head Doorbell.

## 5 I/O Queue Creation and Doorbell Flow

### 5.1 Create I/O CQ

1. Host software submits a `Create I/O CQ` Admin command containing CQ ID, CQ size, vector, interrupt enable, and contiguous attributes.
2. NVMC queue engine validates queue ID range, queue size, vector range, and queue enable state, then stores CQ configuration in CQ CSR tables.
3. Host software programs or reads back CQ fields through the 2048-queue CQ CSR interface if extended queue management is used:

| `cfg_fld` | Field | Write data |
|---|---|---|
| `0` | CQ base address | 64-bit base address |
| `1` | CQ size | 16-bit size |
| `2` | Interrupt vector | 16-bit vector |
| `3` | Control ID | 7-bit control ID |
| `4` | Almost Full threshold | 13-bit threshold |
| `5` | Queue enable | 1-bit enable |
| `6` | Interrupt enable | 1-bit enable |
| `7` | Contiguous queue flag | 1-bit flag |

### 5.2 Create I/O SQ

1. Host software submits a `Create I/O SQ` Admin command containing SQ ID, SQ size, CQ ID, and priority/attributes.
2. NVMC validates the associated CQ is enabled and stores SQ configuration.
3. Host software enables the queue and writes the SQ Tail Doorbell.

### 5.3 Doorbell Handling

- A doorbell write carries queue ID and new tail/head pointer.
- For CQ Head Doorbells, `nvmc_pcie6_cq_map_2048` checks queue enable, pointer range, and whether the value changed:

| Condition | Error code | Behavior |
|---|---|---|
| Queue not enabled | `3'b001` | Drop; do not update value; no doorbell pulse |
| Written value >= queue size | `3'b010` | Drop; do not update value; no doorbell pulse |
| Written value == current value | `3'b100` | No change; no doorbell pulse |
| Valid and changed | `3'b000` | Update internal value and generate one-cycle doorbell pulse |

- Out-of-range or invalid doorbell writes must not cause queue state corruption; software should check error responses and reinitialize the queue if needed.

## 6 I/O Command Flow

### 6.1 Read Command Flow

```mermaid
sequenceDiagram
    participant HOST as Host Software
    participant Q as SQ Fetch & Decode
    participant DMA as DMA Engine
    participant CR as Crypto / PI Check
    participant DRBB as DRBB & NAND
    participant CQ as CQ / MSI-X
    HOST->>Q: Write SQ Tail Doorbell
    Q->>HOST: Read SQ entry
    Q->>Q: Parse read command and PRP/SGL
    Q->>DMA: Fetch PRP/SGL descriptors
    DMA->>HOST: Prepare/acquire host destination buffer
    Q->>DRBB: Issue media read request
    DRBB->>NAND: Read data from backend channel
    NAND->>CR: Return read data and ECC status
    CR->>DMA: Decrypt/decrypt check and PI verification
    DMA->>HOST: Write data to host memory or CMB
    DRBB->>CQ: Completion status
    CQ->>HOST: Write CQ entry and raise MSI-X
    HOST->>CQ: Read CQ and write CQ Head Doorbell
```

1. Host writes SQ Tail Doorbell.
2. SQ Fetch reads command entry, parses command, and resolves PRP/SGL.
3. NVMC checks LBA range, Namespace status, reservation, media quota, and overlap detection.
4. For reads, the DMA path ensures host destination buffers are valid and accessible.
5. DRBB schedules the media read to a backend channel, passes encryption attributes, and receives data.
6. Media data undergoes decryption and PI checking according to range table and command attributes.
7. Data is written to host memory, CMB, or PMR as addressed.
8. Completion is written to CQ; MSI-X interrupt is generated if enabled.
9. Host reads completion and writes CQ Head Doorbell.

### 6.2 Write Command Flow

1. Host writes SQ Tail Doorbell.
2. SQ Fetch parses command and validates PRP/SGL descriptors.
3. NVMC checks LBA range, Namespace, reservation, quota, and overlap detection.
4. DMA reads host data and transfers it to the encrypted/PI insertion path.
5. Media data is encrypted and PI inserted according to range table hits.
6. DRBB issues write request to backend channel with associated link descriptor.
7. After backend completion, DRBB returns status; CQ entry is written and MSI-X interrupt raised if enabled.
8. Host reads CQ and writes CQ Head Doorbell.

### 6.3 Command Validation and Error Completion

During decoding, the IP must detect and complete with error status:

- Invalid queue ID or disabled queue;
- Invalid command length or reserved field violation;
- Invalid PRP/SGL descriptor, loop, or boundary overflow;
- Namespace not ready, inaccessible ANA state, or reservation conflict;
- LBA outside Namespace or Boot Namespace isolation violation;
- Media quota rejection or overlap conflict;
- PMR/CMB access permission failure;
- Media encryption range-table/parity fatal error.

Media tasks that fail validation must not be issued to DRBB; the completion entry must carry the corresponding NVMe status code.

## 7 MSI-X and Interrupt Flow

1. Host software programs MSI-X table entries through `axi_s_msix`, including message address, message data, and vector control.
2. The IP maintains 1089 vectors per port and 2178 vectors total in internal table/PBA storage.
3. On CQ completion writeback, the queue's configured vector selects the MSI-X entry.
4. If the vector is masked, the PBA pending bit is set; when unmasked, a message is generated or pending bit is reported.
5. `pcie0_intx_set`/`pcie1_intx_set` reflect interrupt request bitmaps to PCIe controller logic.
6. Host acknowledges the interrupt by clearing the PBA bit and updating CQ Head Doorbell.
7. Unaligned, out-of-range, or unmapped MSI-X accesses return SLVERR and must not generate messages.

## 8 Media AES Direct and Sideband Flows

### 8.1 Direct Configuration Flow

1. Verify `media_aes_cfg_locked == 0` and `cfg_parity_err == 0`.
2. Drive `media_aes_cfg_we = 1`, `cfg_idx` and `cfg_wdata[241:0]` for the target entry.
3. Clear `media_aes_cfg_we` after the write.
4. Read back entries through `cfg_ren`, `cfg_raddr[7:0]`, and `cfg_rdata[31:0]`.
5. Lock configuration by asserting `media_aes_cfg_lock`; after lock `media_aes_cfg_locked` stays high until `media_aes_secure_rst_n`.
6. If `cfg_parity_err` or `cfg_range_err` is asserted, software reads status and performs the defined clear sequence.

### 8.2 Sideband APB Staging, Commit, Lock, and Clear

1. Write eight 32-bit words for the target entry using addresses `entry * 32 + word * 4`, `word = 0..7`.
2. Word 7 uses only bits `[17:0]`; upper bits are ignored.
3. Once all eight words are written, `stage_complete = 1`; uncommitted writes set `stage_dirty = 1`.
4. Write `CONTROL_STATUS` (`0x400`) with `pstrb = 4'hF`, `pprot = 3'b001`:
   - `bit[0] = commit`: requires stage complete, unlocked, no range conflict, no parity error, and released secure reset; commit and lock must not be set simultaneously.
   - `bit[1] = lock`: sets sticky lock; commit and lock must not be set simultaneously.
   - `bit[2] = clear`: clears parity and range errors without affecting entries or lock state.
5. Read `CONTROL_STATUS` to confirm `cfg_locked`, `cfg_parity_err`, `stage_complete`, `stage_dirty`, `stage_entry`, `stage_mask`, `cfg_range_err`, and `fatal`.
6. Write `ID` (`0x404`) is read-only and returns `0x4D41_4553`.
7. Access with wrong `pstrb` or `pprot` returns `pslverr`.

### 8.3 Range Conflict Handling

- A commit that overlaps an existing valid range must be rejected and set `cfg_range_err`; the table must remain unchanged.
- Software must clear the error and re-stage a non-conflicting entry.
- `media_aes_cfg_fatal` is the aggregate `cfg_parity_err | cfg_range_err`; either error propagates to `nvmc_fatal_status`.
- Clearing a Media AES error requires the defined clear control and must not require a full chip reset unless the system policy requires isolation.

## 9 DRBB, BFM, and ITV Initialization

### 9.1 DRBB

1. Configure link base address in `LINK_BASE`.
2. Configure writeback buffer maximum number and UID high-water management in `DRBB_MGR`.
3. Initialize writeback buffer heads/tails and status fields.
4. Clear stale UID status, read-link error status, and core status.
5. Enable backend channels and PI link mode as configured.

### 9.2 BFM

1. Access the BFM window `0x0C_F000`-`0x0C_FFFF`.
2. Configure port group configuration, BFM mode, firmware release windows, buffer group, and GCDRAM group settings for each of the five port groups.
3. Query hardware ID, buffer/GCDRAM/WMDRAM group status, and stop/pause status as needed.

### 9.3 ITV

1. Configure ITV window through CSR/local window access.
2. Initialize B-tree interval entries with valid keys and metadata indices.
3. Verify `ORDER=5`, `TOTAL_NUM=2048`, `KEY_WIDTH=48`, `PTR_WIDTH=9` structure consistency.
4. Complete queries/updates before enabling I/O queues that depend on ITV mappings.

## 10 Completion and Interrupt Processing

1. Command completes with success or error status.
2. CQ writeback logic builds 16-byte CQ entry:

\[
\text{cq\_addr} = \text{cq\_base} + \text{cq\_head} \times 16
\]

3. CQ Full check prevents overwriting unconsumed entries; while full, writeback waits and `cq_full` remains asserted.
4. After writeback handshake, CQ head increments and interrupt request is generated if enabled.
5. MSI-X message is generated or pending bit is set according to vector mask.
6. Host reads CQ entry, uses Phase Tag/SQHD/CID to identify completion, and writes CQ Head Doorbell.
7. Doorbell mapping validates and updates CQ head; invalid writes produce error code and no state change.

## 11 FLR and PERST Flow

```mermaid
sequenceDiagram
    participant PCIE as PCIe Controller / Host
    participant RST as Port Reset Logic
    participant Q as Queues / DMA / DRBB
    PCIE->>RST: perst_n low or flr_req high
    RST->>RST: Assert reset_busy, drain_req, isolate
    RST->>Q: Stop new requests and drain in-flight jobs
    Q-->>RST: drain_ack or timeout
    RST->>Q: Assert port_rst_n low, clear port state
    PCIE->>RST: Release perst_n / flr_req
    RST->>RST: Release port_rst_n, complete reset, output reset_done/flr_done
    RST->>PCIE: flr_ack valid until flr_req deasserts
```

1. `nvmc_port_reset` handles each port independently.
2. On PERST or FLR request, `reset_busy` asserts and `drain_req` requests queues, DMA, and media jobs to drain.
3. If drain does not finish within the timeout, reset proceeds and `drain_timeout` is asserted.
4. During reset, `port_rst_n` is low and `isolate` prevents cross-port interference.
5. On release, `reset_done` pulses; for FLR, `flr_done` and `flr_ack` complete the handshake.
6. Host software must reinitialize the port, queues, MSI-X, and CMB/PMR configuration after FLR.
7. The unaffected port continues operation; shared resources must be reclaimed after the reset port's state is cleared.

## 12 Fatal Error, AER Clear, and Recovery

1. Error sources set corresponding bits in `nvmc_fatal_status[15:0]`.
2. New errors are ORed into status, and W1C clears selected bits:

\[
\text{status}_{n+1} = (\text{status}_n \mid \text{src}) \ \& \ \sim \text{w1c}
\]

3. `nvmc_fatal_summary` remains high while any status bit is set.
4. `pcie0_aer_out`/`pcie1_aer_out` combine `aer_in` with fatal summary and report to PCIe controller.
5. Software/firmware reads status and source-specific registers, removes the root cause, then writes 1 to the relevant `nvmc_fatal_w1c` bits.
6. After clearing all bits, verify `nvmc_fatal_summary == 0` and AER outputs deassert.
7. If AER requires FLR or link reset, follow Section 11 and reinitialize the function.

## 13 Power Loss Protection Flow

| Phase | Hardware behavior | Firmware/software behavior |
|---|---|---|
| Normal | `ST_IDLE`, host requests continue | Monitor power-good and error status |
| Power fail detected | Enter `ST_DRAIN`, assert `stop_host` and `drain_req`, block new host requests | Stop issuing new I/O; optional host quiesce |
| Drain | Wait dual-port `drain_ack`; timeout enters flush | Complete or abort in-flight jobs |
| Flush | `ST_FLUSH`; iterate flush regions with `flush_req`/`flush_ack` | Ensure dirty metadata/data are committed |
| Flush complete | `ST_DONE`, `flush_done` asserted | Wait for power-good or system reset |
| Abort | `ST_ABORT` when energy insufficient or exception occurs; withdraw flush request and assert `flush_abort` | Report power-loss abort; follow recovery policy |
| Power restored | `ST_RECOVERY` replays/flushes regions until complete, then returns to idle | Reinitialize controller and resume I/O |

## 14 Dual-Port QoS and Resource Management Flow

1. Port configuration programs local quotas, shared quota maximum, arbitration weights, and overlap detection table.
2. Each media request first allocates local quota; excess consumes shared quota up to `shared_max`.
3. Allocation failure rejects the request and sets `overflow`; release returns quota to local/shared pools.
4. Overlap detection compares LBA ranges and read/write direction:
   - pass: proceed;
   - wait: older conflicting request must complete first;
   - abort: table full or unresolvable conflict.
5. Weighted arbitration grants backend opportunities according to configured port weights; zero credit blocks requests; both weights zero sets `cfg_err` and grants nothing.
6. Firmware mailbox passes action requests between host and firmware with four slots and timeout detection; AEN router queues and routes asynchronous events per port mask.

## 15 Namespace and Reservation Flow

1. Firmware configures Boot Namespace per port with base, size, enable, and NSID; checks reject zero length, overflow, and cross-port/region overlap.
2. Firmware configures Namespace owning port, visibility, and ANA group/state.
3. Host issues reservation commands through Admin command path:
   - Register;
   - Acquire;
   - Preempt;
   - Preempt and Abort;
   - Release;
   - Report.
4. Hardware checks key, holder, type, generation, and conflict rules; updates reservation state and captures persistent reservation record.
5. On reset/power recovery, reservation record CRC is checked and valid records are replayed; corrupted or overflow conditions are counted and reported.
6. Commands from unauthorized ports or to inaccessible Namespace/ANA states complete with error and do not reach media backend.

## 16 Firmware Mailbox and AEN Flow

### 16.1 Firmware Mailbox

1. Host writes a 32-bit action/message into an available slot among four slots.
2. `nvmc_fw_mbox` asserts `act_busy` and exposes `active_slot`.
3. Firmware processes the request and commits, aborts, or rejects it.
4. If firmware does not respond within `TIMEOUT_VAL`, hardware asserts `act_timeout` and reports abort status.
5. Host and firmware consume responses through the corresponding slot protocol.

### 16.2 Asynchronous Event Notification

1. Event source pushes an 8-bit event code and 32-bit event info into the AEN router queue.
2. Router applies per-port mask and broadcasts or directs to the target port.
3. Host receives interrupt/event notification, reads event details, and acknowledges.
4. If queue is full, event is dropped and `drop_cnt` increments; software should monitor drop count.

## 17 Shutdown and Recovery

1. Host stops submitting new I/O and disables queue enables when the operation permits.
2. Wait for outstanding completions and CQ head updates.
3. On power loss, PLP drains and flushes dirty state; on controlled shutdown, firmware flushes metadata and disables media activity.
4. After power restoration, run `ST_RECOVERY` or firmware replay flow, verify reservation records and PLP recovery status.
5. Reinitialize controller, queues, MSI-X, CMB/PMR, Media AES status, DRBB/BFM/ITV, and error state before resuming host I/O.

## 18 Pseudocode and Boundary Conditions

### 18.1 Controller Initialization Pseudocode

```text
write(CC.EN, 0)
while (read(CSTS.RDY) != 0) { wait; }
write(AQA, (ACQS << 16) | ASQS)
write(ASQ_LO, admin_sq_addr[31:0])
write(ASQ_HI, admin_sq_addr[63:32])
write(ACQ_LO, admin_cq_addr[31:0])
write(ACQ_HI, admin_cq_addr[63:32])
write(CC, MPS | CSS | IOSQES | IOCQES | EN)
while (read(CSTS.RDY) == 0) { wait; }
if (read(CSTS.CFS)) { trigger_controller_recovery(); }
```

### 18.2 Queue Creation Pseudocode

```text
create_iocq(cqid, size, vector, ivec, contig)
    write_cq_csr(cqid, FLD_BASE, cq_base)
    write_cq_csr(cqid, FLD_SIZE, size)
    write_cq_csr(cqid, FLD_VECTOR, vector)
    write_cq_csr(cqid, FLD_CTRL_ID, ctrl_id)
    write_cq_csr(cqid, FLD_AF_THRESHOLD, threshold)
    write_cq_csr(cqid, FLD_INT_EN, ivec)
    write_cq_csr(cqid, FLD_CONTIG, contig)
    write_cq_csr(cqid, FLD_ENABLE, 1)

create_iosq(sqid, cqid, size, priority)
    validate_cq_enabled(cqid)
    submit_admin_create_sq(sqid, cqid, size, priority)
    write_sq_tail_doorbell(sqid, 0)
```

### 18.3 Media AES Commit Pseudocode

```text
if (cfg_locked) return ERROR_LOCKED
for word in 0..7:
    apb_write(entry * 32 + word * 4, wdata[word], pstrb=4'hF, pprot=3'b001)
if (range_conflict(entry)) { status.cfg_range_err = 1; return ERROR_RANGE; }
if (!stage_complete) return ERROR_STAGE
apb_write(0x400, 32'b1, pstrb=4'hF, pprot=3'b001)  // commit=1
check_pslverr()
```

### 18.4 Boundary Conditions

| Boundary condition | Expected behavior |
|---|---|
| `sys_rst_n` too short | External integration must hold reset long enough; otherwise internal state may not deterministically reset |
| `CC.EN=1` while `CSTS.RDY=1` | Hardware ignores redundant initialization or follows controller state rules without corrupting queues |
| Doorbell value out of range | Doorbell mapping returns error code `3'b010` and does not update state |
| CQ full | Completion writeback stalls; `cq_full` asserted; unconsumed entries are not overwritten |
| PMR unhealthy | PMR target transfers rejected and error status set |
| VF accesses CMB/PMR without allowance | Guard blocks access and reports VF block |
| Media AES locked write | Direct and sideband writes rejected; lock remains until secure reset |
| Media AES parity error | `cfg_fatal`/top-level `media_aes_cfg_fatal` asserted; fatal propagation blocks unsafe operation |
| Range table overlap commit | Rejected with `cfg_range_err`; table unchanged |
| FLR/multiple reset requests | Drain timeout forces reset; duplicate requests are acknowledged without deadlock |
| Media queue empty job completion | `nvmc_job_track` reports error flag |
| Quota/shared quota exhausted | Request rejected with `overflow` and no backend dispatch |
| Overlap table full | Conflict check returns `RES_ABORT` (`2'd2`) |
| PLP energy insufficient | Enter `ST_ABORT`, withdraw flush request, report `flush_abort` |
| FW mailbox timeout | Assert `act_timeout`, report abort, free active slot |
| AEN queue full | Drop new event, increment `drop_cnt` |

## 19 Scenario Mapping

| Scenario | Main flow sections |
|---|---|
| S01 Controller bring-up and admin queue | Sections 2, 3, 4, 10 |
| S02 Host read/write and media crypto | Sections 6, 8 |
| S03 Boot Namespace isolation | Sections 15, 6.3 |
| S04 Power-loss protection | Section 13 |
| S05 Dual-port quota and arbitration | Section 14 |
| S06 DRBB backend arbitration | Sections 9, 6 |
| S07 CMB/PMR access | Sections 3, 12 |
| S08 PERST/FLR reset | Section 11 |
| S09 Extended queues and MSI-X | Sections 5, 7, 10 |
| S10 Media job tracking and L2P | Sections 6, 14 |
| S11 Media overlap and quota | Sections 6.3, 14 |
| S12 Namespace reservation persistence | Section 15 |
| S13 DRBB error and backend reset | Sections 9, 12 |
| S14 Top-level integration and fatal/AER | Sections 2, 7, 8, 12 |