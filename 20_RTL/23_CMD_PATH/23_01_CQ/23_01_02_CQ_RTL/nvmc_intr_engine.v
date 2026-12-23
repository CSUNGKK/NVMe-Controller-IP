`timescale 1ns/1ps

module nvmc_intr_engine #(
    parameter CQ_VEC_W = 11,
    parameter STATUS_W = 12,
    parameter RS_LV    = 0
) (
    input  wire                    clk,
    input  wire                    rst_n,
    input  wire                    s_cq_valid,
    input  wire [CQ_VEC_W-1:0]     s_cq_vector,
    input  wire                    s_cq_level,
    output wire                    s_cq_ack,
    output wire                    m_intr_valid,
    output wire [CQ_VEC_W-1:0]     m_intr_vector,
    output wire                    m_intr_level,
    output wire [STATUS_W-1:0]     status_o
);

    reg [1:0] rst_sync;
    wire      rst_n_sync;

    generate
        if (RS_LV == 0) begin : g_rst_low
            always @(posedge clk or negedge rst_n) begin
                if (!rst_n)
                    rst_sync <= 2'b00;
                else
                    rst_sync <= {rst_sync[0], 1'b1};
            end
        end else begin : g_rst_high
            always @(posedge clk or posedge rst_n) begin
                if (rst_n)
                    rst_sync <= 2'b00;
                else
                    rst_sync <= {rst_sync[0], 1'b1};
            end
        end
    endgenerate

    assign rst_n_sync = rst_sync[1];

    reg [2047:0] pending;
    reg [3:0]    coalesce_cnt;




    reg  [3:0]  seg_idx;
    reg  [2:0]  grp_idx;
    reg  [3:0]  bit_idx;

    wire [10:0] low_vec;
    wire [15:0] seg_valid;
    reg  [127:0] seg_data;
    wire [7:0]  grp_valid;
    reg  [15:0] grp_data;

    genvar g;
    genvar h;
    generate
        for (g = 0; g < 16; g = g + 1) begin : g_seg_valid
            assign seg_valid[g] = |pending[((g*128)+127):(g*128)];
        end
    endgenerate


    always @(*) begin
        seg_data = 128'd0;
        case (seg_idx)
            4'd0:  seg_data = pending[127:0];
            4'd1:  seg_data = pending[255:128];
            4'd2:  seg_data = pending[383:256];
            4'd3:  seg_data = pending[511:384];
            4'd4:  seg_data = pending[639:512];
            4'd5:  seg_data = pending[767:640];
            4'd6:  seg_data = pending[895:768];
            4'd7:  seg_data = pending[1023:896];
            4'd8:  seg_data = pending[1151:1024];
            4'd9:  seg_data = pending[1279:1152];
            4'd10: seg_data = pending[1407:1280];
            4'd11: seg_data = pending[1535:1408];
            4'd12: seg_data = pending[1663:1536];
            4'd13: seg_data = pending[1791:1664];
            4'd14: seg_data = pending[1919:1792];
            default: seg_data = pending[2047:1920];
        endcase
    end

    generate
        for (h = 0; h < 8; h = h + 1) begin : g_grp_valid
            assign grp_valid[h] = |seg_data[((h*16)+15):(h*16)];
        end
    endgenerate


    always @(*) begin
        grp_data = 16'd0;
        case (grp_idx)
            3'd0: grp_data = seg_data[15:0];
            3'd1: grp_data = seg_data[31:16];
            3'd2: grp_data = seg_data[47:32];
            3'd3: grp_data = seg_data[63:48];
            3'd4: grp_data = seg_data[79:64];
            3'd5: grp_data = seg_data[95:80];
            3'd6: grp_data = seg_data[111:96];
            default: grp_data = seg_data[127:112];
        endcase
    end

    always @(*) begin
        seg_idx = 4'd0;
        if (seg_valid[0]) seg_idx = 4'd0;
        else if (seg_valid[1]) seg_idx = 4'd1;
        else if (seg_valid[2]) seg_idx = 4'd2;
        else if (seg_valid[3]) seg_idx = 4'd3;
        else if (seg_valid[4]) seg_idx = 4'd4;
        else if (seg_valid[5]) seg_idx = 4'd5;
        else if (seg_valid[6]) seg_idx = 4'd6;
        else if (seg_valid[7]) seg_idx = 4'd7;
        else if (seg_valid[8]) seg_idx = 4'd8;
        else if (seg_valid[9]) seg_idx = 4'd9;
        else if (seg_valid[10]) seg_idx = 4'd10;
        else if (seg_valid[11]) seg_idx = 4'd11;
        else if (seg_valid[12]) seg_idx = 4'd12;
        else if (seg_valid[13]) seg_idx = 4'd13;
        else if (seg_valid[14]) seg_idx = 4'd14;
        else if (seg_valid[15]) seg_idx = 4'd15;
    end

    always @(*) begin
        grp_idx = 3'd0;
        if (grp_valid[0]) grp_idx = 3'd0;
        else if (grp_valid[1]) grp_idx = 3'd1;
        else if (grp_valid[2]) grp_idx = 3'd2;
        else if (grp_valid[3]) grp_idx = 3'd3;
        else if (grp_valid[4]) grp_idx = 3'd4;
        else if (grp_valid[5]) grp_idx = 3'd5;
        else if (grp_valid[6]) grp_idx = 3'd6;
        else if (grp_valid[7]) grp_idx = 3'd7;
    end

    always @(*) begin
        bit_idx = 4'd0;
        if (grp_data[0]) bit_idx = 4'd0;
        else if (grp_data[1]) bit_idx = 4'd1;
        else if (grp_data[2]) bit_idx = 4'd2;
        else if (grp_data[3]) bit_idx = 4'd3;
        else if (grp_data[4]) bit_idx = 4'd4;
        else if (grp_data[5]) bit_idx = 4'd5;
        else if (grp_data[6]) bit_idx = 4'd6;
        else if (grp_data[7]) bit_idx = 4'd7;
        else if (grp_data[8]) bit_idx = 4'd8;
        else if (grp_data[9]) bit_idx = 4'd9;
        else if (grp_data[10]) bit_idx = 4'd10;
        else if (grp_data[11]) bit_idx = 4'd11;
        else if (grp_data[12]) bit_idx = 4'd12;
        else if (grp_data[13]) bit_idx = 4'd13;
        else if (grp_data[14]) bit_idx = 4'd14;
        else if (grp_data[15]) bit_idx = 4'd15;
    end

    assign low_vec = {seg_idx, grp_idx, bit_idx};

    assign s_cq_ack     = s_cq_valid;
    assign m_intr_valid = (pending != 2048'd0) && (coalesce_cnt == 4'd0);
    assign m_intr_vector = low_vec[CQ_VEC_W-1:0];
    assign m_intr_level  = (pending != 2048'd0);

    wire intr_fire = m_intr_valid;

    reg [STATUS_W-1:0] status_ff;
    assign status_o = status_ff;

    always @(posedge clk) begin
        if (!rst_n_sync) begin
            pending        <= 2048'd0;
            coalesce_cnt   <= 4'd0;
            status_ff      <= {STATUS_W{1'b0}};
        end else begin
            if (intr_fire)
                pending[low_vec] <= 1'b0;

            if (s_cq_valid)
                pending[s_cq_vector] <= 1'b1;

            if (s_cq_valid)
                coalesce_cnt <= 4'd8;
            else if (intr_fire)
                coalesce_cnt <= 4'd8;
            else if ((pending != 2048'd0) && (coalesce_cnt != 4'd0))
                coalesce_cnt <= coalesce_cnt - 4'd1;
        end
    end


endmodule
