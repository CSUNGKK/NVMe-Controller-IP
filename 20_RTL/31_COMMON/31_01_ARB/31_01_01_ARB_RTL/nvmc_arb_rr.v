module nvmc_arb_rr #(
    parameter N        = 8,
    parameter IDX_W    = 3,
    parameter PTR_INIT = 0
)(
    input  wire             clk,
    input  wire             rst_n,
    input  wire [N-1:0]     req,
    input  wire             upd,
    output wire [N-1:0]     gnt,
    output wire [IDX_W-1:0] gnt_idx,
    output wire             gnt_vld
);

    localparam [IDX_W-1:0] LAST_IDX = N - 1;

    reg  [IDX_W-1:0] ptr;
    reg  [IDX_W-1:0] ptr_nxt;
    reg  [N-1:0]     gnt_dec;
    integer          i;

    always @(*) begin
        gnt_dec = {N{1'b0}};
        for (i = 0; i < N; i = i + 1) begin
            if (i[IDX_W-1:0] == gnt_idx) begin
                gnt_dec[i] = 1'b1;
            end
        end
    end

    assign gnt = req & gnt_dec;


    always @(*) begin
        ptr_nxt = ptr;
        if ((upd == 1'b1) && (gnt_vld == 1'b1)) begin
            if (gnt_idx == LAST_IDX) begin
                ptr_nxt = {IDX_W{1'b0}};
            end else begin
                ptr_nxt = gnt_idx + 1'b1;
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (rst_n == 1'b0) begin
            ptr <= PTR_INIT[IDX_W-1:0];
        end else begin
            ptr <= ptr_nxt;
        end
    end

    nvmc_arb_sel #(
        .N     (N),
        .IDX_W (IDX_W)
    ) u_sel (
        .req     (req),
        .ptr     (ptr),
        .gnt_vld (gnt_vld),
        .gnt_idx (gnt_idx)
    );

endmodule
