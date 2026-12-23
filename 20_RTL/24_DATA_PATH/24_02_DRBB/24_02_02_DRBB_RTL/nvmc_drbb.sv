`include "nvmc_drbb_def.svh"
module nvmc_drbb #(
  parameter NFC_DWID              = 256,
  parameter NVMC_DWID             = 512,
  parameter AXIM_H_WR_AID         = 13,
  parameter AXIM_H_WR_AWID        = 64,
  parameter AXIM_H_WR_SIZE        = 13,
  parameter AXIM_H_WR_USER_DWID   = 10,
  parameter AXIM_CMD_RD_AID       = 14,
  parameter AXIM_CMD_RD_AWID      = 64,
  parameter AXIM_CMD_RD_SIZE      = 13,
  parameter AXIM_CMD_RD_DWID      = 256,
  parameter AXIM_CMD_WR_AID       = 14,
  parameter AXIM_CMD_WR_AWID      = 64,
  parameter AXIM_CMD_WR_SIZE      = 13,
  parameter AXIM_CMD_WR_DWID      = 256,
  parameter AXIM_CMD_WR_USER_DWID = 9,
  parameter AXIS_AWID             = 20,
  parameter AXIS_DWID             = 128,
  parameter NFC_INFO_DWID         = 33,
  parameter PI_INFO_DWID          = 216,
  parameter DECRY_INFO_DWID       = 32
)(
  input                                    drbb_be0_req,
  input        [NFC_INFO_DWID-1:0]         drbb_be0_req_info,
  output logic                             drbb_be0_ack,
  input        [NFC_DWID-1:0]              drbb_be0_din,
  input        [1:0]                       drbb_be0_din_chid,
  input        [2:0]                       drbb_be0_din_nlb,
  input        [1:0]                       drbb_be0_ecc_sts,
  input                                    drbb_be0_din_vld,
  output logic                             drbb_be0_din_rdy,
  input                                    drbb_be0_din_fst,
  input                                    drbb_be0_din_lst,
  input                                    drbb_be1_req,
  input        [NFC_INFO_DWID-1:0]         drbb_be1_req_info,
  output logic                             drbb_be1_ack,
  input        [1:0]                       drbb_be1_din_chid,
  input        [2:0]                       drbb_be1_din_nlb,
  input        [1:0]                       drbb_be1_ecc_sts,
  input        [NFC_DWID-1:0]              drbb_be1_din,
  input                                    drbb_be1_din_vld,
  output logic                             drbb_be1_din_rdy,
  input                                    drbb_be1_din_fst,
  input                                    drbb_be1_din_lst,
  input                                    drbb_be2_req,
  input        [NFC_INFO_DWID-1:0]         drbb_be2_req_info,
  output logic                             drbb_be2_ack,
  input        [1:0]                       drbb_be2_din_chid,
  input        [2:0]                       drbb_be2_din_nlb,
  input        [1:0]                       drbb_be2_ecc_sts,
  input        [NFC_DWID-1:0]              drbb_be2_din,
  input                                    drbb_be2_din_vld,
  output logic                             drbb_be2_din_rdy,
  input                                    drbb_be2_din_fst,
  input                                    drbb_be2_din_lst,
  input                                    drbb_be3_req,
  input        [NFC_INFO_DWID-1:0]         drbb_be3_req_info,
  output logic                             drbb_be3_ack,
  input        [1:0]                       drbb_be3_din_chid,
  input        [2:0]                       drbb_be3_din_nlb,
  input        [1:0]                       drbb_be3_ecc_sts,
  input        [NFC_DWID-1:0]              drbb_be3_din,
  input                                    drbb_be3_din_vld,
  output logic                             drbb_be3_din_rdy,
  input                                    drbb_be3_din_fst,
  input                                    drbb_be3_din_lst,

  output logic                             amst_h_wr_req,
  input                                    amst_h_wr_ack,
  output logic [AXIM_H_WR_AID-1:0]         amst_h_wr_intid,
  output logic [AXIM_H_WR_AWID-1:0]        amst_h_wr_addr,
  output logic [AXIM_H_WR_USER_DWID-1:0]   amst_h_wr_user,
  output logic [AXIM_H_WR_SIZE-1:0]        amst_h_wr_size,
  output logic [NVMC_DWID-1:0]             amst_h_wr_data,
  input        [1:0]                       amst_h_wr_bresp,
  input        [AXIM_H_WR_AID-1:0]         amst_h_wr_bretnid,
  input                                    amst_h_wr_bvalid,
  output logic                             amst_h_wr_bready,

  output logic                             amst_cmd_rd_req,
  input                                    amst_cmd_rd_ack,
  output logic [AXIM_CMD_RD_AID-1:0]       amst_cmd_rd_intid,
  output logic [AXIM_CMD_RD_AWID-1:0]      amst_cmd_rd_addr,
  output logic [AXIM_CMD_RD_SIZE-1:0]      amst_cmd_rd_size,
  input        [AXIM_CMD_RD_DWID-1:0]      amst_cmd_rd_data,
  input                                    amst_cmd_rd_valid,
  input        [1:0]                       amst_cmd_rd_resp,
  input        [AXIM_CMD_RD_AID-1:0]       amst_cmd_rd_retnid,
  input                                    amst_cmd_rd_eop,

  output logic                             amst_cmd_wr_req,
  input                                    amst_cmd_wr_ack,
  output logic [AXIM_CMD_WR_AID-1:0]       amst_cmd_wr_intid,
  output logic [AXIM_CMD_WR_AWID-1:0]      amst_cmd_wr_addr,
  output logic [AXIM_CMD_WR_USER_DWID-1:0] amst_cmd_wr_user,
  output logic [AXIM_CMD_WR_SIZE-1:0]      amst_cmd_wr_size,
  output logic [AXIM_CMD_WR_DWID-1:0]      amst_cmd_wr_data,
  input        [AXIM_CMD_WR_AID-1:0]       amst_cmd_wr_bretnid,
  input        [1:0]                       amst_cmd_wr_bresp,
  input                                    amst_cmd_wr_bvalid,
  output logic                             amst_cmd_wr_bready,

  input        [AXIS_AWID-1:0]             drbb_cfg_addr,
  input                                    drbb_cfg_wr_en,
  input                                    drbb_cfg_rd_en,
  input        [AXIS_DWID/8-1:0]           drbb_cfg_be,
  input        [AXIS_DWID-1:0]             drbb_cfg_wr_data,
  output logic [AXIS_DWID-1:0]             drbb_cfg_rd_data,

  output logic                             decry_arb_req,
  input                                    decry_arb_ack,
  output logic                             decry_req,
  input                                    decry_ack,
  output logic [DECRY_INFO_DWID-1:0]       decry_req_info,
  output logic [NVMC_DWID-1:0]             decry_din,
  output logic                             decry_din_vld,
  input                                    decry_din_rdy,
  input        [NVMC_DWID-1:0]             decry_dout,
  input                                    decry_dout_vld,
  output logic                             decry_dout_rdy,
  output logic [127:0]                     decry_xts_tw_data,
  output logic [2:0]                       decry_xts_tw_mem_id,
  output logic                             decry_xts_tw_algo,
  output logic [3:0]                       decry_xts_tw_key_id,
  output logic                             decry_xts_tw_push,

  output logic                             pi_req,
  input                                    pi_ack,
  output logic [PI_INFO_DWID-1:0]          pi_req_info,
  output logic [NVMC_DWID-1:0]             pi_din,
  output logic                             pi_din_vld,
  input                                    pi_din_rdy,
  input        [NVMC_DWID-1:0]             pi_dout,
  input                                    pi_dout_vld,
  output logic                             pi_dout_rdy,
  input                                    pi_dout_md_indr,
  input        [4:0]                       pichk_sts_data,
  input                                    pichk_sts_vld,
  output logic                             pichk_sts_rdy,

  input                                    drbb_cq_full,
  output logic                             drbb_cq_push,
  output logic [160-1:0]                   drbb_cq_push_data,
  input                                    drbb_cq_rls_vld,
  input        [2:0]                       drbb_cq_rls_info,
  output logic                             drbb_cq_rls_rdy,

  input                                    hwr_fuid_req,
  output logic                             hwr_fuid_ack,
  output logic [10:0]                      hwr_fuid_ack_info,
  input                                    hwr_cfg_uid_en,
  input        [10:0]                      hwr_cfg_uid_data,
  input        [95:0]                      hwr_cfg_uid_info,

  input        [2:0]                       csr_axi_h_burst_size,
  input                                    ctrl0_cmb_en,
  input        [63:0]                      ctrl0_cmb_start_addr,
  input        [63:0]                      ctrl0_cmb_end_addr,
  input                                    ctrl64_cmb_en,
  input        [63:0]                      ctrl64_cmb_start_addr,
  input        [63:0]                      ctrl64_cmb_end_addr,
  input                                    ctrl0_pmr_en,
  input        [63:0]                      ctrl0_pmr_start_addr,
  input        [63:0]                      ctrl0_pmr_end_addr,
  input                                    ctrl64_pmr_en,
  input        [63:0]                      ctrl64_pmr_start_addr,
  input        [63:0]                      ctrl64_pmr_end_addr,
  input        [31:0]                      hlk_base_addr_h,
  input        [31:0]                      hlk_base_addr_l,
  input        [128-1:0]                   csr_ctrlx_en,
  output logic                             drbb_intr,

  input                                    clk,
  input                                    rst_n
);
`define NVMC_DRBB_DEF_STRUCT
`include "nvmc_drbb_def.svh"
`undef NVMC_DRBB_DEF_STRUCT
localparam CTRL_NUM           = 2**`CTRL_NUM_LOG2;
localparam USRAM_DWID         = 108;
localparam USRAM_AWID         = 11;
localparam CHNUM              = 16;
localparam CHN_REQID_MAX      = 20;
localparam ERRSTS_DWID        = 12;
localparam BUF0_SEG_NUM_LOG2  = 1;
localparam BUF0_DATA_DEP_LOG2 = $clog2(4096/(NVMC_DWID/8));
localparam BUF1_SEG_NUM_LOG2  = 1;
localparam BUF1_DATA_DEP_LOG2 = $clog2(4096/(NVMC_DWID/8));
localparam BUF0_SRAM_AWID     = BUF0_SEG_NUM_LOG2+BUF0_DATA_DEP_LOG2+1;
localparam BUF0_SRAM_DWID     = NVMC_DWID;
localparam BUF1_SRAM_AWID     = BUF1_SEG_NUM_LOG2+BUF1_DATA_DEP_LOG2+1;
localparam BUF1_SRAM_DWID     = NVMC_DWID;

logic                              errsts_wr_usram_req;
logic                              errsts_wr_usram_ack;
logic [10:0]                       errsts_wr_usram_addr;
uid_wbsts_s                   errsts_wr_usram_data;

logic [31:0]                       slk_base_addr_h;
logic [31:0]                       slk_base_addr_l;
logic [31:0]                       wbsts_addr_h;
logic [31:0]                       wbsts_addr_l;
logic                              wbsts_addr_upd;
logic [12:0]                       wbsts_buf_size;

logic                              cq_req;
logic [10:0]                       cq_req_uid;
logic [8:0]                        cq_req_len;
logic                              cq_ack;

logic                              cfg_uid_en;
logic [10:0]                       cfg_uid_data;
logic [15:0]                       cfg_uid_nlb;
logic                              cfg_uid_updcq;
logic                              cfg_uidsts_en;
logic [10:0]                       cfg_uidsts_data;
logic [10:0]                       uid_select_core0;
logic [10:0]                       uid_select_core1;
logic [18:0]                       uid_sts_core0;
logic [18:0]                       uid_sts_core1;
logic                              clr_uid_en;
logic [10:0]                       clr_uid;
logic                              wback_rd_usram_req;
logic [10:0]                       wback_rd_usram_addr;
logic                              wback_rd_usram_ack;
logic [USRAM_DWID-1:0]             wback_rd_usram_data;

logic [63:0]                       uid_inuse_grp[31:0];

logic [10:0]                       wbsts_tail;
logic [10:0]                       wbsts_head;
logic [10:0]                       wbsts_err_uid;
logic                              wbsts_err_flush;
logic                              wbsts_err_cnsm;
logic                              wbsts_err_vld;
logic                              wbsts_err_vld_de;
logic                              wbsts_err_more;
logic                              wbsts_err_more_de;
logic [15:0]                       wbsts_buf_maxn;
logic [15:0]                       wbsts_tail_0;
logic [15:0]                       wbsts_tail_1;
logic [15:0]                       wbsts_tail_2;
logic [15:0]                       wbsts_tail_3;
logic [15:0]                       wbsts_tail_4;
logic [15:0]                       wbsts_tail_5;
logic [15:0]                       wbsts_tail_6;
logic [15:0]                       wbsts_tail_7;
logic [15:0]                       wbsts_head_0;
logic [15:0]                       wbsts_head_1;
logic [15:0]                       wbsts_head_2;
logic [15:0]                       wbsts_head_3;
logic [15:0]                       wbsts_head_4;
logic [15:0]                       wbsts_head_5;
logic [15:0]                       wbsts_head_6;
logic [15:0]                       wbsts_head_7;
logic [31:0]                       wbsts_addr_l_0;
logic [31:0]                       wbsts_addr_l_1;
logic [31:0]                       wbsts_addr_l_2;
logic [31:0]                       wbsts_addr_l_3;
logic [31:0]                       wbsts_addr_l_4;
logic [31:0]                       wbsts_addr_l_5;
logic [31:0]                       wbsts_addr_l_6;
logic [31:0]                       wbsts_addr_l_7;
logic [31:0]                       wbsts_addr_h_0;
logic [31:0]                       wbsts_addr_h_1;
logic [31:0]                       wbsts_addr_h_2;
logic [31:0]                       wbsts_addr_h_3;
logic [31:0]                       wbsts_addr_h_4;
logic [31:0]                       wbsts_addr_h_5;
logic [31:0]                       wbsts_addr_h_6;
logic [31:0]                       wbsts_addr_h_7;


logic [63:0]                       rdlk_resp_err_addr;
logic                              rdlk_resp_err_vld;
logic                              rdlk_resp_err_vld_de;
logic                              rdlk_resp_err_more;
logic                              rdlk_resp_err_more_de;
logic                              rdlk_resp_err_cnsm;
logic                              rdlk_resp_err_flush;
logic [3:0]                        rdlk_resp_err_chid;
logic                              be_ccen_err_cnsm;
logic                              be_ccen_err_vld;
logic [2:0]                        be_ccen_err_data;
logic [3:0]                        be_ccen_err_chid;
logic [$clog2(`CHN_REQID_MAX)-1:0] be_ccen_err_reqid;
logic                              pichk_err_cnsm;
logic                              pichk_err_vld;
logic [4:0]                        pichk_err_data;
logic [3:0]                        pichk_err_chid;
logic [$clog2(`CHN_REQID_MAX)-1:0] pichk_err_reqid;
logic [10:0]                       pichk_err_uid;
logic                              pi_job_idle;
logic                              amst_h_err_cnsm;
logic                              amst_h_err_vld;
logic [3:0]                        amst_h_err_chid;
logic [$clog2(`CHN_REQID_MAX)-1:0] amst_h_err_reqid;
logic                              amst_cmb_err_cnsm;
logic                              amst_cmb_err_vld;
logic [3:0]                        amst_cmb_err_chid;
logic [$clog2(`CHN_REQID_MAX)-1:0] amst_cmb_err_reqid;
logic                              b0_sram_err_cnsm;
logic                              b0_sram_err_vld;
logic [3:0]                        b0_sram_err_chid;
logic [$clog2(`CHN_REQID_MAX)-1:0] b0_sram_err_reqid;
logic                              b1_sram_err_cnsm;
logic                              b1_sram_err_vld;
logic [3:0]                        b1_sram_err_chid;
logic [$clog2(`CHN_REQID_MAX)-1:0] b1_sram_err_reqid;
logic                              errsts_clr;
logic [3:0]                        errsts_clr_chid;
logic [$clog2(`CHN_REQID_MAX)-1:0] errsts_clr_reqid;
logic [11:0]                        chn_errsts[15:0][CHN_REQID_MAX-1:0];
logic                              errsts_rpt_cnsm;
logic                              errsts_rpt_vld;
logic [10:0]                       errsts_rpt_uid;
logic [10:0]                       errsts_rpt_data;

