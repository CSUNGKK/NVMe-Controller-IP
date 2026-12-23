`include "nvmc_drbb_def.svh"
module nvmc_drbb_reg_cfg (
  input        [31:0]      drbb_reg_addr,
  input                    drbb_reg_wen,
  input                    drbb_reg_ren,
  input        [128/8-1:0] drbb_reg_be,
  input        [128-1:0]   drbb_reg_wdata,
  output logic [128-1:0]   drbb_reg_rdata,

  output logic [31:0]      lkbase_addr_h,
  output logic [31:0]      lkbase_addr_l,
  output logic [15:0]      wbsts_buf_maxn,
  output logic [31:0]      wbsts_addr_l_0,
  output logic [31:0]      wbsts_addr_h_0,
  output logic [31:0]      wbsts_addr_l_1,
  output logic [31:0]      wbsts_addr_h_1,
  output logic [31:0]      wbsts_addr_l_2,
  output logic [31:0]      wbsts_addr_h_2,
  output logic [31:0]      wbsts_addr_l_3,
  output logic [31:0]      wbsts_addr_h_3,
  output logic [31:0]      wbsts_addr_l_4,
  output logic [31:0]      wbsts_addr_h_4,
  output logic [31:0]      wbsts_addr_l_5,
  output logic [31:0]      wbsts_addr_h_5,
  output logic [31:0]      wbsts_addr_l_6,
  output logic [31:0]      wbsts_addr_h_6,
  output logic [31:0]      wbsts_addr_l_7,
  output logic [31:0]      wbsts_addr_h_7,

  output                   clr_uid_en,
  output logic [10:0]      clr_uid,

  output logic [10:0]      uid_select_core0,
  input        [18:0]      uid_sts_core0,
  output logic [10:0]      uid_select_core1,
  input        [18:0]      uid_sts_core1,

  input        [63:0]      uid_inuse_grp[31:0],

  input        [10:0]      wbsts_err_uid,
  input                    wbsts_err_vld,
  input                    wbsts_err_more,
  input                    wbsts_err_vld_de,
  input                    wbsts_err_more_de,
  output logic             wbsts_err_flush,
  output logic             wbsts_err_cnsm,

  input        [63:0]      rdlk_resp_err_addr,
  input                    rdlk_resp_err_vld,
  input                    rdlk_resp_err_vld_de,
  input                    rdlk_resp_err_more,
  input                    rdlk_resp_err_more_de,
  output logic             rdlk_resp_err_cnsm,
  output logic             rdlk_resp_err_flush,

  input        [15:0]      wbsts_tail_0,
  input        [15:0]      wbsts_tail_1,
  input        [15:0]      wbsts_tail_2,
  input        [15:0]      wbsts_tail_3,
  input        [15:0]      wbsts_tail_4,
  input        [15:0]      wbsts_tail_5,
  input        [15:0]      wbsts_tail_6,
  input        [15:0]      wbsts_tail_7,
  output logic [15:0]      wbsts_head_0,
  output logic [15:0]      wbsts_head_1,
  output logic [15:0]      wbsts_head_2,
  output logic [15:0]      wbsts_head_3,
  output logic [15:0]      wbsts_head_4,
  output logic [15:0]      wbsts_head_5,
  output logic [15:0]      wbsts_head_6,
  output logic [15:0]      wbsts_head_7,

  output logic             csr_fuid_rd_en,
  output logic             csr_fuid_need,
  output logic             csr_fuid_auto_srch,
  input                    csr_fuid_vld,
  input        [10:0]      csr_fuid,
  output logic             uid_hwmgr_en,

  input                    clk,
  input                    rst_n
);;





  localparam [31:0] LINK_BASE_ADDR         = 32'h0000_0000;
  localparam [31:0] CMD_RD_BUS_ERR_ADDR    = 32'h0000_0010;
  localparam [31:0] UIDSTS_CORE0_ADDR      = 32'h0000_0020;
  localparam [31:0] WBSTS_TAIL_HEAD_F_ADDR = 32'h0000_0130;
  localparam [31:0] WBSTS_TAIL_HEAD_S_ADDR = 32'h0000_0140;
  localparam [31:0] WBSTS_ADDR_F_ADDR      = 32'h0000_0150;
  localparam [31:0] WBSTS_ADDR_S_ADDR      = 32'h0000_0160;
  localparam [31:0] WBSTS_ADDR_T_ADDR      = 32'h0000_0170;
  localparam [31:0] WBSTS_ADDR_FU_ADDR     = 32'h0000_0180;
  localparam [31:0] DRBB_MGR_ADDR          = 32'h0000_0190;

  wire sel_link_base         = (drbb_reg_addr[31:4] == LINK_BASE_ADDR[31:4]);
  wire sel_cmd_rd_bus_err    = (drbb_reg_addr[31:4] == CMD_RD_BUS_ERR_ADDR[31:4]);
  wire sel_uidsts_core0      = (drbb_reg_addr[31:4] == UIDSTS_CORE0_ADDR[31:4]);
  wire sel_wbsts_tail_head_f = (drbb_reg_addr[31:4] == WBSTS_TAIL_HEAD_F_ADDR[31:4]);
  wire sel_wbsts_tail_head_s = (drbb_reg_addr[31:4] == WBSTS_TAIL_HEAD_S_ADDR[31:4]);
  wire sel_wbsts_addr_f      = (drbb_reg_addr[31:4] == WBSTS_ADDR_F_ADDR[31:4]);
  wire sel_wbsts_addr_s      = (drbb_reg_addr[31:4] == WBSTS_ADDR_S_ADDR[31:4]);
  wire sel_wbsts_addr_t      = (drbb_reg_addr[31:4] == WBSTS_ADDR_T_ADDR[31:4]);
  wire sel_wbsts_addr_fu     = (drbb_reg_addr[31:4] == WBSTS_ADDR_FU_ADDR[31:4]);
  wire sel_drbb_mgr          = (drbb_reg_addr[31:4] == DRBB_MGR_ADDR[31:4]);

  wire wr_link_base         = sel_link_base         & drbb_reg_wen;
  wire wr_cmd_rd_bus_err    = sel_cmd_rd_bus_err    & drbb_reg_wen;
  wire wr_uidsts_core0      = sel_uidsts_core0      & drbb_reg_wen;
  wire wr_wbsts_tail_head_f = sel_wbsts_tail_head_f & drbb_reg_wen;
  wire wr_wbsts_tail_head_s = sel_wbsts_tail_head_s & drbb_reg_wen;
  wire wr_wbsts_addr_f      = sel_wbsts_addr_f      & drbb_reg_wen;
  wire wr_wbsts_addr_s      = sel_wbsts_addr_s      & drbb_reg_wen;
  wire wr_wbsts_addr_t      = sel_wbsts_addr_t      & drbb_reg_wen;
  wire wr_wbsts_addr_fu     = sel_wbsts_addr_fu     & drbb_reg_wen;
  wire wr_drbb_mgr          = sel_drbb_mgr          & drbb_reg_wen;




  reg  [27:0]  link_base_lkbase_addr_l0_q;
  reg  [31:0]  link_base_lkbase_addr_h_q;
  reg  [15:0]  link_base_wbsts_buf_max_num_q;
  reg  [10:0]  link_base_wbsts_err_uid_q;
  reg          link_base_wbsts_err_vld_q;
  reg          link_base_wbsts_err_more_q;
  reg          link_base_wbsts_err_cnsm_q;
  reg          link_base_wbsts_err_flush_q;

  reg  [31:0]  cmd_rd_bus_err_rdlk_resp_err_addr_l_q;
  reg  [31:0]  cmd_rd_bus_err_rdlk_resp_err_addr_h_q;
  reg          cmd_rd_bus_err_rdlk_resp_err_vld_q;
  reg          cmd_rd_bus_err_rdlk_resp_err_more_q;
  reg          cmd_rd_bus_err_rdlk_resp_err_cnsm_q;
  reg          cmd_rd_bus_err_rdlk_resp_err_flush_q;

  reg  [10:0]  uidsts_core0_uid_core0_q;
  reg          uidsts_core0_busy_core0_q;
  reg          uidsts_core0_updcq_core0_q;
  reg  [16:0]  uidsts_core0_finish_len_core0_q;
  reg  [10:0]  uidsts_core0_uid_core1_q;
  reg          uidsts_core0_busy_core1_q;
  reg          uidsts_core0_updcq_core1_q;
  reg  [16:0]  uidsts_core0_finish_len_core1_q;
  reg  [10:0]  uidsts_core0_clear_uid_core0_q;
  reg          uidsts_core0_clear_en_core0_q;
  reg  [10:0]  uidsts_core0_clear_uid_core1_q;
  reg          uidsts_core0_clear_en_core1_q;

  reg  [127:0] uidsts_num0_q;
  reg  [127:0] uidsts_num1_q;
  reg  [127:0] uidsts_num2_q;
  reg  [127:0] uidsts_num3_q;
  reg  [127:0] uidsts_num4_q;
  reg  [127:0] uidsts_num5_q;
  reg  [127:0] uidsts_num6_q;
  reg  [127:0] uidsts_num7_q;
  reg  [127:0] uidsts_num8_q;
  reg  [127:0] uidsts_num9_q;
  reg  [127:0] uidsts_num10_q;
  reg  [127:0] uidsts_num11_q;
  reg  [127:0] uidsts_num12_q;
  reg  [127:0] uidsts_num13_q;
  reg  [127:0] uidsts_num14_q;
  reg  [127:0] uidsts_num15_q;

  reg  [15:0]  wbsts_tail_head_f_wbsts_tail_0_q;
  reg  [15:0]  wbsts_tail_head_f_wbsts_head_0_q;
  reg  [15:0]  wbsts_tail_head_f_wbsts_tail_1_q;
  reg  [15:0]  wbsts_tail_head_f_wbsts_head_1_q;
  reg  [15:0]  wbsts_tail_head_f_wbsts_tail_2_q;
  reg  [15:0]  wbsts_tail_head_f_wbsts_head_2_q;
  reg  [15:0]  wbsts_tail_head_f_wbsts_tail_3_q;
  reg  [15:0]  wbsts_tail_head_f_wbsts_head_3_q;

  reg  [15:0]  wbsts_tail_head_s_wbsts_tail_4_q;
  reg  [15:0]  wbsts_tail_head_s_wbsts_head_4_q;
  reg  [15:0]  wbsts_tail_head_s_wbsts_tail_5_q;
  reg  [15:0]  wbsts_tail_head_s_wbsts_head_5_q;
  reg  [15:0]  wbsts_tail_head_s_wbsts_tail_6_q;
  reg  [15:0]  wbsts_tail_head_s_wbsts_head_6_q;
  reg  [15:0]  wbsts_tail_head_s_wbsts_tail_7_q;
  reg  [15:0]  wbsts_tail_head_s_wbsts_head_7_q;

  reg  [27:0]  wbsts_addr_f_wbsts_addr_l_0_q;
  reg  [31:0]  wbsts_addr_f_wbsts_addr_h_0_q;
  reg  [27:0]  wbsts_addr_f_wbsts_addr_l_1_q;
  reg  [31:0]  wbsts_addr_f_wbsts_addr_h_1_q;

  reg  [27:0]  wbsts_addr_s_wbsts_addr_l_2_q;
  reg  [31:0]  wbsts_addr_s_wbsts_addr_h_2_q;
  reg  [27:0]  wbsts_addr_s_wbsts_addr_l_3_q;
  reg  [31:0]  wbsts_addr_s_wbsts_addr_h_3_q;

  reg  [27:0]  wbsts_addr_t_wbsts_addr_l_4_q;
  reg  [31:0]  wbsts_addr_t_wbsts_addr_h_4_q;
  reg  [27:0]  wbsts_addr_t_wbsts_addr_l_5_q;
  reg  [31:0]  wbsts_addr_t_wbsts_addr_h_5_q;

  reg  [27:0]  wbsts_addr_fu_wbsts_addr_l_6_q;
  reg  [31:0]  wbsts_addr_fu_wbsts_addr_h_6_q;
  reg  [27:0]  wbsts_addr_fu_wbsts_addr_l_7_q;
  reg  [31:0]  wbsts_addr_fu_wbsts_addr_h_7_q;

  reg  [10:0]  drbb_mgr_free_uid_q;
  reg          drbb_mgr_free_uid_vld_q;
  reg          drbb_mgr_auto_srch_en_q;
  reg          drbb_mgr_need_uid_q;
  reg          drbb_mgr_uid_hwmgr_en_q;
  reg          drbb_mgr_pi_link_en_q;




  integer     byte_idx;
  reg  [127:0] wdata_mrg;
  reg  [127:0] rdata_next;

  always @(*) begin
    for (byte_idx = 0; byte_idx < 16; byte_idx = byte_idx + 1) begin
      if (drbb_reg_be[byte_idx]) begin
        wdata_mrg[byte_idx*8 +: 8] = drbb_reg_wdata[byte_idx*8 +: 8];
      end else begin
        wdata_mrg[byte_idx*8 +: 8] = rdata_next[byte_idx*8 +: 8];
      end
    end
  end




  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      link_base_lkbase_addr_l0_q    <= 28'h0;
      link_base_lkbase_addr_h_q     <= 32'h0;
      link_base_wbsts_buf_max_num_q <= 16'h0;
      link_base_wbsts_err_uid_q     <= 11'h0;
      link_base_wbsts_err_vld_q     <= 1'b0;
      link_base_wbsts_err_more_q    <= 1'b0;
      link_base_wbsts_err_cnsm_q    <= 1'b0;
      link_base_wbsts_err_flush_q   <= 1'b0;
    end else begin
      if (wr_link_base & (|drbb_reg_be[3:0])) begin
        link_base_lkbase_addr_l0_q <= wdata_mrg[31:4];
      end
      if (wr_link_base & (|drbb_reg_be[7:4])) begin
        link_base_lkbase_addr_h_q <= wdata_mrg[63:32];
      end
      if (wr_link_base & (|drbb_reg_be[9:8])) begin
        link_base_wbsts_buf_max_num_q <= wdata_mrg[79:64];
      end
      if (wr_link_base & drbb_reg_be[13]) begin
        link_base_wbsts_err_cnsm_q  <= wdata_mrg[109];
        link_base_wbsts_err_flush_q <= wdata_mrg[110];
      end
      if (wbsts_err_vld_de) begin
        link_base_wbsts_err_uid_q <= wbsts_err_uid;
        link_base_wbsts_err_vld_q <= wbsts_err_vld;
      end
      if (wbsts_err_more_de) begin
        link_base_wbsts_err_more_q <= wbsts_err_more;
      end
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      cmd_rd_bus_err_rdlk_resp_err_addr_l_q <= 32'h0;
      cmd_rd_bus_err_rdlk_resp_err_addr_h_q <= 32'h0;
      cmd_rd_bus_err_rdlk_resp_err_vld_q    <= 1'b0;
      cmd_rd_bus_err_rdlk_resp_err_more_q   <= 1'b0;
      cmd_rd_bus_err_rdlk_resp_err_cnsm_q   <= 1'b0;
      cmd_rd_bus_err_rdlk_resp_err_flush_q  <= 1'b0;
    end else begin
      if (wr_cmd_rd_bus_err & drbb_reg_be[0]) begin
        cmd_rd_bus_err_rdlk_resp_err_cnsm_q  <= wdata_mrg[2];
        cmd_rd_bus_err_rdlk_resp_err_flush_q <= wdata_mrg[3];
      end
      if (rdlk_resp_err_vld_de) begin
        cmd_rd_bus_err_rdlk_resp_err_addr_l_q <= rdlk_resp_err_addr[31:0];
        cmd_rd_bus_err_rdlk_resp_err_addr_h_q <= rdlk_resp_err_addr[63:32];
        cmd_rd_bus_err_rdlk_resp_err_vld_q    <= rdlk_resp_err_vld;
      end
      if (rdlk_resp_err_more_de) begin
        cmd_rd_bus_err_rdlk_resp_err_more_q <= rdlk_resp_err_more;
      end
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      uidsts_core0_uid_core0_q          <= 11'h0;
      uidsts_core0_busy_core0_q         <= 1'b0;
      uidsts_core0_updcq_core0_q        <= 1'b0;
      uidsts_core0_finish_len_core0_q   <= 17'h0;
      uidsts_core0_uid_core1_q          <= 11'h0;
      uidsts_core0_busy_core1_q         <= 1'b0;
      uidsts_core0_updcq_core1_q        <= 1'b0;
      uidsts_core0_finish_len_core1_q   <= 17'h0;
      uidsts_core0_clear_uid_core0_q    <= 11'h0;
      uidsts_core0_clear_en_core0_q     <= 1'b0;
      uidsts_core0_clear_uid_core1_q    <= 11'h0;
      uidsts_core0_clear_en_core1_q     <= 1'b0;
    end else begin
      if (wr_uidsts_core0 & (|drbb_reg_be[1:0])) begin
        uidsts_core0_uid_core0_q <= wdata_mrg[10:0];
      end
      if (wr_uidsts_core0 & (|drbb_reg_be[5:4])) begin
        uidsts_core0_uid_core1_q <= wdata_mrg[42:32];
      end
      if (wr_uidsts_core0 & (|drbb_reg_be[9:8])) begin
        uidsts_core0_clear_uid_core0_q <= wdata_mrg[74:64];
      end
      if (wr_uidsts_core0 & drbb_reg_be[9]) begin
        uidsts_core0_clear_en_core0_q <= wdata_mrg[75];
      end
      if (wr_uidsts_core0 & (|drbb_reg_be[13:12])) begin
        uidsts_core0_clear_uid_core1_q <= wdata_mrg[106:96];
      end
      if (wr_uidsts_core0 & drbb_reg_be[13]) begin
        uidsts_core0_clear_en_core1_q <= wdata_mrg[107];
      end

      uidsts_core0_busy_core0_q       <= uid_sts_core0[0];
      uidsts_core0_updcq_core0_q      <= uid_sts_core0[1];
      uidsts_core0_finish_len_core0_q <= uid_sts_core0[18:2];
      uidsts_core0_busy_core1_q       <= uid_sts_core1[0];
      uidsts_core0_updcq_core1_q      <= uid_sts_core1[1];
      uidsts_core0_finish_len_core1_q <= uid_sts_core1[18:2];
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      uidsts_num0_q  <= 128'h0;
      uidsts_num1_q  <= 128'h0;
      uidsts_num2_q  <= 128'h0;
      uidsts_num3_q  <= 128'h0;
      uidsts_num4_q  <= 128'h0;
      uidsts_num5_q  <= 128'h0;
      uidsts_num6_q  <= 128'h0;
      uidsts_num7_q  <= 128'h0;
      uidsts_num8_q  <= 128'h0;
      uidsts_num9_q  <= 128'h0;
      uidsts_num10_q <= 128'h0;
      uidsts_num11_q <= 128'h0;
      uidsts_num12_q <= 128'h0;
      uidsts_num13_q <= 128'h0;
      uidsts_num14_q <= 128'h0;
      uidsts_num15_q <= 128'h0;
    end else begin
      uidsts_num0_q  <= {uid_inuse_grp[1],  uid_inuse_grp[0]};
      uidsts_num1_q  <= {uid_inuse_grp[3],  uid_inuse_grp[2]};
      uidsts_num2_q  <= {uid_inuse_grp[5],  uid_inuse_grp[4]};
      uidsts_num3_q  <= {uid_inuse_grp[7],  uid_inuse_grp[6]};
      uidsts_num4_q  <= {uid_inuse_grp[9],  uid_inuse_grp[8]};
      uidsts_num5_q  <= {uid_inuse_grp[11], uid_inuse_grp[10]};
      uidsts_num6_q  <= {uid_inuse_grp[13], uid_inuse_grp[12]};
      uidsts_num7_q  <= {uid_inuse_grp[15], uid_inuse_grp[14]};
      uidsts_num8_q  <= {uid_inuse_grp[17], uid_inuse_grp[16]};
      uidsts_num9_q  <= {uid_inuse_grp[19], uid_inuse_grp[18]};
      uidsts_num10_q <= {uid_inuse_grp[21], uid_inuse_grp[20]};
      uidsts_num11_q <= {uid_inuse_grp[23], uid_inuse_grp[22]};
      uidsts_num12_q <= {uid_inuse_grp[25], uid_inuse_grp[24]};
      uidsts_num13_q <= {uid_inuse_grp[27], uid_inuse_grp[26]};
      uidsts_num14_q <= {uid_inuse_grp[29], uid_inuse_grp[28]};
      uidsts_num15_q <= {uid_inuse_grp[31], uid_inuse_grp[30]};
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wbsts_tail_head_f_wbsts_tail_0_q <= 16'h0;
      wbsts_tail_head_f_wbsts_head_0_q <= 16'h0;
      wbsts_tail_head_f_wbsts_tail_1_q <= 16'h0;
      wbsts_tail_head_f_wbsts_head_1_q <= 16'h0;
      wbsts_tail_head_f_wbsts_tail_2_q <= 16'h0;
      wbsts_tail_head_f_wbsts_head_2_q <= 16'h0;
      wbsts_tail_head_f_wbsts_tail_3_q <= 16'h0;
      wbsts_tail_head_f_wbsts_head_3_q <= 16'h0;
    end else begin
      wbsts_tail_head_f_wbsts_tail_0_q <= wbsts_tail_0;
      wbsts_tail_head_f_wbsts_tail_1_q <= wbsts_tail_1;
      wbsts_tail_head_f_wbsts_tail_2_q <= wbsts_tail_2;
      wbsts_tail_head_f_wbsts_tail_3_q <= wbsts_tail_3;
      if (wr_wbsts_tail_head_f & (|drbb_reg_be[3:2])) begin
        wbsts_tail_head_f_wbsts_head_0_q <= wdata_mrg[31:16];
      end
      if (wr_wbsts_tail_head_f & (|drbb_reg_be[7:6])) begin
        wbsts_tail_head_f_wbsts_head_1_q <= wdata_mrg[63:48];
      end
      if (wr_wbsts_tail_head_f & (|drbb_reg_be[11:10])) begin
        wbsts_tail_head_f_wbsts_head_2_q <= wdata_mrg[95:80];
      end
      if (wr_wbsts_tail_head_f & (|drbb_reg_be[15:14])) begin
        wbsts_tail_head_f_wbsts_head_3_q <= wdata_mrg[127:112];
      end
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wbsts_tail_head_s_wbsts_tail_4_q <= 16'h0;
      wbsts_tail_head_s_wbsts_head_4_q <= 16'h0;
      wbsts_tail_head_s_wbsts_tail_5_q <= 16'h0;
      wbsts_tail_head_s_wbsts_head_5_q <= 16'h0;
      wbsts_tail_head_s_wbsts_tail_6_q <= 16'h0;
      wbsts_tail_head_s_wbsts_head_6_q <= 16'h0;
      wbsts_tail_head_s_wbsts_tail_7_q <= 16'h0;
      wbsts_tail_head_s_wbsts_head_7_q <= 16'h0;
    end else begin
      wbsts_tail_head_s_wbsts_tail_4_q <= wbsts_tail_4;
      wbsts_tail_head_s_wbsts_tail_5_q <= wbsts_tail_5;
      wbsts_tail_head_s_wbsts_tail_6_q <= wbsts_tail_6;
      wbsts_tail_head_s_wbsts_tail_7_q <= wbsts_tail_7;
      if (wr_wbsts_tail_head_s & (|drbb_reg_be[3:2])) begin
        wbsts_tail_head_s_wbsts_head_4_q <= wdata_mrg[31:16];
      end
      if (wr_wbsts_tail_head_s & (|drbb_reg_be[7:6])) begin
        wbsts_tail_head_s_wbsts_head_5_q <= wdata_mrg[63:48];
      end
      if (wr_wbsts_tail_head_s & (|drbb_reg_be[11:10])) begin
        wbsts_tail_head_s_wbsts_head_6_q <= wdata_mrg[95:80];
      end
      if (wr_wbsts_tail_head_s & (|drbb_reg_be[15:14])) begin
        wbsts_tail_head_s_wbsts_head_7_q <= wdata_mrg[127:112];
      end
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wbsts_addr_f_wbsts_addr_l_0_q <= 28'h0;
      wbsts_addr_f_wbsts_addr_h_0_q <= 32'h0;
      wbsts_addr_f_wbsts_addr_l_1_q <= 28'h0;
      wbsts_addr_f_wbsts_addr_h_1_q <= 32'h0;
      wbsts_addr_s_wbsts_addr_l_2_q <= 28'h0;
      wbsts_addr_s_wbsts_addr_h_2_q <= 32'h0;
      wbsts_addr_s_wbsts_addr_l_3_q <= 28'h0;
      wbsts_addr_s_wbsts_addr_h_3_q <= 32'h0;
      wbsts_addr_t_wbsts_addr_l_4_q <= 28'h0;
      wbsts_addr_t_wbsts_addr_h_4_q <= 32'h0;
      wbsts_addr_t_wbsts_addr_l_5_q <= 28'h0;
      wbsts_addr_t_wbsts_addr_h_5_q <= 32'h0;
      wbsts_addr_fu_wbsts_addr_l_6_q <= 28'h0;
      wbsts_addr_fu_wbsts_addr_h_6_q <= 32'h0;
      wbsts_addr_fu_wbsts_addr_l_7_q <= 28'h0;
      wbsts_addr_fu_wbsts_addr_h_7_q <= 32'h0;
    end else begin
      if (wr_wbsts_addr_f & (|drbb_reg_be[3:0])) begin
        wbsts_addr_f_wbsts_addr_l_0_q <= wdata_mrg[31:4];
      end
      if (wr_wbsts_addr_f & (|drbb_reg_be[7:4])) begin
        wbsts_addr_f_wbsts_addr_h_0_q <= wdata_mrg[63:32];
      end
      if (wr_wbsts_addr_f & (|drbb_reg_be[11:8])) begin
        wbsts_addr_f_wbsts_addr_l_1_q <= wdata_mrg[95:68];
      end
      if (wr_wbsts_addr_f & (|drbb_reg_be[15:12])) begin
        wbsts_addr_f_wbsts_addr_h_1_q <= wdata_mrg[127:96];
      end
      if (wr_wbsts_addr_s & (|drbb_reg_be[3:0])) begin
        wbsts_addr_s_wbsts_addr_l_2_q <= wdata_mrg[31:4];
      end
      if (wr_wbsts_addr_s & (|drbb_reg_be[7:4])) begin
        wbsts_addr_s_wbsts_addr_h_2_q <= wdata_mrg[63:32];
      end
      if (wr_wbsts_addr_s & (|drbb_reg_be[11:8])) begin
        wbsts_addr_s_wbsts_addr_l_3_q <= wdata_mrg[95:68];
      end
      if (wr_wbsts_addr_s & (|drbb_reg_be[15:12])) begin
        wbsts_addr_s_wbsts_addr_h_3_q <= wdata_mrg[127:96];
      end
      if (wr_wbsts_addr_t & (|drbb_reg_be[3:0])) begin
        wbsts_addr_t_wbsts_addr_l_4_q <= wdata_mrg[31:4];
      end
      if (wr_wbsts_addr_t & (|drbb_reg_be[7:4])) begin
        wbsts_addr_t_wbsts_addr_h_4_q <= wdata_mrg[63:32];
      end
      if (wr_wbsts_addr_t & (|drbb_reg_be[11:8])) begin
        wbsts_addr_t_wbsts_addr_l_5_q <= wdata_mrg[95:68];
      end
      if (wr_wbsts_addr_t & (|drbb_reg_be[15:12])) begin
        wbsts_addr_t_wbsts_addr_h_5_q <= wdata_mrg[127:96];
      end
      if (wr_wbsts_addr_fu & (|drbb_reg_be[3:0])) begin
        wbsts_addr_fu_wbsts_addr_l_6_q <= wdata_mrg[31:4];
      end
      if (wr_wbsts_addr_fu & (|drbb_reg_be[7:4])) begin
        wbsts_addr_fu_wbsts_addr_h_6_q <= wdata_mrg[63:32];
      end
      if (wr_wbsts_addr_fu & (|drbb_reg_be[11:8])) begin
        wbsts_addr_fu_wbsts_addr_l_7_q <= wdata_mrg[95:68];
      end
      if (wr_wbsts_addr_fu & (|drbb_reg_be[15:12])) begin
        wbsts_addr_fu_wbsts_addr_h_7_q <= wdata_mrg[127:96];
      end
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      drbb_mgr_free_uid_q      <= 11'h0;
      drbb_mgr_free_uid_vld_q  <= 1'b0;
      drbb_mgr_auto_srch_en_q  <= 1'b0;
      drbb_mgr_need_uid_q      <= 1'b0;
      drbb_mgr_uid_hwmgr_en_q  <= 1'b0;
      drbb_mgr_pi_link_en_q    <= 1'b0;
    end else begin
      drbb_mgr_free_uid_q     <= csr_fuid;
      drbb_mgr_free_uid_vld_q <= csr_fuid_vld;
      if (wr_drbb_mgr & drbb_reg_be[1]) begin
        drbb_mgr_auto_srch_en_q <= wdata_mrg[12];
        drbb_mgr_need_uid_q     <= wdata_mrg[13];
        drbb_mgr_uid_hwmgr_en_q <= wdata_mrg[14];
        drbb_mgr_pi_link_en_q   <= wdata_mrg[15];
      end
    end
  end




  always @(*) begin
    rdata_next = 128'h0;
    case (drbb_reg_addr[31:4])
      28'd0: begin
        rdata_next[31:4]   = link_base_lkbase_addr_l0_q;
        rdata_next[63:32]  = link_base_lkbase_addr_h_q;
        rdata_next[79:64]  = link_base_wbsts_buf_max_num_q;
        rdata_next[106:96] = link_base_wbsts_err_uid_q;
        rdata_next[107]    = link_base_wbsts_err_vld_q;
        rdata_next[108]    = link_base_wbsts_err_more_q;
      end
      28'd1: begin
        rdata_next[0]     = cmd_rd_bus_err_rdlk_resp_err_vld_q;
        rdata_next[1]     = cmd_rd_bus_err_rdlk_resp_err_more_q;
        rdata_next[63:32] = cmd_rd_bus_err_rdlk_resp_err_addr_l_q;
        rdata_next[95:64] = cmd_rd_bus_err_rdlk_resp_err_addr_h_q;
      end
      28'd2: begin
        rdata_next[10:0]  = uidsts_core0_uid_core0_q;
        rdata_next[13]    = uidsts_core0_busy_core0_q;
        rdata_next[14]    = uidsts_core0_updcq_core0_q;
        rdata_next[31:15] = uidsts_core0_finish_len_core0_q;
        rdata_next[42:32] = uidsts_core0_uid_core1_q;
        rdata_next[45]    = uidsts_core0_busy_core1_q;
        rdata_next[46]    = uidsts_core0_updcq_core1_q;
        rdata_next[63:47] = uidsts_core0_finish_len_core1_q;
      end
      28'd3:  rdata_next = uidsts_num0_q;
      28'd4:  rdata_next = uidsts_num1_q;
      28'd5:  rdata_next = uidsts_num2_q;
      28'd6:  rdata_next = uidsts_num3_q;
      28'd7:  rdata_next = uidsts_num4_q;
      28'd8:  rdata_next = uidsts_num5_q;
      28'd9:  rdata_next = uidsts_num6_q;
      28'd10: rdata_next = uidsts_num7_q;
      28'd11: rdata_next = uidsts_num8_q;
      28'd12: rdata_next = uidsts_num9_q;
      28'd13: rdata_next = uidsts_num10_q;
      28'd14: rdata_next = uidsts_num11_q;
      28'd15: rdata_next = uidsts_num12_q;
      28'd16: rdata_next = uidsts_num13_q;
      28'd17: rdata_next = uidsts_num14_q;
      28'd18: rdata_next = uidsts_num15_q;
      28'd19: begin
        rdata_next[15:0]    = wbsts_tail_head_f_wbsts_tail_0_q;
        rdata_next[31:16]   = wbsts_tail_head_f_wbsts_head_0_q;
        rdata_next[47:32]   = wbsts_tail_head_f_wbsts_tail_1_q;
        rdata_next[63:48]   = wbsts_tail_head_f_wbsts_head_1_q;
        rdata_next[79:64]   = wbsts_tail_head_f_wbsts_tail_2_q;
        rdata_next[95:80]   = wbsts_tail_head_f_wbsts_head_2_q;
        rdata_next[111:96]  = wbsts_tail_head_f_wbsts_tail_3_q;
        rdata_next[127:112] = wbsts_tail_head_f_wbsts_head_3_q;
      end
      28'd20: begin
        rdata_next[15:0]    = wbsts_tail_head_s_wbsts_tail_4_q;
        rdata_next[31:16]   = wbsts_tail_head_s_wbsts_head_4_q;
        rdata_next[47:32]   = wbsts_tail_head_s_wbsts_tail_5_q;
        rdata_next[63:48]   = wbsts_tail_head_s_wbsts_head_5_q;
        rdata_next[79:64]   = wbsts_tail_head_s_wbsts_tail_6_q;
        rdata_next[95:80]   = wbsts_tail_head_s_wbsts_head_6_q;
        rdata_next[111:96]  = wbsts_tail_head_s_wbsts_tail_7_q;
        rdata_next[127:112] = wbsts_tail_head_s_wbsts_head_7_q;
      end
      28'd21: begin
        rdata_next[31:4]   = wbsts_addr_f_wbsts_addr_l_0_q;
        rdata_next[63:32]  = wbsts_addr_f_wbsts_addr_h_0_q;
        rdata_next[95:68]  = wbsts_addr_f_wbsts_addr_l_1_q;
        rdata_next[127:96] = wbsts_addr_f_wbsts_addr_h_1_q;
      end
      28'd22: begin
        rdata_next[31:4]   = wbsts_addr_s_wbsts_addr_l_2_q;
        rdata_next[63:32]  = wbsts_addr_s_wbsts_addr_h_2_q;
        rdata_next[95:68]  = wbsts_addr_s_wbsts_addr_l_3_q;
        rdata_next[127:96] = wbsts_addr_s_wbsts_addr_h_3_q;
      end
      28'd23: begin
        rdata_next[31:4]   = wbsts_addr_t_wbsts_addr_l_4_q;
        rdata_next[63:32]  = wbsts_addr_t_wbsts_addr_h_4_q;
        rdata_next[95:68]  = wbsts_addr_t_wbsts_addr_l_5_q;
        rdata_next[127:96] = wbsts_addr_t_wbsts_addr_h_5_q;
      end
      28'd24: begin
        rdata_next[31:4]   = wbsts_addr_fu_wbsts_addr_l_6_q;
        rdata_next[63:32]  = wbsts_addr_fu_wbsts_addr_h_6_q;
        rdata_next[95:68]  = wbsts_addr_fu_wbsts_addr_l_7_q;
        rdata_next[127:96] = wbsts_addr_fu_wbsts_addr_h_7_q;
      end
      28'd25: begin
        rdata_next[10:0] = drbb_mgr_free_uid_q;
        rdata_next[11]   = drbb_mgr_free_uid_vld_q;
        rdata_next[12]   = drbb_mgr_auto_srch_en_q;
        rdata_next[14]   = drbb_mgr_uid_hwmgr_en_q;
        rdata_next[15]   = drbb_mgr_pi_link_en_q;
      end
      default: rdata_next = {128{1'b1}};
    endcase
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      drbb_reg_rdata <= 128'h0;
    end else if (drbb_reg_ren) begin
      drbb_reg_rdata <= rdata_next;
    end
  end




  wire [7:0]   link_base_flds_we;
  wire [5:0]   cmd_rd_bus_err_flds_we;
  wire [11:0]  uidsts_core0_flds_we;
  wire [5:0]   drbb_mgr_flds_we;

  assign link_base_flds_we[0] = wr_link_base & (|drbb_reg_be[3:0]);
  assign link_base_flds_we[1] = wr_link_base & (|drbb_reg_be[7:4]);
  assign link_base_flds_we[2] = wr_link_base & (|drbb_reg_be[9:8]);
  assign link_base_flds_we[3] = wr_link_base & drbb_reg_be[13];
  assign link_base_flds_we[4] = wr_link_base & drbb_reg_be[13];
  assign link_base_flds_we[5] = wr_link_base & drbb_reg_be[13];
  assign link_base_flds_we[6] = wr_link_base & drbb_reg_be[13];
  assign link_base_flds_we[7] = wr_link_base & drbb_reg_be[13];

  assign cmd_rd_bus_err_flds_we[0] = wr_cmd_rd_bus_err & drbb_reg_be[0];
  assign cmd_rd_bus_err_flds_we[1] = wr_cmd_rd_bus_err & drbb_reg_be[0];
  assign cmd_rd_bus_err_flds_we[2] = wr_cmd_rd_bus_err & drbb_reg_be[0];
  assign cmd_rd_bus_err_flds_we[3] = wr_cmd_rd_bus_err & drbb_reg_be[0];
  assign cmd_rd_bus_err_flds_we[4] = wr_cmd_rd_bus_err & (|drbb_reg_be[7:4]);
  assign cmd_rd_bus_err_flds_we[5] = wr_cmd_rd_bus_err & (|drbb_reg_be[11:8]);

  assign uidsts_core0_flds_we[0]  = wr_uidsts_core0 & (|drbb_reg_be[1:0]);
  assign uidsts_core0_flds_we[1]  = wr_uidsts_core0 & drbb_reg_be[1];
  assign uidsts_core0_flds_we[2]  = wr_uidsts_core0 & drbb_reg_be[1];
  assign uidsts_core0_flds_we[3]  = wr_uidsts_core0 & (|drbb_reg_be[3:2]);
  assign uidsts_core0_flds_we[4]  = wr_uidsts_core0 & (|drbb_reg_be[5:4]);
  assign uidsts_core0_flds_we[5]  = wr_uidsts_core0 & drbb_reg_be[5];
  assign uidsts_core0_flds_we[6]  = wr_uidsts_core0 & drbb_reg_be[5];
  assign uidsts_core0_flds_we[7]  = wr_uidsts_core0 & (|drbb_reg_be[7:6]);
  assign uidsts_core0_flds_we[8]  = wr_uidsts_core0 & (|drbb_reg_be[9:8]);
  assign uidsts_core0_flds_we[9]  = wr_uidsts_core0 & drbb_reg_be[9];
  assign uidsts_core0_flds_we[10] = wr_uidsts_core0 & (|drbb_reg_be[13:12]);
  assign uidsts_core0_flds_we[11] = wr_uidsts_core0 & drbb_reg_be[13];

  assign drbb_mgr_flds_we[0] = wr_drbb_mgr & drbb_reg_be[1];
  assign drbb_mgr_flds_we[1] = wr_drbb_mgr & drbb_reg_be[1];
  assign drbb_mgr_flds_we[2] = wr_drbb_mgr & drbb_reg_be[1];
  assign drbb_mgr_flds_we[3] = wr_drbb_mgr & drbb_reg_be[1];
  assign drbb_mgr_flds_we[4] = wr_drbb_mgr & drbb_reg_be[1];
  assign drbb_mgr_flds_we[5] = wr_drbb_mgr & drbb_reg_be[1];




  reg  [7:0]   link_base_flds_we_d;
  reg  [5:0]   cmd_rd_bus_err_flds_we_d;
  reg  [11:0]  uidsts_core0_flds_we_d;
  reg  [5:0]   drbb_mgr_flds_we_d;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      link_base_flds_we_d      <= 8'h0;
      cmd_rd_bus_err_flds_we_d <= 6'h0;
      uidsts_core0_flds_we_d   <= 12'h0;
      drbb_mgr_flds_we_d       <= 6'h0;
    end else begin
      link_base_flds_we_d      <= link_base_flds_we;
      cmd_rd_bus_err_flds_we_d <= cmd_rd_bus_err_flds_we;
      uidsts_core0_flds_we_d   <= uidsts_core0_flds_we;
      drbb_mgr_flds_we_d       <= drbb_mgr_flds_we;
    end
  end




  wire         clr_en_core0;
  wire         clr_en_core1;

  assign lkbase_addr_l  = {link_base_lkbase_addr_l0_q, 4'h0};
  assign lkbase_addr_h  = link_base_lkbase_addr_h_q;
  assign wbsts_buf_maxn = link_base_wbsts_buf_max_num_q;

  assign clr_en_core0 = uidsts_core0_flds_we_d[9] & uidsts_core0_clear_en_core0_q;
  assign clr_en_core1 = uidsts_core0_flds_we_d[11] & uidsts_core0_clear_en_core1_q;
  assign clr_uid_en   = clr_en_core0 | clr_en_core1;
  assign clr_uid      = clr_en_core0 ? uidsts_core0_clear_uid_core0_q : uidsts_core0_clear_uid_core1_q;

  assign uid_select_core0 = uidsts_core0_uid_core0_q;
  assign uid_select_core1 = uidsts_core0_uid_core1_q;

  assign wbsts_err_cnsm  = link_base_flds_we_d[6] & link_base_wbsts_err_cnsm_q;
  assign wbsts_err_flush = link_base_flds_we_d[7] & link_base_wbsts_err_flush_q;

  assign rdlk_resp_err_cnsm  = cmd_rd_bus_err_flds_we_d[2] & cmd_rd_bus_err_rdlk_resp_err_cnsm_q;
  assign rdlk_resp_err_flush = cmd_rd_bus_err_flds_we_d[3] & cmd_rd_bus_err_rdlk_resp_err_flush_q;

  assign csr_fuid_rd_en     = (drbb_reg_addr[19:0] == (`DRBB_MGR-`REG_BASE_ADDR)) & drbb_reg_ren;
  assign csr_fuid_need      = drbb_mgr_flds_we_d[3] & drbb_mgr_need_uid_q;
  assign csr_fuid_auto_srch = drbb_mgr_auto_srch_en_q;
  assign uid_hwmgr_en       = drbb_mgr_uid_hwmgr_en_q;

  assign wbsts_addr_l_0 = {wbsts_addr_f_wbsts_addr_l_0_q, 4'h0};
  assign wbsts_addr_h_0 = wbsts_addr_f_wbsts_addr_h_0_q;
  assign wbsts_addr_l_1 = {wbsts_addr_f_wbsts_addr_l_1_q, 4'h0};
  assign wbsts_addr_h_1 = wbsts_addr_f_wbsts_addr_h_1_q;
  assign wbsts_addr_l_2 = {wbsts_addr_s_wbsts_addr_l_2_q, 4'h0};
  assign wbsts_addr_h_2 = wbsts_addr_s_wbsts_addr_h_2_q;
  assign wbsts_addr_l_3 = {wbsts_addr_s_wbsts_addr_l_3_q, 4'h0};
  assign wbsts_addr_h_3 = wbsts_addr_s_wbsts_addr_h_3_q;
  assign wbsts_addr_l_4 = {wbsts_addr_t_wbsts_addr_l_4_q, 4'h0};
  assign wbsts_addr_h_4 = wbsts_addr_t_wbsts_addr_h_4_q;
  assign wbsts_addr_l_5 = {wbsts_addr_t_wbsts_addr_l_5_q, 4'h0};
  assign wbsts_addr_h_5 = wbsts_addr_t_wbsts_addr_h_5_q;
  assign wbsts_addr_l_6 = {wbsts_addr_fu_wbsts_addr_l_6_q, 4'h0};
  assign wbsts_addr_h_6 = wbsts_addr_fu_wbsts_addr_h_6_q;
  assign wbsts_addr_l_7 = {wbsts_addr_fu_wbsts_addr_l_7_q, 4'h0};
  assign wbsts_addr_h_7 = wbsts_addr_fu_wbsts_addr_h_7_q;

  assign wbsts_head_0 = wbsts_tail_head_f_wbsts_head_0_q;
  assign wbsts_head_1 = wbsts_tail_head_f_wbsts_head_1_q;
  assign wbsts_head_2 = wbsts_tail_head_f_wbsts_head_2_q;
  assign wbsts_head_3 = wbsts_tail_head_f_wbsts_head_3_q;
  assign wbsts_head_4 = wbsts_tail_head_s_wbsts_head_4_q;
  assign wbsts_head_5 = wbsts_tail_head_s_wbsts_head_5_q;
  assign wbsts_head_6 = wbsts_tail_head_s_wbsts_head_6_q;
  assign wbsts_head_7 = wbsts_tail_head_s_wbsts_head_7_q;

endmodule
