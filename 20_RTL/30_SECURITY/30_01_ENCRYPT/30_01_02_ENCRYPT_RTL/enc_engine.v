module enc_engine #(
  parameter DW          = 512,
  parameter KEY_NUM     = 16,
  parameter CFGW        = 32,
  parameter RND_PER_CLK = 1,
  parameter GCM_EN      = 1,
  parameter RS_LV       = 0
) (

  input  wire            clk,
  input  wire            rst_n,
  input  wire            test_mode,
  input  wire            scan_en,
  input  wire            ext_rst_n,
  input  wire            clk_en,

  input  wire            cfg_psel,
  input  wire            cfg_penable,
  input  wire            cfg_pwrite,
  input  wire [11:0]     cfg_paddr,
  input  wire [31:0]     cfg_pwdata,
  output wire [31:0]     cfg_prdata,
  output wire            cfg_pready,
  output wire            cfg_pslverr,

  input  wire            job_req,
  output wire            job_ack,
  output wire            job_busy,
  input  wire [DW-1:0]   din,
  input  wire            din_vld,
  output wire            din_rdy,
  output wire [DW-1:0]   dout,
  output wire            dout_vld,
  input  wire            dout_rdy,

  input  wire            hwcfg_req,
  input  wire [CFGW-1:0] hwcfg_data,
  output wire            hwcfg_ack,

  input  wire            xts_tw_push,
  input  wire [127:0]    xts_tw_data,
  input  wire [2:0]      xts_tw_mem_id,
  input  wire [4:0]      xts_tw_ext_id,

  output wire            intr
);

localparam LANE_N = DW / 128;

wire        sched_key_expn;
wire [3:0]  sched_key_sel;
wire [1:0]  sched_key_algo;
wire [1:0]  sched_key_len;
wire [255:0] sched_key_mk;

wire        csr_key_start;
wire        csr_xts_start;
wire [3:0]  csr_key_vld;
wire        key_preload;
wire        key_expn;
wire [3:0]  key_sel;
wire [1:0]  key_algo;
wire [1:0]  key_len;
wire [255:0] key_mk;
wire        key_busy;
wire        rk_vld;
wire [127:0] rk_bus;

wire [1:0]   cfg_algo;
wire         cfg_dir;
wire [2:0]   cfg_mode;
wire [3:0]   cfg_key_sel;
wire [1:0]   cfg_key_len;
wire [4:0]   cfg_tw_ext_id;
wire         cfg_cbypass;
wire [1:0]   cfg_endian;
wire         cfg_dblk;
wire [127:0] cfg_cntv;
wire [127:0] cfg_iv;
wire [127:0] cfg_gcm;
wire [31:0]  cfg_step;
wire         cfg_start;
wire         cfg_soft_rst;
wire [1023:0] cfg_mk_win;

