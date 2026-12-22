# NVMC IP Detailed Design Specification

## 1 Scope and References

This specification defines the functional boundary, top-level structure, external interfaces, queue and command processing model, register programming model, address protection, media encryption, reliability mechanisms, integration constraints, and verification coverage of the NVMC IP.

The NVMC IP is a controller front end for a PCIe 6.0 host interface and a NAND media backend. It implements NVMe 2.3-compliant controller registers, Admin and I/O Submission/Completion Queues, PRP/SGL host memory access, CMB/PMR access protection, inline media encryption, PI protection, the DRBB media bridge, dual-port resource management, and power-loss protection control.

Related documents:

| Document | Content |
|---|---|
| `10_SPEC/S03_REGISTER_MAP/NVMC_IP_REGISTER_MAP.md` | Configuration space, NVMe registers, Media AES, DRBB, BFM, and ITV register descriptions |
| `10_SPEC/S01_SPEC_DOC/NVMC_IP_SW_HW_FLOW.md` | Software, firmware, and hardware interaction flows and exception handling sequences |
| `10_SPEC/S02_PORT_DATA/nvmc_top_ports.csv` | Complete `nvmc_top` port list |
| `10_SPEC/S02_PORT_DATA/nvmc_sub_ports.csv` | Complete `nvmc_sub` port list |
| `10_SPEC/S02_PORT_DATA/interface_summary.csv` | Top-level interface group summary |
| `40_VERIF/V03_TESTCASE/NVMC_IP_ARCH_SCENARIOS.md` | Mapping between architectural scenarios and testcases |
| `40_VERIF/V01_SUMMARY/NVMC_IP_VERIFICATION.md` | Verification scope and results |

The terms "must", "should", and "may" indicate constraint levels. "Must" denotes a condition that integration and software usage cannot violate, "should" denotes a recommended design convention, and "may" denotes an optional configuration or extension.

## 2 Terms and Abbreviations

| Abbreviation | Meaning |
|---|---|
| NVMe | NVM Express protocol, NVMe 2.3 in this document |
| SQ / CQ | Submission Queue / Completion Queue |
| ASQ / ACQ | Admin Submission Queue / Admin Completion Queue |
| Doorbell | Register mechanism used by the host to write queue tail or head pointers |
| PRP | Physical Region Page, NVMe physical page descriptor |
| SGL | Scatter-Gather List, NVMe scatter/gather descriptor |
| CMB | Controller Memory Buffer |
| PMR | Persistent Memory Region |
| PQ / SQHD / CID | Phase Tag, SQ Head Pointer, and Command Identifier in a CQ entry |
| MSI-X | PCIe Message Signaled Interrupts Extended |
| PF / VF | Physical Function / Virtual Function |
| DRBB | Media backend bridge and command/data distribution module |
| BFM | Buffer Manager, buffer and UID management module |
| ITV | Interval Table |
| LDM | Link Descriptor Memory |
| PI | Protection Information, end-to-end data protection information |
| XTS / CTR | Media encryption block cipher modes |
| PLP | Power Loss Protection control |
| FLR / PERST | Function Level Reset / PCIe reset |
| AER | Advanced Error Reporting |
| UID | Unique media task identifier |
| TLP | Transaction Layer Packet related interface identifier |

## 3 Overall Architecture

### 3.1 Delivered Top-Level Variants

| Top-level module | Functional role | External interface characteristics |
|---|---|---|
| `nvmc_top` | Main digital front end for SoC or PCIe controller integration | Exposes APB CSR, AXI configuration slave, Host BAR slave, MSI-X slave, dual-port host data masters, CMB master, command/data masters, four-channel DRBB/LDM, media encryption direct and sideband APB ports, PCIe error/FLR/AER ports, and interrupts |
| `nvmc_sub` | Subsystem top with embedded AES/SM4 encryption engine | Integrates `nvmc_encrypt_top` on top of `nvmc_top`, uses `apb_sl_cryp` to configure the embedded engine, and removes the top-level `encryp_*`/`decryp_*` ports; PI checking is provided by `nvmc_pichk_top` inside `nvmc_top` |
| `nvmc_top_axis` | Self-contained top for AXIS streaming integration | Data path is organized as a 256-bit AXIS-style interface, with CSR, SQ/CQ, DMA, DRBB, PI checking, and PCIe6 error/FLR/AER logic integrated |

The delivery package also contains two categories of integrable extension blocks:

- Dual-port control-plane shell: `nvmc_dualport_shell` integrates port reset, port enumeration, CSR aperture routing, Boot Namespace, Namespace/Reservation, media quota, overlap detection, weighted arbitration, shared crypto pool, FW Mailbox, AEN routing, and PLP.
- PCIe6 extended queue and interrupt subsystem: `nvmc_pcie6_queue_engine_top`, `nvmc_pcie6_cq_csr_2048`, `nvmc_pcie6_cq_map_2048`, `nvmc_pcie6_cq_wr_2048`, `nvmc_pcie6_queue_map_2048`, `nvmc_pcie6_msix_2178`, `nvmc_pcie6_function_map`, `nvmc_pcie6_admin_engine`, `nvmc_pcie6_feature_top`, `nvmc_pcie6_media_adapter`, `nvmc_pcie6_cmb_pmr_regs`, `nvmc_pcie6_cmb_pmr_guard`, and `nvmc_pcie6_error`.

### 3.2 Core Functional Domains

```mermaid
flowchart LR
    HOST[PCIe Host / SoC CPU] -->|APB / AXI CFG / Host BAR| CSR[NVMe & NVMC CSR]
    HOST -->|Doorbell / MSI-X Table & PBA| QENG[Queue Control & MSI-X]
    CSR --> SQ[SQ Fetch & Command Decode]
    QENG --> SQ
    SQ --> DMA[PRP / SGL Fetch & DMA Engine]
    DMA -->|dp0 / dp1 / CMB AXI Master| HOST
    DMA --> CRYPTO[Media Crypto & PI Check]
    CRYPTO --> DRBB[DRBB 4-Channel Bridge]
    DRBB -->|be0..be3| NAND[NAND Media Backend]
    DRBB --> CQ[CQ Writeback]
    CQ -->|CQ Entry / Interrupt| HOST
    CQ --> QENG
    CSR --> MGMT[NS / Reservation / QoS / DRBB Regs / BFM / ITV]
    MGMT --> SQ
```

### 3.3 Functional Domain Responsibilities

