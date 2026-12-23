module nvmc_pcie6_sq_read_arb (
    input  wire         clk,
    input  wire         rst_n,

    input  wire [7:0]   s_req_valid,
    output wire [7:0]   s_req_ready,
    input  wire [63:0]  s_req_addr[7:0],
    input  wire [9:0]   s_req_size[7:0],
    input  wire [19:0]  s_req_reqid[7:0],
    input  wire [9:0]   s_req_aruser[7:0],

    output wire [511:0] s_rd_data[7:0],
    output wire [7:0]   s_rd_avail,
    input  wire [7:0]   s_rd_ready,
    output wire [19:0]  s_rd_respid[7:0],
    output wire [1:0]   s_rd_resp[7:0],
    output wire [9:0]   s_rd_ruser[7:0],
    output wire [7:0]   s_rd_eop,

    output wire         m_req_valid,
    input  wire         m_req_ready,
    output wire [63:0]  m_req_addr,
    output wire [9:0]   m_req_size,
    output wire [19:0]  m_req_reqid,
    output wire [9:0]   m_req_aruser,

    input  wire [511:0] m_rd_data,
    input  wire         m_rd_avail,
    output wire         m_rd_ready,
    input  wire [19:0]  m_rd_respid,
    input  wire [1:0]   m_rd_resp,
    input  wire [9:0]   m_rd_ruser,
    input  wire         m_rd_eop
);

    reg  [2:0]  ptr;
    reg  [7:0]  gnt;
    reg  [2:0]  sel_bank;
    reg  [63:0] sel_addr;
    reg  [9:0]  sel_size;
    reg  [19:0] sel_reqid;
    reg  [9:0]  sel_aruser;

    wire [7:0]  req_hi;
    wire [7:0]  req_lo;
    wire [2:0]  resp_bank;

    assign req_hi = s_req_valid & ~((8'd1 << ptr) - 8'd1);
    assign req_lo = s_req_valid &  ((8'd1 << ptr) - 8'd1);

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
        sel_bank  = 3'd0;
        sel_addr  = 64'd0;
        sel_size  = 10'd0;
        sel_reqid = 20'd0;
        sel_aruser = 10'd0;
        case (gnt)
            8'h01: begin
                sel_bank  = 3'd0;
                sel_addr  = s_req_addr[0];
                sel_size  = s_req_size[0];
                sel_reqid = s_req_reqid[0];
                sel_aruser = s_req_aruser[0];
            end
            8'h02: begin
                sel_bank  = 3'd1;
                sel_addr  = s_req_addr[1];
                sel_size  = s_req_size[1];
                sel_reqid = s_req_reqid[1];
                sel_aruser = s_req_aruser[1];
            end
            8'h04: begin
                sel_bank  = 3'd2;
                sel_addr  = s_req_addr[2];
                sel_size  = s_req_size[2];
                sel_reqid = s_req_reqid[2];
                sel_aruser = s_req_aruser[2];
            end
            8'h08: begin
                sel_bank  = 3'd3;
                sel_addr  = s_req_addr[3];
                sel_size  = s_req_size[3];
                sel_reqid = s_req_reqid[3];
                sel_aruser = s_req_aruser[3];
            end
            8'h10: begin
                sel_bank  = 3'd4;
                sel_addr  = s_req_addr[4];
                sel_size  = s_req_size[4];
                sel_reqid = s_req_reqid[4];
                sel_aruser = s_req_aruser[4];
            end
            8'h20: begin
                sel_bank  = 3'd5;
                sel_addr  = s_req_addr[5];
                sel_size  = s_req_size[5];
                sel_reqid = s_req_reqid[5];
                sel_aruser = s_req_aruser[5];
            end
            8'h40: begin
                sel_bank  = 3'd6;
                sel_addr  = s_req_addr[6];
                sel_size  = s_req_size[6];
                sel_reqid = s_req_reqid[6];
                sel_aruser = s_req_aruser[6];
            end
            8'h80: begin
                sel_bank  = 3'd7;
                sel_addr  = s_req_addr[7];
                sel_size  = s_req_size[7];
                sel_reqid = s_req_reqid[7];
                sel_aruser = s_req_aruser[7];
            end
            default: begin
                sel_bank  = 3'd0;
                sel_addr  = 64'd0;
                sel_size  = 10'd0;
                sel_reqid = 20'd0;
                sel_aruser = 10'd0;
            end
        endcase
    end

    assign m_req_valid  = |s_req_valid;
    assign m_req_addr   = sel_addr;
    assign m_req_size   = sel_size;
    assign m_req_reqid  = (sel_reqid & 20'h1FFFF) | {sel_bank, 17'b0};
    assign m_req_aruser = sel_aruser;

    assign s_req_ready = gnt & {8{m_req_ready}};

    assign resp_bank  = m_rd_respid[19:17];
    assign m_rd_ready = m_rd_avail ? s_rd_ready[resp_bank] : 1'b1;

    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin: g_resp_route
            assign s_rd_data[i]   = m_rd_data;
            assign s_rd_avail[i]  = m_rd_avail & (resp_bank == i[2:0]);
            assign s_rd_respid[i] = {3'b000, m_rd_respid[16:0]};
            assign s_rd_resp[i]   = m_rd_resp;
            assign s_rd_ruser[i]  = m_rd_ruser;
            assign s_rd_eop[i]    = m_rd_eop & (resp_bank == i[2:0]);
        end
    endgenerate

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ptr <= 3'd0;
        end else if (m_req_valid & m_req_ready) begin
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
