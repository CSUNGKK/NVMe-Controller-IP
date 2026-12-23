module nvmc_hww_proc_path (
  clk,
  rst_n,

  intv_l_wen,
  intv_l_rden,
  intv_l_addr,
  intv_l_wdata,
  intv_l_wdata_be,
  intv_l_rdata,

  dma_hww_descr_empty,
  dma_hww_descr_pop,
  dma_hww_descr_pop_data,
  dma_hww_stat_full,
  dma_hww_stat_push,
  dma_hww_stat_cmd_id,
  dma_hww_stat_push_data,
  dma_hww_buf_req,
  dma_hww_buf_req_id,
  dma_hww_buf_ack,
  dma_hww_buf_bid,
  dma_hww_buf_grp,
  dma_hww_buf_num,


  hww_cmd_val,
  hww_cmd_ack,
  hww_cmd,

  fwrq_cmd_val,
  fwrq_cmd_ack,
  fwrq_cmd,

  hwrq_cmd_val,
  hwrq_cmd_ack,
  hwrq_cmd,

  sq_bufid_wr_req,
  sq_bufid_wr_ack,
  sq_bufid_wr_addr,
  sq_bufid_wr_size,
  sq_bufid_wr_int_id,
  sq_bufid_wr_data,
  sq_bufid_bresp_wr_ret_id,
  sq_bufid_bresp_wrvalid,
  sq_bufid_bresp_wrbresp,

  bfm_bid_req_valid,
  bfm_bid_req_size,
  bfm_bid_req_ready,
  bfm_alloc_id_valid,
  bfm_alloc_id,
  bfm_alloc_id_ready,

  intv_hw_inb_push,
  intv_hw_inb_full,
  intv_hw_inb_data,
  intv_hw_outb_pop,
  intv_hw_outb_data,
  intv_hw_outb_empty,


  hww_bid_list_base_addr,
  hww_bid_list_size,
  hww_rply_cq,
  phy_sq_hostid_vec,

  hww_crypto_hit,
  hww_crypto_en,
  hww_crypto_aes,
  hww_crypto_sm4,
  hww_crypto_key,
  hww_crypto_mode,
  hww_crypto_type,

  slp_i,
  dslp_i,
  sd_i,
  dft_scan_en_i,
  dft_mbist_mode_i,
  dft_scan_mode_i,
  uhd2prf_rtsel_i,
  uhd2prf_wtsel_i,
  uhd2prf_mtsel_i
);


input           clk;
input           rst_n;


input           intv_l_wen;
input           intv_l_rden;
input  [15:0]   intv_l_addr;
input  [127:0]  intv_l_wdata;
input  [15:0]   intv_l_wdata_be;
output [127:0]  intv_l_rdata;


output          dma_hww_descr_empty;
input           dma_hww_descr_pop;
output [767:0]  dma_hww_descr_pop_data;
output          dma_hww_stat_full;
input           dma_hww_stat_push;
input  [7:0]    dma_hww_stat_cmd_id;
input  [31:0]   dma_hww_stat_push_data;
input           dma_hww_buf_req;
input  [7:0]    dma_hww_buf_req_id;
output          dma_hww_buf_ack;
output [15:0]   dma_hww_buf_bid;
output [1:0]    dma_hww_buf_grp;
output [7:0]    dma_hww_buf_num;


input           hww_cmd_val;
output          hww_cmd_ack;
input  [688:0]  hww_cmd;

output          fwrq_cmd_val;
input           fwrq_cmd_ack;
output [639:0]  fwrq_cmd;

output          hwrq_cmd_val;
input           hwrq_cmd_ack;
output [255:0]  hwrq_cmd;

output          sq_bufid_wr_req;
input           sq_bufid_wr_ack;
output [63:0]   sq_bufid_wr_addr;
output [10-1:0] sq_bufid_wr_size;
output [20-1:0] sq_bufid_wr_int_id;
output [255:0]  sq_bufid_wr_data;
input  [20-1:0] sq_bufid_bresp_wr_ret_id;
input           sq_bufid_bresp_wrvalid;
input  [1:0]    sq_bufid_bresp_wrbresp;


output          bfm_bid_req_valid;
output [9:0]    bfm_bid_req_size;
input           bfm_bid_req_ready;
input           bfm_alloc_id_valid;
input  [18:0]   bfm_alloc_id;
output          bfm_alloc_id_ready;


output          intv_hw_inb_push;
input           intv_hw_inb_full;
output [107:0]  intv_hw_inb_data;
output          intv_hw_outb_pop;
input  [47:0]   intv_hw_outb_data;
input           intv_hw_outb_empty;


input  [63:0]   hww_bid_list_base_addr;
input  [15:0]   hww_bid_list_size;
input           hww_rply_cq;
input  [15:0]   phy_sq_hostid_vec[255:0];

input           hww_crypto_hit;
input           hww_crypto_en;
input           hww_crypto_aes;
input           hww_crypto_sm4;
input  [7:0]    hww_crypto_key;
input  [1:0]    hww_crypto_mode;
input  [1:0]    hww_crypto_type;

input           slp_i;
input           dslp_i;
input           sd_i;
input           dft_scan_en_i;
input           dft_mbist_mode_i;
input           dft_scan_mode_i;
input  [2:0]    uhd2prf_rtsel_i;
input  [2:0]    uhd2prf_wtsel_i;
input  [1:0]    uhd2prf_mtsel_i;


reg           sq_bufid_wr_req;
reg  [63:0]   sq_bufid_wr_addr;
reg  [10-1:0] sq_bufid_wr_size;
reg  [20-1:0] sq_bufid_wr_int_id;
reg  [255:0]  sq_bufid_wr_data;

wire          hww_resv_buf_push;
wire [14:0]   cryp_tag;
wire [688:0]  hww_resv_buf_data_in;
wire          hww_resv_buf_flush;
reg           hww_resv_buf_pop;
reg           next_hww_resv_buf_pop;
wire          hww_resv_buf_empty;
wire          hww_resv_buf_full;
wire [688:0]  hww_resv_buf_data_out;

reg           current_intv_inb_state;
reg           next_intv_inb_state;

reg           next_intv_hw_inb_push;
reg           intv_hw_inb_push;
wire          intv_hw_inb_full;
reg  [107:0]  next_intv_hw_inb_data;
reg  [107:0]  intv_hw_inb_data;

reg           next_intv_hw_outb_pop;
reg           intv_hw_outb_pop;
wire [47:0]   intv_hw_outb_data;
wire          intv_hw_outb_empty;


wire [2:0]    intv_inb_opcode;
wire [39:0]   intv_inb_opid;
wire [15:0]   intv_inb_len;
wire [47:0]   intv_inb_start;
wire          intv_inb_mnum;
wire          cur_lbaf_dsize;
wire [15:0]   cur_cmd_nlba;

reg           hww_inter_buf_seg_consumed;
wire [2:0]    hww_inter_buf_aval_seg_num;
wire [3:0]    hww_inter_buf_aval_seg;
reg           next_hww_inter_buf_push;
reg           hww_inter_buf_push;
wire [2:0]    hww_inter_buf_push_seg;
reg  [688:0]  next_hww_inter_buf_data_in;
reg  [688:0]  hww_inter_buf_data_in;
reg           hww_inter_buf_pop;
reg  [2:0]    hww_inter_buf_pop_seg;
wire [688:0]  hww_inter_buf_data_out;
wire          hww_inter_buf_full;
wire          hww_inter_buf_empty;

reg  [2:0]    next_interbuf_id;
reg  [2:0]    current_interbuf_id;

reg  [2:0]    next_bfm_state;
reg  [2:0]    current_bfm_state;