| Functional domain | Main modules | Responsibilities |
|---|---|---|
| Configuration and registers | `nvmc_csr_top`, `nvmc_csr_nvme_reg_file`, `nvmc_csr_ext_reg_file`, `nvmc_apb4_adapter_reg`, `nvmc_axi2sram` | Host BAR/APB/AXI configuration access, NVMe controller and NVMC extension registers, byte-enable writes, W1C/W0C/RC access attributes, register-group clock gating |
| Queue management | `nvmc_pcie6_queue_engine_top`, `nvmc_pcie6_queue_bank_top`, `nvmc_pcie6_queue_router`, `nvmc_pcie6_cq_csr_2048`, `nvmc_pcie6_cq_map_2048`, `nvmc_pcie6_queue_map_2048` | Queue field configuration, queue context maintenance, doorbell parsing, CQ mapping, queue enable and error checks |
| Command processing | `nvmc_sq`, SQ Fetch, command parser, PRP/SGL handling, resource allocation | Fetch commands from SQ, parse NVMe commands, compute data length and PRP/SGL addresses, issue media tasks, collect execution status, and generate completion information |
| Completion processing | `nvmc_cq`, `nvmc_pcie6_cq_wr_2048` | Generate CQ entries, maintain CQ head, check CQ full, compute CQ writeback address, and generate interrupt vector requests |
| Host data path | `nvmc_dma`, `dp0/dp1` AXI Master, `cmb_axi_m_h` AXI Master | Host read/write transfers, CMB access, data alignment, burst splitting, response aggregation, and tag tracking |
| Media backend path | `nvmc_drbb`, `nvmc_drbb_feature_shell`, `nvmc_drbb_reg_cfg`, DRBB arbiters | Generate link descriptors, schedule media requests across four channels, maintain UID/writeback status, bridge NAND backend interfaces, and collect bus and PI errors |
| Media encryption and security | `nvmc_media_aes_cfg`, `nvmc_media_aes_csr`, `nvmc_encrypt_top`, `nvmc_pichk_top`, shared crypto pool | LBA range matching, AES/SM4 selection, read/write enable gating, key and mode output, parity protection, configuration lock, PI generation and checking |
| Dual-port and virtualization | `nvmc_pcie6_function_map`, `nvmc_port_reset`, `nvmc_port_enum`, `nvmc_port_csr_route`, `nvmc_pcie6_cmb_pmr_guard`, `nvmc_pcie6_cmb_pmr_regs` | PF/VF function mapping, queue ID to port/function mapping, dual-port CSR routing, CMB/PMR window protection, FLR/PERST reset and drain |
| Resources and QoS | `nvmc_boot_ns`, `nvmc_ns_subsys`, `nvmc_resv_mgr`, `nvmc_media_quota`, `nvmc_media_ovlp`, `nvmc_media_arb`, `nvmc_job_track`, `nvmc_l2p_owner` | Boot Namespace isolation, Namespace ownership and ANA state, reservation commands and persistent replay, dual-port local/shared quota, media request overlap detection, weighted arbitration, job tracking, and L2P update queues |
| Reliability | `nvmc_plp`, `nvmc_pcie6_error`, `nvmc_fw_mbox`, `nvmc_aen_router` | Power-loss drain/flush/recovery, fatal status aggregation and W1C, AER reporting, FLR completion handshake, firmware mailbox, and asynchronous event routing |
| Bus and storage infrastructure | AXI/APB adapters, arbiter and FIFO library, `32_SRAM` behavioral wrappers | AXI4/APB4 protocol conversion, channel arbitration, flow-control buffering, SRAM macro wrappers, and address map headers |

### 3.4 Command and Data Flow Summary

1. The host writes an SQ Doorbell through the Host BAR to indicate that a new command is available in the SQ.
2. Queue control logic extracts the queue ID and tail pointer, and SQ Fetch reads the SQ entry through the 256-bit command master.
3. The command parser parses the NVMe command, reads PRP1, PRP2, or SGL descriptors when needed, and checks boundaries, Namespace state, protection regions, encryption ranges, and media quota.
4. Data commands read from or write to host memory through the 512-bit host data masters. Read commands acquire host buffers first and then issue media requests to DRBB; write commands transfer host data to DRBB and complete media writeback.
5. Media data passes through encryption/decryption and PI checking according to range-table hits. Targets in CMB use the CMB Master; PMR targets are gated by PMR health state.
6. DRBB issues NAND requests through four backend channels and collects completion status. CQ logic generates completion entries, writes them back to the host CQ, and sends vector requests to MSI-X logic.
7. After receiving an MSI-X interrupt, the host reads the CQ and updates the CQ Head Doorbell. The CQ Head Doorbell is validated by the doorbell mapping logic before queue state advances.

## 4 External Interface Specification

### 4.1 Clock, Reset, and Low Power

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | Core clock; all synchronous logic runs in this clock domain; reference constraint target is 600 MHz |
| `sys_rst_n` | Input | Active-low asynchronous reset; must be held low for at least 16 core clock cycles externally, with synchronous release to `clk` |
| `media_aes_secure_rst_n` | Input | Media AES secure reset; when low, clears configuration lock, parity error, and range error state without clearing the 32-entry range table |
| `slp_i`, `dslp_i`, `sd_i` | Input | Low-power and clock-gating sideband indicators routed to internal register-bank and memory clock gating |

The top level provides only a single `clk` input. All interface signals are sampled by `clk`. If the SoC interconnect operates in another clock domain, asynchronous FIFOs, handshake synchronizers, or clock-domain conversion must be implemented outside the IP, and reset release and protocol ordering must be preserved.

### 4.2 APB CSR Interface

| Signal group | Direction | Geometry | Description |
|---|---|---|---|
| `apb_sl_*` | APB4 slave | 28-bit address, 32-bit data | Primary NVMe/NVMC CSR access port |
| `apb_sl_cryp_*` | APB4 slave | 28-bit address, 32-bit data | Exposed only by `nvmc_sub`, used to configure the embedded `nvmc_encrypt_top` |

APB accesses follow the standard SETUP/ACCESS two-phase timing. `apb_sl_pready` indicates transfer completion, and `apb_sl_pslverr` indicates an unmapped address, invalid access attribute, or write conflict. APB and the AXI configuration slave share the internal CSR access path through a CSR arbiter.

### 4.3 Configuration AXI Slave `axi_s_cfg`

| Parameter | Value |
|---|---|
| Data width | 128 bit |
| Address width | 37 bit |
| ID width | 12 bit |
| Protocol | AXI4 slave, supports bursts and write byte strobes |

`axi_s_cfg` accesses CSR and local storage regions through an internal bridge. The configuration address map is:

| Region | Base | Limit | Content |
|---|---|---|---|
| CSR | `0x00_0000` | `0x0C_0000` | NVMC extension registers and local control windows such as DRBB/BFM/ITV |
| LDM | `0x0C_0000` | `0x0C_A000` | Link Descriptor Memory configuration |
| ITV | `0x0C_A000` | `0x0C_F000` | Interval Table configuration |
| BFM | `0x0C_F000` | `0x0D_0000` | Buffer Manager configuration |
| DFT | `0x0D_0000` | `0x20_0000` | Reserved; does not respond as valid configuration |

Accesses to unimplemented addresses should return an error response; software must not rely on undefined read values.

### 4.4 Host BAR AXI Slave `axi_s`

| Parameter | Value |
|---|---|
| Data width | 128 bit |
| Address width | 64 bit |
| ID width | 6 bit |
| User width | 10 bit |
| Decode space | 128 controller windows, `0x8000` per window, total span `0x00_0000`-`0x40_0000` |

The Host BAR exposes NVMe controller registers, the doorbell array, CMB/PMR control registers, and CMB/PMR access entry points. Registers within a single window are arranged per NVMe 2.3. The doorbell base is at `0x1000`, with two 32-bit doorbell entries per queue pair. CMB/PMR region accesses are checked by the window guard module according to function number, port, and configured range. VFs cannot access CMB/PMR by default unless explicitly allowed by system configuration.

