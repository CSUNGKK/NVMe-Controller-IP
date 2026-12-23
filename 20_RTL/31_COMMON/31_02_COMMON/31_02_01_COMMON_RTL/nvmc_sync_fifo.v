module nvmc_sync_fifo #(
    parameter WIDTH    = 32,
    parameter DEPTH    = 8,
    parameter DEPTHLOG = $clog2(DEPTH)
)(
    input                     clk,
    input                     rst_n,
    input      [WIDTH-1:0]    data_in,
    output     [WIDTH-1:0]    data_out,
    output reg                full,
    output reg                empty,
    output     [DEPTHLOG-1:0] avail,
    input                     flush,
    input                     push,
    input                     pop
    );



    reg  [DEPTHLOG:0] wr_bin;
    reg  [DEPTHLOG:0] rd_bin;

    wire [DEPTHLOG:0] half_span = {1'b1, {DEPTHLOG{1'b0}}};


    wire push_ok = push && (pop || !full);
    wire pop_ok  = pop && !empty;

    wire [DEPTHLOG:0] wr_bin_nxt = push_ok ? (wr_bin + 1'b1) : wr_bin;
    wire [DEPTHLOG:0] rd_bin_nxt = pop_ok  ? (rd_bin + 1'b1) : rd_bin;

    wire [DEPTHLOG:0] wr_ptr = wr_bin[DEPTHLOG-1:0];
    wire [DEPTHLOG:0] rd_ptr = rd_bin[DEPTHLOG-1:0];


    wire empty_nxt = (wr_bin_nxt == rd_bin_nxt);
    wire full_nxt  = (wr_bin_nxt == (rd_bin_nxt ^ half_span));

    wire [DEPTHLOG:0] avail_raw = rd_ptr - wr_ptr;
    assign avail = empty ? {DEPTHLOG{1'b1}} : avail_raw[DEPTHLOG-1:0];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_bin <= {(DEPTHLOG+1){1'b0}};
            rd_bin <= {(DEPTHLOG+1){1'b0}};
            empty  <= 1'b1;
            full   <= 1'b0;
        end else if (flush) begin
            wr_bin <= {(DEPTHLOG+1){1'b0}};
            rd_bin <= {(DEPTHLOG+1){1'b0}};
            empty  <= 1'b1;
            full   <= 1'b0;
        end else begin
            wr_bin <= wr_bin_nxt;
            rd_bin <= rd_bin_nxt;
            empty  <= empty_nxt;
            full   <= full_nxt;
        end
    end

    reg  [WIDTH-1:0] mem [DEPTH-1:0];

    assign data_out = mem[rd_bin[DEPTHLOG-1:0]];

    always @(posedge clk) begin
        if (push_ok) begin
            mem[wr_bin[DEPTHLOG-1:0]] <= data_in;
        end
    end

endmodule
