module enc_key #(
  parameter KEY_NUM = 16,
  parameter RS_LV   = 0
) (

  input  wire          clk,
  input  wire          rst_n,


  input  wire          s_key_expn,
  input  wire [3:0]    s_key_sel,
  input  wire [1:0]    s_key_algo,
  input  wire [1:0]    s_key_len,
  input  wire [255:0]  s_mk,
  output wire          m_busy,


  input  wire [4:0]    s_rk_idx,
  output wire [127:0]  m_rk,
  output wire          m_rk_vld,


  input  wire          s_tw_push,
  input  wire [127:0]  s_tw_data,
  input  wire [2:0]    s_tw_mem_id,
  input  wire [4:0]    s_tw_ext_id,
  output wire [127:0]  m_tw
);

localparam [1:0] ALG_AES = 2'd0;
localparam [1:0] ALG_SM4 = 2'd1;

localparam [1:0] S_IDLE = 2'd0;
localparam [1:0] S_EXP  = 2'd1;
localparam [1:0] S_END  = 2'd2;

reg  [1:0]  state;
reg  [3:0]  grp;
reg  [1:0]  algo;
reg  [1:0]  len;
reg  [5:0]  i;
reg  [2:0]  k;
reg  [5:0]  rc;
reg  [31:0] wb0, wb1, wb2, wb3, wb4, wb5, wb6, wb7;

reg  [31:0]  rkmem [0:KEY_NUM*64-1];
reg  [127:0] twmem [0:KEY_NUM-1];