### 4.5 MSI-X AXI Slave `axi_s_msix`

| Parameter | Value |
|---|---|
| Data width | 256 bit (top-level ports) |
| Address width | 32 bit |
| ID width | 6 bit |
| User width | 8 bit |

`nvmc_pcie6_msix_2178` maintains the dual-port MSI-X table and PBA internally, supporting 1089 vectors per port and 2178 vectors in total. The module default data width is 128 bit, while the top-level port data width is 256 bit. Integration must align byte lanes according to instance parameters and port data width.

Module internal address layout (in 64 KB per-port windows):

| Offset | Content |
|---|---|
| `0x0000`-`0x440F` | Vector table, 1089 entries, 16 bytes each |
| `0x4410`-`0x450F` | Per-port PBA, 1089 bits, accessed through a 256-byte window |
| `0x1_0000` onward | Corresponding table and PBA window for port 1 |

Out-of-range addresses, out-of-range PBA accesses, or unaligned accesses return SLVERR. `set_pending`/`clr_pending` update the PBA, and `pending` indicates whether a port has uncleared pending bits. The vector-table read port `rd_vec`/`rd_port`/`rd_data` provides message address, message data, and vector control fields to the message assembly logic.

### 4.6 Host Data and CMB Masters

| Interface | Parameters | Usage |
|---|---|---|
| `dp0_axi_m_h_*` | ID 20, address 64, data 512, User 10 | Port 0 host data transfer |
| `dp1_axi_m_h_*` | ID 20, address 64, data 512, User 10 | Port 1 host data transfer |
| `cmb_axi_m_h_*` | ID 20, address 64, data 512, User 10 | CMB space access |

Data masters use a 512-bit primary data width and support split transactions according to PRP/SGL, destination address alignment, source byte strobes, response status aggregation, and transaction tag reclamation. The two port data masters independently serve each port's command traffic so that a burst stall on one port does not block the other port.

### 4.7 Internal Memory Masters

| Interface | Parameters | Usage |
|---|---|---|
| `axi_m_m_cmd_*` | ID 10, address 64, data 256 | SQ Fetch, command fetch, PRP/SGL reads, and other command-side accesses |
| `axi_m_m_data_*` | ID 20, address 64, data 512 | Large data transfers and shared storage accesses |

### 4.8 NAND and DRBB Backend Interfaces

| Interface group | Scale | Description |
|---|---|---|
| `drbb_be0..3_*` | 4 channels | Each channel contains `req/ack`, 33-bit `req_info`, 2-bit `chid`, 256-bit `din`, 3-bit `din_nlb`, 2-bit `ecc_sts`, `din_valid/ready`, `din_fst/lst`, and corresponding outputs |
| `ldm_*` | Paired with LDM region | Link Descriptor Memory write and access control |
| `nfc_*` | 16 release controls | NAND flash controller backend release/enable indications |

The DRBB request info carries retry flag, 21-bit link information, 8-bit request logical block count, and channel number. Output data is transferred in 256-bit beats; first and last signals delimit one backend data packet.

### 4.9 Media Encryption Interface

| Interface group | Ports | Description |
|---|---|---|
| Direct configuration port | `media_aes_cfg_we`, `cfg_idx[4:0]`, `cfg_wdata[241:0]`, `cfg_lock`, `cfg_ren`, `cfg_raddr[7:0]`, `cfg_rdata[31:0]` | Direct programming and 32-bit word readback of the 32-entry range table |
| Direct status | `media_aes_cfg_locked`, `cfg_parity_err`, `cfg_range_err`, `cfg_parity_err_clr`, `cfg_fatal` | Lock, parity error, range error, error clear, and aggregated fatal status |
| Sideband APB | `media_aes_apb_*` (12-bit address, 32-bit data, 3-bit `pprot`, 4-bit `pstrb`) | Staged writes, commit, lock, clear, status readback, and ID read |
| Secure reset | `media_aes_secure_rst_n` | Clears lock and error state while preserving the range table |

`media_aes_cfg_lock` is a lock request; `media_aes_cfg_locked` is the sticky lock state. After locking, both direct-path and sideband-path writes are rejected, and only the secure reset can unlock the configuration. The top-level `media_aes_cfg_fatal` is the aggregate output `cfg_parity_err | cfg_range_err`.

### 4.10 PCIe Error, FLR, Interrupt, and DFT Interfaces

| Signal group | Description |
|---|---|
| `pcie0_reg_wr/waddr/wdata`, `pcie1_reg_wr/waddr/wdata` | Register/vector request inputs written from the PCIe controller side |
| `pcie0_intx_set[127:0]`, `pcie1_intx_set[127:0]` | Dual-port interrupt set bitmap outputs |
| `nvmc_intr` | NVMC global interrupt output |
| `pcie0/1_aer_in`, `pcie0/1_aer_out` | Dual-port AER correctable/non-fatal error propagation |
| `pcie0/1_flr_req`, `pcie0/1_flr_done`, `pcie0/1_flr_ack` | FLR request, completion, and acknowledge handshake |
| `nvmc_fatal_status[15:0]`, `nvmc_fatal_w1c[15:0]`, `nvmc_fatal_summary` | 16 fatal source status bits, write-1-to-clear, and aggregate summary |
| `dft_scan_en_i`, `dft_scan_mode_i`, `dft_mbist_mode_i` | Scan enable, scan mode, and MBIST mode |
| `sram_*` | SRAM macro test and behavioral model interface |

Error aggregation satisfies:

- `status <= (status | src_status) & ~w1c_clear`: new errors set status bits, and W1C bits clear them;
- `fatal_summary = |status`: summary is valid when any status bit is 1;
- `aer_out = aer_in | {2{fatal_summary}}`: fatal summary raises both port AER outputs;
- During FLR, `flr_ack` is asserted while `flr_done` is valid and is released after `flr_req` deasserts.

## 5 Top-Level Parameters and Integration Boundary

### 5.1 `nvmc_top` Parameters

| Parameter | Default | Description |
|---|---|---|
| `NVMC_CFG_IDW` | 12 | Configuration AXI slave ID width |
| `NVMC_CFG_ADRW` | 37 | Configuration AXI slave address width |
| `NVMC_CFG_DATAW` | 128 | Configuration AXI slave data width |
| `NVMC_SH_IDW` | 6 | Host BAR AXI slave ID width |
| `NVMC_SH_ADRW` | 64 | Host BAR AXI slave address width |
| `NVMC_SH_DATAW` | 128 | Host BAR AXI slave data width |
| `NVMC_SH_USERW` | 10 | Host BAR AXI slave User width |
| `NVMC_MH_IDW` | 20 | Host data master ID width |
| `NVMC_MH_ADRW` | 64 | Host data master address width |
| `NVMC_MH_DATAW` | 512 | Host data master data width |
| `NVMC_MH_USERW` | 10 | Host data master User width |
| `NVMC_MMC_IDW` | 10 | Memory command master ID width |
| `NVMC_MMC_ADRW` | 64 | Memory command master address width |
| `NVMC_MMC_DATAW` | 256 | Memory command master data width |
| `NVMC_MMD_IDW` | 20 | Memory data master ID width |
| `NVMC_MMD_ADRW` | 64 | Memory data master address width |
| `NVMC_MMD_DATAW` | 512 | Memory data master data width |
| `NVMC_MSIX_IDW` | 6 | MSI-X AXI slave ID width |
| `NVMC_MSIX_ADRW` | 32 | MSI-X AXI slave address width |
| `NVMC_MSIX_DATAW` | 256 | MSI-X AXI slave data width |
| `NVMC_MSIX_USERW` | 8 | MSI-X AXI slave User width |
| `QUEUE_NUM` | 256 | Default top-level I/O queue pairs |
| `QUEUE_NUM_LOG` | 9 | Logarithm of default queue count |