logic                              slp;
logic                              sd;
logic                              dslp;
logic                              dslplv;
logic [2:0]                        rtsel;
logic [2:0]                        wtsel;
logic [1:0]                        mtsel;
logic                              dft_scan_en;
logic                              dft_scan_mode;
logic                              dft_mbist_mode;
logic [USRAM_DWID-1:0]             usram_bweb_o;
logic                              usram_csb_o;
logic                              usram_web_o;
logic [10:0]                       usram_addr;
logic [USRAM_DWID-1:0]             usram_wr_data;
logic [USRAM_DWID-1:0]             usram_rd_data;


logic                              buf00_sram_wen;
logic [BUF0_SRAM_AWID-1:0]         buf00_sram_waddr;
logic [BUF0_SRAM_DWID-1:0]         buf00_sram_wdata;
logic                              buf00_sram_ren;
logic [BUF0_SRAM_AWID-1:0]         buf00_sram_raddr;
logic [BUF0_SRAM_DWID-1:0]         buf00_sram_rdata;
logic                              buf01_sram_wen;
logic [BUF0_SRAM_AWID-1:0]         buf01_sram_waddr;
logic [BUF0_SRAM_DWID-1:0]         buf01_sram_wdata;
logic                              buf01_sram_ren;
logic [BUF0_SRAM_AWID-1:0]         buf01_sram_raddr;
logic [BUF0_SRAM_DWID-1:0]         buf01_sram_rdata;
logic                              buf02_sram_wen;
logic [BUF0_SRAM_AWID-1:0]         buf02_sram_waddr;
logic [BUF0_SRAM_DWID-1:0]         buf02_sram_wdata;
logic                              buf02_sram_ren;
logic [BUF0_SRAM_AWID-1:0]         buf02_sram_raddr;
logic [BUF0_SRAM_DWID-1:0]         buf02_sram_rdata;
logic                              buf03_sram_wen;
logic [BUF0_SRAM_AWID-1:0]         buf03_sram_waddr;
logic [BUF0_SRAM_DWID-1:0]         buf03_sram_wdata;
logic                              buf03_sram_ren;
logic [BUF0_SRAM_AWID-1:0]         buf03_sram_raddr;
logic [BUF0_SRAM_DWID-1:0]         buf03_sram_rdata;
logic                              buf1_sram_wen;
logic [BUF1_SRAM_AWID-1:0]         buf1_sram_waddr;
logic [BUF1_SRAM_DWID-1:0]         buf1_sram_wdata;
logic                              buf1_sram_ren;
logic [BUF1_SRAM_AWID-1:0]         buf1_sram_raddr;
logic [BUF1_SRAM_DWID-1:0]         buf1_sram_rdata;
logic                              usram_ecc_en;
logic [1:0]                        usram_ecc_errtp;
logic                              buf00_sram_ecc_en;
logic [1:0]                        buf00_sram_ecc_errtp;
logic                              buf01_sram_ecc_en;
logic [1:0]                        buf01_sram_ecc_errtp;
logic                              buf02_sram_ecc_en;
logic [1:0]                        buf02_sram_ecc_errtp;
logic                              buf03_sram_ecc_en;
logic [1:0]                        buf03_sram_ecc_errtp;
logic                              buf1_sram_ecc_en;
logic [1:0]                        buf1_sram_ecc_errtp;

