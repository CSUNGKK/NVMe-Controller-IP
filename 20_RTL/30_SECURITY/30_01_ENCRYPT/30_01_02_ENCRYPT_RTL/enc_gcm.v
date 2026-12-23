module enc_gcm #(
  parameter MULT_IMPL = 2,
  parameter RS_LV     = 0
) (

  input  wire         clk,
  input  wire         rst_n,

  input  wire [127:0] s_gh_h,
  input  wire         s_gh_req,
  input  wire [127:0] s_gh_data,
  input  wire         s_gh_vld,
  output wire         m_gh_rdy,
  input  wire         s_gh_last,

  output wire [127:0] m_gh_out,
  output wire         m_gh_out_vld
);

reg  [127:0] acc;
reg  [127:0] y;
reg  [127:0] v;
reg  [127:0] z;
reg  [7:0]   cnt;
reg          busy;
reg          last_q;
reg  [127:0] out_r;
reg          out_vld;

wire accept = s_gh_vld & ~busy;
wire [127:0] z_comb = z ^ (y[127] ? v : 128'd0);
wire [127:0] v_comb = (v >> 1) ^ (v[0] ? {8'hE1, 120'd0} : 128'd0);

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    acc     <= 128'd0;
    y       <= 128'd0;
    v       <= 128'd0;
    z       <= 128'd0;
    cnt     <= 8'd0;
    busy    <= 1'b0;
    last_q  <= 1'b0;
    out_r   <= 128'd0;
    out_vld <= 1'b0;
  end else begin
    out_vld <= 1'b0;
    if (s_gh_req) begin
      acc <= 128'd0;
    end else if (accept) begin
      y      <= acc ^ s_gh_data;
      z      <= 128'd0;
      v      <= s_gh_h;
      cnt    <= 8'd0;
      busy   <= 1'b1;
      last_q <= s_gh_last;
    end else if (busy) begin
      z   <= z_comb;
      v   <= v_comb;
      y   <= {y[126:0], 1'b0};
      cnt <= cnt + 8'd1;
      if (cnt == 8'd127) begin
        busy    <= 1'b0;
        acc     <= z_comb;
        out_r   <= z_comb;
        if (last_q)
          out_vld <= 1'b1;
      end
    end
  end
end

assign m_gh_rdy     = ~busy;
assign m_gh_out     = out_r;
assign m_gh_out_vld = out_vld;

endmodule