### 5.2 Queue Scale Expansion

`nvmc_top` is parameterized for 256 queue pairs by default, suitable for basic control-plane and data-path integration. The PCIe6 queue extension modules in the package are organized for 2048 I/O queue pairs, with the queue ID space divided as follows:

| Queue ID range | Count | Type |
|---|---|---|
| `0`-`2047` | 2048 | I/O queues, 16 pairs per VF, 64 VFs per port |
| `2048`-`2175` | 128 | VF Admin queues, one pair per VF |
| `2176`-`2177` | 2 | PF Admin queues, one pair per port |

This queue ID space maps one-to-one to the 2178 MSI-X vectors. To scale to 2048 queues, instantiate the 2048 queue engine, CQ CSR, CQ map, CQ writeback, and MSI-X modules from `21_03_PCIE6`, and keep `QUEUE_NUM`/`QUEUE_NUM_LOG` consistent with the queue ID width of the extension modules.

### 5.3 Integration Boundary

`nvmc_top` instantiates CSR, SQ, CQ, DMA, DRBB, PI checking, PMR health checking, error aggregation, and bus infrastructure. The dual-port control-plane shell and PCIe6 extended queue/interrupt modules are delivered as independent integrable functional blocks whose interfaces and behavior are covered by module-level self-checking tests. System integration must follow these rules:

1. When 2048 queues and 2178 MSI-X vectors are required, use `nvmc_pcie6_queue_engine_top` and `nvmc_pcie6_feature_top` as the upstream queue/function layer and connect them to the `nvmc_top` CSR, SQ, CQ, and MSI-X slave ports by channel type.
2. When dual-port resource isolation, PLP, Boot Namespace, reservation, and FW Mailbox are required, instantiate `nvmc_dualport_shell` and connect its low-power, reset, Namespace, quota, and persistence interfaces at the system boundary.
3. Select `nvmc_top` with an external crypto engine when embedded encryption is not used; select `nvmc_sub` when AES/SM4 must be completed inside the IP.
4. When an extension function is unused, drive the corresponding input ports to reset or idle; do not leave them floating.

## 6 Register and Programming Model

See `10_SPEC/S03_REGISTER_MAP/NVMC_IP_REGISTER_MAP.md` for the complete register address and field mapping. This section describes software-visible register groups and behavior.

### 6.1 Host BAR Controller Registers

Each controller window in the Host BAR provides NVMe 2.3 controller registers:

| Offset | Register | Access | Description |
|---|---|---|---|
| `0x0000` | `CAP` | RO | 64-bit controller capabilities; low word includes `MQES`, `CQR`, `AMS`, `TO`, `DSTRD`, `NSSRS`, `CSS`, `BPS`, `CPS`, `MPSMIN`, `MPSMAX`, `PMRS`, and `CMBS`; high word includes `NSSES` and version information |
| `0x0008` | `VS` | RO | NVMe protocol version, value `0x0002_0300` |
| `0x000C` | `INTMS` | RW | Interrupt mask set |
| `0x0010` | `INTMC` | RW | Interrupt mask clear |
| `0x0014` | `CC` | RW | Controller configuration: `EN`, `CSS`, `MPS`, `AMS`, `SHN`, `IOSQES`, `IOCQES`, `CRIME` |
| `0x001C` | `CSTS` | RO | Controller status: `RDY`, `CFS`, `SHST`, `NSSRO`, etc. |
| `0x0020` | `NSSR` | RW | NVM subsystem reset control |
| `0x0024` | `AQA` | RW | Admin SQ/CQ depth, `ASQS[11:0]`, `ACQS[27:16]` |
| `0x0028` | `ASQ` | RW | 64-bit Admin SQ base address |
| `0x0030` | `ACQ` | RW | 64-bit Admin CQ base address |
| `0x0038` | `CMBLOC` | RW | CMB location: BAR indicator, offset, and queue/PRP/SGL attributes |
| `0x003C` | `CMBSZ` | RW | CMB size and supported capabilities |
| `0x0050` | `CMBMSC` | RW | 64-bit CMB memory space control: `CRE`, `CMSE`, `CBA[19:0]`, and upper 32-bit address |
| `0x0058` | `CMBSTS` | RO | CMB status: `CBAI` |
| `0x0060` | `PMRCAP` | RO | PMR capabilities: read/write support, controller memory space support, etc. |
| `0x0064` | `PMRCTL` | RW | PMR enable |
| `0x0068` | `PMRSTS` | RO | PMR status: error, not ready, health state, controller register accessibility |
| `0x006C` | `PMREBS` | RO | PMR elastic buffer support |
| `0x0074`/`0x0078` | `PMRMSCL`/`PMRMSCU` | RW | PMR memory space control low/high words |
| `0x1000` onward | SQ/CQ Doorbell | RW | Two 32-bit entries per queue pair, per NVMe 2.3 Doorbell layout |

`VS` returns the fixed value `0x0002_0300` and is shared by all controller windows. `CAP.HIGH.NSSES` is an independent field per controller.

### 6.2 NVMC Extension Registers

Extension registers occupy configuration CSR range `0x00_0000`-`0x0B_8000` and cover:

- Function Map, port and function enables;
- I/O queue base addresses, queue sizes, CQ vectors, control IDs, CQ coalescing, and interrupt enables;
- Extended error status, AER source status, and W1C clear bits;
- Media encryption control, status, and error clear;
- DRBB, BFM, ITV, and LDM access windows and indirect access control.

The extension register file is partitioned into 4 KB register groups, with 48 address groups supporting group-level clock gating. After reset, all fields are cleared except identification registers. Software must complete the corresponding configuration before enabling I/O queues or media access.

### 6.3 Queue Programming Model

Admin queue:

1. Write `CC.EN = 0` and confirm `CSTS.RDY = 0`.
2. Configure `AQA.ASQS` and `AQA.ACQS`, write the 64-bit `ASQ` and `ACQ` base addresses (page-aligned).
3. Configure `CC.CSS`, `CC.MPS`, `CC.IOSQES`, and `CC.IOCQES`, then set `CC.EN = 1`.
4. Poll `CSTS.RDY` until 1; if controller failure occurs, check `CSTS.CFS`.

I/O queues:

- For each I/O queue pair, configure CQ base address, CQ size, CQ vector, CQ control ID, interrupt enable, queue enable, contiguous flag, Almost Full threshold, and SQ base address, SQ size, and SQ priority/attributes in the extension registers.
- The 2048-queue CQ CSR field encoding (`cfg_fld[2:0]`) is:

