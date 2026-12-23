module enc_csr #(
  parameter KEY_NUM = 16,
  parameter CFGW    = 32,
  parameter RS_LV   = 0
) (

  input  wire                 clk,
  input  wire                 rst_n,

  input  wire                 cfg_psel,
  input  wire                 cfg_penable,
  input  wire                 cfg_pwrite,
  input  wire [11:0]          cfg_paddr,
  input  wire [31:0]          cfg_pwdata,
  output wire [31:0]          cfg_prdata,
  output wire                 cfg_pready,
  output wire                 cfg_pslverr,

  input  wire                 hwcfg_req,
  input  wire [CFGW-1:0]      hwcfg_data,
  output reg                  hwcfg_ack,

  output wire [1:0]           m_cfg_algo,
  output wire                 m_cfg_dir,
  output wire [2:0]           m_cfg_mode,
  output wire [3:0]           m_cfg_key_sel,
  output wire [1:0]           m_cfg_key_len,
  output wire [4:0]           m_cfg_tw_ext_id,
  output wire                 m_cfg_cbypass,
  output wire [1:0]           m_cfg_endian,
  output wire                 m_cfg_dblk_pending,
  output wire [127:0]         m_cfg_cntv_init,
  output wire [127:0]         m_cfg_cbciv,
  output wire [127:0]         m_cfg_gcm_cnt,
  output wire [31:0]          m_cfg_cntv_step,
  output wire                 m_cfg_start,
  output wire                 m_cfg_soft_rst,

  output wire [1023:0]        m_mk,
  output wire [127:0]         m_gh_h,

  output wire                 m_key_start,
  output wire                 m_xts_start,
  output wire [3:0]           m_key_vld,

  input  wire                 s_sts_busy,
  input  wire                 s_sts_done,
  input  wire [7:0]           s_sts_err,
  input  wire                 s_key_busy,
  output wire                 intr
);

  reg         cfg_start;
  reg         cfg_soft_rst;
  reg         cfg_dblk;
  reg         cfg_key_start;
  reg         cfg_xts_start;
  reg  [1:0]  cfg_algo;
  reg         cfg_dir;
  reg  [2:0]  cfg_mode;
  reg  [1:0]  cfg_endian;
  reg         cfg_cbypass;
  reg  [3:0]  cfg_key_sel;
  reg  [1:0]  cfg_key_len;
  reg  [4:0]  cfg_tw_ext_id;
  reg  [127:0] cfg_iv;
  reg  [127:0] cfg_cntv;
  reg  [127:0] cfg_gcm;
  reg  [31:0] cfg_step;
  reg         int_en_done;
  reg         int_en_err;
  reg  [1023:0] mk_r;
  reg  [127:0] gh_h_r;
  reg  [3:0]  key_vld_r;

  reg         sts_done_q;
  reg         intr_q;

  localparam [9:0] A_CTRL      = 10'h000;
  localparam [9:0] A_KEY_START = 10'h001;
  localparam [9:0] A_XTS_START = 10'h002;
  localparam [9:0] A_STS       = 10'h003;
  localparam [9:0] A_INT_EN    = 10'h004;
  localparam [9:0] A_CNT_INCR  = 10'h005;
  localparam [9:0] A_KEY_SEL   = 10'h006;
  localparam [9:0] A_KEY_VLD   = 10'h007;
  localparam [9:0] A_MK_BASE   = 10'h008;
  localparam [9:0] A_CFG0      = 10'h028;
  localparam [9:0] A_CFG1      = 10'h029;
  localparam [9:0] A_IV_BASE   = 10'h02c;
  localparam [9:0] A_CNTV_BASE = 10'h030;
  localparam [9:0] A_GCM_BASE  = 10'h034;
  localparam [9:0] A_GHH_BASE  = 10'h038;

  wire       wr  = cfg_psel & cfg_penable & cfg_pwrite;
  wire [9:0] idx = cfg_paddr[11:2];




  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      cfg_start     <= 1'b0;
      cfg_soft_rst  <= 1'b0;
      cfg_dblk      <= 1'b0;
      cfg_key_start <= 1'b0;
      cfg_xts_start <= 1'b0;
      cfg_algo      <= 2'd0;
      cfg_dir       <= 1'b0;
      cfg_mode      <= 3'd0;
      cfg_endian    <= 2'd0;
      cfg_cbypass   <= 1'b0;
      cfg_key_sel   <= 4'd0;
      cfg_key_len   <= 2'd0;
      cfg_tw_ext_id <= 5'd0;
      cfg_iv        <= 128'd0;
      cfg_cntv      <= 128'd0;
      cfg_gcm       <= 128'd0;
      cfg_step      <= 32'd1;
      int_en_done   <= 1'b0;
      int_en_err    <= 1'b0;
      mk_r          <= 1024'd0;
      gh_h_r        <= 128'd0;
      key_vld_r     <= 4'd0;
    end else begin
      cfg_start     <= 1'b0;
      cfg_key_start <= 1'b0;
      cfg_xts_start <= 1'b0;

      if (wr) begin
        if (idx == A_CTRL) begin
          cfg_start    <= cfg_pwdata[0];
          cfg_soft_rst <= cfg_pwdata[1];
          cfg_dblk     <= cfg_pwdata[2];
        end else if (idx == A_KEY_START) begin
          cfg_key_start <= cfg_pwdata[0];
        end else if (idx == A_XTS_START) begin
          cfg_xts_start <= cfg_pwdata[0];
        end else if (idx == A_INT_EN) begin
          int_en_done <= cfg_pwdata[0];
          int_en_err  <= cfg_pwdata[1];
        end else if (idx == A_CNT_INCR) begin
          cfg_step <= cfg_pwdata;
        end else if (idx == A_KEY_SEL) begin
          cfg_key_sel <= cfg_pwdata[3:0];
        end else if (idx == A_CFG0) begin
          cfg_algo    <= cfg_pwdata[1:0];
          cfg_dir     <= cfg_pwdata[2];
          cfg_mode    <= cfg_pwdata[5:3];
          cfg_endian  <= cfg_pwdata[7:6];
          cfg_cbypass <= cfg_pwdata[8];
          cfg_key_sel <= cfg_pwdata[12:9];
        end else if (idx == A_CFG1) begin
          cfg_key_len   <= cfg_pwdata[1:0];
          cfg_tw_ext_id <= cfg_pwdata[6:2];
        end else if (idx >= A_MK_BASE && idx < A_MK_BASE + 10'd32) begin
          mk_r[32*(idx - A_MK_BASE) +: 32] <= cfg_pwdata;
        end else if (idx >= A_IV_BASE && idx < A_IV_BASE + 10'd4) begin
          cfg_iv[32*(idx - A_IV_BASE) +: 32] <= cfg_pwdata;
        end else if (idx >= A_CNTV_BASE && idx < A_CNTV_BASE + 10'd4) begin
          cfg_cntv[32*(idx - A_CNTV_BASE) +: 32] <= cfg_pwdata;
        end else if (idx >= A_GCM_BASE && idx < A_GCM_BASE + 10'd4) begin
          cfg_gcm[32*(idx - A_GCM_BASE) +: 32] <= cfg_pwdata;
        end else if (idx >= A_GHH_BASE && idx < A_GHH_BASE + 10'd4) begin
          gh_h_r[32*(idx - A_GHH_BASE) +: 32] <= cfg_pwdata;
        end
      end


      if (cfg_key_start & ~s_key_busy)
        key_vld_r[cfg_key_sel] <= 1'b1;
      else if (cfg_soft_rst)
        key_vld_r <= 4'd0;
    end
  end






  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      hwcfg_ack <= 1'b0;
    end else begin
      hwcfg_ack <= hwcfg_req & ~hwcfg_ack;
      if (hwcfg_req) begin
        cfg_algo    <= hwcfg_data[1:0];
        cfg_dir     <= hwcfg_data[2];
        cfg_mode    <= hwcfg_data[5:3];
        cfg_key_len <= hwcfg_data[7:6];
        cfg_key_sel <= hwcfg_data[11:8];
        cfg_cbypass <= hwcfg_data[12];
        cfg_endian  <= hwcfg_data[14:13];
      end
    end
  end




  reg [31:0] rdata;
  always @(*) begin
    if (idx == A_CTRL)
      rdata = {29'd0, cfg_dblk, cfg_soft_rst, cfg_start};
    else if (idx == A_KEY_START)
      rdata = {31'd0, cfg_key_start};
    else if (idx == A_XTS_START)
      rdata = {31'd0, cfg_xts_start};
    else if (idx == A_STS)
      rdata = {20'd0, s_key_busy, intr_q, s_sts_err, s_sts_done, s_sts_busy};
    else if (idx == A_INT_EN)
      rdata = {30'd0, int_en_err, int_en_done};
    else if (idx == A_CNT_INCR)
      rdata = cfg_step;
    else if (idx == A_KEY_SEL)
      rdata = {28'd0, cfg_key_sel};
    else if (idx == A_KEY_VLD)
      rdata = {28'd0, key_vld_r};
    else if (idx == A_CFG0)
      rdata = {19'd0, cfg_key_sel, cfg_cbypass, cfg_endian, cfg_mode, cfg_dir, cfg_algo};
    else if (idx == A_CFG1)
      rdata = {25'd0, cfg_tw_ext_id, cfg_key_len};
    else if (idx >= A_MK_BASE && idx < A_MK_BASE + 10'd32)
      rdata = mk_r[32*(idx - A_MK_BASE) +: 32];
    else if (idx >= A_IV_BASE && idx < A_IV_BASE + 10'd4)
      rdata = cfg_iv[32*(idx - A_IV_BASE) +: 32];
    else if (idx >= A_CNTV_BASE && idx < A_CNTV_BASE + 10'd4)
      rdata = cfg_cntv[32*(idx - A_CNTV_BASE) +: 32];
    else if (idx >= A_GCM_BASE && idx < A_GCM_BASE + 10'd4)
      rdata = cfg_gcm[32*(idx - A_GCM_BASE) +: 32];
    else if (idx >= A_GHH_BASE && idx < A_GHH_BASE + 10'd4)
      rdata = gh_h_r[32*(idx - A_GHH_BASE) +: 32];
    else
      rdata = 32'd0;
  end

  assign cfg_prdata  = cfg_psel ? rdata : 32'd0;
  assign cfg_pready  = cfg_psel & cfg_penable;
  assign cfg_pslverr = 1'b0;




  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      sts_done_q <= 1'b0;
      intr_q     <= 1'b0;
    end else begin
      sts_done_q <= s_sts_done;
      if ((s_sts_done & ~sts_done_q & int_en_done) | ((|s_sts_err) & int_en_err))
        intr_q <= 1'b1;
      else if (wr && (idx == A_STS))
        intr_q <= 1'b0;
    end
  end

  assign intr = intr_q;

  assign m_cfg_algo         = cfg_algo;
  assign m_cfg_dir          = cfg_dir;
  assign m_cfg_mode         = cfg_mode;
  assign m_cfg_key_sel      = cfg_key_sel;
  assign m_cfg_key_len      = cfg_key_len;
  assign m_cfg_tw_ext_id    = cfg_tw_ext_id;
  assign m_cfg_cbypass      = cfg_cbypass;
  assign m_cfg_endian       = cfg_endian;
  assign m_cfg_dblk_pending = cfg_dblk;
  assign m_cfg_cntv_init    = cfg_cntv;
  assign m_cfg_cbciv        = cfg_iv;
  assign m_cfg_gcm_cnt      = cfg_gcm;
  assign m_cfg_cntv_step    = cfg_step;
  assign m_cfg_start        = cfg_start;
  assign m_cfg_soft_rst     = cfg_soft_rst;
  assign m_mk               = mk_r;
  assign m_gh_h             = gh_h_r;
  assign m_key_start        = cfg_key_start & ~s_key_busy;
  assign m_xts_start        = cfg_xts_start;
  assign m_key_vld          = key_vld_r;

endmodule
