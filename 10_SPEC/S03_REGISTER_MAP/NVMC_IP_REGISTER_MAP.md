# NVMC IP Register Map

## 1 Address Space

### 1.1 Configuration Region (AXI Slave `axi_s_cfg`)

| Offset range | Region | Content |
|---|---|---|
| `0x00_0000`-`0x0B_8000` | NVMC extended CSR | Port/function map, queue extension registers, error registers, Media AES control, DRBB configuration |
| `0x0C_0000`-`0x0C_A000` | LDM | Link Descriptor Memory configuration |
| `0x0C_A000`-`0x0C_F000` | ITV | Interval Table configuration |
| `0x0C_F000`-`0x0D_0000` | BFM | Buffer Manager configuration |
| `0x0D_0000`-`0x20_0000` | Reserved | Does not respond as valid configuration |

### 1.2 Host BAR Region (AXI Slave `axi_s`)

| Offset range | Region | Content |
|---|---|---|
| `0x00_0000`-`0x10_0000` | Controller windows 0-127 | 128 controller windows, `0x8000` per window, NVMe 2.3 controller registers and doorbells |
| `0x10_0000`-`0x40_0000` | Unused | No valid controller window |

Within each controller window:

| Offset | Register | Access | Description |
|---|---|---|---|
| `0x0000` | `CAP` | RO | 64-bit controller capabilities |
| `0x0008` | `VS` | RO | Protocol version `0x0002_0300` |
| `0x000C` | `INTMS` | RW | Interrupt mask set |
| `0x0010` | `INTMC` | RW | Interrupt mask clear |
| `0x0014` | `CC` | RW | Controller configuration |
| `0x001C` | `CSTS` | RO | Controller status |
| `0x0020` | `NSSR` | RW | NVM subsystem reset |
| `0x0024` | `AQA` | RW | Admin queue attributes |
| `0x0028` | `ASQ` | RW | Admin SQ base address, 64 bit |
| `0x0030` | `ACQ` | RW | Admin CQ base address, 64 bit |
| `0x0038` | `CMBLOC` | RW | CMB location and attributes |
| `0x003C` | `CMBSZ` | RW | CMB size and capabilities |
| `0x0050` | `CMBMSC` | RW | CMB memory space control |
| `0x0058` | `CMBSTS` | RO | CMB status |
| `0x0060` | `PMRCAP` | RO | PMR capabilities |
| `0x0064` | `PMRCTL` | RW | PMR control |
| `0x0068` | `PMRSTS` | RO | PMR status |
| `0x006C` | `PMREBS` | RO | PMR elastic buffer support |
| `0x0074` | `PMRMSCL` | RW | PMR memory space control low |
| `0x0078` | `PMRMSCU` | RW | PMR memory space control high |
| `0x1000` onward | Doorbell array | RW | Two 32-bit doorbells per queue pair |

### 1.3 MSI-X Slave (`axi_s_msix`)

The internal MSI-X table and PBA layout uses 64 KB per port:

| Offset | Size | Content |
|---|---|---|
| `0x0000`-`0x440F` | 1089 x 16 bytes | Port 0 vector table |
| `0x4410`-`0x450F` | 256 bytes | Port 0 PBA, 1089 bits |
| `0x1_0000`-`0x1_440F` | 1089 x 16 bytes | Port 1 vector table |
| `0x1_4410`-`0x1_450F` | 256 bytes | Port 1 PBA, 1089 bits |

Each vector-table entry contains:

| Byte offset | Field |
|---|---|
| `0x0`-`0x3` | Message address low |
| `0x4`-`0x7` | Message address high |
| `0x8`-`0xB` | Message data |
| `0xC`-`0xF` | Vector control (mask bit) |

Out-of-range, unaligned, or PBA-out-of-range accesses return SLVERR.

## 2 NVMC Extension Register Groups

