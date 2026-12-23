`include "nvmc_dma_def.svh"

module nvmc_dma_descr_decode #(
  parameter START_TSEQW  = `D_NVMC_DMA_START_TSEQW,
  parameter DPTR_TSEQW   = `D_NVMC_DMA_DPTR_TSEQW,
  parameter SECU_TSEQW   = `D_NVMC_DMA_SECU_TSEQW,
  parameter RETN_TSEQW   = `D_NVMC_DMA_RETN_TSEQW,
  parameter VCKERR_TSEQW = `D_NVMC_DMA_VCKERR_TSEQW,
  parameter FCH_IDW      = `D_NVMC_DMA_DESC_FCH_IDW,
  parameter CID_W        = `D_NVMC_DMA_CID_W,
  parameter CTRL_NUM     = (2**`D_NVMC_DMA_MAX_CTRL_NUM_LOG2)
)(
  input        [63:0]             nvmwr_descr_addr,
  input        [FCH_IDW-1:0]      nvmwr_descr_fch_idx,
  input        [CID_W-1:0]        nvmwr_descr_dmacid,
  input        [24*32-1:0]        nvmwr_descr_dws,
  input                           nvmwr_descr_vckerr,
  input                           nvmwr_descr_vld,
  output logic                    nvmwr_descr_rdy,
  input        [63:0]             nvmrd_descr_addr,
  input        [FCH_IDW-1:0]      nvmrd_descr_fch_idx,
  input        [CID_W-1:0]        nvmrd_descr_dmacid,
  input        [24*32-1:0]        nvmrd_descr_dws,
  input                           nvmrd_descr_vckerr,
  input                           nvmrd_descr_vld,
  output logic                    nvmrd_descr_rdy,
  input                           start_tseq_full,
  output logic [START_TSEQW-1:0]  start_tseq_din,
  output logic                    start_tseq_push,
  output logic [CID_W-1:0]        start_onsite_cid[1:0],
  output logic [1:0]              start_onsite_push,
  input                           start_ldma_busy,
  input                           start_wcdma_busy,
  input                           retn_tseq_full,
  output logic [RETN_TSEQW-1:0]   retn_tseq_din,
  output logic                    retn_tseq_push,
  input                           h_rdptr_tseq_full,
  output logic [DPTR_TSEQW-1:0]   h_rdptr_tseq_din,
  output logic                    h_rdptr_tseq_push,
  input                           m_rdptr_tseq_full,
  output logic [DPTR_TSEQW-1:0]   m_rdptr_tseq_din,
  output logic                    m_rdptr_tseq_push,
  input                           h_wdptr_tseq_full,
  output logic [DPTR_TSEQW-1:0]   h_wdptr_tseq_din,
  output logic                    h_wdptr_tseq_push,
  input                           m_wdptr_tseq_full,
  output logic [DPTR_TSEQW-1:0]   m_wdptr_tseq_din,
  output logic                    m_wdptr_tseq_push,
  input                           h2m_secu_tseq_full,
  output logic [SECU_TSEQW-1:0]   h2m_secu_tseq_din,
  output logic                    h2m_secu_tseq_push,
  input                           m2h_secu_tseq_full,
  output logic [SECU_TSEQW-1:0]   m2h_secu_tseq_din,
  output logic                    m2h_secu_tseq_push,
  input                           vckerr_tseq_full,
  output logic [VCKERR_TSEQW-1:0] vckerr_tseq_din,
  output logic                    vckerr_tseq_push,
  input                           csr_descr_retn_en,
  input        [3:0]              ctrlx_scfg_mps[CTRL_NUM-1:0],
  input        [7:0]              ctrlx_scfg_sgls8b[CTRL_NUM-1:0],
  input                           clk,
  input                           rst_n
);
  `define NVMC_DMA_DEF_STRUCT
`include "nvmc_dma_def.svh"
`undef NVMC_DMA_DEF_STRUCT

  localparam CTRL_NUM_W = $clog2(CTRL_NUM);
  localparam [2:0] ST_IDLE  = 3'd0;
  localparam [2:0] ST_RDPTR = 3'd1;
  localparam [2:0] ST_RETN  = 3'd2;
  localparam [2:0] ST_SECU  = 3'd3;
  localparam [2:0] ST_WDPTR = 3'd4;
  localparam [2:0] ST_ARB   = 3'd5;
  localparam [2:0] ST_VCHK  = 3'd6;
  localparam [2:0] ST_DONE  = 3'd7;
  localparam [1:0] M_WDMA = 2'd0;
  localparam [1:0] M_RDMA = 2'd1;
  localparam [1:0] M_LDMA = 2'd2;
  localparam [1:0] M_CDMA = 2'd3;

  logic [2:0] st_q, st_d;
  logic wr_act_q, wr_act_d;
  logic rd_act_q, rd_act_d;
  logic turn_q, turn_d;
  logic [6:0] ctrl_id_q, ctrl_id_d;
  logic [1:0] mode_q, mode_d;
  logic vckerr_q, vckerr_d;
  logic ccsq_off_q, ccsq_off_d;
  logic wr_rsv_set_q, wr_rsv_set_d;
  logic rd_rsv_set_q, rd_rsv_set_d;
  logic start_tseq_push_d;
  logic lc_retn_en_q;

  logic [24*32-1:0] dws_raw [0:1];
  logic [CID_W-1:0] cid_raw [0:1];
  logic [63:0] addr_raw [0:1];
  logic [FCH_IDW-1:0] fidx_raw [0:1];
  assign dws_raw[0] = nvmwr_descr_dws;
  assign dws_raw[1] = nvmrd_descr_dws;
  assign cid_raw[0] = nvmwr_descr_dmacid;
  assign cid_raw[1] = nvmrd_descr_dmacid;
  assign addr_raw[0] = nvmwr_descr_addr;
  assign addr_raw[1] = nvmrd_descr_addr;
  assign fidx_raw[0] = nvmwr_descr_fch_idx;
  assign fidx_raw[1] = nvmrd_descr_fch_idx;

  logic sel_hrp, sel_mrp, sel_hwp, sel_mwp;
  logic sel_h2ms, sel_m2hs, sel_h2mr, sel_m2hr;
  assign sel_hrp  = (mode_q == M_WDMA) | (mode_q == M_CDMA);
  assign sel_mrp  = (mode_q == M_RDMA) | (mode_q == M_LDMA) | (mode_q == M_CDMA);
  assign sel_hwp  = (mode_q == M_RDMA);
  assign sel_mwp  = (mode_q == M_WDMA) | (mode_q == M_LDMA);
  assign sel_h2ms = (mode_q == M_WDMA) | (mode_q == M_LDMA) | (mode_q == M_CDMA);
  assign sel_m2hs = (mode_q == M_RDMA) | (mode_q == M_LDMA) | (mode_q == M_CDMA);
  assign sel_h2mr = (mode_q == M_WDMA) | (mode_q == M_LDMA);
  assign sel_m2hr = (mode_q == M_RDMA) | (mode_q == M_CDMA);

  logic [3:0] xptr_mask;
  always_comb begin
    case (mode_q)
      M_WDMA:  xptr_mask = 4'b1001;
      M_RDMA:  xptr_mask = 4'b0110;
      M_LDMA:  xptr_mask = 4'b1100;
      M_CDMA:  xptr_mask = 4'b0101;
      default: xptr_mask = 4'b0000;
    endcase
  end
  logic xptr_any_full;
  assign xptr_any_full = |({m_wdptr_tseq_full, m_rdptr_tseq_full,
                            h_wdptr_tseq_full, h_rdptr_tseq_full} & xptr_mask);

  logic [7:0] req_q, req_d;
  logic [7:0] push_bits;
  logic [7:0] done_pulse [0:1];
  logic [7:0] done_q [0:1];
  logic [7:0] pick_pulse;
  logic [7:0] pick_done;
  logic [5:0] lock_q [0:1];
  logic [5:0] rsv_req_q [0:1];
  logic [5:0] rsv_ack_q [0:1];
  logic [5:0] rsv_pattern;

  logic [1:0] cnt_hrp_q [0:1];
  logic cnt_mrp_q [0:1];
  logic [1:0] cnt_hwp_q [0:1];
  logic cnt_mwp_q [0:1];
  logic [2:0] cnt_h2ms_q [0:1];
  logic [2:0] cnt_m2hs_q [0:1];
  logic cnt_h2mr_q [0:1];
  logic cnt_m2hr_q [0:1];

  logic [1:0] ms_eq_q;
  logic [1:0] src_md_q;
  logic [1:0] dst_md_q;
  logic [3:0] ctrl_mps_q [0:1];
  logic [7:0] ctrl_sgls_q [0:1];
  logic [3:0] mps_bank_q [0:(CTRL_NUM/16)-1];
  logic [7:0] sgls_bank_q [0:(CTRL_NUM/16)-1];

  logic side_rdptr_done [0:1];
  logic side_wdptr_done [0:1];
  logic side_secu_done [0:1];

  logic [DPTR_TSEQW-1:0] rp_h_word [0:1];
  logic [DPTR_TSEQW-1:0] rp_m_word [0:1];
  logic [DPTR_TSEQW-1:0] wp_h_word [0:1];
  logic [DPTR_TSEQW-1:0] wp_m_word [0:1];
  logic [SECU_TSEQW-1:0] sh_word [0:1];
  logic [SECU_TSEQW-1:0] sm_word [0:1];
  logic [RETN_TSEQW-1:0] rh_word [0:1];
  logic [RETN_TSEQW-1:0] rm_word [0:1];

  logic [RETN_TSEQW-1:0] h2m_retn_tseq_din, m2h_retn_tseq_din;
  retn_tseq_head_t retn_head_view;
  start_tseq_head_t start_pkt;
  vckerr_tseq_t vck_pkt;

  logic [4:0] timer_start_q;
  logic [4:0] timer_rptr_q;
  logic [4:0] timer_wptr_q;
  logic [4:0] timer_secu_q;
  logic [4:0] timer_retn_q;

  logic wr_rsv_cngs, rd_rsv_cngs, pick_rsv_cngs;
  logic pick_retn_done, any_rsv_ack;
  logic pick_rdptr_done, pick_wdptr_done, pick_secu_done;
  logic start_new_forbid;
  logic ban_hrp, ban_mrp, ban_hwp, ban_mwp, ban_h2ms, ban_m2hs;

  assign pick_pulse = done_pulse[0] | done_pulse[1];
  assign pick_done = (done_q[0] & {8{wr_act_q}}) | (done_q[1] & {8{rd_act_q}});
  assign wr_rsv_cngs = |(rsv_req_q[0] & rsv_ack_q[1]);
  assign rd_rsv_cngs = |(rsv_req_q[1] & rsv_ack_q[0]);
  assign pick_rsv_cngs = (wr_act_q & wr_rsv_cngs) | (rd_act_q & rd_rsv_cngs);
  assign pick_retn_done = (wr_act_q & (done_q[0][6] | done_q[0][7]))
                        | (rd_act_q & (done_q[1][6] | done_q[1][7]));
  assign any_rsv_ack = (wr_act_q & (|rsv_ack_q[0]))
                     | (rd_act_q & (|rsv_ack_q[1]));
  assign pick_rdptr_done = (wr_act_q & side_rdptr_done[0])
                         | (rd_act_q & side_rdptr_done[1]);
  assign pick_wdptr_done = (wr_act_q & side_wdptr_done[0])
                         | (rd_act_q & side_wdptr_done[1]);
  assign pick_secu_done = (wr_act_q & side_secu_done[0])
                        | (rd_act_q & side_secu_done[1]);
  assign start_new_forbid = start_tseq_full | vckerr_tseq_full
                          | (start_ldma_busy & ((mode_q == M_WDMA) | (mode_q == M_CDMA)))
                          | (start_wcdma_busy & (mode_q == M_LDMA));

  assign ban_hrp = (wr_act_q & lock_q[1][0]) | (rd_act_q & lock_q[0][0])
                 | (xptr_any_full & ~(lock_q[0][0] | lock_q[1][0]));
  assign ban_mrp = (wr_act_q & lock_q[1][1]) | (rd_act_q & lock_q[0][1])
                 | (xptr_any_full & ~(lock_q[0][1] | lock_q[1][1]));
  assign ban_hwp = (wr_act_q & lock_q[1][2]) | (rd_act_q & lock_q[0][2])
                 | (xptr_any_full & ~(lock_q[0][2] | lock_q[1][2]));
  assign ban_mwp = (wr_act_q & lock_q[1][3]) | (rd_act_q & lock_q[0][3])
                 | (xptr_any_full & ~(lock_q[0][3] | lock_q[1][3]));
  assign ban_h2ms = (wr_act_q & lock_q[1][4]) | (rd_act_q & lock_q[0][4]);
  assign ban_m2hs = (wr_act_q & lock_q[1][5]) | (rd_act_q & lock_q[0][5]);

  assign push_bits[0] = ~h_rdptr_tseq_full & req_q[0];
  assign push_bits[1] = ~m_rdptr_tseq_full & req_q[1];
  assign push_bits[2] = ~h_wdptr_tseq_full & req_q[2];
  assign push_bits[3] = ~m_wdptr_tseq_full & req_q[3];
  assign push_bits[4] = ~h2m_secu_tseq_full & req_q[4];
  assign push_bits[5] = ~m2h_secu_tseq_full & req_q[5];
  assign push_bits[6] = ~retn_tseq_full & req_q[6];
  assign push_bits[7] = ~retn_tseq_full & req_q[7];

  assign h_rdptr_tseq_push = push_bits[0];
  assign m_rdptr_tseq_push = push_bits[1];
  assign h_wdptr_tseq_push = push_bits[2];
  assign m_wdptr_tseq_push = push_bits[3];
  assign h2m_secu_tseq_push = push_bits[4];
  assign m2h_secu_tseq_push = push_bits[5];
  assign retn_tseq_push = push_bits[6] | push_bits[7];

  always_comb begin
    req_d = 8'h00;
    req_d[0] = (st_d == ST_RDPTR) & sel_hrp & ~pick_pulse[0] & ~pick_done[0] & ~ban_hrp;
    req_d[1] = (st_d == ST_RDPTR) & sel_mrp & ~pick_pulse[1] & ~pick_done[1] & ~ban_mrp;
    req_d[2] = (st_d == ST_WDPTR) & sel_hwp & ~ban_hwp;
    req_d[3] = (st_d == ST_WDPTR) & sel_mwp & ~ban_mwp;
    req_d[4] = (st_d == ST_SECU) & sel_h2ms & ~pick_pulse[4] & ~pick_done[4] & ~ban_h2ms;
    req_d[5] = (st_d == ST_SECU) & sel_m2hs & ~pick_pulse[5] & ~pick_done[5] & ~ban_m2hs;
    req_d[6] = (st_d == ST_RETN) & sel_h2mr;
    req_d[7] = (st_d == ST_RETN) & sel_m2hr;
  end
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) req_q <= 8'h00;
    else req_q <= req_d;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      start_tseq_push_d <= 1'b0;
    end else if (st_q != ST_IDLE) begin
      start_tseq_push_d <= start_tseq_push;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) lc_retn_en_q <= 1'b0;
    else if (st_q == ST_ARB) lc_retn_en_q <= csr_descr_retn_en;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      st_q <= ST_IDLE;
      wr_act_q <= 1'b0;
      rd_act_q <= 1'b0;
      turn_q <= 1'b0;
      ctrl_id_q <= 7'h00;
      mode_q <= 2'h0;
      vckerr_q <= 1'b0;
      ccsq_off_q <= 1'b0;
      wr_rsv_set_q <= 1'b0;
      rd_rsv_set_q <= 1'b0;
    end else begin
      st_q <= st_d;
      wr_act_q <= wr_act_d;
      rd_act_q <= rd_act_d;
      turn_q <= turn_d;
      ctrl_id_q <= ctrl_id_d;
      mode_q <= mode_d;
      vckerr_q <= vckerr_d;
      ccsq_off_q <= ccsq_off_d;
      wr_rsv_set_q <= wr_rsv_set_d;
      rd_rsv_set_q <= rd_rsv_set_d;
    end
  end

  always_comb begin
    st_d = st_q;
    wr_act_d = wr_act_q;
    rd_act_d = rd_act_q;
    turn_d = turn_q;
    ctrl_id_d = ctrl_id_q;
    mode_d = mode_q;
    vckerr_d = vckerr_q;
    ccsq_off_d = ccsq_off_q;
    wr_rsv_set_d = 1'b0;
    rd_rsv_set_d = 1'b0;
    case (st_q)
      ST_IDLE: begin
        if (nvmwr_descr_vld | nvmrd_descr_vld) begin
          if (nvmwr_descr_vld & nvmrd_descr_vld) begin
            wr_act_d = ~turn_q;
            rd_act_d = turn_q;
            turn_d = ~turn_q;
            ctrl_id_d = turn_q ? dws_raw[1][30:24] : dws_raw[0][30:24];
            mode_d = turn_q ? dws_raw[1][5:4] : dws_raw[0][5:4];
            vckerr_d = turn_q ? nvmrd_descr_vckerr : nvmwr_descr_vckerr;
            ccsq_off_d = turn_q ? dws_raw[1][8+32] : dws_raw[0][8+32];
          end else begin
            wr_act_d = nvmwr_descr_vld;
            rd_act_d = nvmrd_descr_vld;
            turn_d = nvmwr_descr_vld;
            ctrl_id_d = nvmwr_descr_vld ? dws_raw[0][30:24] : dws_raw[1][30:24];
            mode_d = nvmwr_descr_vld ? dws_raw[0][5:4] : dws_raw[1][5:4];
            vckerr_d = nvmwr_descr_vld ? nvmwr_descr_vckerr : nvmrd_descr_vckerr;
            ccsq_off_d = nvmwr_descr_vld ? dws_raw[0][8+32] : dws_raw[1][8+32];
          end
          st_d = ST_ARB;
        end
      end
      ST_ARB: begin
        if (!pick_retn_done) begin
          if (timer_start_q == 5'd16) st_d = ST_IDLE;
          else if (start_new_forbid) st_d = ST_ARB;
          else st_d = ST_RETN;
        end else if (!any_rsv_ack) begin
          if (pick_rsv_cngs) begin
            st_d = (timer_start_q == 5'd16) ? ST_IDLE : ST_ARB;
            wr_rsv_set_d = 1'b0;
            rd_rsv_set_d = 1'b0;
          end else begin
            wr_rsv_set_d = wr_act_q;
            rd_rsv_set_d = rd_act_q;
            st_d = ST_RDPTR;
          end
        end else if (!pick_rdptr_done) begin
          st_d = ST_RDPTR;
        end else if (!pick_wdptr_done) begin
          st_d = ST_WDPTR;
        end else if (!pick_secu_done) begin
          st_d = ST_SECU;
        end else begin
          st_d = ST_DONE;
        end
      end
      ST_RETN: begin
        if ((timer_retn_q < 5'd15) | (~retn_tseq_full)) begin
          case (mode_q)
            M_WDMA, M_LDMA: begin
              if (pick_pulse[6]) begin
                st_d = vckerr_q ? ST_DONE : (pick_rsv_cngs ? ST_ARB : ST_RDPTR);
                wr_rsv_set_d = ~(vckerr_q | wr_rsv_cngs) & wr_act_q;
                rd_rsv_set_d = ~(vckerr_q | rd_rsv_cngs) & rd_act_q;
              end
            end
            M_RDMA, M_CDMA: begin
              if (pick_pulse[7]) begin
                st_d = vckerr_q ? ST_DONE : (pick_rsv_cngs ? ST_ARB : ST_RDPTR);
                wr_rsv_set_d = ~(vckerr_q | wr_rsv_cngs) & wr_act_q;
                rd_rsv_set_d = ~(vckerr_q | rd_rsv_cngs) & rd_act_q;
              end
            end
            default: st_d = ST_RETN;
          endcase
        end else begin
          st_d = ST_IDLE;
        end
      end
      ST_RDPTR: begin
        if (timer_rptr_q < 5'd9) begin
          case (mode_q)
            M_WDMA: if (pick_pulse[0]) st_d = ST_WDPTR;
            M_RDMA, M_LDMA: if (pick_pulse[1]) st_d = ST_WDPTR;
            M_CDMA: begin
              if ((wr_act_q & done_q[0][0] & done_q[0][1])
                | (rd_act_q & done_q[1][0] & done_q[1][1]))
                st_d = ST_SECU;
            end
            default: st_d = ST_RDPTR;
          endcase
        end else begin
          st_d = ST_IDLE;
        end
      end
      ST_WDPTR: begin
        if (timer_wptr_q < 5'd9) begin
          case (mode_q)
            M_WDMA, M_LDMA: if (pick_pulse[3]) st_d = ST_SECU;
            M_RDMA: if (pick_pulse[2]) st_d = ST_SECU;
            default: st_d = ST_WDPTR;
          endcase
        end else begin
          st_d = ST_IDLE;
        end
      end
      ST_SECU: begin
        if (timer_secu_q < 5'd15) begin
          case (mode_q)
            M_WDMA: if (pick_pulse[4]) st_d = ST_DONE;
            M_RDMA: if (pick_pulse[5]) st_d = ST_DONE;
            M_LDMA, M_CDMA: begin
              if ((wr_act_q & done_q[0][4] & done_q[0][5])
                | (rd_act_q & done_q[1][4] & done_q[1][5]))
                st_d = ST_DONE;
            end
            default: st_d = ST_SECU;
          endcase
        end else begin
          st_d = ST_IDLE;
        end
      end
      ST_DONE: begin
        st_d = ST_IDLE;
      end
      ST_VCHK: begin
        st_d = ST_VCHK;
      end
      default: begin
        st_d = st_q;
      end
    endcase
  end

  assign nvmwr_descr_rdy = (st_q == ST_DONE) & wr_act_q;
  assign nvmrd_descr_rdy = (st_q == ST_DONE) & rd_act_q;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      timer_start_q <= 5'h0;
      timer_rptr_q <= 5'h0;
      timer_wptr_q <= 5'h0;
      timer_secu_q <= 5'h0;
      timer_retn_q <= 5'h0;
    end else begin
      if (st_q == ST_ARB) timer_start_q <= timer_start_q + 1'b1;
      else timer_start_q <= 5'h0;
      if ((st_d == ST_IDLE) | push_bits[0] | push_bits[1]) timer_rptr_q <= 5'h0;
      else if (st_q == ST_RDPTR) timer_rptr_q <= timer_rptr_q + 1'b1;
      if ((st_d == ST_IDLE) | push_bits[2] | push_bits[3]) timer_wptr_q <= 5'h0;
      else if (st_q == ST_WDPTR) timer_wptr_q <= timer_wptr_q + 1'b1;
      if ((st_d == ST_IDLE) | push_bits[4] | push_bits[5]) timer_secu_q <= 5'h0;
      else if (st_q == ST_SECU) timer_secu_q <= timer_secu_q + 1'b1;
      if ((st_d == ST_IDLE) | push_bits[6] | push_bits[7]) timer_retn_q <= 5'h0;
      else if (st_q == ST_RETN) timer_retn_q <= timer_retn_q + 1'b1;
    end
  end

  always_comb begin
    case (mode_q)
      M_WDMA: rsv_pattern = 6'b011001;
      M_RDMA: rsv_pattern = 6'b100110;
      M_LDMA: rsv_pattern = 6'b111100;
      M_CDMA: rsv_pattern = 6'b110101;
      default: rsv_pattern = rsv_req_q[0];
    endcase
  end

  genvar s;
  generate
    for (s = 0; s < 2; s = s + 1) begin : G_SIDE
      dma_descr_t descr;
      dmacid_t dmaid;
      dmacid_t wr_id;
      logic [3:0] lbas_map;
      logic [2:0] lba_idx;
      logic [4:0] lba_off;
      logic [15:0] sz_dw2lba;
      logic ualgn_lba;
      logic trans_fragm;
      logic [31:0] trans_1based;
      logic fmt_xor;
      logic [3:0] mps_side;
      logic [7:0] sgls_side;
      logic [1:0] in_mode;
      logic act_side;
      logic [5:0] done_for_ack;
      logic [5:0] lock_set_vec;
      logic rsv_set_side;

      dptr_tseq_head_t hp_h, hp_m, wp_h, wp_m;
      dptr_tseq_datal_t h_dlo, m_rp_dlo, m_wp_dlo;
      dptr_tseq_datah_t h_dhi;
      dptr_tseq_meta_t h_meta;
      secu_tseq_head_t sh_h, sh_m;
      secu_tseq_slba_t sec_slba;
      secu_tseq_e2ec_t sec_pi0;
      secu_tseq_lbstm_t sec_pi1;
      secu_tseq_lbt_t sec_pi2;
      secu_tseq_elbt_t sec_pi3;
      secu_tseq_elbat_t sec_pi4;
      retn_tseq_head_t ret_head;
      retn_tseq_body_t ret_body;

      logic [DPTR_TSEQW-1:0] rp_h_lanes [0:3];
      logic [DPTR_TSEQW-1:0] rp_m_lanes [0:1];
      logic [DPTR_TSEQW-1:0] wp_h_lanes [0:3];
      logic [DPTR_TSEQW-1:0] wp_m_lanes [0:1];
      logic [SECU_TSEQW-1:0] sh_lanes [0:7];
      logic [SECU_TSEQW-1:0] sm_lanes [0:7];
      logic [RETN_TSEQW-1:0] rh_lanes [0:1];
      logic [RETN_TSEQW-1:0] rm_lanes [0:1];

      assign descr = dws_raw[s];
      assign dmaid = cid_raw[s];
      assign wr_id = cid_raw[0];
      assign in_mode = descr.dw0.mode;
      assign act_side = (s == 0) ? wr_act_q : rd_act_q;
      assign mps_side = (s == 0) ? ctrl_mps_q[0] : ctrl_mps_q[1];
      assign sgls_side = (s == 0) ? ctrl_sgls_q[0] : ctrl_sgls_q[1];
      assign rsv_set_side = (s == 0) ? wr_rsv_set_q : rd_rsv_set_q;

      assign lbas_map[0] = (descr.dw0.lbas_log2 == 3'd0);
      assign lbas_map[1] = (descr.dw0.lbas_log2 == 3'd1);
      assign lbas_map[2] = (descr.dw0.lbas_log2 == 3'd2);
      assign lbas_map[3] = (descr.dw0.lbas_log2 == 3'd3);
      assign lba_idx = (descr.dw0.lbas_log2 > 3'd3) ? 3'd3 : descr.dw0.lbas_log2;
      assign lba_off = {2'b00, lba_idx} + 5'd7;
      assign sz_dw2lba = descr.dw12.trans_size[lba_off +: 16];
      assign ualgn_lba = (lbas_map[0] & ~(&descr.dw12.trans_size[6:0]))
                       | (lbas_map[1] & ~(&descr.dw12.trans_size[7:0]))
                       | (lbas_map[2] & ~(&descr.dw12.trans_size[8:0]))
                       | (lbas_map[3] & ~(&descr.dw12.trans_size[9:0]));
      assign trans_fragm = descr.dw0.trans_size_ctrl & ualgn_lba;
      assign trans_1based = (descr.dw0.trans_size_ctrl & ~ualgn_lba)
                          ? ({16'h0, sz_dw2lba} + 32'd1)
                          : ({6'h0, descr.dw12.trans_size[25:0]} + 32'd1);
      assign fmt_xor = descr.dw2.e2e_prot_fmt[1] ^ descr.dw2.e2e_prot_fmt[0];

      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) ms_eq_q[s] <= 1'b0;
        else if (start_tseq_push)
          ms_eq_q[s] <= ((~fmt_xor) & (descr.dw0.md_size == 3'h0))
                      | (fmt_xor & (descr.dw0.md_size == 3'h1));
      end
      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) src_md_q[s] <= 1'b0;
        else if (start_tseq_push_d)
          src_md_q[s] <= descr.dw0.md_true & ~trans_fragm
            & ~((((descr.dw0.mode == M_WDMA) & descr.dw13.prinfo[3] & descr.dw0.pi_en)
               | ((descr.dw0.mode == M_LDMA) & descr.dw0.copyw_pi_en
                  & descr.dw13.copyw_pract & ~descr.dw0.pi_en))
               & ms_eq_q[s]);
      end
      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) dst_md_q[s] <= 1'b0;
        else if (start_tseq_push_d)
          dst_md_q[s] <= descr.dw0.md_true & ~trans_fragm
            & ~((((descr.dw0.mode == M_RDMA) & descr.dw13.prinfo[3] & descr.dw0.pi_en)
               | ((descr.dw0.mode == M_LDMA) & descr.dw0.pi_en
                  & descr.dw13.prinfo[3] & ~descr.dw0.copyw_pi_en))
               & ms_eq_q[s]);
      end

      always_comb begin
        hp_h.rsv_c1 = 1'b0;
        hp_h.ctrl_id = descr.dw0.ctrl_id;
        hp_h.vrf_intchk_en = 1'b0;
        hp_h.vrf_xhost_ban = 1'b0;
        hp_h.mptr_sgl_true = descr.dw0.mptr_sgl_true;
        hp_h.mptr_true = descr.dw0.h_dptr_true & descr.dw0.md_true & descr.dw0.mptr_true;
        hp_h.sgl_true = descr.dw0.sgl_true;
        hp_h.dptr_true = descr.dw0.h_dptr_true;
        hp_h.rsv_b1 = 1'b0;
        hp_h.md_size = descr.dw0.md_size;
        hp_h.rsv_a1 = 1'b0;
        hp_h.lbas_log2 = descr.dw0.lbas_log2;
        hp_h.size_type = trans_fragm;
        hp_h.md_true = src_md_q[s];
        hp_h.port_id = descr.dw0.port_id;
        hp_h.from_cmb = descr.dw0.from_cmb;
        hp_h.mps = mps_side;
        hp_h.sgls_rdc = sgls_side;
        hp_h.num = trans_1based;
        hp_h.seqt = `D_NVMC_DMA_COMNT_HEAD;
        hp_h.dmacid = dmaid;
        hp_m = hp_h;
        hp_m.mptr_sgl_true = 1'b0;
        hp_m.mptr_true = 1'b0;
        hp_m.sgl_true = 1'b0;
        hp_m.dptr_true = 1'b0;
        wp_h = hp_h;
        wp_h.md_true = dst_md_q[s];
        wp_m = wp_h;
        wp_m.mptr_sgl_true = 1'b0;
        wp_m.mptr_true = 1'b0;
        wp_m.sgl_true = 1'b0;
        wp_m.dptr_true = 1'b0;
      end

      always_comb begin
        h_dlo.rsv_a6 = 6'h0;
        h_dlo.ptr = {descr.dw5, descr.dw4};
        h_dlo.seqt = `D_NVMC_DMA_DPTRT_DATAL;
        h_dlo.dmacid = dmaid;
        h_dhi.rsv_a6 = 6'h0;
        h_dhi.ptr = {descr.dw7, descr.dw6};
        h_dhi.seqt = `D_NVMC_DMA_DPTRT_DATAH;
        h_dhi.dmacid = dmaid;
        h_meta.rsv_a6 = 6'h0;
        h_meta.ptr = {descr.dw15, descr.dw14};
        h_meta.seqt = `D_NVMC_DMA_DPTRT_META;
        h_meta.dmacid = dmaid;
        m_rp_dlo.rsv_a6 = 6'h0;
        m_rp_dlo.ptr = {descr.dw9, descr.dw8};
        m_rp_dlo.seqt = `D_NVMC_DMA_DPTRT_DATAL;
        m_rp_dlo.dmacid = dmaid;
        m_wp_dlo.rsv_a6 = 6'h0;
        m_wp_dlo.ptr = (descr.dw0.mode == M_LDMA)
                     ? {descr.dw5, descr.dw4} : {descr.dw9, descr.dw8};
        m_wp_dlo.seqt = `D_NVMC_DMA_DPTRT_DATAL;
        m_wp_dlo.dmacid = wr_id;
      end

      always_comb begin
        sh_h.rsv_a41 = 41'h0;
        sh_h.is_cmpr = (descr.dw0.mode == M_CDMA);
        sh_h.is_copy = (descr.dw0.mode == M_LDMA);
        sh_h.pract_ms_chg = descr.dw0.md_true & ms_eq_q[s]
          & ((descr.dw0.mode == M_LDMA)
             ? (descr.dw0.copyw_pi_en & descr.dw13.copyw_pract)
             : (descr.dw0.pi_en & descr.dw13.prinfo[3]));
        sh_h.mis_slba_ilbrt = descr.dw13.mis_slba_ilbrt;
        sh_h.pi_loc = descr.dw2.e2e_prot_loc;
        sh_h.pi_fmt = descr.dw2.e2e_prot_fmt;
        sh_h.pi_type = (descr.dw0.mode == M_LDMA)
          ? ({2{descr.dw0.copyw_pi_en}} & descr.dw2.e2e_prot_type)
          : ({2{descr.dw0.pi_en}} & descr.dw2.e2e_prot_type);
        sh_h.cryp_sm4 = descr.dw9.m_cryp_sm4;
        sh_h.cryp_aes = descr.dw9.m_cryp_aes;
        sh_h.cryp_type = descr.dw9.m_cryp_type;
        sh_h.cryp_mode = descr.dw9.m_cryp_mode;
        sh_h.cryp_key = descr.dw9.m_cryp_key;
        sh_h.seqt = `D_NVMC_DMA_COMNT_HEAD;
        sh_h.dmacid = dmaid;
        sh_m = sh_h;
        sh_m.pract_ms_chg = descr.dw0.md_true & ms_eq_q[s]
          & descr.dw0.pi_en & descr.dw13.prinfo[3];
        sh_m.pi_type = {2{descr.dw0.pi_en}} & descr.dw2.e2e_prot_type;

        sec_slba.slba = {descr.dw11, descr.dw10};
        sec_slba.seqt = `D_NVMC_DMA_SECUT_SLBA;
        sec_slba.dmacid = dmaid;
        sec_pi0.rsv_a16 = 16'h0;
        sec_pi0.copy_elbatm = descr.dw1.copy_elbatm;
        sec_pi0.pi_dw13 = descr.dw13;
        sec_pi0.seqt = `D_NVMC_DMA_SECUT_E2EC;
        sec_pi0.dmacid = dmaid;
        sec_pi1.pi_dw17 = descr.dw17;
        sec_pi1.pi_dw16 = descr.dw16;
        sec_pi1.seqt = `D_NVMC_DMA_SECUT_LBSTM;
        sec_pi1.dmacid = dmaid;
        sec_pi2.pi_dw19 = descr.dw19;
        sec_pi2.pi_dw18 = descr.dw18;
        sec_pi2.seqt = `D_NVMC_DMA_SECUT_LBT;
        sec_pi2.dmacid = dmaid;
        sec_pi3.pi_dw21 = descr.dw21;
        sec_pi3.pi_dw20 = descr.dw20;
        sec_pi3.seqt = `D_NVMC_DMA_SECUT_ELBT;
        sec_pi3.dmacid = dmaid;
        sec_pi4.pi_dw23 = descr.dw23;
        sec_pi4.pi_dw22 = descr.dw22;
        sec_pi4.seqt = `D_NVMC_DMA_SECUT_ELBAT;
        sec_pi4.dmacid = dmaid;
      end

      always_comb begin
        ret_head.port_id = descr.dw0.port_id;
        ret_head.ctrl_id = descr.dw0.ctrl_id;
        ret_head.rsv_a1 = 1'b0;
        ret_head.opr_mode = descr.dw0.mode;
        ret_head.is_nvmrd = (s == 0) ? 1'b0 : 1'b1;
        ret_head.hww_en = (s == 0) ? dmaid.fch_hwb : 1'b0;
        ret_head.descr_retn_en = lc_retn_en_q;
        ret_head.gen_err_cmpl = 1'b0;
        ret_head.gen_succ_cmpl = descr.dw0.gen_succ_cmpl;
        ret_head.phy_cqid = descr.dw3.phy_cqid;
        ret_head.phy_sqid = descr.dw3.phy_sqid;
        ret_head.logi_sqid = descr.dw3.logi_sqid;
        ret_head.nvme_cid = descr.dw2.nvme_cid;
        ret_head.seqt = `D_NVMC_DMA_COMNT_HEAD;
        ret_head.dmacid = dmaid;
        ret_body.fch_idx = {{(16-FCH_IDW){1'b0}}, fidx_raw[s]};
        ret_body.descr_addr = addr_raw[s][47:0];
        ret_body.seqt = `D_NVMC_DMA_RETNT_BODY;
        ret_body.dmacid = dmaid;
      end

      assign rp_h_lanes[0] = hp_h;
      assign rp_h_lanes[1] = h_dlo;
      assign rp_h_lanes[2] = h_dhi;
      assign rp_h_lanes[3] = h_meta;
      assign rp_m_lanes[0] = hp_m;
      assign rp_m_lanes[1] = m_rp_dlo;
      assign wp_h_lanes[0] = wp_h;
      assign wp_h_lanes[1] = h_dlo;
      assign wp_h_lanes[2] = h_dhi;
      assign wp_h_lanes[3] = h_meta;
      assign wp_m_lanes[0] = wp_m;
      assign wp_m_lanes[1] = m_wp_dlo;
      assign sh_lanes[0] = sh_h;
      assign sh_lanes[1] = sec_slba;
      assign sh_lanes[2] = sec_pi0;
      assign sh_lanes[3] = sec_pi1;
      assign sh_lanes[4] = sec_pi2;
      assign sh_lanes[5] = sec_pi3;
      assign sh_lanes[6] = sec_pi4;
      assign sh_lanes[7] = sh_h;
      assign sm_lanes[0] = sh_m;
      assign sm_lanes[1] = sec_slba;
      assign sm_lanes[2] = sec_pi0;
      assign sm_lanes[3] = sec_pi1;
      assign sm_lanes[4] = sec_pi2;
      assign sm_lanes[5] = sec_pi3;
      assign sm_lanes[6] = sec_pi4;
      assign sm_lanes[7] = sh_m;
      assign rh_lanes[0] = ret_head;
      assign rh_lanes[1] = ret_body;
      assign rm_lanes[0] = ret_head;
      assign rm_lanes[1] = ret_body;

      assign rp_h_word[s] = rp_h_lanes[cnt_hrp_q[s]];
      assign rp_m_word[s] = rp_m_lanes[cnt_mrp_q[s]];
      assign wp_h_word[s] = wp_h_lanes[cnt_hwp_q[s]];
      assign wp_m_word[s] = wp_m_lanes[cnt_mwp_q[s]];
      assign sh_word[s] = sh_lanes[cnt_h2ms_q[s]];
      assign sm_word[s] = sm_lanes[cnt_m2hs_q[s]];
      assign rh_word[s] = rh_lanes[cnt_h2mr_q[s]];
      assign rm_word[s] = rm_lanes[cnt_m2hr_q[s]];

      assign done_pulse[s][0] = push_bits[0] & act_side & (cnt_hrp_q[s] == 2'd3);
      assign done_pulse[s][1] = push_bits[1] & act_side & (cnt_mrp_q[s] == 1'b1);
      assign done_pulse[s][2] = push_bits[2] & act_side & (cnt_hwp_q[s] == 2'd3);
      assign done_pulse[s][3] = push_bits[3] & act_side & (cnt_mwp_q[s] == 1'b1);
      assign done_pulse[s][4] = push_bits[4] & act_side & (cnt_h2ms_q[s] == 3'd6);
      assign done_pulse[s][5] = push_bits[5] & act_side & (cnt_m2hs_q[s] == 3'd6);
      assign done_pulse[s][6] = push_bits[6] & act_side & (cnt_h2mr_q[s] == 1'b1);
      assign done_pulse[s][7] = push_bits[7] & act_side & (cnt_m2hr_q[s] == 1'b1);

      assign side_rdptr_done[s] = (in_mode != M_CDMA)
        ? (done_q[s][0] | done_q[s][1]) : (done_q[s][0] & done_q[s][1]);
      assign side_wdptr_done[s] = (in_mode != M_CDMA)
        ? (done_q[s][2] | done_q[s][3]) : 1'b1;
      assign side_secu_done[s] = (~in_mode[1])
        ? (done_q[s][4] | done_q[s][5]) : (done_q[s][4] & done_q[s][5]);

      assign lock_set_vec[0] = push_bits[0] & act_side & (cnt_hrp_q[s] == 2'd0);
      assign lock_set_vec[1] = push_bits[1] & act_side & (cnt_mrp_q[s] == 1'b0);
      assign lock_set_vec[2] = push_bits[2] & act_side & (cnt_hwp_q[s] == 2'd0);
      assign lock_set_vec[3] = push_bits[3] & act_side & (cnt_mwp_q[s] == 1'b0);
      assign lock_set_vec[4] = push_bits[4] & act_side & (cnt_h2ms_q[s] == 3'd0);
      assign lock_set_vec[5] = push_bits[5] & act_side & (cnt_m2hs_q[s] == 3'd0);
      assign done_for_ack = {done_pulse[s][5], done_pulse[s][4], done_pulse[s][3],
                             done_pulse[s][1], done_pulse[s][2], done_pulse[s][0]};

      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
          cnt_hrp_q[s] <= 2'd0;
          cnt_mrp_q[s] <= 1'b0;
          cnt_hwp_q[s] <= 2'd0;
          cnt_mwp_q[s] <= 1'b0;
          cnt_h2ms_q[s] <= 3'd0;
          cnt_m2hs_q[s] <= 3'd0;
          cnt_h2mr_q[s] <= 1'b0;
          cnt_m2hr_q[s] <= 1'b0;
        end else if ((st_d == ST_DONE) & act_side) begin
          cnt_hrp_q[s] <= 2'd0;
          cnt_mrp_q[s] <= 1'b0;
          cnt_hwp_q[s] <= 2'd0;
          cnt_mwp_q[s] <= 1'b0;
          cnt_h2ms_q[s] <= 3'd0;
          cnt_m2hs_q[s] <= 3'd0;
          cnt_h2mr_q[s] <= 1'b0;
          cnt_m2hr_q[s] <= 1'b0;
        end else begin
          if (push_bits[0] & act_side) cnt_hrp_q[s] <= cnt_hrp_q[s] + 1'b1;
          if (push_bits[1] & act_side) cnt_mrp_q[s] <= cnt_mrp_q[s] + 1'b1;
          if (push_bits[2] & act_side) cnt_hwp_q[s] <= cnt_hwp_q[s] + 1'b1;
          if (push_bits[3] & act_side) cnt_mwp_q[s] <= cnt_mwp_q[s] + 1'b1;
          if (push_bits[4] & act_side) cnt_h2ms_q[s] <= cnt_h2ms_q[s] + 1'b1;
          if (push_bits[5] & act_side) cnt_m2hs_q[s] <= cnt_m2hs_q[s] + 1'b1;
          if (push_bits[6] & act_side) cnt_h2mr_q[s] <= cnt_h2mr_q[s] + 1'b1;
          if (push_bits[7] & act_side) cnt_m2hr_q[s] <= cnt_m2hr_q[s] + 1'b1;
        end
      end

      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) done_q[s] <= 8'h00;
        else if ((st_d == ST_DONE) & act_side) done_q[s] <= 8'h00;
        else done_q[s] <= done_q[s] | done_pulse[s];
      end
      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) lock_q[s] <= 6'h00;
        else lock_q[s] <= (lock_q[s] & ~done_pulse[s][5:0]) | lock_set_vec;
      end

      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
          rsv_req_q[s] <= 6'h0;
          rsv_ack_q[s] <= 6'h0;
        end else begin
          if (start_tseq_push & act_side) rsv_req_q[s] <= rsv_pattern;
          if (rsv_set_side) rsv_ack_q[s] <= rsv_req_q[s];
          else rsv_ack_q[s] <= rsv_ack_q[s] & ~done_for_ack;
        end
      end
    end
  endgenerate

  assign h_rdptr_tseq_din = ({DPTR_TSEQW{wr_act_q}} & rp_h_word[0])
                          | ({DPTR_TSEQW{rd_act_q}} & rp_h_word[1]);
  assign m_rdptr_tseq_din = ({DPTR_TSEQW{wr_act_q}} & rp_m_word[0])
                          | ({DPTR_TSEQW{rd_act_q}} & rp_m_word[1]);
  assign h_wdptr_tseq_din = ({DPTR_TSEQW{wr_act_q}} & wp_h_word[0])
                          | ({DPTR_TSEQW{rd_act_q}} & wp_h_word[1]);
  assign m_wdptr_tseq_din = ({DPTR_TSEQW{wr_act_q}} & wp_m_word[0])
                          | ({DPTR_TSEQW{rd_act_q}} & wp_m_word[1]);
  assign h2m_secu_tseq_din = ({SECU_TSEQW{wr_act_q}} & sh_word[0])
                           | ({SECU_TSEQW{rd_act_q}} & sh_word[1]);
  assign m2h_secu_tseq_din = ({SECU_TSEQW{wr_act_q}} & sm_word[0])
                           | ({SECU_TSEQW{rd_act_q}} & sm_word[1]);
  assign h2m_retn_tseq_din = ({RETN_TSEQW{wr_act_q}} & rh_word[0])
                           | ({RETN_TSEQW{rd_act_q}} & rh_word[1]);
  assign m2h_retn_tseq_din = ({RETN_TSEQW{wr_act_q}} & rm_word[0])
                           | ({RETN_TSEQW{rd_act_q}} & rm_word[1]);
  assign retn_tseq_din = sel_m2hr ? m2h_retn_tseq_din : h2m_retn_tseq_din;
  assign retn_head_view = retn_tseq_din;

  assign start_tseq_push = retn_tseq_push
                         & (retn_head_view.seqt == `D_NVMC_DMA_COMNT_HEAD);
  always_comb begin
    start_pkt.dmacid = retn_head_view.dmacid;
    start_pkt.opr_mode = mode_q;
    start_pkt.phy_sqid = {8'h0, retn_head_view.phy_sqid};
    start_pkt.is_adm_cmd = ~(|retn_head_view.logi_sqid);
    start_pkt.ctrl_id = retn_head_view.ctrl_id;
    start_pkt.ccsq_chk_off = ccsq_off_q;
    start_pkt.vld_chk_err = vckerr_q;
  end
  assign start_tseq_din = start_pkt;

  always_comb begin
    vck_pkt.dmacid = rd_act_q ? cid_raw[1] : cid_raw[0];
    vck_pkt.info.rsv = 1'b1;
  end
  assign vckerr_tseq_din = vck_pkt;
  assign vckerr_tseq_push = 1'b0;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      start_onsite_push[0] <= 1'b0;
    end else if (nvmwr_descr_vld | nvmrd_descr_vld) begin
      case (mode_q)
        M_WDMA:  start_onsite_push[0] <= h_rdptr_tseq_push
                  & (h_rdptr_tseq_din[CID_W+:4] == `D_NVMC_DMA_COMNT_HEAD);
        M_RDMA:  start_onsite_push[0] <= m_rdptr_tseq_push
                  & (m_rdptr_tseq_din[CID_W+:4] == `D_NVMC_DMA_COMNT_HEAD);
        M_LDMA:  start_onsite_push[0] <= m_rdptr_tseq_push
                  & (m_rdptr_tseq_din[CID_W+:4] == `D_NVMC_DMA_COMNT_HEAD);
        M_CDMA:  start_onsite_push[0] <= m_rdptr_tseq_push
                  & (m_rdptr_tseq_din[CID_W+:4] == `D_NVMC_DMA_COMNT_HEAD);
        default: start_onsite_push[0] <= 1'b0;
      endcase
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      start_onsite_push[1] <= 1'b0;
    end else if (nvmwr_descr_vld | nvmrd_descr_vld) begin
      case (mode_q)
        M_WDMA:  start_onsite_push[1] <= m_wdptr_tseq_push
                  & (m_wdptr_tseq_din[CID_W+:4] == `D_NVMC_DMA_COMNT_HEAD);
        M_RDMA:  start_onsite_push[1] <= h_wdptr_tseq_push
                  & (h_wdptr_tseq_din[CID_W+:4] == `D_NVMC_DMA_COMNT_HEAD);
        M_LDMA:  start_onsite_push[1] <= m_wdptr_tseq_push
                  & (m_wdptr_tseq_din[CID_W+:4] == `D_NVMC_DMA_COMNT_HEAD);
        M_CDMA:  start_onsite_push[1] <= h_rdptr_tseq_push
                  & (h_rdptr_tseq_din[CID_W+:4] == `D_NVMC_DMA_COMNT_HEAD);
        default: start_onsite_push[1] <= 1'b0;
      endcase
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      start_onsite_cid[0] <= {CID_W{1'b0}};
    end else if (nvmwr_descr_vld | nvmrd_descr_vld
               | req_q[0] | req_q[1]) begin
      case (mode_q)
        M_WDMA:  start_onsite_cid[0] <= h_rdptr_tseq_din[CID_W-1:0];
        M_RDMA:  start_onsite_cid[0] <= m_rdptr_tseq_din[CID_W-1:0];
        M_LDMA:  start_onsite_cid[0] <= m_rdptr_tseq_din[CID_W-1:0];
        M_CDMA:  start_onsite_cid[0] <= m_rdptr_tseq_din[CID_W-1:0];
        default: start_onsite_cid[0] <= {CID_W{1'b0}};
      endcase
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      start_onsite_cid[1] <= {CID_W{1'b0}};
    end else if (nvmwr_descr_vld | nvmrd_descr_vld
               | req_q[0] | req_q[2] | req_q[3]) begin
      case (mode_q)
        M_WDMA:  start_onsite_cid[1] <= m_wdptr_tseq_din[CID_W-1:0];
        M_RDMA:  start_onsite_cid[1] <= h_wdptr_tseq_din[CID_W-1:0];
        M_LDMA:  start_onsite_cid[1] <= m_wdptr_tseq_din[CID_W-1:0];
        M_CDMA:  start_onsite_cid[1] <= h_rdptr_tseq_din[CID_W-1:0];
        default: start_onsite_cid[1] <= {CID_W{1'b0}};
      endcase
    end
  end

  genvar gi;
  generate
    for (gi = 0; gi < (CTRL_NUM/16); gi = gi + 1) begin : G_SCFG_BANK
      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
          mps_bank_q[gi] <= 4'h0;
          sgls_bank_q[gi] <= 8'h0;
        end else if (start_tseq_push) begin
          mps_bank_q[gi] <= ctrlx_scfg_mps[{gi[CTRL_NUM_W-4-1:0], ctrl_id_q[3:0]}];
          sgls_bank_q[gi] <= ctrlx_scfg_sgls8b[{gi[CTRL_NUM_W-4-1:0], ctrl_id_q[3:0]}];
        end
      end
    end
  endgenerate

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ctrl_mps_q[0] <= 4'h0;
      ctrl_sgls_q[0] <= 8'h0;
      ctrl_mps_q[1] <= 4'h0;
      ctrl_sgls_q[1] <= 8'h0;
    end else if (start_tseq_push_d) begin
      if (wr_act_q) begin
        ctrl_mps_q[0] <= mps_bank_q[ctrl_id_q[CTRL_NUM_W-1:4]];
        ctrl_sgls_q[0] <= sgls_bank_q[ctrl_id_q[CTRL_NUM_W-1:4]];
      end
      if (rd_act_q) begin
        ctrl_mps_q[1] <= mps_bank_q[ctrl_id_q[CTRL_NUM_W-1:4]];
        ctrl_sgls_q[1] <= sgls_bank_q[ctrl_id_q[CTRL_NUM_W-1:4]];
      end
    end
  end

endmodule