reg           next_bfm_bid_req_valid;
reg           bfm_bid_req_valid;
wire          bfm_bid_req_ready;
reg  [9:0]    next_bfm_bid_req_size;
reg  [9:0]    bfm_bid_req_size;
wire          bfm_alloc_id_valid;
wire [18:0]   bfm_alloc_id;
wire          bfm_alloc_id_ready;

wire [15:0]   bfm_id;
wire [1:0]    bfm_grp;
wire          bfm_ctg;

reg  [1:0]    cur_intercmd_bfmgrp;
wire [1:0]    next_cur_intercmd_bfmgrp;
reg  [15:0]   cur_intercmd_bfmid;
wire [15:0]   next_cur_intercmd_bfmid;
reg  [7:0]    cur_intercmd_bfmid_cnt;
wire [7:0]    next_cur_intercmd_bfmid_cnt;
reg  [15:0]   cur_intercmd_total_bufcnt;
wire [15:0]   next_cur_intercmd_total_bufcnt;

wire          next_sq_bufid_wr_req;
wire [63:0]   next_sq_bufid_wr_addr;
wire [9:0]    next_sq_bufid_wr_size;
wire [19:0]   next_sq_bufid_wr_int_id;
wire [255:0]  next_sq_bufid_wr_data;

wire [64:0]   cur_bid_list_addr;
reg  [15:0]   cur_bid_list_cnt;
wire [15:0]   next_bid_list_cnt;
wire [17:0]   cur_bid_list_ofs;
wire [31:0]   cur_bid_list_data;

reg           hww_bid_idx_buf_wen;
wire [3:0]    hww_bid_idx_buf_aa;
wire [9:0]    hww_bid_idx_buf_d;
wire          hww_bid_idx_buf_ren;
wire [3:0]    hww_bid_idx_buf_ab;
wire [9:0]    hww_bid_idx_buf_q;

wire [3:0]    next_hww_bid_idx_wptr;
reg  [3:0]    hww_bid_idx_wptr;

reg           dma_hww_buf_ack;
reg           dma_read_buf_idx_vld;
reg           dma_read_desc_idx_vld;
reg  [4:0]    cur_dma_buf_idx;
reg  [3:0]    cur_dma_desc_idx;

wire          hww_bid_buf_wen;
wire [4:0]    hww_bid_buf_aa;
wire [25:0]   hww_bid_buf_d;
wire          hww_bid_buf_ren;
wire [4:0]    hww_bid_buf_ab;
wire [25:0]   hww_bid_buf_q;


wire          hww_bid_buf_full;
wire          hww_bid_buf_empty;
wire [4:0]    next_hww_bid_buf_wptr;
reg  [4:0]    hww_bid_buf_wptr;

wire [4:0]    next_hww_bid_buf_rptr;
reg  [4:0]    hww_bid_buf_rptr;
wire [5:0]    adr_hww_bid_idx_buf_q;
wire [5:0]    adr_hww_bid_idx_rptr;

reg           hww_inter_buf_data_out_vld;
reg           hww_dma_buf_write_en;

reg  [688:0]  cur_bfm_cmd;
reg  [688:0]  next_cur_bfm_cmd;

wire [767:0]  cur_dma_desc;

wire [31:0]   desc_dw0;
wire [31:0]   desc_dw1;
wire [31:0]   desc_dw2;
wire [31:0]   desc_dw3;
wire [31:0]   desc_dw4;
wire [31:0]   desc_dw5;
wire [31:0]   desc_dw6;
wire [31:0]   desc_dw7;
wire [31:0]   desc_dw8;
wire [31:0]   desc_dw9;
wire [31:0]   desc_dw10;
wire [31:0]   desc_dw11;
wire [31:0]   desc_dw12;
wire [31:0]   desc_dw13;
wire [31:0]   desc_dw14;
wire [31:0]   desc_dw15;
wire [31:0]   desc_dw16;
wire [31:0]   desc_dw17;
wire [31:0]   desc_dw18;
wire [31:0]   desc_dw19;
wire [31:0]   desc_dw20;
wire [31:0]   desc_dw21;
wire [31:0]   desc_dw22;
wire [31:0]   desc_dw23;

wire          desc_vld;
wire          desc_nxt_idx_true;
wire          desc_eoc;
wire          desc_gen_succ_cmpl;
wire [1:0]    desc_mode;
wire          desc_from_cmb;
wire          desc_port_id;
wire [2:0]    desc_lbas_log2;
wire          desc_trans_size_ctrl;
wire          desc_h_dptr_true;
wire          desc_sgl_true;
wire          desc_md_true;
wire [2:0]    desc_md_size;
wire          desc_mptr_true;
wire          desc_mptr_sgl_true;
wire          desc_pi_en;
wire          desc_copyw_pi_en;
wire [6:0]    desc_ctrl_id;
wire          desc_done;
wire [10:0]   desc_next_descr_idx;
wire [15:0]   desc_nvme_cid;
wire [15:0]   desc_logi_sqid;
wire [7:0]    desc_phy_sqid;
wire [7:0]    desc_phy_cqid;
wire [31:0]   desc_h_dptr_0;
wire [31:0]   desc_h_dptr_1;
wire [31:0]   desc_h_dptr_2;
wire [31:0]   desc_h_dptr_3;
wire [15:0]   desc_m_buf_id;
wire [3:0]    desc_m_sect_ofst;
wire [15:0]   desc_m_sect_num;
wire [1:0]    desc_m_buf_grp;
wire [7:0]    desc_hww_idx;
wire          desc_m_cryp_aes;
wire          desc_m_cryp_sm4;
wire [7:0]    desc_m_cryp_key;
wire [1:0]    desc_m_cryp_mode;
wire [1:0]    desc_m_cryp_type;
wire [1:0]    desc_e2e_prot_type;
wire [1:0]    desc_e2e_prot_fmt;
wire          desc_e2e_prot_loc;
wire          desc_mis_slba_ilbrt;
wire [1:0]    desc_m_dptr_type;
wire [31:0]   desc_slba_0;
wire [31:0]   desc_slba_1;
wire [25:0]   desc_trans_size;
wire [3:0]    desc_prinfo;
wire          desc_copyw_pract;
wire [6:0]    desc_sts;
wire          desc_stc;
wire [15:0]   desc_copy_elbat;
wire [31:0]   desc_h_mptr_0;
wire [31:0]   desc_h_mptr_1;
wire [31:0]   desc_lbstm_0;
wire [31:0]   desc_lbstm_1;
wire [31:0]   desc_lbt_0;
wire [31:0]   desc_lbt_1;
wire [31:0]   desc_copy_elbt_0;
wire [31:0]   desc_copy_elbt_1;
wire [15:0]   desc_lbt_2;
wire [15:0]   desc_copy_elbt_2;
wire [15:0]   desc_lbat;
wire [15:0]   desc_lbatm;

reg  [3:0]    dma_desc_buf_wptr;
wire [3:0]    next_dma_desc_buf_wptr;
reg  [3:0]    dma_desc_buf_rptr;
wire [3:0]    next_dma_desc_buf_rptr;
wire          dma_desc_buf_full;
wire          dma_desc_buf_empty;

reg           hww_dma_desc_buf_wen;
wire [3:0]    hww_dma_desc_buf_aa;
wire [767:0]  hww_dma_desc_buf_d;
wire          hww_dma_desc_buf_ren;
wire [3:0]    hww_dma_desc_buf_ab;
wire [767:0]  hww_dma_desc_buf_q;