| `cfg_fld` | Field | Write data | Readback data |
|---|---|---|---|
| `3'd0` | CQ base address | `cfg_data[63:0]` | 64-bit base address |
| `3'd1` | CQ size | `cfg_data[15:0]` | 16-bit size |
| `3'd2` | Interrupt vector | `cfg_data[15:0]` | 16-bit vector |
| `3'd3` | Control ID | `cfg_data[6:0]` | 7-bit control ID |
| `3'd4` | Almost Full threshold | `cfg_data[12:0]` | 13-bit threshold |
| `3'd5` | Queue enable | `cfg_data[0]` | 1-bit enable state |
| `3'd6` | Interrupt enable | `cfg_data[0]` | 1-bit interrupt enable |
| `3'd7` | Contiguous queue flag | `cfg_data[0]` | 1-bit contiguous flag |

The CQ doorbell mapping module `nvmc_pcie6_cq_map_2048` performs three checks on each doorbell write and outputs an error code:

| Condition | Error code | Behavior |
|---|---|---|
| Queue not enabled | `3'b001` | Drop doorbell; do not update queue value; do not generate pulse |
| Written value is not less than queue size | `3'b010` | Drop doorbell; do not update queue value; do not generate pulse |
| Written value equals current queue value | `3'b100` | Treat as no change; do not generate pulse |
| Valid and changed | `3'b000` | Update internal value and generate a one-cycle doorbell pulse |

### 6.4 Media Encryption Range Table and Sideband Registers

The media encryption range table has 32 entries, each 242 bits:

| Bit range | Field | Description |
|---|---|---|
| `[0]` | `valid` | Entry valid |
| `[1]` | `global` | Global range, ignores LBA boundary comparison |
| `[2]` | `read_en` | Read-direction encrypt/decrypt enable |
| `[3]` | `write_en` | Write-direction encrypt/decrypt enable |
| `[4]` | `aes` | Select AES |
| `[5]` | `sm4` | Select SM4 |
| `[7:6]` | `mode` | Encryption mode encoding |
| `[9:8]` | `type` | Encryption type encoding |
| `[17:10]` | `key_id` | Key identifier |
| `[49:18]` | `nlb` | Logical block count, 32 bit |
| `[113:50]` | `start_lba` | Start LBA, 64 bit |
| `[241:114]` | `iv` | Initial vector, 128 bit |

The direct path and sideband APB path share the same range table. The sideband APB maps the 32-entry range table into 32 entries x 8 32-bit staging words at address `entry * 32 + word * 4`, where `entry` is 0-31 and `word` is 0-7. Word 7 uses only the lower 18 bits, corresponding to `entry[241:224]`. Readback of a staged entry uses the same address to read the current table entry word.

| Sideband offset | Name | Access | Description |
|---|---|---|---|
| `0x000`-`0x3FF` | `ENTRY0..31_STAGE_RB` | R/W | 32 entries x 8-word staging and readback |
| `0x400` | `CONTROL_STATUS` | R/W | Control and status bits multiplexed; read and write definitions differ |
| `0x404` | `ID` | R | Fixed return value `0x4D41_4553` |

Writing `CONTROL_STATUS` requires `pstrb = 4'hF` and `pprot = 3'b001`; otherwise `pslverr` is returned:

| Write bit | Meaning | Condition and behavior |
|---|---|---|
| `[0]` | `commit` | Commit the staged 242-bit entry to the range table; requires valid staged content, all 8 words written, unlocked state, no range conflict, no parity error, and released secure reset; commit and lock must not be set together |
| `[1]` | `lock` | Set the sticky configuration lock; writes are rejected after locking; must not be set together with commit |
| `[2]` | `clear` | Clear parity and range error state without affecting configured range entries or lock state |

Reading `CONTROL_STATUS` returns:

| Bit range | Field | Description |
|---|---|---|
| `[0]` | `cfg_locked` | Configuration lock state |
| `[1]` | `cfg_parity_err` | Range table parity error state |
| `[2]` | `stage_complete` | `stage_mask == 8'hFF` |
| `[3]` | `stage_dirty` | Uncommitted staged content exists |
| `[8:4]` | `stage_entry` | Current staged entry index |
| `[16:9]` | `stage_mask` | Write completion mask for the 8 words |
| `[17]` | `cfg_range_err` | Range conflict state |
| `[18]` | `fatal` | CSR-level fatal state, mapped to `cfg_parity_err` |

Software must distinguish the CSR status bit `CONTROL_STATUS[18]` from the top-level aggregate output `media_aes_cfg_fatal`. The former reflects parity errors only; the latter is `cfg_parity_err | cfg_range_err`, so either error asserts top-level fatal and propagates into `nvmc_fatal_status`.

### 6.5 DRBB Register File

The DRBB register window base address is `0x8000` in the configuration CSR region. Registers are organized in 16-byte slots accessed over a 128-bit data path. Writes merge bytes according to byte strobes; reads to unmapped addresses return all ones. Key fields include:

| Slot offset | Register | Main fields |
|---|---|---|
| `0x000` | `LINK_BASE` | Link base low/high words, writeback buffer maximum number, error UID, and error valid/more/consume/flush flags |
| `0x010` | `CMD_RD_BUS_ERR` | Read-link response error address and valid/more/consume/flush status |
| `0x020` | `UIDSTS_CORE0` | Core0/Core1 current UID, busy, CQ update, finish length, and clear requests |
| `0x030`-`0x120` | `UIDSTS_NUM0`-`UIDSTS_NUM15` | 16 UID occupancy bitmap words |
| `0x130`/`0x140` | `WBSTS_TAIL_HEAD_F`/`WBSTS_TAIL_HEAD_S` | Eight writeback buffer groups: tail (read-only) and head (read/write) |
| `0x150`-`0x180` | `WBSTS_ADDR_F`/`S`/`T`/`FU` | Writeback buffer address low/high fields |
| `0x190` | `DRBB_MGR` | Free UID search, auto-search enable, UID high-water management, and PI link enable |

### 6.6 BFM and ITV Local Windows

The BFM window is `0x0C_F000`-`0x0C_FFFF`, organized into five port groups with `0x100` stride. Each group repeats the following register groups:

| In-group offset | Register group | Usage |
|---|---|---|
| `0x00` | `GROUP_CFG` | Port group configuration |
| `0x10` | `BFM_MODE` | BFM operating mode |
| `0x20` | `FW_RLS_REG_0` | Firmware release register window |
| `0x30` | `FW_RLS_MEM_0` | Firmware release memory window |
| `0x40` | `BUFC_GROUP_GET_0` | Buffer C group query |
| `0x50` | `GCDRAM_GROUP_GET_0` | GCDRAM group query |
| `0x60` | `FW_GET_HW_ID_0` | Hardware ID query |
| `0x70` | `BUFC_GROUP_ERR` | Buffer C group error |
| `0x80` | `WMDRAM_GROUP_ERR` | WMDRAM group error |
| `0x90` | `GCDRAM_GROUP_ERR` | GCDRAM group error |
| `0xA0` | `WMDRAM_BITMAP_GET` | WMDRAM bitmap query |
| `0xB0` | `BFM_GET_STOP_PAUSE` | Stop/pause status query |

The ITV window is `0x0C_A000`-`0x0C_EFFF` and implements a 5-order B-tree interval table:

