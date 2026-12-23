module nvmc_seg_buffer #(
  parameter SEG_NUM_LOG2  = 2,
  parameter SEG_NUM       = 2**SEG_NUM_LOG2,
  parameter DATA_DEP_LOG2 = 7,
  parameter META_PART_EN  = 0,
  parameter META_DEP_LOG2 = 4,
  parameter RAM_IODLY_OFF = 0,
  parameter ORDER_ACC     = 1,
  parameter DATAW         = 512
)(
  input                                       seg_aval_cnsm,
  output logic                                seg_aval_ok,
  output logic [SEG_NUM_LOG2-1:0]             seg_aval_idx,
  output logic [SEG_NUM_LOG2:0]               seg_aval_cnt,
  input                                       seg_rls_en,
  input        [SEG_NUM_LOG2-1:0]             seg_rls_idx,
  input        [SEG_NUM_LOG2-1:0]             push_seg,
  input                                       push_en,
  input        [DATA_DEP_LOG2:0]              push_ptr,
  input        [DATAW-1:0]                    push_data,
  input                                       push_ord_sel,
  output logic                                push_ord_full,
  input        [SEG_NUM_LOG2-1:0]             pop_seg,
  input                                       pop_en,
  input        [DATA_DEP_LOG2:0]              pop_ptr,
  output logic                                pop_dvld,
  output logic [DATAW-1:0]                    pop_data,
  output logic [1:0]                          pop_eccsts,
  input                                       pop_ord_sel,
  output logic                                pop_ord_empty,
  output logic [SEG_NUM_LOG2+DATA_DEP_LOG2:0] sram_waddr,
  output logic                                sram_wen,
  output logic [DATAW-1:0]                    sram_wdata,
  output logic [SEG_NUM_LOG2+DATA_DEP_LOG2:0] sram_raddr,
  output logic                                sram_ren,
  input        [DATAW-1:0]                    sram_rdata,
  input        [1:0]                          sram_ecc_error,

  input                                       clk,
  input                                       rst_n
);

  localparam SEGD_DEP   = 2**DATA_DEP_LOG2;
  localparam SEGM_DEP   = (META_PART_EN != 0) ? (2**META_DEP_LOG2) : 0;
  localparam SEG_DEPTH  = SEGD_DEP + SEGM_DEP;
  localparam [DATA_DEP_LOG2:0] DEP_LAST = SEG_DEPTH - 1;
  localparam [SEG_NUM_LOG2-1:0] SEG_LAST = SEG_NUM - 1;
  localparam ADDR_W = SEG_NUM_LOG2 + DATA_DEP_LOG2 + 1;






  logic [SEG_NUM-1:0]       slot_busy;
  logic [SEG_NUM_LOG2:0]    free_cnt;

  logic [SEG_NUM-1:0]       grab_oh;
  logic [SEG_NUM-1:0]       drop_oh;

  wire [SEG_NUM_LOG2-1:0]   hop       = seg_aval_idx;
  wire [SEG_NUM_LOG2-1:0]   hop_step  = (hop == SEG_LAST) ? {SEG_NUM_LOG2{1'b0}} : hop + 1'b1;
  wire                      hop_free  = ~slot_busy[hop];
  wire                      step_free = ~slot_busy[hop_step];
  wire                      no_free   = &slot_busy;

  assign grab_oh = (~slot_busy) & ({{(SEG_NUM-1){1'b0}}, 1'b1} << hop)
                                & {SEG_NUM{seg_aval_cnsm}};
  assign drop_oh = slot_busy    & ({{(SEG_NUM-1){1'b0}}, 1'b1} << seg_rls_idx)
                                & {SEG_NUM{seg_rls_en}};

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      slot_busy <= {SEG_NUM{1'b0}};
    end else begin

      slot_busy <= (slot_busy & ~drop_oh) | grab_oh;
    end
  end

  wire grab_any = |grab_oh;
  wire drop_any = |drop_oh;

  logic ok_nxt;
  logic [SEG_NUM_LOG2-1:0] hop_nxt;

  always @(*) begin
    if (no_free) begin

      ok_nxt  = seg_rls_en ? 1'b1 : (seg_aval_ok & ~seg_aval_cnsm);
      hop_nxt = seg_rls_en ? seg_rls_idx : hop;
    end else begin


      if (seg_aval_ok & seg_aval_cnsm) begin
        ok_nxt = 1'b0;
      end else if (hop_free | step_free) begin
        ok_nxt = 1'b1;
      end else begin
        ok_nxt = seg_aval_ok;
      end
      hop_nxt = hop_free ? hop : hop_step;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      seg_aval_ok  <= 1'b0;
      seg_aval_idx <= {SEG_NUM_LOG2{1'b0}};
      free_cnt     <= SEG_NUM[SEG_NUM_LOG2:0];
    end else begin
      seg_aval_ok  <= ok_nxt;
      seg_aval_idx <= hop_nxt;
      if (grab_any) begin
        if (!drop_any) free_cnt <= free_cnt - 1'b1;
      end else if (drop_any) begin
        free_cnt <= free_cnt + 1'b1;
      end
    end
  end

  assign seg_aval_cnt = free_cnt;




  logic [SEG_NUM_LOG2-1:0]  wr_seg_sel;
  logic [SEG_NUM_LOG2-1:0]  rd_seg_sel;
  logic [DATA_DEP_LOG2:0]   wr_ptr_sel;
  logic [DATA_DEP_LOG2:0]   rd_ptr_sel;
  logic                     wr_go;
  logic                     rd_go;

  generate
    if (ORDER_ACC != 0) begin : ord_mode




      logic [DATA_DEP_LOG2:0] q_wr [SEG_NUM];
      logic [DATA_DEP_LOG2:0] q_rd [SEG_NUM];
      logic [SEG_NUM-1:0]     q_full;
      logic [SEG_NUM-1:0]     q_push;
      logic [SEG_NUM-1:0]     q_pop;
      logic [SEG_NUM-1:0]     q_push_full_hit;
      logic [SEG_NUM-1:0]     q_push_afull_hit;
      logic [SEG_NUM-1:0]     q_pop_empty_pick;
      logic [SEG_NUM-1:0]     q_pop_aempty_hit;
      logic [SEG_NUM_LOG2-1:0] push_ord_seg;
      logic [SEG_NUM_LOG2-1:0] pop_ord_seg;

      genvar si;
      for (si = 0; si < SEG_NUM; si = si + 1) begin : slot
        wire sel_p = (push_ord_seg == si[SEG_NUM_LOG2-1:0]);
        wire sel_q = (pop_ord_seg  == si[SEG_NUM_LOG2-1:0]);
        wire q_hl  = (q_rd[si] == q_wr[si]);

        assign q_push[si] = ~q_full[si] & (~push_ord_sel & push_en) & sel_p;
        assign q_pop[si]  = ~q_hl       & (~pop_ord_sel  & pop_en)  & sel_q;

        assign q_push_afull_hit[si] = (q_wr[si] == DEP_LAST) & sel_p;
        assign q_push_full_hit[si]  = q_full[si] & (push_seg == si[SEG_NUM_LOG2-1:0]);

        assign q_pop_empty_pick[si] = q_hl & (pop_seg == si[SEG_NUM_LOG2-1:0]) & ~q_push[si];
        assign q_pop_aempty_hit[si] = ((q_rd[si] + 1'b1) == q_wr[si]) & sel_q;

        always_ff @(posedge clk or negedge rst_n) begin
          if (!rst_n) begin
            q_wr[si]   <= {(DATA_DEP_LOG2+1){1'b0}};
            q_rd[si]   <= {(DATA_DEP_LOG2+1){1'b0}};
            q_full[si] <= 1'b0;
          end else if (grab_oh[si] | drop_oh[si]) begin
            q_wr[si]   <= {(DATA_DEP_LOG2+1){1'b0}};
            q_rd[si]   <= {(DATA_DEP_LOG2+1){1'b0}};
            q_full[si] <= 1'b0;
          end else begin
            if (q_push[si]) begin
              q_wr[si] <= q_wr[si] + 1'b1;
              if (q_wr[si] == DEP_LAST) q_full[si] <= 1'b1;
            end
            if (q_pop[si]) begin
              q_rd[si] <= q_rd[si] + 1'b1;
            end
          end
        end
      end


      logic push_full_nxt;
      logic pop_empty_nxt;

      always @(*) begin
        if (push_ord_sel) begin
          push_full_nxt = |q_push_full_hit;
        end else if (seg_rls_en && (seg_rls_idx == push_ord_seg)) begin
          push_full_nxt = 1'b0;
        end else if ((|q_push_afull_hit) && push_en) begin
          push_full_nxt = 1'b1;
        end else begin
          push_full_nxt = push_ord_full;
        end
      end

      always @(*) begin
        if (pop_ord_sel) begin
          pop_empty_nxt = |q_pop_empty_pick;
        end else if (seg_rls_en && (seg_rls_idx == pop_ord_seg)) begin
          pop_empty_nxt = 1'b0;
        end else if ((|q_pop_aempty_hit) && ((~push_en | push_ord_full) & pop_en)) begin
          pop_empty_nxt = 1'b1;
        end else if (pop_ord_empty & (~push_ord_full & push_en)) begin
          pop_empty_nxt = 1'b0;
        end else begin
          pop_empty_nxt = pop_ord_empty;
        end
      end

      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
          push_ord_seg  <= {SEG_NUM_LOG2{1'b0}};
          pop_ord_seg   <= {SEG_NUM_LOG2{1'b0}};
          push_ord_full <= 1'b0;
          pop_ord_empty <= 1'b1;
        end else begin
          if (push_ord_sel) push_ord_seg <= push_seg;
          if (pop_ord_sel)  pop_ord_seg  <= pop_seg;
          push_ord_full <= push_full_nxt;
          pop_ord_empty <= pop_empty_nxt;
        end
      end

      assign wr_go      = ~(push_ord_full | push_ord_sel) & push_en;
      assign rd_go      = ~(pop_ord_empty | pop_ord_sel) & pop_en;
      assign wr_seg_sel = push_ord_seg;
      assign rd_seg_sel = pop_ord_seg;
      assign wr_ptr_sel = q_wr[push_ord_seg];
      assign rd_ptr_sel = q_rd[pop_ord_seg];
    end else begin : rnd_mode

      assign wr_go      = push_en;
      assign rd_go      = pop_en;
      assign wr_seg_sel = push_seg;
      assign rd_seg_sel = pop_seg;
      assign wr_ptr_sel = push_ptr;
      assign rd_ptr_sel = pop_ptr;
    end
  endgenerate






  logic [ADDR_W-1:0] wr_addr_int;
  logic [ADDR_W-1:0] rd_addr_int;

  generate
    if (META_PART_EN != 0) begin : meta_region
      localparam [ADDR_W-1:0] META_ORG = SEG_NUM << DATA_DEP_LOG2;

      if (META_DEP_LOG2 > 0) begin : meta_wide
        assign wr_addr_int = wr_ptr_sel[DATA_DEP_LOG2]
                           ? (META_ORG | ({{(ADDR_W-SEG_NUM_LOG2-META_DEP_LOG2){1'b0}}, wr_seg_sel} << META_DEP_LOG2)
                                      | {{(ADDR_W-META_DEP_LOG2){1'b0}}, wr_ptr_sel[META_DEP_LOG2-1:0]})
                           : {1'b0, wr_seg_sel, wr_ptr_sel[DATA_DEP_LOG2-1:0]};
        assign rd_addr_int = rd_ptr_sel[DATA_DEP_LOG2]
                           ? (META_ORG | ({{(ADDR_W-SEG_NUM_LOG2-META_DEP_LOG2){1'b0}}, rd_seg_sel} << META_DEP_LOG2)
                                      | {{(ADDR_W-META_DEP_LOG2){1'b0}}, rd_ptr_sel[META_DEP_LOG2-1:0]})
                           : {1'b0, rd_seg_sel, rd_ptr_sel[DATA_DEP_LOG2-1:0]};
      end else begin : meta_narrow
        assign wr_addr_int = wr_ptr_sel[DATA_DEP_LOG2]
                           ? (META_ORG | {{(ADDR_W-SEG_NUM_LOG2){1'b0}}, wr_seg_sel})
                           : {1'b0, wr_seg_sel, wr_ptr_sel[DATA_DEP_LOG2-1:0]};
        assign rd_addr_int = rd_ptr_sel[DATA_DEP_LOG2]
                           ? (META_ORG | {{(ADDR_W-SEG_NUM_LOG2){1'b0}}, rd_seg_sel})
                           : {1'b0, rd_seg_sel, rd_ptr_sel[DATA_DEP_LOG2-1:0]};
      end
    end else begin : data_only
      assign wr_addr_int = {1'b0, wr_seg_sel, wr_ptr_sel[DATA_DEP_LOG2-1:0]};
      assign rd_addr_int = {1'b0, rd_seg_sel, rd_ptr_sel[DATA_DEP_LOG2-1:0]};
    end
  endgenerate




  generate
    if (RAM_IODLY_OFF != 0) begin : port_comb
      assign sram_waddr = wr_addr_int;
      assign sram_wdata = push_data;
      assign sram_wen   = wr_go;
      assign sram_raddr = rd_addr_int;
      assign sram_ren   = rd_go;
    end else begin : port_reg
      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
          sram_waddr <= {ADDR_W{1'b0}};
          sram_wdata <= {DATAW{1'b0}};
          sram_wen   <= 1'b0;
          sram_raddr <= {ADDR_W{1'b0}};
          sram_ren   <= 1'b0;
        end else begin
          if (push_en) begin
            sram_waddr <= wr_addr_int;
            sram_wdata <= push_data;
          end
          sram_wen <= wr_go;
          if (pop_en) begin
            sram_raddr <= rd_addr_int;
          end
          sram_ren <= rd_go;
        end
      end
    end
  endgenerate

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) pop_dvld <= 1'b0;
    else        pop_dvld <= sram_ren;
  end

  assign pop_data   = sram_rdata;
  assign pop_eccsts = sram_ecc_error;

endmodule
