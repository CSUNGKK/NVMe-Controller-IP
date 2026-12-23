module nvmc_dma_status_rpt #(
  parameter STAT_W    = 32,
  parameter CID_W     = 16,
  parameter CMD_NUM_W = 3,
  parameter CHNID_W   = 3,
  parameter MY_CHNID  = 0,
  parameter NO_REPORT = 0
) (
  input                    start_push,
  input      [CHNID_W-1:0] start_chnid,
  input                    done_push,
  input      [CHNID_W-1:0] done_chnid,
  input                    cmpl_avail,
  output                   cmpl_cnsum,
  input      [CHNID_W-1:0] cmpl_chnid,
  input      [STAT_W-1:0]  cmpl_status,
  input      [CID_W-1:0]   cmpl_dmacid,
  input                    abor_avail,
  output                   abor_cnsum,
  input      [CHNID_W-1:0] abor_chnid,
  input      [CID_W-1:0]   abor_dmacid,
  output     [CID_W-1:0]   rpt_dmacid,
  output     [STAT_W-1:0]  rpt_status,
  output                   rpt_avail,
  input                    rpt_cnsum,
  output                   rpt_more,
  input                    rpt_flush,
  output                   rpt_full,
  output                   rpt_empty,
  output                   stat_busy,
  input                    clk,
  input                    rst_n
);

  localparam ERR_W = CID_W + STAT_W;
  localparam ERR_D = 8;

  reg  [CMD_NUM_W:0] sr_live_q;
  reg                sr_busy_q;
  reg                sr_cmpl_cnsum_q;

  wire sr_my_start;
  wire sr_my_cmpl;
  wire sr_live_dec;
  wire sr_live_last;

  assign sr_my_start = start_push &
                       (start_chnid[CHNID_W-1:0] == MY_CHNID[CHNID_W-1:0]);
  assign sr_my_cmpl  = cmpl_avail &
                       (cmpl_chnid[CHNID_W-1:0] == MY_CHNID[CHNID_W-1:0]);
  assign sr_live_dec = sr_my_cmpl & sr_cmpl_cnsum_q;
  assign sr_live_last = sr_live_dec & ~(|sr_live_q[CMD_NUM_W:1]) & sr_live_q[0];

  assign cmpl_cnsum = sr_cmpl_cnsum_q;
  assign stat_busy  = sr_busy_q;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      sr_live_q <= {(CMD_NUM_W+1){1'b0}};
      sr_busy_q <= 1'b0;
    end else begin
      if (sr_my_start) begin
        if (!sr_live_dec)
          sr_live_q <= sr_live_q + 1'b1;
      end else if (sr_live_dec & (|sr_live_q)) begin
        sr_live_q <= sr_live_q - 1'b1;
      end
      if (sr_my_start)
        sr_busy_q <= 1'b1;
      else if (sr_live_last)
        sr_busy_q <= 1'b0;
    end
  end

  generate
    if (NO_REPORT[0]) begin : g_no_report
      always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
          sr_cmpl_cnsum_q <= 1'b0;
        else
          sr_cmpl_cnsum_q <= sr_my_cmpl;
      end

      assign abor_cnsum = 1'b0;
      assign rpt_dmacid = {CID_W{1'b0}};
      assign rpt_status = {STAT_W{1'b0}};
      assign rpt_avail  = 1'b0;
      assign rpt_more   = 1'b0;
      assign rpt_full   = 1'b0;
      assign rpt_empty  = 1'b1;
    end else begin : g_report
      wire sr_abor_hit;
      wire sr_cmpl_nz;
      wire sr_fifo_push;
      wire [ERR_W-1:0] sr_fifo_din;
      wire [ERR_W-1:0] sr_fifo_dout;
      wire sr_fifo_empty;
      wire sr_fifo_full;

      reg sr_cmpl_err_q;
      reg sr_abor_err_q;
      reg sr_abor_cnsum_q;
      reg sr_rep_prep_q;
      reg sr_pop_q;
      reg sr_rep_avail_q;
      reg sr_rep_more_q;
      reg [STAT_W-1:0] sr_rep_stat_q;
      reg [CID_W-1:0]  sr_rep_cid_q;

      assign sr_abor_hit  = abor_avail &
                            (abor_chnid[CHNID_W-1:0] == MY_CHNID[CHNID_W-1:0]);
      assign sr_cmpl_nz   = |cmpl_status;
      assign sr_fifo_push = ~sr_fifo_full & (sr_cmpl_err_q | sr_abor_err_q);
      assign sr_fifo_din  = sr_cmpl_err_q ?
                            {cmpl_dmacid, cmpl_status} :
                            {abor_dmacid, {{(STAT_W-1){1'b0}}, 1'b1}};

      assign abor_cnsum = sr_abor_cnsum_q;
      assign rpt_dmacid = sr_rep_cid_q;
      assign rpt_status = sr_rep_stat_q;
      assign rpt_avail  = sr_rep_avail_q;
      assign rpt_more   = sr_rep_more_q;
      assign rpt_full   = sr_fifo_full;
      assign rpt_empty  = sr_fifo_empty;

      always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
          sr_cmpl_cnsum_q <= 1'b0;
          sr_cmpl_err_q   <= 1'b0;
          sr_abor_cnsum_q <= 1'b0;
          sr_abor_err_q   <= 1'b0;
          sr_rep_prep_q   <= 1'b0;
          sr_pop_q        <= 1'b0;
          sr_rep_avail_q  <= 1'b0;
          sr_rep_more_q   <= 1'b0;
          sr_rep_stat_q   <= {STAT_W{1'b0}};
          sr_rep_cid_q    <= {CID_W{1'b0}};
        end else begin
          sr_cmpl_cnsum_q <= sr_my_cmpl &
                             ((sr_cmpl_err_q & ~sr_fifo_full) | ~sr_cmpl_nz);

          if (sr_cmpl_err_q)
            sr_cmpl_err_q <= sr_fifo_full;
          else if (sr_my_cmpl & ~sr_cmpl_cnsum_q & sr_cmpl_nz)
            sr_cmpl_err_q <= 1'b1;

          sr_abor_cnsum_q <= sr_abor_hit & sr_abor_err_q &
                             ~sr_fifo_full & ~sr_cmpl_err_q;
          if (sr_abor_err_q)
            sr_abor_err_q <= sr_fifo_full | sr_cmpl_err_q;
          else if (sr_abor_hit & ~sr_abor_cnsum_q)
            sr_abor_err_q <= 1'b1;

          sr_pop_q <= ~(sr_fifo_empty | sr_rep_prep_q | sr_pop_q);

          if (rpt_flush)
            sr_rep_prep_q <= 1'b0;
          else if (sr_pop_q)
            sr_rep_prep_q <= 1'b1;
          else if (rpt_cnsum)
            sr_rep_prep_q <= 1'b0;

          if (rpt_flush | rpt_cnsum)
            sr_rep_avail_q <= 1'b0;
          else if (sr_rep_prep_q)
            sr_rep_avail_q <= 1'b1;

          if (rpt_flush)
            sr_rep_more_q <= 1'b0;
          else if ((~sr_rep_avail_q & sr_rep_prep_q) |
                   (sr_rep_avail_q & sr_fifo_push))
            sr_rep_more_q <= ~sr_fifo_empty | sr_fifo_push;

          if (sr_pop_q)
            sr_rep_stat_q <= sr_fifo_dout[STAT_W-1:0];
          else if (sr_rep_avail_q & rpt_cnsum)
            sr_rep_stat_q <= {STAT_W{1'b0}};

          if (sr_pop_q)
            sr_rep_cid_q <= sr_fifo_dout[STAT_W +: CID_W];
        end
      end

      nvmc_sync_fifo #(
        .WIDTH(ERR_W),
        .DEPTH(ERR_D)
      ) sr_err_fifo (
        .clk(clk),
        .rst_n(rst_n),
        .push(sr_fifo_push),
        .pop(sr_pop_q),
        .flush(rpt_flush),
        .data_in(sr_fifo_din),
        .data_out(sr_fifo_dout),
        .empty(sr_fifo_empty),
        .full(sr_fifo_full),
        .avail()
      );
    end
  endgenerate

endmodule
