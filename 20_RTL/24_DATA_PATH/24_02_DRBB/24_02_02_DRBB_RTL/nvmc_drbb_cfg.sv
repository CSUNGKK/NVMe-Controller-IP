`include "nvmc_drbb_def.svh"
module nvmc_drbb_cfg #
(
  parameter USRAM_DWID  = 108,
  parameter ERRSTS_DWID = 9,
  parameter AXIS_AWID   = 20,
  parameter AXIS_DWID   = 128
)(
  input        [AXIS_AWID-1:0]   drbb_cfg_addr,
  input                          drbb_cfg_wr_en,
  input                          drbb_cfg_rd_en,
  input        [AXIS_DWID/8-1:0] drbb_cfg_be,
  input        [AXIS_DWID-1:0]   drbb_cfg_wr_data,
  output logic [AXIS_DWID-1:0]   drbb_cfg_rd_data,

  output logic                   cfg_uid_en,
  output logic [15:0]            cfg_uid_nlb,
  output logic [10:0]            cfg_uid_data,
  output logic                   cfg_uid_updcq,

  output logic                   cfg_uidsts_en,
  output logic [10:0]            cfg_uidsts_data,

  input                          wback_rd_usram_req,
  input        [10:0]            wback_rd_usram_addr,
  output logic                   wback_rd_usram_ack,
  output logic [USRAM_DWID-1:0]  wback_rd_usram_data,

  input                          errsts_wr_usram_req,
  input        [10:0]            errsts_wr_usram_addr,
  input        [ERRSTS_DWID-1:0] errsts_wr_usram_data,
  output logic                   errsts_wr_usram_ack,

  input                          hwr_fuid_req,
  output logic                   hwr_fuid_ack,
  output logic [10:0]            hwr_fuid_ack_info,
  input                          hwr_cfg_uid_en,
  input        [10:0]            hwr_cfg_uid_data,
  input        [95:0]            hwr_cfg_uid_info,

  output logic [31:0]            lkbase_addr_h,
  output logic [31:0]            lkbase_addr_l,
  output logic [15:0]            wbsts_buf_maxn,
  output logic [31:0]            wbsts_addr_l_0,
  output logic [31:0]            wbsts_addr_h_0,
  output logic [31:0]            wbsts_addr_l_1,
  output logic [31:0]            wbsts_addr_h_1,
  output logic [31:0]            wbsts_addr_l_2,
  output logic [31:0]            wbsts_addr_h_2,
  output logic [31:0]            wbsts_addr_l_3,
  output logic [31:0]            wbsts_addr_h_3,
  output logic [31:0]            wbsts_addr_l_4,
  output logic [31:0]            wbsts_addr_h_4,
  output logic [31:0]            wbsts_addr_l_5,
  output logic [31:0]            wbsts_addr_h_5,
  output logic [31:0]            wbsts_addr_l_6,
  output logic [31:0]            wbsts_addr_h_6,
  output logic [31:0]            wbsts_addr_l_7,
  output logic [31:0]            wbsts_addr_h_7,

  output                         clr_uid_en,
  output logic [10:0]            clr_uid,

  output logic [10:0]            uid_select_core0,
  input        [18:0]            uid_sts_core0,
  output logic [10:0]            uid_select_core1,
  input        [18:0]            uid_sts_core1,

  input        [63:0]            uid_inuse_grp[31:0],

  input        [10:0]            wbsts_err_uid,
  input                          wbsts_err_vld,
  input                          wbsts_err_vld_de,
  input                          wbsts_err_more,
  input                          wbsts_err_more_de,
  output logic                   wbsts_err_flush,
  output logic                   wbsts_err_cnsm,

  input        [63:0]            rdlk_resp_err_addr,
  input                          rdlk_resp_err_vld,
  input                          rdlk_resp_err_vld_de,
  input                          rdlk_resp_err_more,
  input                          rdlk_resp_err_more_de,
  output logic                   rdlk_resp_err_cnsm,
  output logic                   rdlk_resp_err_flush,

  input        [15:0]            wbsts_tail_0,
  input        [15:0]            wbsts_tail_1,
  input        [15:0]            wbsts_tail_2,
  input        [15:0]            wbsts_tail_3,
  input        [15:0]            wbsts_tail_4,
  input        [15:0]            wbsts_tail_5,
  input        [15:0]            wbsts_tail_6,
  input        [15:0]            wbsts_tail_7,
  output logic [15:0]            wbsts_head_0,
  output logic [15:0]            wbsts_head_1,
  output logic [15:0]            wbsts_head_2,
  output logic [15:0]            wbsts_head_3,
  output logic [15:0]            wbsts_head_4,
  output logic [15:0]            wbsts_head_5,
  output logic [15:0]            wbsts_head_6,
  output logic [15:0]            wbsts_head_7,

  output logic                   drbb_intr,


  output logic [USRAM_DWID-1:0]  usram_bweb_o,
  output logic                   usram_csb_o,
  output logic                   usram_web_o,
  output logic [10:0]            usram_addr,
  output logic [USRAM_DWID-1:0]  usram_wr_data,
  input        [USRAM_DWID-1:0]  usram_rd_data,
  input        [1:0]             usram_ecc_errtp,


  input                          clk,
  input                          rst_n
);

`define NVMC_DRBB_DEF_STRUCT
`include "nvmc_drbb_def.svh"
`undef NVMC_DRBB_DEF_STRUCT
localparam USRAM_CFG_DWID    = 96;
localparam USRAM_ERRSTS_DWID = ERRSTS_DWID;

