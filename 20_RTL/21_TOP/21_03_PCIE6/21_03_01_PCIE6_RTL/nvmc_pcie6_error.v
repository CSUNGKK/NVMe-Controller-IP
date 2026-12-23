module nvmc_pcie6_error (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [15:0] src_status,
    input  wire [15:0] w1c_clear,
    input  wire [1:0]  aer_in,
    input  wire [1:0]  flr_req,
    input  wire [1:0]  flr_done,
    output reg  [15:0] status,
    output wire        fatal_summary,
    output wire [1:0]  aer_out,
    output wire [1:0]  flr_ack
);
    reg [1:0] flr_active;
    reg [1:0] flr_ack_r;

    assign fatal_summary = |status;
    assign aer_out       = aer_in | {2{fatal_summary}};
    assign flr_ack       = flr_ack_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            status     <= 16'd0;
            flr_active <= 2'd0;
            flr_ack_r  <= 2'd0;
        end else begin
            status <= (status | src_status) & ~w1c_clear;
            flr_ack_r  <= (flr_active | flr_req) & flr_done;
            flr_active <= (flr_active | flr_req) & ~flr_done;
        end
    end
endmodule
