module enc_sched #(
  parameter DW          = 512,
  parameter RND_PER_CLK = 1,
  parameter GCM_EN      = 1,
  parameter RS_LV       = 0
) (

  input  wire                 clk,
  input  wire                 rst_n,


  input  wire                 s_cfg_start,
  input  wire [1:0]           s_cfg_algo,
  input  wire                 s_cfg_dir,
  input  wire [2:0]           s_cfg_mode,
  input  wire [3:0]           s_cfg_key_sel,
  input  wire [1:0]           s_cfg_key_len,
  input  wire [127:0]         s_cfg_cntv_init,
  input  wire [127:0]         s_cfg_cbciv,
  input  wire [127:0]         s_cfg_gcm_cnt,
  input  wire [31:0]          s_cfg_cntv_step,
  input  wire [255:0]         s_mk,
  input  wire [127:0]         s_gh_h,

  output wire                 m_sts_busy,
  output wire                 m_sts_done,
  output wire [7:0]           m_sts_err,


  input  wire                 s_req,
  output wire                 s_ack,
  input  wire [DW-1:0]        s_din,
  input  wire                 s_din_vld,
  output wire                 s_din_rdy,
  output wire [DW-1:0]        m_dout,
  output wire                 m_dout_vld,
  input  wire                 m_dout_rdy,


  output reg  [3:0]           m_rnd_start,
  output wire [1:0]           m_rnd_algo,
  output wire                 m_rnd_dir,
  output wire [5:0]           m_rnd_nr,
  output reg  [DW-1:0]        m_rnd_blk,
  input  wire [DW-1:0]        s_rnd_blk,
  input  wire [3:0]           s_rnd_done,
  input  wire [3:0]           s_rnd_busy,


  output reg                  m_key_expn,
  output reg  [3:0]           m_key_sel,
  output wire [1:0]           m_key_algo,
  output wire [1:0]           m_key_len,
  output wire [255:0]         m_mk,
  input  wire                 s_key_busy,


  output wire [127:0]         m_gh_h,
  output reg                  m_gh_req,
  output reg  [127:0]         m_gh_data,
  output reg                  m_gh_vld,
  input  wire                 s_gh_rdy,
  input  wire [127:0]         s_gh_out,
  input  wire                 s_gh_out_vld
);

localparam S_IDLE = 2'd0;
localparam S_KEY  = 2'd1;
localparam S_RUN  = 2'd2;
localparam S_END  = 2'd3;

reg  [1:0]  state;
reg  [1:0]  algo;
reg         dir;
reg  [2:0]  mode;
reg  [3:0]  key_sel;
reg  [1:0]  key_len;
reg  [5:0]  nr;
reg  [127:0] chain;
reg  [127:0] gcm_cnt;
reg  [31:0]  step;
reg         out_vld;
reg  [DW-1:0] out_r;
reg  [7:0]  err;
reg         done_q;

wire lanes_free = ~(|s_rnd_busy);
wire out_free   = ~out_vld | m_dout_rdy;




wire [127:0] blk0 = s_din[127:0];
wire [127:0] blk1 = s_din[255:128];
wire [127:0] blk2 = s_din[383:256];
wire [127:0] blk3 = s_din[511:384];

