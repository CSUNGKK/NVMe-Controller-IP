module pichk_sched #(
  parameter DWIDTH    = 512,
  parameter INFO_DWID = 216,
  parameter RS_LV     = 0
) (
  input  wire                  clk,
  input  wire                  rst_n,

  input  wire                  s_req,
  input  wire [INFO_DWID-1:0]  s_info,
  input  wire                  s_src,

  input  wire [DWIDTH-1:0]     s_din,
  input  wire                  s_din_vld,
  output wire                  s_din_rdy,

  output wire [2:0]            m_crc_poly,
  output wire [2:0]            m_crc_len,
  output wire                  m_crc_en,
  output wire                  m_crc_load,
  output wire                  m_crc_clr,
  output wire [DWIDTH-1:0]     m_crc_data,
  input  wire [63:0]           s_crc_out,

  output wire [DWIDTH-1:0]     m_dout,
  output wire                  m_dout_vld,
  input  wire                  m_dout_rdy,
  output wire                  m_dout_md_indr,

  output wire [4:0]            m_sts_data,
  output wire                  m_sts_vld,
  input  wire                  m_sts_rdy,

  output wire                  m_done
);

  localparam [1:0] ST_IDLE = 2'd0;
  localparam [1:0] ST_RUN  = 2'd1;
  localparam [1:0] ST_CMP  = 2'd2;
  localparam [1:0] ST_STS  = 2'd3;

  localparam [15:0] DW = DWIDTH;

  localparam [2:0] LEN_64  = 3'd0;
  localparam [2:0] LEN_128 = 3'd1;
  localparam [2:0] LEN_192 = 3'd2;
  localparam [2:0] LEN_256 = 3'd3;
  localparam [2:0] LEN_384 = 3'd4;
  localparam [2:0] LEN_448 = 3'd5;
  localparam [2:0] LEN_512 = 3'd6;

  reg  [1:0]   state;


  reg          pi_en;
  reg          e2e_wrt;
  reg          e2e_pt_loc;
  reg  [1:0]   e2e_pt_fmt;
  reg  [1:0]   e2e_pt_type;
  reg          pract;
  reg          lba_size;
  reg  [2:0]   md_size;
  reg          rtchk;
  reg          atchk;
  reg          grdchk;
  reg          src_q;

  reg  [15:0]  app_tag;
  reg  [15:0]  app_tag_mask;
  reg          invalid_pi_err;


  wire         md8   = (md_size == 3'b001);
  wire         md16  = (md_size == 3'b010);
  wire         md64  = (md_size == 3'b011);
  wire         md_any = md8 | md16 | md64;

  wire         e2e_pt_ture = pi_en & md_any & (e2e_pt_type != 2'd0);

  wire         crc16_en = (e2e_pt_fmt == 2'd0) | (e2e_pt_fmt == 2'd3);
  wire         crc32_en = (e2e_pt_fmt == 2'd1);
  wire         crc64_en = (e2e_pt_fmt == 2'd2);


  wire [12:0]  ud_bytes = lba_size ? 13'd512 : 13'd4096;
  wire [12:0]  md_bytes = md8 ? 13'd8 : md16 ? 13'd16 : md64 ? 13'd64 : 13'd0;
  wire [12:0]  tot_bytes = ud_bytes + md_bytes;

  reg  [12:0]  bytes_left;
  reg  [12:0]  beat_bytes;
  reg  [6:0]   beat_cnt;
  reg  [6:0]   beat_num;

  wire         beat_last  = (bytes_left <= 13'd64);
  wire [12:0]  take_bytes = beat_last ? bytes_left : 13'd64;
  wire         beat_fire  = (state == ST_RUN) && s_din_vld;


  wire [15:0]  bits = {take_bytes, 3'b000};

  reg  [2:0]   len_sel;
  always @(*) begin
    if      (bits <= 10'd64)  len_sel = LEN_64;
    else if (bits <= 10'd128) len_sel = LEN_128;
    else if (bits <= 10'd192) len_sel = LEN_192;
    else if (bits <= 10'd256) len_sel = LEN_256;
    else if (bits <= 10'd384) len_sel = LEN_384;
    else if (bits <= 10'd448) len_sel = LEN_448;
    else                      len_sel = LEN_512;
  end



  wire [2:0] len_sel_c32 = (len_sel == LEN_192) ? LEN_256 :
                           (len_sel == LEN_448) ? LEN_512 : len_sel;
  wire [2:0] len_sel_c64 = len_sel_c32;



  wire [15:0] g16 = (md8 | e2e_pt_loc) ? s_din[15:0] :
                    md16 ? s_din[79:64] :
                    md64 ? s_din[DWIDTH-49:DWIDTH-64] : 16'd0;
  wire [31:0] g32 = (md16 | e2e_pt_loc) ? s_din[31:0] :
                    md64 ? s_din[DWIDTH-97:DWIDTH-128] : 32'd0;
  wire [63:0] g64 = (md16 | e2e_pt_loc) ? s_din[63:0] :
                    md64 ? s_din[DWIDTH-65:DWIDTH-128] : 64'd0;

  wire [63:0] rcv_guard = crc16_en ? {48'd0, g16} :
                          crc32_en ? {32'd0, g32} : g64;

  wire [63:0] crc_mask = crc16_en ? 64'h0000_0000_0000_ffff :
                         crc32_en ? 64'h0000_0000_ffff_ffff : 64'hffff_ffff_ffff_ffff;


  wire [DWIDTH-1:0] crc_data = s_din & ({DWIDTH{1'b1}} >> (DW - bits));

  wire [63:0] seed = crc16_en ? 64'h0000_0000_0000_0000 :
                     crc32_en ? 64'h0000_0000_ffff_ffff : 64'hffff_ffff_ffff_ffff;

  assign m_crc_poly = {crc64_en, crc32_en, crc16_en};
  assign m_crc_len  = crc16_en ? len_sel : len_sel_c32;
  assign m_crc_en   = beat_fire;
  assign m_crc_clr  = beat_fire & (beat_num == 7'd0);
  assign m_crc_load = (state == ST_IDLE) & s_req & e2e_pt_ture;
  assign m_crc_data = crc_data;




  reg  [DWIDTH-1:0]  dout_q;
  reg                md_indr_q;

  always @(*) begin
    dout_q    = s_din;
    md_indr_q = 1'b0;
    if (e2e_wrt & e2e_pt_ture & beat_last & pract) begin
      if (crc16_en) begin
        md_indr_q = 1'b1;
        if (md8)       dout_q[15:0]          = s_crc_out[15:0];
        else if (md16) dout_q[79:64]         = s_crc_out[15:0];
        else           dout_q[DWIDTH-49-:16] = s_crc_out[15:0];
      end else if (crc32_en) begin
        md_indr_q = 1'b1;
        if (md16)      dout_q[31:0]           = s_crc_out[31:0];
        else           dout_q[DWIDTH-97-:32]  = s_crc_out[31:0];
      end else begin
        md_indr_q = 1'b1;
        if (md16)      dout_q[63:0]           = s_crc_out[63:0];
        else           dout_q[DWIDTH-65-:64]  = s_crc_out[63:0];
      end
    end
  end

  assign s_din_rdy     = (state == ST_RUN) & m_dout_rdy;
  assign m_dout        = dout_q;
  assign m_dout_vld    = beat_fire;
  assign m_dout_md_indr = md_indr_q & m_dout_vld;


  wire [63:0] crc_masked = s_crc_out & crc_mask;
  wire [63:0] rcv_masked = rcv_guard & crc_mask;

  reg  guard_chk_err;
  reg  ref_tag_chk_err;
  reg  stg_tag_chk_err;
  reg  app_tag_chk_err;

  always @(*) begin
    guard_chk_err   = 1'b0;
    ref_tag_chk_err = 1'b0;
    stg_tag_chk_err = 1'b0;
    app_tag_chk_err = 1'b0;
    if (e2e_pt_ture & grdchk) begin
      if (e2e_wrt)
        guard_chk_err = (pract & ~md_indr_q) & (rcv_masked != crc_masked);
      else
        guard_chk_err = (rcv_masked != crc_masked);
    end
  end

  assign m_sts_data = {invalid_pi_err & e2e_pt_ture,
                       stg_tag_chk_err,
                       ref_tag_chk_err,
                       app_tag_chk_err,
                       guard_chk_err};
  assign m_sts_vld  = (state == ST_STS);
  assign m_done     = (state == ST_STS) & m_sts_rdy;


  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state      <= ST_IDLE;
      bytes_left <= 13'd0;
      beat_num   <= 7'd0;
      pi_en      <= 1'b0;
      e2e_wrt    <= 1'b0;
      e2e_pt_loc <= 1'b0;
      e2e_pt_fmt <= 2'd0;
      e2e_pt_type <= 2'd0;
      pract      <= 1'b0;
      lba_size   <= 1'b0;
      md_size    <= 3'd0;
      rtchk      <= 1'b0;
      atchk      <= 1'b0;
      grdchk     <= 1'b0;
      src_q      <= 1'b0;
      app_tag      <= 16'd0;
      app_tag_mask <= 16'd0;
      invalid_pi_err <= 1'b0;
    end else begin
      case (state)
        ST_IDLE: begin
          if (s_req) begin
            pi_en        <= s_info[0];
            e2e_wrt      <= s_info[1];
            e2e_pt_loc   <= s_info[2];
            e2e_pt_fmt   <= s_info[4:3];
            e2e_pt_type  <= s_info[6:5];
            pract        <= s_info[7];
            lba_size     <= s_info[8];
            md_size      <= s_info[11:9];
            rtchk        <= s_info[12];
            atchk        <= s_info[13];
            grdchk       <= s_info[14];
            app_tag      <= s_info[31:16];
            app_tag_mask <= s_info[47:32];
            invalid_pi_err <= s_info[215];
            src_q        <= s_src;
            bytes_left   <= lba_size ? 13'd512 + md_bytes : 13'd4096 + md_bytes;
            beat_num     <= 7'd0;
            state        <= ST_RUN;
          end
        end

        ST_RUN: begin
          if (beat_fire) begin
            beat_num   <= beat_num + 7'd1;
            bytes_left <= beat_last ? 13'd0 : bytes_left - 13'd64;
            state      <= beat_last ? ST_CMP : ST_RUN;
          end
        end

        ST_CMP: begin
          state <= ST_STS;
        end

        ST_STS: begin
          if (m_sts_rdy)
            state <= ST_IDLE;
        end

        default: state <= ST_IDLE;
      endcase
    end
  end


  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      beat_cnt   <= 7'd0;
      beat_bytes <= 13'd0;
    end else if (beat_fire) begin
      beat_cnt   <= beat_num;
      beat_bytes <= take_bytes;
    end
  end

endmodule
