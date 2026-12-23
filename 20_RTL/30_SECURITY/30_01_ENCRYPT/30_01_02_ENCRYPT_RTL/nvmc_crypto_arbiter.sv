module nvmc_crypto_arbiter #(
  parameter CFGW = 32,
  parameter DW   = 512
) (
  output logic [CFGW-1:0] eng_hwcfg_data,
  output logic            eng_hwcfg_req,
  input                   eng_hwcfg_ack,
  output logic [DW-1:0]   eng_din_data,
  output logic            eng_din_vld,
  input                   eng_din_rdy,
  input        [DW-1:0]   eng_dout_data,
  input                   eng_dout_vld,
  output logic            eng_dout_rdy,
  output logic [127:0]    eng_xts_tw_data,
  output logic [2:0]      eng_xts_tw_mem_id,
  output logic [3:0]      eng_xts_tw_key_id,
  output logic            eng_xts_tw_algo,
  output logic            eng_xts_tw_push,
  input                   eng_dataio_busy,
  output logic [1:0]      eng_i_sel,
  output logic [1:0]      eng_o_sel,

  input                   a_arb_req,
  output logic            a_arb_ack,
  input        [CFGW-1:0] a_hwcfg_data,
  input                   a_hwcfg_req,
  output logic            a_hwcfg_ack,
  input        [DW-1:0]   a_din_data,
  input                   a_din_vld,
  output logic            a_din_rdy,
  output logic [DW-1:0]   a_dout_data,
  output logic            a_dout_vld,
  input                   a_dout_rdy,
  input        [127:0]    a_xts_tw_data,
  input        [2:0]      a_xts_tw_mem_id,
  input        [3:0]      a_xts_tw_key_id,
  input                   a_xts_tw_algo,
  input                   a_xts_tw_push,
  input                   b_arb_req,
  output logic            b_arb_ack,
  input        [CFGW-1:0] b_hwcfg_data,
  input                   b_hwcfg_req,
  output logic            b_hwcfg_ack,
  input        [DW-1:0]   b_din_data,
  input                   b_din_vld,
  output logic            b_din_rdy,
  output logic [DW-1:0]   b_dout_data,
  output logic            b_dout_vld,
  input                   b_dout_rdy,
  input        [127:0]    b_xts_tw_data,
  input        [2:0]      b_xts_tw_mem_id,
  input        [3:0]      b_xts_tw_key_id,
  input                   b_xts_tw_algo,
  input                   b_xts_tw_push,

  input                   clk,
  input                   rst_n
);


  logic [1:0]  req_v;
  logic [1:0]  wait_v;
  logic [1:0]  occ_v;
  logic [1:0]  ack_v;
  logic [1:0]  busy_v;
  logic [15:0] pend_v;
  logic [1:0]  din_hd_v;
  logic [1:0]  dout_hd_v;
  logic [1:0]  cnt_up_v;
  logic [1:0]  cnt_dn_v;

  logic        arb_phase;
  logic        arb_hit_io;
  logic        arb_rr_io;
  logic        arb_rr_io_nxt;
  logic        iix_occupy;
  logic        oox_occupy;
  logic        iix_sel;
  logic        iix_sel_nxt;
  logic        oox_sel;
  logic        oox_sel_nxt;
  logic        oox_sel_load;
  logic        oox_sel_flip;
  logic        oox_phs_end;
  logic        oox_swch_set;
  logic        oox_swch_req;
  logic        other_din_hd;
  logic        din_hdshk;
  logic        dout_hdshk;
  logic [1:0]  occ_set_v;
  logic [1:0]  occ_clr_v;
  logic [1:0]  gnt_v;
  logic [1:0]  busy_set_v;
  logic [1:0]  busy_clr_v;
  logic [1:0]  fall_v;


  assign req_v     = {b_arb_req, a_arb_req};
  assign wait_v    = req_v & ~ack_v;
  assign arb_phase = (|wait_v) & ~(iix_occupy | oox_swch_req);
  assign arb_hit_io = ~wait_v[0] | arb_rr_io;
  assign arb_rr_io_nxt = arb_phase ? ~arb_hit_io : arb_rr_io;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) arb_rr_io <= 1'b0;
    else        arb_rr_io <= arb_rr_io_nxt;
  end




  assign occ_set_v = {arb_phase & arb_hit_io, arb_phase & ~arb_hit_io};
  assign occ_clr_v = occ_v & ~req_v;
  assign iix_occupy = |occ_v;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) occ_v <= 2'b00;
    else        occ_v <= occ_set_v | (occ_v & ~occ_clr_v);
  end



  assign gnt_v = arb_phase ? {arb_hit_io, ~arb_hit_io} : 2'b00;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) ack_v <= 2'b00;
    else        ack_v <= (ack_v & req_v) | gnt_v;
  end

  assign {b_arb_ack, a_arb_ack} = ack_v;


  assign iix_sel_nxt = arb_phase ? arb_hit_io : iix_sel;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) iix_sel <= 1'b0;
    else        iix_sel <= iix_sel_nxt;
  end

  assign eng_i_sel = occ_v & {iix_sel, ~iix_sel};


  assign eng_hwcfg_data    = (a_hwcfg_data & {CFGW{~iix_sel}}) | (b_hwcfg_data & {CFGW{iix_sel}});
  assign eng_din_data      = (a_din_data   & {DW{~iix_sel}})   | (b_din_data   & {DW{iix_sel}});
  assign eng_xts_tw_data   = (a_xts_tw_data & {128{~iix_sel}}) | (b_xts_tw_data & {128{iix_sel}});
  assign eng_xts_tw_mem_id = iix_sel ? b_xts_tw_mem_id : a_xts_tw_mem_id;
  assign eng_xts_tw_key_id = iix_sel ? b_xts_tw_key_id : a_xts_tw_key_id;
  assign eng_xts_tw_algo   = iix_sel ? b_xts_tw_algo   : a_xts_tw_algo;

  assign eng_hwcfg_req     = |{a_hwcfg_req & occ_v[0],    b_hwcfg_req & occ_v[1]};
  assign eng_din_vld       = |{a_din_vld & occ_v[0],      b_din_vld & occ_v[1]};
  assign eng_xts_tw_push   = |{a_xts_tw_push & occ_v[0],  b_xts_tw_push & occ_v[1]};

  assign {b_hwcfg_ack, a_hwcfg_ack} = {2{eng_hwcfg_ack}} & {iix_sel, ~iix_sel};
  assign {b_din_rdy,   a_din_rdy}   = {2{eng_din_rdy}}   & {iix_sel, ~iix_sel};


  assign din_hd_v  = {b_din_vld & b_din_rdy, a_din_vld & a_din_rdy};
  assign dout_hd_v = {b_dout_vld & b_dout_rdy, a_dout_vld & a_dout_rdy};
  assign cnt_up_v  = din_hd_v & ~dout_hd_v;
  assign cnt_dn_v  = dout_hd_v & ~din_hd_v;
  assign din_hdshk  = eng_din_vld & eng_din_rdy;
  assign dout_hdshk = eng_dout_vld & eng_dout_rdy;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      pend_v <= 16'h0;
    end else begin
      pend_v[7:0]  <= pend_v[7:0]  + {7'd0, cnt_up_v[0]} - {7'd0, cnt_dn_v[0]};
      pend_v[15:8] <= pend_v[15:8] + {7'd0, cnt_up_v[1]} - {7'd0, cnt_dn_v[1]};
    end
  end

  assign fall_v = {(pend_v[15:8] == 8'h1) & dout_hd_v[1],
                   (pend_v[7:0]  == 8'h1) & dout_hd_v[0]};

  assign busy_set_v = occ_v & din_hd_v;
  assign busy_clr_v = fall_v;
  assign oox_occupy = |busy_v;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) busy_v <= 2'b00;
    else        busy_v <= busy_set_v | (busy_v & ~busy_clr_v);
  end


  assign oox_sel_load = ~oox_occupy & din_hdshk;
  assign oox_sel_flip = oox_swch_req & oox_phs_end;
  assign oox_sel_nxt  = oox_sel_load ? iix_sel : (oox_sel_flip ? ~oox_sel : oox_sel);


  assign oox_phs_end  = (fall_v[0] & ~oox_sel) | (fall_v[1] & oox_sel);



  assign other_din_hd  = oox_sel ? din_hd_v[0] : din_hd_v[1];
  assign oox_swch_set  = oox_occupy & ~oox_swch_req & other_din_hd;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) oox_sel <= 1'b0;
    else        oox_sel <= oox_sel_nxt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) oox_swch_req <= 1'b0;
    else if (oox_swch_set) oox_swch_req <= 1'b1;
    else if (oox_phs_end)  oox_swch_req <= 1'b0;
  end

  assign eng_o_sel = busy_v & {oox_sel, ~oox_sel};


  assign a_dout_data = eng_dout_data;
  assign b_dout_data = eng_dout_data;
  assign {b_dout_vld, a_dout_vld} = {2{eng_dout_vld}} & {oox_sel, ~oox_sel};
  assign eng_dout_rdy = |{a_dout_rdy & ~oox_sel, b_dout_rdy & oox_sel};

endmodule
