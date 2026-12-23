module nvmc_cq_fifo #(
    parameter depth     = 4,
    parameter log_depth = 2,
    parameter width     = 16
) (
    input  wire            clk,
    input  wire            rst_n,
    input  wire [127:0]    ctrl_rst_n_vec,
    input  wire            push,
    input  wire [6:0]      push_ctrl_id,
    input  wire [width-1:0] push_data,
    input  wire            push_data_valid,
    input  wire            pop,
    output wire            pop_data_valid,
    output wire [width-1:0] pop_data,
    output reg             full,
    output reg             empty
);

    localparam PW = log_depth + 1;

    reg  [width-1:0] mem      [0:depth-1];
    reg  [6:0]       ctrl_id_q [0:depth-1];
    reg              valid_q   [0:depth-1];

    reg  [PW-1:0]    wptr;
    reg  [PW-1:0]    rptr;

    wire [log_depth-1:0] widx = wptr[log_depth-1:0];
    wire [log_depth-1:0] ridx = rptr[log_depth-1:0];
    wire                 wr_en = push & ~full;

    wire [PW-1:0] wptr_nxt = push ? ((wptr == {PW{1'b1}}) ? {PW{1'b0}} : (wptr + 1'b1)) : wptr;
    wire [PW-1:0] rptr_nxt = pop  ? ((rptr == {PW{1'b1}}) ? {PW{1'b0}} : (rptr + 1'b1)) : rptr;

    wire full_nxt  = (push & ~pop & (wptr_nxt[log_depth] ^ rptr[log_depth]) &
                      (wptr_nxt[log_depth-1:0] == rptr[log_depth-1:0])) ? 1'b1 :
                     pop ? 1'b0 : full;
    wire empty_nxt = (~push & pop & (rptr_nxt == wptr)) ? 1'b1 :
                     push ? 1'b0 : empty;

    always @(posedge clk) begin
        if (wr_en) begin
            mem[widx] <= push_data;
        end
    end

    integer e;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (e = 0; e < depth; e = e + 1) begin
                ctrl_id_q[e] <= 7'd0;
                valid_q[e]   <= 1'b0;
            end
        end else begin
            for (e = 0; e < depth; e = e + 1) begin
                if (push && (widx == e[log_depth-1:0])) begin
                    ctrl_id_q[e] <= push_ctrl_id;
                end
                if (!ctrl_rst_n_vec[ctrl_id_q[e]] && valid_q[e]) begin
                    valid_q[e] <= 1'b0;
                end else if (pop && (ridx == e[log_depth-1:0])) begin
                    valid_q[e] <= 1'b0;
                end else if (push && (widx == e[log_depth-1:0])) begin
                    valid_q[e] <= push_data_valid;
                end
            end
        end
    end

    assign pop_data       = mem[ridx];
    assign pop_data_valid = valid_q[ridx];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            full  <= 1'b0;
            empty <= 1'b1;
            wptr  <= {PW{1'b0}};
            rptr  <= {PW{1'b0}};
        end else begin
            full  <= full_nxt;
            empty <= empty_nxt;
            wptr  <= wptr_nxt;
            rptr  <= rptr_nxt;
        end
    end

endmodule
