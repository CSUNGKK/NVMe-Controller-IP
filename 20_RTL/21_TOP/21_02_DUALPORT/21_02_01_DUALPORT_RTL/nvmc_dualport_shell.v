module nvmc_dualport_shell #(
  parameter NSID_W      = 8,
  parameter NS_NUM      = 128,
  parameter PORT_NUM    = 2,
  parameter KEY_W       = 64,
  parameter GEN_W       = 32,
  parameter RESV_TYPE_W = 3,
  parameter ANA_ST_W    = 3,
  parameter ANA_GRP_W   = 3,
  parameter LBA_W       = 64,
  parameter LEN_W       = 32,
  parameter SEQ_W       = 32,
  parameter OVLP_DEPTH  = 1536,
  parameter CNT_W       = 12,
  parameter MSG_W       = 32,
  parameter SLOT_W      = 2,
  parameter AEN_CODE_W  = 8,
  parameter AEN_INFO_W  = 32,
  parameter MB_DEPTH    = 4,
  parameter MB_PTR_W    = 2,
  parameter MB_CNT_W    = 3,
  parameter AEN_DEPTH   = 4,
  parameter AEN_PTR_W   = 2,
  parameter AEN_CNT_W   = 3,
  parameter CTRL_ID_W   = 4,
  parameter FUNC_W      = 3,
  parameter BAR_W       = 64,
  parameter SIZE_W      = 32,
  parameter MSIX_BAR_W  = 3
) (
  input  wire                    clk,
  input  wire                    rst_n,

  input  wire                    pwr_fail,
  input  wire                    pwr_good,
  input  wire                    energy_ok,
  input  wire                    recover_en,
  input  wire [PORT_NUM-1:0]     plp_drain_ack,
  input  wire                    plp_flush_ack,

  output wire                    plp_stop_host,
  output wire                    plp_flush_busy,
  output wire                    plp_flush_done,
  output wire                    plp_flush_abort,
  output wire [2:0]              plp_flush_region,
  output wire                    plp_flush_req,
  output wire                    plp_recovery_busy,
  output wire                    plp_recovery_done,
  output wire [2:0]              plp_state,

  input  wire [1:0]              perst_n,
  input  wire [1:0]              flr_req,
  input  wire [1:0]              drain_ack,

  input  wire                    owner_cfg_wr,
  input  wire [NSID_W-1:0]       owner_cfg_nsid,
  input  wire [PORT_NUM-1:0]     owner_cfg_owner,
  input  wire                    owner_cfg_boot,

  input  wire                    ana_cfg_wr,
  input  wire [NSID_W-1:0]       ana_cfg_nsid,
  input  wire [ANA_ST_W-1:0]     ana_cfg_state,
  input  wire [ANA_GRP_W-1:0]    ana_cfg_group,

  input  wire [NSID_W-1:0]       lookup_nsid,
  input  wire [PORT_NUM-1:0]     lookup_port,

  input  wire [1:0]              cmd_valid,
  input  wire [2:0]              cmd_op0,
  input  wire [2:0]              cmd_op1,
  input  wire [NSID_W-1:0]       cmd_nsid0,
  input  wire [NSID_W-1:0]       cmd_nsid1,
  input  wire [KEY_W-1:0]        cmd_key0,
  input  wire [KEY_W-1:0]        cmd_key1,
  input  wire [KEY_W-1:0]        cmd_victim0,
  input  wire [KEY_W-1:0]        cmd_victim1,
  input  wire [RESV_TYPE_W-1:0]  cmd_type0,
  input  wire [RESV_TYPE_W-1:0]  cmd_type1,

  input  wire [1:0]              job_req,
  input  wire [NSID_W-1:0]       job_nsid0,
  input  wire [NSID_W-1:0]       job_nsid1,
  input  wire [LBA_W-1:0]        job_start0,
  input  wire [LBA_W-1:0]        job_start1,
  input  wire [LEN_W-1:0]        job_len0,
  input  wire [LEN_W-1:0]        job_len1,
  input  wire                    job_write0,
  input  wire                    job_write1,
  input  wire [SEQ_W-1:0]        job_seq0,
  input  wire [SEQ_W-1:0]        job_seq1,
  input  wire [1:0]              job_done,

  output wire [1:0]              job_full,
  output wire [2:0]              job_used0,
  output wire [2:0]              job_used1,
  output wire [1:0]              job_done_err,

  output wire                    enum_ready,
  output wire                    enum_cfg_err,
  output wire [2:0]              enum_err_code,

  input  wire [3:0]              wt0,
  input  wire [3:0]              wt1,
  input  wire [CNT_W-1:0]        quota0,
  input  wire [CNT_W-1:0]        quota1,
  input  wire [CNT_W-1:0]        shared_max,

  input  wire [1:0]              boot_cfg_wr,
  input  wire [NSID_W-1:0]       boot_cfg_nsid0,
  input  wire [NSID_W-1:0]       boot_cfg_nsid1,
  input  wire [LBA_W-1:0]        boot_cfg_base0,
  input  wire [LBA_W-1:0]        boot_cfg_base1,
  input  wire [LEN_W-1:0]        boot_cfg_size0,
  input  wire [LEN_W-1:0]        boot_cfg_size1,
  input  wire [1:0]              boot_cfg_en,

  input  wire [1:0]              enum_cfg_wr,
  input  wire [CTRL_ID_W-1:0]    enum_cfg_ctrl_id0,
  input  wire [CTRL_ID_W-1:0]    enum_cfg_ctrl_id1,
  input  wire [FUNC_W-1:0]       enum_cfg_func0,
  input  wire [FUNC_W-1:0]       enum_cfg_func1,
  input  wire [BAR_W-1:0]        enum_cfg_bar_base0,
  input  wire [BAR_W-1:0]        enum_cfg_bar_base1,
  input  wire [SIZE_W-1:0]       enum_cfg_bar_size0,
  input  wire [SIZE_W-1:0]       enum_cfg_bar_size1,
  input  wire [MSIX_BAR_W-1:0]   enum_cfg_msix_bar0,
  input  wire [MSIX_BAR_W-1:0]   enum_cfg_msix_bar1,
  input  wire [1:0]              enum_cfg_en,

  input  wire [1:0]              sec_req,
  input  wire                    sec_done_vld,
  input  wire [0:0]              sec_done_eng,

  output wire [PORT_NUM-1:0]     ns_owner,
  output wire                    ns_valid,
  output wire                    ns_boot,
  output wire                    ns_visible,
  output wire [ANA_ST_W-1:0]     ns_ana_state,
  output wire [ANA_GRP_W-1:0]    ns_ana_group,
  output wire                    ns_accessible,
  output wire                    ns_cfg_err,

  output reg  [1:0]              cmd_stall,
  output reg  [1:0]              cmd_status0,
  output reg  [1:0]              cmd_status1,
  output reg                     cmd_reject0,
  output reg                     cmd_reject1,

  output reg  [RESV_TYPE_W-1:0]  rpt_type,
  output reg  [GEN_W-1:0]        rpt_gen,
  output reg  [PORT_NUM-1:0]     rpt_holder,
  output reg  [KEY_W-1:0]        rpt_key0,
  output reg  [KEY_W-1:0]        rpt_key1,
  output reg  [PORT_NUM-1:0]     rpt_reg,
  output wire                    persist_req,
  output wire [NSID_W-1:0]       persist_nsid,

  input  wire                    resv_replay_start,
  input  wire                    resv_replay_src,
  input  wire [175:0]            resv_replay_data,
  input  wire                    resv_replay_valid,
  input  wire                    resv_replay_last,
  input  wire                    resv_replay_err,
  output wire                    resv_replay_ready,
  output wire                    resv_replay_busy,
  output wire                    resv_replay_done,
  output wire [15:0]             resv_replay_err_cnt,
  input  wire                    resv_replay_fault_clr,
  output wire                    resv_replay_fault,
  output wire                    lookup_stall,
  output wire [15:0]             resv_log_count,
  output wire [15:0]             resv_log_crc_err_cnt,
  output wire                    resv_log_overflow,
  output wire [15:0]             resv_log_drop_cnt,

  input  wire [1:0]              host_csr_req,
  input  wire [1:0]              host_csr_we,
  input  wire [63:0]             host_csr_addr,
  input  wire [63:0]             host_csr_wdata,
  input  wire [7:0]              host_csr_be,
  output wire [1:0]              host_csr_gnt,
  output wire [1:0]              host_csr_done,
  output wire [1:0]              host_csr_err,
  output wire [63:0]             host_csr_rdata,
  output wire                    csr_we,
  output wire                    csr_re,
  output wire [31:0]             csr_addr,
  output wire [31:0]             csr_wdata,
  output wire [3:0]              csr_be,
  input  wire [31:0]             csr_rdata,

  output wire [PORT_NUM-1:0]     port_rst_n,
  output wire [PORT_NUM-1:0]     drain_req,
  output wire [PORT_NUM-1:0]     reset_busy,
  output wire [PORT_NUM-1:0]     reset_done,
  output wire [PORT_NUM-1:0]     port_drain_timeout,

  output reg                     media_job_vld,
  output reg  [PORT_NUM-1:0]     media_job_port,
  output reg  [LBA_W-1:0]        media_job_start,
  output reg  [LEN_W-1:0]        media_job_len,
  output reg                     media_job_write,
  output reg  [SEQ_W-1:0]        media_job_seq,
  output reg                     media_wait,
  output reg                     media_abort,
  output reg  [15:0]             media_hit_idx,
  output wire [1:0]              job_deny,

  output wire [1:0]              quota_credit,
  output wire [CNT_W-1:0]        buf_used0,
  output wire [CNT_W-1:0]        buf_used1,
  output wire [CNT_W-1:0]        buf_shared,
  output wire [1:0]              buf_overflow,

  output wire [1:0]              sec_grant,
  output wire [0:0]              sec_eng0,
  output wire [0:0]              sec_eng1,
  output wire [1:0]              sec_busy,
  output wire [1:0]              sec_port_busy,

  input  wire [1:0]              host_in_wr,
  input  wire [MSG_W-1:0]        host_in_data0,
  input  wire [MSG_W-1:0]        host_in_data1,
  output wire [1:0]              fw_in_vld,
  output wire [MSG_W-1:0]        fw_in_data0,
  output wire [MSG_W-1:0]        fw_in_data1,
  input  wire [1:0]              fw_in_ack,
  output wire [1:0]              in_drop,

  input  wire [1:0]              fw_out_wr,
  input  wire [MSG_W-1:0]        fw_out_data0,
  input  wire [MSG_W-1:0]        fw_out_data1,
  output wire [1:0]              host_out_vld,
  output wire [MSG_W-1:0]        host_out_data0,
  output wire [MSG_W-1:0]        host_out_data1,
  input  wire [1:0]              host_out_ack,
  output wire [1:0]              out_drop,

  input  wire                    fw_act_req,
  input  wire [SLOT_W-1:0]       fw_act_slot,
  input  wire                    fw_act_cancel,
  input  wire [1:0]              port_act_ack,
  output wire                    act_busy,
  output wire                    act_commit,
  output wire                    act_abort,
  output wire                    act_reject,
  output wire                    act_timeout,
  output wire [SLOT_W-1:0]       active_slot,

  input  wire                    aen_evt_vld,
  input  wire [AEN_CODE_W-1:0]   aen_evt_code,
  input  wire [AEN_INFO_W-1:0]   aen_evt_info,
  input  wire [1:0]              aen_evt_port_mask,
  output wire                    aen_evt_ready,
  output wire [1:0]              aen_vld,
  output wire [AEN_CODE_W-1:0]   aen_code0,
  output wire [AEN_CODE_W-1:0]   aen_code1,
  output wire [AEN_INFO_W-1:0]   aen_info0,
  output wire [AEN_INFO_W-1:0]   aen_info1,
  input  wire [1:0]              aen_ack,
  output wire [1:0]              aen_busy,
  output wire [15:0]             aen_drop_cnt
);

  nvmc_port_reset u_rst0 (
    .clk       (clk),
    .rst_n     (rst_n),
    .perst_n   (perst_n[0]),
    .flr_req   (flr_req[0]),
    .drain_ack (drain_ack[0]),
    .port_rst_n(port_rst_n[0]),
    .drain_req (drain_req[0]),
    .isolate   (),
    .reset_busy(reset_busy[0]),
    .reset_done(reset_done[0]),
    .drain_timeout(port_drain_timeout[0])
  );

  nvmc_port_reset u_rst1 (
    .clk       (clk),
    .rst_n     (rst_n),
    .perst_n   (perst_n[1]),
    .flr_req   (flr_req[1]),
    .drain_ack (drain_ack[1]),
    .port_rst_n(port_rst_n[1]),
    .drain_req (drain_req[1]),
    .isolate   (),
    .reset_busy(reset_busy[1]),
    .reset_done(reset_done[1]),
    .drain_timeout(port_drain_timeout[1])
  );

  wire        [RESV_TYPE_W-1:0]  persist_type;
  wire        [GEN_W-1:0]        persist_gen;
  wire        [PORT_NUM-1:0]     persist_holder;
  wire        [PORT_NUM-1:0]     persist_reg;
  wire        [KEY_W-1:0]        persist_key0;
  wire        [KEY_W-1:0]        persist_key1;

  reg        sub_cmd_valid;
  reg  [2:0] sub_cmd_op;
  reg  [NSID_W-1:0] sub_cmd_nsid;
  reg  [1:0] sub_cmd_port;
  reg  [KEY_W-1:0] sub_cmd_key;
  reg  [KEY_W-1:0] sub_cmd_victim;
  reg  [RESV_TYPE_W-1:0] sub_cmd_type;
  wire       sub_cmd_reject;
  wire [1:0] sub_cmd_status;

  always @(*) begin
    sub_cmd_valid  = 1'b0;
    sub_cmd_op     = 3'd0;
    sub_cmd_nsid   = {NSID_W{1'b0}};
    sub_cmd_port   = 2'b01;
    sub_cmd_key    = {KEY_W{1'b0}};
    sub_cmd_victim = {KEY_W{1'b0}};
    sub_cmd_type   = {RESV_TYPE_W{1'b0}};
    cmd_stall      = 2'b00;
    if (cmd_valid[0] && port_rst_n[0] && !plp_stop_host && !resv_replay_busy && !replay_fault) begin
      sub_cmd_valid = 1'b1;
      sub_cmd_op    = cmd_op0;
      sub_cmd_nsid  = cmd_nsid0;
      sub_cmd_port  = 2'b01;
      sub_cmd_key   = cmd_key0;
      sub_cmd_victim= cmd_victim0;
      sub_cmd_type  = cmd_type0;
      if (cmd_valid[1] && port_rst_n[1] && !plp_stop_host && !resv_replay_busy && !replay_fault) cmd_stall[1] = 1'b1;
    end else if (cmd_valid[1] && port_rst_n[1] && !plp_stop_host && !resv_replay_busy && !replay_fault) begin
      sub_cmd_valid = 1'b1;
      sub_cmd_op    = cmd_op1;
      sub_cmd_nsid  = cmd_nsid1;
      sub_cmd_port  = 2'b10;
      sub_cmd_key   = cmd_key1;
      sub_cmd_victim= cmd_victim1;
      sub_cmd_type  = cmd_type1;
    end
    if (cmd_valid[0] && (!port_rst_n[0] || resv_replay_busy || replay_fault))
      cmd_stall[0] = 1'b1;
    if (cmd_valid[1] && (!port_rst_n[1] || resv_replay_busy || replay_fault))
      cmd_stall[1] = 1'b1;
  end

  wire [RESV_TYPE_W-1:0] ns_rpt_type;
  wire [GEN_W-1:0]       ns_rpt_gen;
  wire [PORT_NUM-1:0]    ns_rpt_holder;
  wire [KEY_W-1:0]       ns_rpt_key0;
  wire [KEY_W-1:0]       ns_rpt_key1;
  wire [PORT_NUM-1:0]    ns_rpt_reg;

  nvmc_ns_subsys #(
    .NSID_W     (NSID_W),
    .NS_NUM     (NS_NUM),
    .PORT_NUM   (PORT_NUM),
    .KEY_W      (KEY_W),
    .GEN_W      (GEN_W),
    .RESV_TYPE_W(RESV_TYPE_W),
    .ANA_ST_W   (ANA_ST_W),
    .ANA_GRP_W  (ANA_GRP_W)
  ) u_ns (
    .clk             (clk),
    .rst_n           (rst_n),
    .owner_cfg_wr    (owner_cfg_wr),
    .owner_cfg_nsid  (owner_cfg_nsid),
    .owner_cfg_owner (owner_cfg_owner),
    .owner_cfg_boot  (owner_cfg_boot),
    .ana_cfg_wr      (ana_cfg_wr),
    .ana_cfg_nsid    (ana_cfg_nsid),
    .ana_cfg_state   (ana_cfg_state),
    .ana_cfg_group   (ana_cfg_group),
    .lookup_nsid     (lookup_nsid),
    .lookup_port     (lookup_port),
    .ns_owner        (ns_owner),
    .ns_valid        (ns_valid),
    .ns_boot         (ns_boot),
    .ns_visible      (ns_visible),
    .ns_ana_state    (ns_ana_state),
    .ns_ana_group    (ns_ana_group),
    .ns_accessible   (ns_accessible),
    .cmd_valid       (sub_cmd_valid),
    .cmd_op          (sub_cmd_op),
    .cmd_nsid        (sub_cmd_nsid),
    .cmd_port        (sub_cmd_port),
    .cmd_key         (sub_cmd_key),
    .cmd_victim_key  (sub_cmd_victim),
    .cmd_type        (sub_cmd_type),
    .cmd_reject      (sub_cmd_reject),
    .cmd_status      (sub_cmd_status),
    .abort_port_vld  (),
    .abort_port      (),
    .rpt_type        (ns_rpt_type),
    .rpt_gen         (ns_rpt_gen),
    .rpt_holder      (ns_rpt_holder),
    .rpt_key0        (ns_rpt_key0),
    .rpt_key1        (ns_rpt_key1),
    .rpt_reg         (ns_rpt_reg),
    .persist_req     (persist_req),
    .persist_nsid    (persist_nsid),
    .persist_type    (persist_type),
    .persist_gen     (persist_gen),
    .persist_holder  (persist_holder),
    .persist_reg     (persist_reg),
    .persist_key0    (persist_key0),
    .persist_key1    (persist_key1),
    .replay_start    (replay_start_int),
    .replay_data     (replay_data_int),
    .replay_valid    (replay_valid_int),
    .replay_last     (replay_last_int),
    .replay_err      (replay_err_int),
    .replay_ready    (replay_ready_int),
    .replay_busy     (replay_busy_int),
    .replay_done     (replay_done_int),
    .replay_err_cnt  (replay_err_cnt_int),
    .cfg_err         (ns_cfg_err)
  );

  wire                    replay_start_int;
  wire [175:0]            replay_data_int;
  wire                    replay_valid_int;
  wire                    replay_last_int;
  wire                    replay_ready_int;
  wire                    replay_busy_int;
  wire                    replay_done_int;
  wire [15:0]             replay_err_cnt_int;

  wire                    store_rd_busy;
  wire                    store_rd_done;
  reg                     store_done_hold;
  reg                     replay_fault;
  reg                     replay_done_q;
  wire [175:0]            store_rd_data;
  wire                    store_rd_valid;
  wire                    store_rd_last;
  wire                    store_rd_crc_err;
  wire [15:0]             store_crc_err_cnt;
  wire                    replay_err_int;

  assign replay_start_int = resv_replay_start &
                            (!resv_replay_src || (resv_log_count != 16'd0));
  assign replay_data_int  = resv_replay_src ? store_rd_data  : resv_replay_data;
  assign replay_valid_int = resv_replay_src ? store_rd_valid : resv_replay_valid;
  assign replay_last_int  = resv_replay_src ? store_rd_last  : resv_replay_last;
  assign replay_err_int   = resv_replay_src ? store_rd_crc_err : resv_replay_err;

  assign resv_replay_ready   = replay_ready_int;
  assign resv_replay_busy    = resv_replay_src ?
                               (store_rd_busy || replay_busy_int) : replay_busy_int;
  assign resv_replay_done    = resv_replay_src ?
                               ((store_rd_done || store_done_hold) &&
                                ((resv_log_count == 16'd0) || replay_done_int)) :
                               replay_done_int;
  assign resv_replay_err_cnt = replay_err_cnt_int;
  assign resv_replay_fault   = replay_fault;
  assign lookup_stall        = resv_replay_busy || replay_fault;
  assign resv_log_crc_err_cnt = store_crc_err_cnt;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      replay_fault  <= 1'b0;
      replay_done_q <= 1'b0;
    end else begin
      replay_done_q <= resv_replay_done;
      if (resv_replay_fault_clr)
        replay_fault <= 1'b0;
      else if (resv_replay_done && !replay_done_q &&
               (resv_replay_err_cnt != 16'd0))
        replay_fault <= 1'b1;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      store_done_hold <= 1'b0;
    else if (resv_replay_start)
      store_done_hold <= 1'b0;
    else if (store_rd_done)
      store_done_hold <= 1'b1;
  end

  nvmc_resv_persist_store #(
    .NSID_W      (NSID_W),
    .PORT_NUM    (PORT_NUM),
    .KEY_W       (KEY_W),
    .GEN_W       (GEN_W),
    .RESV_TYPE_W (RESV_TYPE_W),
    .DEPTH       (256),
    .AW          (8)
  ) u_resv_log (
    .clk          (clk),
    .rst_n        (rst_n),
    .wr_req       (persist_req),
    .wr_nsid      (persist_nsid),
    .wr_type      (persist_type),
    .wr_gen       (persist_gen),
    .wr_holder    (persist_holder),
    .wr_reg       (persist_reg),
    .wr_key0      (persist_key0),
    .wr_key1      (persist_key1),
    .wr_count     (resv_log_count),
    .wr_overflow  (resv_log_overflow),
    .wr_drop_cnt  (resv_log_drop_cnt),
    .rd_start     (resv_replay_start & resv_replay_src),
    .rd_busy      (store_rd_busy),
    .rd_done      (store_rd_done),
    .rd_data      (store_rd_data),
    .rd_valid     (store_rd_valid),
    .rd_last      (store_rd_last),
    .rd_ready     (replay_ready_int),
    .rd_count     (),
    .rd_crc_err   (store_rd_crc_err),
    .rd_crc_err_cnt(store_crc_err_cnt)
  );

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      cmd_status0 <= 2'd0;
      cmd_status1 <= 2'd0;
      cmd_reject0 <= 1'b0;
      cmd_reject1 <= 1'b0;
      rpt_type    <= {RESV_TYPE_W{1'b0}};
      rpt_gen     <= {GEN_W{1'b0}};
      rpt_holder  <= {PORT_NUM{1'b0}};
      rpt_key0    <= {KEY_W{1'b0}};
      rpt_key1    <= {KEY_W{1'b0}};
      rpt_reg     <= {PORT_NUM{1'b0}};
    end else begin
      if (sub_cmd_valid) begin
        if (sub_cmd_port[0]) begin
          cmd_status0 <= sub_cmd_status;
          cmd_reject0 <= sub_cmd_reject;
        end else begin
          cmd_status1 <= sub_cmd_status;
          cmd_reject1 <= sub_cmd_reject;
        end
      end
      if (sub_cmd_valid && (sub_cmd_op == 3'd5) && (sub_cmd_status == 2'd0)) begin
        rpt_type   <= ns_rpt_type;
        rpt_gen    <= ns_rpt_gen;
        rpt_holder <= ns_rpt_holder;
        rpt_key0   <= ns_rpt_key0;
        rpt_key1   <= ns_rpt_key1;
        rpt_reg    <= ns_rpt_reg;
      end
    end
  end

  wire [1:0] quota_alloc;
  wire [1:0] quota_free;

  nvmc_media_quota #(
    .CNT_W (CNT_W)
  ) u_quota (
    .clk       (clk),
    .rst_n     (rst_n),
    .port_rst_n0(port_rst_n[0]),
    .port_rst_n1(port_rst_n[1]),
    .alloc0    (quota_alloc[0]),
    .alloc1    (quota_alloc[1]),
    .free0     (quota_free[0]),
    .free1     (quota_free[1]),
    .quota0    (quota0),
    .quota1    (quota1),
    .shared_max(shared_max),
    .used0     (buf_used0),
    .used1     (buf_used1),
    .shared_by0(),
    .shared_by1(),
    .shared_used(buf_shared),
    .credit_ok0(quota_credit[0]),
    .credit_ok1(quota_credit[1]),
    .overflow0 (buf_overflow[0]),
    .overflow1 (buf_overflow[1])
  );

  wire [1:0] media_req;
  wire [1:0] media_grant;
  wire       media_grant_vld;
  wire [1:0] media_grant_port;
  wire [1:0] media_blocked;

  wire       job_rel_vld;
  wire [15:0] job_rel_idx;
  wire [1:0] job_rel_port;

  wire [1:0] boot_ok;
  wire [1:0] boot_deny;
  wire [1:0] boot_peer;
  wire       boot_cfg_err;

  nvmc_boot_ns #(
    .PORT_NUM (2),
    .NSID_W   (NSID_W),
    .LBA_W    (LBA_W),
    .LEN_W    (LEN_W)
  ) u_boot_ns (
    .clk        (clk),
    .rst_n      (rst_n),
    .cfg_wr     (boot_cfg_wr),
    .cfg_nsid0  (boot_cfg_nsid0),
    .cfg_nsid1  (boot_cfg_nsid1),
    .cfg_base0  (boot_cfg_base0),
    .cfg_base1  (boot_cfg_base1),
    .cfg_size0  (boot_cfg_size0),
    .cfg_size1  (boot_cfg_size1),
    .cfg_en     (boot_cfg_en),
    .chk_vld    (job_req & port_rst_n & {2{!resv_replay_busy}} & {2{!replay_fault}}),
    .chk_nsid0  (job_nsid0),
    .chk_nsid1  (job_nsid1),
    .chk_lba0   (job_start0),
    .chk_lba1   (job_start1),
    .chk_len0   (job_len0),
    .chk_len1   (job_len1),
    .port_rst_n (port_rst_n),
    .chk_ok     (boot_ok),
    .chk_deny   (boot_deny),
    .chk_peer   (boot_peer),
    .cfg_err    (boot_cfg_err),
    .boot_nsid0 (),
    .boot_nsid1 ()
  );

  assign job_deny = job_req & port_rst_n & {2{!plp_stop_host}} &
                    {2{!resv_replay_busy}} & {2{!replay_fault}} & boot_deny;
  assign media_req = job_req & port_rst_n & {2{!plp_stop_host}} &
                     {2{!resv_replay_busy}} & {2{!replay_fault}} & boot_ok &
                     {!job_full[1], !job_full[0]};

  nvmc_media_arb #(
    .PORT_NUM (2),
    .WT_W     (4),
    .SUM_W    (5)
  ) u_arb (
    .clk       (clk),
    .rst_n     (rst_n),
    .wt0       (wt0),
    .wt1       (wt1),
    .req       (media_req),
    .credit_ok (quota_credit),
    .grant     (media_grant),
    .grant_vld (media_grant_vld),
    .grant_port(media_grant_port),
    .blocked   (media_blocked),
    .cfg_err   ()
  );

  wire [1:0] ovlp_accept;
  wire       ovlp_accept_vld;
  wire [1:0] ovlp_accept_port;
  wire [15:0] ovlp_alloc_idx;
  wire [1:0] ovlp_hit;
  wire [15:0] ovlp_hit_idx0;
  wire [15:0] ovlp_hit_idx1;
  wire [1:0] ovlp_result0;
  wire [1:0] ovlp_result1;

  wire [LBA_W-1:0] push_start;
  wire [LEN_W-1:0] push_len;
  wire             push_write;
  wire [SEQ_W-1:0] push_seq;

  assign push_start = media_grant_port[0] ? job_start0 : job_start1;
  assign push_len   = media_grant_port[0] ? job_len0 : job_len1;
  assign push_write = media_grant_port[0] ? job_write0 : job_write1;
  assign push_seq   = media_grant_port[0] ? job_seq0 : job_seq1;

  nvmc_media_ovlp #(
    .PORT_NUM  (2),
    .TBL_DEPTH (OVLP_DEPTH),
    .LBA_W     (LBA_W),
    .LEN_W     (LEN_W),
    .SEQ_W     (SEQ_W)
  ) u_ovlp (
    .clk        (clk),
    .rst_n      (rst_n),
    .push_vld   (media_grant),
    .push_start0(push_start),
    .push_start1(push_start),
    .push_len0  (push_len),
    .push_len1  (push_len),
    .push_write0(push_write),
    .push_write1(push_write),
    .push_seq0  (push_seq),
    .push_seq1  (push_seq),
    .accept     (ovlp_accept),
    .accept_vld (ovlp_accept_vld),
    .accept_port(ovlp_accept_port),
    .alloc_idx  (ovlp_alloc_idx),
    .hit_vld    (ovlp_hit),
    .hit_idx0   (ovlp_hit_idx0),
    .hit_idx1   (ovlp_hit_idx1),
    .hit_port0  (),
    .hit_port1  (),
    .hit_seq0   (),
    .hit_seq1   (),
    .result0    (ovlp_result0),
    .result1    (ovlp_result1),
    .rel_vld    (job_rel_vld),
    .rel_idx    (job_rel_idx),
    .port_rst_n (port_rst_n),
    .table_full (),
    .table_empty()
  );

  always @(*) begin
    media_job_vld  = 1'b0;
    media_job_port = 2'b00;
    media_job_start = {LBA_W{1'b0}};
    media_job_len   = {LEN_W{1'b0}};
    media_job_write = 1'b0;
    media_job_seq   = {SEQ_W{1'b0}};
    media_wait      = 1'b0;
    media_abort     = 1'b0;
    media_hit_idx   = 16'd0;
    if ((resv_replay_busy || replay_fault) && (|(job_req & port_rst_n)))
      media_wait = 1'b1;
    if (media_grant_vld) begin
      if (media_grant_port[0]) begin
        if (ovlp_result0 == 2'd1) begin
          media_wait = 1'b1;
          media_hit_idx = ovlp_hit_idx0;
        end else if (ovlp_result0 == 2'd2) begin
          media_abort = 1'b1;
        end else if (ovlp_accept_vld && ovlp_accept_port[0]) begin
          media_job_vld  = 1'b1;
          media_job_port = 2'b01;
          media_job_start = job_start0;
          media_job_len   = job_len0;
          media_job_write = job_write0;
          media_job_seq   = job_seq0;
        end
      end else begin
        if (ovlp_result1 == 2'd1) begin
          media_wait = 1'b1;
          media_hit_idx = ovlp_hit_idx1;
        end else if (ovlp_result1 == 2'd2) begin
          media_abort = 1'b1;
        end else if (ovlp_accept_vld && ovlp_accept_port[1]) begin
          media_job_vld  = 1'b1;
          media_job_port = 2'b10;
          media_job_start = job_start1;
          media_job_len   = job_len1;
          media_job_write = job_write1;
          media_job_seq   = job_seq1;
        end
      end
    end
  end

  assign quota_alloc[0] = media_job_vld && media_job_port[0];
  assign quota_alloc[1] = media_job_vld && media_job_port[1];
  assign quota_free     = job_done;

  nvmc_job_track #(
    .PORT_NUM (2),
    .DEPTH    (4),
    .IDX_W    (16),
    .CNT_W    (3)
  ) u_job_track (
    .clk        (clk),
    .rst_n      (rst_n),
    .port_rst_n (port_rst_n),
    .alloc_vld  (media_job_vld),
    .alloc_port (media_job_port),
    .alloc_idx  (ovlp_alloc_idx),
    .done       (job_done),
    .full       (job_full),
    .done_err   (job_done_err),
    .used0      (job_used0),
    .used1      (job_used1),
    .rel_vld    (job_rel_vld),
    .rel_idx    (job_rel_idx),
    .rel_port   (job_rel_port)
  );

  nvmc_plp #(
    .PORT_NUM   (PORT_NUM)
  ) u_plp (
    .clk             (clk),
    .rst_n           (rst_n),
    .pwr_fail        (pwr_fail),
    .pwr_good        (pwr_good),
    .energy_ok       (energy_ok),
    .recover_en      (recover_en),
    .drain_ack       (plp_drain_ack),
    .job_active      (2'b00),
    .flush_ack       (plp_flush_ack),
    .recovery_ack    (plp_flush_ack),
    .stop_host       (plp_stop_host),
    .drain_req       (),
    .flush_busy      (plp_flush_busy),
    .flush_done      (plp_flush_done),
    .flush_abort     (plp_flush_abort),
    .flush_region    (plp_flush_region),
    .flush_req       (plp_flush_req),
    .recovery_busy   (plp_recovery_busy),
    .recovery_done   (plp_recovery_done),
    .recovery_region (),
    .recovery_req    (),
    .pwr_fail_latched(),
    .state           (plp_state)
  );

  nvmc_secu_pool #(
    .PORT_NUM (2),
    .ENG_NUM  (2)
  ) u_secu (
    .clk          (clk),
    .rst_n        (rst_n),
    .req          (sec_req),
    .port_rst_n   (port_rst_n),
    .done_vld     (sec_done_vld),
    .done_eng     (sec_done_eng),
    .grant        (sec_grant),
    .grant_vld    (),
    .grant_eng0   (sec_eng0),
    .grant_eng1   (sec_eng1),
    .eng_busy     (sec_busy),
    .port_busy    (sec_port_busy),
    .eng_owner_flat(),
    .cfg_err      ()
  );

  nvmc_fw_mbox #(
    .MSG_W     (MSG_W),
    .SLOT_W    (SLOT_W),
    .DEPTH     (MB_DEPTH),
    .PTR_W     (MB_PTR_W),
    .CNT_W     (MB_CNT_W)
  ) u_mbox (
    .clk           (clk),
    .rst_n         (rst_n),
    .port_rst_n    (port_rst_n),
    .host_in_wr    (host_in_wr),
    .host_in_data0 (host_in_data0),
    .host_in_data1 (host_in_data1),
    .fw_in_vld     (fw_in_vld),
    .fw_in_data0   (fw_in_data0),
    .fw_in_data1   (fw_in_data1),
    .fw_in_ack     (fw_in_ack),
    .in_drop       (in_drop),
    .fw_out_wr     (fw_out_wr),
    .fw_out_data0  (fw_out_data0),
    .fw_out_data1  (fw_out_data1),
    .host_out_vld  (host_out_vld),
    .host_out_data0(host_out_data0),
    .host_out_data1(host_out_data1),
    .host_out_ack  (host_out_ack),
    .out_drop      (out_drop),
    .fw_act_req    (fw_act_req),
    .fw_act_slot   (fw_act_slot),
    .fw_act_cancel (fw_act_cancel),
    .port_act_ack  (port_act_ack),
    .act_busy      (act_busy),
    .act_commit    (act_commit),
    .act_abort     (act_abort),
    .act_reject    (act_reject),
    .act_timeout   (act_timeout),
    .active_slot   (active_slot)
  );

  nvmc_aen_router #(
    .CODE_W    (AEN_CODE_W),
    .INFO_W    (AEN_INFO_W),
    .DEPTH     (AEN_DEPTH),
    .PTR_W     (AEN_PTR_W),
    .CNT_W     (AEN_CNT_W)
  ) u_aen (
    .clk           (clk),
    .rst_n         (rst_n),
    .port_rst_n    (port_rst_n),
    .evt_vld       (aen_evt_vld),
    .evt_code      (aen_evt_code),
    .evt_info      (aen_evt_info),
    .evt_port_mask (aen_evt_port_mask),
    .evt_ready     (aen_evt_ready),
    .aen_vld       (aen_vld),
    .aen_code0     (aen_code0),
    .aen_code1     (aen_code1),
    .aen_info0     (aen_info0),
    .aen_info1     (aen_info1),
    .aen_ack       (aen_ack),
    .aen_busy      (aen_busy),
    .drop_cnt      (aen_drop_cnt)
  );

  wire [CTRL_ID_W-1:0] enum_ctrl_id0_w;
  wire [CTRL_ID_W-1:0] enum_ctrl_id1_w;
  wire [FUNC_W-1:0]    enum_func0_w;
  wire [FUNC_W-1:0]    enum_func1_w;
  wire [BAR_W-1:0]     enum_bar_base0_w;
  wire [BAR_W-1:0]     enum_bar_base1_w;
  wire [SIZE_W-1:0]    enum_bar_size0_w;
  wire [SIZE_W-1:0]    enum_bar_size1_w;
  wire [MSIX_BAR_W-1:0] enum_msix_bar0_w;
  wire [MSIX_BAR_W-1:0] enum_msix_bar1_w;
  wire [1:0]           enum_en_w;

  nvmc_port_csr_route #(
    .ADDR_W       (32),
    .DATA_W       (32),
    .BE_W         (4),
    .CTRL_ID_W    (CTRL_ID_W),
    .CTRL_STRIDE  (32'h0000_8000)
  ) u_csr_route (
    .clk        (clk),
    .rst_n      (rst_n),
    .p0_rst_n   (port_rst_n[0]),
    .p0_req     (host_csr_req[0]),
    .p0_we      (host_csr_we[0]),
    .p0_addr    (host_csr_addr[31:0]),
    .p0_wdata   (host_csr_wdata[31:0]),
    .p0_be      (host_csr_be[3:0]),
    .p0_ctrl_id (enum_ctrl_id0_w),
    .p0_gnt     (host_csr_gnt[0]),
    .p0_done    (host_csr_done[0]),
    .p0_err     (host_csr_err[0]),
    .p0_rdata   (host_csr_rdata[31:0]),
    .p1_rst_n   (port_rst_n[1]),
    .p1_req     (host_csr_req[1]),
    .p1_we      (host_csr_we[1]),
    .p1_addr    (host_csr_addr[63:32]),
    .p1_wdata   (host_csr_wdata[63:32]),
    .p1_be      (host_csr_be[7:4]),
    .p1_ctrl_id (enum_ctrl_id1_w),
    .p1_gnt     (host_csr_gnt[1]),
    .p1_done    (host_csr_done[1]),
    .p1_err     (host_csr_err[1]),
    .p1_rdata   (host_csr_rdata[63:32]),
    .csr_we     (csr_we),
    .csr_re     (csr_re),
    .csr_addr   (csr_addr),
    .csr_wdata  (csr_wdata),
    .csr_be     (csr_be),
    .csr_rdata  (csr_rdata)
  );

  nvmc_port_enum #(
    .PORT_NUM    (2),
    .CTRL_ID_W   (CTRL_ID_W),
    .FUNC_W      (FUNC_W),
    .BAR_W       (BAR_W),
    .SIZE_W      (SIZE_W),
    .MSIX_BAR_W  (MSIX_BAR_W)
  ) u_enum (
    .clk           (clk),
    .rst_n         (rst_n),
    .port_rst_n    (port_rst_n),
    .cfg_wr        (enum_cfg_wr),
    .cfg_ctrl_id0  (enum_cfg_ctrl_id0),
    .cfg_ctrl_id1  (enum_cfg_ctrl_id1),
    .cfg_func0     (enum_cfg_func0),
    .cfg_func1     (enum_cfg_func1),
    .cfg_bar_base0 (enum_cfg_bar_base0),
    .cfg_bar_base1 (enum_cfg_bar_base1),
    .cfg_bar_size0 (enum_cfg_bar_size0),
    .cfg_bar_size1 (enum_cfg_bar_size1),
    .cfg_msix_bar0 (enum_cfg_msix_bar0),
    .cfg_msix_bar1 (enum_cfg_msix_bar1),
    .cfg_en        (enum_cfg_en),
    .ctrl_id0      (enum_ctrl_id0_w),
    .ctrl_id1      (enum_ctrl_id1_w),
    .func0         (enum_func0_w),
    .func1         (enum_func1_w),
    .bar_base0     (enum_bar_base0_w),
    .bar_base1     (enum_bar_base1_w),
    .bar_size0     (enum_bar_size0_w),
    .bar_size1     (enum_bar_size1_w),
    .msix_bar0     (enum_msix_bar0_w),
    .msix_bar1     (enum_msix_bar1_w),
    .en            (enum_en_w),
    .enum_ready    (enum_ready),
    .cfg_err       (enum_cfg_err),
    .err_code      (enum_err_code)
  );

endmodule
