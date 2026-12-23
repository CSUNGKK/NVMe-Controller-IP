`include "nvmc_drbb_def.svh"
module nvmc_drbb_elog #
(
 parameter CHN_REQID_MAX = 20
)
(
 output logic                               be_ccen_err_cnsm,
 input                                      be_ccen_err_vld,
 input        [2:0]                         be_ccen_err_data,
 input        [3:0]                         be_ccen_err_chid,
 input        [$clog2(`CHN_REQID_MAX)-1:0]  be_ccen_err_reqid,
 output logic                               pichk_err_cnsm,
 input                                      pichk_err_vld,
 input        [4:0]                         pichk_err_data,
 input        [3:0]                         pichk_err_chid,
 input        [$clog2(`CHN_REQID_MAX)-1:0]  pichk_err_reqid,
 output logic                               amst_h_err_cnsm,
 input                                      amst_h_err_vld,
 input        [3:0]                         amst_h_err_chid,
 input        [$clog2(`CHN_REQID_MAX)-1:0]  amst_h_err_reqid,
 output logic                               amst_cmb_err_cnsm,
 input                                      amst_cmb_err_vld,
 input        [3:0]                         amst_cmb_err_chid,
 input        [$clog2(`CHN_REQID_MAX)-1:0]  amst_cmb_err_reqid,
 output logic                               b0_sram_err_cnsm,
 input                                      b0_sram_err_vld,
 input        [3:0]                         b0_sram_err_chid,
 input        [$clog2(`CHN_REQID_MAX)-1:0]  b0_sram_err_reqid,
 output logic                               b1_sram_err_cnsm,
 input                                      b1_sram_err_vld,
 input        [3:0]                         b1_sram_err_chid,
 input        [$clog2(`CHN_REQID_MAX)-1:0]  b1_sram_err_reqid,

 input                                      errsts_clr,
 input        [3:0]                         errsts_clr_chid,
 input        [$clog2(`CHN_REQID_MAX)-1:0]  errsts_clr_reqid,

 output logic [11:0]                        chn_errsts[15:0][CHN_REQID_MAX-1:0],

 input                                      clk,
 input                                      rst_n
);

localparam integer REQID_W = $clog2(`CHN_REQID_MAX);

logic [5:0]  cnsm_q;
logic [11:0] be_evt_mask;
logic [11:0] pi_evt_mask;
logic        be_evt_fire;
logic        pi_evt_fire;
logic        ah_evt_fire;
logic        ac_evt_fire;
logic        b0_evt_fire;
logic        b1_evt_fire;
localparam integer ERR_BITS = 16 * CHN_REQID_MAX * 12;
logic [ERR_BITS-1:0] err_q;
logic [ERR_BITS-1:0] err_nxt;
integer      ch_idx;
integer      id_idx;

assign be_evt_mask = {2'b00, be_ccen_err_data[2], 7'b0, be_ccen_err_data[1:0]};
assign pi_evt_mask = {5'b0, pichk_err_data[3:0], pichk_err_data[4], 2'b00};

assign be_evt_fire = be_ccen_err_vld & cnsm_q[0];
assign pi_evt_fire = pichk_err_vld & cnsm_q[1];
assign ah_evt_fire = amst_h_err_vld & cnsm_q[2];
assign ac_evt_fire = amst_cmb_err_vld & cnsm_q[3];
assign b0_evt_fire = b0_sram_err_vld & cnsm_q[4];
assign b1_evt_fire = b1_sram_err_vld & cnsm_q[5];

assign be_ccen_err_cnsm  = cnsm_q[0];
assign pichk_err_cnsm    = cnsm_q[1];
assign amst_h_err_cnsm   = cnsm_q[2];
assign amst_cmb_err_cnsm = cnsm_q[3];
assign b0_sram_err_cnsm  = cnsm_q[4];
assign b1_sram_err_cnsm  = cnsm_q[5];

always_ff @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cnsm_q <= 6'b000000;
  end else begin
    cnsm_q <= {b1_sram_err_vld, b0_sram_err_vld, amst_cmb_err_vld,
               amst_h_err_vld, pichk_err_vld, be_ccen_err_vld} & ~cnsm_q;
  end
end

always_comb begin
  err_nxt = err_q;
  for (ch_idx = 0; ch_idx < 16; ch_idx = ch_idx + 1) begin
    for (id_idx = 0; id_idx < CHN_REQID_MAX; id_idx = id_idx + 1) begin
      if (errsts_clr && (errsts_clr_chid == ch_idx[3:0]) &&
          (errsts_clr_reqid == id_idx[REQID_W-1:0])) begin
        err_nxt[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] = 12'h000;
      end else if (be_evt_fire && (be_ccen_err_chid == ch_idx[3:0]) &&
                   (be_ccen_err_reqid == id_idx[REQID_W-1:0])) begin
        err_nxt[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] =
            err_q[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] | be_evt_mask;
      end else if (pi_evt_fire && (pichk_err_chid == ch_idx[3:0]) &&
                   (pichk_err_reqid == id_idx[REQID_W-1:0])) begin
        err_nxt[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] =
            err_q[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] | pi_evt_mask;
      end else if (ah_evt_fire && (amst_h_err_chid == ch_idx[3:0]) &&
                   (amst_h_err_reqid == id_idx[REQID_W-1:0])) begin
        err_nxt[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] =
            err_q[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] | 12'h100;
      end else if (ac_evt_fire && (amst_cmb_err_chid == ch_idx[3:0]) &&
                   (amst_cmb_err_reqid == id_idx[REQID_W-1:0])) begin
        err_nxt[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] =
            err_q[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] | 12'h080;
      end else if (b0_evt_fire && (b0_sram_err_chid == ch_idx[3:0]) &&
                   (b0_sram_err_reqid == id_idx[REQID_W-1:0])) begin
        err_nxt[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] =
            err_q[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] | 12'h400;
      end else if (b1_evt_fire && (b1_sram_err_chid == ch_idx[3:0]) &&
                   (b1_sram_err_reqid == id_idx[REQID_W-1:0])) begin
        err_nxt[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] =
            err_q[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12] | 12'h800;
      end
      chn_errsts[ch_idx][id_idx] = err_q[(ch_idx * CHN_REQID_MAX + id_idx) * 12 +: 12];
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    err_q <= '0;
  end else begin
    err_q <= err_nxt;
  end
end

endmodule