wire [127:0] cnt0 = chain;
wire [127:0] cnt1 = chain + {96'd0, step};
wire [127:0] cnt2 = chain + {95'd0, step, 1'b0};
wire [127:0] cnt3 = chain + {94'd0, step, 2'b00};

wire [127:0] tw0 = chain;
wire [127:0] tw1 = {chain[126:0], 1'b0} ^ (chain[127] ? 128'h87 : 128'd0);
wire [127:0] tw2 = {tw1[126:0], 1'b0}   ^ (tw1[127]   ? 128'h87 : 128'd0);
wire [127:0] tw3 = {tw2[126:0], 1'b0}   ^ (tw2[127]   ? 128'h87 : 128'd0);

reg [DW-1:0] blk_x;
always @(*) begin
  case (mode)
    3'd1: begin
      if (!dir) begin
        blk_x = {384'd0, blk0 ^ chain};
      end else begin
        blk_x = {blk3 ^ blk2, blk2 ^ blk1, blk1 ^ blk0, blk0 ^ chain};
      end
    end
    3'd2: blk_x = {blk3 ^ cnt3, blk2 ^ cnt2, blk1 ^ cnt1, blk0 ^ cnt0};
    3'd3: blk_x = {blk3 ^ tw3, blk2 ^ tw2, blk1 ^ tw1, blk0 ^ tw0};
    3'd4: blk_x = {blk3 ^ cnt3, blk2 ^ cnt2, blk1 ^ cnt1, blk0 ^ cnt0};
    default: blk_x = s_din;
  endcase
end

wire [3:0] start_vec = (mode == 3'd1 && !dir) ? 4'b0001 : 4'b1111;




always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    state     <= S_IDLE;
    algo      <= 2'd0;
    dir       <= 1'b0;
    mode      <= 3'd0;
    key_sel   <= 4'd0;
    key_len   <= 2'd0;
    nr        <= 6'd10;
    chain     <= 128'd0;
    gcm_cnt   <= 128'd0;
    step      <= 32'd1;
    out_vld   <= 1'b0;
    out_r     <= {DW{1'b0}};
    err       <= 8'd0;
    done_q    <= 1'b0;
    m_rnd_start <= 4'd0;
    m_rnd_blk   <= {DW{1'b0}};
    m_key_expn  <= 1'b0;
    m_key_sel   <= 4'd0;
    m_gh_req    <= 1'b0;
    m_gh_data   <= 128'd0;
    m_gh_vld    <= 1'b0;
  end else begin
    m_rnd_start <= 4'd0;
    m_key_expn  <= 1'b0;
    m_gh_vld    <= 1'b0;
    m_gh_req    <= 1'b0;
    done_q      <= 1'b0;

    case (state)

      S_IDLE: begin
        out_vld <= 1'b0;
        err     <= 8'd0;
        if (s_req) begin
          algo    <= s_cfg_algo;
          dir     <= s_cfg_dir;
          mode    <= s_cfg_mode;
          key_sel <= s_cfg_key_sel;
          key_len <= s_cfg_key_len;
          nr      <= (s_cfg_algo == 2'd1) ? 6'd32 :
                     (s_cfg_key_len == 2'd1) ? 6'd12 :
                     (s_cfg_key_len == 2'd2) ? 6'd14 : 6'd10;
          chain   <= (s_cfg_mode == 3'd4) ? s_cfg_gcm_cnt :
                     (s_cfg_mode == 3'd2) ? s_cfg_cntv_init : s_cfg_cbciv;
          gcm_cnt <= s_cfg_gcm_cnt;
          step    <= s_cfg_cntv_step;
          m_key_sel  <= s_cfg_key_sel;
          m_key_expn <= 1'b1;
          state   <= S_KEY;
        end
      end

      S_KEY: begin
        if (!s_key_busy)
          state <= S_RUN;
      end

      S_RUN: begin

        if (out_vld && m_dout_rdy)
          out_vld <= 1'b0;


        if (s_din_vld && lanes_free && out_free) begin
          m_rnd_start <= start_vec;
          m_rnd_blk   <= blk_x;
          if (mode == 3'd3) begin
            chain <= tw3;
          end else if (mode == 3'd2 || mode == 3'd4) begin
            chain <= cnt3 + {96'd0, step};
          end
        end


        if (|s_rnd_done) begin
          out_r   <= s_rnd_blk;
          out_vld <= 1'b1;
          if (mode == 3'd1) begin
            if (!dir) begin
              chain <= s_rnd_blk[127:0];
            end else begin
              chain <= blk3;
            end
          end
          if (mode == 3'd4 && GCM_EN != 0) begin
            m_gh_vld  <= 1'b1;
            m_gh_data <= s_rnd_blk[127:0];
            m_gh_req  <= 1'b0;
          end
        end


        if (!s_req && lanes_free && !out_vld) begin
          state  <= S_END;
          done_q <= 1'b1;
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

assign m_sts_busy = (state != S_IDLE);
assign m_sts_done = done_q;
assign m_sts_err  = err;

assign s_ack      = (state == S_RUN);
assign s_din_rdy  = (state == S_RUN) & lanes_free & out_free;
assign m_dout     = out_r;
assign m_dout_vld = out_vld;

assign m_rnd_algo = algo;
assign m_rnd_dir  = dir;
assign m_rnd_nr   = nr;

assign m_key_algo = algo;
assign m_key_len  = key_len;
assign m_mk       = s_mk;

assign m_gh_h     = s_gh_h;

endmodule
