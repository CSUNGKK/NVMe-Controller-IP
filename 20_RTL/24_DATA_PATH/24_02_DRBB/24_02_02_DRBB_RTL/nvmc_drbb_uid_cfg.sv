module nvmc_drbb_uid_cfg (
  input                 hwr_fuid_req,
  output reg            hwr_fuid_ack,
  output reg   [10:0]   hwr_fuid_ack_info,

  input                 hwr_cfg_uid_en,
  input        [10:0]   hwr_cfg_uid_data,
  input        [95:0]   hwr_cfg_uid_info,

  output reg            usram_hwr_req,
  output reg   [10:0]   usram_hwr_addr,
  output reg   [95:0]   usram_hwr_data,
  input                 usram_hwr_ack,

  input        [2047:0] uid_inuse_grp,

  output reg   [10:0]   csr_fuid,
  output reg            csr_fuid_vld,
  input                 csr_fuid_auto_srch,
  input                 csr_fuid_need,
  input                 csr_fuid_rd_en,
  input                 uid_hwmgr_en,

  output reg            hwmgr_cfg_uid_en,
  output reg            hwmgr_cfg_uid_updcq,
  output reg   [15:0]   hwmgr_cfg_uid_nlb,
  output reg   [10:0]   hwmgr_cfg_uid_data,

  output reg            hwmgr_cfg_uidsts_en,
  output reg   [10:0]   hwmgr_cfg_uidsts_data,

  input                 clk,
  input                 rst_n
);

localparam UC_GROUP_NUM  = 64;
localparam UC_GROUP_SIZE = 32;
localparam UC_CFG_VLD_B  = 74;
localparam UC_UPD_CQ_B   = 73;
localparam UC_HNLB_LSB   = 80;

reg  [1:0]  uc_req_sel;
reg         uc_last_sel;
reg         uc_csr_req;
reg         uc_csr_wait;
reg         uc_csr_vld_d;
reg         uc_arb_done;
reg         uc_srch_busy;

wire        uc_hwr_req_i;
wire        uc_req_any;
wire        uc_arb_en;
wire        uc_hw_cnsm;
wire        uc_sw_cnsm;
wire        uc_cfg_take;
wire        uc_hwr_rdy;
wire        uc_swr_rdy;
wire        uc_usram_req_next;
wire [10:0] uc_usram_addr_next;

wire [63:0] uc_group_free;
wire [2047:0] uc_uid_free;
wire        uc_srch_vld;
wire [10:0] uc_srch_idx;
wire        uc_ack_next;
reg         uc_grp_hit;
reg  [5:0]  uc_grp_sel;
reg         uc_bit_hit;
reg  [4:0]  uc_bit_sel;
integer     uc_g;
integer     uc_b;

assign uc_hwr_req_i = hwr_fuid_req & uid_hwmgr_en;
assign uc_req_any   = uc_hwr_req_i | uc_csr_req;
assign uc_arb_en    = uc_req_any & ~uc_srch_busy;
assign uc_hw_cnsm   = uc_req_sel[1] & uc_hwr_req_i & hwr_fuid_ack;
assign uc_sw_cnsm   = uc_req_sel[0] & csr_fuid_vld & ~uc_csr_vld_d;
assign uc_cfg_take  = hwr_cfg_uid_en & hwr_cfg_uid_info[UC_CFG_VLD_B];

assign uc_hwr_rdy   = uc_srch_vld & uc_hwr_req_i & ~hwr_fuid_ack & uc_req_sel[1];
assign uc_swr_rdy   = uc_srch_vld & uc_csr_req & ~csr_fuid_vld
                      & uc_req_sel[0] & uc_arb_done;
assign uc_ack_next  = hwr_fuid_ack ? 1'b0 : uc_hwr_rdy;

assign uc_usram_req_next  = usram_hwr_ack ? 1'b0 : hwr_cfg_uid_en;
assign uc_usram_addr_next = (uc_usram_req_next & ~usram_hwr_req) ?
                            hwr_cfg_uid_data : usram_hwr_addr;


genvar uc_fgi;
generate
  for (uc_fgi = 0; uc_fgi < UC_GROUP_NUM; uc_fgi = uc_fgi + 1) begin : gen_uc_group_free
    assign uc_group_free[uc_fgi] = ~(&uid_inuse_grp[uc_fgi*UC_GROUP_SIZE +: UC_GROUP_SIZE]);
  end
endgenerate

assign uc_uid_free = ~uid_inuse_grp;

