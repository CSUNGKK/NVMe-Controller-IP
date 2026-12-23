# NVMe Controller IP (NVMC IP)

A PCIe 6.0 / NVMe 2.3 controller frontend for NAND-based storage systems.

**Developed by:** Doubao Agent + DeepSeek V4.1 Flash

## Overview

The NVMC IP is an ASIC-synthesizable NVMe controller frontend that bridges a PCIe 6.0 host to a NAND media backend. It implements the controller register set, Admin and I/O submission/completion queues, PRP/SGL host-memory access, CMB/PMR access protection, inline media encryption, Protection Information (PI) generation and checking, a 4-channel DRBB media bridge, dual-port resource management, and power-loss protection control.

The IP is suitable for integration into SSD controllers, storage SoCs, and FPGA/ASIC prototyping platforms. The package includes synthesizable RTL, reference timing constraints, specifications, register documentation, software/hardware flow documentation, and self-checking verification testcases.

## Key Features

- **NVMe 2.3 controller frontend:** Admin and I/O Submission Queues (SQ), Completion Queues (CQ), doorbell handling, command parsing, PRP/SGL processing, and MSI-X interrupt generation.
- **PCIe 6.0 integration:** PCIe error and FLR/AER handling, 2048-queue support, and a 2178-entry MSI-X subsystem.
- **High-throughput data path:** Dual host data masters, CMB master, 512-bit internal data path, DMA burst splitting, address alignment, and multi-tag tracking.
- **NAND media backend:** 4-channel DRBB bridge, UID-based buffer management (BFM), Link Descriptor Memory (LDM), and Interval Table (ITV) range indexing.
- **Security and data integrity:** AES/SM4 media encryption, LBA range matching, key and mode control, CMB/PMR window guards, PI generation/checking, CRC, error aggregation, and AER reporting.
- **Dual-port and virtualization:** PF/VF function mapping, dual-port CSR routing, port enumeration and reset, AEN routing, firmware mailbox, media quota, overlap detection, weighted arbitration, job tracking, and L2P ownership.
- **Namespace and QoS management:** Boot Namespace isolation, Namespace ownership and ANA state, reservations with persistent replay, per-port/shared quotas, and predictable multi-stream arbitration.
- **Power-loss protection:** Power-fail detection, host stop, dual-port drain, per-region flush, recovery, and insufficient-energy or timeout abort handling.
- **Clean RTL delivery:** ASIC-synthesizable RTL with no inferred latches, reference 600 MHz timing constraints, and no source comments in delivered RTL/SDC files.

## Available Top-Level Modules

| Module | Description |
|---|---|
| `nvmc_top` | Main digital frontend for SoC or PCIe controller integration. Exposes APB CSR, AXI configuration slave, Host BAR slave, MSI-X slave, dual-port host data masters, CMB master, command/data master, 4-channel DRBB/LDM, media encryption sideband, PCIe error/FLR/AER, and interrupt interfaces. |
| `nvmc_sub` | Subsystem top with the embedded AES/SM4 encryption engine (`nvmc_encrypt_top`) integrated and PI checking provided by `nvmc_pichk_top`. |
| `nvmc_top_axis` | Self-contained top for AXIS streaming integration with 256-bit AXIS-style data channels, CSR, SQ/CQ, DMA, DRBB, PI checking, and PCIe6 error/FLR/AER logic. |
| `nvmc_dualport_shell` | Dual-port control-plane shell integrating port reset, port enumeration, CSR aperture routing, Boot Namespace, Namespace/Reservation, media quota, overlap detection, weighted arbitration, shared crypto pool, firmware mailbox, AEN routing, and PLP. |
| PCIe6 extension blocks | Extended queue, CQ map/writeback, MSI-X table, function map, admin engine, feature top, media adapter, CMB/PMR registers and guards, and error subsystem. |

## Package Structure

