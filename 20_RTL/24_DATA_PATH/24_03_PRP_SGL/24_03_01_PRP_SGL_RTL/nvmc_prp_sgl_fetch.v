module nvmc_prp_sgl_fetch(
    input              clk,
    input              rst_n,

    input      [3:0]   ctrl_mps,
    input      [63:0]  ctrl_cmb_start_addr,
    input      [63:0]  ctrl_cmb_end_addr,
    input      [6:0]   ctrl_cmb_inf,
    input      [63:0]  ctrl_pmr_start_addr,
    input      [63:0]  ctrl_pmr_end_addr,
    input      [2:0]   ctrl_pmr_inf,
    input      [31:0]  ctrl_nvme_sgls,

    input              port_id,
    input      [6:0]   ctrl_id,
    input      [1:0]   mode,
    input              cmd_write,
    input              cmd_lct,
    input      [127:0] dptr,
    input      [31:0]  dptr_total_size,
    input              mptr_enable,
    input      [63:0]  mptr,
    input      [31:0]  mptr_total_size,
    input              cfg_valid,
    output reg         cfg_ack,
    output             fetch_done_out,

    input              fetch_stop,

    output     [63:0]  address,
    output     [31:0]  size,
    output     [1:0]   address_type,
    output             last,
    output             space_valid,
    input              space_ready,

    output     [63:0]  meta_address,
    output     [31:0]  meta_size,
    output     [1:0]   meta_address_type,
    output             meta_last,
    output             meta_space_valid,
    input              meta_space_ready,

    output reg         error_occur,
    output     [28:0]  error_inf,
    input              error_ack,

    output reg         amst_rd_req,
    output reg [63:0]  amst_rd_addr,
    output reg [12:0]  amst_rd_size,
    output reg [19:0]  amst_rd_int_id,
    output reg [9:0]   amst_rd_aruser,
    input              amst_rd_ack,

    input      [9:0]   amst_rd_ruser,
    input      [511:0] amst_rd_data,
    input              amst_rd_dval,
    input      [1:0]   amst_rd_resp,
    input      [19:0]  amst_rd_ret_id,
    input              amst_rd_eop,

    output             dptr_sram_wr_en,
    output     [6:0]   dptr_sram_wr_addr,
    output     [63:0]  dptr_sram_wr_be,
    output     [511:0] dptr_sram_wr_data,
    output             dptr_sram_rd_en,
    output     [6:0]   dptr_sram_rd_addr,
    input      [511:0] dptr_sram_rd_data,
    output             mptr_sram_wr_en,
    output     [6:0]   mptr_sram_wr_addr,
    output     [63:0]  mptr_sram_wr_be,
    output     [511:0] mptr_sram_wr_data,
    output             mptr_sram_rd_en,
    output     [6:0]   mptr_sram_rd_addr,
    input      [511:0] mptr_sram_rd_data
);

    localparam [3:0] DESC_DATA            = 4'h0;
    localparam [3:0] DESC_SEG             = 4'h2;
    localparam [3:0] DESC_LAST_SEG        = 4'h3;

    localparam DPTR_RD_IDLE         = 4'h0;
    localparam PRP_START            = 4'h1;
    localparam PRP_READ             = 4'h2;
    localparam PRP_WAIT             = 4'h3;
    localparam SGL_START            = 4'h4;
    localparam SGL_READ             = 4'h5;
    localparam SGL_WAIT             = 4'h6;
    localparam SGL_ANALY            = 4'h7;
    localparam DPTR_RD_CMB_JUDGE    = 4'h8;
    localparam DPTR_RD_ERR          = 4'h9;
    localparam DPTR_RD_DONE         = 4'ha;

    localparam DPTR_TRANS_IDLE      = 4'h0;
    localparam PRP1_TRANS           = 4'h1;
    localparam PRP2_TRANS           = 4'h2;
    localparam PRP_LIST_TRANS       = 4'h3;
    localparam DPTR_DATA_DESC_TRANS = 4'h4;
    localparam SGL_TRANS            = 4'h5;
    localparam DPTR_TRANS_ERR       = 4'h6;

    wire         fetch_stop_latch_nxt;
    reg          fetch_stop_latch;

    reg  [3:0]   dptr_rd_state;
    reg  [3:0]   dptr_rd_state_nxt;
    reg  [3:0]   dptr_trans_state;
    reg  [3:0]   dptr_trans_state_nxt;

    wire         cfg_ack_nxt;
    wire [63:0]  meta_address_nxt;
    wire [31:0]  meta_size_nxt;
    wire         meta_last_nxt;
    wire         meta_space_valid_nxt;
    wire         error_occur_nxt;
    wire         amst_rd_req_nxt;
    wire [63:0]  amst_rd_addr_nxt;
    wire [12:0]  amst_rd_size_nxt;
    wire [19:0]  amst_rd_int_id_nxt;
    wire [9:0]   amst_rd_aruser_nxt;

    wire         flush_nxt;
    reg          flush;
    wire         sgl_analy_done_nxt;
    reg          sgl_analy_done;
    wire         data_size_done_nxt;
    reg          data_size_done;
    wire         data_to_dma_done_nxt;
    reg          data_to_dma_done;
    wire         fetch_done_nxt;
    reg          fetch_done;

    wire         cmb_en;
    wire         cmb_cbai;
    wire         cmb_cre;
    wire         cmb_cmse;
    wire         cmb_cmb_lists;
    wire         cmb_cmb_cdpmls;
    wire         cmb_cdpcils;
    wire         cmb_cdmmms;
    wire         cmb_wds;
    wire         cmb_rds;
    wire         addr_is_cmb;

    wire         pmr_en;
    wire         pmr_enable;
    wire         pmr_cmse;
    wire         pmr_nrdy;
    wire         pmr_cbai;
    wire         pmr_wds;
    wire         pmr_rds;

    wire [1:0]   sgls;
    wire         lldts;
    wire         sgl_dword_align;
    wire         mba;
    wire         mptr_dword_align;


    reg          port_id_latch;
    wire         port_id_latch_nxt;
    reg  [6:0]   ctrl_id_latch;
    wire [6:0]   ctrl_id_latch_nxt;
    wire         cmd_write_latch_nxt;
    reg          cmd_write_latch;
    reg  [1:0]   mode_latch;
    wire [1:0]   mode_latch_nxt;
    reg          cmd_lct_latch;
    wire         cmd_lct_latch_nxt;
    reg  [127:0] dptr_latch;
    wire [127:0] dptr_latch_nxt;
    wire [63:0]  prp1;
    wire [63:0]  prp2;
    reg  [31:0]  dptr_total_size_latch;
    wire [31:0]  dptr_total_size_latch_nxt;
    reg          mptr_enable_latch;
    wire         mptr_enable_latch_nxt;
    reg  [63:0]  mptr_latch;
    wire [63:0]  mptr_latch_nxt;
    reg  [31:0]  mptr_total_size_latch;
    wire [31:0]  mptr_total_size_latch_nxt;

    wire [3:0]   ctrl_mps_latch_nxt;
    wire [63:0]  ctrl_cmb_start_addr_latch_nxt;
    wire [63:0]  ctrl_cmb_end_addr_latch_nxt;
    wire [6:0]   ctrl_cmb_inf_latch_nxt;
    wire [63:0]  ctrl_pmr_start_addr_latch_nxt;
    wire [63:0]  ctrl_pmr_end_addr_latch_nxt;
    wire [2:0]   ctrl_pmr_inf_latch_nxt;
    wire [31:0]  ctrl_nvme_sgls_latch_nxt;
    reg  [3:0]   ctrl_mps_latch;
    reg  [63:0]  ctrl_cmb_start_addr_latch;
    reg  [63:0]  ctrl_cmb_end_addr_latch;
    reg  [6:0]   ctrl_cmb_inf_latch;
    reg  [63:0]  ctrl_pmr_start_addr_latch;
    reg  [63:0]  ctrl_pmr_end_addr_latch;
    reg  [2:0]   ctrl_pmr_inf_latch;
    reg  [31:0]  ctrl_nvme_sgls_latch;
    reg  [27:0]  ctrl_mps_size;



    reg  [28:0]  prp1_remain_space;
    reg  [27:0]  prp1_remain_space_mps;
    reg  [27:0]  prp1_remain_space_prp;
    wire [31:0]  prp1_trans_size;
    reg  [9:0]   num_entry_in_4k;
    wire         prp2_is_ptr;
    wire         prp2_is_rsv;
    wire         prp2_is_entry;

    reg  [511:0] prp_check_offset_bit;
    reg  [511:0] prp_check_offset_last_bit;
    reg  [511:0] qword_strobe;

    wire [15:0]  num_4k_in_mp_nxt;
    reg  [15:0]  num_4k_in_mp;
    reg  [15:0]  prp2_4k_in_mp;
    reg          ptr_in_mps_nxt;
    reg          ptr_in_mps;
    wire [25:0]  prp_last_cnt_nxt;
    wire [25:0]  prp_last_cnt_ad1;
    reg  [24:0]  prp_last_cnt;
    reg  [16:0]  num_4k_count_nxt;
    reg  [15:0]  num_4k_count;
    wire [20:0]  num_fetch_req_prp_nxt;
    reg  [19:0]  num_fetch_req_prp;

    reg          prp_sgl_get_from_sram;
    wire         prp_sgl_get_from_sram_valid_nxt;
    reg          prp_sgl_get_from_sram_valid;

    wire [20:0]  prp_to_addr_cnt_nxt;
    reg  [19:0]  prp_to_addr_cnt;
    wire [20:0]  num_sram_prp;
    wire [20:0]  num_remain_prp;
    wire         last_prp;

    wire         dptr_is_data_desc;
    wire         dptr_is_seg_desc;
    wire         dptr_is_last_desc;
    wire         dptr_sgl_type_err;
    wire [33:0]  num_valid_qword_dptr_sram;
    wire [32:0]  sgl_to_addr_cnt_nxt;
    reg  [31:0]  sgl_to_addr_cnt;
    wire [3:0]   sgl_type;
    wire         sgl_type_is_seg_or_last;
    wire         sgl_type_is_seg;
    wire         sgl_type_is_last;
    wire         sgl_type_is_data_desc;
    wire [3:0]   sgl_subtype;
    wire [31:0]  sgl_seg_size;
    wire [32:0]  sgl_seg_size_minus_qword;
    wire [63:0]  sgl_addr;
    wire         sgl_seg_size_init_nxt;
    reg          sgl_seg_size_init;
    wire [32:0]  qword_cnt_nxt;
    reg  [31:0]  qword_cnt;
    reg  [127:0] last_seg_or_seg_desc_find;
    wire [127:0] last_seg_or_seg_desc_nxt;
    reg  [127:0] last_seg_or_seg_desc;
    wire         last_seg_or_seg_desc_valid_nxt;
    reg          last_seg_or_seg_desc_valid;
    wire         last_desc_in_seg;
    wire [32:0]  size_in_seg_cnt_nxt;
    reg  [31:0]  size_in_seg_cnt;
    wire [32:0]  size_in_seg_remain;
    wire [37:0]  size_in_sram_remain;
    wire [12:0]  size_in_4k_remain;


    wire [27:0]  num_desc_current_seg_nxt;
    reg  [27:0]  num_desc_current_seg;
    wire         last_seg_desc_received_nxt;
    reg          last_seg_desc_received;
    wire [28:0]  desc_cnt_in_seg_nxt;
    reg  [27:0]  desc_cnt_in_seg;
    wire [32:0]  size_transed_nxt;
    reg  [31:0]  size_transed;


    wire         error_check_en_nxt;
    reg          error_check_en;
    wire         err_prp1_offset;
    reg          err_prp2_offset;
    wire         err_prp_offset_nxt;
    reg          err_prp_offset;
    wire         err_sgl_desc_type_nxt;
    reg          err_sgl_desc_type;
    wire         err_sgl_seg_desc_addr_nxt;
    reg          err_sgl_seg_desc_addr;
    wire         err_sgl_seg_desc_length_nxt;
    reg          err_sgl_seg_desc_length;
    wire         err_sgl_length_overlap_nxt;
    reg          err_sgl_length_overlap;
    wire         err_sgl_granul_nxt;
    reg          err_sgl_granul;
    wire         err_sgl_last_seg_desc_nxt;
    reg          err_sgl_last_seg_desc;
    wire         err_sgl_seg_desc_location_nxt;
    reg          err_sgl_seg_desc_location;
    wire         err_sgl_data_length_insuff_nxt;
    reg          err_sgl_data_length_insuff;
    wire         err_sgl_data_length_overflow_nxt;
    reg          err_sgl_data_length_overflow;
    wire         err_axi_resp_nxt;
    reg          err_axi_resp;
    wire         err_cmb_cdpcils_nxt;
    reg          err_cmb_cdpcils;
    wire         err_cmb_cdpmls_nxt;
    reg          err_cmb_cdpmls;
    wire         err_cmb_lists_nxt;
    reg          err_cmb_lists;
    wire         err_cmb_cdmmms_nxt;
    reg          err_cmb_cdmmms;
    wire         err_cmb_wds_nxt;
    reg          err_cmb_wds;
    wire         err_cmb_rds_nxt;
    reg          err_cmb_rds;
    wire         err_pmr_wds_nxt;
    reg          err_pmr_wds;
    wire         err_pmr_rds_nxt;
    reg          err_pmr_rds;

    wire         err_cmb;
    wire [1:0]   prp1_in_cmb;
    wire [1:0]   prp2_in_cmb;
    wire [1:0]   dptr_in_cmb;
    wire [1:0]   mptr_in_cmb;
    wire [1:0]   ptr_in_cmb;
    wire [1:0]   prp1_in_cmb_latch_nxt;
    wire [1:0]   prp2_in_cmb_latch_nxt;
    wire [1:0]   dptr_in_cmb_latch_nxt;
    wire [1:0]   mptr_in_cmb_latch_nxt;
    reg  [1:0]   prp1_in_cmb_latch;
    reg  [1:0]   prp2_in_cmb_latch;
    reg  [1:0]   dptr_in_cmb_latch;
    reg  [1:0]   mptr_in_cmb_latch;
    reg  [63:0]  cmb_judge_sel_addr;
    reg  [31:0]  cmb_judge_sel_size;
    wire [1:0]   cmb_judge_result;
    wire         err_pmr;
    wire [1:0]   prp1_in_pmr;
    wire [1:0]   prp2_in_pmr;
    wire [1:0]   dptr_in_pmr;
    wire [1:0]   mptr_in_pmr;
    wire [1:0]   prp1_in_pmr_latch_nxt;
    wire [1:0]   prp2_in_pmr_latch_nxt;
    wire [1:0]   dptr_in_pmr_latch_nxt;
    wire [1:0]   mptr_in_pmr_latch_nxt;
    reg  [1:0]   prp1_in_pmr_latch;
    reg  [1:0]   prp2_in_pmr_latch;
    reg  [1:0]   dptr_in_pmr_latch;
    reg  [1:0]   mptr_in_pmr_latch;
    reg  [63:0]  pmr_judge_sel_addr;
    reg  [31:0]  pmr_judge_sel_size;
    wire [1:0]   pmr_judge_result;
    wire [63:0]  ptr_addr;
    wire [31:0]  ptr_size;
    wire [1:0]   ptr_in_cmb_latch_nxt;
    wire         ptr_in_cmb_latch_start_nxt;
    wire         ptr_cmb_inf_check_d_nxt;
    wire         data_cmb_inf_check_nxt;
    wire [1:0]   data_in_cmb;
    wire [1:0]   data_in_cmb_latch_nxt;
    wire         data_in_cmb_latch_flag_nxt;
    reg  [1:0]   ptr_in_cmb_latch;
    reg          ptr_in_cmb_latch_start;
    wire         ptr_cmb_inf_check;
    reg          ptr_cmb_inf_check_d;
    wire         sgl_trans_type_is_seg_or_last;
    wire         sgl_trans_type_is_seg;
    wire         sgl_trans_type_is_last;
    wire         sgl_trans_type_is_data_desc;
    wire         cmb_info_check;
    reg          data_cmb_inf_check;
    reg  [1:0]   data_in_cmb_latch;
    reg          data_in_cmb_latch_flag;

    wire         data_pmr_inf_check_nxt;
    wire [1:0]   data_in_pmr;
    reg          data_pmr_inf_check;

    wire         dptr_rd_req_nxt;
    wire         dptr_rd_wait_resp_nxt;
    reg  [64:0]  dptr_rd_addr_nxt;
    wire [63:0]  dptr_rd_addr_latch_nxt;
    reg  [12:0]  dptr_rd_size_nxt;
    wire [12:0]  dptr_rd_size_latch_nxt;
    wire [64:0]  dptr_rd_end_addr;
    wire [19:0]  dptr_rd_int_id_nxt;
    reg  [32:0]  dptr_bytes_cnt_nxt;
    wire [32:0]  dptr_bytes_remain;
    wire [9:0]   num_data_prp_in_block;
    wire [55:0]  size_prp_block_with_ptr;
    wire [55:0]  size_prp_block;
    reg  [20:0]  num_prp_remain;
    reg  [19:0]  dptr_bytes_remain_sel;
    reg          dptr_bytes_remain_sel_add1;
    reg          dptr_rd_req;
    wire         dptr_rd_ack;
    reg          dptr_rd_wait_resp;
    reg  [63:0]  dptr_rd_addr;
    reg  [63:0]  dptr_rd_addr_latch;
    reg  [12:0]  dptr_rd_size;
    reg  [12:0]  dptr_rd_size_latch;
    reg  [19:0]  dptr_rd_int_id;
    reg  [31:0]  dptr_bytes_cnt;
    wire         dptr_rd_dval;


    reg  [6:0]   dptr_sram_wptr;
    wire         dptr_sram_wr_en_d_nxt;
    reg          dptr_sram_wr_en_d;
    wire         dptr_sram_wr_en_pedge;
    wire         dptr_alg_eop_out;
    wire         dptr_sram_wptr_inc;
    wire [3:0]   dptr_alg_num_qw;
    wire [3:0]   dptr_alg_num_qw_latch_nxt;
    reg  [3:0]   dptr_alg_num_qw_latch;
    wire         dptr_alg_req;
    wire         dptr_alg_eop;

    wire [7:0]   dptr_sram_wptr_nxt;
    reg  [6:0]   dptr_sram_rptr;
    wire [6:0]   dptr_sram_rd_addr_latch_nxt;
    reg  [6:0]   dptr_sram_rd_addr_latch;
    reg  [7:0]   dptr_sram_rptr_nxt;
    wire         dptr_sram_rd_flag_nxt;
    reg          dptr_sram_rd_flag;
    wire         dptr_sram_valid_nxt;
    reg          dptr_sram_valid;
    reg  [63:0]  dptr_sram_valid_addr;
    reg  [31:0]  dptr_sram_valid_size;
    wire         dptr_sram_ready;


    wire         clk_dptr_fifo;
    wire         rst_n_dptr_fifo;
    wire         push_dptr_fifo;
    wire         pop_dptr_fifo;
    wire         flush_dptr_fifo;
    wire [98:0]  data_in_dptr_fifo;
    wire [98:0]  data_out_dptr_fifo;
    wire         empty_dptr_fifo;
    wire         full_dptr_fifo;
    wire         dptr_fifo_ready;
    reg  [63:0]  sgl_trans_addr;
    reg  [31:0]  sgl_trans_size;
    reg  [3:0]   sgl_trans_type;
    reg  [3:0]   sgl_trans_subtype;
    reg  [63:0]  address_to_dptr_fifo;
    reg  [63:0]  address_to_dptr_fifo_nxt;
    reg  [31:0]  size_to_dptr_fifo_nxt;
    reg  [31:0]  size_to_dptr_fifo;
    wire         last_block_to_dptr_fifo_nxt;
    reg          last_block_to_dptr_fifo;
    reg          dptr_fifo_wen_nxt;
    reg          dptr_fifo_wen;

    reg  [3:0]   data_block_split_flag;
    reg  [3:0]   data_block_split_flag_nxt;
    reg  [31:0]  data_block_split_size_sum;
    reg  [31:0]  data_block_split_size_sum_nxt;
    reg          data_block_split_time;
    wire         data_block_split_time_nxt;

    wire         num_4k_count_clk_en;
    wire         num_fetch_req_prp_clk_en;
    wire         prp_to_addr_cnt_clk_en;
    wire         desc_cnt_in_seg_clk_en;
    wire         size_transed_clk_en;
    wire         dptr_bytes_cnt_clk_en;
    wire         dptr_sram_wptr_clk_en;
    wire         dptr_sram_rptr_clk_en;
    wire         dptr_alg_num_qw_latch_clk_en;
    wire         sgl_to_addr_cnt_clk_en;
    wire         qword_cnt_clk_en;
    wire         size_in_seg_cnt_clk_en;
    wire         data_block_split_over;
    wire         last_to_dptr_fifo;
    reg  [64:0]  data_block_split_size;
    wire         no_host_flag;
    wire [1:0]   addr_type_fifo_in;
    reg  [63:0]  split_sub_minuend;
    reg          split_add_carry;
    reg          split_no_host;
    wire [64:0]  cur_address;
    wire [64:0]  end_address;
    wire [32:0]  cur_sum_size;
    wire         arrive_block_size;
    wire         cmb_addr_find;
    wire [63:0]  cmb_pmr_start_addr;
    wire [63:0]  cmb_pmr_end_addr;


    wire         fetch_start_nxt;
    reg          fetch_start;
    reg          mptr_fetch_start;
    wire         mptr_fetch_stop;
    wire         error_occur_mptr;
    wire [17:0]  error_inf_mptr;
    wire         mptr_rd_req;
    wire [63:0]  mptr_rd_addr;
    wire [12:0]  mptr_rd_size;
    wire [19:0]  mptr_rd_int_id;
    wire         mptr_rd_ack;
    wire         mptr_fetch_idle;
    wire         mptr_fetch_done;
    wire         mptr_fetch_done_letch_nxt;
    reg          mptr_fetch_done_latch;
    wire [1:0]   meta_in_cmb_latch;
    wire [1:0]   meta_ptr_in_cmb_latch;
    wire         re_arb_nxt;
    reg          re_arb;
    wire         rd_req_grant;

    wire         jump_prp1_trans;
    wire         jump_prp2_trans;
    wire         jump_dptr_data_desc_trans;

    assign ctrl_mps_latch_nxt            = (cfg_valid & cfg_ack) ? ctrl_mps              : ctrl_mps_latch;
    assign ctrl_cmb_start_addr_latch_nxt = (cfg_valid & cfg_ack) ? ctrl_cmb_start_addr   : ctrl_cmb_start_addr_latch;
    assign ctrl_cmb_end_addr_latch_nxt   = (cfg_valid & cfg_ack) ? ctrl_cmb_end_addr     : ctrl_cmb_end_addr_latch;
    assign ctrl_cmb_inf_latch_nxt        = (cfg_valid & cfg_ack) ? ctrl_cmb_inf          : ctrl_cmb_inf_latch;
    assign ctrl_pmr_start_addr_latch_nxt = (cfg_valid & cfg_ack) ? ctrl_pmr_start_addr   : ctrl_pmr_start_addr_latch;
    assign ctrl_pmr_end_addr_latch_nxt   = (cfg_valid & cfg_ack) ? ctrl_pmr_end_addr     : ctrl_pmr_end_addr_latch;
    assign ctrl_pmr_inf_latch_nxt        = (cfg_valid & cfg_ack) ? ctrl_pmr_inf          : ctrl_pmr_inf_latch;
    assign ctrl_nvme_sgls_latch_nxt      = (cfg_valid & cfg_ack) ? ctrl_nvme_sgls        : ctrl_nvme_sgls_latch;
    assign port_id_latch_nxt             = (cfg_valid & cfg_ack) ? port_id               : port_id_latch;
    assign ctrl_id_latch_nxt             = (cfg_valid & cfg_ack) ? ctrl_id               : ctrl_id_latch;
    assign mode_latch_nxt                = (cfg_valid & cfg_ack) ? mode                  : mode_latch;
    assign cmd_write_latch_nxt           = (cfg_valid & cfg_ack) ? cmd_write             : cmd_write_latch;
    assign cmd_lct_latch_nxt             = (cfg_valid & cfg_ack) ? cmd_lct               : cmd_lct_latch;
    assign dptr_latch_nxt                = (cfg_valid & cfg_ack) ? dptr                  : dptr_latch;
    assign dptr_total_size_latch_nxt     = (cfg_valid & cfg_ack) ? dptr_total_size       : dptr_total_size_latch;
    assign mptr_enable_latch_nxt         = (cfg_valid & cfg_ack) ? mptr_enable           : mptr_enable_latch;
    assign mptr_latch_nxt                = (cfg_valid & cfg_ack) ? mptr                  : mptr_latch;
    assign mptr_total_size_latch_nxt     = (cfg_valid & cfg_ack) ? mptr_total_size       : mptr_total_size_latch;

    assign fetch_start_nxt      = cfg_valid && cfg_ack;
    assign cfg_ack_nxt          = dptr_rd_state == DPTR_RD_IDLE & cfg_valid & ~cfg_ack;
    assign fetch_stop_latch_nxt = dptr_rd_state == DPTR_RD_IDLE ? 1'b0 : fetch_stop ? 1'b1 : fetch_stop_latch;


    assign prp1 = dptr_latch[63:0];
    assign prp2 = dptr_latch[127:64];

    assign cmb_en         = ctrl_cmb_inf_latch[0];
    assign cmb_rds        = ctrl_cmb_inf_latch[1];
    assign cmb_wds        = ctrl_cmb_inf_latch[2];
    assign cmb_cmb_lists  = ctrl_cmb_inf_latch[3];
    assign cmb_cmb_cdpmls = ctrl_cmb_inf_latch[4];
    assign cmb_cdpcils    = ctrl_cmb_inf_latch[5];
    assign cmb_cdmmms     = ctrl_cmb_inf_latch[6];

    assign pmr_en  = ctrl_pmr_inf_latch[0];
    assign pmr_rds = ctrl_pmr_inf_latch[1];
    assign pmr_wds = ctrl_pmr_inf_latch[2];

    assign sgls            = ctrl_nvme_sgls_latch[1:0];
    assign lldts           = ctrl_nvme_sgls_latch[18];
    assign sgl_dword_align = sgls == 2'b10;
    assign mba             = ctrl_nvme_sgls_latch[17];

    assign mptr_dword_align = mptr_enable_latch && (~mode_latch[0] || (mode_latch == 2'b01 && ~mba));




    always@(*)begin
        ctrl_mps_size = {16'h0001 << ctrl_mps_latch[3:0], 12'h0};
    end




    always@(*)begin
        prp1_remain_space_mps = {16'h0001 << ctrl_mps_latch[3:0], 12'h0};
        prp1_remain_space_prp = {1'b0, prp1 & ((27'h1 << (12 + ctrl_mps_latch[3:0])) - 1)};

        prp1_remain_space = {1'b0,prp1_remain_space_mps} - {1'b0,prp1_remain_space_prp};
    end

    assign prp1_trans_size = (dptr_total_size_latch < {3'b000,prp1_remain_space}) ?
                             dptr_total_size_latch : {3'b000,prp1_remain_space};


    always@(*)begin
        prp2_4k_in_mp = 16'd0;
        if(~mode_latch[0])
            prp2_4k_in_mp = (prp2 >> 12) & ((16'h0001 << ctrl_mps_latch[3:0]) - 1);
    end

    assign prp2_is_rsv   = ~mode_latch[0] && (dptr_total_size_latch <= {3'd0,prp1_remain_space});
    assign prp2_is_ptr   = ~mode_latch[0] && (dptr_total_size_latch > ({3'd0,prp1_remain_space} + {4'd0,ctrl_mps_size}));
    assign prp2_is_entry = ~mode_latch[0] && (~prp2_is_rsv & ~prp2_is_ptr);

    always@(*)begin
        prp_check_offset_bit = {512{1'b1}};
        if(~mode_latch[0] & prp2_is_ptr)begin
            prp_check_offset_bit = {8{~({64{1'b1}} << (12 + ctrl_mps_latch[3:0]))}};
        end
    end

    always@(*)begin
        qword_strobe = {512{1'b1}};
        if(~mode_latch[0] & prp2_is_ptr)begin
            qword_strobe = (dptr_alg_num_qw == 4'd0 || dptr_alg_num_qw > 4'd8) ? {512{1'b1}}
                           : ~({512{1'b1}} << {dptr_alg_num_qw[3:0], 6'b0});
        end
    end

    always@(*)begin
        dptr_rd_state_nxt = dptr_rd_state;
        case(dptr_rd_state)
            DPTR_RD_IDLE: begin
                if(fetch_start & ~mode_latch[0])
                    dptr_rd_state_nxt = PRP_START;
                else if(fetch_start & mode_latch[0])
                    dptr_rd_state_nxt = SGL_START;
            end
            PRP_START:begin
                if(err_prp1_offset || err_prp2_offset)
                    dptr_rd_state_nxt = DPTR_RD_ERR;
                else if(prp2_is_rsv | ~prp2_is_ptr)
                    dptr_rd_state_nxt = DPTR_RD_DONE;
                else if(cmb_en)
                    dptr_rd_state_nxt = DPTR_RD_CMB_JUDGE;
                else
                    dptr_rd_state_nxt = PRP_READ;
            end
            PRP_READ:begin
                if (fetch_stop_latch)
                    dptr_rd_state_nxt = DPTR_RD_DONE;
                else if(error_occur)
                    dptr_rd_state_nxt = DPTR_RD_ERR;
                else if(dptr_rd_req & dptr_rd_ack)
                    dptr_rd_state_nxt = PRP_WAIT;
            end
            PRP_WAIT:begin
                if (fetch_stop_latch)
                    dptr_rd_state_nxt = DPTR_RD_DONE;
                else if( error_occur)
                    dptr_rd_state_nxt = DPTR_RD_ERR;
                else if(dptr_alg_eop && dptr_bytes_cnt < dptr_total_size_latch)
                    if(cmb_en && num_4k_count == num_4k_in_mp)
                        dptr_rd_state_nxt = DPTR_RD_CMB_JUDGE;
                    else
                        dptr_rd_state_nxt = PRP_READ;
                else if(dptr_alg_eop_out)
                    dptr_rd_state_nxt = DPTR_RD_DONE;
            end
            SGL_START:begin
                if (dptr_sgl_type_err || error_occur)
                    dptr_rd_state_nxt = DPTR_RD_ERR;
                else if(dptr_is_data_desc)
                    dptr_rd_state_nxt = DPTR_RD_DONE;
                else if(cmb_en)
                    dptr_rd_state_nxt = DPTR_RD_CMB_JUDGE;
                else
                    dptr_rd_state_nxt = SGL_READ;
            end
            SGL_READ:begin
                if (fetch_stop_latch)
                    dptr_rd_state_nxt = DPTR_RD_DONE;
                else if(error_occur)
                    dptr_rd_state_nxt = DPTR_RD_ERR;
                else if(dptr_rd_req & dptr_rd_ack)
                    dptr_rd_state_nxt =SGL_WAIT;
            end
            SGL_WAIT:begin
                if (fetch_stop_latch)
                    dptr_rd_state_nxt = DPTR_RD_DONE;
                else if(error_occur)
                    dptr_rd_state_nxt = DPTR_RD_ERR;
                else if(dptr_alg_eop_out)
                    dptr_rd_state_nxt = SGL_ANALY;
            end
            SGL_ANALY:begin
                if (fetch_stop_latch)
                    dptr_rd_state_nxt = DPTR_RD_DONE;
                else if(error_occur)
                    dptr_rd_state_nxt = DPTR_RD_ERR;
                else if(last_desc_in_seg && sgl_type_is_data_desc )
                    dptr_rd_state_nxt = DPTR_RD_DONE;
                else
                    dptr_rd_state_nxt = SGL_READ;
            end
            DPTR_RD_CMB_JUDGE : begin
                if( error_occur)
                    dptr_rd_state_nxt = DPTR_RD_ERR;
                else if(ptr_cmb_inf_check_d & err_cmb)
                    dptr_rd_state_nxt = DPTR_RD_ERR;
                else if(ptr_cmb_inf_check_d & ~mode_latch[0])
                    dptr_rd_state_nxt = PRP_READ;
                else if(ptr_cmb_inf_check_d)
                    dptr_rd_state_nxt = SGL_READ;
            end
            DPTR_RD_ERR:begin
                if(error_ack)
                    dptr_rd_state_nxt = DPTR_RD_DONE;
                else if(~error_occur)
                    dptr_rd_state_nxt = DPTR_RD_DONE;
            end
            DPTR_RD_DONE:begin
                if(~mptr_enable_latch & dptr_trans_state == DPTR_TRANS_IDLE && ~dptr_rd_req && ~amst_rd_req && ~dptr_rd_wait_resp )
                     dptr_rd_state_nxt = DPTR_RD_IDLE;
                else if(dptr_trans_state == DPTR_TRANS_IDLE && ~amst_rd_req && ~dptr_rd_req && ~dptr_rd_wait_resp && mptr_enable_latch  && mptr_fetch_idle)
                    dptr_rd_state_nxt = DPTR_RD_IDLE;
            end
            default: dptr_rd_state_nxt = DPTR_RD_IDLE;
        endcase
    end

    assign mptr_fetch_done_letch_nxt = dptr_rd_state == DPTR_RD_IDLE ? 1'b0 : mptr_fetch_done ? 1'b1 : mptr_fetch_done_latch;
    assign fetch_done_nxt = ((~mode_latch[0] && data_to_dma_done) || (mode_latch[0] && sgl_analy_done && data_to_dma_done)) &&
                            ((mptr_enable_latch && mptr_fetch_done_latch) || ~mptr_enable_latch);
    assign fetch_done_out          = fetch_done_nxt && ~fetch_done;

    assign num_data_prp_in_block   = dptr_rd_size[12:3]- 10'b1;
    assign size_prp_block_with_ptr = {24'b0,dptr_bytes_cnt} + ({28'd0,ctrl_mps_size}*{46'h0,num_data_prp_in_block});
    assign size_prp_block          = {24'b0,dptr_bytes_cnt} + ({28'd0,ctrl_mps_size}*{46'd0,dptr_rd_size[12:3]});
    assign num_fetch_req_prp_nxt =  dptr_rd_state == DPTR_RD_IDLE &&  num_fetch_req_prp != 20'd0 ? 21'd0 :
                                    ~mode_latch[0] && dptr_rd_req && dptr_rd_ack ? {1'b0,num_fetch_req_prp} + {11'd0,dptr_rd_size[12:3]} : {1'b0,num_fetch_req_prp};

    assign num_fetch_req_prp_clk_en = (dptr_rd_state == DPTR_RD_IDLE && num_fetch_req_prp != 20'd0) || (~mode_latch[0] && dptr_rd_req && dptr_rd_ack);

    assign num_4k_in_mp_nxt = ~mode_latch[0]  && fetch_start ? 16'b1 << ctrl_mps_latch: num_4k_in_mp;
    always@(*)begin
        num_4k_count_nxt = {1'b0,num_4k_count};
        if(dptr_rd_state == DPTR_RD_IDLE )
            num_4k_count_nxt = 17'd0;
        else if(dptr_rd_state == PRP_START)
            num_4k_count_nxt = {1'b0,prp2_4k_in_mp};
        else if(~mode_latch[0] & dptr_rd_req & dptr_rd_ack)begin
            if(num_4k_count == num_4k_in_mp)
                num_4k_count_nxt = 17'd1;
            else
                num_4k_count_nxt = {1'b0,num_4k_count} + 17'd1;
        end
    end

    assign num_4k_count_clk_en = (dptr_rd_state == DPTR_RD_IDLE && num_4k_count != 16'd0) || (dptr_rd_state == PRP_START) || (~mode_latch[0] & dptr_rd_req & dptr_rd_ack);
    always@(*)begin
        dptr_bytes_cnt_nxt = {1'b0,dptr_bytes_cnt};
        if(dptr_rd_state == DPTR_RD_IDLE)
            dptr_bytes_cnt_nxt = 33'd0;
        else if(dptr_rd_state == PRP_START & prp2_is_ptr )
            dptr_bytes_cnt_nxt ={1'b0, prp1_trans_size};
        else if(~mode_latch[0] & dptr_rd_req & dptr_rd_ack)begin
            if((num_4k_count_nxt[15:0] == num_4k_in_mp && (({2'b0,dptr_rd_addr[11:0]} + {1'b0,dptr_rd_size[12:0]}) == 14'd4096)) &&
               !(size_prp_block[31:0]>= dptr_total_size_latch))
                dptr_bytes_cnt_nxt = size_prp_block_with_ptr[32:0];
            else
                dptr_bytes_cnt_nxt = size_prp_block[32:0];
        end
    end

    assign dptr_bytes_cnt_clk_en = (dptr_rd_state == DPTR_RD_IDLE && dptr_bytes_cnt != 32'd0) || (dptr_rd_state == PRP_START & prp2_is_ptr) || (~mode_latch[0] & dptr_rd_req & dptr_rd_ack);

    assign dptr_bytes_remain = (dptr_rd_state == PRP_START) ? {1'b0,dptr_total_size_latch} - {1'b0,prp1_trans_size} :
                                                              {1'b0,dptr_total_size_latch} - {1'b0,dptr_bytes_cnt};


    always@(*)begin
        dptr_bytes_remain_sel      = (dptr_bytes_remain >> (12 + ctrl_mps_latch[3:0])) & 20'hFFFFF;
        dptr_bytes_remain_sel_add1 = |(dptr_bytes_remain[31:0] &
                                       ~(32'hFFFF_FFFF << (12 + ctrl_mps_latch[3:0])));
        num_prp_remain = {1'b0,dptr_bytes_remain_sel} + {20'd0, dptr_bytes_remain_sel_add1};
    end
    always@(*)begin
        num_entry_in_4k = 10'd0;
        if(~mode_latch[0])begin
             num_entry_in_4k = 10'd512 - {1'b0,dptr_rd_addr[11:3]};
          end
    end

    assign dptr_is_data_desc = ~|dptr_latch[127:124];
    assign dptr_is_last_desc = dptr_latch[127:124] == DESC_LAST_SEG;
    assign dptr_is_seg_desc  = dptr_latch[127:124] == DESC_SEG;
    assign dptr_sgl_type_err = !(dptr_is_data_desc | dptr_is_last_desc | dptr_is_seg_desc) || (|dptr_latch[123:120]);
    always@(*)begin
        last_seg_or_seg_desc_find = last_seg_or_seg_desc;
        if(dptr_rd_state == SGL_WAIT && dptr_sram_wr_en && size_in_seg_cnt_nxt[31:0]== sgl_seg_size) begin
            if(dptr_alg_num_qw == 4'd1)
                last_seg_or_seg_desc_find = {dptr_sram_wr_data[63:0],last_seg_or_seg_desc[63:0]};
            else if(dptr_alg_num_qw >= 4'd2 && dptr_alg_num_qw <= 4'd8)
                last_seg_or_seg_desc_find =
                    dptr_sram_wr_data[{dptr_alg_num_qw[3:0] - 4'd2, 6'b0} +:128];
        end
        else if(dptr_rd_state == SGL_WAIT && dptr_sram_wr_en &&
                (size_in_seg_cnt_nxt[31:0] == sgl_seg_size_minus_qword[31:0])) begin
            if(dptr_alg_num_qw >= 4'd1 && dptr_alg_num_qw <= 4'd8)
                last_seg_or_seg_desc_find[63:0] =
                    dptr_sram_wr_data[{dptr_alg_num_qw[3:0] - 4'd1, 6'b0} +:64];
            else
                last_seg_or_seg_desc_find[63:0] = last_seg_or_seg_desc[63:0];
        end
    end
    assign sgl_seg_size_init_nxt          = (dptr_rd_state == SGL_WAIT && dptr_sram_wr_en && size_in_seg_cnt_nxt[31:0] == sgl_seg_size) ? 1'b1 : 1'b0;
    assign last_seg_or_seg_desc_nxt       = (dptr_rd_state == SGL_START && ~dptr_is_data_desc) ? dptr_latch : last_seg_or_seg_desc_find;
    assign last_seg_or_seg_desc_valid_nxt = (dptr_rd_state == DPTR_RD_DONE || (error_occur && error_ack)) ? 1'b0 : dptr_rd_state == SGL_START && ~dptr_is_data_desc ? 1'b1 : last_seg_or_seg_desc_valid;
    assign sgl_seg_size                   = last_seg_or_seg_desc[95:64];
    assign sgl_seg_size_minus_qword       = {1'b0,sgl_seg_size} - 33'd8;
    assign sgl_type                       = last_seg_or_seg_desc[127:124];
    assign sgl_subtype                    = last_seg_or_seg_desc[123:120];
    assign sgl_addr                       = last_seg_or_seg_desc[63:0];
    assign last_desc_in_seg               = ~|size_in_seg_cnt_nxt[31:0];
    assign sgl_type_is_seg_or_last        = (sgl_type == DESC_SEG || sgl_type == DESC_LAST_SEG);
    assign sgl_type_is_seg                = sgl_type == DESC_SEG;
    assign sgl_type_is_last               = sgl_type == DESC_LAST_SEG;
    assign sgl_type_is_data_desc          = sgl_type == DESC_DATA;

    assign size_in_seg_remain  = ~|size_in_seg_cnt_nxt ? {1'b0,sgl_seg_size} : {1'b0,sgl_seg_size} - {1'b0,size_in_seg_cnt};
    assign size_in_sram_remain = 38'd4160 - {3'b0,qword_cnt,3'd0} + {2'b0,sgl_to_addr_cnt,1'b0,3'b0};
    assign size_in_4k_remain   = 13'd4096 - {1'b0,dptr_rd_addr[11:0]};
    assign size_in_seg_cnt_nxt = dptr_rd_state == DPTR_RD_IDLE ? 33'd0 :
                                 (mode_latch[0] && dptr_sram_wr_en_pedge) ? {1'b0,size_in_seg_cnt} + {26'd0,dptr_alg_num_qw,3'b0}- {26'd0,dptr_alg_num_qw_latch,3'b0}:
                                 (mode_latch[0] && dptr_sram_wr_en) ? {1'b0,size_in_seg_cnt} + {26'd0,dptr_alg_num_qw,3'b0} :
                                 sgl_seg_size_init ? 33'd0 :
                                 {1'b0,size_in_seg_cnt};

    assign size_in_seg_cnt_clk_en = (dptr_rd_state == DPTR_RD_IDLE && size_in_seg_cnt != 32'd0) || (mode_latch[0] && dptr_sram_wr_en) || sgl_seg_size_init;

    assign dptr_rd_req_nxt = ((dptr_rd_req & dptr_rd_ack) || error_occur_nxt || fetch_stop_latch) ? 1'b0:
                             (dptr_rd_state == PRP_READ && num_sram_prp<=21'd8 & ~error_occur_nxt) ? 1'b1 :
                             (dptr_rd_state == SGL_READ && size_in_sram_remain[12:3] >= 10'd519 && ~error_occur_nxt) ? 1'b1 :
                             dptr_rd_req;
    assign dptr_rd_wait_resp_nxt = dptr_alg_eop_out ? 1'b0 : amst_rd_req && amst_rd_ack && ~amst_rd_int_id[0] ? 1'b1 : dptr_rd_wait_resp;
    always@(*)begin
        dptr_rd_addr_nxt = {1'b0,dptr_rd_addr};
        if(~mode_latch[0])begin
            if(dptr_rd_state == PRP_START)
                dptr_rd_addr_nxt = {1'b0,prp2};
            else if(dptr_rd_state==PRP_WAIT & dptr_alg_eop & dptr_bytes_cnt != dptr_total_size_latch)begin
                if(num_4k_count == num_4k_in_mp)
                    dptr_rd_addr_nxt = {1'b0,amst_rd_data[511:448]};
                else
                    dptr_rd_addr_nxt = {1'b0,dptr_rd_addr[63:12],12'd0} + 65'h1_000;
            end
        end else begin
            if(dptr_rd_state == SGL_START && ~dptr_is_data_desc)
                dptr_rd_addr_nxt = {1'b0,dptr_latch[63:0]};
            else if(dptr_rd_state == SGL_ANALY && last_desc_in_seg)
                dptr_rd_addr_nxt = {1'b0,sgl_addr};
            else if(dptr_rd_state == SGL_ANALY )
                dptr_rd_addr_nxt = {1'b0,dptr_rd_end_addr[63:0]};
        end
    end
    assign dptr_rd_addr_latch_nxt = (dptr_rd_req & dptr_rd_ack) ? dptr_rd_addr : dptr_rd_addr_latch;
    assign dptr_rd_end_addr       = {1'b0,dptr_rd_addr_latch} + {52'd0,dptr_rd_size_latch};

    always@(*)begin
        dptr_rd_size_nxt = dptr_rd_size;
        if(~mode_latch[0])begin
            if(num_prp_remain[20:0] <{11'd0,num_entry_in_4k})
                dptr_rd_size_nxt = {num_prp_remain[9:0],3'b000};
            else
                dptr_rd_size_nxt = {num_entry_in_4k,3'b000};
        end else if(mode_latch[0] && dptr_rd_req_nxt && ~dptr_rd_req)begin

            dptr_rd_size_nxt =
                (((|size_in_seg_remain[31:13])
                  ? ((size_in_sram_remain[31:3] > {19'd0,size_in_4k_remain[12:3]})
                     ? {19'd0,size_in_4k_remain[12:3]} : size_in_sram_remain[31:3])
                  : ((size_in_seg_remain[31:3] <= size_in_sram_remain[31:3] &&
                      size_in_seg_remain[31:3] <= {19'd0,size_in_4k_remain[12:3]})
                     ? size_in_seg_remain[31:3]
                     : ((size_in_sram_remain[31:3] <= size_in_seg_remain[31:3] &&
                         size_in_sram_remain[31:3] <= {19'd0,size_in_4k_remain[12:3]})
                        ? size_in_sram_remain[31:3] : {19'd0,size_in_4k_remain[12:3]}))) << 3);
        end
    end
    assign dptr_rd_size_latch_nxt = (dptr_rd_req & dptr_rd_ack) ? dptr_rd_size : dptr_rd_size_latch;
    assign dptr_rd_int_id_nxt      = {19'd0,1'b0};



    assign err_prp1_offset = ~mode_latch[0] && (|prp1[1:0]);
    always@(*)begin
        err_prp2_offset = 1'b0;
        if( prp2_is_entry)
            err_prp2_offset = |(prp2 & ~(64'hFFFF_FFFF_FFFF_FFFF << (12 + ctrl_mps_latch[3:0])));
        else if(prp2_is_ptr)
            err_prp2_offset = |prp2[2:0];
    end
    assign err_prp_offset_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                ~mode_latch[0] && (err_prp1_offset || err_prp2_offset | (dptr_sram_wr_en & | (dptr_sram_wr_data & qword_strobe & prp_check_offset_bit))) ? 1'b1 :
                                err_prp_offset;
    assign ptr_cmb_inf_check       = dptr_rd_state == DPTR_RD_CMB_JUDGE && ~error_occur && ~ptr_cmb_inf_check_d;
    assign ptr_cmb_inf_check_d_nxt = ptr_cmb_inf_check ? 1'b1 : 1'b0;

    assign ptr_addr = ({64{mode_latch[0]&& prp_sgl_get_from_sram_valid}} & sgl_trans_addr) |
                      ({64{~mode_latch[0] | (mode_latch[0] & dptr_rd_state == DPTR_RD_CMB_JUDGE)}} & dptr_rd_addr);
    assign ptr_size = ({32{~mode_latch[0]}}& {19'd0,dptr_rd_size}) |
                      ({32{mode_latch[0] & dptr_rd_state == DPTR_RD_CMB_JUDGE}} & sgl_seg_size) |
                      ({32{mode_latch[0] & prp_sgl_get_from_sram_valid && sgl_trans_type_is_seg_or_last}} & sgl_trans_size);
`ifndef NVMC_C1_RNG_JUDGE


`define NVMC_C1_RNG_JUDGE(cs,ce,sa,sz) \
    (((sz) == 32'd0) ? 2'b00 : \
     (({2'b0,(sa)} + {34'd0,(sz)} - 66'd1) < {2'b0,(cs)} || {2'b0,(sa)} > {2'b0,(ce)}) ? 2'b01 : \
     (({2'b0,(sa)} >= {2'b0,(cs)} && ({2'b0,(sa)} + {34'd0,(sz)} - 66'd1) <= {2'b0,(ce)}) ? 2'b10 : 2'b11))
`endif

    assign ptr_in_cmb                 = {2{cmb_en}} & `NVMC_C1_RNG_JUDGE(ctrl_cmb_start_addr_latch,ctrl_cmb_end_addr_latch,ptr_addr,ptr_size);
    assign ptr_in_cmb_latch_start_nxt = dptr_rd_state_nxt == DPTR_RD_IDLE  ? 1'b0 : ptr_cmb_inf_check ? 1'b1 : ptr_in_cmb_latch_start;
    assign ptr_in_cmb_latch_nxt       = (cmb_en && ~ptr_in_cmb_latch_start && ptr_cmb_inf_check)  ? ptr_in_cmb : ptr_in_cmb_latch;

    assign cmb_info_check = ptr_cmb_inf_check || (mode_latch[0] && prp_sgl_get_from_sram_valid && sgl_trans_type_is_seg_or_last);
    assign err_cmb_cdpcils_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                 (cmb_en && ~cmb_cdpcils && cmb_info_check
                                 && ((cmd_lct_latch ^ ptr_in_cmb[1]) || (&ptr_in_cmb))) ? 1'b1 : err_cmb_cdpcils || error_inf_mptr[11];
    assign err_cmb_lists_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                               (cmb_en && ~cmb_cmb_lists && (
                                    (cmb_info_check && ptr_in_cmb[1])
                                    || error_inf_mptr[15])) ? 1'b1 : err_cmb_lists;
    assign err_cmb_cdpmls_nxt =(~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                               (cmb_en && ~cmb_cmb_cdpmls &&(
                                (cmb_info_check && (&ptr_in_cmb || (ptr_in_cmb_latch_start & (ptr_in_cmb_latch != ptr_in_cmb))))
                                || (ptr_in_cmb_latch != 2'b00 && meta_ptr_in_cmb_latch != 2'b00 && ptr_in_cmb_latch != meta_ptr_in_cmb_latch)
                                || error_inf_mptr[12])) ? 1'b1: err_cmb_cdpmls;
    assign err_cmb = err_cmb_cdpcils || err_cmb_cdpmls || err_cmb_lists;



    always@(*)begin
        dptr_trans_state_nxt = dptr_trans_state;
        case(dptr_trans_state)
            DPTR_TRANS_IDLE:begin
                if(dptr_rd_state == PRP_START)begin
                    if(err_prp1_offset || err_prp2_offset)
                        dptr_trans_state_nxt = DPTR_TRANS_ERR;
                    else
                        dptr_trans_state_nxt = PRP1_TRANS;
                end
                else if(dptr_rd_state == SGL_START)begin
                    if(dptr_sgl_type_err || error_occur)
                        dptr_trans_state_nxt = DPTR_TRANS_ERR;
                    else if(dptr_is_data_desc)
                        dptr_trans_state_nxt = DPTR_DATA_DESC_TRANS;
                    else
                        dptr_trans_state_nxt = SGL_TRANS;
                end
            end
            PRP1_TRANS:begin
                if(error_occur)
                    dptr_trans_state_nxt = DPTR_TRANS_ERR;
                else if(dptr_fifo_ready)begin
                    if(prp2_is_entry)
                        dptr_trans_state_nxt = PRP2_TRANS;
                    else if(prp2_is_ptr)
                        dptr_trans_state_nxt = PRP_LIST_TRANS;
                    else if(prp2_is_rsv && data_to_dma_done)
                        dptr_trans_state_nxt = DPTR_TRANS_IDLE;
                end
            end
            PRP2_TRANS:begin
                if(error_occur)
                    dptr_trans_state_nxt = DPTR_TRANS_ERR;
                else if(dptr_fifo_ready)begin
                    if(prp2_is_entry && data_to_dma_done)
                        dptr_trans_state_nxt = DPTR_TRANS_IDLE;
                    else if(prp2_is_ptr)
                        dptr_trans_state_nxt = PRP_LIST_TRANS;
                end
            end
            PRP_LIST_TRANS:begin
                if(error_occur)
                    dptr_trans_state_nxt = DPTR_TRANS_ERR;
                else if((data_to_dma_done) || fetch_stop_latch)
                    dptr_trans_state_nxt = DPTR_TRANS_IDLE;
            end
            DPTR_DATA_DESC_TRANS:begin
                if(error_occur)
                    dptr_trans_state_nxt = DPTR_TRANS_ERR;
                else if(data_to_dma_done)
                    dptr_trans_state_nxt = DPTR_TRANS_IDLE;
            end
            SGL_TRANS:begin
                if(error_occur)
                    dptr_trans_state_nxt = DPTR_TRANS_ERR;
                else if((sgl_analy_done && data_to_dma_done) || fetch_stop_latch )
                    dptr_trans_state_nxt = DPTR_TRANS_IDLE;
            end
            DPTR_TRANS_ERR:begin
                if(error_occur & error_ack)
                    dptr_trans_state_nxt = DPTR_TRANS_IDLE;
                else if(~error_occur)
                    dptr_trans_state_nxt = DPTR_TRANS_IDLE;
            end
            default: dptr_trans_state_nxt = DPTR_TRANS_IDLE;
        endcase
    end
    assign jump_prp1_trans           = (dptr_trans_state == DPTR_TRANS_IDLE && dptr_rd_state == PRP_START && ~err_prp_offset);
    assign jump_prp2_trans           = (dptr_trans_state == PRP1_TRANS && dptr_fifo_ready && prp2_is_entry && ~error_occur);
    assign jump_dptr_data_desc_trans = (dptr_trans_state == DPTR_TRANS_IDLE && dptr_rd_state == SGL_START && dptr_is_data_desc && ~dptr_sgl_type_err);

    assign prp_to_addr_cnt_nxt       = dptr_trans_state == DPTR_TRANS_IDLE ? 21'h0 : prp_sgl_get_from_sram && ~mode_latch[0] ? {1'b0,prp_to_addr_cnt} + 21'd1: {1'b0,prp_to_addr_cnt};

    assign prp_to_addr_cnt_clk_en    = (dptr_trans_state == DPTR_TRANS_IDLE && prp_to_addr_cnt != 20'd0) || (prp_sgl_get_from_sram && ~mode_latch[0]);
    assign num_sram_prp              = {1'b0,qword_cnt[19:0]} - {1'b0,prp_to_addr_cnt};
    assign prp_last_cnt_ad1          = {1'b0,prp_last_cnt} + 26'd1;
    assign prp_last_cnt_nxt          = dptr_trans_state == PRP1_TRANS ? {1'b0,prp2[27:3]}  : prp_sgl_get_from_sram && ~mode_latch[0]  ? prp_last_cnt_ad1 : {1'b0,prp_last_cnt};
    assign num_remain_prp            = {1'b0,num_fetch_req_prp} - {1'b0,prp_to_addr_cnt};
    assign last_prp                  = num_remain_prp == 21'd1 && (dptr_bytes_cnt >= dptr_total_size_latch);



    wire [3:0] ptr_mps_sel = (ctrl_mps_latch > 4'd11) ? 4'd0 : ctrl_mps_latch;
    always@(*)begin
        if(~mode_latch[0] && prp_sgl_get_from_sram)
            ptr_in_mps_nxt = ~last_prp && (&(prp_last_cnt | ~((25'h1 << (9 + ptr_mps_sel)) - 1)));
        else
            ptr_in_mps_nxt = ptr_in_mps;
    end

    assign sgl_to_addr_cnt_nxt       = dptr_trans_state == DPTR_TRANS_IDLE ? 33'd0 : prp_sgl_get_from_sram ? {1'b0,sgl_to_addr_cnt} + 32'd1 :{1'b0,sgl_to_addr_cnt};

    assign sgl_to_addr_cnt_clk_en    = (dptr_trans_state == DPTR_TRANS_IDLE && sgl_to_addr_cnt != 32'd0) || prp_sgl_get_from_sram;
    assign num_valid_qword_dptr_sram = {2'b0,qword_cnt} - {1'b0,sgl_to_addr_cnt,1'b0};



    wire [2:0] sgl_qw = {sgl_to_addr_cnt[1:0], 1'b0} - 3'd2;
    always@(*)begin
        sgl_trans_addr    = dptr_sram_rd_data[{sgl_qw, 6'b0} +: 64];
        sgl_trans_size    = dptr_sram_rd_data[{sgl_qw, 6'b0} + 64 +: 32];
        sgl_trans_type    = dptr_sram_rd_data[{sgl_qw, 6'b0} + 124 +: 4];
        sgl_trans_subtype = dptr_sram_rd_data[{sgl_qw, 6'b0} + 120 +: 4];
    end

    assign sgl_trans_type_is_seg_or_last = (sgl_trans_type == DESC_SEG || sgl_trans_type == DESC_LAST_SEG);
    assign sgl_trans_type_is_seg         = sgl_trans_type == DESC_SEG;
    assign sgl_trans_type_is_last        = sgl_trans_type == DESC_LAST_SEG;
    assign sgl_trans_type_is_data_desc   = sgl_trans_type == DESC_DATA;


    always@(*)begin
        prp_sgl_get_from_sram = 1'b0;
        if(dptr_trans_state == PRP_LIST_TRANS)begin
            if(num_sram_prp != 21'd0 && (~dptr_sram_valid | dptr_fifo_ready) && ~error_occur)
               prp_sgl_get_from_sram = 1'b1;
            else
               prp_sgl_get_from_sram = 1'b0;
        end else if(dptr_trans_state == SGL_TRANS)begin
            if(|num_valid_qword_dptr_sram[9:1] && (~dptr_sram_valid | dptr_fifo_ready) && ~error_occur)
                prp_sgl_get_from_sram = 1'b1;
            else
                prp_sgl_get_from_sram = 1'b0;
        end
    end
    assign prp_sgl_get_from_sram_valid_nxt = prp_sgl_get_from_sram  ? 1'b1 : 1'b0;
    assign dptr_sram_valid_nxt = dptr_trans_state == DPTR_TRANS_IDLE ? 1'b0 :
                                 (dptr_fifo_ready || ~dptr_sram_valid) ? prp_sgl_get_from_sram:
                                 dptr_sram_valid;

    always@(*)begin
        dptr_fifo_wen_nxt = dptr_fifo_wen;
        if(error_occur)
            dptr_fifo_wen_nxt  = 1'b0;
        else if(jump_prp1_trans || jump_prp2_trans || jump_dptr_data_desc_trans)
            dptr_fifo_wen_nxt  = 1'b1;
        else if(dptr_trans_state == PRP_LIST_TRANS)begin
            if(dptr_fifo_ready)
                dptr_fifo_wen_nxt = dptr_sram_valid & ~ptr_in_mps;
        end else if(dptr_trans_state == SGL_TRANS)begin
            if(dptr_fifo_ready)
                dptr_fifo_wen_nxt = dptr_sram_valid && sgl_trans_type_is_data_desc;
        end
        else if(dptr_fifo_wen & dptr_fifo_ready)
            dptr_fifo_wen_nxt = 1'b0;
        else if(dptr_trans_state == DPTR_TRANS_IDLE)
            dptr_fifo_wen_nxt = 1'b0;
    end
    always@(*)begin
        data_block_split_flag_nxt = data_block_split_flag;
        if(jump_prp1_trans ||jump_prp2_trans || jump_dptr_data_desc_trans)
            data_block_split_flag_nxt = {cmb_judge_result[1],cmb_judge_result==2'b10 || pmr_judge_result == 2'b10,cmb_judge_result == 2'b11, pmr_judge_result == 2'b11};
        else if((dptr_trans_state == SGL_TRANS || dptr_trans_state == PRP_LIST_TRANS) && dptr_sram_valid & dptr_fifo_ready)
            data_block_split_flag_nxt = {cmb_judge_result[1],data_in_cmb ==2'b10 || data_in_pmr == 2'b10 ,data_in_cmb == 2'b11, data_in_pmr == 2'b11};
        else
            data_block_split_flag_nxt =  data_block_split_flag;
    end
    always@(*)begin
        dptr_sram_valid_addr = 64'h0;
        if(dptr_trans_state == PRP_LIST_TRANS && dptr_sram_valid)begin
            case(prp_to_addr_cnt[2:0])
                3'd1 : dptr_sram_valid_addr = dptr_sram_rd_data[0*64+:64];
                3'd2 : dptr_sram_valid_addr = dptr_sram_rd_data[1*64+:64];
                3'd3 : dptr_sram_valid_addr = dptr_sram_rd_data[2*64+:64];
                3'd4 : dptr_sram_valid_addr = dptr_sram_rd_data[3*64+:64];
                3'd5 : dptr_sram_valid_addr = dptr_sram_rd_data[4*64+:64];
                3'd6 : dptr_sram_valid_addr = dptr_sram_rd_data[5*64+:64];
                3'd7 : dptr_sram_valid_addr = dptr_sram_rd_data[6*64+:64];
                3'd0 : dptr_sram_valid_addr = dptr_sram_rd_data[7*64+:64];
                default : dptr_sram_valid_addr = dptr_sram_rd_data[0*64+:64];
            endcase
        end
        else if(dptr_trans_state == SGL_TRANS && dptr_sram_valid)begin
               dptr_sram_valid_addr = sgl_trans_addr;
        end
    end
    always@(*)begin
        dptr_sram_valid_size = 32'h0;
        if(~mode_latch[0])
            dptr_sram_valid_size = {4'd0,ctrl_mps_size};
        else if(dptr_trans_state == SGL_TRANS && dptr_sram_valid)
            dptr_sram_valid_size = sgl_trans_size;
    end
    always@(*)begin
        address_to_dptr_fifo_nxt = address_to_dptr_fifo;
        if(jump_prp1_trans)
            address_to_dptr_fifo_nxt = prp1;
        else if(jump_prp2_trans)
            address_to_dptr_fifo_nxt = prp2;
        else if (jump_dptr_data_desc_trans)
            address_to_dptr_fifo_nxt = dptr_latch[63:0];
        else if(dptr_sram_valid && dptr_fifo_ready)begin
                address_to_dptr_fifo_nxt = dptr_sram_valid_addr;
        end
    end
    always@(*)begin
        size_to_dptr_fifo_nxt = size_to_dptr_fifo;
        if(jump_prp1_trans)
            size_to_dptr_fifo_nxt = prp1_trans_size;
        else if(~mode_latch[0])
            size_to_dptr_fifo_nxt = {4'd0,ctrl_mps_size};
        else if(jump_dptr_data_desc_trans)
            size_to_dptr_fifo_nxt = dptr_latch[95:64];
        else if(dptr_sram_valid && dptr_fifo_ready)
                size_to_dptr_fifo_nxt = dptr_sram_valid_size;
    end

    assign size_transed_nxt = (dptr_rd_state == DPTR_RD_IDLE || (error_occur && error_ack)) ? 33'd0 :
                              (~mode_latch[0] && dptr_trans_state == PRP1_TRANS && dptr_fifo_ready) ? {1'b0,size_transed} + prp1_trans_size :
                              (~mode_latch[0] && prp_sgl_get_from_sram_valid && ~ptr_in_mps) ? {1'b0,size_transed} + {5'd0,ctrl_mps_size} :
                              ((mode_latch[0] && prp_sgl_get_from_sram_valid && sgl_trans_type_is_data_desc) ? {1'b0,size_transed} + {1'b0,sgl_trans_size} : {1'b0,size_transed});

    assign size_transed_clk_en = ((dptr_rd_state == DPTR_RD_IDLE || (error_occur && error_ack)) && size_transed != 32'd0) ||
                                 (~mode_latch[0] && dptr_trans_state == PRP1_TRANS && dptr_fifo_ready) ||
                                 (~mode_latch[0] && prp_sgl_get_from_sram_valid && ~ptr_in_mps) ||
                                 (mode_latch[0] && prp_sgl_get_from_sram_valid && sgl_trans_type_is_data_desc);

    assign last_block_to_dptr_fifo_nxt =  dptr_rd_state == DPTR_RD_IDLE ? 1'b0 :
                     (~mode_latch[0] & ((prp2_is_rsv && jump_prp1_trans) ||
                                       (prp2_is_entry && jump_prp2_trans) ||
                                       (prp2_is_ptr && dptr_fifo_ready && (size_transed_nxt >= {1'b0,dptr_total_size_latch}))) ||
                     mode_latch[0] && ((jump_dptr_data_desc_trans) ||
                                       (~dptr_is_data_desc && dptr_fifo_ready && (size_transed_nxt >= {1'b0,dptr_total_size_latch})))) ? 1'b1 : last_block_to_dptr_fifo;
    assign data_size_done_nxt = dptr_rd_state == DPTR_RD_IDLE ? 1'b0 :
                                mode_latch[0] && last_to_dptr_fifo && push_dptr_fifo ? 1'b1 : data_size_done;
    assign data_to_dma_done_nxt = dptr_rd_state == DPTR_RD_IDLE ? 1'b0 :
                                  space_valid && space_ready && last ? 1'b1 : data_to_dma_done;
















    always@(*) begin
        if      (jump_prp1_trans && cmb_en)                     cmb_judge_sel_addr = prp1[63:0];
        else if (jump_prp2_trans && cmb_en)                     cmb_judge_sel_addr = prp2[63:0];
        else if (jump_dptr_data_desc_trans && cmb_en)           cmb_judge_sel_addr = dptr_latch[63:0];
        else if (mptr_fetch_start && ~mode_latch[1] && cmb_en)  cmb_judge_sel_addr = mptr_latch[63:0];
        else                                                    cmb_judge_sel_addr = 64'd0;
    end
    always@(*) begin
        if      (jump_prp1_trans && cmb_en)                     cmb_judge_sel_size = prp1_trans_size;
        else if (jump_prp2_trans && cmb_en)                     cmb_judge_sel_size = {4'd0, ctrl_mps_size};
        else if (jump_dptr_data_desc_trans && cmb_en)           cmb_judge_sel_size = dptr_latch[95:64];
        else if (mptr_fetch_start && ~mode_latch[1] && cmb_en)  cmb_judge_sel_size = mptr_total_size_latch[31:0];
        else                                                    cmb_judge_sel_size = 32'd0;
    end
    assign cmb_judge_result = {2{cmb_en}} & `NVMC_C1_RNG_JUDGE(ctrl_cmb_start_addr_latch,ctrl_cmb_end_addr_latch,cmb_judge_sel_addr, cmb_judge_sel_size);

    assign prp1_in_cmb_latch_nxt = (dptr_rd_state == DPTR_RD_IDLE) ? 2'b0 :
                                   (jump_prp1_trans && cmb_en)              ? cmb_judge_result : prp1_in_cmb_latch;
    assign prp2_in_cmb_latch_nxt = (dptr_rd_state == DPTR_RD_IDLE) ? 2'b0 :
                                   (jump_prp2_trans && cmb_en)              ? cmb_judge_result : prp2_in_cmb_latch;
    assign dptr_in_cmb_latch_nxt = (dptr_rd_state == DPTR_RD_IDLE) ? 2'b0 :
                                   (jump_dptr_data_desc_trans && cmb_en)    ? cmb_judge_result : dptr_in_cmb_latch;
    assign mptr_in_cmb_latch_nxt = (dptr_rd_state == DPTR_RD_IDLE && !mptr_fetch_start) ? 2'b0 :
                                   (mptr_fetch_start && ~mode_latch[1] && cmb_en) ? cmb_judge_result : mptr_in_cmb_latch;

    assign data_cmb_inf_check_nxt = prp_sgl_get_from_sram ? cmb_en && (~ptr_in_mps_nxt || mode_latch[0]) : data_cmb_inf_check;
    assign data_in_cmb = data_cmb_inf_check && (~mode_latch[0] ||(mode_latch[0] && sgl_trans_type_is_data_desc)) && dptr_sram_valid ?
                           `NVMC_C1_RNG_JUDGE(ctrl_cmb_start_addr_latch,ctrl_cmb_end_addr_latch,dptr_sram_valid_addr,dptr_sram_valid_size) : 2'b00;
    assign data_in_cmb_latch_flag_nxt = dptr_rd_state == DPTR_RD_IDLE ? 1'b0 :
                                        (data_cmb_inf_check && ~data_in_cmb_latch_flag &&
                                        ((!mode_latch[0] && !ptr_in_mps) || (mode_latch[0] && sgl_trans_type_is_data_desc))) ? 1'b1 :
                                        data_in_cmb_latch_flag;
    assign data_in_cmb_latch_nxt = dptr_rd_state == DPTR_RD_IDLE ? 2'b0 :
                                   (data_cmb_inf_check && ~data_in_cmb_latch_flag) ? data_in_cmb : data_in_cmb_latch;
    assign err_cmb_wds_nxt    = (~error_check_en || (error_occur & error_ack)) ? 1'b0 :
                                (cmb_en & ~cmb_wds & cmd_write_latch & (
                                 prp1_in_cmb_latch[1] | prp2_in_cmb_latch[1]  | dptr_in_cmb_latch[1] |mptr_in_cmb_latch[1] | data_in_cmb[1] || error_inf_mptr[13]))
                                ? 1'b1 : err_cmb_wds;
    assign err_cmb_rds_nxt    = (~error_check_en || (error_occur & error_ack)) ? 1'b0 :
                                (cmb_en & ~cmb_rds & ~cmd_write_latch & (
                                prp1_in_cmb_latch[1] | prp2_in_cmb_latch[1]  |  dptr_in_cmb_latch[1] | mptr_in_cmb_latch[1] | data_in_cmb[1]| error_inf_mptr[14] ))
                                ? 1'b1 : err_cmb_rds;
    assign err_cmb_cdmmms_nxt = (~error_check_en || (error_occur & error_ack)) ? 1'b0 :
                                (cmb_en & ~cmb_cdmmms & (
                                (~mode_latch[0] & (&prp1_in_cmb_latch ||
                                                  (dptr_trans_state == PRP2_TRANS && (&prp2_in_cmb_latch | prp1_in_cmb_latch != prp2_in_cmb_latch)) ||
                                                  (data_cmb_inf_check && data_in_cmb != 2'b00 && (&data_in_cmb | prp1_in_cmb_latch != data_in_cmb))))||
                                (mode_latch[0] & ((dptr_is_data_desc && dptr_in_cmb_latch == 2'b11) ||
                                                  (data_cmb_inf_check && data_in_cmb != 2'b00 && (data_in_cmb == 2'b11 || (data_in_cmb != data_in_cmb_latch && data_in_cmb_latch_flag ))))) ||
                                &mptr_in_cmb_latch ||
                                (data_in_cmb_latch != 2'b00 && mptr_in_cmb_latch != 2'b00 && data_in_cmb_latch != mptr_in_cmb_latch) ||
                                (data_in_cmb_latch != 2'b00 && meta_in_cmb_latch != 2'b00 && data_in_cmb_latch != meta_in_cmb_latch) || error_inf_mptr[10]))
                                ? 1'b1 : err_cmb_cdmmms;

















    always@(*) begin
        if      (jump_prp1_trans && pmr_en)                     pmr_judge_sel_addr = prp1[63:0];
        else if (jump_prp2_trans && pmr_en)                     pmr_judge_sel_addr = prp2[63:0];
        else if (jump_dptr_data_desc_trans && pmr_en)           pmr_judge_sel_addr = dptr_latch[63:0];
        else if (mptr_fetch_start && ~mode_latch[1] && pmr_en)  pmr_judge_sel_addr = mptr_latch[63:0];
        else                                                    pmr_judge_sel_addr = 64'd0;
    end
    always@(*) begin
        if      (jump_prp1_trans && pmr_en)                     pmr_judge_sel_size = prp1_trans_size;
        else if (jump_prp2_trans && pmr_en)                     pmr_judge_sel_size = {4'd0, ctrl_mps_size};
        else if (jump_dptr_data_desc_trans && pmr_en)           pmr_judge_sel_size = dptr_latch[95:64];
        else if (mptr_fetch_start && ~mode_latch[1] && pmr_en)  pmr_judge_sel_size = mptr_total_size_latch[31:0];
        else                                                    pmr_judge_sel_size = 32'd0;
    end
    assign pmr_judge_result = {2{pmr_en}} & `NVMC_C1_RNG_JUDGE(ctrl_pmr_start_addr_latch,ctrl_pmr_end_addr_latch,pmr_judge_sel_addr, pmr_judge_sel_size);

    assign prp1_in_pmr_latch_nxt = (dptr_rd_state == DPTR_RD_IDLE) ? 2'b0 :
                                   (jump_prp1_trans && pmr_en)              ? pmr_judge_result : prp1_in_pmr_latch;
    assign prp2_in_pmr_latch_nxt = (dptr_rd_state == DPTR_RD_IDLE) ? 2'b0 :
                                   (jump_prp2_trans && pmr_en)              ? pmr_judge_result : prp2_in_pmr_latch;
    assign dptr_in_pmr_latch_nxt = (dptr_rd_state == DPTR_RD_IDLE) ? 2'b0 :
                                   (jump_dptr_data_desc_trans && pmr_en)    ? pmr_judge_result : dptr_in_pmr_latch;
    assign mptr_in_pmr_latch_nxt = (dptr_rd_state == DPTR_RD_IDLE && !mptr_fetch_start) ? 2'b0 :
                                   (mptr_fetch_start && ~mode_latch[1] && pmr_en) ? pmr_judge_result : mptr_in_pmr_latch;


    assign data_pmr_inf_check_nxt = prp_sgl_get_from_sram ? pmr_en && (~ptr_in_mps_nxt || mode_latch[0]) : data_pmr_inf_check;
    assign data_in_pmr = data_pmr_inf_check && (~mode_latch[0] ||(mode_latch[0] & sgl_trans_type_is_data_desc)) && dptr_sram_valid ?
                           `NVMC_C1_RNG_JUDGE(ctrl_pmr_start_addr_latch,ctrl_pmr_end_addr_latch,dptr_sram_valid_addr,dptr_sram_valid_size) : 2'b00;
    assign err_pmr_wds_nxt    = (~error_check_en || (error_occur & error_ack)) ? 1'b0 :
                                (pmr_en & ~pmr_wds & cmd_write_latch & (
                                 prp1_in_pmr_latch[1] | prp2_in_pmr_latch[1]  | dptr_in_pmr_latch[1] | mptr_in_pmr_latch[1] | data_in_pmr[1] | error_inf_mptr[16] ))
                                ? 1'b1 : err_pmr_wds;
    assign err_pmr_rds_nxt    = (~error_check_en || (error_occur & error_ack)) ? 1'b0 :
                                (error_check_en && pmr_en & ~pmr_rds & ~cmd_write_latch & (
                                prp1_in_pmr_latch[1] | prp2_in_pmr_latch[1]  |  dptr_in_pmr_latch[1] | mptr_in_pmr_latch[1] | data_in_pmr[1]  | error_inf_mptr[17] ))
                                ? 1'b1 : err_pmr_rds;



    assign err_sgl_desc_type_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0:
                                   (mode_latch[0] && (dptr_sgl_type_err ||
                                   (last_seg_or_seg_desc_valid && (!(sgl_type_is_data_desc || sgl_type_is_seg_or_last)|| (|sgl_subtype)))||
                                   (prp_sgl_get_from_sram_valid && (!(sgl_trans_type_is_data_desc || sgl_trans_type_is_seg_or_last) || (|sgl_trans_subtype))))) ? 1'b1 : err_sgl_desc_type;

    assign err_sgl_seg_desc_addr_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0:
                                     (mode_latch[0] && ((last_seg_or_seg_desc_valid && (sgl_type_is_seg_or_last && |sgl_addr[2:0]))||
                                     (prp_sgl_get_from_sram_valid && (sgl_trans_type_is_seg_or_last && |sgl_trans_addr[2:0])))) ? 1'b1 : err_sgl_seg_desc_addr;

    assign err_sgl_seg_desc_length_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                     (mode_latch[0] && ((last_seg_or_seg_desc_valid && (sgl_type_is_seg_or_last && (|sgl_seg_size[3:0] || ~|sgl_seg_size))) ||
                                     (prp_sgl_get_from_sram_valid && (sgl_trans_type_is_seg_or_last && (|sgl_trans_size[3:0] || ~|sgl_trans_size))))) ? 1'b1 :err_sgl_seg_desc_length;

    assign err_sgl_length_overlap_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 : mode_latch[0] &&
                                        ((dptr_is_data_desc && ({1'b0,dptr_latch[63:0]} + {33'd0,dptr_latch[95:64]} > 65'h1_00000000_00000000)) ||
                                         (last_seg_or_seg_desc_valid && ({1'b0,sgl_addr} + {33'd0,sgl_seg_size} > 65'h1_00000000_00000000 )) ||
                                         (prp_sgl_get_from_sram_valid &&({1'b0,sgl_trans_addr} + {33'd0,sgl_trans_size} > 65'h1_00000000_00000000))) ? 1'b1 : err_sgl_length_overlap;

    assign err_sgl_granul_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 : mode_latch[0] && sgl_dword_align &&
                                 ((dptr_is_data_desc && (|dptr_latch[1:0] || |dptr_latch[65:64])) ||
                                  (prp_sgl_get_from_sram_valid && sgl_trans_type_is_data_desc && (|sgl_trans_addr[1:0] || |sgl_trans_size[1:0]))) ? 1'b1 : err_sgl_granul;

    assign last_seg_desc_received_nxt = dptr_trans_state == DPTR_TRANS_IDLE ? 1'b0 :
                                        dptr_trans_state == SGL_TRANS && dptr_is_last_desc ? 1'b1 :
                                        (mode_latch[0] && prp_sgl_get_from_sram_valid && sgl_trans_type_is_last) ? 1'b1 : last_seg_desc_received;
    assign err_sgl_last_seg_desc_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                        (mode_latch[0] && prp_sgl_get_from_sram_valid && last_seg_desc_received && sgl_trans_type_is_seg_or_last) ? 1'b1 : err_sgl_last_seg_desc;

    assign num_desc_current_seg_nxt = (dptr_rd_state == SGL_START && ~dptr_is_data_desc) ? dptr_latch[95:68] :
                                        (mode_latch[0] && prp_sgl_get_from_sram_valid && sgl_trans_type_is_seg_or_last) ? sgl_trans_size[31:4] : num_desc_current_seg;

    assign desc_cnt_in_seg_nxt = (dptr_rd_state == DPTR_TRANS_IDLE ||
                                 (error_occur && error_ack) ||
                                 (mode_latch[0] && prp_sgl_get_from_sram_valid && sgl_trans_type_is_seg_or_last)) ? 29'd0 :
                                 (mode_latch[0] && prp_sgl_get_from_sram_valid) ? {1'b0,desc_cnt_in_seg} + 29'd1 : {1'b0,desc_cnt_in_seg};

    assign desc_cnt_in_seg_clk_en = ((dptr_rd_state == DPTR_TRANS_IDLE || (error_occur && error_ack)) && desc_cnt_in_seg != 28'd0) ||
                                    (mode_latch[0] && prp_sgl_get_from_sram_valid);
    assign err_sgl_seg_desc_location_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                            (mode_latch[0] && prp_sgl_get_from_sram_valid && sgl_trans_type_is_seg_or_last &&
                                           !({1'b0,desc_cnt_in_seg} == {1'b0,num_desc_current_seg} - 29'd1)) ? 1'b1 : err_sgl_seg_desc_location;


    assign err_sgl_data_length_insuff_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                             (mode_latch[0] && ((dptr_rd_state == SGL_START && dptr_is_data_desc && dptr_latch[95:64] < dptr_total_size_latch) ||
                                             (|desc_cnt_in_seg && desc_cnt_in_seg == num_desc_current_seg && size_transed < dptr_total_size_latch))) ? 1'b1 : err_sgl_data_length_insuff;

    assign err_sgl_data_length_overflow_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                             (mode_latch[0] && ~lldts && ((dptr_rd_state == SGL_START && dptr_is_data_desc && dptr_latch[95:64] > dptr_total_size_latch) ||
                                            (size_transed > dptr_total_size_latch))) ? 1'b1 : err_sgl_data_length_overflow;

    assign sgl_analy_done_nxt = dptr_rd_state == DPTR_RD_IDLE  ?  1'b0 :
                                dptr_trans_state == DPTR_DATA_DESC_TRANS ? 1'b1 :
                                mode_latch[0] && |desc_cnt_in_seg && desc_cnt_in_seg == num_desc_current_seg && ~error_occur ? 1'b1:
                                sgl_analy_done;


    assign error_check_en_nxt = (cfg_valid && cfg_ack) ? 1'b1 : (error_occur && error_ack) || fetch_done_out ? 1'b0 : error_check_en;
    assign err_axi_resp_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                              (amst_rd_dval & amst_rd_resp != 2'b0) ? 1'b1 : err_axi_resp;
    assign error_occur_nxt = (error_occur && error_ack) ? 1'b0 :
                             error_occur_mptr |
                             err_axi_resp_nxt |
                             err_prp_offset_nxt |
                             err_sgl_desc_type_nxt | err_sgl_seg_desc_addr_nxt | err_sgl_seg_desc_length_nxt | err_sgl_length_overlap_nxt | err_sgl_granul_nxt |
                             err_sgl_last_seg_desc_nxt | err_sgl_seg_desc_location_nxt | err_sgl_data_length_insuff_nxt | err_sgl_data_length_overflow_nxt |
                             err_cmb_cdpcils_nxt | err_cmb_lists_nxt | err_cmb_cdpmls_nxt | err_cmb_wds_nxt | err_cmb_rds_nxt | err_cmb_cdmmms_nxt |
                             err_pmr_wds_nxt | err_pmr_rds_nxt;

    assign error_inf = {err_pmr_rds,err_pmr_wds,
                        err_cmb_lists,err_cmb_rds,err_cmb_wds,err_cmb_cdpmls,err_cmb_cdpcils,err_cmb_cdmmms,
                        error_inf_mptr[9:0],
                        err_sgl_data_length_overflow,err_sgl_data_length_insuff,err_sgl_seg_desc_location,err_sgl_last_seg_desc,
                        err_sgl_granul,err_sgl_length_overlap,err_sgl_seg_desc_length,err_sgl_seg_desc_addr,err_sgl_desc_type,err_prp_offset,err_axi_resp};

    arb_rr_2req  arb_rr_inst (
        .clk       (clk         ),
        .rst_n     (rst_n       ),
        .req0      (dptr_rd_req ),
        .req1      (mptr_rd_req ),
        .re_arb    (re_arb      ),
        .out_grant (rd_req_grant)
    );
    assign re_arb_nxt        = (amst_rd_req && amst_rd_ack);
    assign amst_rd_req_nxt   = amst_rd_req & amst_rd_ack ? 1'b0 : (dptr_rd_req || mptr_rd_req) && ~re_arb ? 1'b1 : amst_rd_req;
    assign amst_rd_addr_nxt  = amst_rd_req_nxt ? ({64{~rd_req_grant}} & dptr_rd_addr) | ({64{rd_req_grant}} & mptr_rd_addr) : amst_rd_addr;
    assign amst_rd_size_nxt  = amst_rd_req_nxt ? ({13{~rd_req_grant}} & dptr_rd_size) | ({13{rd_req_grant}} & mptr_rd_size) : amst_rd_size;
    assign amst_rd_int_id_nxt = amst_rd_req_nxt ? ({20{~rd_req_grant}} & dptr_rd_int_id) | ({20{rd_req_grant}} & mptr_rd_int_id) : amst_rd_int_id;
    assign addr_is_cmb        = cmb_en && cmb_cmb_lists &&
                                (`NVMC_C1_RNG_JUDGE(ctrl_cmb_start_addr_latch,ctrl_cmb_end_addr_latch,amst_rd_addr_nxt,
                                                     {19'd0,amst_rd_size_nxt}) == 2'b10);
    assign amst_rd_aruser_nxt    = amst_rd_req_nxt ? {port_id_latch,1'b0,addr_is_cmb,ctrl_id_latch} : amst_rd_aruser;
    assign dptr_rd_ack           = amst_rd_ack & ~rd_req_grant;
    assign mptr_rd_ack           = amst_rd_ack & rd_req_grant;
    assign dptr_rd_dval          = amst_rd_dval && ~amst_rd_ret_id[0];

    assign dptr_sram_wr_en_d_nxt = dptr_sram_wr_en ? 1'b1 : 1'b0;
    assign dptr_sram_wr_en_pedge = dptr_sram_wr_en & ~ dptr_sram_wr_en_d;
    assign flush_nxt             = dptr_rd_state == DPTR_RD_IDLE;
    assign dptr_sram_rd_flag_nxt = dptr_trans_state == DPTR_TRANS_IDLE ? 1'b0 :dptr_sram_wr_en_pedge ? 1'b1 :dptr_sram_rd_en ? 1'b0 : dptr_sram_rd_flag;
    assign dptr_alg_num_qw_latch_nxt =   dptr_trans_state == DPTR_TRANS_IDLE ? 4'd0 :
                                                 dptr_sram_wr_en && dptr_alg_eop_out ? dptr_alg_num_qw :
                                                 dptr_sram_wr_en_pedge ?  4'd0 : dptr_alg_num_qw_latch;

    assign dptr_alg_num_qw_latch_clk_en = (dptr_trans_state == DPTR_TRANS_IDLE && dptr_alg_num_qw_latch != 4'd0) ||
                                          (dptr_sram_wr_en && dptr_alg_eop_out) || dptr_sram_wr_en_pedge;
    assign qword_cnt_nxt =   dptr_rd_state == DPTR_RD_IDLE ? 33'd0 :
                                  dptr_sram_wr_en_pedge ? {1'b0,qword_cnt} + {29'd0,dptr_alg_num_qw}- {29'd0,dptr_alg_num_qw_latch}:
                                  dptr_sram_wr_en ? {1'b0,qword_cnt} + {29'd0,dptr_alg_num_qw} :
                                 {1'b0,qword_cnt};

    assign qword_cnt_clk_en = (dptr_rd_state == DPTR_RD_IDLE && qword_cnt != 32'd0) || dptr_sram_wr_en;
    assign dptr_sram_wptr_nxt = dptr_rd_state == DPTR_RD_IDLE ? 8'd0 :
                                ((dptr_sram_wr_en && dptr_sram_wptr_inc) ? (dptr_sram_wptr == 7'd64 ? 8'd0 : {1'b0,dptr_sram_wptr} + 8'b1) : {1'b0,dptr_sram_wptr});

    assign dptr_sram_wptr_clk_en = (dptr_rd_state == DPTR_RD_IDLE && dptr_sram_wptr != 7'd0) || (dptr_sram_wr_en && dptr_sram_wptr_inc);
    assign dptr_sram_rd_en       = prp_sgl_get_from_sram & ((~mode_latch[0] && ~|prp_to_addr_cnt[2:0])|| (mode_latch[0] && ~|sgl_to_addr_cnt[1:0]) || dptr_sram_rd_flag);
    always@(*)begin
        dptr_sram_rptr_nxt = {1'b0,dptr_sram_rptr};
        if(dptr_trans_state == DPTR_TRANS_IDLE )
            dptr_sram_rptr_nxt = 8'd0;
        else if(prp_sgl_get_from_sram & ((~mode_latch[0] && ~|prp_to_addr_cnt[2:0])||(mode_latch[0] && ~|sgl_to_addr_cnt[1:0])))begin
            if(dptr_sram_rptr==7'd64)
                dptr_sram_rptr_nxt = 8'd0;
            else
                dptr_sram_rptr_nxt = {1'b0,dptr_sram_rptr} + 8'd1;
        end
    end

    assign dptr_sram_rptr_clk_en = (dptr_trans_state == DPTR_TRANS_IDLE && dptr_sram_rptr != 7'd0) ||
                                   (prp_sgl_get_from_sram & ((~mode_latch[0] && ~|prp_to_addr_cnt[2:0]) || (mode_latch[0] && ~|sgl_to_addr_cnt[1:0])));
    assign dptr_sram_wr_addr           = dptr_sram_wptr;
    assign dptr_sram_rd_addr           = (~mode_latch[0] && |prp_to_addr_cnt[2:0]) || (mode_latch[0] && |sgl_to_addr_cnt[1:0]) ? dptr_sram_rd_addr_latch :dptr_sram_rptr;
    assign dptr_sram_rd_addr_latch_nxt = dptr_sram_rd_en ? dptr_sram_rd_addr : dptr_sram_rd_addr_latch;
    assign dptr_alg_req                = dptr_rd_req && dptr_rd_ack;
    assign dptr_alg_eop                = amst_rd_dval && amst_rd_eop && ~amst_rd_ret_id[0];


    assign clk_dptr_fifo   = clk;
    assign rst_n_dptr_fifo = rst_n;
    assign flush_dptr_fifo = error_occur || (dptr_rd_state == DPTR_RD_IDLE);
    assign push_dptr_fifo  = dptr_fifo_wen && ~full_dptr_fifo && (data_block_split_flag[1:0] == 2'b0  || data_block_split_time) && (~data_size_done || ~mode_latch[0]);
    assign dptr_fifo_ready = (~dptr_fifo_wen || (data_block_split_flag[1:0] == 2'b0 && push_dptr_fifo) || (data_block_split_flag[1:0] != 2'b0 && ~data_block_split_time))
                             || data_size_done ;
    assign data_in_dptr_fifo = {last_to_dptr_fifo,addr_type_fifo_in,data_block_split_size[31:0],cur_address[63:0]};

    assign last_to_dptr_fifo     = last_block_to_dptr_fifo && arrive_block_size;
    assign data_block_split_over = push_dptr_fifo && arrive_block_size;
    assign data_block_split_time_nxt = flush_dptr_fifo ? 1'b0 :
                                       data_block_split_flag[1:0] != 2'b0 && data_block_split_over ? 1'b0 :
                                       data_block_split_flag_nxt[1:0] != 2'b0 ? 1'b1 : data_block_split_time;
    always@(*)begin
        data_block_split_size_sum_nxt = data_block_split_size_sum;
        if(flush_dptr_fifo)
            data_block_split_size_sum_nxt = 32'd0;
        else if(data_block_split_over)
            data_block_split_size_sum_nxt = 32'd0;
        else if(push_dptr_fifo)
            data_block_split_size_sum_nxt = cur_sum_size[31:0];
    end
    assign cmb_addr_find      = data_block_split_flag[1];
    assign cmb_pmr_start_addr = cmb_addr_find ? ctrl_cmb_start_addr_latch : ctrl_pmr_start_addr_latch;
    assign cmb_pmr_end_addr   = cmb_addr_find ? ctrl_cmb_end_addr_latch : ctrl_pmr_end_addr_latch;
    assign cur_address        = {1'b0,address_to_dptr_fifo} + {33'h0,data_block_split_size_sum};
    assign end_address        = {1'b0,address_to_dptr_fifo} + {33'h0,size_to_dptr_fifo} - 65'd1;
    assign cur_sum_size       = {1'b0,data_block_split_size_sum} + {1'b0,data_block_split_size[31:0]};
    assign arrive_block_size  = cur_sum_size[31:0] == size_to_dptr_fifo;


    always@(*)begin
        if(cur_address[63:0] < cmb_pmr_start_addr)begin
            split_sub_minuend = cmb_pmr_start_addr;
            split_add_carry   = 1'b0;
            split_no_host     = 1'b0;
        end else if(cur_address[63:0] > cmb_pmr_end_addr)begin
            split_sub_minuend = end_address[63:0];
            split_add_carry   = 1'b1;
            split_no_host     = 1'b0;
        end else if(end_address[63:0] <= cmb_pmr_end_addr)begin
            split_sub_minuend = end_address[63:0];
            split_add_carry   = 1'b1;
            split_no_host     = 1'b1;
        end else begin
            split_sub_minuend = cmb_pmr_end_addr;
            split_add_carry   = 1'b1;
            split_no_host     = 1'b1;
        end
    end
    assign data_block_split_size = (data_block_split_flag[1:0] != 2'b0) ?
        ({1'b0,split_sub_minuend} - {1'b0,cur_address[63:0]} + {64'd0, split_add_carry}) : {33'b0,size_to_dptr_fifo};
    assign no_host_flag          = (data_block_split_flag[1:0] != 2'b0) ? split_no_host : data_block_split_flag[2];
    assign addr_type_fifo_in [0] = no_host_flag && data_block_split_flag[3];
    assign addr_type_fifo_in [1] = no_host_flag && ~data_block_split_flag[3];

    assign space_valid   = ~empty_dptr_fifo;
    assign address       = data_out_dptr_fifo[63:0];
    assign size          = data_out_dptr_fifo[95:64];
    assign address_type  = data_out_dptr_fifo[97:96];
    assign last          = data_out_dptr_fifo[98];
    assign pop_dptr_fifo = space_valid & space_ready;


    assign mptr_fetch_start = fetch_start && mptr_enable_latch;
    assign mptr_fetch_stop  = (error_occur && ~error_occur_mptr) || fetch_stop_latch;

    nvmc_meta_sgl_fetch meta_sgl_fetch_inst (
    .clk                   (clk                      ),
    .rst_n                 (rst_n                    ),

    .cmb_en                (cmb_en                   ),
    .cmb_cmb_lists         (cmb_cmb_lists            ),
    .cmb_cmb_cdpmls        (cmb_cmb_cdpmls           ),
    .cmb_cdpcils           (cmb_cdpcils              ),
    .cmb_cdmmms            (cmb_cdmmms               ),
    .cmb_wds               (cmb_wds                  ),
    .cmb_rds               (cmb_rds                  ),
    .ctrl_cmb_start_addr   (ctrl_cmb_start_addr_latch),
    .ctrl_cmb_end_addr     (ctrl_cmb_end_addr_latch  ),

    .pmr_en                (pmr_en                   ),
    .pmr_rds               (pmr_rds                  ),
    .pmr_wds               (pmr_wds                  ),
    .ctrl_pmr_start_addr   (ctrl_pmr_start_addr_latch),
    .ctrl_pmr_end_addr     (ctrl_pmr_end_addr_latch  ),

    .lldts                 (lldts                    ),
    .sgl_dword_align       (sgl_dword_align          ),
    .mptr_dword_align      (mptr_dword_align         ),

    .mode_latch            (mode_latch[1]            ),
    .cmd_write_latch       (cmd_write_latch          ),
    .cmd_lct_latch         (cmd_lct_latch            ),
    .mptr_latch            (mptr_latch               ),
    .mptr_total_size_latch (mptr_total_size_latch    ),
    .mptr_fetch_start      (mptr_fetch_start         ),
    .mptr_fetch_stop       (mptr_fetch_stop          ),
    .mptr_fetch_idle       (mptr_fetch_idle          ),
    .mptr_fetch_done       (mptr_fetch_done          ),

    .mptr_in_cmb           (mptr_in_cmb_latch_nxt    ),
    .mptr_in_pmr           (mptr_in_pmr_latch_nxt    ),
    .meta_in_cmb_latch     (meta_in_cmb_latch        ),
    .meta_ptr_in_cmb_latch (meta_ptr_in_cmb_latch    ),

    .meta_address          (meta_address             ),
    .meta_size             (meta_size                ),
    .meta_address_type     (meta_address_type        ),
    .meta_last             (meta_last                ),
    .meta_space_valid      (meta_space_valid         ),
    .meta_space_ready      (meta_space_ready         ),

    .error_check_en        (error_check_en           ),
    .error_occur           (error_occur_mptr         ),
    .error_inf             (error_inf_mptr           ),
    .error_ack             (error_ack                ),

    .amst_rd_req           (amst_rd_req              ),
    .amst_rd_int_id         (amst_rd_int_id            ),
    .amst_rd_ack           (amst_rd_ack              ),

    .mptr_rd_req           (mptr_rd_req              ),
    .mptr_rd_addr          (mptr_rd_addr             ),
    .mptr_rd_size          (mptr_rd_size             ),
    .mptr_rd_int_id         (mptr_rd_int_id            ),
    .mptr_rd_ack           (mptr_rd_ack              ),

    .amst_rd_data          (amst_rd_data             ),
    .amst_rd_dval          (amst_rd_dval             ),
    .amst_rd_resp          (amst_rd_resp             ),
    .amst_rd_ret_id         (amst_rd_ret_id            ),
    .amst_rd_eop           (amst_rd_eop              ),
    .mptr_sram_wr_en       (mptr_sram_wr_en          ),
    .mptr_sram_wr_addr     (mptr_sram_wr_addr        ),
    .mptr_sram_wr_be       (mptr_sram_wr_be          ),
    .mptr_sram_wr_data     (mptr_sram_wr_data        ),
    .mptr_sram_rd_en       (mptr_sram_rd_en          ),
    .mptr_sram_rd_addr     (mptr_sram_rd_addr        ),
    .mptr_sram_rd_data     (mptr_sram_rd_data        )
  );

    nvmc_prp_sgl_fetch_aligner dptr_sram_aligner (
    .clk         (clk               ),
    .rstn        (rst_n             ),
    .flush       (flush             ),
    .req         (dptr_alg_req      ),
    .length_in   (dptr_rd_size[12:0]),
    .address_in  (dptr_rd_addr[5:0] ),
    .valid       (dptr_rd_dval      ),
    .eop         (dptr_alg_eop      ),
    .data        (amst_rd_data      ),
    .push_out    (dptr_sram_wr_en   ),
    .data_out    (dptr_sram_wr_data ),
    .data_out_be (dptr_sram_wr_be   ),
    .eop_out     (dptr_alg_eop_out  ),
    .num_qw      (dptr_alg_num_qw   ),
    .ptr_inc     (dptr_sram_wptr_inc)
    );

    nvmc_sync_fifo #(
    .WIDTH    (99),
    .DEPTH    (8 ),
    .DEPTHLOG (3 )
    ) dptr_fifo (
        .clk      (clk_dptr_fifo     ),
        .rst_n    (rst_n_dptr_fifo   ),
        .data_in  (data_in_dptr_fifo ),
        .data_out (data_out_dptr_fifo),
        .full     (full_dptr_fifo    ),
        .empty    (empty_dptr_fifo   ),
        .avail    (),
        .flush    (flush_dptr_fifo   ),
        .push     (push_dptr_fifo    ),
        .pop      (pop_dptr_fifo     )


    );




    always@(posedge clk or negedge rst_n) begin
        if(~rst_n) begin
            dptr_rd_state               <= 4'h0;
            dptr_trans_state            <= 4'h0;
            cfg_ack                     <= 1'h0;
            fetch_stop_latch            <= 1'b0;
            dptr_fifo_wen               <= 1'h0;
            amst_rd_req                 <= 1'h0;
            re_arb                      <= 1'b0;
            fetch_start                 <= 1'b0;
            num_4k_in_mp                <= 16'h0;
            error_check_en              <= 1'b0;
            error_occur                 <= 1'h0;
            err_prp_offset              <= 1'h0;
            err_axi_resp                <= 1'h0;
            err_cmb_cdpcils             <= 1'h0;
            err_cmb_cdpmls              <= 1'h0;
            err_cmb_lists               <= 1'h0;
            err_cmb_cdmmms              <= 1'h0;
            err_cmb_wds                 <= 1'h0;
            err_cmb_rds                 <= 1'h0;
            err_pmr_wds                 <= 1'h0;
            err_pmr_rds                 <= 1'h0;
            err_sgl_desc_type           <= 1'b0;
            err_sgl_seg_desc_addr       <= 1'b0;
            err_sgl_seg_desc_length     <= 1'b0;
            err_sgl_length_overlap      <= 1'b0;
            err_sgl_granul              <= 1'b0;
            err_sgl_last_seg_desc       <= 1'b0;
            err_sgl_seg_desc_location   <= 1'b0;
            err_sgl_data_length_insuff  <= 1'b0;
            err_sgl_data_length_overflow<= 1'b0;
            data_in_cmb_latch_flag      <= 1'b0;
            num_desc_current_seg        <= 28'd0;
            ptr_in_cmb_latch            <= 2'h0;
            ptr_in_cmb_latch_start      <= 1'h0;
            ptr_cmb_inf_check_d         <= 1'h0;
            data_cmb_inf_check          <= 1'h0;
            data_in_cmb_latch           <= 2'h0;
            data_pmr_inf_check          <= 1'h0;
            prp1_in_cmb_latch           <= 2'b0;
            prp2_in_cmb_latch           <= 2'b0;
            dptr_in_cmb_latch           <= 2'b0;
            mptr_in_cmb_latch           <= 2'b0;
            prp1_in_pmr_latch           <= 2'b0;
            prp2_in_pmr_latch           <= 2'b0;
            dptr_in_pmr_latch           <= 2'b0;
            mptr_in_pmr_latch           <= 2'b0;
            dptr_rd_req                 <= 1'h0;
            dptr_rd_wait_resp           <= 1'h0;
            dptr_rd_addr                <= 64'd0;
            flush                       <= 1'b0;
            prp_last_cnt                <= 25'd0;
            ptr_in_mps                  <= 1'b0;
            dptr_sram_rd_flag           <= 1'b0;
            dptr_sram_wr_en_d           <= 1'b0;
            dptr_sram_valid             <= 1'b0;
            sgl_seg_size_init           <= 1'd0;
            last_seg_or_seg_desc        <= 128'd0;
            last_seg_or_seg_desc_valid  <= 1'b0;
            last_seg_desc_received      <= 1'b0;
            prp_sgl_get_from_sram_valid <= 1'b0;
            data_size_done              <= 1'b0;
            sgl_analy_done              <= 1'b0;
            data_to_dma_done            <= 1'b0;
            fetch_done                  <= 1'b0;
            mptr_fetch_done_latch       <= 1'b0;
            data_block_split_flag       <= 4'b0;
            data_block_split_size_sum   <= 32'd0;
            data_block_split_time       <= 1'b0;
        end else begin
            dptr_rd_state               <= dptr_rd_state_nxt;
            dptr_trans_state            <= dptr_trans_state_nxt;
            cfg_ack                     <= cfg_ack_nxt;
            fetch_stop_latch            <= fetch_stop_latch_nxt;
            dptr_fifo_wen               <= dptr_fifo_wen_nxt;
            amst_rd_req                 <= amst_rd_req_nxt;
            re_arb                      <= re_arb_nxt;
            fetch_start                 <= fetch_start_nxt;
            num_4k_in_mp                <= num_4k_in_mp_nxt;
            error_check_en              <= error_check_en_nxt;
            error_occur                 <= error_occur_nxt;
            err_prp_offset              <= err_prp_offset_nxt;
            err_axi_resp                <= err_axi_resp_nxt;
            err_cmb_cdpcils             <= err_cmb_cdpcils_nxt;
            err_cmb_cdpmls              <= err_cmb_cdpmls_nxt;
            err_cmb_lists               <= err_cmb_lists_nxt;
            err_cmb_cdmmms              <= err_cmb_cdmmms_nxt;
            err_cmb_wds                 <= err_cmb_wds_nxt;
            err_cmb_rds                 <= err_cmb_rds_nxt;
            err_pmr_wds                 <= err_pmr_wds_nxt;
            err_pmr_rds                 <= err_pmr_rds_nxt;
            err_sgl_desc_type           <= err_sgl_desc_type_nxt;
            err_sgl_seg_desc_addr       <= err_sgl_seg_desc_addr_nxt;
            err_sgl_seg_desc_length     <= err_sgl_seg_desc_length_nxt;
            err_sgl_length_overlap      <= err_sgl_length_overlap_nxt;
            err_sgl_granul              <= err_sgl_granul_nxt;
            err_sgl_last_seg_desc       <= err_sgl_last_seg_desc_nxt;
            err_sgl_seg_desc_location   <= err_sgl_seg_desc_location_nxt;
            err_sgl_data_length_insuff  <= err_sgl_data_length_insuff_nxt;
            data_in_cmb_latch_flag      <= data_in_cmb_latch_flag_nxt;
            err_sgl_data_length_overflow<= err_sgl_data_length_overflow_nxt;
            num_desc_current_seg        <= num_desc_current_seg_nxt;
            ptr_in_cmb_latch            <= ptr_in_cmb_latch_nxt;
            ptr_in_cmb_latch_start      <= ptr_in_cmb_latch_start_nxt;
            ptr_cmb_inf_check_d         <= ptr_cmb_inf_check_d_nxt;
            data_cmb_inf_check          <= data_cmb_inf_check_nxt;
            data_in_cmb_latch           <= data_in_cmb_latch_nxt;
            data_pmr_inf_check          <= data_pmr_inf_check_nxt;
            prp1_in_cmb_latch           <= prp1_in_cmb_latch_nxt;
            prp2_in_cmb_latch           <= prp2_in_cmb_latch_nxt;
            dptr_in_cmb_latch           <= dptr_in_cmb_latch_nxt;
            mptr_in_cmb_latch           <= mptr_in_cmb_latch_nxt;
            prp1_in_pmr_latch           <= prp1_in_pmr_latch_nxt;
            prp2_in_pmr_latch           <= prp2_in_pmr_latch_nxt;
            dptr_in_pmr_latch           <= dptr_in_pmr_latch_nxt;
            mptr_in_pmr_latch           <= mptr_in_pmr_latch_nxt;
            dptr_rd_req                 <= dptr_rd_req_nxt;
            dptr_rd_wait_resp           <= dptr_rd_wait_resp_nxt;
            dptr_rd_addr                <= dptr_rd_addr_nxt[63:0];
            flush                       <= flush_nxt;
            prp_last_cnt                <= prp_last_cnt_nxt[24:0];
            ptr_in_mps                  <= ptr_in_mps_nxt;
            dptr_sram_rd_flag           <= dptr_sram_rd_flag_nxt;
            dptr_sram_wr_en_d           <= dptr_sram_wr_en_d_nxt;
            dptr_sram_valid             <= dptr_sram_valid_nxt;
            sgl_seg_size_init           <= sgl_seg_size_init_nxt;
            last_seg_or_seg_desc        <= last_seg_or_seg_desc_nxt;
            last_seg_or_seg_desc_valid  <= last_seg_or_seg_desc_valid_nxt;
            last_seg_desc_received      <= last_seg_desc_received_nxt;
            prp_sgl_get_from_sram_valid <= prp_sgl_get_from_sram_valid_nxt;
            data_size_done              <= data_size_done_nxt;
            sgl_analy_done              <= sgl_analy_done_nxt;
            data_to_dma_done            <= data_to_dma_done_nxt;
            fetch_done                  <= fetch_done_nxt;
            mptr_fetch_done_latch       <= mptr_fetch_done_letch_nxt;
            data_block_split_flag       <= data_block_split_flag_nxt;
            data_block_split_size_sum   <= data_block_split_size_sum_nxt[31:0];
            data_block_split_time       <= data_block_split_time_nxt;
        end
    end


    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            num_4k_count                <= 16'h0;
        else if(num_4k_count_clk_en)
            num_4k_count                <= num_4k_count_nxt[15:0];
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            num_fetch_req_prp           <= 20'd0;
        else if(num_fetch_req_prp_clk_en)
            num_fetch_req_prp           <= num_fetch_req_prp_nxt[19:0];
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            prp_to_addr_cnt             <= 20'h0;
        else if(prp_to_addr_cnt_clk_en)
            prp_to_addr_cnt             <= prp_to_addr_cnt_nxt[19:0];
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            desc_cnt_in_seg             <= 28'd0;
        else if(desc_cnt_in_seg_clk_en)
            desc_cnt_in_seg             <= desc_cnt_in_seg_nxt[27:0];
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            size_transed                <= 32'd0;
        else if(size_transed_clk_en)
            size_transed                <= size_transed_nxt[31:0];
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            dptr_bytes_cnt              <= 32'h0;
        else if(dptr_bytes_cnt_clk_en)
            dptr_bytes_cnt              <= dptr_bytes_cnt_nxt[31:0];
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            dptr_sram_wptr              <= 7'h0;
        else if(dptr_sram_wptr_clk_en)
            dptr_sram_wptr              <= dptr_sram_wptr_nxt[6:0];
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            dptr_sram_rptr              <= 7'h0;
        else if(dptr_sram_rptr_clk_en)
            dptr_sram_rptr              <= dptr_sram_rptr_nxt[6:0];
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            dptr_alg_num_qw_latch       <= 4'd0;
        else if(dptr_alg_num_qw_latch_clk_en)
            dptr_alg_num_qw_latch       <= dptr_alg_num_qw_latch_nxt;
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            sgl_to_addr_cnt             <= 32'd0;
        else if(sgl_to_addr_cnt_clk_en)
            sgl_to_addr_cnt             <= sgl_to_addr_cnt_nxt[31:0];
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            qword_cnt                   <= 32'd0;
        else if(qword_cnt_clk_en)
            qword_cnt                   <= qword_cnt_nxt[31:0];
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            size_in_seg_cnt             <= 32'd0;
        else if(size_in_seg_cnt_clk_en)
            size_in_seg_cnt             <= size_in_seg_cnt_nxt[31:0];
    end
    always@(posedge clk ) begin
       address_to_dptr_fifo        <= address_to_dptr_fifo_nxt;
       size_to_dptr_fifo           <= size_to_dptr_fifo_nxt;
       last_block_to_dptr_fifo     <= last_block_to_dptr_fifo_nxt;
       amst_rd_addr                <= amst_rd_addr_nxt;
       amst_rd_size                <= amst_rd_size_nxt;
       amst_rd_int_id               <= amst_rd_int_id_nxt;
       amst_rd_aruser              <= amst_rd_aruser_nxt;
       port_id_latch               <= port_id_latch_nxt;
       ctrl_id_latch               <= ctrl_id_latch_nxt;
       cmd_write_latch             <= cmd_write_latch_nxt;
       mode_latch                  <= mode_latch_nxt;
       cmd_lct_latch               <= cmd_lct_latch_nxt;
       dptr_latch                  <= dptr_latch_nxt;
       dptr_total_size_latch       <= dptr_total_size_latch_nxt;
       mptr_enable_latch           <= mptr_enable_latch_nxt;
       mptr_latch                  <= mptr_latch_nxt;
       mptr_total_size_latch       <= mptr_total_size_latch_nxt;
       ctrl_mps_latch              <= ctrl_mps_latch_nxt;
       ctrl_cmb_start_addr_latch   <= ctrl_cmb_start_addr_latch_nxt;
       ctrl_cmb_end_addr_latch     <= ctrl_cmb_end_addr_latch_nxt;
       ctrl_cmb_inf_latch          <= ctrl_cmb_inf_latch_nxt;
       ctrl_pmr_start_addr_latch   <= ctrl_pmr_start_addr_latch_nxt;
       ctrl_pmr_end_addr_latch     <= ctrl_pmr_end_addr_latch_nxt;
       ctrl_pmr_inf_latch          <= ctrl_pmr_inf_latch_nxt;
       ctrl_nvme_sgls_latch        <= ctrl_nvme_sgls_latch_nxt;
       dptr_rd_addr_latch          <= dptr_rd_addr_latch_nxt;
       dptr_rd_size                <= dptr_rd_size_nxt[12:0];
       dptr_rd_size_latch          <= dptr_rd_size_latch_nxt;
       dptr_rd_int_id               <= dptr_rd_int_id_nxt;
       dptr_sram_rd_addr_latch     <= dptr_sram_rd_addr_latch_nxt;
    end
endmodule