| Parameter | Value |
|---|---|
| `ORDER` | 5 |
| `KEY_MAX` | 9 |
| `KEY_MIN` | 4 |
| `TOTAL_NUM` | 2048 |
| `KEY_WIDTH` | 48 |
| `INV_WIDTH` | 22 |
| `NODE_NUM` | 512 |
| `PTR_WIDTH` | 9 |

A B-tree node contains leaf flag, interval count, interval start/length, and child pointer fields, used for fast query and update from LBA intervals to metadata indices. ITV writes and queries are completed through configuration CSR and the ITV local window. Software should initialize table entries and check returned status before enabling I/O.

## 7 Queue and Command Processing Model

### 7.1 Admin Queue

Each controller supports one Admin SQ/CQ pair. Queue depths are specified by `AQA.ASQS` and `AQA.ACQS`, and entry sizes by `CC.IOSQES` and `CC.IOCQES`. The Admin queue becomes operational after `CC.EN = 1` and `CSTS.RDY = 1`, and is used for:

- `Identify`, `Set Features`, `Get Features`, and `Async Event Request`;
- `Create I/O CQ`, `Create I/O SQ`, `Delete I/O CQ`, and `Delete I/O SQ`;
- queue mapping configuration;
- Namespace management, firmware download/activation, format, and device self-test commands;
- error and health status queries.

### 7.2 SQ Fetch and Command Parsing Pipeline

`nvmc_sq` organizes command processing into stages:

| Stage category | Typical states | Description |
|---|---|---|
| Queue selection | `IDLE`, `CTRL_RR`, `CTRL_SEL`, `PRI_SEL`, `SQ_SEL` | Select pending physical SQ according to port, priority, and round-robin policy |
| SQ read | `PARSE_SQ`, `PARSE_SQ_WAIT` | Generate SQ entry read address, issue read through command master, and wait for response |
| Command handling | `CMD_REQ`, `CMD_ACK` | Submit parsed command request and wait for result |
| PRP/SGL | `PRP_REQ`, `PRP_RESP` | Read descriptors, resolve page addresses, and generate data transfer descriptions |

Command parsing must detect invalid queue IDs, disabled queues, out-of-range command lengths, reserved fields, invalid PRP/SGL descriptors, protection-region violations, and unauthorized Namespace accesses, and return NVMe status codes in completions without issuing illegal media tasks to DRBB.

### 7.3 PRP and SGL Data Transfer

The DMA subsystem in `24_DATA_PATH` performs the following:

1. Compute the number of data segments from command direction and length.
2. Parse PRP1/PRP2 or SGL segment tables; check page boundaries, segment length limits, pointer-chain jumps, and loops.
3. Split large transfers into 512-bit aligned bursts; use byte strobes for unaligned head/tail bytes to protect valid data.
4. Return host response status, error responses, and tag reclamation to the command context; bus errors are encoded in the CQ status field.
5. Select `dp0`, `dp1`, or `cmb_axi_m_h` based on the target address region; reject PMR accesses when PMR is unhealthy or disabled.
6. Based on media encryption range-table hits, set encryption/decryption mode, algorithm, key ID, IV, and start LBA offset, and pass them to the crypto data path.

### 7.4 Completion and CQ Writeback

A CQ entry is a 16-byte standard NVMe completion entry containing:

- DW0: status field (`SC`, `SCT`, `CRD`, `M`, and Phase Tag `P`);
- DW1: command-specific result or reserved field;
- DW2: `SQHD` (SQ Head Pointer) and `SQID`;
- DW3: `CID` (Command Identifier) and status-specific fields.

`nvmc_pcie6_cq_wr_2048` computes the writeback address from the completion and CQ configuration:

\[
\text{cq\_addr} = \text{cq\_base} + \text{cq\_head} \times 16
\]

During writeback it drives valid byte lanes, write strobes, `reqid`, and `last` on the 512-bit data bus, and increments the corresponding CQ `head` after the writeback handshake succeeds. CQ full is determined by comparing `cq_head` with CQ size; when full, `cq_full` is asserted and unconsumed completions are not overwritten. After successful completion writeback, if queue interrupt enable is active, `intr_valid`, `intr_port`, and `intr_vec` requests are generated.

### 7.5 MSI-X and Interrupt Messages

MSI-X entries are programmed by host software; each 16-byte entry contains message address low/high words, message data, and vector control fields. After writing a completion entry, the IP:

1. Selects the table entry according to the configured vector number and port;
2. Reads message address, message data, and mask bit;
3. If the vector is masked, sets the corresponding PBA pending bit and waits for unmasking;
4. If unmasked, outputs an interrupt request and triggers message transmission through `pcie*_intx_set` or the top-level MSI-X channel;
5. `pending` status is released after the host clears the PBA bit.

`nvmc_pcie6_msix_msg` assembles table contents into ordered messages. Invalid accesses or out-of-range vectors do not generate messages and must be reported through error status.

### 7.6 DRBB Requests and Descriptors

DRBB converts command context into link descriptors and distributes them to four backend channels:

| Descriptor type | Content |
|---|---|
| `ctrl_link` | Link type, encryption/decryption mode/type, key ID, SM4 select, LBA offset, PI enable, control ID, port ID, metadata size and UID, SLBA low/high words |
| `pi_link_f` | PI format, PI check flags, E2E type, protection information, LBA start marker low/high words |
| `pi_link_s` | PI status, E2E type, protection check enables, LBA start/transfer length, Application Tag and mask |
| `data_link` | Link type, request ID, last-segment flag, transfer length, destination address low/high words |
| `hlink` | Sixteen 32-bit words containing port/control ID, metadata attributes, LBA transfer length/start, PI status, crypto attributes, SLBA, data pointers, and metadata pointers |

Each backend channel request info carries retry flag, link info, logical block count, and channel number. DRBB completes the request lifecycle through channel arbitration, UID allocation, writeback queue management, and error status collection. First/last data beats and ECC status returned by the backend are used for data integrity checking and CQ error status generation.

## 8 Address Protection and Resource Management

### 8.1 CMB/PMR Window Protection

`nvmc_pcie6_cmb_pmr_guard` performs the following checks on each CMB/PMR access:

- Decode function number, port number, and PF/VF attribute from `func_id[6:0]`;
- Check the CMB/PMR window enable for the corresponding port;
- Check whether the access address is within `[base, end]`;
- Block VF CMB/PMR access by default unless explicitly allowed by window configuration;
- Output `cmb_allowed`, `pmr_allowed`, `cmb_hit`, `pmr_hit`, and `vf_block`.

`nvmc_pcie6_cmb_pmr_regs` provides dual-port CMB/PMR base, end, and window-enable registers. `nvmc_pmr_health_decode` decodes PMR health state, and `nvmc_dma_pmr_target` determines whether a transfer target is in PMR; together they gate the PMR data path.

### 8.2 Boot Namespace Isolation

`nvmc_boot_ns` performs configuration validity checks and access checks for dual-port Boot Namespaces:

- Each port configures Boot NSID, base address, size, and enable;
- Configuration must have non-zero length, no end-address overflow, and no overlap between the two ports or with non-Boot regions;
- Access check inputs `nsid`, `lba`, and `len`; outputs allow, deny, peer-access flag, and configuration error;
- Peer NSID access or access outside the local Boot Namespace range produces a deny output.