```
NVMC_IP_DELIVERY_EN/
|-- README.md
|-- 10_SPEC/
|   |-- S01_SPEC_DOC/
|   |   |-- NVMC_IP_SPEC.md
|   |   `-- NVMC_IP_SW_HW_FLOW.md
|   |-- S02_PORT_DATA/
|   |   |-- interface_summary.csv
|   |   |-- nvmc_top_ports.csv
|   |   `-- nvmc_sub_ports.csv
|   `-- S03_REGISTER_MAP/
|       `-- NVMC_IP_REGISTER_MAP.md
|-- 20_RTL/
|   |-- 21_TOP/
|   |-- 22_PORT/
|   |-- 23_CMD_PATH/
|   |-- 24_DATA_PATH/
|   |-- 25_RESOURCE_MGMT/
|   |-- 26_CFG_REGS/
|   |-- 27_MEDIA/
|   |-- 28_BUS_INTERCONNECT/
|   |-- 29_PLP/
|   |-- 30_SECURITY/
|   |-- 31_COMMON/
|   |-- 32_SRAM/
|   `-- 33_CORE/
|-- 30_CONSTRAINT/
|   |-- T01_REF_600M/nvmc_600m.sdc
|   `-- T02_REF_0P8NS/nvmc_0p8ns.sdc
`-- 40_VERIF/
    |-- V01_SUMMARY/NVMC_IP_VERIFICATION.md
    |-- V02_SCRIPT/
    |   |-- run_compile_check.py
    |   |-- run_testcases.py
    |   `-- run_top_testcases.py
    `-- V03_TESTCASE/
        |-- NVMC_IP_ARCH_SCENARIOS.md
        |-- NVMC_IP_TESTCASES.md
        `-- tc01_sync_fifo_tb.sv ... tc21_top_arch_bringup_tb.sv
```

The product file list is located at:

```text
20_RTL/21_TOP/21_04_FILELIST/nvmc_product.f
```

## Quick Start

Set the package root and run the verification scripts:

```bash
export NVMC_IP_ROOT=<package root>

# Per-file RTL syntax and semantic compile check (requires pyslang)
python3 "$NVMC_IP_ROOT/40_VERIF/V02_SCRIPT/run_compile_check.py" "$NVMC_IP_ROOT"

# Module-level self-checking testcases (requires iverilog)
python3 "$NVMC_IP_ROOT/40_VERIF/V02_SCRIPT/run_testcases.py" "$NVMC_IP_ROOT"

# Top-level integration bring-up test (requires Verilator)
python3 "$NVMC_IP_ROOT/40_VERIF/V02_SCRIPT/run_top_testcases.py" "$NVMC_IP_ROOT"
```

Use `nvmc_product.f` with the `$NVMC_IP_ROOT` environment variable when compiling the full RTL product.

## Documentation

| Document | Content |
|---|---|
| `10_SPEC/S01_SPEC_DOC/NVMC_IP_SPEC.md` | Detailed design specification: functional boundaries, architecture, external interfaces, queue and command model, register programming model, address protection, media encryption, reliability mechanisms, and integration constraints |
| `10_SPEC/S01_SPEC_DOC/NVMC_IP_SW_HW_FLOW.md` | Software, firmware, and hardware interaction flows, including initialization, command execution, error handling, and exceptional paths |
| `10_SPEC/S03_REGISTER_MAP/NVMC_IP_REGISTER_MAP.md` | Configuration space, NVMe registers, Media AES, DRBB, BFM, and ITV register descriptions |
| `10_SPEC/S02_PORT_DATA/` | Top-level port lists and interface group summary |
| `40_VERIF/V01_SUMMARY/NVMC_IP_VERIFICATION.md` | Verification scope, testcase list, architectural scenario coverage, and integration-phase signoff items |
| `40_VERIF/V03_TESTCASE/NVMC_IP_TESTCASES.md` | Testcase descriptions and execution notes |
| `40_VERIF/V03_TESTCASE/NVMC_IP_ARCH_SCENARIOS.md` | Architectural scenario matrix and testcase mapping |

## Verification Summary

- 295 RTL source files and 10 header files delivered; all file-list entries resolve.
- 295/295 RTL files pass the per-file compile check.
- 20/20 module-level self-checking testcases pass.
- 1/1 top-level `nvmc_top` integration bring-up test passes.
- 14 architectural scenarios (S01-S14) are covered by executable testchains.
- RTL and SDC source files contain no comments, and file/directory naming checks pass.

Integration-phase work to be completed in the target project includes gate-level simulation, synthesis and static timing analysis, power signoff, CDC/RDC signoff, formal verification, DFT scan insertion, and commercial VIP/SoC-level stress testing.

## Integration Notes

- The IP uses a single core clock input `clk`; any external clock-domain crossing must be handled outside the IP with appropriate synchronization.
- The system must provide the PCIe PHY/controller, NAND media or backend model, SRAM macro wrappers, firmware, and board-level power-loss protection circuitry as required by the target product.
- Apply the reference SDC files as a starting point and close timing against the target process, voltage, and temperature corners.
- For safety- or security-critical products, complete system-level certification and security review at the product level.

## Development Attribution

This NVMe Controller IP package was developed by **Doubao Agent + DeepSeek V4.1 Flash**.