wire [3:0] nk  = (algo == ALG_SM4) ? 4'd4 :
                 (len == 2'd1) ? 4'd6 : (len == 2'd2) ? 4'd8 : 4'd4;
wire [5:0] nr  = (algo == ALG_SM4) ? 6'd32 :
                 (len == 2'd1) ? 6'd12 : (len == 2'd2) ? 6'd14 : 6'd10;
wire [5:0] wstop = (algo == ALG_SM4) ? 6'd35 : (nr << 2) + 6'd3;

wire [31:0] w_nk = (nk == 4'd4) ? wb3 : (nk == 4'd6) ? wb5 : wb7;




wire [31:0] mk0 = {s_mk[7:0],   s_mk[15:8],  s_mk[23:16], s_mk[31:24]};
wire [31:0] mk1 = {s_mk[39:32], s_mk[47:40], s_mk[55:48], s_mk[63:56]};
wire [31:0] mk2 = {s_mk[71:64], s_mk[79:72], s_mk[87:80], s_mk[95:88]};
wire [31:0] mk3 = {s_mk[103:96], s_mk[111:104], s_mk[119:112], s_mk[127:120]};
wire [31:0] mk4 = {s_mk[135:128], s_mk[143:136], s_mk[151:144], s_mk[159:152]};
wire [31:0] mk5 = {s_mk[167:160], s_mk[175:168], s_mk[183:176], s_mk[191:184]};
wire [31:0] mk6 = {s_mk[199:192], s_mk[207:200], s_mk[215:208], s_mk[223:216]};
wire [31:0] mk7 = {s_mk[231:224], s_mk[239:232], s_mk[247:240], s_mk[255:248]};




function [7:0] rcon;
  input [5:0] n;
  begin
    case (n)
      6'd1:  rcon = 8'h01;
      6'd2:  rcon = 8'h02;
      6'd3:  rcon = 8'h04;
      6'd4:  rcon = 8'h08;
      6'd5:  rcon = 8'h10;
      6'd6:  rcon = 8'h20;
      6'd7:  rcon = 8'h40;
      6'd8:  rcon = 8'h80;
      6'd9:  rcon = 8'h1b;
      default: rcon = 8'h36;
    endcase
  end
endfunction

function [31:0] ck;
  input [5:0] n;
  reg [31:0] a, b, c2, d;
  begin
    a  = 7*(4*n+0);
    b  = 7*(4*n+1);
    c2 = 7*(4*n+2);
    d  = 7*(4*n+3);
    ck = {a[7:0], b[7:0], c2[7:0], d[7:0]};
  end
endfunction

function [31:0] fk;
  input [1:0] n;
  begin
    case (n)
      2'd0: fk = 32'hA3B1BAC6;
      2'd1: fk = 32'h56AA3350;
      2'd2: fk = 32'h677D9197;
      default: fk = 32'hB27022DC;
    endcase
  end
endfunction




wire [31:0] sm_t = wb0 ^ wb1 ^ wb2 ^ ck(i - 6'd4);
wire [31:0] sb_in = (state == S_EXP) ? ((algo == ALG_SM4) ? sm_t : wb0) : 32'd0;

wire [127:0] sb_dat;

enc_sbox u_sbox (
  .s_sb_addr ( {96'd0, sb_in} ),
  .s_sb_sel  ( (algo == ALG_SM4) ? 2'd2 : 2'd0 ),
  .m_sb_data ( sb_dat )
);

wire [31:0] sub_out = sb_dat[31:0];
wire [31:0] sub_rot = {sub_out[23:0], sub_out[31:24]};
wire [31:0] sm_tp   = sub_out ^ {sub_out[18:0], sub_out[31:19]} ^
                                {sub_out[8:0],  sub_out[31:9]};

wire [31:0] fw = (k == 3'd0)                   ? (sub_rot ^ {rcon(rc), 24'd0}) :
                 ((nk == 4'd8) && (k == 3'd4)) ? sub_out : wb0;

wire [31:0] w_new = (algo == ALG_SM4) ? (wb3 ^ sm_tp) : (w_nk ^ fw);




wire [5:0]  wr_slot = (algo == ALG_SM4) ? (i - 6'd4) : i;
wire [9:0]  wr_addr = {grp, 6'd0} + {4'd0, wr_slot};

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    state <= S_IDLE;
    grp   <= 4'd0;
    algo  <= ALG_AES;
    len   <= 2'd0;
    i     <= 6'd0;
    k     <= 3'd0;
    rc    <= 6'd1;
    wb0 <= 32'd0; wb1 <= 32'd0; wb2 <= 32'd0; wb3 <= 32'd0;
    wb4 <= 32'd0; wb5 <= 32'd0; wb6 <= 32'd0; wb7 <= 32'd0;
  end else begin
    case (state)
      S_IDLE: begin
        if (s_key_expn) begin
          grp  <= s_key_sel;
          algo <= s_key_algo;
          len  <= s_key_len;
          i    <= (s_key_algo == ALG_SM4) ? 6'd4 :
                  (s_key_len == 2'd1) ? 6'd6 : (s_key_len == 2'd2) ? 6'd8 : 6'd4;
          k    <= 3'd0;
          rc   <= 6'd1;



          rkmem[{s_key_sel, 6'd0} + 10'd0] <= mk0;
          rkmem[{s_key_sel, 6'd0} + 10'd1] <= mk1;
          rkmem[{s_key_sel, 6'd0} + 10'd2] <= mk2;
          rkmem[{s_key_sel, 6'd0} + 10'd3] <= mk3;
          rkmem[{s_key_sel, 6'd0} + 10'd4] <= mk4;
          rkmem[{s_key_sel, 6'd0} + 10'd5] <= mk5;
          rkmem[{s_key_sel, 6'd0} + 10'd6] <= mk6;
          rkmem[{s_key_sel, 6'd0} + 10'd7] <= mk7;
          if (s_key_algo == ALG_SM4) begin
            wb0 <= mk3 ^ fk(2'd3);
            wb1 <= mk2 ^ fk(2'd2);
            wb2 <= mk1 ^ fk(2'd1);
            wb3 <= mk0 ^ fk(2'd0);
            wb4 <= 32'd0; wb5 <= 32'd0; wb6 <= 32'd0; wb7 <= 32'd0;
          end else if (s_key_len == 2'd1) begin
            wb0 <= mk5; wb1 <= mk4; wb2 <= mk3; wb3 <= mk2;
            wb4 <= mk1; wb5 <= mk0; wb6 <= 32'd0; wb7 <= 32'd0;
          end else if (s_key_len == 2'd2) begin
            wb0 <= mk7; wb1 <= mk6; wb2 <= mk5; wb3 <= mk4;
            wb4 <= mk3; wb5 <= mk2; wb6 <= mk1; wb7 <= mk0;
          end else begin
            wb0 <= mk3; wb1 <= mk2; wb2 <= mk1; wb3 <= mk0;
            wb4 <= 32'd0; wb5 <= 32'd0; wb6 <= 32'd0; wb7 <= 32'd0;
          end
          state <= S_EXP;
        end
      end
      S_EXP: begin
        rkmem[wr_addr] <= w_new;
        wb0 <= w_new; wb1 <= wb0; wb2 <= wb1; wb3 <= wb2;
        wb4 <= wb3;   wb5 <= wb4; wb6 <= wb5; wb7 <= wb6;
        if (k + 3'd1 == nk[2:0]) begin
          k  <= 3'd0;
          rc <= rc + 6'd1;
        end else begin
          k <= k + 3'd1;
        end
        if (i == wstop) begin
          state <= S_END;
        end else begin
          i <= i + 6'd1;
        end
      end
      S_END: begin
        state <= S_IDLE;
      end
      default: begin
        state <= S_IDLE;
      end
    endcase
  end
end




integer t;
always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    for (t = 0; t < KEY_NUM; t = t + 1)
      twmem[t] <= 128'd0;
  end else if (s_tw_push) begin
    twmem[s_tw_mem_id] <= s_tw_data;
  end
end




wire [9:0] ia  = {grp, 6'd0} + {3'd0, s_rk_idx, 2'b00};
wire [9:0] ia0 = {grp, 6'd0} + {5'd0, s_rk_idx};

wire [31:0] ra0 = rkmem[ia];
wire [31:0] ra1 = rkmem[ia + 10'd1];
wire [31:0] ra2 = rkmem[ia + 10'd2];
wire [31:0] ra3 = rkmem[ia + 10'd3];
wire [31:0] rs0 = rkmem[ia0];

assign m_rk = (algo == ALG_SM4) ? {96'd0, rs0} :
              { {ra3[7:0], ra3[15:8], ra3[23:16], ra3[31:24]},
                {ra2[7:0], ra2[15:8], ra2[23:16], ra2[31:24]},
                {ra1[7:0], ra1[15:8], ra1[23:16], ra1[31:24]},
                {ra0[7:0], ra0[15:8], ra0[23:16], ra0[31:24]} };

assign m_rk_vld = (state == S_IDLE);
assign m_busy   = (state != S_IDLE);
assign m_tw     = twmem[grp];

endmodule