### 8.3 Namespace Ownership, ANA, and Reservation

`nvmc_ns_subsys` parameters are `NSID_W=8`, `NS_NUM=128`, `PORT_NUM=2`, `KEY_W=64`, `GEN_W=32`, `RESV_TYPE_W=3`, `ANA_ST_W=3`, and `ANA_GRP_W=3`. Its functions include:

- Namespace owning port and Boot visibility configuration;
- ANA state and group configuration; inaccessible states block commands and assert access errors;
- Reservation commands: register, acquire, preempt, preempt-abort, release, and report;
- Reservation holder, type, key, and generation maintenance with conflict checks;
- Reservation record persistence, CRC checking, and reset replay recovery;
- Persistent storage overflow, corrupted record, and replay error counters.

### 8.4 Media Job Tracking and L2P Updates

`nvmc_job_track` manages media task UID allocation, release, round-robin order, and port-reset isolation; completing an empty queue produces an error flag. `nvmc_l2p_owner` maintains dual-port L2P update queues with dual-port write arbitration, ack consumption, back-to-back switching, full-queue stall, and port-reset flush.

### 8.5 Media Overlap Detection, Quota, and Weighted Arbitration

| Module | Key parameters/interfaces | Behavior |
|---|---|---|
| `nvmc_media_quota` | `quota0/1`, `shared_max`, `alloc/free`, `used0/1`, `shared_by0/1`, `shared_used`, `credit_ok0/1`, `overflow0/1` | Local port quota is used first; excess uses shared quota; shared usage is limited by `shared_max`; exceeding the limit rejects allocation and sets overflow; release reclaims local and shared usage |
| `nvmc_media_ovlp` | `TBL_DEPTH=1536`, dual-port push attributes, `accept/hit/result0/1/table_full/table_empty` | Detects LBA range overlap and read/write conflicts; write conflicts with overlapping read; read-read may proceed in parallel; older sequence requests may bypass waiting; result encoding is `RES_PASS=2'd0`, `RES_WAIT=2'd1`, `RES_ABORT=2'd2`; full table returns abort |
| `nvmc_media_arb` | Dual-port weights `wt0/wt1[3:0]`, requests `req[1:0]`, credit `credit_ok[1:0]` | Round-robin arbitration weighted by ratio; requests without credit are marked `blocked`; both weights zero sets `cfg_err` and grants nothing |

### 8.6 Firmware Mailbox and Asynchronous Events

`nvmc_fw_mbox` parameters are `MSG_W=32`, `SLOT_W=2`, `DEPTH=4`, `TIMEOUT_W=16`, and `TIMEOUT_VAL=60000`, providing:

- Dual-port Host-to-FW and FW-to-Host message queues with four slots each;
- Firmware action request, slot selection, cancel, and port action acknowledge;
- `act_busy`, `act_commit`, `act_abort`, `act_reject`, `act_timeout`, and `active_slot` outputs.

`nvmc_aen_router` parameters are `CODE_W=8`, `INFO_W=32`, `DEPTH=4`, `PTR_W=2`, and `CNT_W=3`, implementing asynchronous event queuing, per-port-mask routing and broadcast, and dual-port acknowledge consumption. When the queue is full, new events are dropped and `drop_cnt` increments.

### 8.7 Power Loss Protection

The `nvmc_plp` state machine contains:

| State | Encoding | Behavior |
|---|---|---|
| `ST_IDLE` | `3'd0` | Normal online state, waiting for power-fail or recovery request |
| `ST_DRAIN` | `3'd1` | Assert `stop_host` and `drain_req`, wait for dual-port `drain_ack`; enter flush after timeout |
| `ST_FLUSH` | `3'd2` | Assert `flush_req` and `flush_region` region by region, wait for `flush_ack`; assert done after all regions complete |
| `ST_DONE` | `3'd3` | Flush complete, waiting for `pwr_good` or reset |
| `ST_ABORT` | `3'd4` | Insufficient energy or exception condition; withdraw flush request and output abort |
| `ST_RECOVERY` | `3'd5` | Post-power-on recovery flush/replay region by region, wait for `recovery_ack`, return to idle when complete |

The PLP state machine outputs `pwr_fail_latched`, `flush_busy`, `flush_done`, `flush_abort`, `recovery_busy`, `recovery_done`, `flush_region`, and `recovery_region` to report power-event progress upward.

## 9 Error Handling and Reliability

### 9.1 Error Sources and Aggregation

`nvmc_pcie6_error` aggregates 16 error sources, typically including:

- Media AES range-table parity/range error aggregate output `media_aes_cfg_fatal`;
- BFM buffer release error;
- CQ response error `nvmc_cq_resp_err`;
- SQ Fetch error `sq_fetch_err`;
- PMR health error;
- DRBB link and backend errors;
- Other internal protocol or storage integrity errors.

Error status is held until software clears it by writing 1 to `nvmc_fatal_w1c`. `nvmc_fatal_summary` is the OR reduction of the status register and is active while any error remains uncleared. `pcie0_aer_out`/`pcie1_aer_out` combine `aer_in` with the fatal summary so the PCIe controller can report unrecoverable errors to the host.

### 9.2 Reset and FLR

- `sys_rst_n` resets all internal state and registers; the initialization flow begins after release.
- `media_aes_secure_rst_n` clears only the media encryption lock and error state while preserving range table contents.
- `nvmc_port_reset` independently handles `perst_n` and `flr_req` per port: on reset request it asserts `reset_busy`, raises `drain_req`, and waits for `drain_ack`; after timeout it continues reset; during reset it drives `port_rst_n` low and asserts `isolate`; on release it outputs a `reset_done` pulse.
- During FLR, the affected port's queues, DMA, media jobs, and interrupt state stop accepting new requests and complete draining; the other port keeps running.
- `flr_ack` asserts while `flr_done` is valid and releases after `flr_req` deasserts, completing the FLR handshake with the host.

### 9.3 DRBB and Media Errors

The DRBB register file provides:

- Writeback status error UID, more-error flags, and consume/flush control;
- Read-link response error address and valid/more/consume/flush status;
- Core0/Core1 UID status, finish length, and clear requests;
- Sixteen UID occupancy bitmap groups and eight writeback queue head/tail groups.

Media integrity errors include `invalid_pi_err`, `stg_chk_err`, `ref_chk_err`, `app_chk_err`, `guard_chk_err`, `be_sram_err`, and `dec_crc_err`, reported by class to DRBB UID status and error aggregation logic.

### 9.4 Timeouts and Drop Counters

- The port-reset drain timeout counter is 16 bit; reaching all ones forces entry into reset and asserts `drain_timeout`.
- FW Mailbox action requests that are not acknowledged within `TIMEOUT_VAL` cycles assert `act_timeout` and output abort status.
- When the AEN router queue is full, new events are dropped and `drop_cnt` increments; status and queue state recover after the host consumes queue entries.
- CQ full, SQ Fetch response errors, and DMA errors are reported through queue status, error status bits, and CQ status codes respectively.

## 10 Clock, Reset, and Constraints

### 10.1 Clock Structure