reg           hww_dma_buf_wen;
wire [3:0]    hww_dma_buf_aa;
wire [620:0]  hww_dma_buf_d;
reg           hww_dma_buf_ren;
wire [3:0]    hww_dma_buf_ab;
wire [620:0]  hww_dma_buf_q;
reg  [3:0]    hww_dma_buf_rptr;
wire [3:0]    next_hww_dma_buf_rptr;
wire          hww_dma_buf_full;
wire          hww_dma_buf_empty;

reg  [1:0]    current_dmasts_state;
reg  [1:0]    next_dmasts_state;
reg  [31:0]   next_dma_status;
reg  [31:0]   cur_dma_status;
reg           dma_hww_stat_full;
reg           next_dma_hww_stat_full;

wire [255:0]  prepare_hwrq_cmd;
wire [24:0]   phy_sq_id;
reg           next_hwrq_cmd_val;
reg           hwrq_cmd_val;
reg  [255:0]  hwrq_cmd;
wire [639:0]  prepare_fwrq_cmd;
reg           next_fwrq_cmd_val;
reg           fwrq_cmd_val;
reg  [639:0]  fwrq_cmd;

wire          bid_list_form_flag;
wire          next_last_bid_pulse;
reg           cur_last_bid_pulse;
wire          next_last_bid_wait;
reg           cur_last_bid_wait;
reg           cur_last_bid_wait_d;
wire          cur_last_bid_wait_end;
wire          cur_intercmd_last_bid_list_flag;


assign hww_cmd_ack = !hww_resv_buf_full;

assign hww_resv_buf_push    = hww_cmd_val & hww_cmd_ack;




assign cryp_tag = {hww_crypto_hit & hww_crypto_en, hww_crypto_aes, hww_crypto_sm4,
                   hww_crypto_key, hww_crypto_mode, hww_crypto_type};
assign hww_resv_buf_data_in = {hww_cmd[688:601], cryp_tag, hww_cmd[585:0]};
assign hww_resv_buf_flush   = 1'b0;


wire   push_0              = hww_resv_buf_push;
wire   pop_0               = hww_resv_buf_pop;
wire   flush_0             = hww_resv_buf_flush;
wire          empty_0;
assign hww_resv_buf_empty = empty_0;
wire          full_0;
assign hww_resv_buf_full = full_0;
wire   [688:0] data_in_0   = hww_resv_buf_data_in;
wire [688:0]  data_out_0;
assign hww_resv_buf_data_out = data_out_0;



nvmc_flop_based_queue_flush #(689, 4, 2) hww_resv_buf (
    .clk      (clk       ),
    .rst_n    (rst_n     ),
    .push     (push_0    ),
    .pop      (pop_0     ),
    .empty    (empty_0   ),
    .flush    (flush_0   ),
    .full     (full_0    ),
    .data_in  (data_in_0 ),
    .data_out (data_out_0)
);














wire   push_1                    = hww_inter_buf_push;
wire   push_eop_1                = hww_inter_buf_push;
wire   [2:0] push_seg_1          = hww_inter_buf_push_seg;
wire   seg_consumed_1            = hww_inter_buf_seg_consumed;
wire [2:0]    aval_seg_num_1;
assign hww_inter_buf_aval_seg_num = aval_seg_num_1;
wire [3:0]    aval_seg_1;
assign hww_inter_buf_aval_seg = aval_seg_1;
wire   pop_1                     = hww_inter_buf_pop;
wire   pop_eop_1                 = hww_inter_buf_pop;
wire   [2:0] pop_seg_1           = hww_inter_buf_pop_seg;
wire          empty_1;
assign hww_inter_buf_empty = empty_1;
wire          full_1;
assign hww_inter_buf_full = full_1;
wire   [688:0] data_in_1         = hww_inter_buf_data_in;
wire [688:0]  data_out_1;
assign hww_inter_buf_data_out = data_out_1;


