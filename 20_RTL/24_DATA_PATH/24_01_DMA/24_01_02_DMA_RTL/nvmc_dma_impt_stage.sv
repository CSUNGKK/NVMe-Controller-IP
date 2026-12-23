`include "nvmc_dma_def.svh"

module nvmc_dma_impt_stage #(
  parameter WBUF_TSEQW       = `D_NVMC_DMA_WBUF_TSEQW,
  parameter RBUF_TSEQW       = `D_NVMC_DMA_RBUF_TSEQW,
  parameter CLR_TSEQW        = `D_NVMC_DMA_CLR_TSEQW,
  parameter CID_W            = `D_NVMC_DMA_CID_W
)(
  input  logic [WBUF_TSEQW-1:0] wbuf_tseq_din,
  input  logic [15:0]           wbuf_tseq_lbaidx,
  input  logic [12:0]           wbuf_tseq_lbasz,
  input  logic                  wbuf_tseq_push,
  input  logic                  wbuf_tseq_cnfm,
  input  logic                  rbuf_seg_rls_en,
  input  logic                  rbuf_tseq_full,
  input  logic                  ntv_rbuf_tseq_expect,
  output logic                  wbuf_tseq_full,
  output logic [RBUF_TSEQW-1:0] rbuf_tseq_din,
  output logic                  rbuf_tseq_push,
  output logic                  rbuf_tseq_push_req,
  input  logic                  clk,
  input  logic                  rst_n
);
  `define NVMC_DMA_DEF_STRUCT
`include "nvmc_dma_def.svh"
`undef NVMC_DMA_DEF_STRUCT




  localparam ENTRY_CNT_W = 3;
  localparam SILENCE_CNT_W = 5;

  logic [ENTRY_CNT_W-1:0]     entry_cnt_q;
  wbuf_tseq_head_t            entry_head_q;
  logic [15:0]                entry_lbaidx_q;
  logic [12:0]                entry_lbasz_q;
  logic                       entry_busy_q;
  logic                       hint_pend_q;
  logic                       push_req_q;
  logic [SILENCE_CNT_W-1:0]   silence_cnt_q;
  rbuf_tseq_head_t            head_d;
  clr_tseq_head_t             clr_d;
  logic                       wbuf_ishint;
  logic                       push_ack;

  assign rbuf_tseq_push_req = push_req_q;
  assign wbuf_tseq_full     = entry_busy_q |(|entry_cnt_q[1:0]);
  assign wbuf_ishint        = (wbuf_tseq_din[CID_W+3]
                              &(|wbuf_tseq_din[CID_W+2:CID_W]));



  assign head_d.meta_ofst  = 9'b0;
  assign head_d.meta_last  = 1'b0;
  assign head_d.meta_seg   = entry_head_q.umdata_seg[1:0];
  assign head_d.meta_vld   = 1'b0;
  assign head_d.udata_size = entry_lbasz_q;
  assign head_d.udata_seg  = entry_head_q.umdata_seg[1:0];
  assign head_d.udata_vld  = 1'b1;
  assign head_d.is_cmpr    = 1'b0;
  assign head_d.is_copy    = entry_head_q.is_copy;
  assign head_d.md_dix     = 1'b0;
  assign head_d.md_true    = entry_head_q.md_true;
  assign head_d.is_obit    = 1'b0;
  assign head_d.md_size    = entry_head_q.md_size;
  assign head_d.last_lba   = entry_head_q.last_lba;
  assign head_d.lbas_log2  = entry_head_q.lbas_log2;
  assign head_d.lba_ofst   = entry_lbaidx_q;
  assign head_d.seqt       = `D_NVMC_DMA_COMNT_HEAD;
  assign head_d.dmacid     = entry_head_q.dmacid;
  assign clr_d             = entry_head_q[CLR_TSEQW-1:0];

  assign rbuf_tseq_din  = hint_pend_q?
                            {{(RBUF_TSEQW-CLR_TSEQW){1'b0}},clr_d}: head_d;
  assign push_ack       = ~rbuf_tseq_full &(&silence_cnt_q[3:0]);
  assign rbuf_tseq_push = push_req_q &push_ack;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      entry_cnt_q <= 3'h0;
    else if(wbuf_tseq_push &~wbuf_ishint) begin
      if(rbuf_seg_rls_en)
        entry_cnt_q <= entry_cnt_q;
      else
        entry_cnt_q <= {1'b0,entry_cnt_q[1:0]} +1'b1;
    end else if(rbuf_seg_rls_en) begin
      entry_cnt_q <= {1'b0,entry_cnt_q[1:0]} -1'b1;
    end else
      entry_cnt_q <= entry_cnt_q;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      entry_head_q <= {WBUF_TSEQW{1'b0}};
    else if(wbuf_tseq_push)
      entry_head_q <= wbuf_tseq_din;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      entry_lbaidx_q <= 16'h0;
    else if(wbuf_tseq_push)
      entry_lbaidx_q <= wbuf_tseq_lbaidx;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      entry_lbasz_q <= 13'h0;
    else if(wbuf_tseq_push)
      entry_lbasz_q <= wbuf_tseq_lbasz;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      entry_busy_q <= 1'b0;
    else if(wbuf_tseq_push)
      entry_busy_q <= 1'b1;
    else if(rbuf_tseq_push)
      entry_busy_q <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hint_pend_q <= 1'b0;
    else if(wbuf_tseq_push &wbuf_ishint)
      hint_pend_q <= 1'b1;
    else if(rbuf_tseq_push)
      hint_pend_q <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      push_req_q <= 1'b0;
    else if(wbuf_tseq_cnfm)
      push_req_q <= 1'b1;
    else if(rbuf_tseq_push)
      push_req_q <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      silence_cnt_q <= 5'h0;
    else if(ntv_rbuf_tseq_expect)
      silence_cnt_q <= 5'h0;
    else if((|entry_cnt_q) |push_req_q)
      if(&silence_cnt_q[3:0])
        silence_cnt_q <= silence_cnt_q;
      else
        silence_cnt_q <= {1'b0,silence_cnt_q[3:0]} +1'b1;
    else
      silence_cnt_q <= silence_cnt_q;
  end
endmodule
