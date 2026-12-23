module enc_round #(
  parameter RND_PER_CLK = 1,
  parameter RS_LV       = 0
) (

  input  wire          clk,
  input  wire          rst_n,

  input  wire          s_rnd_start,
  input  wire [1:0]    s_rnd_algo,
  input  wire          s_rnd_dir,
  input  wire [5:0]    s_rnd_nr,
  input  wire [127:0]  s_rnd_blk,
  input  wire [127:0]  s_rk,
  input  wire          s_rk_vld,

  output wire [5:0]    m_rk_idx,
  output wire [127:0]  m_blk,
  output wire          m_done,
  output wire          m_busy,

  output wire [127:0]  m_sb_addr,
  output wire [1:0]    m_sb_sel,
  input  wire [127:0]  s_sb_data
);

localparam [1:0] ALG_AES = 2'd0;
localparam [1:0] ALG_SM4 = 2'd1;

localparam S_IDLE = 1'b0;
localparam S_RUN  = 1'b1;

reg         state;
reg  [1:0]  algo;
reg         dir;
reg  [5:0]  cnt;
reg  [5:0]  nr;
reg  [127:0] st;
reg  [127:0] blk_o;
reg         done;

wire busy  = (state == S_RUN);
wire last  = (cnt == nr - 6'd1);




function [7:0] xt;
  input [7:0] a;
  begin
    xt = {a[6:0], 1'b0} ^ (a[7] ? 8'h1b : 8'h00);
  end
endfunction

function [7:0] m3;
  input [7:0] a;
  begin
    m3 = xt(a) ^ a;
  end
endfunction

function [7:0] m9;
  input [7:0] a;
  begin
    m9 = xt(xt(xt(a))) ^ a;
  end
endfunction

function [7:0] m11;
  input [7:0] a;
  begin
    m11 = xt(xt(xt(a))) ^ xt(a) ^ a;
  end
endfunction

function [7:0] m13;
  input [7:0] a;
  begin
    m13 = xt(xt(xt(a))) ^ xt(xt(a)) ^ a;
  end
endfunction

function [7:0] m14;
  input [7:0] a;
  begin
    m14 = xt(xt(xt(a))) ^ xt(xt(a)) ^ xt(a);
  end
endfunction




genvar c, r;

wire [127:0] isr;
wire [127:0] sr;
wire [127:0] mc;
wire [127:0] imc;

generate
  for (c = 0; c < 4; c = c + 1) begin : g_isr
    for (r = 0; r < 4; r = r + 1) begin : g_isr_r
      assign isr[8*(4*c+r) +: 8] = st[8*(4*((c-r+4)%4)+r) +: 8];
    end
  end
endgenerate

generate
  for (c = 0; c < 4; c = c + 1) begin : g_sr
    for (r = 0; r < 4; r = r + 1) begin : g_sr_r
      assign sr[8*(4*c+r) +: 8] = s_sb_data[8*(4*((c+r)%4)+r) +: 8];
    end
  end
endgenerate

generate
  for (c = 0; c < 4; c = c + 1) begin : g_mc
    wire [7:0] a0 = sr[8*(4*c+0) +: 8];
    wire [7:0] a1 = sr[8*(4*c+1) +: 8];
    wire [7:0] a2 = sr[8*(4*c+2) +: 8];
    wire [7:0] a3 = sr[8*(4*c+3) +: 8];
    assign mc[8*(4*c+0) +: 8] = xt(a0) ^ m3(a1) ^ a2 ^ a3;
    assign mc[8*(4*c+1) +: 8] = a0 ^ xt(a1) ^ m3(a2) ^ a3;
    assign mc[8*(4*c+2) +: 8] = a0 ^ a1 ^ xt(a2) ^ m3(a3);
    assign mc[8*(4*c+3) +: 8] = m3(a0) ^ a1 ^ a2 ^ xt(a3);
  end
endgenerate



wire [127:0] ark = s_sb_data ^ s_rk;

generate
  for (c = 0; c < 4; c = c + 1) begin : g_imc
    wire [7:0] a0 = ark[8*(4*c+0) +: 8];
    wire [7:0] a1 = ark[8*(4*c+1) +: 8];
    wire [7:0] a2 = ark[8*(4*c+2) +: 8];
    wire [7:0] a3 = ark[8*(4*c+3) +: 8];
    assign imc[8*(4*c+0) +: 8] = m14(a0) ^ m11(a1) ^ m13(a2) ^ m9(a3);
    assign imc[8*(4*c+1) +: 8] = m9(a0) ^ m14(a1) ^ m11(a2) ^ m13(a3);
    assign imc[8*(4*c+2) +: 8] = m13(a0) ^ m9(a1) ^ m14(a2) ^ m11(a3);
    assign imc[8*(4*c+3) +: 8] = m11(a0) ^ m13(a1) ^ m9(a2) ^ m14(a3);
  end
endgenerate




wire [31:0] sm_t   = st[95:64] ^ st[63:32] ^ st[31:0] ^ s_rk[31:0];
wire [31:0] sm_tau = s_sb_data[31:0];

function [31:0] rotl32;
  input [31:0] v;
  input integer n;
  begin
    rotl32 = (v << n) | (v >> (32 - n));
  end
endfunction

wire [31:0] sm_l = sm_tau ^ rotl32(sm_tau, 2) ^ rotl32(sm_tau, 10) ^
                   rotl32(sm_tau, 18) ^ rotl32(sm_tau, 24);




wire [127:0] sb_in = (algo == ALG_SM4) ? {96'd0, sm_t} :
                     (dir  == 1'b1)   ? isr : st;

wire [127:0] nx_aes = (algo == ALG_SM4) ? {st[95:64], st[63:32], st[31:0], st[127:96] ^ sm_l} :
                      (dir  == 1'b1)   ? (last ? ark : imc) :
                                         ((last ? sr : mc) ^ s_rk);

wire [127:0] blk_nx = (algo == ALG_SM4) ?
                      {nx_aes[31:0], nx_aes[63:32], nx_aes[95:64], nx_aes[127:96]} :
                      nx_aes;




assign m_sb_addr = sb_in;
assign m_sb_sel  = (algo == ALG_SM4) ? 2'd2 : (dir ? 2'd1 : 2'd0);




assign m_rk_idx = (state == S_IDLE) ?
                  ((algo == ALG_SM4) ? 6'd0 : (dir ? nr : 6'd0)) :
                  ((algo == ALG_SM4) ? (dir ? (6'd31 - cnt) : cnt) :
                                       (dir ? (nr - 6'd1 - cnt) : (cnt + 6'd1)));




always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    state  <= S_IDLE;
    algo   <= ALG_AES;
    dir    <= 1'b0;
    cnt    <= 6'd0;
    nr     <= 6'd0;
    st     <= 128'd0;
    blk_o  <= 128'd0;
    done   <= 1'b0;
  end else begin
    done <= 1'b0;
    case (state)
      S_IDLE: begin
        cnt <= 6'd0;
        if (s_rnd_start) begin
          state <= S_RUN;
          algo  <= s_rnd_algo;
          dir   <= s_rnd_dir;
          nr    <= s_rnd_nr;
          st    <= (s_rnd_algo == ALG_SM4) ? s_rnd_blk : (s_rnd_blk ^ s_rk);
        end
      end
      S_RUN: begin
        if (s_rk_vld) begin
          st <= nx_aes;
          if (last) begin
            state <= S_IDLE;
            blk_o <= blk_nx;
            done  <= 1'b1;
          end else begin
            cnt <= cnt + 6'd1;
          end
        end
      end
      default: begin
        state <= S_IDLE;
      end
    endcase
  end
end

assign m_blk  = blk_o;
assign m_done = done;
assign m_busy = busy;

endmodule
