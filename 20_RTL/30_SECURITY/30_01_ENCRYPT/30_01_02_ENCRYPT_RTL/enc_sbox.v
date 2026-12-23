module enc_sbox
(
  input  wire [127:0] s_sb_addr,
  input  wire [1:0]   s_sb_sel,
  output wire [127:0] m_sb_data
);




function [7:0] gf_mul;
  input [7:0] a;
  input [7:0] b;
  integer i;
  reg [7:0] p;
  reg [7:0] aa;
  begin
    p  = 8'h00;
    aa = a;
    for (i = 0; i < 8; i = i + 1) begin
      if (b[i])
        p = p ^ aa;
      if (aa[7])
        aa = (aa << 1) ^ 8'h1B;
      else
        aa = (aa << 1);
    end
    gf_mul = p;
  end
endfunction

function [7:0] gf_inv;
  input [7:0] a;
  reg [7:0] x2, x3, x6, x12, x15, x30, x60, x120, x240, x252;
  begin
    x2   = gf_mul(a, a);
    x3   = gf_mul(x2, a);
    x6   = gf_mul(x3, x3);
    x12  = gf_mul(x6, x6);
    x15  = gf_mul(x12, x3);
    x30  = gf_mul(x15, x15);
    x60  = gf_mul(x30, x30);
    x120 = gf_mul(x60, x60);
    x240 = gf_mul(x120, x120);
    x252 = gf_mul(x240, x12);
    gf_inv = gf_mul(x252, x2);
  end
endfunction








function [7:0] sb_enc_out;
  input [7:0] inv_x;
  begin
    sb_enc_out[0] = inv_x[0] ^ inv_x[4] ^ inv_x[5] ^ inv_x[6] ^ inv_x[7] ^ 1'b1;
    sb_enc_out[1] = inv_x[0] ^ inv_x[1] ^ inv_x[5] ^ inv_x[6] ^ inv_x[7] ^ 1'b1;
    sb_enc_out[2] = inv_x[0] ^ inv_x[1] ^ inv_x[2] ^ inv_x[6] ^ inv_x[7];
    sb_enc_out[3] = inv_x[0] ^ inv_x[1] ^ inv_x[2] ^ inv_x[3] ^ inv_x[7];
    sb_enc_out[4] = inv_x[0] ^ inv_x[1] ^ inv_x[2] ^ inv_x[3] ^ inv_x[4];
    sb_enc_out[5] = inv_x[1] ^ inv_x[2] ^ inv_x[3] ^ inv_x[4] ^ inv_x[5] ^ 1'b1;
    sb_enc_out[6] = inv_x[2] ^ inv_x[3] ^ inv_x[4] ^ inv_x[5] ^ inv_x[6] ^ 1'b1;
    sb_enc_out[7] = inv_x[3] ^ inv_x[4] ^ inv_x[5] ^ inv_x[6] ^ inv_x[7];
  end
endfunction


function [7:0] sb_dec_in;
  input [7:0] x;
  begin
    sb_dec_in[0] = x[2] ^ x[5] ^ x[7] ^ 1'b1;
    sb_dec_in[1] = x[0] ^ x[3] ^ x[6];
    sb_dec_in[2] = x[1] ^ x[4] ^ x[7] ^ 1'b1;
    sb_dec_in[3] = x[0] ^ x[2] ^ x[5];
    sb_dec_in[4] = x[1] ^ x[3] ^ x[6];
    sb_dec_in[5] = x[2] ^ x[4] ^ x[7];
    sb_dec_in[6] = x[0] ^ x[3] ^ x[5];
    sb_dec_in[7] = x[1] ^ x[4] ^ x[6];
  end
endfunction


function [7:0] sb_sm4_in;
  input [7:0] x;
  begin
    sb_sm4_in[0] = x[2] ^ x[3] ^ x[6];
    sb_sm4_in[1] = x[3] ^ x[5] ^ 1'b1;
    sb_sm4_in[2] = x[0] ^ x[2] ^ x[3] ^ x[4] ^ x[5] ^ x[6] ^ 1'b1;
    sb_sm4_in[3] = x[0] ^ x[3] ^ x[4] ^ x[5] ^ x[7] ^ 1'b1;
    sb_sm4_in[4] = x[1] ^ x[3] ^ x[4] ^ 1'b1;
    sb_sm4_in[5] = x[1] ^ x[5] ^ 1'b1;
    sb_sm4_in[6] = x[4] ^ x[6];
    sb_sm4_in[7] = x[0] ^ x[2] ^ x[3] ^ x[4] ^ x[6];
  end
endfunction


function [7:0] sb_sm4_out;
  input [7:0] inv_x;
  begin
    sb_sm4_out[0] = inv_x[0] ^ inv_x[1] ^ inv_x[4] ^ inv_x[5] ^ inv_x[6] ^ inv_x[7] ^ 1'b1;
    sb_sm4_out[1] = inv_x[0] ^ inv_x[1] ^ inv_x[3] ^ inv_x[5] ^ inv_x[7] ^ 1'b1;
    sb_sm4_out[2] = inv_x[2] ^ inv_x[4] ^ inv_x[5];
    sb_sm4_out[3] = inv_x[0] ^ inv_x[3] ^ inv_x[5] ^ inv_x[7];
    sb_sm4_out[4] = inv_x[2] ^ inv_x[4] ^ inv_x[5] ^ inv_x[6] ^ 1'b1;
    sb_sm4_out[5] = inv_x[1] ^ inv_x[2] ^ inv_x[5] ^ inv_x[7];
    sb_sm4_out[6] = inv_x[0] ^ inv_x[2] ^ inv_x[4] ^ inv_x[5] ^ inv_x[7] ^ 1'b1;
    sb_sm4_out[7] = inv_x[0] ^ inv_x[3] ^ inv_x[7] ^ 1'b1;
  end
endfunction




genvar gi;
generate
  for (gi = 0; gi < 16; gi = gi + 1) begin : g_byte
    wire [7:0] x = s_sb_addr[8*gi +: 8];
    reg  [7:0] u;
    reg  [7:0] y;

    always @(*) begin
      case (s_sb_sel)
        2'd0:    u = x;
        2'd1:    u = sb_dec_in(x);
        2'd2:    u = sb_sm4_in(x);
        default: u = 8'h00;
      endcase
    end

    always @(*) begin
      case (s_sb_sel)
        2'd0:    y = sb_enc_out(gf_inv(u));
        2'd1:    y = gf_inv(u);
        2'd2:    y = sb_sm4_out(gf_inv(u));
        default: y = 8'h00;
      endcase
    end

    assign m_sb_data[8*gi +: 8] = y;
  end
endgenerate

endmodule
