`ifndef D_NVMC_SQ_DEF_MACRO
`define D_NVMC_SQ_DEF_MACRO

`define SQ_FETCH_IDLE      4'b0
`define SQ_FETCH_CTRL_RR   4'b10
`define SQ_FETCH_CTRL_SEL  4'b11
`define SQ_FETCH_PRI_SEL   4'b100
`define SQ_FETCH_SQ_SEL    4'b101
`define SQ_FETCH_PARSE_SQ  4'b1000
`define SQ_FETCH_PARSE_SQ_WAIT  4'b1001
`define SQ_FETCH_CMD_REQ   4'b1010
`define SQ_FETCH_CMD_ACK   4'b1011
`define SQ_FETCH_PRP_REQ   4'b1100
`define SQ_FETCH_PRP_RESP  4'b1101

`define SQ_RESP_IDLE       1'b0
`define SQ_RESP_DATA       1'b1

`define SQ_HDL_IDLE    2'b00
`define SQ_HDL_CHK     2'b01
`define SQ_HDL_ROUTE   2'b10
`define SQ_HDL_WAIT    2'b11

`define CMD_DEAL_IDLE   3'b000
`define CMD_DEAL_ARB    3'b001
`define CMD_DEAL_REQ0   3'b100

`define CMD_DEAL_REQ    3'b111

`define NVMC_ARB_IDLE    2'b00
`define NVMC_ARB_GNT_INT 2'b01
`define NVMC_ARB_GNT     2'b10

`define SQ_INTV_INB_IDLE    1'b0
`define SQ_INTV_INB_PUSH    1'b1

`define SQ_BFM_IDLE         3'b000
`define SQ_BFM_POPCMD       3'b001
`define SQ_BFM_PUSH         3'b010
`define SQ_BFM_ALLOC        3'b011
`define SQ_BFM_END          3'b100
`define SQ_BFM_WAIT         3'b101

`define SQ_DMASTS_IDLE      2'b00
`define SQ_DMASTS_COMB      2'b01
`define SQ_DMASTS_HWRQ      2'b10
`define SQ_DMASTS_FWRQ      2'b11

`define HWR_INTV_INB_IDLE    1'b0
`define HWR_INTV_INB_PUSH    1'b1

`define HWR_LDM_IDLE         3'b000
`define HWR_LDM_POPCMD       3'b001
`define HWR_LDM_REQUID       3'b010
`define HWR_LDM_UID          3'b011
`define HWR_LDM_LINK0        3'b100
`define HWR_LDM_LINK1        3'b101
`define HWR_LDM_PUSH         3'b110


`endif
