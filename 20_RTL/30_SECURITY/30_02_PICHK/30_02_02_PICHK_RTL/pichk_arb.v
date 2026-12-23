module pichk_arb #(
  parameter DWIDTH    = 512,
  parameter INFO_DWID = 216,
  parameter RS_LV     = 0
) (
  input  wire                  clk,
  input  wire                  rst_n,


  input  wire [1:0]            s_req,
  input  wire [INFO_DWID-1:0]  s_info_0,
  input  wire [INFO_DWID-1:0]  s_info_1,
  output wire [1:0]            a_ack,
  input  wire [DWIDTH-1:0]     s_din_0,
  input  wire [DWIDTH-1:0]     s_din_1,
  input  wire [1:0]            s_din_vld,
  output wire [1:0]            s_din_rdy,


  input  wire                  s_done,
  output wire                  m_req,
  output wire [INFO_DWID-1:0]  m_info,
  output wire                  m_src,
  output wire [DWIDTH-1:0]     m_din,
  output wire                  m_din_vld,
  input  wire                  m_din_rdy
);

  reg  sel_q;
  reg  busy_q;
  reg  last_q;

  wire idle    = ~busy_q;
  wire grant_1 = s_req[1] & (~s_req[0] | ~last_q | busy_q);
  wire sel_nxt = busy_q ? sel_q : (s_req[0] | s_req[1]) & grant_1;


  wire sel = busy_q ? sel_q : sel_nxt;
  wire any = s_req[0] | s_req[1];

  assign a_ack[0] = any & ~sel & (busy_q | ~busy_q);
  assign a_ack[1] = any &  sel & (busy_q | ~busy_q);

  assign m_req  = busy_q | any;
  assign m_info = sel ? s_info_1 : s_info_0;
  assign m_src  = sel;
  assign m_din  = sel ? s_din_1 : s_din_0;

  assign m_din_vld = s_din_vld[sel] & (busy_q | any);

  assign s_din_rdy[0] = m_din_rdy & ~sel & (busy_q | any);
  assign s_din_rdy[1] = m_din_rdy &  sel & (busy_q | any);

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      sel_q  <= 1'b0;
      busy_q <= 1'b0;
      last_q <= 1'b0;
    end else if (idle) begin
      if (any) begin
        sel_q  <= sel_nxt;
        busy_q <= 1'b1;
        last_q <= sel_nxt;
      end
    end else if (s_done) begin
      busy_q <= 1'b0;
    end
  end

endmodule