logic [AXIS_AWID-1:0]         cfg_addr;
logic [31:0]                  drbb_reg_addr;
logic                         drbb_reg_wen;
logic                         drbb_reg_ren;
logic [AXIS_DWID/8-1:0]       drbb_reg_be;
logic [AXIS_DWID-1:0]         drbb_reg_wdata;
logic [AXIS_DWID-1:0]         drbb_reg_rdata;

uid_cfg_info_s                      usram_cfg_data;
logic                         usram_hit;
logic                         usram_wr_cfg_en;
logic                         usram_rd_cfg_en;
logic                         usram_wback_rd_en;
logic                         usram_wr_en;
logic                         usram_rd_en;
logic [USRAM_DWID-1:0]        usram_bweb;
logic [AXIS_DWID-1:0]         drbb_cfg_rdata;
logic                         usram_rd_en_d;
logic                         usram_rd_cfg_en_d;
genvar                              bten_i;

logic                         wback_rd_usram_vld;
logic                         wback_rd_usram_vld_next;
logic                         usram_wr_errsts_en;
logic                         errsts_wr_usram_vld_next;
logic                         errsts_wr_usram_vld;
logic [USRAM_ERRSTS_DWID-1:0] usram_bweb_errsts;
logic [USRAM_ERRSTS_DWID-1:0] usram_bweb_cfg_h;
logic [USRAM_CFG_DWID-1:0]    usram_bweb_cfg;

logic                         usram_hwr_req;
logic [10:0]                  usram_hwr_addr;
logic [USRAM_CFG_DWID-1:0]    usram_hwr_data;
logic                         usram_hwr_ack;

logic [USRAM_ERRSTS_DWID-1:0] usram_bweb_hwr_h;
logic                         usram_hwr_en;
logic                         usram_hwr_vld;
logic                         usram_hwr_vld_next;
logic [USRAM_CFG_DWID-1:0]    usram_bweb_hwr;

logic                         sw_cfg_uid_en;
logic                         sw_cfg_uid_updcq;
logic [15:0]                  sw_cfg_uid_nlb;
logic [10:0]                  sw_cfg_uid_data;

logic [10:0]                  csr_fuid;
logic                         csr_fuid_vld;
logic                         csr_fuid_auto_srch;
logic                         csr_fuid_need;
logic                         csr_fuid_rd_en;
logic                         uid_hwmgr_en;
logic                         hwmgr_cfg_uid_en;
logic                         hwmgr_cfg_uid_updcq;
logic [15:0]                  hwmgr_cfg_uid_nlb;
logic [10:0]                  hwmgr_cfg_uid_data;
logic                         hwmgr_cfg_uidsts_en;
logic [10:0]                  hwmgr_cfg_uidsts_data;

logic                         sw_cfg_uidsts_en;
logic [10:0]                  sw_cfg_uidsts_data;
logic                         hwmgr_cfg_uidsts_hold;
logic [10:0]                  hwmgr_cfg_uidsts_data_d;
logic                         hwmgr_cfg_uid_hold;
logic                         hwmgr_cfg_uid_updcq_d;
logic [15:0]                  hwmgr_cfg_uid_nlb_d;
logic [10:0]                  hwmgr_cfg_uid_data_d;