logic                              buf00_sram_wen_n;
logic                              buf00_sram_ren_n;
logic                              buf01_sram_wen_n;
logic                              buf01_sram_ren_n;
logic                              buf02_sram_wen_n;
logic                              buf02_sram_ren_n;
logic                              buf03_sram_wen_n;
logic                              buf03_sram_ren_n;
logic                              buf1_sram_wen_n;
logic                              buf1_sram_ren_n;

logic [2047:0]                     uid_exec_err_avail;


assign slp                                    = 1'b0;
assign sd                                     = 1'b0;
assign dslp                                   = 1'b0;
assign dslplv                                 = 1'b0;
assign rtsel                                  = 3'b010;
assign wtsel                                  = 3'b001;
assign mtsel                                  = 2'b01;
assign dft_scan_en                            = 1'b0;
assign dft_scan_mode                          = 1'b0;
assign dft_mbist_mode                         = 1'b0;
assign buf00_sram_ecc_en                      = 1'b0;
assign buf01_sram_ecc_en                      = 1'b0;
assign buf02_sram_ecc_en                      = 1'b0;
assign buf03_sram_ecc_en                      = 1'b0;
assign buf1_sram_ecc_en                       = 1'b0;
assign usram_ecc_en                           = 1'b0;
assign amst_cmd_rd_intid[AXIM_CMD_RD_AID-1:8] = {(AXIM_CMD_RD_AID-8){1'b0}};
assign buf00_sram_wen_n                       = ~buf00_sram_wen;
assign buf00_sram_ren_n                       = ~buf00_sram_ren;
assign buf01_sram_wen_n                       = ~buf01_sram_wen;
assign buf01_sram_ren_n                       = ~buf01_sram_ren;
assign buf02_sram_wen_n                       = ~buf02_sram_wen;
assign buf02_sram_ren_n                       = ~buf02_sram_ren;
assign buf03_sram_wen_n                       = ~buf03_sram_wen;
assign buf03_sram_ren_n                       = ~buf03_sram_ren;
assign buf1_sram_wen_n                        = ~buf1_sram_wen;
assign buf1_sram_ren_n                        = ~buf1_sram_ren;


nvmc_drbb_cfg #(
  .USRAM_DWID  (USRAM_DWID ),
  .ERRSTS_DWID (ERRSTS_DWID),
  .AXIS_AWID   (AXIS_AWID  ),
  .AXIS_DWID   (AXIS_DWID  )
  ) u_drbb_cfg (
  .drbb_cfg_addr         (drbb_cfg_addr        ),
  .drbb_cfg_wr_en        (drbb_cfg_wr_en       ),
  .drbb_cfg_rd_en        (drbb_cfg_rd_en       ),
  .drbb_cfg_be           (drbb_cfg_be          ),
  .drbb_cfg_wr_data      (drbb_cfg_wr_data     ),
  .drbb_cfg_rd_data      (drbb_cfg_rd_data     ),
  .cfg_uid_en            (cfg_uid_en           ),
  .cfg_uid_nlb           (cfg_uid_nlb          ),
  .cfg_uid_data          (cfg_uid_data         ),
  .cfg_uid_updcq         (cfg_uid_updcq        ),
  .cfg_uidsts_en         (cfg_uidsts_en        ),
  .cfg_uidsts_data       (cfg_uidsts_data      ),
  .wback_rd_usram_req    (wback_rd_usram_req   ),
  .wback_rd_usram_addr   (wback_rd_usram_addr  ),
  .wback_rd_usram_ack    (wback_rd_usram_ack   ),
  .wback_rd_usram_data   (wback_rd_usram_data  ),
  .errsts_wr_usram_req   (errsts_wr_usram_req  ),
  .errsts_wr_usram_addr  (errsts_wr_usram_addr ),
  .errsts_wr_usram_data  (errsts_wr_usram_data ),
  .errsts_wr_usram_ack   (errsts_wr_usram_ack  ),
  .hwr_fuid_req          (hwr_fuid_req         ),
  .hwr_fuid_ack          (hwr_fuid_ack         ),
  .hwr_fuid_ack_info     (hwr_fuid_ack_info    ),
  .hwr_cfg_uid_en        (hwr_cfg_uid_en       ),
  .hwr_cfg_uid_data      (hwr_cfg_uid_data     ),
  .hwr_cfg_uid_info      (hwr_cfg_uid_info     ),
  .lkbase_addr_h         (slk_base_addr_h      ),
  .lkbase_addr_l         (slk_base_addr_l      ),
  .wbsts_buf_maxn        (wbsts_buf_maxn       ),
  .wbsts_addr_l_0        (wbsts_addr_l_0       ),
  .wbsts_addr_h_0        (wbsts_addr_h_0       ),
  .wbsts_addr_l_1        (wbsts_addr_l_1       ),
  .wbsts_addr_h_1        (wbsts_addr_h_1       ),
  .wbsts_addr_l_2        (wbsts_addr_l_2       ),
  .wbsts_addr_h_2        (wbsts_addr_h_2       ),
  .wbsts_addr_l_3        (wbsts_addr_l_3       ),
  .wbsts_addr_h_3        (wbsts_addr_h_3       ),
  .wbsts_addr_l_4        (wbsts_addr_l_4       ),
  .wbsts_addr_h_4        (wbsts_addr_h_4       ),
  .wbsts_addr_l_5        (wbsts_addr_l_5       ),
  .wbsts_addr_h_5        (wbsts_addr_h_5       ),
  .wbsts_addr_l_6        (wbsts_addr_l_6       ),
  .wbsts_addr_h_6        (wbsts_addr_h_6       ),
  .wbsts_addr_l_7        (wbsts_addr_l_7       ),
  .wbsts_addr_h_7        (wbsts_addr_h_7       ),
  .clr_uid_en            (clr_uid_en           ),
  .clr_uid               (clr_uid              ),
  .uid_select_core0      (uid_select_core0     ),
  .uid_sts_core0         (uid_sts_core0        ),
  .uid_select_core1      (uid_select_core1     ),
  .uid_sts_core1         (uid_sts_core1        ),
  .uid_inuse_grp         (uid_inuse_grp        ),
  .wbsts_err_uid         (wbsts_err_uid        ),
  .wbsts_err_vld         (wbsts_err_vld        ),
  .wbsts_err_vld_de      (wbsts_err_vld_de     ),
  .wbsts_err_more        (wbsts_err_more       ),
  .wbsts_err_more_de     (wbsts_err_more_de    ),
  .wbsts_err_flush       (wbsts_err_flush      ),
  .wbsts_err_cnsm        (wbsts_err_cnsm       ),
  .rdlk_resp_err_addr    (rdlk_resp_err_addr   ),
  .rdlk_resp_err_vld     (rdlk_resp_err_vld    ),
  .rdlk_resp_err_vld_de  (rdlk_resp_err_vld_de ),
  .rdlk_resp_err_more    (rdlk_resp_err_more   ),
  .rdlk_resp_err_more_de (rdlk_resp_err_more_de),
  .rdlk_resp_err_cnsm    (rdlk_resp_err_cnsm   ),
  .rdlk_resp_err_flush   (rdlk_resp_err_flush  ),
  .wbsts_tail_0          (wbsts_tail_0         ),
  .wbsts_tail_1          (wbsts_tail_1         ),
  .wbsts_tail_2          (wbsts_tail_2         ),
  .wbsts_tail_3          (wbsts_tail_3         ),
  .wbsts_tail_4          (wbsts_tail_4         ),
  .wbsts_tail_5          (wbsts_tail_5         ),
  .wbsts_tail_6          (wbsts_tail_6         ),
  .wbsts_tail_7          (wbsts_tail_7         ),
  .wbsts_head_0          (wbsts_head_0         ),
  .wbsts_head_1          (wbsts_head_1         ),
  .wbsts_head_2          (wbsts_head_2         ),
  .wbsts_head_3          (wbsts_head_3         ),
  .wbsts_head_4          (wbsts_head_4         ),
  .wbsts_head_5          (wbsts_head_5         ),
  .wbsts_head_6          (wbsts_head_6         ),
  .wbsts_head_7          (wbsts_head_7         ),
  .drbb_intr             (drbb_intr            ),

  .usram_bweb_o          (usram_bweb_o         ),
  .usram_csb_o           (usram_csb_o          ),
  .usram_web_o           (usram_web_o          ),
  .usram_addr            (usram_addr           ),
  .usram_wr_data         (usram_wr_data        ),
  .usram_rd_data         (usram_rd_data        ),
  .usram_ecc_errtp       (usram_ecc_errtp      ),
  .clk                   (clk                  ),
  .rst_n                 (rst_n                )
);

nvmc_drbb_data_partx #(
  .CTRL_NUM            (CTRL_NUM           ),
  .NFC_INFO_DWID       (NFC_INFO_DWID      ),
  .NFC_DWID            (NFC_DWID           ),
  .NVMC_DWID           (NVMC_DWID          ),
  .CHNUM               (CHNUM              ),
  .CHN_REQID_MAX       (CHN_REQID_MAX      ),
  .AXIM_CMD_RD_AID     (8                  ),
  .AXIM_CMD_RD_AWID    (AXIM_CMD_RD_AWID   ),
  .AXIM_CMD_RD_SIZE    (AXIM_CMD_RD_SIZE   ),
  .AXIM_CMD_RD_DWID    (AXIM_CMD_RD_DWID   ),
  .AXIM_H_WR_AID       (AXIM_H_WR_AID      ),
  .AXIM_H_WR_AWID      (AXIM_H_WR_AWID     ),
  .AXIM_H_WR_SIZE      (AXIM_H_WR_SIZE     ),
  .AXIM_H_WR_USER_DWID (AXIM_H_WR_USER_DWID),
  .DECRY_INFO_DWID     (DECRY_INFO_DWID    ),
  .BUF0_SEG_NUM_LOG2   (BUF0_SEG_NUM_LOG2  ),
  .BUF0_DATA_DEP_LOG2    ($clog2(4096/(NVMC_DWID/8))),
  .BUF1_SEG_NUM_LOG2 (BUF1_SEG_NUM_LOG2),
  .BUF1_DATA_DEP_LOG2    ($clog2(4096/(NVMC_DWID/8)))
  ) u_drbb_data_partx (
  .drbb_be0_req          (drbb_be0_req           ),
  .drbb_be0_req_info     (drbb_be0_req_info      ),
  .drbb_be0_ack          (drbb_be0_ack           ),
  .drbb_be0_din          (drbb_be0_din           ),
  .drbb_be0_din_chid     (drbb_be0_din_chid      ),
  .drbb_be0_din_nlb      (drbb_be0_din_nlb       ),
  .drbb_be0_ecc_sts      (drbb_be0_ecc_sts       ),
  .drbb_be0_din_vld      (drbb_be0_din_vld       ),
  .drbb_be0_din_rdy      (drbb_be0_din_rdy       ),
  .drbb_be0_din_fst      (drbb_be0_din_fst       ),
  .drbb_be0_din_lst      (drbb_be0_din_lst       ),
  .drbb_be1_req          (drbb_be1_req           ),
  .drbb_be1_req_info     (drbb_be1_req_info      ),
  .drbb_be1_ack          (drbb_be1_ack           ),
  .drbb_be1_din          (drbb_be1_din           ),
  .drbb_be1_din_chid     (drbb_be1_din_chid      ),
  .drbb_be1_din_nlb      (drbb_be1_din_nlb       ),
  .drbb_be1_ecc_sts      (drbb_be1_ecc_sts       ),
  .drbb_be1_din_vld      (drbb_be1_din_vld       ),
  .drbb_be1_din_rdy      (drbb_be1_din_rdy       ),
  .drbb_be1_din_fst      (drbb_be1_din_fst       ),
  .drbb_be1_din_lst      (drbb_be1_din_lst       ),
  .drbb_be2_req          (drbb_be2_req           ),
  .drbb_be2_req_info     (drbb_be2_req_info      ),
  .drbb_be2_ack          (drbb_be2_ack           ),
  .drbb_be2_din          (drbb_be2_din           ),
  .drbb_be2_din_chid     (drbb_be2_din_chid      ),
  .drbb_be2_din_nlb      (drbb_be2_din_nlb       ),
  .drbb_be2_ecc_sts      (drbb_be2_ecc_sts       ),
  .drbb_be2_din_vld      (drbb_be2_din_vld       ),
  .drbb_be2_din_rdy      (drbb_be2_din_rdy       ),
  .drbb_be2_din_fst      (drbb_be2_din_fst       ),
  .drbb_be2_din_lst      (drbb_be2_din_lst       ),
  .drbb_be3_req          (drbb_be3_req           ),
  .drbb_be3_req_info     (drbb_be3_req_info      ),
  .drbb_be3_ack          (drbb_be3_ack           ),
  .drbb_be3_din          (drbb_be3_din           ),
  .drbb_be3_din_chid     (drbb_be3_din_chid      ),
  .drbb_be3_din_nlb      (drbb_be3_din_nlb       ),
  .drbb_be3_ecc_sts      (drbb_be3_ecc_sts       ),
  .drbb_be3_din_vld      (drbb_be3_din_vld       ),
  .drbb_be3_din_rdy      (drbb_be3_din_rdy       ),
  .drbb_be3_din_fst      (drbb_be3_din_fst       ),
  .drbb_be3_din_lst      (drbb_be3_din_lst       ),
  .slk_base_addr_h       (slk_base_addr_h        ),
  .slk_base_addr_l       (slk_base_addr_l        ),
  .hlk_base_addr_h       (hlk_base_addr_h        ),
  .hlk_base_addr_l       (hlk_base_addr_l        ),
  .cfg_max_burst_size    (csr_axi_h_burst_size   ),
  .ctrl0_cmb_en          (ctrl0_cmb_en           ),
  .ctrl0_cmb_start_addr  (ctrl0_cmb_start_addr   ),
  .ctrl0_cmb_end_addr    (ctrl0_cmb_end_addr     ),
  .ctrl64_cmb_en         (ctrl64_cmb_en          ),
  .ctrl64_cmb_start_addr (ctrl64_cmb_start_addr  ),
  .ctrl64_cmb_end_addr   (ctrl64_cmb_end_addr    ),
  .ctrl0_pmr_en          (ctrl0_pmr_en           ),
  .ctrl0_pmr_start_addr  (ctrl0_pmr_start_addr   ),
  .ctrl0_pmr_end_addr    (ctrl0_pmr_end_addr     ),
  .ctrl64_pmr_en         (ctrl64_pmr_en          ),
  .ctrl64_pmr_start_addr (ctrl64_pmr_start_addr  ),
  .ctrl64_pmr_end_addr   (ctrl64_pmr_end_addr    ),
  .csr_ctrlx_en          (csr_ctrlx_en           ),
  .amst_cmd_rd_req       (amst_cmd_rd_req        ),
  .amst_cmd_rd_ack       (amst_cmd_rd_ack        ),
  .amst_cmd_rd_intid     (amst_cmd_rd_intid[7:0] ),
  .amst_cmd_rd_addr      (amst_cmd_rd_addr       ),
  .amst_cmd_rd_size      (amst_cmd_rd_size       ),
  .amst_cmd_rd_data      (amst_cmd_rd_data       ),
  .amst_cmd_rd_valid     (amst_cmd_rd_valid      ),
  .amst_cmd_rd_resp      (amst_cmd_rd_resp       ),
  .amst_cmd_rd_retnid    (amst_cmd_rd_retnid[7:0]),
  .amst_cmd_rd_eop       (amst_cmd_rd_eop        ),
  .amst_h_wr_req         (amst_h_wr_req          ),
  .amst_h_wr_ack         (amst_h_wr_ack          ),
  .amst_h_wr_intid       (amst_h_wr_intid        ),
  .amst_h_wr_addr        (amst_h_wr_addr         ),
  .amst_h_wr_user        (amst_h_wr_user         ),
  .amst_h_wr_size        (amst_h_wr_size         ),
  .amst_h_wr_data        (amst_h_wr_data         ),
  .amst_h_wr_bresp       (amst_h_wr_bresp        ),
  .amst_h_wr_bretnid     (amst_h_wr_bretnid      ),
  .amst_h_wr_bvalid      (amst_h_wr_bvalid       ),
  .amst_h_wr_bready      (amst_h_wr_bready       ),
  .decry_arb_req         (decry_arb_req          ),
  .decry_arb_ack         (decry_arb_ack          ),
  .decry_req             (decry_req              ),
  .decry_ack             (decry_ack              ),
  .decry_req_info        (decry_req_info         ),
  .decry_din             (decry_din              ),
  .decry_din_vld         (decry_din_vld          ),
  .decry_din_rdy         (decry_din_rdy          ),
  .decry_dout            (decry_dout             ),
  .decry_dout_vld        (decry_dout_vld         ),
  .decry_dout_rdy        (decry_dout_rdy         ),
  .decry_xts_tw_data     (decry_xts_tw_data      ),
  .decry_xts_tw_mem_id   (decry_xts_tw_mem_id    ),
  .decry_xts_tw_algo     (decry_xts_tw_algo      ),
  .decry_xts_tw_key_id   (decry_xts_tw_key_id    ),
  .decry_xts_tw_push     (decry_xts_tw_push      ),
  .pi_req                (pi_req                 ),
  .pi_ack                (pi_ack                 ),
  .pi_req_info           (pi_req_info            ),
  .pi_din                (pi_din                 ),
  .pi_din_vld            (pi_din_vld             ),
  .pi_din_rdy            (pi_din_rdy             ),
  .pi_dout               (pi_dout                ),
  .pi_dout_vld           (pi_dout_vld            ),
  .pi_dout_rdy           (pi_dout_rdy            ),
  .pichk_sts_data        (pichk_sts_data         ),
  .pichk_sts_vld         (pichk_sts_vld          ),
  .pichk_sts_rdy         (pichk_sts_rdy          ),
  .cq_req                (cq_req                 ),
  .cq_req_uid            (cq_req_uid             ),
  .cq_req_len            (cq_req_len             ),
  .cq_ack                (cq_ack                 ),
  .rdlk_resp_err_addr    (rdlk_resp_err_addr     ),
  .rdlk_resp_err_vld     (rdlk_resp_err_vld      ),
  .rdlk_resp_err_vld_de  (rdlk_resp_err_vld_de   ),
  .rdlk_resp_err_more    (rdlk_resp_err_more     ),
  .rdlk_resp_err_more_de (rdlk_resp_err_more_de  ),
  .rdlk_resp_err_cnsm    (rdlk_resp_err_cnsm     ),
  .rdlk_resp_err_flush   (rdlk_resp_err_flush    ),
  .be_ccen_err_cnsm      (be_ccen_err_cnsm       ),
  .be_ccen_err_vld       (be_ccen_err_vld        ),
  .be_ccen_err_data      (be_ccen_err_data       ),
  .be_ccen_err_chid      (be_ccen_err_chid       ),
  .be_ccen_err_reqid     (be_ccen_err_reqid      ),
  .pichk_err_cnsm        (pichk_err_cnsm         ),
  .pichk_err_vld         (pichk_err_vld          ),
  .pichk_err_data        (pichk_err_data         ),
  .pichk_err_chid        (pichk_err_chid         ),
  .pichk_err_reqid       (pichk_err_reqid        ),
  .pichk_err_uid         (pichk_err_uid          ),
  .pi_job_idle           (pi_job_idle            ),
  .b0_sram_err_cnsm      (b0_sram_err_cnsm       ),
  .b0_sram_err_vld       (b0_sram_err_vld        ),
  .b0_sram_err_chid      (b0_sram_err_chid       ),
  .b0_sram_err_reqid     (b0_sram_err_reqid      ),
  .b1_sram_err_cnsm      (b1_sram_err_cnsm       ),
  .b1_sram_err_vld       (b1_sram_err_vld        ),
  .b1_sram_err_chid      (b1_sram_err_chid       ),
  .b1_sram_err_reqid     (b1_sram_err_reqid      ),
  .amst_h_err_cnsm       (amst_h_err_cnsm        ),
  .amst_h_err_vld        (amst_h_err_vld         ),
  .amst_h_err_chid       (amst_h_err_chid        ),
  .amst_h_err_reqid      (amst_h_err_reqid       ),
  .amst_cmb_err_cnsm     (amst_cmb_err_cnsm      ),
  .amst_cmb_err_vld      (amst_cmb_err_vld       ),
  .amst_cmb_err_chid     (amst_cmb_err_chid      ),
  .amst_cmb_err_reqid    (amst_cmb_err_reqid     ),
  .errsts_clr            (errsts_clr             ),
  .errsts_clr_chid       (errsts_clr_chid        ),
  .errsts_clr_reqid      (errsts_clr_reqid       ),
  .errsts_rpt_vld        (errsts_rpt_vld         ),
  .errsts_rpt_cnsm       (errsts_rpt_cnsm        ),
  .errsts_rpt_uid        (errsts_rpt_uid         ),
  .errsts_rpt_data       (errsts_rpt_data        ),
  .buf00_sram_waddr      (buf00_sram_waddr       ),
  .buf00_sram_wen        (buf00_sram_wen         ),
  .buf00_sram_wdata      (buf00_sram_wdata       ),
  .buf00_sram_raddr      (buf00_sram_raddr       ),
  .buf00_sram_ren        (buf00_sram_ren         ),
  .buf00_sram_rdata      (buf00_sram_rdata       ),
  .buf00_sram_ecc_errtp  (buf00_sram_ecc_errtp   ),
  .buf01_sram_waddr      (buf01_sram_waddr       ),
  .buf01_sram_wen        (buf01_sram_wen         ),
  .buf01_sram_wdata      (buf01_sram_wdata       ),
  .buf01_sram_raddr      (buf01_sram_raddr       ),
  .buf01_sram_ren        (buf01_sram_ren         ),
  .buf01_sram_rdata      (buf01_sram_rdata       ),
  .buf01_sram_ecc_errtp  (buf01_sram_ecc_errtp   ),
  .buf02_sram_waddr      (buf02_sram_waddr       ),
  .buf02_sram_wen        (buf02_sram_wen         ),
  .buf02_sram_wdata      (buf02_sram_wdata       ),
  .buf02_sram_raddr      (buf02_sram_raddr       ),
  .buf02_sram_ren        (buf02_sram_ren         ),
  .buf02_sram_rdata      (buf02_sram_rdata       ),
  .buf02_sram_ecc_errtp  (buf02_sram_ecc_errtp   ),
  .buf03_sram_waddr      (buf03_sram_waddr       ),
  .buf03_sram_wen        (buf03_sram_wen         ),
  .buf03_sram_wdata      (buf03_sram_wdata       ),
  .buf03_sram_raddr      (buf03_sram_raddr       ),
  .buf03_sram_ren        (buf03_sram_ren         ),
  .buf03_sram_rdata      (buf03_sram_rdata       ),
  .buf03_sram_ecc_errtp  (buf03_sram_ecc_errtp   ),
  .buf1_sram_waddr       (buf1_sram_waddr        ),
  .buf1_sram_wen         (buf1_sram_wen          ),
  .buf1_sram_wdata       (buf1_sram_wdata        ),
  .buf1_sram_raddr       (buf1_sram_raddr        ),
  .buf1_sram_ren         (buf1_sram_ren          ),
  .buf1_sram_rdata       (buf1_sram_rdata        ),
  .buf1_sram_ecc_errtp   (buf1_sram_ecc_errtp    ),
  .uid_exec_err_avail    (uid_exec_err_avail     ),
  .chn_errsts            (chn_errsts             ),
  .clk                   (clk                    ),
  .rst_n                 (rst_n                  )
);


