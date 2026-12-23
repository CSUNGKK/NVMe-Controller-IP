module nvmc_dma_cmn_miso_fifo #(
  parameter DOUT_W   = 64,
  parameter LEN_LOG2 = 3,
  parameter DEP_LOG2 = 4,
  parameter DEPTH    = 2**DEP_LOG2,
  parameter DIN_LEN  = 2**LEN_LOG2
) (
  input                             push_en,
  input        [LEN_LOG2-1:0]       push_ofst,
  input        [LEN_LOG2-1:0]       push_size,
  input        [DOUT_W*DIN_LEN-1:0] push_din,
  input                             pop_en,
  output logic [DOUT_W-1:0]         pop_dout,
  output logic                      full,
  output logic                      empty,
  output logic [DEP_LOG2:0]         avail,
  input                             flush,
  input                             clk,
  input                             rst_n
);
  localparam DIN_W    = DOUT_W *DIN_LEN;





  logic [DOUT_W-1:0]   mem [DEPTH-1:0];
  logic [DEP_LOG2-1:0] wr_ptr;
  logic [DEP_LOG2-1:0] rd_ptr;
  logic [DEP_LOG2:0]   avail_cnt;

  wire [DIN_W-1:0]     algnd_din;
  wire [LEN_LOG2:0]    words_left;
  wire [LEN_LOG2:0]    push_words;
  wire [LEN_LOG2:0]    size_words;
  wire [LEN_LOG2:0]    wr_words;
  wire                 avail_bind;
  wire                 actv_wr_en;
  wire                 actv_rd_en;

  assign algnd_din   = push_din >> (push_ofst*DOUT_W);
  assign words_left  = {1'b1,{LEN_LOG2{1'b0}}} - {1'b0,push_ofst};
  assign push_words  = {1'b0,push_size} | {~|push_size,{LEN_LOG2{1'b0}}};
  assign size_words  = (words_left < push_words) ? words_left : push_words;
  assign avail_bind  = (avail < {{(DEP_LOG2-LEN_LOG2){1'b0}},size_words});
  assign wr_words    = avail_bind ? avail[LEN_LOG2:0] : size_words;
  assign actv_wr_en  = push_en & ~full;
  assign actv_rd_en  = pop_en & ~empty;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n || flush)  wr_ptr <= {DEP_LOG2{1'b0}};
    else if (actv_wr_en)  wr_ptr <= wr_ptr + wr_words;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n || flush)  rd_ptr <= {DEP_LOG2{1'b0}};
    else if (actv_rd_en)  rd_ptr <= rd_ptr + 1'b1;
  end



  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n || flush)
      avail_cnt <= DEPTH[DEP_LOG2:0];
    else
      avail_cnt <= avail_cnt + {{DEP_LOG2{1'b0}},actv_rd_en}
                              - (actv_wr_en ? {{(DEP_LOG2-LEN_LOG2){1'b0}},wr_words}
                                            : {(DEP_LOG2+1){1'b0}});
  end

genvar si;
generate
  for (si = 0; si < DEPTH; si = si + 1) begin : g_slot
    wire [DEP_LOG2-1:0] slot_ofs;
    wire [DOUT_W-1:0]   slot_word;

    assign slot_ofs  = si[DEP_LOG2-1:0] - wr_ptr;
    assign slot_word = algnd_din[slot_ofs[LEN_LOG2-1:0]*DOUT_W +: DOUT_W];

    always_ff @(posedge clk or negedge rst_n) begin
      if (!rst_n)
        mem[si] <= {DOUT_W{1'b0}};
      else if (actv_wr_en && (slot_ofs < wr_words))
        mem[si] <= slot_word;
    end
  end
endgenerate

  assign avail    = avail_cnt;
  assign pop_dout = mem[rd_ptr];
  assign full     = (avail_cnt == {DEP_LOG2+1{1'b0}});
  assign empty    = (avail_cnt == DEPTH[DEP_LOG2:0]);

endmodule
