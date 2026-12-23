module nvmc_rr_3req_with_ctrl (
    input  wire          clk,
    input  wire          rst_n,
    input  wire [2:0]    req,
    input  wire          re_arb,
    output reg  [2:0]    grant
);

    localparam IDLE = 2'd0;
    localparam RESU = 2'd1;

    reg  [1:0] arb_state;
    reg  [1:0] arb_state_nxt;
    reg  [2:0] grant_nxt;

    wire [2:0] rr_gnt;
    wire [1:0] rr_idx;
    wire       rr_vld;
    wire       arb_raise;

    assign arb_raise = (arb_state == IDLE) ? rr_vld : 1'b0;

    nvmc_arb_rr #(
        .N        (3),
        .IDX_W    (2),
        .PTR_INIT (0)
    ) u_rr_arb (
        .clk     (clk),
        .rst_n   (rst_n),
        .req     (req),
        .upd     (arb_raise),
        .gnt     (rr_gnt),
        .gnt_idx (rr_idx),
        .gnt_vld (rr_vld)
    );

    always @(*) begin
        arb_state_nxt = arb_state;
        if (arb_state == IDLE) begin
            if (rr_vld == 1'b1) begin
                arb_state_nxt = RESU;
            end
        end else begin
            if (re_arb == 1'b1) begin
                arb_state_nxt = IDLE;
            end
        end
    end

    always @(*) begin
        grant_nxt = grant;
        if (arb_raise == 1'b1) begin
            grant_nxt = rr_gnt;
        end else if ((arb_state == RESU) && (re_arb == 1'b1)) begin
            grant_nxt = 3'b000;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (rst_n == 1'b0) begin
            arb_state <= IDLE;
            grant     <= 3'b000;
        end else begin
            arb_state <= arb_state_nxt;
            grant     <= grant_nxt;
        end
    end

endmodule