always @(*) begin
  uc_grp_hit = 1'b0;
  uc_grp_sel = 6'h0;
  for (uc_g = 0; uc_g < UC_GROUP_NUM; uc_g = uc_g + 1) begin
    if (!uc_grp_hit && uc_group_free[uc_g]) begin
      uc_grp_hit = 1'b1;
      uc_grp_sel = uc_g[5:0];
    end
  end
  uc_bit_hit = 1'b0;
  uc_bit_sel = 5'h0;
  for (uc_b = 0; uc_b < UC_GROUP_SIZE; uc_b = uc_b + 1) begin
    if (!uc_bit_hit && uc_uid_free[uc_grp_sel*UC_GROUP_SIZE + uc_b]) begin
      uc_bit_hit = 1'b1;
      uc_bit_sel = uc_b[4:0];
    end
  end
end

assign uc_srch_vld = uc_grp_hit & uc_bit_hit;
assign uc_srch_idx = {uc_grp_sel, uc_bit_sel};


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    uc_csr_req   <= 1'b0;
    uc_csr_wait  <= 1'b0;
    uc_csr_vld_d <= 1'b0;
    uc_arb_done  <= 1'b0;
    uc_srch_busy <= 1'b0;
    uc_req_sel   <= 2'b00;
    uc_last_sel  <= 1'b0;
  end else begin
    if (uc_sw_cnsm)
      uc_csr_req <= 1'b0;
    else if (csr_fuid_need || (csr_fuid_auto_srch && ~uc_csr_wait))
      uc_csr_req <= 1'b1;

    if (uc_sw_cnsm)
      uc_csr_wait <= 1'b1;
    else if (csr_fuid_rd_en)
      uc_csr_wait <= 1'b0;

    uc_csr_vld_d <= csr_fuid_vld;
    uc_arb_done  <= uc_arb_en;

    if (uc_arb_en)
      uc_srch_busy <= 1'b1;
    else if (uc_hw_cnsm || uc_sw_cnsm)
      uc_srch_busy <= 1'b0;
    else if (uc_arb_done && ~uc_srch_vld)
      uc_srch_busy <= 1'b0;

    if (uc_arb_en) begin
      if ((uc_csr_req && uc_hwr_req_i && ~uc_last_sel) ||
          (uc_csr_req && ~uc_hwr_req_i))
        uc_req_sel <= 2'b01;
      else if (uc_hwr_req_i)
        uc_req_sel <= 2'b10;
    end

    if (uc_arb_done && (|uc_req_sel))
      uc_last_sel <= uc_req_sel[0];
  end
end


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    csr_fuid     <= 11'h0;
    csr_fuid_vld <= 1'b0;
  end else begin
    if (uc_csr_req && uc_arb_done && uc_req_sel[0]) begin
      csr_fuid_vld <= uc_srch_vld;
      csr_fuid     <= uc_srch_idx;
    end else if (csr_fuid_rd_en) begin
      csr_fuid_vld <= 1'b0;
      csr_fuid     <= 11'h0;
    end
  end
end


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    hwmgr_cfg_uid_en        <= 1'b0;
    hwmgr_cfg_uid_updcq     <= 1'b0;
    hwmgr_cfg_uid_nlb       <= 16'h0;
    hwmgr_cfg_uid_data      <= 11'h0;
    hwmgr_cfg_uidsts_en     <= 1'b0;
    hwmgr_cfg_uidsts_data   <= 11'h0;
  end else begin
    hwmgr_cfg_uid_en <= uc_cfg_take;
    if (uc_cfg_take) begin
      hwmgr_cfg_uid_updcq <= hwr_cfg_uid_info[UC_UPD_CQ_B];
      hwmgr_cfg_uid_nlb   <= hwr_cfg_uid_info[95:UC_HNLB_LSB];
      hwmgr_cfg_uid_data  <= hwr_cfg_uid_data;
    end
    if ((uc_req_sel[0] && uc_swr_rdy) || (uc_req_sel[1] && uc_hwr_rdy))
      hwmgr_cfg_uidsts_en <= 1'b1;
    else
      hwmgr_cfg_uidsts_en <= 1'b0;
    hwmgr_cfg_uidsts_data <= uc_srch_idx;
  end
end


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    usram_hwr_req  <= 1'b0;
    usram_hwr_addr <= 11'h0;
    usram_hwr_data <= 96'h0;
  end else begin
    usram_hwr_req  <= uc_usram_req_next;
    usram_hwr_addr <= uc_usram_addr_next;
    if (uc_usram_req_next)
      usram_hwr_data <= hwr_cfg_uid_info;
  end
end


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    hwr_fuid_ack      <= 1'b0;
    hwr_fuid_ack_info <= 11'h0;
  end else begin
    hwr_fuid_ack <= uc_ack_next;
    if (uc_ack_next)
      hwr_fuid_ack_info <= uc_srch_idx;
  end
end

endmodule
