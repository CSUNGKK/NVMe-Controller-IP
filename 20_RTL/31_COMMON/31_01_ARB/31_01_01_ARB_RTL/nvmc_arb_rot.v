module nvmc_arb_rot #(
    parameter N     = 4,
    parameter IDX_W = 2
)(
    input  wire             clk,
    input  wire             rst_n,
    input  wire [N-1:0]     req,
    input  wire             arb_en,
    output reg  [N-1:0]     owner
);

    localparam [N-1:0] OWNER_INIT = {1'b1, {(N-1){1'b0}}};

    reg  [N-1:0] gnt;
    reg  [IDX_W-1:0] gnt_idx;
    wire         gnt_vld;
    wire         take_gnt;

    assign take_gnt = arb_en & gnt_vld;

    nvmc_arb_rr #(
        .N        (N),
        .IDX_W    (IDX_W),
        .PTR_INIT (0)
    ) u_rr_arb (
        .clk     (clk),
        .rst_n   (rst_n),
        .req     (req),
        .upd     (take_gnt),
        .gnt     (gnt),
        .gnt_idx (gnt_idx),
        .gnt_vld (gnt_vld)
    );

    always @(posedge clk or negedge rst_n) begin
        if (rst_n == 1'b0) begin
            owner <= OWNER_INIT;
        end else if (take_gnt == 1'b1) begin
            owner <= gnt;
        end
    end

endmodule
