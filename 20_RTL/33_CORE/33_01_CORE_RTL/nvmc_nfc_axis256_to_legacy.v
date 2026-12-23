`timescale 1ns/1ps

module nvmc_nfc_axis256_to_legacy #(
  parameter DATA_W = 256,
  parameter INFO_W = 33,
  parameter CHID_W = 2,
  parameter NLB_W  = 3,
  parameter ECC_W  = 2
) (
  input  wire                  clk,
  input  wire                  rst_n,


  input  wire [DATA_W-1:0]     s_axis_tdata,
  input  wire                  s_axis_tvalid,
  output wire                  s_axis_tready,
  input  wire                  s_axis_tlast,
  input  wire [40:0]           s_axis_tuser,


  output reg                   drbb_req,
  output reg  [INFO_W-1:0]     drbb_req_info,
  input  wire                  drbb_ack,
  output reg  [DATA_W-1:0]     drbb_din,
  output reg  [CHID_W-1:0]     drbb_din_chid,
  output reg  [NLB_W-1:0]      drbb_din_nlb,
  output reg  [ECC_W-1:0]      drbb_ecc_sts,
  output reg                   drbb_din_vld,
  input  wire                  drbb_din_rdy,
  output reg                   drbb_din_fst,
  output reg                   drbb_din_lst
);

  localparam [1:0] ST_IDLE = 2'd0;
  localparam [1:0] ST_REQ  = 2'd1;
  localparam [1:0] ST_DATA = 2'd2;

  reg [1:0]              state;
  reg                    pkt_active;
  reg [DATA_W-1:0]       data_q;
  reg [CHID_W-1:0]       chid_q;
  reg [NLB_W-1:0]        nlb_q;
  reg [ECC_W-1:0]        ecc_q;
  reg                    fst_q;
  reg                    lst_q;

  wire                   accept;
  wire                   first_beat;
  wire                   data_fire;

  assign s_axis_tready = (state == ST_IDLE);
  assign accept        = s_axis_tvalid && s_axis_tready;
  assign first_beat    = ~pkt_active;
  assign data_fire     = drbb_din_vld && drbb_din_rdy;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state         <= ST_IDLE;
      pkt_active    <= 1'b0;
      drbb_req      <= 1'b0;
      drbb_req_info <= {INFO_W{1'b0}};
      drbb_din      <= {DATA_W{1'b0}};
      drbb_din_chid <= {CHID_W{1'b0}};
      drbb_din_nlb  <= {NLB_W{1'b0}};
      drbb_ecc_sts  <= {ECC_W{1'b0}};
      drbb_din_vld  <= 1'b0;
      drbb_din_fst  <= 1'b0;
      drbb_din_lst  <= 1'b0;
      data_q        <= {DATA_W{1'b0}};
      chid_q        <= {CHID_W{1'b0}};
      nlb_q         <= {NLB_W{1'b0}};
      ecc_q         <= {ECC_W{1'b0}};
      fst_q         <= 1'b0;
      lst_q         <= 1'b0;
    end else begin
      case (state)
        ST_IDLE: begin
          drbb_req     <= 1'b0;
          drbb_din_vld <= 1'b0;
          if (accept) begin
            data_q        <= s_axis_tdata;
            chid_q        <= s_axis_tuser[34:33];
            nlb_q         <= s_axis_tuser[37:35];
            ecc_q         <= s_axis_tuser[39:38];
            fst_q         <= s_axis_tuser[40];
            lst_q         <= s_axis_tlast;
            pkt_active    <= 1'b1;
            drbb_din_fst  <= s_axis_tuser[40];
            drbb_din_lst  <= s_axis_tlast;
            if (first_beat) begin
              drbb_req      <= 1'b1;
              drbb_req_info <= s_axis_tuser[32:0];
              state         <= ST_REQ;
            end else begin
              drbb_din      <= s_axis_tdata;
              drbb_din_chid <= s_axis_tuser[34:33];
              drbb_din_nlb  <= s_axis_tuser[37:35];
              drbb_ecc_sts  <= s_axis_tuser[39:38];
              drbb_din_vld  <= 1'b1;
              state         <= ST_DATA;
            end
          end
        end

        ST_REQ: begin
          drbb_req <= 1'b1;
          if (drbb_ack) begin
            drbb_req     <= 1'b0;
            drbb_din      <= data_q;
            drbb_din_chid <= chid_q;
            drbb_din_nlb  <= nlb_q;
            drbb_ecc_sts  <= ecc_q;
            drbb_din_fst  <= fst_q;
            drbb_din_lst  <= lst_q;
            drbb_din_vld  <= 1'b1;
            state         <= ST_DATA;
          end
        end

        ST_DATA: begin
          drbb_din_vld <= 1'b1;
          if (data_fire) begin
            drbb_din_vld <= 1'b0;
            if (lst_q)
              pkt_active <= 1'b0;
            state <= ST_IDLE;
          end
        end

        default: begin
          state         <= ST_IDLE;
          drbb_req      <= 1'b0;
          drbb_din_vld  <= 1'b0;
          pkt_active    <= 1'b0;
        end
      endcase
    end
  end

endmodule