nvmc_drbb_cq_generator #(
  .USRAM_DWID            (USRAM_DWID           ),
  .AXIM_CMD_WR_AID       (AXIM_CMD_WR_AID      ),
  .AXIM_CMD_WR_AWID      (AXIM_CMD_WR_AWID     ),
  .AXIM_CMD_WR_USER_DWID (AXIM_CMD_WR_USER_DWID),
  .AXIM_CMD_WR_SIZE      (AXIM_CMD_WR_SIZE     ),
  .AXIM_CMD_WR_DWID      (AXIM_CMD_WR_DWID     )
  ) u_drbb_cq_generator (
  .cq_req              (cq_req             ),
  .cq_req_uid          (cq_req_uid         ),
  .cq_req_len          (cq_req_len         ),
  .cq_ack              (cq_ack             ),
  .drbb_cq_full        (drbb_cq_full       ),
  .drbb_cq_push        (drbb_cq_push       ),
  .drbb_cq_push_data   (drbb_cq_push_data  ),
  .drbb_cq_rls_vld     (drbb_cq_rls_vld    ),
  .drbb_cq_rls_info    (drbb_cq_rls_info   ),
  .drbb_cq_rls_rdy     (drbb_cq_rls_rdy    ),
  .cfg_uid_en          (cfg_uid_en         ),
  .cfg_uid_nlb         (cfg_uid_nlb        ),
  .cfg_uid_data        (cfg_uid_data       ),
  .cfg_uid_updcq       (cfg_uid_updcq      ),
  .cfg_uidsts_en       (cfg_uidsts_en      ),
  .cfg_uidsts_data     (cfg_uidsts_data    ),
  .uid_select_core0    (uid_select_core0   ),
  .uid_sts_core0       (uid_sts_core0      ),
  .uid_select_core1    (uid_select_core1   ),
  .uid_sts_core1       (uid_sts_core1      ),
  .clr_uid_en          (clr_uid_en         ),
  .clr_uid             (clr_uid            ),
  .wback_rd_usram_req  (wback_rd_usram_req ),
  .wback_rd_usram_addr (wback_rd_usram_addr),
  .wback_rd_usram_ack  (wback_rd_usram_ack ),
  .wback_rd_usram_data (wback_rd_usram_data),
  .uid_inuse_grp       (uid_inuse_grp      ),
  .amst_cmd_wr_req     (amst_cmd_wr_req    ),
  .amst_cmd_wr_ack     (amst_cmd_wr_ack    ),
  .amst_cmd_wr_intid   (amst_cmd_wr_intid  ),
  .amst_cmd_wr_addr    (amst_cmd_wr_addr   ),
  .amst_cmd_wr_user    (amst_cmd_wr_user   ),
  .amst_cmd_wr_size    (amst_cmd_wr_size   ),
  .amst_cmd_wr_data    (amst_cmd_wr_data   ),
  .amst_cmd_wr_bretnid (amst_cmd_wr_bretnid),
  .amst_cmd_wr_bresp   (amst_cmd_wr_bresp  ),
  .amst_cmd_wr_bvalid  (amst_cmd_wr_bvalid ),
  .amst_cmd_wr_bready  (amst_cmd_wr_bready ),
  .wbsts_err_uid       (wbsts_err_uid      ),
  .wbsts_err_flush     (wbsts_err_flush    ),
  .wbsts_err_cnsm      (wbsts_err_cnsm     ),
  .wbsts_err_vld       (wbsts_err_vld      ),
  .wbsts_err_vld_de    (wbsts_err_vld_de   ),
  .wbsts_err_more      (wbsts_err_more     ),
  .wbsts_err_more_de   (wbsts_err_more_de  ),
  .wbsts_buf_maxn      (wbsts_buf_maxn     ),
  .wbsts_tail_0        (wbsts_tail_0       ),
  .wbsts_tail_1        (wbsts_tail_1       ),
  .wbsts_tail_2        (wbsts_tail_2       ),
  .wbsts_tail_3        (wbsts_tail_3       ),
  .wbsts_tail_4        (wbsts_tail_4       ),
  .wbsts_tail_5        (wbsts_tail_5       ),
  .wbsts_tail_6        (wbsts_tail_6       ),
  .wbsts_tail_7        (wbsts_tail_7       ),
  .wbsts_head_0        (wbsts_head_0       ),
  .wbsts_head_1        (wbsts_head_1       ),
  .wbsts_head_2        (wbsts_head_2       ),
  .wbsts_head_3        (wbsts_head_3       ),
  .wbsts_head_4        (wbsts_head_4       ),
  .wbsts_head_5        (wbsts_head_5       ),
  .wbsts_head_6        (wbsts_head_6       ),
  .wbsts_head_7        (wbsts_head_7       ),
  .wbsts_addr_l_0      (wbsts_addr_l_0     ),
  .wbsts_addr_l_1      (wbsts_addr_l_1     ),
  .wbsts_addr_l_2      (wbsts_addr_l_2     ),
  .wbsts_addr_l_3      (wbsts_addr_l_3     ),
  .wbsts_addr_l_4      (wbsts_addr_l_4     ),
  .wbsts_addr_l_5      (wbsts_addr_l_5     ),
  .wbsts_addr_l_6      (wbsts_addr_l_6     ),
  .wbsts_addr_l_7      (wbsts_addr_l_7     ),
  .wbsts_addr_h_0      (wbsts_addr_h_0     ),
  .wbsts_addr_h_1      (wbsts_addr_h_1     ),
  .wbsts_addr_h_2      (wbsts_addr_h_2     ),
  .wbsts_addr_h_3      (wbsts_addr_h_3     ),
  .wbsts_addr_h_4      (wbsts_addr_h_4     ),
  .wbsts_addr_h_5      (wbsts_addr_h_5     ),
  .wbsts_addr_h_6      (wbsts_addr_h_6     ),
  .wbsts_addr_h_7      (wbsts_addr_h_7     ),
  .errsts_rpt_uid      (errsts_rpt_uid     ),
  .errsts_rpt_vld      (errsts_rpt_vld     ),
  .clk                 (clk                ),
  .rst_n               (rst_n              )
);

