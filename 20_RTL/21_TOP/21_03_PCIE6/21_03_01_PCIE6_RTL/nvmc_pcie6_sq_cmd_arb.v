module nvmc_pcie6_sq_cmd_arb (
    input  wire         clk,
    input  wire         rst_n,

    input  wire [7:0]   s_cmd_valid,
    output wire [7:0]   s_cmd_ready,
    input  wire [572:0] s_cmd[7:0],

    output wire         m_cmd_valid,
    input  wire         m_cmd_ready,
    output wire [572:0] m_cmd
);

    reg  [2:0]   ptr;
    reg  [7:0]   gnt;
    reg  [2:0]   sel_bank;
    reg  [572:0] sel_cmd;

    wire [7:0]   req_hi;
    wire [7:0]   req_lo;
    wire [23:0]  sel_qid;
    wire [23:0]  global_qid;

    assign req_hi = s_cmd_valid & ~((8'd1 << ptr) - 8'd1);
    assign req_lo = s_cmd_valid &  ((8'd1 << ptr) - 8'd1);

    always @* begin
        if (req_hi != 8'h00) begin
            gnt = req_hi & (~req_hi + 8'd1);
        end else if (req_lo != 8'h00) begin
            gnt = req_lo & (~req_lo + 8'd1);
        end else begin
            gnt = 8'h00;
        end
    end

    always @* begin
        sel_bank = 3'd0;
        sel_cmd  = 573'd0;
        case (gnt)
            8'h01: begin
                sel_bank = 3'd0;
                sel_cmd  = s_cmd[0];
            end
            8'h02: begin
                sel_bank = 3'd1;
                sel_cmd  = s_cmd[1];
            end
            8'h04: begin
                sel_bank = 3'd2;
                sel_cmd  = s_cmd[2];
            end
            8'h08: begin
                sel_bank = 3'd3;
                sel_cmd  = s_cmd[3];
            end
            8'h10: begin
                sel_bank = 3'd4;
                sel_cmd  = s_cmd[4];
            end
            8'h20: begin
                sel_bank = 3'd5;
                sel_cmd  = s_cmd[5];
            end
            8'h40: begin
                sel_bank = 3'd6;
                sel_cmd  = s_cmd[6];
            end
            8'h80: begin
                sel_bank = 3'd7;
                sel_cmd  = s_cmd[7];
            end
            default: begin
                sel_bank = 3'd0;
                sel_cmd  = 573'd0;
            end
        endcase
    end

    assign sel_qid    = sel_cmd[535:512];
    assign global_qid = sel_qid + {13'b0, sel_bank, 8'b0};

    assign m_cmd_valid = |s_cmd_valid;
    assign m_cmd       = {sel_cmd[572:536], global_qid, sel_cmd[511:0]};
    assign s_cmd_ready = gnt & {8{m_cmd_ready}};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ptr <= 3'd0;
        end else if (m_cmd_valid & m_cmd_ready) begin
            case (gnt)
                8'h01: ptr <= 3'd1;
                8'h02: ptr <= 3'd2;
                8'h04: ptr <= 3'd3;
                8'h08: ptr <= 3'd4;
                8'h10: ptr <= 3'd5;
                8'h20: ptr <= 3'd6;
                8'h40: ptr <= 3'd7;
                8'h80: ptr <= 3'd0;
                default: ptr <= ptr;
            endcase
        end else begin
            ptr <= ptr;
        end
    end
endmodule