| Group | Address range | Content |
|---|---|---|
| Function Map | `0x00_0000`-`0x00_0FFF` | PF/VF mapping, port/function enable, DMA function attributes |
| Port Reset and Enumeration | `0x00_1000`-`0x00_1FFF` | Port reset status, reset done, port isolation status |
| Queue Control | `0x01_0000`-`0x04_FFFF` | I/O queue base, size, vector, enable, and attributes |
| CQ CSR | `0x05_0000`-`0x08_FFFF` | CQ field configuration including base, size, vector, control ID, threshold, enable |
| CQ Map / Doorbell | `0x09_0000`-`0x09_0FFF` | CQ head doorbell mapping and error status |
| Error and AER | `0x0B_0000`-`0x0B_1FFF` | Fatal status, W1C, AER output, source status |
| DRBB Registers | `0x0B_8000`-`0x0B_8FFF` | DRBB link, UID, writeback, and error status registers |
| Media AES CSR | `0x0A_0000`-`0x0A_0FFF` | Media encryption control, status, error clear |

Register accesses support byte strobes, write-1-to-clear and read-to-clear fields. Unmapped address accesses return error response.

## 3 Queue Register Programming

### 3.1 I/O Queue Base Configuration

Each I/O queue pair configures:

| Field | Width | Description |
|---|---|---|
| SQ base address | 64 bit | Page-aligned SQ base address |
| SQ size | 16 bit | Queue depth minimal 2 entries |
| CQ base address | 64 bit | Page-aligned CQ base address |
| CQ size | 16 bit | Queue depth minimal 2 entries |
| Interrupt vector | 16 bit | MSI-X vector number |
| Control ID | 7 bit | CQ control ID |
| Queue enable | 1 bit | Queue active enable |
| Interrupt enable | 1 bit | Completion interrupt enable |
| Contiguous flag | 1 bit | Queue physically contiguous indicator |
| Almost Full threshold | 13 bit | CQ Almost Full threshold |

### 3.2 2048-Queue CQ CSR Field Selection

The CQ CSR interface selects fields with `cfg_fld[2:0]`:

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

### 3.3 CQ Doorbell Error Codes

`nvmc_pcie6_cq_map_2048` returns `db_err_code[2:0]` for each doorbell write: 

| Error code | Condition | Behavior |
|---|---|---|
| `3'b000` | Valid and value changed | Update internal CQ head and emit one-cycle `db_pulse` |
| `3'b001` | Queue not enabled | Drop write; keep current head; no pulse |
| `3'b010` | Written value >= queue size | Drop write; keep current head; no pulse |
| `3'b100` | Written value equals current head | No state change; no pulse |

## 4 Media AES Registers

### 4.1 Range Table Entry Format

The range table has 32 entries x 242 bits:

| Bits | Field | Description |
|---|---|---|
| `[0]` | `valid` | Entry valid |
| `[1]` | `global` | Global entry, valid for all LBAs |
| `[2]` | `read_en` | Read direction enable |
| `[3]` | `write_en` | Write direction enable |
| `[4]` | `aes` | Select AES |
| `[5]` | `sm4` | Select SM4 |
| `[7:6]` | `mode` | Encryption mode |
| `[9:8]` | `type` | Encryption type |
| `[17:10]` | `key_id` | Key ID |
| `[49:18]` | `nlb` | Logical block count, 32 bit |
| `[113:50]` | `start_lba` | Start LBA, 64 bit |
| `[241:114]` | `iv` | Initial vector, 128 bit |

### 4.2 Direct Configuration Port

Direct port signals:

- `media_aes_cfg_we`, `cfg_idx[4:0]`, `cfg_wdata[241:0]`: entry write;
- `cfg_lock`: request to set lock;
- `cfg_ren`, `cfg_raddr[7:0]`, `cfg_rdata[31:0]`: 32-bit word readback, where `cfg_raddr[7:5]` selects entry and `[4:0]` selects word address in bytes (`word * 4`);
- `media_aes_cfg_locked`: sticky lock state;
- `cfg_parity_err`, `cfg_range_err`, `cfg_parity_err_clr`: error state and clear;
- `media_aes_cfg_fatal = cfg_parity_err | cfg_range_err`: top-level aggregate fatal output.

After lock assertion, direct writes and sideband staged writes/commit/lock writes are rejected. Only `media_aes_secure_rst_n` clears the sticky lock.

### 4.3 Sideband APB Registers

| Address | Name | Access | Description |
|---|---|---|---|
| `0x000`-`0x3FF` | `ENTRY0..31_STAGE_RB` | R/W | Entry staging and readback: `entry * 32 + word * 4`; word 7 bits `[17:0]` valid |
| `0x400` | `CONTROL_STATUS` | R/W | Control and status register; read and write bit definitions differ |
| `0x404` | `ID` | R | Returns `0x4D41_4553` |

