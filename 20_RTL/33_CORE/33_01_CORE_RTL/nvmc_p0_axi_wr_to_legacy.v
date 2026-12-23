`timescale 1ns/1ps

module nvmc_p0_axi_wr_to_legacy #(
    parameter AXI_ID_W   = 12,
    parameter AXI_ADDR_W = 64,
    parameter AXI_DATA_W = 128,
    parameter LEG_ID_W   = 13,
    parameter LEG_USER_W = 10,
    parameter LEG_SIZE_W = 13,
    parameter LEG_DATA_W = 512
) (
    input  wire                     clk,
    input  wire                     rst_n,

    input  wire [AXI_ID_W-1:0]      s_axi_awid,
    input  wire [AXI_ADDR_W-1:0]    s_axi_awaddr,
    input  wire [7:0]               s_axi_awlen,
    input  wire [2:0]               s_axi_awsize,
    input  wire [1:0]               s_axi_awburst,
    input  wire                     s_axi_awvalid,
    output wire                     s_axi_awready,

    input  wire [AXI_DATA_W-1:0]    s_axi_wdata,
    input  wire [AXI_DATA_W/8-1:0]  s_axi_wstrb,
    input  wire                     s_axi_wlast,
    input  wire                     s_axi_wvalid,
    output wire                     s_axi_wready,

    output wire [AXI_ID_W-1:0]      s_axi_bid,
    output wire [1:0]               s_axi_bresp,
    output wire                     s_axi_bvalid,
    input  wire                     s_axi_bready,

    output wire                     leg_req,
    input  wire                     leg_ack,
    output wire [LEG_ID_W-1:0]      leg_intid,
    output wire [AXI_ADDR_W-1:0]    leg_addr,
    output wire [LEG_USER_W-1:0]    leg_user,
    output wire [LEG_SIZE_W-1:0]    leg_size,
    output wire [LEG_DATA_W-1:0]    leg_data,
    input  wire [1:0]               leg_bresp,
    input  wire [LEG_ID_W-1:0]      leg_bretnid,
    input  wire                     leg_bvalid,
    output wire                     leg_bready
);

    localparam [1:0] ST_IDLE   = 2'd0;
    localparam [1:0] ST_REQ    = 2'd1;
    localparam [1:0] ST_WAIT_B = 2'd2;
    localparam [1:0] ST_B_RESP = 2'd3;

    reg [1:0]                   state;
    reg                         aw_pending;
    reg                         w_pending;
    reg [AXI_ID_W-1:0]          awid_q;
    reg [AXI_ADDR_W-1:0]        awaddr_q;
    reg [AXI_DATA_W-1:0]        wdata_q;
    reg [AXI_DATA_W/8-1:0]      wstrb_q;
    reg [1:0]                   bresp_q;
    reg                         bvalid_q;

    wire                        aw_fire;
    wire                        w_fire;

    assign s_axi_awready = (state == ST_IDLE) && !aw_pending;
    assign s_axi_wready  = (state == ST_IDLE) && !w_pending;

    assign aw_fire = s_axi_awvalid && s_axi_awready;
    assign w_fire  = s_axi_wvalid  && s_axi_wready;

    assign leg_req   = (state == ST_REQ);
    assign leg_intid = {{(LEG_ID_W-AXI_ID_W){1'b0}}, awid_q};
    assign leg_addr  = awaddr_q;
    assign leg_user  = {LEG_USER_W{1'b0}};
    assign leg_size  = {{(LEG_SIZE_W-5){1'b0}}, 5'd16};
    assign leg_data  = {{(LEG_DATA_W-AXI_DATA_W){1'b0}}, wdata_q};
    assign leg_bready = (state == ST_WAIT_B);

    assign s_axi_bid    = awid_q;
    assign s_axi_bresp  = bresp_q;
    assign s_axi_bvalid = bvalid_q;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= ST_IDLE;
            aw_pending <= 1'b0;
            w_pending  <= 1'b0;
            awid_q     <= {AXI_ID_W{1'b0}};
            awaddr_q   <= {AXI_ADDR_W{1'b0}};
            wdata_q    <= {AXI_DATA_W{1'b0}};
            wstrb_q    <= {(AXI_DATA_W/8){1'b0}};
            bresp_q    <= 2'b00;
            bvalid_q   <= 1'b0;
        end else begin
            case (state)
                ST_IDLE: begin
                    bvalid_q <= 1'b0;
                    if (aw_fire) begin
                        awid_q     <= s_axi_awid;
                        awaddr_q   <= s_axi_awaddr;
                        aw_pending <= 1'b1;
                    end
                    if (w_fire) begin
                        wdata_q    <= s_axi_wdata;
                        wstrb_q    <= s_axi_wstrb;
                        w_pending  <= 1'b1;
                    end
                    if ((aw_pending || aw_fire) && (w_pending || w_fire))
                        state <= ST_REQ;
                end
                ST_REQ: begin
                    if (leg_ack)
                        state <= ST_WAIT_B;
                end
                ST_WAIT_B: begin
                    if (leg_bvalid) begin
                        bresp_q  <= leg_bresp;
                        bvalid_q <= 1'b1;
                        state    <= ST_B_RESP;
                    end
                end
                ST_B_RESP: begin
                    if (s_axi_bready) begin
                        bvalid_q   <= 1'b0;
                        aw_pending <= 1'b0;
                        w_pending  <= 1'b0;
                        state      <= ST_IDLE;
                    end
                end
                default: begin
                    state <= ST_IDLE;
                end
            endcase
        end
    end

endmodule