- Core logic uses a single clock `clk` with a 600 MHz target (approximately 1.667 ns period).
- Reference constraints also provide a 0.8 ns core-period constraint for evaluation at higher frequency targets.
- Register groups, BFM/ITV local windows, and DRBB status words support group-level clock gating; `dft_scan_en_i` bypasses gating, and register groups remain accessible while `sys_rst_n` is inactive.
- External AXI/APB interfaces and the core are in the same `clk` domain; if the system requires asynchronous interfaces, insert asynchronous bridges outside the IP.

### 10.2 Reset Structure

- `sys_rst_n` is an active-low asynchronous reset.
- Internal register files, queue contexts, DMA state, DRBB state, media range table, PLP state machine, and error aggregation logic all enter deterministic states after `sys_rst_n` release.
- `media_aes_secure_rst_n` is independent of `sys_rst_n` and is used to securely erase lock and error state without destroying the range table.
- Reset-related configuration must follow the order: reset first, then configure, then enable.

### 10.3 Timing Constraint Files

| Constraint file | Content |
|---|---|
| `30_CONSTRAINT/T01_REF_600M/nvmc_600m.sdc` | Core clock, companion virtual clock, asynchronous clock groups, and default uncertainty |
| `30_CONSTRAINT/T02_REF_0P8NS/nvmc_0p8ns.sdc` | Corresponding constraints for a 0.8 ns core period |

Constraint files are tool-independent SDC without vendor commands. Integration projects must add IO delays, drive cells, loads, clock-gating checks, scan chains, and process-library-specific constraints.

## 11 Synthesis and Integration Requirements

1. RTL must remain ASIC-synthesizable Verilog-2005 style and must not infer latches; sequential logic uses active-low asynchronous reset, and combinational logic covers all branches.
2. All source files and include paths follow `20_RTL/nvmc_product.f`, with header files resolved through include directories.
3. `32_SRAM/32_02_SRAM_WRAPPER` provides behavioral SRAM wrappers; during synthesis, replace them with real SRAM macros or black boxes from the target process library while preserving address, width, and read/write timing.
4. AXI2SRAM, clock-gating cells, and DFT cells are process-dependent hard IP or standard-cell library components supplied by the target process kit.
5. When media encryption is unused, tie all `media_aes_*` inputs to zero and hold `media_aes_secure_rst_n` low or release it with system reset.
6. When CMB/PMR is unused, configure the corresponding window enables to 0 and ensure the host does not issue CMB/PMR accesses.
7. When the dual-port control-plane shell or PCIe6 extended queue modules are unused, omit the corresponding instances at system integration level, but keep the file list and instantiations consistent and drive related inputs to idle.
8. Integration tests should cover reset release, APB/AXI configuration accesses, Admin queue initialization, I/O read/write commands, completion writeback and interrupts, CMB/PMR protection, media encryption configuration and error clearing, FLR isolation, PLP state transitions, and top-level fatal aggregation.

## 12 Compile Check and Verification

### 12.1 Compile Check

```bash
export NVMC_IP_ROOT=<package root>
python3 $NVMC_IP_ROOT/40_VERIF/V02_SCRIPT/run_compile_check.py $NVMC_IP_ROOT
```

The compile check verifies RTL syntax, include resolution, module declarations, and port connection consistency one file at a time as an independent compilation unit. Duplicate inline type definitions across files are avoided by independent compilation units.

### 12.2 Testcases

```bash
export NVMC_IP_ROOT=<package root>
python3 $NVMC_IP_ROOT/40_VERIF/V02_SCRIPT/run_testcases.py $NVMC_IP_ROOT
python3 $NVMC_IP_ROOT/40_VERIF/V02_SCRIPT/run_top_testcases.py $NVMC_IP_ROOT
```

The package provides:

- 20 module-level self-checking testcases covering synchronous FIFO, round-robin arbitration, port reset, BFM priority encoding, PCIe6 CQ map/CSR/MSI-X, and architectural scenarios including media encryption, PMR, Boot Namespace, PLP, quota, DRBB arbitration, CMB/PMR guard, error aggregation, media overlap/job/L2P, Namespace reservation, and persistence;
- One `nvmc_top` top-level external-interface integration testcase, `tc21_top_arch_bringup`, which stimulates APB, Media AES direct/sideband ports, and FLR/AER/fatal ports through top-level integration paths;
- A 14-scenario matrix S01-S14 mapping scenarios to testcases, see `40_VERIF/V03_TESTCASE/NVMC_IP_ARCH_SCENARIOS.md`.

Gate-level simulation, logic synthesis, static timing analysis, CDC signoff, formal verification, low-power signoff, DFT, and commercial VIP stress verification are completed by the integration project according to the target process and system environment.

## 13 Verification Coverage Matrix

| Capability domain | Covered scenarios | Main verification points |
|---|---|---|
| Controller registers and APB/AXI access | S01, S14, tc21 | Reset values, read-only fields, byte strobes, queue configuration readback, error responses |
| Admin/I/O queues and doorbells | S01, S09 | Queue field programming, tail/head doorbell checks, full queue, error encoding |
| CQ completion and MSI-X | S01, S09 | Completion address/payload/strobes, head increment, vector output, PBA pending and clear |
| Host data transfer and PMR | S02, S07, S13 | PRP/SGL path, address windows, PMR health gating, CMB pass-through |
| Media encryption and range table | S02, S14, tc21 | LBA range hit, AES/SM4 selection, staging/commit, overlap rejection, lock and error clear |
| Boot Namespace and Namespace reservation | S03, S12 | Dual-port isolation, invalid configuration, ANA, reservation commands, persistent replay |
| Media QoS and job management | S05, S10, S11 | Local/shared quota, overlap detection, weighted arbitration, job tracking, L2P updates |
| DRBB and backend arbitration | S06, S13 | 16-channel polling, UID status, error status, four-channel backend bridge |
| Errors, AER, and FLR | S13, S14 | W1C, fatal summary, AER propagation, FLR isolation and acknowledge |
| Power-loss protection and reset | S04, S08 | Drain/flush/recovery/abort, timeout, PERST/FLR drain reset |
| Top-level integration | S14, tc21 | External APB, Media AES dual paths, fatal W1C, FLR/AER, reset default state |

## 14 Integration Notes

- All queue, Namespace, Boot Namespace, CMB/PMR, and media encryption configurations must be completed before enabling the corresponding queue or port.
- Before modifying the media encryption range table, confirm that no in-flight read/write job hits the affected range; use software exclusion or port reset isolation between range-table writes and job execution.
- Once media encryption configuration is locked, only `media_aes_secure_rst_n` can unlock it; the system design must provide a controllable reset path for this signal.
- The CQ Head Doorbell may only be advanced by the host after reading completion entries; out-of-range or unchanged writes do not update internal state, and software should check error responses.
- During FLR or PERST, wait for `flr_ack`/`reset_done` before reinitializing the port to avoid mixing old queue/DMA state with new configuration.
- Any uncleared fatal status keeps `nvmc_fatal_summary` and AER outputs asserted; software should clear sources individually and confirm root causes are removed.
- Interface widths, queue ID space, and MSI-X vector numbering of the extension control-plane shell and PCIe6 queue modules must match system integration configuration to avoid queue/vector table misalignment.