#### 4.3.1 `CONTROL_STATUS` Write

Write requires `pstrb = 4'hF` and `pprot = 3'b001`; otherwise `pslverr` is returned.

| Bit | Name | Behavior |
|---|---|---|
| `[0]` | `commit` | Commit staged 242-bit entry to range table; requires `stage_complete=1`, unlocked, no range conflict, no parity error, released secure reset; cannot be set together with lock |
| `[1]` | `lock` | Set sticky lock; cannot be set together with commit |
| `[2]` | `clear` | Clear parity error and range error state without altering configured entries or lock state |

#### 4.3.2 `CONTROL_STATUS` Read

| Bits | Field | Description |
|---|---|---|
| `[0]` | `cfg_locked` | Configuration lock state |
| `[1]` | `cfg_parity_err` | Range-table parity error state |
| `[2]` | `stage_complete` | `stage_mask == 8'hFF` |
| `[3]` | `stage_dirty` | Uncommitted staged content exists |
| `[8:4]` | `stage_entry` | Current staged entry index |
| `[16:9]` | `stage_mask` | Write completion mask of the 8 staged words |
| `[17]` | `cfg_range_err` | Range conflict state |
| `[18]` | `fatal` | CSR-level fatal state, mapped to `cfg_parity_err` |

Note: `CONTROL_STATUS[18]` only reflects parity error, while top-level `media_aes_cfg_fatal` is `cfg_parity_err | cfg_range_err`. Either error asserts top-level fatal and propagates to `nvmc_fatal_status`.

## 5 DRBB Registers

DRBB register window starts at `0x8000` in the configuration CSR region, using 16-byte slots and 128-bit accesses. Byte strobes merge write data; unmapped reads return all ones.

| Slot offset | Register | Main fields |
|---|---|---|
| `0x000` | `LINK_BASE` | Link base low/high words, writeback buffer maximum number, error UID, error valid/more/consume/flush |
| `0x010` | `CMD_RD_BUS_ERR` | Read-link response error address and valid/more/consume/flush |
| `0x020` | `UIDSTS_CORE0` | Core0/Core1 current UID, busy, CQ update, finish length, clear requests |
| `0x030`-`0x120` | `UIDSTS_NUM0`-`UIDSTS_NUM15` | Sixteen UID occupancy bitmap words |
| `0x130`/`0x140` | `WBSTS_TAIL_HEAD_F`/`WBSTS_TAIL_HEAD_S` | Eight writeback buffer groups: tail read-only, head read/write |
| `0x150`-`0x180` | `WBSTS_ADDR_F`/`S`/`T`/`FU` | Writeback buffer low/high address fields |
| `0x190` | `DRBB_MGR` | Free UID search, auto-search enable, UID high-water management, PI link enable |

DRBB status registers are used for error UID query, read-link bus error query, UID occupation query, and writeback queue head/tail programming. Software must consume or flush error status after handling to prevent stale status.

## 6 BFM and ITV Registers

### 6.1 BFM Window

BFM window is `0x0C_F000`-`0x0C_FFFF`, containing 5 port groups with `0x100` stride. Each group repeats:

| Offset | Register | Description |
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

### 6.2 ITV Window

ITV window is `0x0C_A000`-`0x0C_EFFF`, implementing a 5-order B-tree interval table:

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

Each node contains leaf flag, interval count, interval start/length, and child pointer fields. The table is used to map LBA intervals to metadata indices; software initializes entries and checks status through the ITV window before enabling dependent I/O.

## 7 LDM Window

LDM window is `0x0C_0000`-`0x0C_A000`, used to configure the link descriptor memory base and access attributes. DRBB uses the configured base to generate link descriptor addresses.

## 8 Register Access Rules

1. Reserved bits read as zero and ignore writes unless specified.
2. Write-1-to-clear fields clear status bits only when the corresponding written bit is 1.
3. Read-to-clear fields clear after a successful read response.
4. Invalid addresses, misaligned accesses, or invalid access attributes return error responses (`SLVERR`/`pslverr`).
5. Software must not write queue enables or Media AES commit while the corresponding hardware busy/state checks are active; check status first.
6. Access to Host BAR registers uses the controller window selected by the upper window index; writes outside existing controller windows must not alias to valid registers.