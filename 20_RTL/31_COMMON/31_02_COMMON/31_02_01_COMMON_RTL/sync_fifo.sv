module sync_fifo #(
    parameter integer WORD_COUNT         = 16,
    parameter integer WIDTH              = 32,
    parameter integer USE_FLOPS_FOR_ASIC = 1
)(
    input  wire                    clk,
    input  wire                    rst_n,

    input  wire                    flush,
    input  wire [WIDTH-1:0]        wr_data,
    input  wire                    push,
    input  wire                    pop,
    output wire [WIDTH-1:0]        rd_data,

    output wire                    full,
    output wire                    almost_full,
    output wire                    almost_empty,
    output wire                    empty,

    output wire                    overflow,
    output wire                    underflow,

    output wire [$clog2(WORD_COUNT+1)-1:0] word_cnt,
    output wire [$clog2(WORD_COUNT+1)-1:0] space_cnt
);
    localparam integer PTR_W   = (WORD_COUNT > 1) ? $clog2(WORD_COUNT) : 1;
    localparam integer CNT_W   = $clog2(WORD_COUNT + 1);

    localparam [PTR_W-1:0]  LAST_PTR  = WORD_COUNT - 1;
    localparam [CNT_W-1:0]  DEPTH_CNT = WORD_COUNT;

    reg  [WIDTH-1:0]     mem [0:WORD_COUNT-1];
    reg  [PTR_W-1:0]     wr_ptr;
    reg  [PTR_W-1:0]     rd_ptr;
    reg  [CNT_W-1:0]     cnt;
    reg                  overflow_r;
    reg                  underflow_r;

    wire                 push_ok;
    wire                 pop_ok;
    wire [PTR_W-1:0]     wr_ptr_nxt;
    wire [PTR_W-1:0]     rd_ptr_nxt;
    wire [CNT_W-1:0]     cnt_nxt;

    assign full         = (cnt == DEPTH_CNT);
    assign empty        = (cnt == {CNT_W{1'b0}});
    assign almost_full  = (cnt >= (DEPTH_CNT - 1));
    assign almost_empty = (cnt <= {{(CNT_W-1){1'b0}}, 1'b1});


    assign push_ok = push && ((~full) || pop);
    assign pop_ok  = pop && (~empty);

    assign rd_data   = mem[rd_ptr];
    assign word_cnt  = cnt;
    assign space_cnt = DEPTH_CNT - cnt;

    assign wr_ptr_nxt = (wr_ptr == LAST_PTR) ? {PTR_W{1'b0}} : (wr_ptr + 1'b1);
    assign rd_ptr_nxt = (rd_ptr == LAST_PTR) ? {PTR_W{1'b0}} : (rd_ptr + 1'b1);
    assign cnt_nxt    = cnt + {{(CNT_W-1){1'b0}}, push_ok} - {{(CNT_W-1){1'b0}}, pop_ok};

    assign overflow  = overflow_r;
    assign underflow = underflow_r;

    always @(posedge clk) begin
        if (push_ok) begin
            mem[wr_ptr] <= wr_data;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (rst_n == 1'b0) begin
            wr_ptr      <= {PTR_W{1'b0}};
            rd_ptr      <= {PTR_W{1'b0}};
            cnt         <= {CNT_W{1'b0}};
            overflow_r  <= 1'b0;
            underflow_r <= 1'b0;
        end else if (flush) begin
            wr_ptr      <= {PTR_W{1'b0}};
            rd_ptr      <= {PTR_W{1'b0}};
            cnt         <= {CNT_W{1'b0}};
            overflow_r  <= 1'b0;
            underflow_r <= 1'b0;
        end else begin
            if (push_ok) begin
                wr_ptr <= wr_ptr_nxt;
            end
            if (pop_ok) begin
                rd_ptr <= rd_ptr_nxt;
            end
            cnt         <= cnt_nxt;
            overflow_r  <= push && full && (~pop);
            underflow_r <= pop && empty;
        end
    end

endmodule