wire [255:0] cfg_mk = cfg_mk_win[{cfg_key_sel[1:0], 8'd0} +: 256];
wire [127:0] cfg_gh_h;

wire         sts_busy;
wire         sts_done;
wire [7:0]   sts_err;





wire         job_req_int;
assign job_req_int = job_req | din_vld | sts_busy;



assign job_busy = sts_busy;

enc_csr #(
  .KEY_NUM (KEY_NUM),
  .CFGW    (CFGW),
  .RS_LV   (RS_LV)
) u_csr (
  .clk              (clk),
  .rst_n            (rst_n),
  .cfg_psel         (cfg_psel),
  .cfg_penable      (cfg_penable),
  .cfg_pwrite       (cfg_pwrite),
  .cfg_paddr        (cfg_paddr),
  .cfg_pwdata       (cfg_pwdata),
  .cfg_prdata       (cfg_prdata),
  .cfg_pready       (cfg_pready),
  .cfg_pslverr      (cfg_pslverr),
  .hwcfg_req        (hwcfg_req),
  .hwcfg_data       (hwcfg_data),
  .hwcfg_ack        (hwcfg_ack),
  .m_cfg_algo       (cfg_algo),
  .m_cfg_dir        (cfg_dir),
  .m_cfg_mode       (cfg_mode),
  .m_cfg_key_sel    (cfg_key_sel),
  .m_cfg_key_len    (cfg_key_len),
  .m_cfg_tw_ext_id  (cfg_tw_ext_id),
  .m_cfg_cbypass    (cfg_cbypass),
  .m_cfg_endian     (cfg_endian),
  .m_cfg_dblk_pending (cfg_dblk),
  .m_cfg_cntv_init  (cfg_cntv),
  .m_cfg_cbciv      (cfg_iv),
  .m_cfg_gcm_cnt    (cfg_gcm),
  .m_cfg_cntv_step  (cfg_step),
  .m_cfg_start      (cfg_start),
  .m_cfg_soft_rst   (cfg_soft_rst),
  .m_mk             (cfg_mk_win),
  .m_gh_h           (cfg_gh_h),
  .m_key_start      (csr_key_start),
  .m_xts_start      (csr_xts_start),
  .m_key_vld        (csr_key_vld),
  .s_key_busy       (key_busy),
  .s_sts_busy       (sts_busy),
  .s_sts_done       (sts_done),
  .s_sts_err        (sts_err),
  .intr             (intr)
);




wire [3:0]   lane_start;
wire [1:0]   lane_algo;
wire         lane_dir;
wire [5:0]   lane_nr;
wire [DW-1:0] lane_blk;
wire [DW-1:0] lane_out;
wire [3:0]   lane_done;
wire [3:0]   lane_busy;

wire [5:0]   rk_idx_v [0:3];

wire [5:0] rk_idx = (lane_busy[0] ? rk_idx_v[0] : 6'd0) |
                    (lane_busy[1] ? rk_idx_v[1] : 6'd0) |
                    (lane_busy[2] ? rk_idx_v[2] : 6'd0) |
                    (lane_busy[3] ? rk_idx_v[3] : 6'd0);

genvar l;
generate
  for (l = 0; l < 4; l = l + 1) begin : g_lane
    wire [127:0] sb_addr;
    wire [1:0]   sb_sel;
    wire [127:0] sb_data;

    enc_sbox u_sbox (
      .s_sb_addr (sb_addr),
      .s_sb_sel  (sb_sel),
      .m_sb_data (sb_data)
    );

    enc_round #(
      .RND_PER_CLK (RND_PER_CLK),
      .RS_LV       (RS_LV)
    ) u_rnd (
      .clk        (clk),
      .rst_n      (rst_n),
      .s_rnd_start(lane_start[l]),
      .s_rnd_algo (lane_algo),
      .s_rnd_dir  (lane_dir),
      .s_rnd_nr   (lane_nr),
      .s_rnd_blk  (lane_blk[128*l +: 128]),
      .s_rk       (rk_bus),
      .s_rk_vld   (rk_vld),
      .m_rk_idx   (rk_idx_v[l]),
      .m_blk      (lane_out[128*l +: 128]),
      .m_done     (lane_done[l]),
      .m_busy     (lane_busy[l]),
      .m_sb_addr  (sb_addr),
      .m_sb_sel   (sb_sel),
      .s_sb_data  (sb_data)
    );
  end
endgenerate




wire [127:0] key_tw_unused;


assign key_preload = csr_key_start & ~key_busy & ~sched_key_expn;
assign key_expn    = sched_key_expn | key_preload;
assign key_sel     = key_preload ? cfg_key_sel : sched_key_sel;
assign key_algo    = key_preload ? cfg_algo    : sched_key_algo;
assign key_len     = key_preload ? cfg_key_len : sched_key_len;
assign key_mk      = key_preload ? cfg_mk      : sched_key_mk;

enc_key #(
  .KEY_NUM (KEY_NUM),
  .RS_LV   (RS_LV)
) u_key (
  .clk          (clk),
  .rst_n        (rst_n),
  .s_key_expn   (key_expn),
  .s_key_sel    (key_sel),
  .s_key_algo   (key_algo),
  .s_key_len    (key_len),
  .s_mk         (key_mk),
  .m_busy       (key_busy),
  .s_rk_idx     (rk_idx[4:0]),
  .m_rk         (rk_bus),
  .m_rk_vld     (rk_vld),
  .s_tw_push    (xts_tw_push),
  .s_tw_data    (xts_tw_data),
  .s_tw_mem_id  (xts_tw_mem_id),
  .s_tw_ext_id  (xts_tw_ext_id),
  .m_tw         (key_tw_unused)
);




wire        gh_req;
wire [127:0] gh_data;
wire        gh_vld;
wire        gh_rdy;
wire [127:0] gh_out;
wire        gh_out_vld;
wire [127:0] gh_h;

generate
  if (GCM_EN != 0) begin : g_gcm
    enc_gcm #(
      .MULT_IMPL (2),
      .RS_LV     (RS_LV)
    ) u_gcm (
      .clk          (clk),
      .rst_n        (rst_n),
      .s_gh_h       (gh_h),
      .s_gh_req     (gh_req),
      .s_gh_data    (gh_data),
      .s_gh_vld     (gh_vld),
      .m_gh_rdy     (gh_rdy),
      .s_gh_last    (1'b1),
      .m_gh_out     (gh_out),
      .m_gh_out_vld (gh_out_vld)
    );
  end else begin : g_no_gcm
    assign gh_rdy       = 1'b1;
    assign gh_out       = 128'd0;
    assign gh_out_vld   = 1'b0;
  end
endgenerate




enc_sched #(
  .DW          (DW),
  .RND_PER_CLK (RND_PER_CLK),
  .GCM_EN      (GCM_EN),
  .RS_LV       (RS_LV)
) u_sched (
  .clk              (clk),
  .rst_n            (rst_n),
  .s_cfg_start      (cfg_start),
  .s_cfg_algo       (cfg_algo),
  .s_cfg_dir        (cfg_dir),
  .s_cfg_mode       (cfg_mode),
  .s_cfg_key_sel    (cfg_key_sel),
  .s_cfg_key_len    (cfg_key_len),
  .s_cfg_cntv_init  (cfg_cntv),
  .s_cfg_cbciv      (cfg_iv),
  .s_cfg_gcm_cnt    (cfg_gcm),
  .s_cfg_cntv_step  (cfg_step),
  .s_mk             (cfg_mk),
  .s_gh_h           (cfg_gh_h),
  .m_sts_busy       (sts_busy),
  .m_sts_done       (sts_done),
  .m_sts_err        (sts_err),
  .s_req            (job_req_int),
  .s_ack            (job_ack),
  .s_din            (din),
  .s_din_vld        (din_vld),
  .s_din_rdy        (din_rdy),
  .m_dout           (dout),
  .m_dout_vld       (dout_vld),
  .m_dout_rdy       (dout_rdy),
  .m_rnd_start      (lane_start),
  .m_rnd_algo       (lane_algo),
  .m_rnd_dir        (lane_dir),
  .m_rnd_nr         (lane_nr),
  .m_rnd_blk        (lane_blk),
  .s_rnd_blk        (lane_out),
  .s_rnd_done       (lane_done),
  .s_rnd_busy       (lane_busy),
  .m_key_expn       (sched_key_expn),
  .m_key_sel        (sched_key_sel),
  .m_key_algo       (sched_key_algo),
  .m_key_len        (sched_key_len),
  .m_mk             (sched_key_mk),
  .s_key_busy       (key_busy),
  .m_gh_h           (gh_h),
  .m_gh_req         (gh_req),
  .m_gh_data        (gh_data),
  .m_gh_vld         (gh_vld),
  .s_gh_rdy         (gh_rdy),
  .s_gh_out         (gh_out),
  .s_gh_out_vld     (gh_out_vld)
);

endmodule
