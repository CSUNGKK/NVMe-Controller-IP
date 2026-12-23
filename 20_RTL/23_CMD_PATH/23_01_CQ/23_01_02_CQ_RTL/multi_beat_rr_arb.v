module multi_beat_rr_arb #(
    parameter REQ_NUM     = 9'd256,
    parameter REQ_NUM_LOG = 8,
    parameter INIT_POS    = 8'd255
) (
    input  wire                   clk,
    input  wire                   rst_n,
    input  wire [REQ_NUM-1:0]     req,
    output reg  [REQ_NUM-1:0]     ack,
    output wire [REQ_NUM_LOG-1:0] grant,
    output reg                    arb_result_valid
);

    localparam [1:0] ARB       = 2'd0;
    localparam [1:0] ARB_GRANT = 2'd1;
    localparam [1:0] ARB_ACK   = 2'd2;
    localparam [1:0] ARB_DONE  = 2'd3;

    localparam GROUP_NUM = REQ_NUM / 64;

    reg  [1:0]             arb_state;
    reg  [1:0]             arb_state_nxt;
    reg  [REQ_NUM_LOG:0]   last_position_cnt;
    reg  [REQ_NUM_LOG+1:0] last_position_nxt;
    reg  [REQ_NUM_LOG-1:0] last_position;
    reg  [63:0]            relative_req;
    reg  [63:0]            relative_req_nxt;
    reg  [63:0]            decode_slice_en;

    wire [REQ_NUM*2-1:0]   arb_req = {req, req};
    wire [GROUP_NUM-1:0]   req_group;
    wire [REQ_NUM_LOG:0]   relat_start_pos = {1'b0, last_position} + 1'b1;
    wire [63:0]            arb_req_shift  = arb_req[relat_start_pos +: 64];


    reg                    req_found_w;
    reg  [5:0]             relat_idx;
    integer                k;
    always @(*) begin
        req_found_w = 1'b0;
        relat_idx   = 6'd0;
        for (k = 0; k < 64; k = k + 1) begin
            if (!req_found_w && relative_req[k]) begin
                relat_idx   = k[5:0];
                req_found_w = 1'b1;
            end
        end
    end

    wire req_found = (arb_state == ARB_GRANT) && req_found_w;

    genvar i;
    generate
        for (i = 0; i < GROUP_NUM; i = i + 1) begin : g_group
            assign req_group[i] = |req[64*i +: 64];
        end
    endgenerate

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            arb_state <= ARB;
        end else begin
            arb_state <= arb_state_nxt;
        end
    end

    always @(*) begin
        arb_state_nxt = arb_state;
        case (arb_state)
            ARB: begin
                if (|req_group) begin
                    arb_state_nxt = ARB_GRANT;
                end
            end
            ARB_GRANT: begin
                arb_state_nxt = req_found ? ARB_ACK : ARB;
            end
            ARB_ACK: begin
                arb_state_nxt = ARB_DONE;
            end
            ARB_DONE: begin
                arb_state_nxt = ARB;
            end
            default: begin
                arb_state_nxt = ARB;
            end
        endcase
    end

    always @(*) begin
        relative_req_nxt = |req_group ? arb_req_shift : relative_req;
    end


    always @(*) begin
        last_position_cnt = {1'b0, last_position};
        if (arb_state == ARB_GRANT) begin
            if (req_found_w) begin
                last_position_cnt = {1'b0, last_position} +
                                    {{REQ_NUM_LOG{1'b0}}, relat_idx} + 1'b1;
            end else begin
                last_position_cnt = {1'b0, last_position} + 7'd64;
            end
        end
        if (last_position_cnt >= REQ_NUM) begin
            last_position_nxt = {1'b0, last_position_cnt} - REQ_NUM;
        end else begin
            last_position_nxt = {1'b0, last_position_cnt};
        end
    end


    always @(*) begin
        decode_slice_en = 64'd0;
        if (arb_state == ARB_GRANT) begin
            decode_slice_en = 64'b1 << last_position_nxt[REQ_NUM_LOG-1:6];
        end
    end

    generate
        for (i = 0; i < GROUP_NUM; i = i + 1) begin : g_ack
            always @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    ack[i*64 +: 64] <= 64'b0;
                end else if (arb_state == ARB) begin
                    ack[i*64 +: 64] <= ack[i*64 +: 64];
                end else if ((arb_state == ARB_GRANT) && req_found_w &&
                             decode_slice_en[i]) begin
                    ack[i*64 +: 64] <= 64'b1 << last_position_nxt[5:0];
                end else begin
                    ack[i*64 +: 64] <= 64'b0;
                end
            end
        end
    endgenerate

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            last_position    <= INIT_POS[REQ_NUM_LOG-1:0];
            arb_result_valid <= 1'b0;
            relative_req     <= 64'd0;
        end else begin
            last_position    <= last_position_nxt[REQ_NUM_LOG-1:0];
            arb_result_valid <= (arb_state == ARB_GRANT) && req_found_w;
            relative_req     <= relative_req_nxt;
        end
    end

    assign grant = last_position;

endmodule