nvmc_drbb_errsts_col #(
  .ERRSTS_DWID (ERRSTS_DWID)
  ) u_drbb_errsts_col (
  .errsts_rpt_cnsm      (errsts_rpt_cnsm     ),
  .errsts_rpt_vld       (errsts_rpt_vld      ),
  .errsts_rpt_data      (errsts_rpt_data     ),
  .errsts_rpt_uid       (errsts_rpt_uid      ),
  .uid_exec_err_avail   (uid_exec_err_avail  ),
  .errsts_wr_usram_req  (errsts_wr_usram_req ),
  .errsts_wr_usram_addr (errsts_wr_usram_addr),
  .errsts_wr_usram_data (errsts_wr_usram_data),
  .errsts_wr_usram_ack  (errsts_wr_usram_ack ),
  .cfg_uid_en           (cfg_uid_en          ),
  .cfg_uid_data         (cfg_uid_data        ),
  .clk                  (clk                 ),
  .rst_n                (rst_n               )
);

nvmc_drbb_elog #(
  .CHN_REQID_MAX (CHN_REQID_MAX)
  ) u_drbb_elog (
  .be_ccen_err_cnsm   (be_ccen_err_cnsm  ),
  .be_ccen_err_vld    (be_ccen_err_vld   ),
  .be_ccen_err_data   (be_ccen_err_data  ),
  .be_ccen_err_chid   (be_ccen_err_chid  ),
  .be_ccen_err_reqid  (be_ccen_err_reqid ),
  .pichk_err_cnsm     (pichk_err_cnsm    ),
  .pichk_err_vld      (pichk_err_vld     ),
  .pichk_err_data     (pichk_err_data    ),
  .pichk_err_chid     (pichk_err_chid    ),
  .pichk_err_reqid    (pichk_err_reqid   ),
  .amst_h_err_cnsm    (amst_h_err_cnsm   ),
  .amst_h_err_vld     (amst_h_err_vld    ),
  .amst_h_err_chid    (amst_h_err_chid   ),
  .amst_h_err_reqid   (amst_h_err_reqid  ),
  .amst_cmb_err_cnsm  (amst_cmb_err_cnsm ),
  .amst_cmb_err_vld   (amst_cmb_err_vld  ),
  .amst_cmb_err_chid  (amst_cmb_err_chid ),
  .amst_cmb_err_reqid (amst_cmb_err_reqid),
  .b0_sram_err_cnsm   (b0_sram_err_cnsm  ),
  .b0_sram_err_vld    (b0_sram_err_vld   ),
  .b0_sram_err_chid   (b0_sram_err_chid  ),
  .b0_sram_err_reqid  (b0_sram_err_reqid ),
  .b1_sram_err_cnsm   (b1_sram_err_cnsm  ),
  .b1_sram_err_vld    (b1_sram_err_vld   ),
  .b1_sram_err_chid   (b1_sram_err_chid  ),
  .b1_sram_err_reqid  (b1_sram_err_reqid ),
  .errsts_clr         (errsts_clr        ),
  .errsts_clr_chid    (errsts_clr_chid   ),
  .errsts_clr_reqid   (errsts_clr_reqid  ),
  .chn_errsts         (chn_errsts        ),
  .clk                (clk               ),
  .rst_n              (rst_n             )
);

