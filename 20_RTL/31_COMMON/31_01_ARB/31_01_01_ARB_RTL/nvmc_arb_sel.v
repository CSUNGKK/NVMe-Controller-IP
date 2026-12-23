module nvmc_arb_sel #(
    parameter N     = 8,
    parameter IDX_W = 3
)(
    input  wire [N-1:0]     req,
    input  wire [IDX_W-1:0] ptr,
    output wire             gnt_vld,
    output wire [IDX_W-1:0] gnt_idx
);

    reg  [IDX_W-1:0] lead;
    reg              lead_hit;
    integer          i;

    wire [2*N-1:0]   req_dbl;
    wire [2*N-1:0]   req_rot_full;
    wire [N-1:0]     req_rot;
    wire [IDX_W:0]   idx_sum;
    wire [IDX_W:0]   idx_sub;
    wire [IDX_W-1:0] idx_wrap;

    localparam [IDX_W:0] N_EXT = N;

    assign req_dbl      = {req, req};
    assign req_rot_full = req_dbl >> ptr;
    assign req_rot      = req_rot_full[N-1:0];
    assign idx_sum      = ptr + lead;
    assign idx_sub      = idx_sum - N_EXT;
    assign idx_wrap     = idx_sub[IDX_W-1:0];
    assign gnt_vld      = |req;
    assign gnt_idx      = (idx_sum >= N_EXT) ? idx_wrap : idx_sum[IDX_W-1:0];



    always @(*) begin
        lead     = {IDX_W{1'b0}};
        lead_hit = 1'b0;
        for (i = 0; i < N; i = i + 1) begin
            if ((lead_hit == 1'b0) && (req_rot[i] == 1'b1)) begin
                lead     = i[IDX_W-1:0];
                lead_hit = 1'b1;
            end
        end
    end

endmodule
