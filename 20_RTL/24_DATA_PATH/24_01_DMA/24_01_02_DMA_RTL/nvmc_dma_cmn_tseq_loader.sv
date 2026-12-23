module nvmc_dma_cmn_tseq_loader #(
  parameter PAYLD_DEPTH = 8,
  parameter PAYLD_TSEQW = 80,
  parameter ABDN_TSEQW  = 16,
  parameter NO_CHKER    = 0,
  parameter TYPE_SIZE   = 4,
  parameter TYPE_HEAD   = 8,
  parameter TYPE_CLR    = 9,
  parameter TYPE_WDUP   = 10,
  parameter CID_W       = 16
)(
  output logic                   abdn_tseq_full,
  input        [ABDN_TSEQW-1:0]  abdn_tseq_din,
  input                          abdn_tseq_push,
  input                          abdn_flush_en,
  output logic                   payld_tseq_full,
  input        [PAYLD_TSEQW-1:0] payld_tseq_din,
  input                          payld_tseq_push,
  output logic                   expr_tseq_inatv,
  output logic                   expr_tseq_isclr,
  output logic                   expr_tseq_iswdup,
  output logic [PAYLD_TSEQW-1:0] expr_tseq_data,
  output logic                   expr_tseq_vld,
  input                          expr_tseq_rdy,
  input                          payld_suspend,
  output logic                   payld_alive,
  output logic                   chker_alive,
  input                          clk,
  input                          rst_n
);
  localparam CHKER_NUM = 8;
  localparam TYPE_LSB  = CID_W;


  logic                   payld_fifo_close;
  logic                   payld_fifo_full;
  logic                   payld_fifo_empty;
  logic [PAYLD_TSEQW-1:0] payld_fifo_dout;
  logic                   payld_fifo_push;
  logic                   payld_fifo_pop;
  logic                   payld_etr_idle;
  logic                   payld_set_rapid;
  logic                   payld_bypass_en;
  logic                   expr_etr_idle;
  logic                   expr_set_rapid;

  logic [PAYLD_TSEQW-1:0] lc_entry_nxt;
  logic [PAYLD_TSEQW-1:0] lc_entry;
  logic [PAYLD_TSEQW-1:0] lc_entry_src;
  logic                   lc_take_src;
  logic [TYPE_SIZE-1:0]   lc_type;
  logic                   lc_vld;
  logic                   lc_rdy;
  logic                   lc_cnsm;
  logic                   lc_suspend;
  logic                   lc_is_head;
  logic                   lc_is_wdup;
  logic                   expr_updt;
  logic [PAYLD_TSEQW-1:0] temp_entry;
  logic                   temp_vld;
  logic [TYPE_SIZE-1:0]   out_type;


  assign payld_tseq_full = payld_fifo_full;
  assign payld_etr_idle  = (payld_fifo_empty &~temp_vld)
                            &(~lc_vld |lc_rdy);
  assign payld_bypass_en = ~chker_alive &~lc_vld &(~expr_tseq_vld |expr_tseq_rdy);
  assign expr_etr_idle   = payld_etr_idle &payld_bypass_en;
  assign payld_fifo_push = payld_tseq_push &( lc_suspend |~payld_etr_idle);
  assign payld_set_rapid = payld_tseq_push &(~lc_suspend &payld_etr_idle &~payld_bypass_en);
  assign expr_set_rapid  = payld_tseq_push &(~lc_suspend &payld_etr_idle &payld_bypass_en);
  assign payld_fifo_close = (payld_fifo_empty |lc_suspend);


  assign payld_fifo_pop = ~payld_fifo_close &~(lc_vld &expr_tseq_vld &~expr_tseq_rdy);
  assign lc_rdy         = ~expr_tseq_vld |expr_tseq_rdy;
  assign lc_cnsm        = lc_vld &lc_rdy;
  assign lc_take_src    = temp_vld |payld_fifo_pop;
  assign lc_entry_src   = temp_vld ? temp_entry : payld_fifo_dout;
  assign lc_entry_nxt   = (~lc_vld |lc_rdy) &(lc_take_src |payld_set_rapid) ?
                            (lc_take_src ? lc_entry_src : payld_tseq_din):
                            lc_entry;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_entry <= {PAYLD_TSEQW{1'b0}};
    else
      lc_entry <= lc_entry_nxt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_vld <= 1'b0;
    else if(lc_take_src |payld_set_rapid |lc_cnsm)
      lc_vld <= (lc_take_src |payld_set_rapid);
    else
      lc_vld <= lc_vld;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      temp_entry <= {PAYLD_TSEQW{1'b0}};
    else if(payld_fifo_pop &lc_vld &expr_tseq_vld &~expr_tseq_rdy)
      temp_entry <= payld_fifo_dout;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      temp_vld <= 1'b0;
    else if(payld_fifo_pop &lc_vld &expr_tseq_vld &~expr_tseq_rdy)
      temp_vld <= 1'b1;
    else if(expr_tseq_vld &expr_tseq_rdy)
      temp_vld <= 1'b0;
  end



  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_suspend <= 1'b0;
    else
      lc_suspend <= payld_suspend;
  end


  assign lc_type    = lc_entry[TYPE_LSB+:TYPE_SIZE];
  assign lc_is_head = (lc_type == TYPE_HEAD[TYPE_SIZE-1:0]);
  assign lc_is_wdup = (lc_type == TYPE_WDUP[TYPE_SIZE-1:0]);
  assign out_type   = lc_vld ? lc_type : payld_tseq_din[TYPE_LSB+:TYPE_SIZE];


  assign expr_updt = (~expr_tseq_vld |expr_tseq_rdy) &lc_vld;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      expr_tseq_vld <= 1'b0;
    else
      expr_tseq_vld <= (lc_vld |expr_set_rapid) |(expr_tseq_vld &~expr_tseq_rdy);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      expr_tseq_data <= {PAYLD_TSEQW{1'b0}};
    else if(expr_updt |expr_set_rapid)
      expr_tseq_data <= lc_vld? lc_entry: payld_tseq_din;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      expr_tseq_isclr <= 1'b0;
    else if(expr_updt |expr_set_rapid)
      expr_tseq_isclr <= (out_type == TYPE_CLR[TYPE_SIZE-1:0]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      expr_tseq_iswdup <= 1'b0;
    else if(expr_updt |expr_set_rapid)
      expr_tseq_iswdup <= (out_type == TYPE_WDUP[TYPE_SIZE-1:0]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      payld_alive <= 1'b0;
    else
      payld_alive <= payld_tseq_push
                     |(payld_alive &~(payld_etr_idle &~lc_vld &expr_tseq_vld &expr_tseq_rdy));
  end


generate if(NO_CHKER[0]) begin: GEN_WO_CHKER

  assign abdn_tseq_full  = 1'b0;
  assign expr_tseq_inatv = 1'b0;
  assign chker_alive     = 1'b0;

end else begin: GEN_VZ_CHKER
  logic [CHKER_NUM-1:0]            chk_busy;
  logic [CHKER_NUM-1:0]            chk_free;
  logic [CHKER_NUM-1:0]            chk_free_dec;
  logic [CHKER_NUM-1:0]            chk_raise;
  logic [CHKER_NUM-1:0]            chk_itcpt_en;
  logic [CHKER_NUM-1:0]            chk_matched;
  logic [CHKER_NUM-1:0]            chk_cid_hit;
  logic [CHKER_NUM-1:0]            chk_head_hit;
  logic [CHKER_NUM-1:0]            chk_body_hit;
  logic [CHKER_NUM-1:0]            chk_hit;
  logic [CHKER_NUM-1:0]            chk_mch_on;
  logic [CHKER_NUM-1:0]            chk_mch_off;
  logic [CHKER_NUM-1:0]            chk_flush_hit;
  logic [CHKER_NUM-1:0][CID_W-1:0] chk_dmacid;
  logic                            flush_d;

  assign chk_free     = ~chk_busy;
  assign chk_free_dec = chk_free - 1'b1;
  assign chk_raise    = chk_free &~chk_free_dec &{CHKER_NUM{abdn_tseq_push}};

  assign chk_head_hit = chk_busy &{CHKER_NUM{lc_is_head}} &chk_cid_hit;
  assign chk_body_hit = chk_itcpt_en &{CHKER_NUM{~lc_is_head}} &chk_cid_hit;
  assign chk_hit      = chk_head_hit |chk_body_hit;

  assign chk_mch_on    = chk_busy &{CHKER_NUM{lc_vld}} &chk_cid_hit;
  assign chk_flush_hit = {CHKER_NUM{flush_d}}
                         |({CHKER_NUM{lc_vld &lc_is_wdup}} &chk_cid_hit);
  assign chk_mch_off   = chk_flush_hit
                         |(chk_matched &{CHKER_NUM{lc_vld &~lc_is_wdup}} &~chk_cid_hit);

  assign abdn_tseq_full = &chk_busy;

  always_comb begin
    for(int lane = 0; lane < CHKER_NUM; lane++) begin
      chk_cid_hit[lane] = (lc_entry[CID_W-1:0] == chk_dmacid[lane]);
    end
  end


  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      chk_busy <= {CHKER_NUM{1'b0}};
    else
      chk_busy <= (chk_busy &~chk_mch_off) |chk_raise;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      chk_itcpt_en <= {CHKER_NUM{1'b0}};
    else
      chk_itcpt_en <= (chk_itcpt_en &~chk_mch_off)
                      |(chk_head_hit &{CHKER_NUM{lc_vld}} &~chk_itcpt_en);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      chk_matched <= {CHKER_NUM{1'b0}};
    else
      chk_matched <= (chk_matched |chk_mch_on) &~chk_mch_off;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      for(int lane = 0; lane < CHKER_NUM; lane++)
        chk_dmacid[lane] <= {CID_W{1'b0}};
    end else begin
      for(int lane = 0; lane < CHKER_NUM; lane++)
        if(chk_raise[lane])
          chk_dmacid[lane] <= abdn_tseq_din[CID_W-1:0];
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      flush_d <= 1'b0;
    else
      flush_d <= (|chk_busy) &abdn_flush_en;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      expr_tseq_inatv <= 1'b0;
    else if((~expr_tseq_vld |expr_tseq_rdy) &lc_vld)
      expr_tseq_inatv <= (|chk_hit);
    else if(expr_tseq_rdy)
      expr_tseq_inatv <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      chker_alive <= 1'b0;
    else if(|chk_raise)
      chker_alive <= 1'b1;
    else if((|chk_mch_off) &chker_alive)
      chker_alive <= |(chk_busy ^chk_mch_off);
  end

end
endgenerate


nvmc_sync_fifo #(
  .WIDTH (PAYLD_TSEQW),
  .DEPTH (PAYLD_DEPTH)
) payld_fifo (
  .clk      (clk             ),
  .rst_n    (rst_n           ),
  .push     (payld_fifo_push ),
  .pop      (payld_fifo_pop  ),
  .flush    (1'b0            ),
  .data_in  (payld_tseq_din  ),
  .data_out (payld_fifo_dout ),
  .empty    (payld_fifo_empty),
  .full     (payld_fifo_full ),
  .avail    ()
);

endmodule
