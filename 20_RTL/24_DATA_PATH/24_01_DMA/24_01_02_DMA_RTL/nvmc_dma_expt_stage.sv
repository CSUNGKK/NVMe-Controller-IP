`include "nvmc_dma_def.svh"

module nvmc_dma_expt_stage #(
  parameter SEG_NUM_LOG2     = `D_NVMC_DMA_WBUF_SEG_NUM_LOG2
)(
  input  logic                  clk,
  input  logic                  rst_n,
  input  logic                  tseq_push,
  input  logic                  wbuf_ishint,
  input  logic                  push_done,
  input  logic                  hold_mask,
  input  logic                  seg_rls_en,
  input  logic [SEG_NUM_LOG2-1:0] seg_rls_idx,
  output logic                  prepared,
  output logic                  cnfm,
  output logic                  hint_d,
  output logic                  seg_rls_en_rcd,
  output logic [SEG_NUM_LOG2-1:0] seg_rls_idx_rcd
);
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      prepared <= 1'b0;
    else if(tseq_push &~wbuf_ishint)
      prepared <= 1'b1;
    else if(cnfm &~hint_d)
      prepared <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hint_d <= 1'b0;
    else
      hint_d <= (tseq_push &wbuf_ishint);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cnfm <= 1'b0;
    else
      cnfm <= (prepared &push_done)
             |(tseq_push &wbuf_ishint);
  end



  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      seg_rls_en_rcd <= 1'b0;
    else if(seg_rls_en)
      seg_rls_en_rcd <= 1'b1;
    else if(~hold_mask)
      seg_rls_en_rcd <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      seg_rls_idx_rcd <= {SEG_NUM_LOG2{1'b0}};
    else if(seg_rls_en)
      seg_rls_idx_rcd <= seg_rls_idx;
  end
endmodule
