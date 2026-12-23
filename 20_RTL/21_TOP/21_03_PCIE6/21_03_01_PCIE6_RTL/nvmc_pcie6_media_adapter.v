module nvmc_pcie6_media_adapter (
    input  wire         clk,
    input  wire         rst_n,

    input  wire         cmd_valid,
    output wire         cmd_ready,
    input  wire [572:0] cmd,

    output reg          med_rd_valid,
    input  wire         med_rd_ready,
    output reg  [63:0]  med_rd_addr,
    input  wire [511:0] med_rd_data,
    output reg          med_rd_last,

    output reg          med_wr_valid,
    input  wire         med_wr_ready,
    output reg  [63:0]  med_wr_addr,
    output reg  [511:0] med_wr_data,
    output reg  [63:0]  med_wr_strb,
    output reg          med_wr_last,

    output reg          comp_valid,
    output reg  [10:0]  comp_qid,
    output reg  [15:0]  comp_status,
    output reg  [15:0]  comp_sq_head,
    output reg  [15:0]  comp_sq_id,
    output reg  [15:0]  comp_cmd_id,
    output reg  [31:0]  comp_dw2,
    output reg  [31:0]  comp_dw3,

    output wire         busy
);
    localparam [2:0] ST_IDLE  = 3'd0;
    localparam [2:0] ST_RD    = 3'd1;
    localparam [2:0] ST_WR    = 3'd2;
    localparam [2:0] ST_LAT   = 3'd3;
    localparam [2:0] ST_COMP  = 3'd4;

    localparam [7:0] OP_FLUSH = 8'h00;
    localparam [7:0] OP_WRITE = 8'h01;
    localparam [7:0] OP_READ  = 8'h02;
    localparam [7:0] OP_CMP   = 8'h05;
    localparam [7:0] OP_WZ    = 8'h08;
    localparam [7:0] OP_DSM   = 8'h09;

    reg [2:0]  state;
    reg [7:0]  opcode_q;
    reg [10:0] qid_q;
    reg [15:0] cid_q;
    reg [15:0] sq_head_q;
    reg [63:0] prp1_q;
    reg [15:0] nlb_q;
    reg [3:0]  beat_cnt;
    reg [3:0]  beat_total;
    reg [7:0]  lat_cnt;
    reg        legal_q;
    reg [15:0] status_q;

    wire [7:0]  dw0_op   = cmd[7:0];
    wire [15:0] dw0_cid  = cmd[31:16];
    wire [63:0] dw45_prp = {cmd[191:160], cmd[159:128]};
    wire [15:0] dw12_nlb = cmd[399:384];
    wire [10:0] meta_qid = cmd[535:525];
    wire [15:0] meta_head= cmd[551:536];

    assign cmd_ready = (state == ST_IDLE);
    assign busy      = (state != ST_IDLE);

    always @* begin
        med_rd_valid = 1'b0;
        med_rd_addr  = 64'd0;
        med_rd_last  = 1'b0;
        med_wr_valid = 1'b0;
        med_wr_addr  = 64'd0;
        med_wr_data  = 512'd0;
        med_wr_strb  = 64'hFFFF_FFFF_FFFF_FFFF;
        med_wr_last  = 1'b0;
        if (state == ST_RD) begin
            med_rd_valid = 1'b1;
            med_rd_addr  = prp1_q + {54'd0, beat_cnt, 6'd0};
            med_rd_last  = (beat_cnt == beat_total);
        end
        if (state == ST_WR) begin
            med_wr_valid = 1'b1;
            med_wr_addr  = prp1_q + {54'd0, beat_cnt, 6'd0};
            med_wr_data  = 512'd0;
            med_wr_last  = (beat_cnt == beat_total);
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= ST_IDLE;
            opcode_q   <= 8'd0;
            qid_q      <= 11'd0;
            cid_q      <= 16'd0;
            sq_head_q  <= 16'd0;
            prp1_q     <= 64'd0;
            nlb_q      <= 16'd0;
            beat_cnt   <= 4'd0;
            beat_total <= 4'd0;
            lat_cnt    <= 8'd0;
            legal_q    <= 1'b1;
            status_q   <= 16'd0;
            comp_valid <= 1'b0;
            comp_qid   <= 11'd0;
            comp_status<= 16'd0;
            comp_sq_head<= 16'd0;
            comp_sq_id <= 16'd0;
            comp_cmd_id<= 16'd0;
            comp_dw2   <= 32'd0;
            comp_dw3   <= 32'd0;
        end else begin
            comp_valid <= 1'b0;

            case (state)
                ST_IDLE: begin
                    if (cmd_valid) begin
                        opcode_q  <= dw0_op;
                        qid_q     <= meta_qid;
                        cid_q     <= dw0_cid;
                        sq_head_q <= meta_head;
                        prp1_q    <= dw45_prp;
                        beat_cnt  <= 4'd0;
                        lat_cnt   <= 8'd0;
                        legal_q   <= 1'b1;
                        status_q  <= 16'd0;
                        if (dw12_nlb > 16'd7) beat_total <= 4'd7;
                        else beat_total <= dw12_nlb[3:0];

                        if (dw0_op == OP_READ) begin
                            state <= ST_RD;
                        end else if (dw0_op == OP_WRITE || dw0_op == OP_WZ || dw0_op == OP_CMP) begin
                            if (dw12_nlb == 16'd0) begin

                                beat_total <= 4'd0;
                            end
                            state <= ST_WR;
                        end else if (dw0_op == OP_FLUSH || dw0_op == OP_DSM) begin
                            state <= ST_LAT;
                        end else begin
                            legal_q <= 1'b0;
                            status_q<= 16'h0002;
                            state   <= ST_COMP;
                        end
                    end
                end

                ST_RD: begin
                    if (med_rd_valid && med_rd_ready) begin
                        if (beat_cnt == beat_total) state <= ST_COMP;
                        else beat_cnt <= beat_cnt + 4'd1;
                    end
                end

                ST_WR: begin
                    if (med_wr_valid && med_wr_ready) begin
                        if (beat_cnt == beat_total) state <= ST_COMP;
                        else beat_cnt <= beat_cnt + 4'd1;
                    end
                end

                ST_LAT: begin
                    if (lat_cnt == 8'd7) state <= ST_COMP;
                    else lat_cnt <= lat_cnt + 8'd1;
                end

                ST_COMP: begin
                    comp_valid  <= 1'b1;
                    comp_qid    <= qid_q;
                    comp_status <= legal_q ? 16'h0000 : status_q;
                    comp_sq_head<= sq_head_q;
                    comp_sq_id  <= {5'd0, qid_q};
                    comp_cmd_id <= cid_q;
                    comp_dw2    <= 32'd0;
                    comp_dw3    <= legal_q ? 32'h0000_0000 : {16'd0, status_q};
                    state       <= ST_IDLE;
                end

                default: state <= ST_IDLE;
            endcase
        end
    end
endmodule
