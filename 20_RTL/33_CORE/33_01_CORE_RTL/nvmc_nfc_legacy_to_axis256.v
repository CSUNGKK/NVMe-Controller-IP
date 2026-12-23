`timescale 1ns/1ps

module nvmc_nfc_legacy_to_axis256 #(
    parameter DATA_W = 256,
    parameter INFO_W = 33,
    parameter CHID_W = 2,
    parameter NLB_W  = 3,
    parameter ECC_W  = 2
) (
    input  wire                  clk,
    input  wire                  rst_n,

    input  wire                  leg_req,
    input  wire [INFO_W-1:0]     leg_req_info,
    output wire                  leg_ack,
    input  wire [DATA_W-1:0]     leg_din,
    input  wire [CHID_W-1:0]     leg_din_chid,
    input  wire [NLB_W-1:0]      leg_din_nlb,
    input  wire [ECC_W-1:0]      leg_ecc_sts,
    input  wire                  leg_din_vld,
    output wire                  leg_din_rdy,
    input  wire                  leg_fst,
    input  wire                  leg_lst,

    output wire [DATA_W-1:0]     s_axis_tdata,
    output wire                  s_axis_tvalid,
    input  wire                  s_axis_tready,
    output wire                  s_axis_tlast,
    output wire [40:0]           s_axis_tuser
);

    localparam [1:0] ST_IDLE = 2'd0;
    localparam [1:0] ST_REQ  = 2'd1;
    localparam [1:0] ST_DATA = 2'd2;

    reg [1:0]       state;
    reg [INFO_W-1:0] info_q;

    assign leg_ack      = (state == ST_IDLE) && leg_req;
    assign leg_din_rdy  = ((state == ST_REQ) || (state == ST_DATA)) &&
                          s_axis_tready;
    assign s_axis_tvalid = ((state == ST_REQ) || (state == ST_DATA)) &&
                           leg_din_vld;
    assign s_axis_tdata  = leg_din;
    assign s_axis_tlast  = leg_lst;
    assign s_axis_tuser  = {leg_fst, leg_ecc_sts, leg_din_nlb,
                            leg_din_chid, info_q};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state  <= ST_IDLE;
            info_q <= {INFO_W{1'b0}};
        end else begin
            case (state)
                ST_IDLE: begin
                    if (leg_req) begin
                        info_q <= leg_req_info;
                        state  <= ST_REQ;
                    end
                end
                ST_REQ: begin
                    if (leg_din_vld && s_axis_tready) begin
                        if (leg_lst)
                            state <= ST_IDLE;
                        else
                            state <= ST_DATA;
                    end
                end
                ST_DATA: begin
                    if (leg_din_vld && s_axis_tready) begin
                        if (leg_lst)
                            state <= ST_IDLE;
                    end
                end
                default: begin
                    state <= ST_IDLE;
                end
            endcase
        end
    end

endmodule