assign cfg_addr  = {drbb_cfg_addr[AXIS_AWID-1:2], 2'b00};
assign drbb_intr = rdlk_resp_err_vld||wbsts_err_vld;
assign drbb_cfg_rd_data          = usram_rd_cfg_en_d? {{(AXIS_DWID-USRAM_CFG_DWID){1'b0}}, usram_rd_data[USRAM_CFG_DWID-1:0]}:
                                                     drbb_reg_rdata;
assign drbb_reg_addr  = {{(32-AXIS_AWID){1'b0}},cfg_addr}-`REG_BASE_ADDR;
assign drbb_reg_wen   = drbb_cfg_wr_en &&(|cfg_addr[AXIS_AWID-1:15]);
assign drbb_reg_ren   = drbb_cfg_rd_en &&(|cfg_addr[AXIS_AWID-1:15]);
assign drbb_reg_be    = drbb_cfg_be;
assign drbb_reg_wdata = drbb_cfg_wr_data;


assign usram_hit       = (cfg_addr[AXIS_AWID-1:15]=={(AXIS_AWID-15){1'b0}});
assign usram_wr_cfg_en = drbb_cfg_wr_en &&usram_hit &&(|drbb_cfg_be[96/8-1:0]);


assign usram_rd_cfg_en = drbb_cfg_rd_en &&usram_hit;
assign usram_cfg_data  = drbb_cfg_wr_data[USRAM_CFG_DWID-1:0];

assign usram_hwr_en = usram_hwr_req &&~usram_hwr_vld;
assign usram_hwr_vld_next       = usram_hwr_vld ? 1'b0:
                                  (~usram_wr_cfg_en &&~usram_rd_cfg_en &&usram_hwr_req)? 1'b1: usram_hwr_vld;
assign usram_hwr_ack = usram_hwr_vld;

assign usram_wr_errsts_en = errsts_wr_usram_req &&~errsts_wr_usram_vld;
assign errsts_wr_usram_vld_next = errsts_wr_usram_vld? 1'b0:
                                  (~usram_wr_cfg_en &&~usram_rd_cfg_en &&~usram_hwr_en &errsts_wr_usram_req)? 1'b1:
                                  errsts_wr_usram_vld;
assign errsts_wr_usram_ack = errsts_wr_usram_vld;
assign usram_wback_rd_en   = wback_rd_usram_req &&~wback_rd_usram_vld;

assign wback_rd_usram_vld_next  = wback_rd_usram_vld? 1'b0:
                                  (~usram_wr_cfg_en &&~usram_rd_cfg_en &&~usram_hwr_en
                                   &&~usram_wr_errsts_en &wback_rd_usram_req)? 1'b1:
                                  wback_rd_usram_vld;
assign wback_rd_usram_ack  = wback_rd_usram_vld;
assign wback_rd_usram_data = usram_rd_data[USRAM_DWID-1:0];

assign usram_wr_en = usram_wr_cfg_en||usram_hwr_en||usram_wr_errsts_en;
assign usram_rd_en = usram_rd_cfg_en||usram_wback_rd_en;
assign usram_addr               = (usram_wr_cfg_en||usram_rd_cfg_en)? cfg_addr[14:4]:
                                  usram_hwr_en? usram_hwr_addr:
                                  usram_wr_errsts_en ? errsts_wr_usram_addr:
                                  wback_rd_usram_addr;

assign usram_bweb_o = ~usram_bweb;
assign usram_csb_o  = ~(usram_wr_en|usram_rd_en);
assign usram_web_o              = usram_wr_cfg_en? 1'b0: usram_rd_cfg_en? 1'b1:
                                  usram_hwr_en? 1'b0: usram_wr_errsts_en? 1'b0: usram_wback_rd_en? 1'b1: 1'b0;

generate for(bten_i=0;bten_i<USRAM_CFG_DWID/8;bten_i++) begin:usram_bweb_block
  assign usram_bweb_cfg[bten_i*8+:8] = {8{drbb_cfg_be[bten_i]}};
end
endgenerate

assign usram_bweb_hwr    = {USRAM_CFG_DWID{usram_hwr_en}};
assign usram_bweb_errsts = {USRAM_ERRSTS_DWID{usram_wr_errsts_en}};
assign usram_bweb_cfg_h  = {USRAM_ERRSTS_DWID{usram_wr_cfg_en}};
assign usram_bweb_hwr_h  = {USRAM_ERRSTS_DWID{usram_hwr_en}};
assign usram_bweb               = usram_wr_cfg_en? {usram_bweb_cfg_h, usram_bweb_cfg}:
                                  usram_hwr_en? {usram_bweb_hwr_h, usram_bweb_hwr}:
                                  usram_wr_errsts_en? {usram_bweb_errsts,{USRAM_CFG_DWID{1'b0}}}:
                                  {USRAM_DWID{1'b0}};
assign usram_wr_data            = usram_wr_cfg_en? {{USRAM_ERRSTS_DWID{1'b0}}, drbb_cfg_wr_data[USRAM_CFG_DWID-1:0]}:
                                  usram_hwr_en? {{USRAM_ERRSTS_DWID{1'b0}},usram_hwr_data}:
                                  usram_wr_errsts_en? {errsts_wr_usram_data, {USRAM_CFG_DWID{1'b0}}}:
                                  {USRAM_DWID{1'b0}};


always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    usram_hwr_vld <= 1'b0;
  end else begin
    usram_hwr_vld <= usram_hwr_vld_next;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    errsts_wr_usram_vld <= 1'b0;
  end else begin
    errsts_wr_usram_vld <= errsts_wr_usram_vld_next;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    wback_rd_usram_vld <= 1'b0;
  end else begin
    wback_rd_usram_vld <= wback_rd_usram_vld_next;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    usram_rd_cfg_en_d <= 1'b0;
  end else begin
    usram_rd_cfg_en_d <= usram_rd_cfg_en;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    hwmgr_cfg_uidsts_hold <= 1'b0;
  end else if(hwmgr_cfg_uidsts_hold) begin
    hwmgr_cfg_uidsts_hold <= 1'b0;
  end else if(hwmgr_cfg_uidsts_en &&sw_cfg_uidsts_en) begin
    hwmgr_cfg_uidsts_hold <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    hwmgr_cfg_uidsts_data_d <= 11'h0;
  end else if(hwmgr_cfg_uidsts_en &&sw_cfg_uidsts_en) begin
    hwmgr_cfg_uidsts_data_d <= hwmgr_cfg_uidsts_data;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    hwmgr_cfg_uid_hold <= 1'b0;
  end else if(hwmgr_cfg_uid_hold) begin
    hwmgr_cfg_uid_hold <= 1'b0;
  end else if(hwmgr_cfg_uid_en &&sw_cfg_uid_en) begin
    hwmgr_cfg_uid_hold <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    hwmgr_cfg_uid_updcq_d   <= 1'b0;
    hwmgr_cfg_uid_nlb_d     <= 16'h0;
    hwmgr_cfg_uid_data_d    <= 11'h0;
  end else if(hwmgr_cfg_uid_en &&sw_cfg_uid_en) begin
    hwmgr_cfg_uid_updcq_d   <= hwmgr_cfg_uid_updcq;
    hwmgr_cfg_uid_nlb_d     <= hwmgr_cfg_uid_nlb;
    hwmgr_cfg_uid_data_d    <= hwmgr_cfg_uid_data;
  end
end

assign sw_cfg_uidsts_en   = sw_cfg_uid_en &&~uid_hwmgr_en;
assign sw_cfg_uidsts_data = sw_cfg_uid_data;
assign cfg_uidsts_en      = sw_cfg_uidsts_en||hwmgr_cfg_uidsts_hold||hwmgr_cfg_uidsts_en;
assign cfg_uidsts_data    = sw_cfg_uidsts_en? sw_cfg_uidsts_data:
                            hwmgr_cfg_uidsts_hold? hwmgr_cfg_uidsts_data_d: hwmgr_cfg_uidsts_data;
assign cfg_uid_en = sw_cfg_uid_en||hwmgr_cfg_uid_hold||hwmgr_cfg_uid_en;
assign cfg_uid_updcq      = sw_cfg_uid_en? sw_cfg_uid_updcq:
                            hwmgr_cfg_uid_hold? hwmgr_cfg_uid_updcq_d: hwmgr_cfg_uid_updcq;
assign cfg_uid_nlb        = sw_cfg_uid_en? sw_cfg_uid_nlb:
                            hwmgr_cfg_uid_hold? hwmgr_cfg_uid_nlb_d: hwmgr_cfg_uid_nlb;
assign cfg_uid_data       = sw_cfg_uid_en? sw_cfg_uid_data:
                            hwmgr_cfg_uid_hold? hwmgr_cfg_uid_data_d: hwmgr_cfg_uid_data;

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sw_cfg_uid_en <= 1'b0;
  end else begin
    sw_cfg_uid_en <= (usram_wr_cfg_en &&usram_cfg_data.cfg_vld);
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sw_cfg_uid_updcq <= 1'b0;
  end else if(usram_wr_cfg_en &&usram_cfg_data.cfg_vld)begin
    sw_cfg_uid_updcq <= usram_cfg_data.upd_cq;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sw_cfg_uid_nlb  <= 16'b0;
  end else if(usram_wr_cfg_en &&usram_cfg_data.cfg_vld)begin
    sw_cfg_uid_nlb  <= usram_cfg_data.hnlb;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sw_cfg_uid_data  <= 11'b0;
  end else if(usram_wr_cfg_en &&usram_cfg_data.cfg_vld)begin
    sw_cfg_uid_data  <= cfg_addr[14:4];
  end
end


nvmc_drbb_reg_cfg u_drbb_reg_cfg (
  .drbb_reg_addr         (drbb_reg_addr        ),
  .drbb_reg_wen          (drbb_reg_wen         ),
  .drbb_reg_ren          (drbb_reg_ren         ),
  .drbb_reg_be           (drbb_reg_be          ),
  .drbb_reg_wdata        (drbb_reg_wdata       ),
  .drbb_reg_rdata        (drbb_reg_rdata       ),
  .lkbase_addr_h         (lkbase_addr_h        ),
  .lkbase_addr_l         (lkbase_addr_l        ),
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
  .csr_fuid_rd_en        (csr_fuid_rd_en       ),
  .csr_fuid_need         (csr_fuid_need        ),
  .csr_fuid_auto_srch    (csr_fuid_auto_srch   ),
  .csr_fuid_vld          (csr_fuid_vld         ),
  .csr_fuid              (csr_fuid             ),
  .uid_hwmgr_en          (uid_hwmgr_en         ),
  .clk                   (clk                  ),
  .rst_n                 (rst_n                )
);

wire [2047:0] uc_cfg_uid_inuse_flat;
genvar uc_cfg_gi;
generate
  for (uc_cfg_gi = 0; uc_cfg_gi < 32; uc_cfg_gi = uc_cfg_gi + 1) begin : gen_uc_cfg_uid_flat
    assign uc_cfg_uid_inuse_flat[uc_cfg_gi*64 +: 64] = uid_inuse_grp[uc_cfg_gi];
  end
endgenerate

nvmc_drbb_uid_cfg u_drbb_uid_cfg (
  .hwr_fuid_req          (hwr_fuid_req         ),
  .hwr_fuid_ack          (hwr_fuid_ack         ),
  .hwr_fuid_ack_info     (hwr_fuid_ack_info    ),
  .hwr_cfg_uid_en        (hwr_cfg_uid_en       ),
  .hwr_cfg_uid_data      (hwr_cfg_uid_data     ),
  .hwr_cfg_uid_info      (hwr_cfg_uid_info     ),
  .usram_hwr_req         (usram_hwr_req        ),
  .usram_hwr_addr        (usram_hwr_addr       ),
  .usram_hwr_data        (usram_hwr_data       ),
  .usram_hwr_ack         (usram_hwr_ack        ),
  .uid_inuse_grp         (uc_cfg_uid_inuse_flat),
  .csr_fuid              (csr_fuid             ),
  .csr_fuid_vld          (csr_fuid_vld         ),
  .csr_fuid_auto_srch    (csr_fuid_auto_srch   ),
  .csr_fuid_need         (csr_fuid_need        ),
  .csr_fuid_rd_en        (csr_fuid_rd_en       ),
  .uid_hwmgr_en          (uid_hwmgr_en         ),
  .hwmgr_cfg_uid_en      (hwmgr_cfg_uid_en     ),
  .hwmgr_cfg_uid_updcq   (hwmgr_cfg_uid_updcq  ),
  .hwmgr_cfg_uid_nlb     (hwmgr_cfg_uid_nlb    ),
  .hwmgr_cfg_uid_data    (hwmgr_cfg_uid_data   ),
  .hwmgr_cfg_uidsts_en   (hwmgr_cfg_uidsts_en  ),
  .hwmgr_cfg_uidsts_data (hwmgr_cfg_uidsts_data),
  .clk                   (clk                  ),
  .rst_n                 (rst_n                )
);

endmodule
