module nvmc_arb_rr_snap #(
    parameter N     = 128,
    parameter SEL_W = 7,
    parameter GRP   = 16
)(
    input  wire             clk,
    input  wire             rst_n,
    input  wire [N-1:0]     req,
    output wire             gnt,
    output wire [SEL_W-1:0] sel
);

    localparam IDLE    = 2'd0;
    localparam GNT_INT = 2'd1;
    localparam GNT     = 2'd2;

    localparam integer GRP_NUM = (N + GRP - 1) / GRP;
    localparam integer GRP_W   = (GRP_NUM > 1) ? $clog2(GRP_NUM) : 1;
    localparam integer GRP_LOG = $clog2(GRP);
    localparam integer PAD_W   = GRP_NUM * GRP;

    localparam [SEL_W-1:0] LAST_IDX = N - 1;
    localparam [SEL_W:0]   N_EXT    = N;

    reg  [1:0]          state;
    reg  [1:0]          state_nxt;
    reg  [SEL_W-1:0]    ptr;
    reg  [SEL_W-1:0]    ptr_nxt;
    reg  [SEL_W-1:0]    sel_r;
    reg  [SEL_W-1:0]    sel_nxt;
    reg  [N-1:0]        snap;
    reg  [N-1:0]        snap_nxt;
    reg  [GRP_W-1:0]    grp;
    reg  [GRP_W-1:0]    grp_nxt;
    reg  [SEL_W-1:0]    grp_base;
    reg  [SEL_W-1:0]    grp_base_nxt;
    reg  [SEL_W-1:0]    pos;
    reg                 pos_vld;
    reg  [SEL_W-1:0]    load_ptr;
    reg  [GRP_W-1:0]    scan_grp;
    reg                 grp_hit;
    reg  [PAD_W-1:0]    snap_pad;
    integer             g;
    integer             k;

    wire                req_any;
    wire [2*N-1:0]      req_dbl;
    wire [2*N-1:0]      req_rot_full;
    wire [N-1:0]        req_rot;
    wire [SEL_W-1:0]    base_off;
    wire [SEL_W-1:0]    grp_off;
    wire [SEL_W:0]      base_sum;
    wire [SEL_W:0]      base_sub;
    wire [SEL_W-1:0]    base_wrap;
    wire [SEL_W:0]      sum_base;
    wire [SEL_W:0]      sum_sub;
    wire [SEL_W-1:0]    sum_wrap;
    wire                load_en;

    assign req_any      = |req;
    assign req_dbl      = {req, req};
    assign req_rot_full = req_dbl >> load_ptr;
    assign req_rot      = req_rot_full[N-1:0];
    assign base_off     = {{(SEL_W-GRP_W){1'b0}}, scan_grp} << GRP_LOG;
    assign grp_off      = {{(SEL_W-GRP_W){1'b0}}, grp} << GRP_LOG;
    assign base_sum     = ptr + base_off;
    assign base_sub     = base_sum - N_EXT;
    assign base_wrap    = base_sub[SEL_W-1:0];
    assign sum_base     = grp_base + pos;
    assign sum_sub      = sum_base - N_EXT;
    assign sum_wrap     = sum_sub[SEL_W-1:0];







    assign gnt = (state == GNT) && (req[sel_r] == 1'b1);
    assign sel = sel_r;

    always @(*) begin
        snap_pad = {{(PAD_W-N){1'b0}}, snap};
    end


    always @(*) begin
        scan_grp = {GRP_W{1'b0}};
        grp_hit  = 1'b0;
        for (g = 0; g < GRP_NUM; g = g + 1) begin
            if ((grp_hit == 1'b0) && ((|snap_pad[g*GRP +: GRP]) == 1'b1)) begin
                scan_grp = g[GRP_W-1:0];
                grp_hit  = 1'b1;
            end
        end
    end


    always @(*) begin
        pos     = {SEL_W{1'b0}};
        pos_vld = 1'b0;
        for (k = 0; k < GRP; k = k + 1) begin
            if ((pos_vld == 1'b0) && (snap_pad[grp_off + k[SEL_W-1:0]] == 1'b1)) begin
                pos     = k[SEL_W-1:0];
                pos_vld = 1'b1;
            end
        end
    end

    always @(*) begin
        load_ptr = ptr;
        if ((state == GNT_INT) && (pos_vld == 1'b1)) begin
            load_ptr = ptr_nxt;
        end
    end

    assign load_en = ((state == IDLE)    && (req_any    == 1'b1)) ||
                     ((state == GNT_INT) && (pos_vld    == 1'b1)) ||
                     ((state == GNT)     && (req[sel_r] == 1'b0));

    always @(*) begin
        snap_nxt = snap;
        if (load_en == 1'b1) begin
            snap_nxt = req_rot;
        end
    end


    always @(*) begin
        state_nxt = state;
        if (state == IDLE) begin
            if (req_any == 1'b1) begin
                state_nxt = (grp_hit == 1'b1) ? GNT_INT : IDLE;
            end
        end else if (state == GNT_INT) begin
            state_nxt = (pos_vld == 1'b1) ? GNT : IDLE;
        end else begin
            if (req[sel_r] == 1'b0) begin
                state_nxt = IDLE;
            end
        end
    end


    always @(*) begin
        grp_nxt      = grp;
        grp_base_nxt = grp_base;
        if ((state == IDLE) && (req_any == 1'b1)) begin
            grp_nxt      = scan_grp;
            grp_base_nxt = (base_sum >= N_EXT) ? base_wrap : base_sum[SEL_W-1:0];
        end
    end


    always @(*) begin
        sel_nxt = sel_r;
        ptr_nxt = ptr;
        if ((state == GNT_INT) && (pos_vld == 1'b1)) begin
            sel_nxt = (sum_base >= N_EXT) ? sum_wrap : sum_base[SEL_W-1:0];
            if (sel_nxt == LAST_IDX) begin
                ptr_nxt = {SEL_W{1'b0}};
            end else begin
                ptr_nxt = sel_nxt + 1'b1;
            end
        end else if (state == GNT_INT) begin





            sel_nxt = grp_base;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (rst_n == 1'b0) begin
            state    <= IDLE;
            sel_r    <= {SEL_W{1'b0}};
            ptr      <= {SEL_W{1'b0}};
            grp      <= {GRP_W{1'b0}};
            grp_base <= {SEL_W{1'b0}};
            snap     <= {N{1'b0}};
        end else begin
            state    <= state_nxt;
            sel_r    <= sel_nxt;
            ptr      <= ptr_nxt;
            grp      <= grp_nxt;
            grp_base <= grp_base_nxt;
            snap     <= snap_nxt;
        end
    end

endmodule
