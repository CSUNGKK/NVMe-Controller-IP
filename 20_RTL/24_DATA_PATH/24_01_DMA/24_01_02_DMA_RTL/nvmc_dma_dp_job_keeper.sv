module nvmc_dma_dp_job_keeper #(
  parameter JOB_DEPTH = 4,
  parameter ENG_SINGL = 0,
  parameter ENG_CFGW  = 32,
  parameter ENG_ERRW  = 1,
  parameter META_BYPS = 0,
  parameter DATAW     = 512
) (
  input  [ENG_CFGW-1:0] job_ecfg,
  input  [1:0]          job_dsel,
  input                 job_push,
  output                job_full,
  input                 job_flush,

  input  [DATAW-1:0]    src0_data,
  input                 src0_ismt,
  input                 src0_last,
  input                 src0_aval,
  output                src0_cnsm,
  input  [DATAW-1:0]    src1_data,
  input                 src1_ismt,
  input                 src1_last,
  input                 src1_aval,
  output                src1_cnsm,
  input  [DATAW-1:0]    src2_data,
  input                 src2_ismt,
  input                 src2_last,
  input                 src2_aval,
  output                src2_cnsm,

  output reg [DATAW-1:0] dst_data,
  output reg             dst_ismt,
  output reg             dst_last,
  output reg             dst_aval,
  input                  dst_cnsm,

  output reg [ENG_ERRW-1:0] err_info,
  output reg                err_aval,
  input                     err_cnsm,

  output reg                eng_arb_req,
  input                     eng_arb_ack,
  output     [ENG_CFGW-1:0] eng_cfg_data,
  output reg                eng_cfg_req,
  input                     eng_cfg_ack,

  output reg [DATAW-1:0]    eng_drv_data,
  output                    eng_drv_ismt,
  output reg                eng_drv_last,
  output reg                eng_drv_vld,
  input                     eng_drv_rdy,

  input      [DATAW-1:0]    eng_load_data,
  input                     eng_load_ismt,
  input                     eng_load_last,
  input                     eng_load_vld,
  output reg                eng_load_rdy,

  input      [ENG_ERRW-1:0] eng_err_info,
  input                     eng_err_vld,
  output                    eng_err_rdy,

  input                     clk,
  input                     rst_n
);

  localparam JOB_IFOW    = ENG_CFGW + 4;
  localparam BYPS_MT_W   = DATAW + 2;
  localparam BYPS_MT_DEP = 8;




  wire [JOB_IFOW-1:0] jk_job_din;
  wire [JOB_IFOW-1:0] jk_job_fifo_dout;
  wire                jk_job_fifo_empty;
  wire                jk_job_fifo_full;
  wire                jk_job_set_now;
  wire                jk_job_fifo_push;
  wire                jk_job_fifo_pop;

  reg  [JOB_IFOW-1:0] jk_job_q;
  reg                 jk_job_vld_q;
  reg                 jk_job_ttag_q;

  wire [ENG_CFGW-1:0] jk_job_cfg;
  wire [2:0]          jk_job_sel;
  wire [2:0]          jk_dsel_bmp;

  reg                 jk_src_allow_q;
  reg                 jk_eng_allow_q;
  wire                jk_arb_fall;
  wire                jk_dopre_done;

  wire                jk_pk_aval;
  wire                jk_pk_ismt;
  wire                jk_pk_last;
  wire [DATAW-1:0]    jk_pk_data;
  wire                jk_pk_cnsm;
  wire                jk_src_fall;
  wire                jk_src_hdshk_d;
  wire                jk_drv_hdshk;
  wire                jk_drv_need;
  wire                jk_drv_updt;
  reg                 jk_src_hdshk_q;

  wire                jk_load_hdshk;
  wire                jk_dst_drv_need;
  wire                jk_dst_mt_aval;
  wire [DATAW-1:0]    jk_dst_mt_data;

  reg                 dst_bufln_vld;
  reg  [DATAW-1:0]    dst_bufln_data;
  reg                 dst_bufln_last;




  assign jk_dsel_bmp = {
    job_dsel[1] & ~job_dsel[0],
    ~job_dsel[1] & job_dsel[0],
    ~job_dsel[1] & ~job_dsel[0]
  };

  assign jk_job_din = {jk_job_ttag_q, jk_dsel_bmp, job_ecfg};
  assign jk_job_set_now = ~(jk_job_vld_q | eng_arb_req) & job_push & jk_job_fifo_empty;
  assign jk_job_fifo_push = (jk_job_vld_q | eng_arb_req) & job_push & ~jk_job_fifo_full;
  assign jk_job_fifo_pop = ~(jk_job_vld_q | eng_arb_req) & ~jk_job_fifo_empty;

  assign jk_job_cfg  = jk_job_q[ENG_CFGW-1:0];
  assign jk_job_sel  = jk_job_q[ENG_CFGW+2:ENG_CFGW];

  assign job_full     = jk_job_fifo_full;
  assign eng_cfg_data = jk_job_cfg;

  generate
    if ((ENG_SINGL & 1) != 0) begin : g_single_eng
      assign jk_arb_fall = eng_err_vld & eng_err_rdy;
    end else begin : g_multi_eng
      assign jk_arb_fall = jk_dopre_done;
    end
  endgenerate

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      jk_job_q       <= {JOB_IFOW{1'b0}};
      jk_job_vld_q   <= 1'b0;
      jk_job_ttag_q  <= 1'b0;
      eng_arb_req    <= 1'b0;
      eng_cfg_req    <= 1'b0;
      jk_src_allow_q <= 1'b0;
      jk_eng_allow_q <= 1'b0;
    end else begin
      if (jk_job_set_now)
        jk_job_q <= jk_job_din;
      else if (jk_job_fifo_pop)
        jk_job_q <= jk_job_fifo_dout;

      if (jk_job_set_now | jk_job_fifo_pop)
        jk_job_vld_q <= 1'b1;
      else if (~eng_cfg_req &
               ((~jk_src_allow_q & (~jk_eng_allow_q | jk_dopre_done)) |
                (~jk_eng_allow_q & jk_src_fall)))
        jk_job_vld_q <= 1'b0;

      if (jk_job_set_now | jk_job_fifo_push)
        jk_job_ttag_q <= ~jk_job_ttag_q;

      if (jk_job_set_now | jk_job_fifo_pop)
        eng_arb_req <= 1'b1;
      else if (jk_arb_fall)
        eng_arb_req <= 1'b0;

      if (jk_job_set_now | jk_job_fifo_pop)
        eng_cfg_req <= 1'b1;
      else if (eng_cfg_req & eng_cfg_ack)
        eng_cfg_req <= 1'b0;

      if (jk_job_vld_q & eng_cfg_req & eng_cfg_ack)
        jk_src_allow_q <= 1'b1;
      else if (jk_src_fall)
        jk_src_allow_q <= 1'b0;

      if (jk_job_vld_q & eng_cfg_req & eng_cfg_ack)
        jk_eng_allow_q <= 1'b1;
      else if (jk_dopre_done)
        jk_eng_allow_q <= 1'b0;
    end
  end




  assign jk_pk_aval = (jk_job_sel[0] & src0_aval) |
                      (jk_job_sel[1] & src1_aval) |
                      (jk_job_sel[2] & src2_aval);
  assign jk_pk_ismt = (jk_job_sel[0] & src0_ismt) |
                      (jk_job_sel[1] & src1_ismt) |
                      (jk_job_sel[2] & src2_ismt);
  assign jk_pk_last = (jk_job_sel[0] & src0_last) |
                      (jk_job_sel[1] & src1_last) |
                      (jk_job_sel[2] & src2_last);
  assign jk_pk_data = jk_job_sel[2] ? src2_data :
                      (jk_job_sel[1] ? src1_data : src0_data);

  assign src0_cnsm = jk_job_sel[0] & jk_pk_cnsm;
  assign src1_cnsm = jk_job_sel[1] & jk_pk_cnsm;
  assign src2_cnsm = jk_job_sel[2] & jk_pk_cnsm;

  assign jk_src_hdshk_d = jk_src_hdshk_q;
  assign jk_src_fall = jk_src_hdshk_d & ~jk_pk_aval;
  assign jk_drv_hdshk = eng_drv_vld & eng_drv_rdy;
  assign jk_drv_need = (jk_eng_allow_q & ~eng_drv_vld) | jk_drv_hdshk;




  assign jk_load_hdshk = eng_load_vld & eng_load_rdy;
  assign jk_dst_drv_need = ~dst_aval | (dst_aval & dst_cnsm);
  assign eng_err_rdy = ~err_aval;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      jk_src_hdshk_q <= 1'b0;
      eng_drv_vld    <= 1'b0;
      eng_drv_data   <= {DATAW{1'b0}};
      eng_drv_last   <= 1'b0;
    end else begin
      jk_src_hdshk_q <= jk_pk_aval & jk_pk_cnsm;

      if (jk_drv_updt)
        eng_drv_vld <= 1'b1;
      else if (jk_drv_hdshk)
        eng_drv_vld <= 1'b0;

      if (jk_drv_updt)
        eng_drv_data <= jk_pk_data;

      if (jk_drv_updt)
        eng_drv_last <= jk_pk_last;
      else if (jk_drv_hdshk)
        eng_drv_last <= 1'b0;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      eng_load_rdy   <= 1'b0;
      dst_bufln_vld  <= 1'b0;
      dst_bufln_data <= {DATAW{1'b0}};
      dst_bufln_last <= 1'b0;
      dst_aval       <= 1'b0;
      dst_data       <= {DATAW{1'b0}};
      dst_last       <= 1'b0;
      dst_ismt       <= 1'b0;
    end else begin
      eng_load_rdy <= ~((dst_aval & ~dst_cnsm) |
                        (dst_bufln_vld & ~jk_dst_drv_need));

      if (jk_load_hdshk & (dst_aval & ~dst_cnsm))
        dst_bufln_vld <= 1'b1;
      else if (jk_dst_drv_need)
        dst_bufln_vld <= 1'b0;

      if (jk_load_hdshk & (dst_aval & ~dst_cnsm))
        dst_bufln_data <= eng_load_data;

      if (jk_load_hdshk & (dst_aval & ~dst_cnsm))
        dst_bufln_last <= eng_load_last;

      if (jk_load_hdshk | dst_bufln_vld | jk_dst_mt_aval)
        dst_aval <= 1'b1;
      else if (dst_aval & dst_cnsm)
        dst_aval <= 1'b0;

      if (jk_load_hdshk & (~dst_aval | dst_cnsm))
        dst_data <= eng_load_data;
      else if (jk_dst_drv_need & dst_bufln_vld)
        dst_data <= dst_bufln_data;
      else if (jk_dst_drv_need & jk_dst_mt_aval)
        dst_data <= jk_dst_mt_data;

      if (jk_load_hdshk & (~dst_aval | dst_cnsm))
        dst_last <= eng_load_last;
      else if (jk_dst_drv_need & dst_bufln_vld)
        dst_last <= dst_bufln_last;
      else if (dst_aval & dst_cnsm)
        dst_last <= 1'b0;

      if (jk_dst_drv_need & jk_dst_mt_aval)
        dst_ismt <= 1'b1;
      else if (dst_aval & dst_cnsm)
        dst_ismt <= 1'b0;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      err_aval <= 1'b0;
      err_info <= {ENG_ERRW{1'b0}};
    end else begin
      if (eng_err_vld & eng_err_rdy)
        err_aval <= 1'b1;
      else if (err_aval & err_cnsm)
        err_aval <= 1'b0;

      if (eng_err_vld & eng_err_rdy)
        err_info <= eng_err_info;
    end
  end




  generate
    if ((META_BYPS & 1) == 0) begin : g_no_meta_bypass
      reg jk_drv_ismt_q;

      assign jk_drv_updt = jk_pk_aval & jk_pk_cnsm;
      assign jk_pk_cnsm = jk_drv_need & jk_src_allow_q;
      assign jk_dst_mt_aval = eng_load_vld & eng_load_ismt;
      assign jk_dst_mt_data = eng_load_data;
      assign jk_dopre_done = ((~jk_src_allow_q | jk_src_fall) & jk_drv_hdshk);

      always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
          jk_drv_ismt_q <= 1'b0;
        else if (jk_drv_updt)
          jk_drv_ismt_q <= jk_pk_ismt;
        else if (jk_drv_hdshk)
          jk_drv_ismt_q <= 1'b0;
      end

      assign eng_drv_ismt = jk_drv_ismt_q;
    end else begin : g_meta_bypass
      reg                 jk_src_ismt_d_q;
      reg                 jk_bm_src_aval_q;
      reg  [BYPS_MT_W-1:0] jk_bm_src_q;
      reg                 jk_dst_mt_stage_q;
      reg                 jk_dst_mt_ttag_q;

      wire                jk_bm_push;
      wire                jk_bm_pop;
      wire                jk_bm_full;
      wire                jk_bm_empty;
      wire [BYPS_MT_W-1:0] jk_bm_fifo_din;
      wire [BYPS_MT_W-1:0] jk_bm_fifo_dout;
      wire                jk_bm_src_cnsm;
      wire                jk_bm_src_mch;
      wire                jk_bm_apnd0;
      wire                jk_bm_apnd1;
      wire                jk_nomt_fall;
      wire                jk_dst_mt_start;
      wire                jk_dst_mt_done;

      assign jk_drv_updt = jk_pk_aval & jk_pk_cnsm & ~jk_pk_ismt;
      assign eng_drv_ismt = 1'b0;
      assign jk_pk_cnsm = (jk_drv_need | (~jk_bm_full & jk_pk_ismt)) &
                          jk_src_allow_q;
      assign jk_nomt_fall = (jk_src_hdshk_d & ~jk_src_ismt_d_q) &
                            (~jk_pk_aval | jk_pk_ismt);
      assign jk_dopre_done = (~jk_src_allow_q | jk_nomt_fall | jk_pk_ismt) &
                             jk_drv_hdshk;

      assign jk_bm_apnd0 = jk_src_hdshk_d & ~jk_pk_aval & ~jk_src_ismt_d_q;
      assign jk_bm_apnd1 = ~jk_bm_full & jk_pk_aval & jk_pk_ismt &
                           jk_src_allow_q;
      assign jk_bm_push = jk_bm_apnd0 | jk_bm_apnd1;
      assign jk_bm_fifo_din = {jk_job_q[ENG_CFGW+3], jk_pk_ismt, jk_pk_data};
      assign jk_bm_pop = ~jk_bm_empty &
                         (~jk_bm_src_aval_q |
                          (jk_bm_src_aval_q & jk_bm_src_cnsm));
      assign jk_bm_src_cnsm = jk_dst_drv_need & jk_bm_src_mch &
                              (jk_dst_mt_start | jk_dst_mt_stage_q);

      assign jk_dst_mt_start = ~jk_dst_mt_stage_q &
                               (~eng_load_vld & ~dst_bufln_vld & dst_aval);
      assign jk_dst_mt_done = jk_dst_mt_stage_q &
                              (~jk_bm_src_q[DATAW] |
                               (dst_aval & dst_cnsm &
                                ((jk_bm_src_q[DATAW+1] ^ jk_dst_mt_ttag_q) |
                                 ~jk_bm_src_aval_q)));
      assign jk_bm_src_mch = jk_bm_src_aval_q &
                             ~(jk_bm_src_q[DATAW+1] ^ jk_dst_mt_ttag_q);
      assign jk_dst_mt_aval = (jk_dst_mt_stage_q | jk_dst_mt_start) &
                              jk_bm_src_mch & jk_bm_src_q[DATAW];
      assign jk_dst_mt_data = jk_bm_src_q[DATAW-1:0];

      always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
          jk_src_ismt_d_q    <= 1'b0;
          jk_bm_src_aval_q   <= 1'b0;
          jk_bm_src_q        <= {BYPS_MT_W{1'b0}};
          jk_dst_mt_stage_q  <= 1'b0;
          jk_dst_mt_ttag_q   <= 1'b0;
        end else begin
          jk_src_ismt_d_q <= jk_pk_ismt;

          if (~jk_bm_empty)
            jk_bm_src_aval_q <= 1'b1;
          else if (jk_bm_src_aval_q & jk_bm_src_cnsm)
            jk_bm_src_aval_q <= 1'b0;

          if (jk_bm_pop)
            jk_bm_src_q <= jk_bm_fifo_dout;

          if (jk_dst_mt_start)
            jk_dst_mt_stage_q <= 1'b1;
          else if (jk_dst_mt_done)
            jk_dst_mt_stage_q <= 1'b0;

          if (jk_bm_src_aval_q & jk_dst_mt_done)
            jk_dst_mt_ttag_q <= jk_bm_src_q[DATAW+1];
          else if (~jk_bm_src_aval_q & jk_bm_pop)
            jk_dst_mt_ttag_q <= jk_bm_fifo_dout[DATAW+1];
        end
      end

      nvmc_sync_fifo #(
        .WIDTH (BYPS_MT_W),
        .DEPTH (BYPS_MT_DEP)
      ) u_bm_fifo (
        .clk      (clk),
        .rst_n    (rst_n),
        .push     (jk_bm_push),
        .pop      (jk_bm_pop),
        .flush    (1'b0),
        .data_in  (jk_bm_fifo_din),
        .data_out (jk_bm_fifo_dout),
        .empty    (jk_bm_empty),
        .full     (jk_bm_full),
        .avail    ()
      );
    end
  endgenerate




  nvmc_sync_fifo #(
    .WIDTH (JOB_IFOW),
    .DEPTH (JOB_DEPTH)
  ) u_job_fifo (
    .clk      (clk),
    .rst_n    (rst_n),
    .push     (jk_job_fifo_push),
    .pop      (jk_job_fifo_pop),
    .flush    (job_flush),
    .data_in  (jk_job_din),
    .data_out (jk_job_fifo_dout),
    .empty    (jk_job_fifo_empty),
    .full     (jk_job_fifo_full),
    .avail    ()
  );

endmodule
