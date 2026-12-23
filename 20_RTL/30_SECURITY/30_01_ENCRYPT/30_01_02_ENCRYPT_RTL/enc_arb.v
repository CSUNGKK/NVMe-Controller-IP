module enc_arb #(
  parameter DW    = 512,
  parameter CFGW  = 32,
  parameter RS_LV = 0
) (

  input  wire                clk,
  input  wire                rst_n,


  input  wire                a_req,
  output wire                a_ack,
  input  wire [DW-1:0]       a_din,
  input  wire                a_din_vld,
  output wire                a_din_rdy,
  output wire [DW-1:0]       a_dout,
  output wire                a_dout_vld,
  input  wire                a_dout_rdy,
  input  wire                a_hwcfg_req,
  input  wire [CFGW-1:0]     a_hwcfg_data,
  output wire                a_hwcfg_ack,
  input  wire                a_xts_tw_push,
  input  wire [127:0]        a_xts_tw_data,
  input  wire [2:0]          a_xts_tw_mem_id,
  input  wire [4:0]          a_xts_tw_ext_id,


  input  wire                b_req,
  output wire                b_ack,
  input  wire [DW-1:0]       b_din,
  input  wire                b_din_vld,
  output wire                b_din_rdy,
  output wire [DW-1:0]       b_dout,
  output wire                b_dout_vld,
  input  wire                b_dout_rdy,
  input  wire                b_hwcfg_req,
  input  wire [CFGW-1:0]     b_hwcfg_data,
  output wire                b_hwcfg_ack,
  input  wire                b_xts_tw_push,
  input  wire [127:0]        b_xts_tw_data,
  input  wire [2:0]          b_xts_tw_mem_id,
  input  wire [4:0]          b_xts_tw_ext_id,


  output wire                m_req,
  input  wire                m_ack,
  input  wire                m_busy,
  output wire [DW-1:0]       m_din,
  output wire                m_din_vld,
  input  wire                m_din_rdy,
  input  wire [DW-1:0]       m_dout,
  input  wire                m_dout_vld,
  output wire                m_dout_rdy,
  output wire                m_hwcfg_req,
  output wire [CFGW-1:0]     m_hwcfg_data,
  input  wire                m_hwcfg_ack,
  output wire                m_xts_tw_push,
  output wire [127:0]        m_xts_tw_data,
  output wire [2:0]          m_xts_tw_mem_id,
  output wire [4:0]          m_xts_tw_ext_id
);

localparam [1:0] S_IDLE = 2'd0;
localparam [1:0] S_A    = 2'd1;
localparam [1:0] S_B    = 2'd2;

reg  [1:0] state;
reg        rr;

wire sel_a = (state == S_A);
wire sel_b = (state == S_B);



wire a_act = a_req | a_din_vld;
wire b_act = b_req | b_din_vld;


wire grant_a = (state == S_IDLE) & ~m_busy & a_act & (~b_act | ~rr);
wire grant_b = (state == S_IDLE) & ~m_busy & b_act & (~a_act |  rr);




always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    state <= S_IDLE;
    rr    <= 1'b0;
  end else begin
    case (state)
      S_IDLE: begin
        if (grant_a) begin
          state <= S_A;
          rr    <= 1'b1;
        end else if (grant_b) begin
          state <= S_B;
          rr    <= 1'b0;
        end
      end
      S_A: begin
        if (!a_act && !m_busy)
          state <= S_IDLE;
      end
      S_B: begin
        if (!b_act && !m_busy)
          state <= S_IDLE;
      end
      default: begin
        state <= S_IDLE;
      end
    endcase
  end
end




assign a_ack = sel_a & m_ack;
assign b_ack = sel_b & m_ack;

assign a_din_rdy = sel_a & m_din_rdy;
assign b_din_rdy = sel_b & m_din_rdy;

assign m_dout_rdy = (sel_a & a_dout_rdy) | (sel_b & b_dout_rdy);






assign m_req     = (sel_a & a_act) | (sel_b & b_act);
assign m_din     = sel_a ? a_din : b_din;
assign m_din_vld = (sel_a & a_din_vld) | (sel_b & b_din_vld);

assign a_dout     = m_dout;
assign a_dout_vld = m_dout_vld & sel_a;
assign b_dout     = m_dout;
assign b_dout_vld = m_dout_vld & sel_b;




assign m_hwcfg_req  = sel_a ? a_hwcfg_req  : b_hwcfg_req;
assign m_hwcfg_data = sel_a ? a_hwcfg_data : b_hwcfg_data;
assign a_hwcfg_ack  = sel_a & m_hwcfg_ack;
assign b_hwcfg_ack  = sel_b & m_hwcfg_ack;

assign m_xts_tw_push   = sel_a ? a_xts_tw_push   : b_xts_tw_push;
assign m_xts_tw_data   = sel_a ? a_xts_tw_data   : b_xts_tw_data;
assign m_xts_tw_mem_id = sel_a ? a_xts_tw_mem_id : b_xts_tw_mem_id;
assign m_xts_tw_ext_id = sel_a ? a_xts_tw_ext_id : b_xts_tw_ext_id;

endmodule
