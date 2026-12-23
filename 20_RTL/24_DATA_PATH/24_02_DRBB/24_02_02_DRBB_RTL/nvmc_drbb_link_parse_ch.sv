`include "nvmc_drbb_def.svh"

module nvmc_drbb_link_parse_ch #(
  parameter CHN_REQID_MAX           = 20,
  parameter BUF1_SEG_NUM_LOG2       = 2,
  parameter BUF1_SEG_RSV_QUEUE_DWID = BUF1_SEG_NUM_LOG2 + 36 + $clog2(CHN_REQID_MAX),
  parameter LKFIFO_ODWID            = 128,
  parameter AXIM_H_WR_AWID          = 64,
  parameter CHID                    = 0
)(
  input                               buf1_seg_rsv_queue_empty,
  output logic                        buf1_seg_rsv_queue_pop,
  input  [BUF1_SEG_RSV_QUEUE_DWID-1:0] buf1_seg_rsv_queue_dout,
  output logic                        link_fifo_pop, input logic link_fifo_empty,
  input  [16*8-1:0]                   link_fifo_dout,
  output logic [AXIM_H_WR_AWID-1:0]   trans_addr,
  output logic [31:0]                 trans_size,
  output logic [10:0]                 trans_uid,
  output logic [BUF1_SEG_NUM_LOG2-1:0] trans_seg_num,
  output logic [1:0]                  trans_chid,
  output logic                        trans_lba_last_tr,
  output logic [6:0]                  trans_ctrl_id,
  output logic                        trans_port_id,
  output logic [$clog2(CHN_REQID_MAX)-1:0] trans_req_id,
  output logic [3:0]                  trans_dpkg_nlb,
  output logic                        trans_last_lba,
  output logic                        trans_push_req, input trans_push_ack,
  input  [CHN_REQID_MAX-1:0]          req_id_exec_err_avail_ch,
  input                               clk, input rst_n
);

  localparam integer DF_RIDW = $clog2(CHN_REQID_MAX);
  localparam [3:0]   DF_CHID = CHID[3:0];


  logic [3:0]                df_q_chid;
  logic [10:0]               df_q_uid;
  logic                      df_q_lba_size;
  logic [2:0]                df_q_md_size;
  logic                      df_q_lba_tr_mode, df_q_md_tr_mode;
  logic                      df_q_md_ptr_true, df_q_port_id;
  logic [6:0]                df_q_ctrl_id;
  logic [3:0]                df_q_dpkg_nlb;
  logic                      df_q_strip_mode, df_q_req_id_err;
  logic [DF_RIDW-1:0]        df_q_req_id;
  logic                      df_q_seg_num;
  logic [2:0]                df_lf_type;
  logic [DF_RIDW-1:0]        df_lf_req_id;
  logic [31:0]               df_lf_size;
  logic [63:0]               df_lf_addr;

  assign df_q_chid         = buf1_seg_rsv_queue_dout[3:0];
  assign df_q_uid          = buf1_seg_rsv_queue_dout[14:4];
  assign df_q_lba_size     = buf1_seg_rsv_queue_dout[15];
  assign df_q_md_size      = buf1_seg_rsv_queue_dout[18:16];
  assign df_q_lba_tr_mode  = buf1_seg_rsv_queue_dout[19];
  assign df_q_md_tr_mode   = buf1_seg_rsv_queue_dout[20];
  assign df_q_md_ptr_true  = buf1_seg_rsv_queue_dout[21];
  assign df_q_port_id      = buf1_seg_rsv_queue_dout[22];
  assign df_q_ctrl_id      = buf1_seg_rsv_queue_dout[29:23];
  assign df_q_dpkg_nlb     = buf1_seg_rsv_queue_dout[33:30];
  assign df_q_strip_mode   = buf1_seg_rsv_queue_dout[34];
  assign df_q_req_id_err   = buf1_seg_rsv_queue_dout[35];
  assign df_q_req_id       = buf1_seg_rsv_queue_dout[36 +: DF_RIDW];
  assign df_q_seg_num      = buf1_seg_rsv_queue_dout[36+DF_RIDW];
  assign df_lf_type        = link_fifo_dout[31:29];
  assign df_lf_req_id      = link_fifo_dout[DF_RIDW:1];
  assign df_lf_size        = link_fifo_dout[63:32];
  assign df_lf_addr        = link_fifo_dout[127:64];


  logic                      df_lk_meta_q, df_lk_data_q;
  logic [63:0]               df_lk_addr_q;
  logic [31:0]               df_lk_size_q;


  logic                      df_rsv_dvld_q, df_pop_d_q;
  logic                      df_reqid_neq_q, df_pop_req_q;
  logic                      df_is_dixmd_q, df_dlink_split_q, df_remain_stage_q;
  logic [2:0]                df_lba_cnt_q;
  logic [12:0]               df_lba_byte_cnt_q;
  logic [31:0]               df_dlink_remain_q, df_dixmd_remain_q;
  logic [AXIM_H_WR_AWID-1:0] df_dlink_stop_q, df_dixmd_stop_q;

  logic                      df_push_hsk, df_lba_done, df_dpkg_done;
  logic                      df_rt_err, df_md_used, df_dixmd_used;
  logic [12:0]               df_ud_bytes, df_lba_bytes;
  logic [8:0]                df_md_bytes;
  logic [12:0]               df_lba_byte_next;
  logic [31:0]               df_lba_aftrans;
  logic [31:0]               df_dlink_step, df_dixmd_step;

  assign trans_uid         = df_q_uid;
  assign trans_seg_num     = df_q_seg_num;
  assign trans_chid        = df_q_chid[1:0];
  assign trans_ctrl_id     = df_q_ctrl_id;
  assign trans_port_id     = df_q_port_id;
  assign trans_req_id      = df_q_req_id;
  assign trans_dpkg_nlb    = df_q_dpkg_nlb;
  assign df_ud_bytes       = df_q_lba_size ? 13'd512 : 13'd4096;
  assign df_md_bytes       = (df_q_md_size == 3'd0) ? 9'd0 :
                             ((df_q_md_size == 3'd2) ? 9'd16 :
                             ((df_q_md_size == 3'd3) ? 9'd64 : 9'd8));
  assign df_md_used        = |df_q_md_size;
  assign df_dixmd_used     = df_md_used & df_q_md_ptr_true & ~df_q_strip_mode;
  assign df_lba_bytes      = (df_dixmd_used | df_q_strip_mode) ? df_ud_bytes :
                             (df_ud_bytes + {4'd0, df_md_bytes});
  assign df_push_hsk       = trans_push_req & trans_push_ack;
  assign df_lba_byte_next  = df_lba_byte_cnt_q + trans_size[12:0];
  assign df_lba_done       = ((~df_dixmd_used) & df_push_hsk &
                              (df_lba_byte_next == df_lba_bytes)) |
                             (df_is_dixmd_q & df_push_hsk);
  assign df_dpkg_done      = df_lba_done &
                             ({1'b0, df_lba_cnt_q} == (df_q_dpkg_nlb - 4'd1));
  assign df_lba_aftrans    = df_is_dixmd_q ? 32'd0 :
                             ({19'd0, df_lba_byte_cnt_q} + df_dlink_remain_q);
  assign df_dlink_step     = df_q_lba_tr_mode ? df_lk_size_q :
                             (df_lk_size_q * {19'd0, df_lba_bytes});
  assign df_dixmd_step     = df_q_md_tr_mode ? df_lk_size_q :
                             (df_lk_size_q * {23'd0, df_md_bytes});
  assign df_rt_err         = req_id_exec_err_avail_ch[df_q_req_id];
  assign buf1_seg_rsv_queue_pop = ((df_q_chid == DF_CHID) & ~buf1_seg_rsv_queue_empty) &
                                  (df_dpkg_done | df_q_req_id_err | df_rt_err);
  assign link_fifo_pop     = df_pop_req_q & ~link_fifo_empty;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      trans_lba_last_tr     <= 1'b0;
      trans_push_req        <= 1'b0;
      trans_last_lba        <= 1'b0;
      trans_addr            <= {AXIM_H_WR_AWID{1'b0}};
      trans_size            <= 32'd0;
      df_lk_meta_q          <= 1'b0;
      df_lk_data_q          <= 1'b0;
      df_lk_addr_q          <= 64'd0;
      df_lk_size_q          <= 32'd0;
      df_rsv_dvld_q         <= 1'b0;
      df_pop_d_q            <= 1'b0;
      df_reqid_neq_q        <= 1'b0;
      df_pop_req_q          <= 1'b0;
      df_is_dixmd_q         <= 1'b0;
      df_dlink_split_q      <= 1'b0;
      df_remain_stage_q     <= 1'b0;
      df_lba_cnt_q          <= 3'd0;
      df_lba_byte_cnt_q     <= 13'd0;
      df_dlink_remain_q     <= 32'd0;
      df_dixmd_remain_q     <= 32'd0;
      df_dlink_stop_q       <= {AXIM_H_WR_AWID{1'b0}};
      df_dixmd_stop_q       <= {AXIM_H_WR_AWID{1'b0}};
    end else begin
      df_reqid_neq_q <= link_fifo_pop & (df_lf_req_id != df_q_req_id);
      df_pop_d_q     <= link_fifo_pop;

      if (link_fifo_pop) begin
        df_lk_meta_q <= (df_lf_type == 3'b011);
        df_lk_data_q <= (df_lf_type == 3'b100);
        df_lk_addr_q <= df_lf_addr;
        df_lk_size_q <= df_lf_size;
      end

      if (buf1_seg_rsv_queue_pop) df_rsv_dvld_q <= 1'b0;
      else if ((df_q_chid == DF_CHID) & ~df_rsv_dvld_q &
               ~buf1_seg_rsv_queue_empty) df_rsv_dvld_q <= 1'b1;

      if (link_fifo_pop | buf1_seg_rsv_queue_pop) df_pop_req_q <= 1'b0;
      else if (df_reqid_neq_q) df_pop_req_q <= 1'b1;
      else if (df_rsv_dvld_q & ~df_pop_d_q)
        df_pop_req_q <= df_is_dixmd_q ?
          (~|df_dlink_remain_q & ~|df_dixmd_remain_q) : (~|df_dlink_remain_q);

      if (df_push_hsk) trans_lba_last_tr <= 1'b0;
      else if (((~df_dixmd_used) &
                ((df_pop_d_q & ~df_reqid_neq_q) | (|df_dlink_remain_q)) &
                (df_lba_aftrans >= {19'd0, df_lba_bytes}) & df_rsv_dvld_q) |
               df_is_dixmd_q) trans_lba_last_tr <= 1'b1;

      if (df_push_hsk) trans_push_req <= 1'b0;
      else if (df_rsv_dvld_q) begin
        if (~df_is_dixmd_q & (|df_dlink_remain_q)) trans_push_req <= 1'b1;
        else if (df_is_dixmd_q & (|df_dixmd_remain_q)) trans_push_req <= 1'b1;
      end

      if (((|df_dlink_remain_q) | (|df_dixmd_remain_q)) & ~trans_push_req)
        trans_addr <= df_is_dixmd_q ? df_dixmd_stop_q : df_dlink_stop_q;

      if (!df_dixmd_used) df_is_dixmd_q <= 1'b0;
      else if (df_push_hsk) begin
        if (df_lba_byte_next == df_lba_bytes) df_is_dixmd_q <= 1'b1;
        else if (df_is_dixmd_q) df_is_dixmd_q <= 1'b0;
      end

      if (~df_is_dixmd_q) begin
        if (df_lba_aftrans > {19'd0, df_lba_bytes})
          trans_size <= {19'd0, df_lba_bytes} - {19'd0, df_lba_byte_cnt_q};
        else if (df_remain_stage_q) trans_size <= df_dlink_remain_q;
        else trans_size <= df_dlink_step;
      end else trans_size <= {23'd0, df_md_bytes};

      if (df_push_hsk & trans_lba_last_tr) trans_last_lba <= 1'b0;
      else if (df_rsv_dvld_q &
               ({1'b0, df_lba_cnt_q} == (df_q_dpkg_nlb - 4'd1)))
        trans_last_lba <= 1'b1;

      if (~df_is_dixmd_q) begin
        if (df_dlink_split_q & ~(|df_dlink_remain_q)) df_dlink_split_q <= 1'b0;
        else if (df_lba_aftrans > {19'd0, df_lba_bytes}) df_dlink_split_q <= 1'b1;
        if (df_dlink_split_q & df_push_hsk) df_remain_stage_q <= 1'b1;
        else if (~|df_dlink_remain_q) df_remain_stage_q <= 1'b0;
      end

      if (df_pop_d_q & ~df_reqid_neq_q & df_lk_data_q)
        df_dlink_remain_q <= df_dlink_step;
      else if (df_push_hsk & ~df_is_dixmd_q)
        df_dlink_remain_q <= df_dlink_remain_q - trans_size;

      if (df_push_hsk & ~df_is_dixmd_q) begin
        if (df_lba_byte_next == df_lba_bytes) df_lba_byte_cnt_q <= 13'd0;
        else df_lba_byte_cnt_q <= df_lba_byte_next;
      end

      if (df_lba_done) begin
        if ({1'b0, df_lba_cnt_q} == (df_q_dpkg_nlb - 4'd1)) df_lba_cnt_q <= 3'd0;
        else df_lba_cnt_q <= df_lba_cnt_q + 3'd1;
      end

      if (df_pop_d_q & ~df_reqid_neq_q & df_lk_data_q)
        df_dlink_stop_q <= df_lk_addr_q;
      else if (df_push_hsk & ~df_is_dixmd_q)
        df_dlink_stop_q <= trans_addr + {32'd0, trans_size};

      if (df_pop_d_q & ~df_reqid_neq_q & df_lk_meta_q)
        df_dixmd_stop_q <= df_lk_addr_q;
      else if (df_push_hsk & df_is_dixmd_q)
        df_dixmd_stop_q <= trans_addr + {32'd0, trans_size};

      if (df_pop_d_q & ~df_reqid_neq_q & df_lk_meta_q)
        df_dixmd_remain_q <= df_dixmd_step;
      else if (df_push_hsk & df_is_dixmd_q)
        df_dixmd_remain_q <= df_dixmd_remain_q - trans_size;
    end
  end

endmodule