nvmc_sq_cmd_buffer #(
  .width          (689),
  .depth          (8  ),
  .depth_log      (3  ),
  .depth_addr     (16 ),
  .depth_addr_log (4  )
) hww_inter_buf (
        .clk          (clk           ),
        .rst_n        (rst_n         ),
        .push         (push_1        ),
        .push_eop     (1'b1          ),
        .push_err     (1'b0          ),
        .push_seg     (push_seg_1    ),
        .seg_consumed (seg_consumed_1),
        .aval_seg_num (aval_seg_num_1),
        .aval_seg     (aval_seg_1    ),
        .pop          (pop_1         ),
        .pop_eop      (pop_eop_1     ),
        .pop_seg      (pop_seg_1     ),
        .empty        (empty_1       ),
        .full         (full_1        ),
        .data_in      (data_in_1     ),
        .data_out     (data_out_1    )
);




assign cur_lbaf_dsize = hww_resv_buf_data_out[575:573]==3'b11;

assign hww_inter_buf_push_seg = current_interbuf_id;

assign intv_inb_opcode = 3'b011;
assign intv_inb_opid   = {37'b0, next_interbuf_id};
assign cur_cmd_nlba    = hww_resv_buf_data_out[399:384];

wire [63:0]   cur_cmd_slba;
wire [64:0]   cur_cmd_elba;
wire [61:0]   cur_cmd_intv_num;
assign cur_cmd_slba     = hww_resv_buf_data_out[383:320];
assign cur_cmd_elba     = {1'b0, cur_cmd_slba} + {49'h0, cur_cmd_nlba};
assign cur_cmd_intv_num = {1'b0, cur_cmd_elba[63:3]} - {1'b0, cur_cmd_slba[63:3]};
assign intv_inb_len     = cur_lbaf_dsize ? cur_cmd_nlba : cur_cmd_intv_num[15:0];
assign intv_inb_start   = cur_lbaf_dsize ? {hww_resv_buf_data_out[39:32], cur_cmd_slba[39:0]} : {hww_resv_buf_data_out[39:32], cur_cmd_slba[39:3], 3'b0};
assign intv_inb_mnum    = 1'b0;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    current_intv_inb_state    <= 1'b0;
    hww_resv_buf_pop          <= 1'b0;
    intv_hw_inb_push          <= 1'b0;
    current_interbuf_id       <= 3'b0;
    hww_inter_buf_push        <= 1'b0;
  end
  else begin
    current_intv_inb_state    <= next_intv_inb_state;
    hww_resv_buf_pop          <= next_hww_resv_buf_pop;
    intv_hw_inb_push          <= next_intv_hw_inb_push;
    current_interbuf_id       <= next_interbuf_id;
    hww_inter_buf_push        <= next_hww_inter_buf_push;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    intv_hw_inb_data          <= 108'b0;
  end
  else if(next_intv_hw_inb_push) begin
    intv_hw_inb_data          <= next_intv_hw_inb_data;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    hww_inter_buf_data_in          <= 689'b0;
  end
  else if(next_intv_hw_inb_push) begin
    hww_inter_buf_data_in          <= next_hww_inter_buf_data_in;
  end
end


always @(*) begin
  next_hww_resv_buf_pop      = 1'b0;
  next_intv_hw_inb_push      = 1'b0;
  next_intv_hw_inb_data      = 108'h0;
  hww_inter_buf_seg_consumed = 1'b0;
  next_interbuf_id           = current_interbuf_id;
  next_hww_inter_buf_push    = 1'b0;
  next_hww_inter_buf_data_in = hww_inter_buf_data_in;

  case(current_intv_inb_state)

  `SQ_INTV_INB_IDLE : begin

                        if(!hww_resv_buf_empty & !hww_inter_buf_full & !intv_hw_inb_full) begin

                          next_hww_resv_buf_pop   = 1'b1;

                          next_interbuf_id           = hww_inter_buf_aval_seg_num;
                          hww_inter_buf_seg_consumed = 1'b1;
                          next_hww_inter_buf_push    = 1'b1;
                          next_hww_inter_buf_data_in = hww_resv_buf_data_out;

                          next_intv_hw_inb_push   = 1'b1;
                          next_intv_hw_inb_data   = {intv_inb_mnum, intv_inb_start, intv_inb_len, intv_inb_opid, intv_inb_opcode};

                          next_intv_inb_state     = `SQ_INTV_INB_PUSH;

                        end
                        else
                          next_intv_inb_state     = `SQ_INTV_INB_IDLE;
                      end
  `SQ_INTV_INB_PUSH : begin
                        next_intv_inb_state = `SQ_INTV_INB_IDLE;
                      end
  default           : begin
                        next_intv_inb_state = `SQ_INTV_INB_IDLE;
                      end

  endcase
end




assign bfm_alloc_id_ready = (sq_bufid_wr_req) ? 1'b0 : !hww_bid_buf_full;


always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    hww_inter_buf_data_out_vld <= 1'b0;
  end
  else if(intv_hw_outb_pop) begin
    hww_inter_buf_data_out_vld <= 1'b1;
  end
  else begin
    hww_inter_buf_data_out_vld <= 1'b0;
  end
end


always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_bfm_cmd <= 689'h0;
  else if(current_bfm_state == `SQ_BFM_POPCMD)
    cur_bfm_cmd <= next_cur_bfm_cmd;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    current_bfm_state <= 3'b0;
    bfm_bid_req_valid <= 1'b0;
    bfm_bid_req_size  <= 10'b0;
  end
  else begin
    current_bfm_state <= next_bfm_state;
    bfm_bid_req_valid <= next_bfm_bid_req_valid    ;
    bfm_bid_req_size  <= next_bfm_bid_req_size     ;
  end
end

wire [9:0]    bfm_bid_size_lba512;
wire          bfm_bid_size_lba512_part;
wire [9:0]    bfm_bid_size_lba4k;
wire [16:0]   bfm_bid_lba_num;
assign bfm_bid_lba_num = {1'b0, cur_bfm_cmd[399:384]} + 1'b1;

assign bfm_bid_size_lba512_part = bfm_bid_lba_num[2:0]!=3'b0;
assign bfm_bid_size_lba512 = bfm_bid_size_lba512_part & (bfm_bid_lba_num[12:3] != 10'h3FF) ? bfm_bid_lba_num[12:3] + 10'b1 :
                             bfm_bid_size_lba512_part ? {1'b0, bfm_bid_lba_num[11:3]} + 10'b1 :
                             bfm_bid_lba_num[12:3];
assign bfm_bid_size_lba4k = bfm_bid_lba_num[9:0];

always @(*) begin
  intv_hw_outb_pop       = 1'b0;
  hww_inter_buf_pop_seg  = 3'b0;
  hww_inter_buf_pop      = 1'b0;
  next_cur_bfm_cmd       = cur_bfm_cmd;
  hww_bid_idx_buf_wen    = 1'b0;
  hww_dma_desc_buf_wen   = 1'b0;
  hww_dma_buf_wen        = 1'b0;
  next_bfm_bid_req_valid = 1'b0;
  next_bfm_bid_req_size  = bfm_bid_req_size;

  case(current_bfm_state)
  `SQ_BFM_IDLE   : begin
                     if(!intv_hw_outb_empty & !hww_inter_buf_empty) begin
                       intv_hw_outb_pop       = 1'b1;
                       hww_inter_buf_pop_seg  = intv_hw_outb_data[10:8];
                       hww_inter_buf_pop      = 1'b1;
                       next_bfm_state         = `SQ_BFM_POPCMD;
                     end
                     else
                       next_bfm_state         = `SQ_BFM_IDLE;
                   end
  `SQ_BFM_POPCMD : begin
                     next_cur_bfm_cmd    = hww_inter_buf_data_out;
                     next_bfm_state      = `SQ_BFM_PUSH;
                   end
  `SQ_BFM_PUSH   : begin
                     if(!hww_dma_buf_full) begin
                       next_bfm_bid_req_valid = 1'b1;
                       next_bfm_bid_req_size  = cur_bfm_cmd[575:573]==3'b00 ? bfm_bid_size_lba512 :
                                                bfm_bid_size_lba4k;
                       next_bfm_state         = `SQ_BFM_ALLOC;
                     end
                     else
                       next_bfm_state         = `SQ_BFM_PUSH;
                   end
  `SQ_BFM_ALLOC  : begin
                     if(bfm_bid_req_valid & bfm_bid_req_ready) begin



                       hww_bid_idx_buf_wen  = 1'b1;
                       hww_dma_desc_buf_wen = 1'b1;
                       hww_dma_buf_wen      = 1'b1;
                       next_bfm_state       = `SQ_BFM_END;
                     end
                     else begin
                       next_bfm_bid_req_valid = 1'b1;
                       next_bfm_state         = `SQ_BFM_ALLOC;
                     end
                   end
  `SQ_BFM_END    : begin
                     if(cur_intercmd_total_bufcnt[9:0] == bfm_bid_req_size[9:0]) begin
                       next_bfm_state       = `SQ_BFM_WAIT;
                     end
                     else begin
                       next_bfm_state       = `SQ_BFM_END;
                     end
                   end
  `SQ_BFM_WAIT   : begin
                     if(cur_last_bid_wait)
                       next_bfm_state = `SQ_BFM_WAIT;
                     else
                       next_bfm_state = `SQ_BFM_IDLE;
                   end
  default        : next_bfm_state = `SQ_BFM_IDLE;
  endcase
end





assign bfm_id  = bfm_alloc_id[15:0];
assign bfm_grp = bfm_alloc_id[17:16];
assign bfm_ctg = bfm_alloc_id[18];


assign next_cur_intercmd_bfmgrp    = (!bfm_ctg | cur_intercmd_bfmid_cnt==8'hFF) ? bfm_grp : cur_intercmd_bfmgrp;
assign next_cur_intercmd_bfmid     = (!bfm_ctg | cur_intercmd_bfmid_cnt==8'hFF) ? bfm_id : cur_intercmd_bfmid;
assign next_cur_intercmd_bfmid_cnt = (!bfm_ctg | cur_intercmd_bfmid_cnt==8'hFF) ? 8'h0 : cur_intercmd_bfmid_cnt + 1'b1;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    cur_intercmd_bfmgrp    <= 2'b0;
    cur_intercmd_bfmid     <= 16'h0;
    cur_intercmd_bfmid_cnt <= 8'h0;
  end
  else if (bfm_alloc_id_valid & bfm_alloc_id_ready) begin
    cur_intercmd_bfmgrp    <= next_cur_intercmd_bfmgrp;
    cur_intercmd_bfmid     <= next_cur_intercmd_bfmid;
    cur_intercmd_bfmid_cnt <= next_cur_intercmd_bfmid_cnt;
  end
end




assign next_cur_intercmd_total_bufcnt = (bfm_bid_req_valid & bfm_bid_req_ready & bfm_alloc_id_valid & bfm_alloc_id_ready) ? 16'h1 :
                                        (bfm_bid_req_valid & bfm_bid_req_ready) | (bfm_alloc_id_valid & bfm_alloc_id_ready & cur_intercmd_total_bufcnt[9:0]==10'h3FF) ? 16'h0 :
                                        (bfm_alloc_id_valid & bfm_alloc_id_ready) ? cur_intercmd_total_bufcnt + 1'b1 : cur_intercmd_total_bufcnt;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_intercmd_total_bufcnt <= 16'h0;
  else if((bfm_bid_req_valid & bfm_bid_req_ready) | (bfm_alloc_id_valid & bfm_alloc_id_ready))
    cur_intercmd_total_bufcnt <= next_cur_intercmd_total_bufcnt;
end


assign next_last_bid_pulse = bfm_alloc_id_valid & bfm_alloc_id_ready & ( (bfm_bid_req_size == 10'b1) | (cur_intercmd_total_bufcnt[9:0] + 10'd1 == bfm_bid_req_size[9:0]) | (cur_intercmd_total_bufcnt[9:0] == 10'h3FE));
always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_last_bid_pulse <= 1'b0;
  else if(next_last_bid_pulse)
    cur_last_bid_pulse <= 1'b1;
  else
    cur_last_bid_pulse <= 1'b0;
end

assign next_last_bid_wait = cur_last_bid_pulse & sq_bufid_wr_req ? 1'b1 :
                            cur_last_bid_wait & (!sq_bufid_wr_req & !hww_bid_buf_full) ? 1'b0 : cur_last_bid_wait;
always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_last_bid_wait <= 1'b0;
  else if(cur_last_bid_pulse | cur_last_bid_wait)
    cur_last_bid_wait <= next_last_bid_wait;
end



always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_last_bid_wait_d <= 1'b0;
  else if(cur_last_bid_wait)
    cur_last_bid_wait_d <= 1'b1;
  else
    cur_last_bid_wait_d <= 1'b0;
end

assign cur_last_bid_wait_end = !cur_last_bid_wait & cur_last_bid_wait_d;

assign cur_intercmd_last_bid_list_flag = (cur_last_bid_pulse & !sq_bufid_wr_req) | cur_last_bid_wait_end;

assign bid_list_form_flag = (bfm_alloc_id_valid & bfm_alloc_id_ready & ((!bfm_ctg & cur_intercmd_total_bufcnt!=16'h0) | cur_intercmd_bfmid_cnt==8'hFF)) | cur_intercmd_last_bid_list_flag;



assign next_bid_list_cnt = (cur_bid_list_cnt==hww_bid_list_size) ? 16'h0 : cur_bid_list_cnt + 1'b1;


always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_bid_list_cnt <= 16'h0;
  else if(sq_bufid_wr_req & sq_bufid_wr_ack)
    cur_bid_list_cnt <= next_bid_list_cnt;
end

assign cur_bid_list_ofs = bid_list_form_flag & (sq_bufid_wr_req & sq_bufid_wr_ack) ? {2'b0, next_bid_list_cnt} << 2 : {2'b0, cur_bid_list_cnt} << 2;

assign cur_bid_list_addr = {1'b0, hww_bid_list_base_addr[63:0]} + {47'b0, cur_bid_list_ofs};
assign cur_bid_list_data = {6'h0, cur_intercmd_bfmid, cur_intercmd_bfmgrp, cur_intercmd_bfmid_cnt};

assign next_sq_bufid_wr_req   = bid_list_form_flag ? 1'b1 : 1'b0;
assign next_sq_bufid_wr_addr  = bid_list_form_flag ? cur_bid_list_addr[63:0] : 64'h0;
assign next_sq_bufid_wr_size  = 10'h4;
assign next_sq_bufid_wr_int_id = {4'b0, cur_bid_list_cnt[15:0]};



assign next_sq_bufid_wr_data  = next_sq_bufid_wr_addr[1:0] == 2'b0 ?
                                {224'h0, cur_bid_list_data} << {next_sq_bufid_wr_addr[4:2], 5'b0} :
                                256'h0;



always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    sq_bufid_wr_req   <= 1'b0;
    sq_bufid_wr_addr  <= 64'h0;
    sq_bufid_wr_size  <= 10'h0;
    sq_bufid_wr_int_id <= 20'h0;
    sq_bufid_wr_data  <= 256'h0;
  end
  else if ((sq_bufid_wr_req & sq_bufid_wr_ack) | (!sq_bufid_wr_req & bid_list_form_flag)) begin
    sq_bufid_wr_req   <= next_sq_bufid_wr_req;
    sq_bufid_wr_addr  <= next_sq_bufid_wr_addr;
    sq_bufid_wr_size  <= next_sq_bufid_wr_size;
    sq_bufid_wr_int_id <= next_sq_bufid_wr_int_id;
    sq_bufid_wr_data  <= next_sq_bufid_wr_data;
  end
end



assign next_hww_bid_idx_wptr = hww_bid_idx_wptr==4'hF ? 4'h0 : hww_bid_idx_wptr + 1'b1;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    hww_bid_idx_wptr <= 4'h0;
  else if(hww_bid_idx_buf_wen)
    hww_bid_idx_wptr <= next_hww_bid_idx_wptr;
end

assign hww_bid_idx_buf_aa = hww_bid_idx_wptr;
assign hww_bid_idx_buf_d  = {1'b0, dma_desc_buf_wptr, hww_bid_buf_wptr};

reg  [3:0]    last_dma_hww_buf_req_id;
wire [3:0]    next_last_dma_hww_buf_req_id;
wire          dma_hww_buf_req_en;
wire          dma_hww_stat_push_en;
reg  [3:0]    last_dma_hww_stat_cmd_id;
wire [3:0]    next_last_dma_hww_stat_cmd_id;

assign next_last_dma_hww_buf_req_id  = dma_hww_buf_req_id[3:0];
assign next_last_dma_hww_stat_cmd_id = dma_hww_stat_cmd_id[3:0];

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    last_dma_hww_buf_req_id  <= 4'hF;
  else if(dma_hww_buf_req & dma_hww_buf_ack)
    last_dma_hww_buf_req_id <= next_last_dma_hww_buf_req_id;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    last_dma_hww_stat_cmd_id  <= 4'hF;
  else if(dma_hww_stat_push)
    last_dma_hww_stat_cmd_id <= next_last_dma_hww_stat_cmd_id;
end

reg           dma_hww_buf_req_1st_period;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    dma_hww_buf_req_1st_period <= 1'b0;
  else if((dma_hww_buf_req & dma_hww_buf_ack) | !dma_hww_buf_req)
    dma_hww_buf_req_1st_period <= 1'b1;
  else
    dma_hww_buf_req_1st_period <= 1'b0;
end


assign dma_hww_buf_req_en   = dma_hww_buf_req   & (dma_hww_buf_req_id[3:0]  != last_dma_hww_buf_req_id);
assign dma_hww_stat_push_en = dma_hww_stat_push & (dma_hww_stat_cmd_id[3:0] != last_dma_hww_stat_cmd_id);

assign hww_bid_idx_buf_ren = (dma_hww_buf_req_en & dma_hww_buf_req_1st_period) | dma_hww_stat_push_en;
assign hww_bid_idx_buf_ab  = (hww_bid_idx_buf_ren & dma_hww_buf_req_en) ? dma_hww_buf_req_id[3:0] : dma_hww_stat_cmd_id[3:0];


always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    dma_hww_buf_ack <= 1'b0;
  else if(hww_bid_buf_ren)
    dma_hww_buf_ack <= 1'b1;
  else
    dma_hww_buf_ack <= 1'b0;
end


always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    dma_read_buf_idx_vld <= 1'b0;
  else if(hww_bid_idx_buf_ren & dma_hww_buf_req_en)
    dma_read_buf_idx_vld <= 1'b1;
  else
    dma_read_buf_idx_vld <= 1'b0;
end

reg           wait_bid_buf_ren;
wire          next_wait_bid_buf_ren;

assign next_wait_bid_buf_ren = (wait_bid_buf_ren & !hww_bid_buf_empty) ? 1'b0 : (dma_read_buf_idx_vld & hww_bid_buf_empty) ? 1'b1 : wait_bid_buf_ren;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    wait_bid_buf_ren <= 1'b0;
  else
    wait_bid_buf_ren <= next_wait_bid_buf_ren;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    dma_read_desc_idx_vld <= 1'b0;
  else if(hww_bid_idx_buf_ren & !dma_hww_buf_req_en & dma_hww_stat_push_en)
    dma_read_desc_idx_vld <= 1'b1;
  else
    dma_read_desc_idx_vld <= 1'b0;
end


always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    cur_dma_buf_idx     <= 5'h0;
  end
  else if(dma_read_buf_idx_vld) begin
    cur_dma_buf_idx     <= hww_bid_idx_buf_q[4:0];
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_dma_desc_idx <= 4'h0;
  else if(dma_read_desc_idx_vld)
    cur_dma_desc_idx <= hww_bid_idx_buf_q[8:5];
end

nvmc_mem_1tpram_wrapper #(
    .MAX_DEPTH  (16),
    .ADDR_WIDTH (4 ),
    .DATA_WIDTH (10)
) hww_bid_idx_buf (
    .slp            (slp_i              ),
    .sd             (sd_i               ),
    .clk            (clk                ),
    .ren            (hww_bid_idx_buf_ren),
    .wen            (hww_bid_idx_buf_wen),
    .dft_scan_en    (dft_scan_en_i      ),
    .dft_mbist_mode (dft_mbist_mode_i   ),
    .dft_scan_mode  (dft_scan_mode_i    ),
    .aa             (hww_bid_idx_buf_aa ),
    .ab             (hww_bid_idx_buf_ab ),
    .d              (hww_bid_idx_buf_d  ),
    .q              (hww_bid_idx_buf_q  ),
    .uhd2prf_rtsel  (uhd2prf_rtsel_i    ),
    .uhd2prf_wtsel  (uhd2prf_wtsel_i    ),
    .uhd2prf_mtsel  (uhd2prf_mtsel_i    )
);



assign hww_bid_buf_full  = hww_bid_buf_wptr == 5'h1F ? hww_bid_buf_rptr==5'h0 : ({1'b0, hww_bid_buf_wptr} + 1'b1 == {1'b0, hww_bid_buf_rptr});
assign hww_bid_buf_empty = hww_bid_buf_wptr == hww_bid_buf_rptr;

wire [5:0]    nxtadr_hww_bid_idx_buf_q;
wire [5:0]    nxtadr_hww_bid_buf_rptr;

assign nxtadr_hww_bid_idx_buf_q = (hww_bid_idx_buf_q[4:0] == 5'h1F) ? 6'h0 : {1'b0, hww_bid_idx_buf_q[4:0]} + 1'b1;
assign nxtadr_hww_bid_buf_rptr  = (hww_bid_buf_rptr == 5'h1F) ? 6'h0 : {1'b0, hww_bid_buf_rptr} + 1'b1;

assign next_hww_bid_buf_rptr = dma_read_buf_idx_vld ? nxtadr_hww_bid_idx_buf_q[4:0] : nxtadr_hww_bid_buf_rptr[4:0];

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    hww_bid_buf_rptr <= 5'h0;
  else if(hww_bid_buf_ren)
    hww_bid_buf_rptr <= next_hww_bid_buf_rptr;
end


assign next_hww_bid_buf_wptr = hww_bid_buf_wptr == 5'h1F ? 5'h0 : hww_bid_buf_wptr + 1'b1;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    hww_bid_buf_wptr <= 5'h0;
  else if(hww_bid_buf_wen)
    hww_bid_buf_wptr <= next_hww_bid_buf_wptr;
end

wire [7:0]    dma_hww_buf_cnt;

assign hww_bid_buf_wen = bid_list_form_flag;
assign hww_bid_buf_aa  = hww_bid_buf_wptr;
assign hww_bid_buf_d   = {cur_intercmd_bfmgrp, cur_intercmd_bfmid_cnt, cur_intercmd_bfmid};

assign hww_bid_buf_ren = (dma_read_buf_idx_vld | wait_bid_buf_ren | (dma_hww_buf_req & !dma_hww_buf_ack & !dma_hww_buf_req_en)) & !hww_bid_buf_empty;
assign hww_bid_buf_ab  = dma_read_buf_idx_vld ? hww_bid_idx_buf_q[4:0] : hww_bid_buf_rptr;
assign dma_hww_buf_bid = hww_bid_buf_q[15:0];
assign dma_hww_buf_grp = hww_bid_buf_q[25:24];
assign dma_hww_buf_num = hww_bid_buf_q[23:16];


nvmc_mem_1tpram_wrapper #(
    .MAX_DEPTH  (32),
    .ADDR_WIDTH (5 ),
    .DATA_WIDTH (26)
) hww_bid_buf (
    .slp            (slp_i           ),
    .sd             (sd_i            ),
    .clk            (clk             ),
    .ren            (hww_bid_buf_ren ),
    .wen            (hww_bid_buf_wen ),
    .dft_scan_en    (dft_scan_en_i   ),
    .dft_mbist_mode (dft_mbist_mode_i),
    .dft_scan_mode  (dft_scan_mode_i ),
    .aa             (hww_bid_buf_aa  ),
    .ab             (hww_bid_buf_ab  ),
    .d              (hww_bid_buf_d   ),
    .q              (hww_bid_buf_q   ),
    .uhd2prf_rtsel  (uhd2prf_rtsel_i ),
    .uhd2prf_wtsel  (uhd2prf_wtsel_i ),
    .uhd2prf_mtsel  (uhd2prf_mtsel_i )
);











wire [23:0]   tmp_phy_sqid;
wire [15:0]   cur_host_sqid;


wire [79:0]   cur_lba_tag;
wire [6:0]    cur_lbt_size;
wire [7:0]    cur_reft_size;
wire [79:0]   cur_ref_tag;
wire [63:0]   cur_slba;
wire [79:0]   cur_slba_rtc;




assign cur_host_sqid = phy_sq_hostid_vec[tmp_phy_sqid[7:0]];

assign cur_lba_tag = {cur_bfm_cmd[79:32], cur_bfm_cmd[479:448]};
assign cur_lbt_size  = (desc_e2e_prot_fmt==2'b00 | desc_e2e_prot_fmt==2'b11) ? 7'd32 :
                       (desc_e2e_prot_fmt==2'b01) ? 7'd80 : 7'd48;
assign cur_reft_size = {1'b0, cur_lbt_size} - {1'b0, desc_sts};




assign cur_ref_tag   = cur_lba_tag & ((80'h1 << cur_reft_size[6:0]) - 1'b1);
assign cur_slba      = cur_bfm_cmd[383:320];
assign cur_slba_rtc  = {16'h0, cur_slba & ((64'h1 << cur_reft_size[6:0]) - 1'b1)};


assign desc_vld             = 1'b1;
assign desc_nxt_idx_true    = 1'b1;
assign desc_eoc             = 1'b0;
assign desc_gen_succ_cmpl   = hww_rply_cq;
assign desc_mode            = 2'b00;
assign desc_from_cmb        = cur_bfm_cmd[569];
assign desc_port_id         = cur_bfm_cmd[568];
assign desc_lbas_log2       = cur_bfm_cmd[575:573];
assign desc_trans_size_ctrl = 1'b0;
assign desc_h_dptr_true     = 1'b1;
assign desc_sgl_true        = cur_bfm_cmd[15] ^ cur_bfm_cmd[14];
assign desc_md_true         = cur_bfm_cmd[576];
assign desc_md_size         = cur_bfm_cmd[579:577];
assign desc_mptr_true       = cur_bfm_cmd[580];
assign desc_mptr_sgl_true   = cur_bfm_cmd[15:14]==2'b10;
assign desc_pi_en           = desc_e2e_prot_type != 2'b0;
assign desc_copyw_pi_en     = 1'b0;
assign desc_ctrl_id         = cur_bfm_cmd[558:552];
assign desc_done            = 1'b0;
assign desc_next_descr_idx  = 11'h0;
assign desc_nvme_cid        = cur_bfm_cmd[31:16];
assign desc_logi_sqid       = cur_host_sqid;
assign tmp_phy_sqid         = cur_bfm_cmd[535:512] - 24'd128;
assign desc_phy_sqid        = tmp_phy_sqid[7:0];
assign desc_phy_cqid        = cur_bfm_cmd[543:536];
assign desc_h_dptr_0        = cur_bfm_cmd[223:192];
assign desc_h_dptr_1        = cur_bfm_cmd[255:224];
assign desc_h_dptr_2        = cur_bfm_cmd[287:256];
assign desc_h_dptr_3        = cur_bfm_cmd[319:288];
assign desc_m_buf_id        = 16'h0;
assign desc_m_sect_num      = 16'h0;
assign desc_m_sect_ofst     = 4'h0;
assign desc_m_buf_grp       = 2'b0;
assign desc_m_cryp_aes      = cur_bfm_cmd[600] & cur_bfm_cmd[599];
assign desc_m_cryp_sm4      = cur_bfm_cmd[600] & cur_bfm_cmd[598];
assign desc_m_cryp_key      = cur_bfm_cmd[597:590];
assign desc_hww_idx         = {4'b0, hww_bid_idx_wptr};
assign desc_e2e_prot_type   = cur_bfm_cmd[582:581];
assign desc_e2e_prot_fmt    = cur_bfm_cmd[584:583];
assign desc_e2e_prot_loc    = cur_bfm_cmd[585];
assign desc_mis_slba_ilbrt  = (|desc_e2e_prot_type != 1'b0) & (cur_slba_rtc != cur_ref_tag);
assign desc_m_cryp_mode     = cur_bfm_cmd[589:588];
assign desc_m_cryp_type     = cur_bfm_cmd[587:586];
assign desc_m_dptr_type     = 2'b11;
assign desc_slba_0          = cur_bfm_cmd[351:320];
assign desc_slba_1          = cur_bfm_cmd[383:352];
assign desc_trans_size      = {10'b0, cur_bfm_cmd[399:384]};
assign desc_prinfo          = cur_bfm_cmd[413:410];
assign desc_copyw_pract     = 1'b0;
assign desc_sts             = cur_bfm_cmd[592:586];
assign desc_stc             = cur_bfm_cmd[408];
assign desc_copy_elbat      = 16'h0;
assign desc_h_mptr_0        = cur_bfm_cmd[159:128];
assign desc_h_mptr_1        = cur_bfm_cmd[191:160];
assign desc_lbstm_0         = cur_bfm_cmd[624:593];
assign desc_lbstm_1         = cur_bfm_cmd[656:625];
assign desc_lbt_0           = cur_bfm_cmd[479:448];
assign desc_lbt_1           = cur_bfm_cmd[95:64];
assign desc_copy_elbt_0     = 32'h0;
assign desc_copy_elbt_1     = 32'h0;
assign desc_lbt_2           = cur_bfm_cmd[111:96];
assign desc_copy_elbt_2     = 16'h0;
assign desc_lbat            = cur_bfm_cmd[495:480];
assign desc_lbatm           = cur_bfm_cmd[511:496];


assign desc_dw0  = {1'b0, desc_ctrl_id,
                    desc_copyw_pi_en, desc_pi_en, desc_mptr_sgl_true, desc_mptr_true, 1'b0, desc_md_size,
                    desc_md_true, desc_sgl_true, desc_h_dptr_true, desc_trans_size_ctrl, desc_lbas_log2, desc_port_id,
                    1'b0, desc_from_cmb, desc_mode, desc_gen_succ_cmpl, desc_eoc, desc_nxt_idx_true, desc_vld};
assign desc_dw1 = {23'h0, !desc_gen_succ_cmpl, 7'h0, desc_done};
assign desc_dw2 = {desc_nvme_cid, desc_e2e_prot_fmt, desc_e2e_prot_type, desc_e2e_prot_loc, desc_next_descr_idx};
assign desc_dw3 = {desc_phy_cqid, desc_phy_sqid, desc_logi_sqid};
assign desc_dw4 = desc_h_dptr_0;
assign desc_dw5 = desc_h_dptr_1;
assign desc_dw6 = desc_h_dptr_2;
assign desc_dw7 = desc_h_dptr_3;
assign desc_dw8 = {desc_m_sect_num, desc_m_buf_id};
assign desc_dw9  = {desc_m_dptr_type, desc_m_cryp_type, desc_m_cryp_mode, 2'b0, desc_hww_idx,
                    desc_m_cryp_key, desc_m_cryp_sm4, desc_m_cryp_aes, desc_m_buf_grp, desc_m_sect_ofst};
assign desc_dw10 = desc_slba_0;
assign desc_dw11 = desc_slba_1;
assign desc_dw12 = {6'b0, desc_trans_size};
assign desc_dw13 = {desc_copy_elbat, desc_stc, desc_sts, desc_copyw_pract, desc_mis_slba_ilbrt, 2'h0, desc_prinfo};
assign desc_dw14 = desc_h_mptr_0;
assign desc_dw15 = desc_h_mptr_1;
assign desc_dw16 = desc_lbstm_0;
assign desc_dw17 = desc_lbstm_1;
assign desc_dw18 = desc_lbt_0;
assign desc_dw19 = desc_lbt_1;
assign desc_dw20 = desc_copy_elbt_0;
assign desc_dw21 = desc_copy_elbt_1;
assign desc_dw22 = {desc_copy_elbt_2, desc_lbt_2};
assign desc_dw23 = {desc_lbatm, desc_lbat};


assign cur_dma_desc = {desc_dw23, desc_dw22, desc_dw21, desc_dw20,
                       desc_dw19, desc_dw18, desc_dw17, desc_dw16, desc_dw15, desc_dw14, desc_dw13, desc_dw12, desc_dw11, desc_dw10,
                       desc_dw9, desc_dw8, desc_dw7, desc_dw6, desc_dw5, desc_dw4, desc_dw3, desc_dw2, desc_dw1, desc_dw0};





assign next_dma_desc_buf_wptr = (dma_desc_buf_wptr == 4'hF) ? 4'h0 : dma_desc_buf_wptr + 1'b1;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    dma_desc_buf_wptr <= 4'h0;
  else if (hww_dma_desc_buf_wen)
    dma_desc_buf_wptr <= next_dma_desc_buf_wptr;
end

assign next_dma_desc_buf_rptr = (dma_desc_buf_rptr == 4'hF) ? 4'h0 : dma_desc_buf_rptr + 1'b1;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    dma_desc_buf_rptr <= 4'h0;
  else if (hww_dma_desc_buf_ren)
    dma_desc_buf_rptr <= next_dma_desc_buf_rptr;
end




assign dma_hww_descr_empty = dma_desc_buf_empty;

assign hww_dma_desc_buf_aa = dma_desc_buf_wptr;
assign hww_dma_desc_buf_d  = cur_dma_desc;

assign hww_dma_desc_buf_ren = dma_hww_descr_pop;
assign hww_dma_desc_buf_ab  = dma_desc_buf_rptr;



assign dma_hww_descr_pop_data = hww_dma_desc_buf_q;


nvmc_flop_based_queue_flush #(768, 16, 4) hww_dma_desc_buf (
    .clk      (clk                 ),
    .rst_n    (rst_n               ),
    .push     (hww_dma_desc_buf_wen),
    .pop      (hww_dma_desc_buf_ren),
    .empty    (dma_desc_buf_empty  ),
    .flush    (1'b0                ),
    .full     (dma_desc_buf_full   ),
    .data_in  (hww_dma_desc_buf_d  ),
    .data_out (hww_dma_desc_buf_q  )
);










assign hww_dma_buf_full  = dma_desc_buf_wptr == 4'hF ? hww_dma_buf_rptr == 4'h0 : ({1'b0, dma_desc_buf_wptr} + 1'b1 == {1'b0, hww_dma_buf_rptr});
assign hww_dma_buf_empty = dma_desc_buf_wptr == hww_dma_buf_rptr;

assign next_hww_dma_buf_rptr = hww_dma_buf_rptr == 4'hF ? 4'h0 : hww_dma_buf_rptr + 1'b1;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    hww_dma_buf_rptr <= 4'h0;
  else if(hww_dma_buf_ren)
    hww_dma_buf_rptr <= next_hww_dma_buf_rptr;
end

assign hww_dma_buf_aa = hww_dma_desc_buf_aa;
assign hww_dma_buf_d  = {hww_inter_buf_data_out[688:657], cur_bid_list_cnt, hww_inter_buf_data_out[572:0]};

assign hww_dma_buf_ab = hww_dma_buf_rptr;


nvmc_mem_1tpram_wrapper #(
    .MAX_DEPTH  (16 ),
    .ADDR_WIDTH (4  ),
    .DATA_WIDTH (621)
) hww_dma_buf (
    .slp            (slp_i           ),
    .sd             (sd_i            ),
    .clk            (clk             ),
    .ren            (hww_dma_buf_ren ),
    .wen            (hww_dma_buf_wen ),
    .dft_scan_en    (dft_scan_en_i   ),
    .dft_mbist_mode (dft_mbist_mode_i),
    .dft_scan_mode  (dft_scan_mode_i ),
    .aa             (hww_dma_buf_aa  ),
    .ab             (hww_dma_buf_ab  ),
    .d              (hww_dma_buf_d   ),
    .q              (hww_dma_buf_q   ),
    .uhd2prf_rtsel  (uhd2prf_rtsel_i ),
    .uhd2prf_wtsel  (uhd2prf_wtsel_i ),
    .uhd2prf_mtsel  (uhd2prf_mtsel_i )
);






always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_dma_status <= 32'h0;
  else if(dma_hww_stat_push & !dma_hww_stat_full)
    cur_dma_status <= next_dma_status;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    current_dmasts_state <= 2'b0;
    dma_hww_stat_full    <= 1'b0;
    fwrq_cmd_val         <= 1'b0;
    hwrq_cmd_val         <= 1'b0;
  end
  else begin
    current_dmasts_state <= next_dmasts_state;
    dma_hww_stat_full    <= next_dma_hww_stat_full;
    fwrq_cmd_val         <= next_fwrq_cmd_val;
    hwrq_cmd_val         <= next_hwrq_cmd_val;
  end
end


always @(*) begin
  next_dma_hww_stat_full = dma_hww_stat_full;
  hww_dma_buf_ren        = 1'b0;
  next_dma_status        = cur_dma_status;
  next_hwrq_cmd_val      = 1'b0;
  next_fwrq_cmd_val      = 1'b0;


  case(current_dmasts_state)
  `SQ_DMASTS_IDLE   : begin
                        if(dma_hww_stat_push & !dma_hww_stat_full) begin
                          next_dma_hww_stat_full = 1'b1;
                          next_dma_status        = dma_hww_stat_push_data;
                          hww_dma_buf_ren        = 1'b1;
                          next_dmasts_state      = `SQ_DMASTS_COMB;
                        end
                        else
                          next_dmasts_state      = `SQ_DMASTS_IDLE;
                      end
  `SQ_DMASTS_COMB   : begin
                        if(cur_dma_status[6] | (|cur_dma_status[31:8])) begin
                          next_fwrq_cmd_val = 1'b1;
                          next_dmasts_state = `SQ_DMASTS_FWRQ;
                        end
                        else begin
                          next_hwrq_cmd_val = 1'b1;
                          next_dmasts_state = `SQ_DMASTS_HWRQ;
                        end
                      end
  `SQ_DMASTS_HWRQ   : begin
                        if(hwrq_cmd_val & hwrq_cmd_ack) begin
                          next_dmasts_state = `SQ_DMASTS_IDLE;
                          next_dma_hww_stat_full = 1'b0;
                        end
                        else begin
                          next_hwrq_cmd_val = 1'b1;
                          next_dmasts_state = `SQ_DMASTS_HWRQ;
                        end
                      end
  `SQ_DMASTS_FWRQ   : begin
                        if(fwrq_cmd_val & fwrq_cmd_ack) begin
                          next_dmasts_state = `SQ_DMASTS_IDLE;
                          next_dma_hww_stat_full = 1'b0;
                        end
                        else begin
                          next_fwrq_cmd_val = 1'b1;
                          next_dmasts_state = `SQ_DMASTS_FWRQ;
                        end
                      end
  default           : next_dmasts_state = `SQ_DMASTS_IDLE;
  endcase
end

assign phy_sq_id = {1'b0, hww_dma_buf_q[535:512]} - 25'd128;

assign prepare_hwrq_cmd[31:0]    = {hww_dma_buf_q[31:16], 5'b0, hww_dma_buf_q[568], hww_dma_buf_q[569], hww_dma_buf_q[8], hww_dma_buf_q[7:0]};
assign prepare_hwrq_cmd[63:32]   = {8'h0, hww_dma_buf_q[567:552], hww_dma_buf_q[39:32]};
assign prepare_hwrq_cmd[95:64]   = hww_dma_buf_q[351:320];
assign prepare_hwrq_cmd[127:96]  = {hww_dma_buf_q[588:573], 8'b0, hww_dma_buf_q[359:352]};
assign prepare_hwrq_cmd[159:128] = hww_dma_buf_q[415:384];
assign prepare_hwrq_cmd[191:160] = hww_dma_buf_q[447:416];
assign prepare_hwrq_cmd[223:192] = {phy_sq_id[15:0], hww_dma_buf_q[551:536]};
assign prepare_hwrq_cmd[255:224] = {16'h0, 16'h0};

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    hwrq_cmd <= 256'h0;
  else if(next_hwrq_cmd_val)
    hwrq_cmd <= prepare_hwrq_cmd;
end

wire [16:0]   prepare_cq_id;
assign prepare_cq_id = {1'b0, hww_dma_buf_q[551:536]} + 16'd128;

assign prepare_fwrq_cmd[31:0]    = hww_dma_buf_q[31:0];
assign prepare_fwrq_cmd[511:32]  = hww_dma_buf_q[511:32];
assign prepare_fwrq_cmd[543:512] = {hww_dma_buf_q[527:512], prepare_cq_id[15:0]};
assign prepare_fwrq_cmd[575:544] = {cur_dma_status[15:0], hww_dma_buf_q[588:573]};
assign prepare_fwrq_cmd[607:576] = hww_dma_buf_q[620:589];
assign prepare_fwrq_cmd[639:608] = {hww_dma_buf_q[559:552], hww_dma_buf_q[569], 1'b0, 1'b0, 1'b0, 1'b0, hww_dma_buf_q[568], cur_dma_status[31:16], 1'b1, 1'b0};

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    fwrq_cmd <= 640'h0;
  else if(next_fwrq_cmd_val)
    fwrq_cmd <= prepare_fwrq_cmd;
end




endmodule
