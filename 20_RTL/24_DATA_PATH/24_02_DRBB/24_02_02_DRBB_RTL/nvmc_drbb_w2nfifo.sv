module nvmc_drbb_w2nfifo #(
  parameter DWIDTH     = 128,
  parameter LEN_LOG2   = 1,
  parameter LEN        = 2**LEN_LOG2,
  parameter DEPTH_LOG2 = 3,
  parameter DEPTH      = 2**DEPTH_LOG2
)(
  input                         push,
  input        [LEN_LOG2-1:0]   push_addr,
  input        [LEN_LOG2-1:0]   push_size,
  input        [DWIDTH*LEN-1:0] din,
  input                         pop,
  output logic [DWIDTH-1:0]     dout,
  output logic                  full,
  output logic                  empty,
  output logic [DEPTH_LOG2:0]   avail,
  input                         clk,
  input                         rst_n
);

  localparam integer WEXT = DEPTH_LOG2 + 1;

  logic [DWIDTH-1:0]    mem [DEPTH-1:0];
  logic [2*WEXT-1:0]    ptr_ext;
  logic [WEXT-1:0]      avail_r;

  wire [WEXT-1:0]       wr_step;
  wire                  wr_go;
  wire                  rd_go;

  wire [WEXT-1:0]       wr_ptr_ext;
  wire [WEXT-1:0]       rd_ptr_ext;
  wire [DEPTH_LOG2-1:0] wr_ptr;
  wire [DEPTH_LOG2-1:0] rd_ptr;

  assign wr_step = {{(WEXT-LEN_LOG2){1'b0}}, push_size} + {{(WEXT-1){1'b0}}, 1'b1};
  assign wr_go   = push & ~full;
  assign rd_go   = pop & ~empty;

  assign wr_ptr_ext = ptr_ext[2*WEXT-1:WEXT];
  assign rd_ptr_ext = ptr_ext[WEXT-1:0];
  assign wr_ptr     = wr_ptr_ext[DEPTH_LOG2-1:0];
  assign rd_ptr     = rd_ptr_ext[DEPTH_LOG2-1:0];




  wire [DEPTH*DEPTH_LOG2-1:0] slot_ofs;
  wire [DEPTH*DEPTH_LOG2-1:0] word_idx;
  wire [DEPTH-1:0]            slot_hit;
  wire [DEPTH_LOG2-1:0]       size_ext;
  wire [DEPTH_LOG2-1:0]       addr_ext;

  assign size_ext = {{(DEPTH_LOG2-LEN_LOG2){1'b0}}, push_size};
  assign addr_ext = {{(DEPTH_LOG2-LEN_LOG2){1'b0}}, push_addr};

  genvar gi;
  generate
    for (gi = 0; gi < DEPTH; gi = gi + 1) begin : g_win
      assign slot_ofs[gi*DEPTH_LOG2 +: DEPTH_LOG2] = gi - wr_ptr;
      assign word_idx[gi*DEPTH_LOG2 +: DEPTH_LOG2] = addr_ext + slot_ofs[gi*DEPTH_LOG2 +: DEPTH_LOG2];
      assign slot_hit[gi] = (slot_ofs[gi*DEPTH_LOG2 +: DEPTH_LOG2] <= size_ext);
    end
  endgenerate


  generate
    for (gi = 0; gi < DEPTH; gi = gi + 1) begin : g_mem
      wire [DWIDTH*LEN-1:0] src_word;
      assign src_word = din >> (word_idx[gi*DEPTH_LOG2 +: DEPTH_LOG2] * DWIDTH);

      always_ff @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
          mem[gi] <= {DWIDTH{1'b0}};
        end else if (slot_hit[gi] & wr_go) begin
          mem[gi] <= src_word[DWIDTH-1:0];
        end
      end
    end
  endgenerate



  always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      ptr_ext <= {(2*WEXT){1'b0}};
    end else begin
      if (wr_go) ptr_ext[2*WEXT-1:WEXT] <= wr_ptr_ext + wr_step;
      if (rd_go) ptr_ext[WEXT-1:0]      <= rd_ptr_ext + {{(WEXT-1){1'b0}}, 1'b1};
    end
  end

  assign dout  = mem[rd_ptr];
  assign empty = (wr_ptr_ext == rd_ptr_ext);
  assign full  = (wr_ptr_ext == {~rd_ptr_ext[DEPTH_LOG2], rd_ptr_ext[DEPTH_LOG2-1:0]});



  always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) avail_r <= DEPTH;
    else        avail_r <= avail_r + {{(WEXT-1){1'b0}}, rd_go}
                         - (wr_go ? wr_step : {WEXT{1'b0}});
  end

  assign avail = avail_r;

endmodule