nvmc_drbb_mem #(
  .USRAM_DWID     (USRAM_DWID    ),
  .BUF0_SRAM_AWID (BUF0_SRAM_AWID),
  .BUF0_SRAM_DWID (BUF0_SRAM_DWID),
  .BUF1_SRAM_AWID (BUF1_SRAM_AWID),
  .BUF1_SRAM_DWID (BUF1_SRAM_DWID)
  ) u_drbb_mem (
  .slp                  (slp                 ),
  .sd                   (sd                  ),
  .dslp                 (dslp                ),
  .dslplv               (dslplv              ),
  .rtsel                (rtsel               ),
  .wtsel                (wtsel               ),
  .mtsel                (mtsel               ),
  .dft_scan_en          (dft_scan_en         ),
  .dft_scan_mode        (dft_scan_mode       ),
  .dft_mbist_mode       (dft_mbist_mode      ),
  .usram_bweb_o         (usram_bweb_o        ),
  .usram_csb_o          (usram_csb_o         ),
  .usram_web_o          (usram_web_o         ),
  .usram_addr           (usram_addr          ),
  .usram_wr_data        (usram_wr_data       ),
  .usram_rd_data        (usram_rd_data       ),
  .buf00_sram_wen       (buf00_sram_wen_n    ),
  .buf00_sram_waddr     (buf00_sram_waddr    ),
  .buf00_sram_wdata     (buf00_sram_wdata    ),
  .buf00_sram_ren       (buf00_sram_ren_n    ),
  .buf00_sram_raddr     (buf00_sram_raddr    ),
  .buf00_sram_rdata     (buf00_sram_rdata    ),
  .buf01_sram_wen       (buf01_sram_wen_n    ),
  .buf01_sram_waddr     (buf01_sram_waddr    ),
  .buf01_sram_wdata     (buf01_sram_wdata    ),
  .buf01_sram_ren       (buf01_sram_ren_n    ),
  .buf01_sram_raddr     (buf01_sram_raddr    ),
  .buf01_sram_rdata     (buf01_sram_rdata    ),
  .buf02_sram_wen       (buf02_sram_wen_n    ),
  .buf02_sram_waddr     (buf02_sram_waddr    ),
  .buf02_sram_wdata     (buf02_sram_wdata    ),
  .buf02_sram_ren       (buf02_sram_ren_n    ),
  .buf02_sram_raddr     (buf02_sram_raddr    ),
  .buf02_sram_rdata     (buf02_sram_rdata    ),
  .buf03_sram_wen       (buf03_sram_wen_n    ),
  .buf03_sram_waddr     (buf03_sram_waddr    ),
  .buf03_sram_wdata     (buf03_sram_wdata    ),
  .buf03_sram_ren       (buf03_sram_ren_n    ),
  .buf03_sram_raddr     (buf03_sram_raddr    ),
  .buf03_sram_rdata     (buf03_sram_rdata    ),
  .buf1_sram_wen        (buf1_sram_wen_n     ),
  .buf1_sram_waddr      (buf1_sram_waddr     ),
  .buf1_sram_wdata      (buf1_sram_wdata     ),
  .buf1_sram_ren        (buf1_sram_ren_n     ),
  .buf1_sram_raddr      (buf1_sram_raddr     ),
  .buf1_sram_rdata      (buf1_sram_rdata     ),
  .usram_ecc_en         (usram_ecc_en        ),
  .usram_ecc_errtp      (usram_ecc_errtp     ),
  .buf00_sram_ecc_en    (buf00_sram_ecc_en   ),
  .buf00_sram_ecc_errtp (buf00_sram_ecc_errtp),
  .buf01_sram_ecc_en    (buf01_sram_ecc_en   ),
  .buf01_sram_ecc_errtp (buf01_sram_ecc_errtp),
  .buf02_sram_ecc_en    (buf02_sram_ecc_en   ),
  .buf02_sram_ecc_errtp (buf02_sram_ecc_errtp),
  .buf03_sram_ecc_en    (buf03_sram_ecc_en   ),
  .buf03_sram_ecc_errtp (buf03_sram_ecc_errtp),
  .buf1_sram_ecc_en     (buf1_sram_ecc_en    ),
  .buf1_sram_ecc_errtp  (buf1_sram_ecc_errtp ),
  .clk                  (clk                 ),
  .rst_n                (rst_n               )
);

endmodule
