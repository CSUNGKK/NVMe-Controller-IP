`include "nvmc_sq_def.svh"

module nvmc_sq_cmd_handler (
  input wire clk,
  input wire rst_n,
  input wire itv_cfg_en,
  input wire itv_cfg_wr,
  input wire [15:0] itv_cfg_addr,
  input wire [127:0] itv_cfg_wdata,
  input wire [15:0] itv_cfg_be,
  output wire [127:0] itv_cfg_rdata,
  output wire itv_cfg_busy,
  input wire bfm_cfg_en,
  input wire bfm_cfg_wr,
  input wire [10:0] bfm_cfg_addr,
  input wire [127:0] bfm_cfg_wdata,
  input wire [15:0] bfm_cfg_be,
  output wire [127:0] bfm_cfg_rdata,
  output wire bfm_cfg_busy,
  output wire sq_bufid_wr_req,
  input wire sq_bufid_wr_ack,
  output wire [63:0] sq_bufid_wr_addr,
  output wire [10-1:0] sq_bufid_wr_size,
  output wire [20-1:0] sq_bufid_wr_int_id,
  output wire [255:0] sq_bufid_wr_data,
  input wire [20-1:0] sq_bufid_bresp_wr_ret_id,
  input wire sq_bufid_bresp_wrvalid,
  input wire [1:0] sq_bufid_bresp_wrbresp,
  output wire hwr_ldlink_wr_req,
  input wire hwr_ldlink_wr_ack,
  output wire [63:0] hwr_ldlink_wr_addr,
  output wire [10-1:0] hwr_ldlink_wr_size,
  output wire [20-1:0] hwr_ldlink_wr_int_id,
  output wire [255:0] hwr_ldlink_wr_data,
  input wire [20-1:0] hwr_ldlink_bresp_wr_ret_id,
  input wire hwr_ldlink_bresp_wrvalid,
  input wire [1:0] hwr_ldlink_bresp_wrbresp,
  output wire bfm_mst_wr_req,
  input wire bfm_mst_wr_ack,
  output wire [64-1:0] bfm_mst_wr_addr,
  output wire [13-1:0] bfm_mst_wr_size,
  output wire [256-1:0] bfm_mst_wr_data,
  output wire [7-1:0] bfm_mst_wr_wuser,
  output wire [20-1:0] bfm_mst_wr_int_id,
  input wire [7-1:0] bfm_mst_wr_buser,
  input wire [20-1:0] bfm_bresp_wr_ret_id,
  input wire bfm_bresp_wrvalid,
  input wire [1:0] bfm_bresp_wrbresp,
  output wire bfm_bresp_wrready,
  output wire bfm_mst_rd_req,
  input wire bfm_mst_rd_ack,
  output wire [64-1:0] bfm_mst_rd_addr,
  output wire [13-1:0] bfm_mst_rd_size,
  output wire [20-1:0] bfm_mst_rd_int_id,
  output wire [7-1:0] bfm_mst_rd_aruser,
  input wire [256-1:0] bfm_mst_rd_data,
  input wire bfm_mst_rd_data_valid,
  input wire [1:0] bfm_mst_rd_resp,
  input wire [20-1:0] bfm_mst_rd_ret_id,
  input wire bfm_mst_rd_req_valid,
  output wire bfm_mst_rd_ready,
  input wire bfm_mst_rd_eop,
  input wire sq_fetch_cmd_val,
  output wire sq_fetch_cmd_ack,
  input wire [572:0] sq_fetch_cmd,
  output reg fwrq_cmd_val,
  input wire fwrq_cmd_ack,
  output reg [640:0] fwrq_cmd,
  output wire hwrq_cmd_val,
  input wire hwrq_cmd_ack,
  output wire [255:0] hwrq_cmd,
  output wire hwr_rc_val,
  input wire hwr_rc_ack,
  output wire [640:0] hwr_rc_cmd,
  output wire dma_hww_descr_empty,
  input wire dma_hww_descr_pop,
  output wire [767:0] dma_hww_descr_pop_data,
  output wire dma_hww_stat_full,
  input wire dma_hww_stat_push,
  input wire [7:0] dma_hww_stat_cmd_id,
  input wire [31:0] dma_hww_stat_push_data,
  input wire dma_hww_buf_req,
  input wire [7:0] dma_hww_buf_req_id,
  output wire dma_hww_buf_ack,
  output wire [15:0] dma_hww_buf_bid,
  output wire [1:0] dma_hww_buf_grp,
  output wire [7:0] dma_hww_buf_num,
  output wire hwr_fuid_req,
  output wire [95:0] hwr_fuid_req_info,
  input wire hwr_fuid_ack,
  input wire [10:0] hwr_fuid_ack_info,
  input wire nfc0_rls_en,
  input wire [15:0] nfc0_rls_id,
  input wire [1:0] nfc0_rls_grp,
  output wire nfc0_rls_ack,
  input wire nfc1_rls_en,
  input wire [15:0] nfc1_rls_id,
  input wire [1:0] nfc1_rls_grp,
  output wire nfc1_rls_ack,
  input wire nfc2_rls_en,
  input wire [15:0] nfc2_rls_id,
  input wire [1:0] nfc2_rls_grp,
  output wire nfc2_rls_ack,
  input wire nfc3_rls_en,
  input wire [15:0] nfc3_rls_id,
  input wire [1:0] nfc3_rls_grp,
  output wire nfc3_rls_ack,
  output wire intr_bfm_bufc_rls_err,
  output wire intr_bfm_wmdram_rls_err,
  output wire intr_bfm_gcdram_rls_err,
  output wire intr_bfm_fw_mem_get_done,
  output wire intr_bfm_fw_mem_rls_done,
  output wire intr_intvr_irq,
  input wire rls_read_cq,
  input wire seq_infer_en,
  input wire [15:0] seq_infer_thr,
  input wire clear_io_depth,
  input wire hww_en,
  input wire hwr_en,
  input wire [63:0] hww_bid_list_base_addr,
  input wire [15:0] hww_bid_list_size,
  input wire hww_rply_cq,
  input wire [15:0] phy_sq_hostid_vec [255:0],
  input wire [3:0] ctrl_mps_vec [127:0],
  input wire [7:0] hww_max_bid,
  input wire media_aes_secure_rst_n,
  input wire media_aes_cfg_we,
  input wire [4:0] media_aes_cfg_idx,
  input wire [241:0] media_aes_cfg_wdata,
  input wire media_aes_cfg_lock,
  input wire media_aes_cfg_ren,
  input wire [7:0] media_aes_cfg_raddr,
  output wire [31:0] media_aes_cfg_rdata,
  output wire media_aes_cfg_locked,
  output wire media_aes_cfg_parity_err,
  input wire [11:0] media_aes_apb_paddr,
  input wire media_aes_apb_psel,
  input wire media_aes_apb_penable,
  input wire media_aes_apb_pwrite,
  input wire [31:0] media_aes_apb_pwdata,
  input wire [2:0] media_aes_apb_pprot,
  input wire [3:0] media_aes_apb_pstrb,
  output wire [31:0] media_aes_apb_prdata,
  output wire media_aes_apb_pready,
  output wire media_aes_apb_pslverr,
  input wire media_aes_cfg_parity_err_clr,
  output wire media_aes_cfg_range_err,
  output wire media_aes_cfg_fatal,
  input wire [2:0] ns_lba_size [127:0],
  input wire [127:0] ns_meta_true,
  input wire [2:0] ns_meta_size [127:0],
  input wire [127:0] ns_mtelba,
  input wire [1:0] ns_pit [127:0],
  input wire [1:0] ns_pif [127:0],
  input wire [127:0] ns_pip,
  input wire [6:0] ns_sts [127:0],
  input wire [63:0] ns_lbstm [127:0],
  input wire [127:0] ns_nsen,
  input wire [15:0] ns_max_nlb [127:0],
  input wire [63:0] ns_max_lba [127:0],
  input wire [63:0] hwr_ldlink_base_addr,
  input wire hwr_uid_req_en,
  input wire hwr_itv_req_en,
  input wire hwr_rply_cq,
  input wire slp_i,
  input wire dslp_i,
  input wire sd_i,
  input wire dft_scan_en_i,
  input wire dft_mbist_mode_i,
  input wire dft_scan_mode_i,
  input wire [2:0] uhd2prf_rtsel_i,
  input wire [2:0] uhd2prf_wtsel_i,
  input wire [1:0] uhd2prf_mtsel_i,
  input wire [1:0] rtsel_i,
  input wire [1:0] wtsel_i
);

localparam ST_IDLE  = 2'd0;
localparam ST_CHK   = 2'd1;
localparam ST_ROUTE = 2'd2;
localparam ST_WAIT  = 2'd3;


wire         fetch_wr_en;
reg          fetch_rd_en;
reg          fetch_rd_d;
wire [572:0] fetch_rd_dat;
wire         fetch_full;
wire         fetch_empty;


reg  [572:0] cmd_cur;
reg  [1:0]   cur_state;
reg  [1:0]   next_state;
reg          hww_val_q;
reg          hww_val_d;
reg          hwr_val_q;
reg          hwr_val_d;
reg  [688:0] hww_dat_q;
reg  [688:0] hww_dat_d;
reg  [697:0] hwr_dat_q;
reg  [697:0] hwr_dat_d;


wire         cmd_admin;
wire [23:0]  cmd_sqid;
wire [15:0]  cmd_cqid;
wire         cmd_cmb;
wire [15:0]  cmd_ctlid;
wire [17:0]  cmd_status;
wire         route_hww;
wire         route_hwr;
wire [640:0] fwrq_prep;


wire         chk_nsid;
wire         chk_mps;
wire         chk_psdt;
wire         chk_fuse;
wire [16:0]  nlb_inc;
reg  [17:0]  bid_blk_cnt;
wire         chk_nlb;
wire         chk_slba;
wire [64:0]  elba_ext;
wire         chk_elba;
wire [12:0]  lba_bytes;
reg  [63:0]  prp_mask;
wire [63:0]  prp_off_bits;
wire [29:0]  blk_bytes_prod;
wire [30:0]  blk_bytes;
reg          prp_tail;
reg  [19:0]  prp_total;
wire         cmd_hw_ok;


reg          rel_wr_en;
wire         rel_rd_en;
reg  [640:0] rel_wr_dat;
wire [640:0] rel_rd_dat;
wire         rel_full;
wire         rel_empty;
reg          rel_busy_q;
reg          sel_hist_q;
wire         sel_pick;
wire         hww_rel_val;
wire [639:0] hww_rel_dat;
reg          hww_rel_ack_q;
wire         hww_rel_ack_d;
wire         hww_rel_ready;
wire         fwrq_val_d;
wire [640:0] fwrq_dat_d;


wire         hwr_crypto_hit;
wire         hwr_crypto_en;
wire         hwr_crypto_aes_en;
wire         hwr_crypto_sm4_en;
wire [7:0]   hwr_crypto_key;
wire [1:0]   hwr_crypto_mode_sel;
wire [1:0]   hwr_crypto_type_sel;
wire         hww_crypto_hit;
wire         hww_crypto_en;
wire         hww_crypto_aes_en;
wire         hww_crypto_sm4_en;
wire [7:0]   hww_crypto_key;
wire [1:0]   hww_crypto_mode_sel;
wire [1:0]   hww_crypto_type_sel;
wire         apb_we;
wire [4:0]   apb_idx;
wire [241:0] apb_wdata;
wire         apb_lock;
wire         apb_read_en;
wire [7:0]   apb_raddr;
wire         apb_par_clr;
wire         range_bad_comb;


wire         itv_req_we;
wire         itv_req_re;
wire [15:0]  itv_req_addr;
wire [127:0] itv_req_wdata;
wire [15:0]  itv_req_be;
wire [127:0] itv_req_rdata;
wire         hww_ack;
wire         hwr_ack;
wire         bid_req_vld;
wire [9:0]   bid_req_size;
wire         bid_req_rdy;
wire         bid_id_vld;
wire [18:0]  bid_id_dat;
wire         bid_id_rdy;
wire         wr_iq_push;
wire [107:0] wr_iq_data;
wire         wr_iq_full;
wire         wr_oq_pop;
wire [47:0]  wr_oq_data;
wire         wr_oq_empty;
wire         rd_iq_push;
wire [107:0] rd_iq_data;
wire         rd_iq_full;
wire         rd_oq_pop;
wire [47:0]  rd_oq_data;
wire         rd_oq_empty;


wire [31:0]  ns_code;
reg  [6:0]   ns_sel;
reg  [2:0]   ns_lba_sz_q;
reg  [2:0]   ns_meta_sz_q;
reg          ns_meta_v_q;
reg          ns_mte_q;
reg  [1:0]   ns_pit_q;
reg  [1:0]   ns_pif_q;
reg          ns_pip_q;
reg  [6:0]   ns_sts_q;
reg  [63:0]  ns_lbstm_q;
reg          ns_nsen_q;
reg  [63:0]  ns_mlba_q;
reg  [15:0]  ns_mnlb_q;
reg  [3:0]   ns_mps_q;
wire [2:0]   ns_lba_sz_d;
wire [2:0]   ns_meta_sz_d;
wire         ns_meta_v_d;
wire         ns_mte_d;
wire [1:0]   ns_pit_d;
wire [1:0]   ns_pif_d;
wire         ns_pip_d;
wire [6:0]   ns_sts_d;
wire [63:0]  ns_lbstm_d;
wire         ns_nsen_d;
wire [63:0]  ns_mlba_d;
wire [15:0]  ns_mnlb_d;
wire [3:0]   ns_mps_d;


assign sq_fetch_cmd_ack = ~fetch_full;
assign fetch_wr_en = sq_fetch_cmd_val & sq_fetch_cmd_ack;

nvmc_flop_based_queue_flush #(.width(573), .depth(4), .depth_log(2)) u_fetch_q (
  .clk(clk), .rst_n(rst_n),
  .push(fetch_wr_en), .pop(fetch_rd_en), .empty(fetch_empty),
  .flush(1'b0), .full(fetch_full),
  .data_in(sq_fetch_cmd), .data_out(fetch_rd_dat)
);


assign cmd_admin = (cmd_cur[535:512] < 24'd128);
assign cmd_sqid = cmd_admin ? {8'b0, cmd_cur[527:512]} : cmd_cur[535:512];
assign cmd_cqid = cmd_admin ? cmd_cur[551:536] : (cmd_cur[551:536] + 16'd128);
assign cmd_cmb = cmd_cur[569];
assign cmd_ctlid = cmd_cur[567:552];
assign cmd_status = {9'b0, ~chk_nsid, ~chk_mps, ~chk_psdt, ~chk_fuse,
                     ~chk_nlb, ~chk_slba, ~chk_elba, 1'b0, ~cmd_hw_ok};

assign chk_nsid = ns_nsen_q;
assign chk_mps = (ns_mps_q == 4'd0);
assign chk_psdt = (cmd_cur[15:14] != 2'b11);
assign chk_fuse = (cmd_cur[9:8] == 2'b00);
assign nlb_inc = {1'b0, cmd_cur[399:384]} + 17'd1;

always @(*) begin
  if (ns_lba_sz_q == 3'd0) begin
    bid_blk_cnt = {4'b0, nlb_inc[16:3]};
    if (nlb_inc[2:0] != 3'd0)
      bid_blk_cnt = {4'b0, nlb_inc[16:3]} + 18'd1;
  end else if (ns_lba_sz_q == 3'd3) begin
    bid_blk_cnt = {1'b0, nlb_inc};
  end else begin
    bid_blk_cnt = 18'h3FFFF;
  end
end

assign chk_nlb = (cmd_cur[399:384] < ns_mnlb_q) & (bid_blk_cnt <= {10'b0, hww_max_bid});
assign chk_slba = (cmd_cur[383:320] <= ns_mlba_q);
assign elba_ext = {1'b0, cmd_cur[383:320]} + {48'b0, nlb_inc};
assign chk_elba = (elba_ext[63:0] <= ns_mlba_q);

assign lba_bytes = (ns_lba_sz_q == 3'd0) ? 13'd512 : 13'd4096;

always @(*) begin
  case (ns_mps_q)
    4'd0: prp_mask = 64'h0000_0000_0000_0FFF;
    4'd1: prp_mask = 64'h0000_0000_0000_1FFF;
    4'd2: prp_mask = 64'h0000_0000_0000_3FFF;
    4'd3: prp_mask = 64'h0000_0000_0000_7FFF;
    default: prp_mask = 64'h0;
  endcase
end

assign prp_off_bits = (cmd_cur[15:14] == 2'b00) ? (cmd_cur[255:192] & prp_mask) : 64'h0;
assign blk_bytes_prod = {17'b0, lba_bytes} * {13'b0, nlb_inc};
assign blk_bytes = {1'b0, blk_bytes_prod} + {15'b0, prp_off_bits[15:0]};

always @(*) begin
  case (ns_mps_q)
    4'd0: begin
      prp_tail = (blk_bytes[11:0] != 12'h0);
      prp_total = {1'b0, blk_bytes[30:12]} + {19'b0, prp_tail};
    end
    4'd1: begin
      prp_tail = (blk_bytes[12:0] != 13'h0);
      prp_total = {2'b0, blk_bytes[30:13]} + {19'b0, prp_tail};
    end
    4'd2: begin
      prp_tail = (blk_bytes[13:0] != 14'h0);
      prp_total = {3'b0, blk_bytes[30:14]} + {19'b0, prp_tail};
    end
    4'd3: begin
      prp_tail = (blk_bytes[14:0] != 15'h0);
      prp_total = {4'b0, blk_bytes[30:15]} + {19'b0, prp_tail};
    end
    default: begin
      prp_tail = 1'b0;
      prp_total = 20'h0;
    end
  endcase
end

assign cmd_hw_ok = chk_nsid & chk_mps & chk_psdt & chk_fuse & chk_nlb & chk_slba & chk_elba;
assign route_hww = hww_en & ~cmd_admin & (cmd_cur[7:0] == 8'h01);
assign route_hwr = hwr_en & ~cmd_admin & (cmd_cur[7:0] == 8'h02);
assign fwrq_prep = {cmd_admin, cmd_ctlid[7:0], cmd_cmb, 4'b0, cmd_cur[568],
                    cmd_status, prp_total[15:0], prp_off_bits[15:0], 32'h0,
                    cmd_sqid[15:0], cmd_cqid, cmd_cur[511:0]};


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cur_state <= ST_IDLE;
    hww_val_q <= 1'b0;
    hwr_val_q <= 1'b0;
    fetch_rd_d <= 1'b0;
    hww_dat_q <= {689{1'b0}};
    hwr_dat_q <= {698{1'b0}};
    cmd_cur <= {573{1'b0}};
  end else begin
    cur_state <= next_state;
    hww_val_q <= hww_val_d;
    hwr_val_q <= hwr_val_d;
    fetch_rd_d <= fetch_rd_en;
    if (hww_val_d)
      hww_dat_q <= hww_dat_d;
    if (hwr_val_d)
      hwr_dat_q <= hwr_dat_d;
    if (fetch_rd_en)
      cmd_cur <= fetch_rd_dat;
  end
end


always @(*) begin
  next_state = cur_state;
  fetch_rd_en = 1'b0;
  hww_val_d = 1'b0;
  hwr_val_d = 1'b0;
  hww_dat_d = hww_dat_q;
  hwr_dat_d = hwr_dat_q;
  rel_wr_en = 1'b0;
  rel_wr_dat = {641{1'b0}};
  case (cur_state)
    ST_IDLE: begin
      if (!fetch_empty) begin
        next_state = ST_CHK;
        fetch_rd_en = 1'b1;
      end else begin
        next_state = ST_IDLE;
      end
    end
    ST_CHK: begin
      next_state = ST_ROUTE;
    end
    ST_ROUTE: begin
      if (route_hwr) begin
        next_state = ST_WAIT;
        hwr_val_d = 1'b1;
        hwr_dat_d = {cmd_status[8:0], prp_total[15:0], prp_off_bits[15:0],
                     ns_lbstm_q, ns_sts_q, ns_pip_q, ns_pif_q, ns_pit_q,
                     ns_mte_q, ns_meta_sz_q, ns_meta_v_q, ns_lba_sz_q, cmd_cur};
      end else if (route_hww & cmd_hw_ok) begin
        next_state = ST_WAIT;
        hww_val_d = 1'b1;
        hww_dat_d = {prp_total[15:0], prp_off_bits[15:0], ns_lbstm_q, ns_sts_q,
                     ns_pip_q, ns_pif_q, ns_pit_q, ns_mte_q, ns_meta_sz_q,
                     ns_meta_v_q, ns_lba_sz_q, cmd_cur};
      end else begin
        if (!rel_full) begin
          next_state = ST_IDLE;
          rel_wr_en = 1'b1;
          rel_wr_dat = fwrq_prep;
        end else begin
          next_state = ST_ROUTE;
        end
      end
    end
    ST_WAIT: begin
      if (hww_val_q & hww_ack) begin
        next_state = ST_IDLE;
        hww_val_d = 1'b0;
      end else if (hwr_val_q & hwr_ack) begin
        next_state = ST_IDLE;
        hwr_val_d = 1'b0;
      end else begin
        next_state = ST_WAIT;
        hww_val_d = hww_val_q;
        hwr_val_d = hwr_val_q;
      end
    end
    default: begin
      next_state = ST_IDLE;
    end
  endcase
end


nvmc_flop_based_queue_flush #(.width(641), .depth(4), .depth_log(2)) u_fwrq_q (
  .clk(clk), .rst_n(rst_n),
  .push(rel_wr_en), .pop(rel_rd_en), .empty(rel_empty),
  .flush(1'b0), .full(rel_full),
  .data_in(rel_wr_dat), .data_out(rel_rd_dat)
);

assign hww_rel_ready = hww_rel_val & ~hww_rel_ack_q;
assign sel_pick = (~rel_busy_q & ~rel_empty & hww_rel_ready) ? ~sel_hist_q :
                  (~rel_busy_q & ~rel_empty) ? 1'b1 :
                  (~rel_busy_q & hww_rel_ready) ? 1'b0 : sel_hist_q;
assign fwrq_val_d = (~rel_busy_q) ? (~rel_empty | hww_rel_ready) :
                    fwrq_cmd_val ? ~fwrq_cmd_ack : 1'b0;
assign fwrq_dat_d = sel_pick ? rel_rd_dat : {1'b0, hww_rel_dat};
assign hww_rel_ack_d = ~rel_busy_q & hww_rel_val & ~sel_pick;
assign rel_rd_en = fwrq_cmd_val & fwrq_cmd_ack & sel_pick;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rel_busy_q <= 1'b0;
    sel_hist_q <= 1'b0;
    fwrq_cmd <= {641{1'b0}};
    fwrq_cmd_val <= 1'b0;
    hww_rel_ack_q <= 1'b0;
  end else begin
    if (fwrq_val_d & ~rel_busy_q)
      rel_busy_q <= 1'b1;
    else if (fwrq_cmd_val & fwrq_cmd_ack)
      rel_busy_q <= 1'b0;
    if (fwrq_val_d)
      sel_hist_q <= sel_pick;
    if (~rel_busy_q & fwrq_val_d)
      fwrq_cmd <= fwrq_dat_d;
    fwrq_cmd_val <= fwrq_val_d;
    hww_rel_ack_q <= hww_rel_ack_d;
  end
end


nvmc_media_aes_csr #(.ENTRIES(32), .IDX_W(5), .CFG_W(242)) u_maes_apb (
  .clk(clk), .rst_n(rst_n), .sec_rst_n(media_aes_secure_rst_n),
  .paddr(media_aes_apb_paddr), .psel(media_aes_apb_psel),
  .penable(media_aes_apb_penable), .pwrite(media_aes_apb_pwrite),
  .pwdata(media_aes_apb_pwdata), .pprot(media_aes_apb_pprot),
  .pstrb(media_aes_apb_pstrb), .prdata(media_aes_apb_prdata),
  .pready(media_aes_apb_pready), .pslverr(media_aes_apb_pslverr),
  .cfg_we(apb_we), .cfg_idx(apb_idx), .cfg_wdata(apb_wdata),
  .cfg_lock(apb_lock), .cfg_ren(apb_read_en), .cfg_raddr(apb_raddr),
  .cfg_rdata(media_aes_cfg_rdata), .cfg_locked(media_aes_cfg_locked),
  .cfg_parity_err(media_aes_cfg_parity_err), .cfg_range_bad(range_bad_comb),
  .cfg_range_err(media_aes_cfg_range_err),
  .cfg_parity_err_clr(apb_par_clr)
);

nvmc_media_aes_cfg #(.ENTRIES(32), .IDX_W(5), .CFG_W(242)) u_maes_lut (
  .clk(clk), .rst_n(rst_n), .sec_rst_n(media_aes_secure_rst_n),
  .cfg_prog_en(media_aes_secure_rst_n),
  .cfg_we((media_aes_cfg_we | apb_we) & media_aes_secure_rst_n),
  .cfg_idx(apb_we ? apb_idx : media_aes_cfg_idx),
  .cfg_wdata(apb_we ? apb_wdata : media_aes_cfg_wdata),
  .cfg_lock((media_aes_cfg_lock | apb_lock) & media_aes_secure_rst_n),
  .cfg_ren(media_aes_cfg_ren | apb_read_en),
  .cfg_raddr(apb_read_en ? apb_raddr : media_aes_cfg_raddr),
  .cfg_rdata(media_aes_cfg_rdata), .cfg_locked(media_aes_cfg_locked),
  .cfg_parity_err(media_aes_cfg_parity_err), .cfg_range_bad(range_bad_comb),
  .cfg_range_err(media_aes_cfg_range_err), .cfg_fatal(media_aes_cfg_fatal),
  .cfg_parity_err_clr((media_aes_cfg_parity_err_clr | apb_par_clr) & media_aes_secure_rst_n),
  .lba_rd(hwr_dat_q[383:320]), .req_rd(hwr_val_q),
  .hit_rd(hwr_crypto_hit), .en_rd(hwr_crypto_en),
  .aes_rd(hwr_crypto_aes_en), .sm4_rd(hwr_crypto_sm4_en),
  .key_rd(hwr_crypto_key), .mode_rd(hwr_crypto_mode_sel),
  .type_rd(hwr_crypto_type_sel),
  .lba_wr(hww_dat_q[383:320]), .req_wr(hww_val_q),
  .hit_wr(hww_crypto_hit), .en_wr(hww_crypto_en),
  .aes_wr(hww_crypto_aes_en), .sm4_wr(hww_crypto_sm4_en),
  .key_wr(hww_crypto_key), .mode_wr(hww_crypto_mode_sel),
  .type_wr(hww_crypto_type_sel)
);


assign itv_cfg_busy = 1'b0;
assign itv_cfg_rdata = itv_req_rdata;
assign itv_req_we = itv_cfg_en & itv_cfg_wr;
assign itv_req_re = itv_cfg_en & ~itv_cfg_wr;
assign itv_req_addr = itv_cfg_addr;
assign itv_req_wdata = itv_cfg_wdata;
assign itv_req_be = itv_cfg_be;


nvmc_hww_proc_path nvmc_hww_proc_path (
  .clk(clk), .rst_n(rst_n), .intv_l_wen(itv_req_we), .intv_l_rden(itv_req_re),
  .intv_l_addr(itv_req_addr), .intv_l_wdata(itv_req_wdata), .intv_l_wdata_be(itv_req_be), .intv_l_rdata(itv_req_rdata),
  .hww_cmd_val(hww_val_q), .hww_cmd_ack(hww_ack), .hww_cmd(hww_dat_q), .fwrq_cmd_val(hww_rel_val),
  .fwrq_cmd_ack(hww_rel_ack_q), .fwrq_cmd(hww_rel_dat), .hwrq_cmd_val(hwrq_cmd_val), .hwrq_cmd_ack(hwrq_cmd_ack),
  .hwrq_cmd(hwrq_cmd), .dma_hww_descr_empty(dma_hww_descr_empty), .dma_hww_descr_pop(dma_hww_descr_pop), .dma_hww_descr_pop_data(dma_hww_descr_pop_data),
  .dma_hww_stat_full(dma_hww_stat_full), .dma_hww_stat_push(dma_hww_stat_push), .dma_hww_stat_cmd_id(dma_hww_stat_cmd_id), .dma_hww_stat_push_data(dma_hww_stat_push_data),
  .dma_hww_buf_req(dma_hww_buf_req), .dma_hww_buf_req_id(dma_hww_buf_req_id), .dma_hww_buf_ack(dma_hww_buf_ack), .dma_hww_buf_bid(dma_hww_buf_bid),
  .dma_hww_buf_grp(dma_hww_buf_grp), .dma_hww_buf_num(dma_hww_buf_num), .sq_bufid_wr_req(sq_bufid_wr_req), .sq_bufid_wr_ack(sq_bufid_wr_ack),
  .sq_bufid_wr_addr(sq_bufid_wr_addr), .sq_bufid_wr_size(sq_bufid_wr_size), .sq_bufid_wr_int_id(sq_bufid_wr_int_id), .sq_bufid_wr_data(sq_bufid_wr_data),
  .sq_bufid_bresp_wr_ret_id(sq_bufid_bresp_wr_ret_id), .sq_bufid_bresp_wrvalid(sq_bufid_bresp_wrvalid), .sq_bufid_bresp_wrbresp(sq_bufid_bresp_wrbresp), .bfm_bid_req_valid(bid_req_vld),
  .bfm_bid_req_size(bid_req_size), .bfm_bid_req_ready(bid_req_rdy), .bfm_alloc_id_valid(bid_id_vld), .bfm_alloc_id(bid_id_dat),
  .bfm_alloc_id_ready(bid_id_rdy), .intv_hw_inb_push(wr_iq_push), .intv_hw_inb_full(wr_iq_full), .intv_hw_inb_data(wr_iq_data),
  .intv_hw_outb_pop(wr_oq_pop), .intv_hw_outb_data(wr_oq_data), .intv_hw_outb_empty(wr_oq_empty), .hww_bid_list_base_addr(hww_bid_list_base_addr),
  .hww_bid_list_size(hww_bid_list_size), .hww_rply_cq(hww_rply_cq), .phy_sq_hostid_vec(phy_sq_hostid_vec), .hww_crypto_hit(hww_crypto_hit),
  .hww_crypto_en(hww_crypto_en), .hww_crypto_aes(hww_crypto_aes_en), .hww_crypto_sm4(hww_crypto_sm4_en), .hww_crypto_key(hww_crypto_key),
  .hww_crypto_mode(hww_crypto_mode_sel), .hww_crypto_type(hww_crypto_type_sel), .slp_i(slp_i), .dslp_i(dslp_i),
  .sd_i(sd_i), .dft_scan_en_i(dft_scan_en_i), .dft_mbist_mode_i(dft_mbist_mode_i), .dft_scan_mode_i(dft_scan_mode_i),
  .uhd2prf_rtsel_i(uhd2prf_rtsel_i), .uhd2prf_wtsel_i(uhd2prf_wtsel_i), .uhd2prf_mtsel_i(uhd2prf_mtsel_i)
);


nvmc_hwr_proc_path nvmc_hwr_proc_path (
  .clk(clk), .rst_n(rst_n), .hwr_cmd_val(hwr_val_q), .hwr_cmd_ack(hwr_ack),
  .hwr_cmd(hwr_dat_q), .hwr_rc_val(hwr_rc_val), .hwr_rc_ack(hwr_rc_ack), .hwr_rc_cmd(hwr_rc_cmd),
  .intv_hwr_inb_push(rd_iq_push), .intv_hwr_inb_data(rd_iq_data), .intv_hwr_inb_full(rd_iq_full), .intv_hwr_outb_pop(rd_oq_pop),
  .intv_hwr_outb_data(rd_oq_data), .intv_hwr_outb_empty(rd_oq_empty), .hwr_fuid_req(hwr_fuid_req), .hwr_fuid_req_info(hwr_fuid_req_info),
  .hwr_fuid_ack(hwr_fuid_ack), .hwr_fuid_ack_info(hwr_fuid_ack_info), .hwr_ldlink_wr_req(hwr_ldlink_wr_req), .hwr_ldlink_wr_ack(hwr_ldlink_wr_ack),
  .hwr_ldlink_wr_addr(hwr_ldlink_wr_addr), .hwr_ldlink_wr_size(hwr_ldlink_wr_size), .hwr_ldlink_wr_int_id(hwr_ldlink_wr_int_id), .hwr_ldlink_wr_data(hwr_ldlink_wr_data),
  .hwr_ldlink_bresp_wr_ret_id(hwr_ldlink_bresp_wr_ret_id), .hwr_ldlink_bresp_wrvalid(hwr_ldlink_bresp_wrvalid), .hwr_ldlink_bresp_wrbresp(hwr_ldlink_bresp_wrbresp), .rls_read_cq(rls_read_cq),
  .seq_infer_en(seq_infer_en), .seq_infer_thr(seq_infer_thr), .clear_io_depth(clear_io_depth), .hwr_en(hwr_en),
  .hwr_ldlink_base_addr(hwr_ldlink_base_addr), .hwr_uid_req_en(hwr_uid_req_en), .hwr_itv_req_en(hwr_itv_req_en), .hwr_rply_cq(hwr_rply_cq),
  .phy_sq_hostid_vec(phy_sq_hostid_vec), .hwr_crypto_hit(hwr_crypto_hit), .hwr_crypto_en(hwr_crypto_en), .hwr_crypto_aes(hwr_crypto_aes_en),
  .hwr_crypto_sm4(hwr_crypto_sm4_en), .hwr_crypto_key(hwr_crypto_key), .hwr_crypto_mode(hwr_crypto_mode_sel), .hwr_crypto_type(hwr_crypto_type_sel)
);


nvmc_itv_range_top nvmc_itv_range_top (
  .clk(clk), .rst_n(rst_n), .l_wen(itv_req_we), .l_rden(itv_req_re),
  .l_addr(itv_req_addr), .l_wdata(itv_req_wdata), .l_wdata_be(itv_req_be), .l_rdata(itv_req_rdata),
  .intvr_irq(intr_intvr_irq), .hw_wr_inb_push(wr_iq_push), .hw_wr_inb_data(wr_iq_data), .hw_wr_inb_full(wr_iq_full),
  .hw_rd_inb_push(rd_iq_push), .hw_rd_inb_data(rd_iq_data), .hw_rd_inb_full(rd_iq_full), .hw_wr_outb_pop(wr_oq_pop),
  .hw_wr_outb_data(wr_oq_data), .hw_wr_outb_empty(wr_oq_empty), .hw_rd_outb_pop(rd_oq_pop), .hw_rd_outb_data(rd_oq_data),
  .hw_rd_outb_empty(rd_oq_empty), .SLP(slp_i), .DSLP(dslp_i), .SD(sd_i),
  .RTSEL(rtsel_i), .WTSEL(wtsel_i)
);


bfm_top bfm_top (
  .clk(clk), .reset_n(rst_n), .slp_i(slp_i), .sd_i(sd_i),
  .dft_scan_en_i(dft_scan_en_i), .dft_mbist_mode_i(dft_mbist_mode_i), .dft_scan_mode_i(dft_scan_mode_i), .uhd2prf_rtsel_i(uhd2prf_rtsel_i),
  .uhd2prf_wtsel_i(uhd2prf_wtsel_i), .uhd2prf_mtsel_i(uhd2prf_mtsel_i), .bfm_cfg_en(bfm_cfg_en), .bfm_cfg_wr(bfm_cfg_wr),
  .bfm_cfg_addr(bfm_cfg_addr), .bfm_cfg_wdata(bfm_cfg_wdata), .bfm_cfg_be(bfm_cfg_be), .bfm_cfg_rdata(bfm_cfg_rdata),
  .bfm_cfg_busy(bfm_cfg_busy), .mst_wr_req(bfm_mst_wr_req), .mst_wr_ack(bfm_mst_wr_ack), .mst_wr_addr(bfm_mst_wr_addr),
  .mst_wr_size(bfm_mst_wr_size), .mst_wr_data(bfm_mst_wr_data), .mst_wr_wuser(bfm_mst_wr_wuser), .mst_wr_int_id(bfm_mst_wr_int_id),
  .mst_wr_buser(bfm_mst_wr_buser), .bresp_wr_ret_id(bfm_bresp_wr_ret_id), .bresp_wrvalid(bfm_bresp_wrvalid), .bresp_wrbresp(bfm_bresp_wrbresp),
  .bresp_wrready(bfm_bresp_wrready), .mst_rd_req(bfm_mst_rd_req), .mst_rd_ack(bfm_mst_rd_ack), .mst_rd_addr(bfm_mst_rd_addr),
  .mst_rd_size(bfm_mst_rd_size), .mst_rd_int_id(bfm_mst_rd_int_id), .mst_rd_aruser(bfm_mst_rd_aruser), .mst_rd_data(bfm_mst_rd_data),
  .mst_rd_data_valid(bfm_mst_rd_data_valid), .mst_rd_resp(bfm_mst_rd_resp), .mst_rd_ret_id(bfm_mst_rd_ret_id), .mst_rd_req_valid(bfm_mst_rd_req_valid),
  .mst_rd_ready(bfm_mst_rd_ready), .mst_rd_eop(bfm_mst_rd_eop), .nvmc_req_valid(bid_req_vld), .nvmc_req_size(bid_req_size[8:0]),
  .nvmc_req_ready(bid_req_rdy), .nvmc_id_valid(bid_id_vld), .nvmc_id(bid_id_dat), .nvmc_id_ready(bid_id_rdy),
  .nfc0_rls_en(nfc0_rls_en), .nfc0_rls_id(nfc0_rls_id), .nfc0_rls_grp(nfc0_rls_grp), .nfc0_rls_ack(nfc0_rls_ack),
  .nfc1_rls_en(nfc1_rls_en), .nfc1_rls_id(nfc1_rls_id), .nfc1_rls_grp(nfc1_rls_grp), .nfc1_rls_ack(nfc1_rls_ack),
  .nfc2_rls_en(nfc2_rls_en), .nfc2_rls_id(nfc2_rls_id), .nfc2_rls_grp(nfc2_rls_grp), .nfc2_rls_ack(nfc2_rls_ack),
  .nfc3_rls_en(nfc3_rls_en), .nfc3_rls_id(nfc3_rls_id), .nfc3_rls_grp(nfc3_rls_grp), .nfc3_rls_ack(nfc3_rls_ack),
  .bufc_rls_err(intr_bfm_bufc_rls_err), .wmdram_rls_err(intr_bfm_wmdram_rls_err), .gcdram_rls_err(intr_bfm_gcdram_rls_err), .fw_mem_get_done(intr_bfm_fw_mem_get_done),
  .fw_mem_rls_done(intr_bfm_fw_mem_rls_done)
);


assign ns_code = cmd_cur[63:32];

always @(*) begin
  ns_sel = 7'd0;
  if ((ns_code >= 32'd1) && (ns_code <= 32'd128))
    ns_sel = ns_code[6:0] + 7'h7f;
end

assign ns_lba_sz_d = ns_lba_size[ns_sel];
assign ns_meta_v_d = ns_meta_true[ns_sel];
assign ns_meta_sz_d = ns_meta_size[ns_sel];
assign ns_mte_d = ns_mtelba[ns_sel];
assign ns_pit_d = ns_pit[ns_sel];
assign ns_pif_d = ns_pif[ns_sel];
assign ns_pip_d = ns_pip[ns_sel];
assign ns_sts_d = ns_sts[ns_sel];
assign ns_lbstm_d = ns_lbstm[ns_sel];
assign ns_nsen_d = ((ns_code >= 32'd1) && (ns_code <= 32'd128)) ? ns_nsen[ns_sel] : 1'b0;
assign ns_mlba_d = ns_max_lba[ns_sel];
assign ns_mnlb_d = ns_max_nlb[cmd_ctlid[6:0]];
assign ns_mps_d = ctrl_mps_vec[cmd_ctlid[6:0]];

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ns_lba_sz_q <= 3'd0;
    ns_meta_v_q <= 1'b0;
    ns_meta_sz_q <= 3'd0;
    ns_mte_q <= 1'b0;
    ns_pit_q <= 2'd0;
    ns_pif_q <= 2'd0;
    ns_pip_q <= 1'b0;
    ns_sts_q <= 7'd0;
    ns_lbstm_q <= 64'd0;
    ns_nsen_q <= 1'b0;
    ns_mlba_q <= 64'd0;
    ns_mnlb_q <= 16'd0;
    ns_mps_q <= 4'd0;
  end else if (fetch_rd_d) begin
    ns_lba_sz_q <= ns_lba_sz_d;
    ns_meta_v_q <= ns_meta_v_d;
    ns_meta_sz_q <= ns_meta_sz_d;
    ns_mte_q <= ns_mte_d;
    ns_pit_q <= ns_pit_d;
    ns_pif_q <= ns_pif_d;
    ns_pip_q <= ns_pip_d;
    ns_sts_q <= ns_sts_d;
    ns_lbstm_q <= ns_lbstm_d;
    ns_nsen_q <= ns_nsen_d;
    ns_mlba_q <= ns_mlba_d;
    ns_mnlb_q <= ns_mnlb_d;
    ns_mps_q <= ns_mps_d;
  end
end

endmodule
