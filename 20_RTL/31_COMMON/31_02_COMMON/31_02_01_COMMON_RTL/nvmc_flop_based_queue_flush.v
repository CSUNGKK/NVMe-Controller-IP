module nvmc_flop_based_queue_flush (

    clk,
    rst_n,
    push,
    pop,
    empty,
    flush,
    full,
    data_in,
    data_out
);

    parameter width     = 4;
    parameter depth     = 8;
    parameter depth_log = 3;

    input              clk;
    input              rst_n;
    input              push;
    input              pop;
    output             empty;
    input              flush;
    output             full;
    input  [width-1:0] data_in;
    output [width-1:0] data_out;

    reg  [depth_log-1:0] wr_ptr;
    reg  [depth_log-1:0] rd_ptr;
    reg  [depth_log:0]   count;
    reg                  full_r;
    reg                  empty_r;

    wire push_ok = push & ~full_r;
    wire pop_ok  = pop  & ~empty_r;



    wire [depth_log-1:0] wr_ptr_inc = (wr_ptr == depth - 1) ? {depth_log{1'b0}} : wr_ptr + 1'b1;
    wire [depth_log-1:0] rd_ptr_inc = (rd_ptr == depth - 1) ? {depth_log{1'b0}} : rd_ptr + 1'b1;

    wire [depth_log+1:0] cnt_delta = {{(depth_log+1){1'b0}}, push_ok} -
                                     {{(depth_log+1){1'b0}}, pop_ok};
    wire [depth_log+1:0] cnt_sum   = {1'b0, count} + cnt_delta;
    wire [depth_log:0]   count_aft = cnt_sum[depth_log:0];

    assign empty = empty_r;
    assign full  = full_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr  <= {depth_log{1'b0}};
            rd_ptr  <= {depth_log{1'b0}};
            count   <= {(depth_log+1){1'b0}};
            empty_r <= 1'b1;
            full_r  <= 1'b0;
        end else if (flush) begin
            wr_ptr  <= {depth_log{1'b0}};
            rd_ptr  <= {depth_log{1'b0}};
            count   <= {(depth_log+1){1'b0}};
            empty_r <= 1'b1;
            full_r  <= 1'b0;
        end else begin
            if (push_ok) wr_ptr <= wr_ptr_inc;
            if (pop_ok)  rd_ptr <= rd_ptr_inc;
            count   <= count_aft;
            empty_r <= (count_aft == {(depth_log+1){1'b0}});
            full_r  <= (count_aft == depth);
        end
    end

    reg [width-1:0] mem [depth-1:0];
    integer i;

    assign data_out = mem[rd_ptr];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < depth; i = i + 1) begin
                mem[i] <= {width{1'b0}};
            end
        end else if (push_ok) begin
            mem[wr_ptr] <= data_in;
        end
    end

endmodule
