module nvmc_meta_sgl_fetch(
    input              clk,
    input              rst_n,

    input              cmb_en,
    input              cmb_cmb_lists,
    input              cmb_cmb_cdpmls,
    input              cmb_cdpcils,
    input              cmb_cdmmms,
    input              cmb_wds,
    input              cmb_rds,
    input      [63:0]  ctrl_cmb_start_addr,
    input      [63:0]  ctrl_cmb_end_addr,
    input              pmr_en,
    input              pmr_wds,
    input              pmr_rds,
    input      [63:0]  ctrl_pmr_start_addr,
    input      [63:0]  ctrl_pmr_end_addr,

    input              lldts,
    input              sgl_dword_align,
    input              mptr_dword_align,

    input              mode_latch,
    input              cmd_write_latch,
    input              cmd_lct_latch,
    input      [63:0]  mptr_latch,
    input      [31:0]  mptr_total_size_latch,
    input              mptr_fetch_start,
    input              mptr_fetch_stop,
    output             mptr_fetch_idle,
    output             mptr_fetch_done,

    input      [1:0]   mptr_in_cmb,
    input      [1:0]   mptr_in_pmr,
    output     [1:0]   meta_in_cmb_latch,
    output     [1:0]   meta_ptr_in_cmb_latch,

    output     [63:0]  meta_address,
    output     [31:0]  meta_size,
    output     [1:0]   meta_address_type,
    output             meta_last,
    output             meta_space_valid,
    input              meta_space_ready,

    input              error_check_en,
    output reg         error_occur,
    output     [17:0]  error_inf,
    input              error_ack,

    input              amst_rd_req,
    input      [19:0]  amst_rd_int_id,
    input              amst_rd_ack,

    output reg         mptr_rd_req,
    output reg [63:0]  mptr_rd_addr,
    output reg [12:0]  mptr_rd_size,
    output reg [19:0]  mptr_rd_int_id,
    input              mptr_rd_ack,

    input      [511:0] amst_rd_data,
    input              amst_rd_dval,
    input      [1:0]   amst_rd_resp,
    input      [19:0]  amst_rd_ret_id,
    input              amst_rd_eop,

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

    localparam MPTR_RD_IDLE         = 4'h0;
    localparam SGL_START            = 4'h1;
    localparam SGL_READ             = 4'h2;
    localparam SGL_WAIT             = 4'h3;
    localparam SGL_ANALY            = 4'h4;
    localparam MPTR_RD_CMB_JUDGE    = 4'h5;
    localparam MPTR_RD_ERR          = 4'h6;
    localparam MPTR_RD_DONE         = 4'h7;

    localparam MPTR_TRANS_IDLE      = 4'h0;
    localparam MPTR_ADDR_CONTI      = 4'h1;
    localparam MPTR_DATA_DESC_TRANS = 4'h2;
    localparam SGL_TRANS            = 4'h3;
    localparam MPTR_TRANS_ERR       = 4'h4;

    reg  [3:0]   mptr_rd_state;
    reg  [3:0]   mptr_rd_state_nxt;
    reg  [3:0]   mptr_trans_state;
    reg  [3:0]   mptr_trans_state_nxt;

    wire [63:0]  meta_address_nxt;
    wire [31:0]  meta_size_nxt;
    wire         meta_last_nxt;
    wire         meta_space_valid_nxt;
    wire         error_occur_nxt;

    wire         flush_nxt;
    reg          flush;
    wire         sgl_analy_done_nxt;
    reg          sgl_analy_done;
    wire         data_size_done_nxt;
    reg          data_size_done;
    wire         data_to_dma_done_nxt;
    reg          data_to_dma_done;


    wire sgl_get_from_sram;
    wire         sgl_get_from_sram_valid_nxt;
    reg          sgl_get_from_sram_valid;


    wire [33:0]  num_valid_qword_mptr_sram;
    wire [32:0]  sgl_to_addr_cnt_nxt;
    reg  [31:0]  sgl_to_addr_cnt;
    wire [3:0]   sgl_type;
    wire [3:0]   sgl_subtype;
    wire [31:0]  sgl_seg_size;
    wire [32:0]  sgl_seg_size_minus_qword;
    wire [63:0]  sgl_addr;
    wire         sgl_seg_size_init_nxt;
    reg          sgl_seg_size_init;
    wire [32:0]  qword_cnt_nxt;
    reg  [31:0]  qword_cnt;
    wire [127:0] last_seg_or_seg_desc_find;
    wire [127:0] last_seg_or_seg_desc_nxt;
    reg  [127:0] last_seg_or_seg_desc;
    wire         last_seg_or_seg_desc_valid_nxt;
    reg          last_seg_or_seg_desc_valid;
    wire         last_desc_in_seg;
    wire [32:0]  size_in_seg_cnt_nxt;
    reg  [31:0]  size_in_seg_cnt;
    wire [32:0]  size_in_seg_remain;
    wire [36:0]  size_in_sram_remain;
    wire [12:0]  size_in_4k_remain;


    wire [27:0]  num_desc_current_seg_nxt;
    reg  [27:0]  num_desc_current_seg;
    wire         last_seg_desc_received_nxt;
    reg          last_seg_desc_received;
    wire [28:0]  desc_cnt_in_seg_nxt;
    reg  [27:0]  desc_cnt_in_seg;
    wire [32:0]  size_transed_nxt;
    reg  [31:0]  size_transed;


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
    wire         err_cmb;

    wire         err_pmr_wds_nxt;
    reg          err_pmr_wds;
    wire         err_pmr_rds_nxt;
    reg          err_pmr_rds;

    wire         mptr_dword_align_err;
    reg          err_mptr_dword_align;
    wire         err_mptr_dword_align_nxt;

    wire [1:0]   ptr_in_cmb;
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
    wire         sgl_type_is_seg_or_last;
    wire         sgl_type_is_seg;
    wire         sgl_type_is_last;
    wire         sgl_type_is_data_desc;
    wire         cmb_info_check;
    reg          data_cmb_inf_check;
    reg  [1:0]   data_in_cmb_latch;
    reg          data_in_cmb_latch_flag;

    wire         data_pmr_inf_check_nxt;
    wire [1:0]   data_in_pmr;
    reg          data_pmr_inf_check;

    wire         mptr_rd_req_nxt;
    wire         mptr_rd_wait_resp_nxt;
    wire [64:0]  mptr_rd_addr_nxt;
    wire [63:0]  mptr_rd_addr_latch_nxt;
    wire [12:0]  mptr_rd_size_nxt;
    wire [12:0]  mptr_rd_size_latch_nxt;
    wire [64:0]  mptr_rd_end_addr;
    wire [19:0]  mptr_rd_int_id_nxt;
    reg          mptr_rd_wait_resp;
    reg  [63:0]  mptr_rd_addr_latch;
    reg  [12:0]  mptr_rd_size_latch;
    wire         mptr_rd_dval;


    reg  [6:0]   mptr_sram_wptr;
    wire         mptr_sram_wr_en_d_nxt;
    reg          mptr_sram_wr_en_d;
    wire         mptr_sram_wr_en_pedge;
    wire         mptr_alg_eop_out;
    wire         mptr_sram_wptr_inc;
    wire [3:0]   mptr_alg_num_qw;
    wire [3:0]   mptr_alg_num_qw_latch_nxt;
    reg  [3:0]   mptr_alg_num_qw_latch;
    wire         mptr_alg_req;
    wire         mptr_alg_eop;

    wire [7:0]   mptr_sram_wptr_nxt;
    reg  [6:0]   mptr_sram_rptr;
    wire [6:0]   mptr_sram_rd_addr_latch_nxt;
    reg  [6:0]   mptr_sram_rd_addr_latch;
    wire [7:0]   mptr_sram_rptr_nxt;
    wire         mptr_sram_rd_flag_nxt;
    reg          mptr_sram_rd_flag;
    wire         mptr_sram_valid_nxt;
    reg          mptr_sram_valid;
    wire [63:0]  mptr_sram_valid_addr;
    wire [31:0]  mptr_sram_valid_size;
    wire         mptr_sram_ready;


    wire         size_in_seg_cnt_clk_en;
    wire         sgl_to_addr_cnt_clk_en;
    wire         size_transed_clk_en;
    wire         desc_cnt_in_seg_clk_en;
    wire         mptr_alg_num_qw_latch_clk_en;
    wire         qword_cnt_clk_en;
    wire         mptr_sram_wptr_clk_en;
    wire         mptr_sram_rptr_clk_en;
    wire         mptr_sram_rd_addr_latch_clk_en;


    wire         clk_mptr_fifo;
    wire         rst_n_mptr_fifo;
    wire         push_mptr_fifo;
    wire         pop_mptr_fifo;
    wire         flush_mptr_fifo;
    wire [98:0]  data_in_mptr_fifo;
    wire [98:0]  data_out_mptr_fifo;
    wire         empty_mptr_fifo;
    wire         full_mptr_fifo;
    wire         mptr_fifo_ready;
    wire [63:0]  sgl_trans_addr;
    wire [31:0]  sgl_trans_size;
    wire [3:0]   sgl_trans_type;
    wire [3:0]   sgl_trans_subtype;
    reg  [63:0]  address_to_mptr_fifo;
    wire [63:0]  address_to_mptr_fifo_nxt;
    wire [31:0]  size_to_mptr_fifo_nxt;
    reg  [31:0]  size_to_mptr_fifo;
    wire         last_block_to_mptr_fifo_nxt;
    reg          last_block_to_mptr_fifo;
    wire mptr_fifo_wen_nxt;
    reg          mptr_fifo_wen;


    reg  [3:0]   data_block_split_flag;
    wire [3:0]   data_block_split_flag_nxt;
    reg  [31:0]  data_block_split_size_sum;
    wire [31:0]  data_block_split_size_sum_nxt;
    reg          data_block_split_time;
    wire         data_block_split_time_nxt;
    wire         data_block_split_over;
    wire         last_to_mptr_fifo;
    reg  [64:0]  data_block_split_size;
    wire         no_host_flag;
    wire [1:0]   addr_type_fifo_in;
    wire [63:0]  split_sub_minuend;
    wire split_add_carry;
    wire split_no_host;
    wire [64:0]  cur_address;
    wire [64:0]  end_address;
    wire [32:0]  cur_sum_size;
    wire         arrive_block_size;
    wire         cmb_addr_find;
    wire [63:0]  cmb_pmr_start_addr;
    wire [63:0]  cmb_pmr_end_addr;

    wire         jump_mptr_addr_conti;

    assign mptr_fetch_idle = mptr_rd_state == MPTR_RD_IDLE && mptr_trans_state == MPTR_TRANS_IDLE;
    always@(*)begin
        mptr_rd_state_nxt = mptr_rd_state;
        case(mptr_rd_state)
            MPTR_RD_IDLE: begin
                if(mptr_fetch_start && mode_latch)
                    mptr_rd_state_nxt = SGL_START;
                else if(mptr_fetch_start && ~mode_latch)
                    mptr_rd_state_nxt = MPTR_RD_DONE;
            end
            SGL_START:begin
                if(cmb_en)
                    mptr_rd_state_nxt = MPTR_RD_CMB_JUDGE;
                else
                    mptr_rd_state_nxt = SGL_READ;
            end
            SGL_READ:begin
                if(mptr_fetch_stop)
                    mptr_rd_state_nxt = MPTR_RD_DONE;
                else if(error_occur)
                    mptr_rd_state_nxt = MPTR_RD_ERR;
                else if(mptr_rd_req & mptr_rd_ack)
                    mptr_rd_state_nxt =SGL_WAIT;
            end
            SGL_WAIT:begin
                if(mptr_fetch_stop)
                    mptr_rd_state_nxt = MPTR_RD_DONE;
                else if(error_occur)
                    mptr_rd_state_nxt = MPTR_RD_ERR;
                else if(mptr_alg_eop_out)
                    mptr_rd_state_nxt = SGL_ANALY;
            end
            SGL_ANALY:begin
                if(mptr_fetch_stop)
                    mptr_rd_state_nxt = MPTR_RD_DONE;
                else if(error_occur)
                    mptr_rd_state_nxt = MPTR_RD_ERR;
                else if(last_desc_in_seg && sgl_type_is_data_desc )
                    mptr_rd_state_nxt = MPTR_RD_DONE;
                else
                    mptr_rd_state_nxt = SGL_READ;
            end
            MPTR_RD_CMB_JUDGE : begin
                if(mptr_fetch_stop)
                    mptr_rd_state_nxt = MPTR_RD_DONE;
                else if( error_occur)
                    mptr_rd_state_nxt = MPTR_RD_ERR;
                else if(ptr_cmb_inf_check_d & err_cmb)
                    mptr_rd_state_nxt = MPTR_RD_ERR;
                else if(ptr_cmb_inf_check_d)
                    mptr_rd_state_nxt = SGL_READ;
            end
            MPTR_RD_ERR:begin
                if(mptr_fetch_stop)
                    mptr_rd_state_nxt = MPTR_RD_DONE;
                else if(error_ack)
                    mptr_rd_state_nxt = MPTR_RD_DONE;
                else if(~error_occur)
                    mptr_rd_state_nxt = MPTR_RD_DONE;
            end
            MPTR_RD_DONE:begin
                if(mptr_trans_state == MPTR_TRANS_IDLE && ~mptr_rd_req && ~(amst_rd_req && amst_rd_int_id[0]) && ~mptr_rd_wait_resp )
                    mptr_rd_state_nxt = MPTR_RD_IDLE;
            end
            default: mptr_rd_state_nxt = MPTR_RD_IDLE;
        endcase
    end

    assign mptr_fetch_done = (mode_latch && sgl_analy_done && data_to_dma_done) || (~mode_latch && data_to_dma_done);




    wire [3:0]  nvmc_find_nq   = mptr_alg_num_qw;
    wire [3:0]  nvmc_find_idx  = nvmc_find_nq - 4'd1;
    wire [8:0]  nvmc_find_lo   = {nvmc_find_idx[2:0], 6'b0};
    wire [8:0]  nvmc_find_hi   = (nvmc_find_idx[2:0] == 3'd0) ? 9'd0 : ({nvmc_find_idx[2:0], 6'b0} - 9'd64);
    wire        nvmc_find_vld  = (nvmc_find_nq != 4'd0) && (nvmc_find_nq <= 4'd8);
    wire        nvmc_find_one  = (nvmc_find_nq == 4'd1);
    wire [127:0] nvmc_find_win = mptr_sram_wr_data[nvmc_find_hi +: 128];
    wire [63:0]  nvmc_find_qw  = mptr_sram_wr_data[nvmc_find_lo +: 64];
    wire        nvmc_find_hi_ev = (mptr_rd_state == SGL_WAIT) && mptr_sram_wr_en &&
                                  (size_in_seg_cnt_nxt[31:0] == sgl_seg_size);
    wire        nvmc_find_lo_ev = (mptr_rd_state == SGL_WAIT) && mptr_sram_wr_en &&
                                  (size_in_seg_cnt_nxt[31:0] == sgl_seg_size_minus_qword[31:0]);
    wire [127:0] nvmc_find_hi_v = nvmc_find_one  ? {mptr_sram_wr_data[63:0], last_seg_or_seg_desc[63:0]} :
                                  nvmc_find_vld  ? nvmc_find_win : last_seg_or_seg_desc;
    assign last_seg_or_seg_desc_find = nvmc_find_hi_ev ? nvmc_find_hi_v :
                                       nvmc_find_lo_ev ? {last_seg_or_seg_desc[127:64],
                                                          (nvmc_find_vld ? nvmc_find_qw : last_seg_or_seg_desc[63:0])} :
                                       last_seg_or_seg_desc;
    assign sgl_seg_size_init_nxt          = (mptr_rd_state == SGL_WAIT && mptr_sram_wr_en && size_in_seg_cnt_nxt[31:0]== sgl_seg_size) ? 1'b1 : 1'b0;
    assign last_seg_or_seg_desc_nxt       = mptr_rd_state == SGL_START ? {4'h2,4'h0,24'h0,32'd16,mptr_latch} : last_seg_or_seg_desc_find;
    assign last_seg_or_seg_desc_valid_nxt = (mptr_rd_state == MPTR_RD_DONE || (error_occur && error_ack)) ? 1'b0 : mptr_rd_state == SGL_START ? 1'b1 : last_seg_or_seg_desc_valid;
    assign sgl_seg_size                   = last_seg_or_seg_desc[95:64];
    assign sgl_seg_size_minus_qword       = {1'b0,sgl_seg_size} - 33'd8;
    assign sgl_type                       = last_seg_or_seg_desc[127:124];
    assign sgl_subtype                    = last_seg_or_seg_desc[123:120];
    assign sgl_addr                       = last_seg_or_seg_desc[63:0];
    assign last_desc_in_seg               = ~|size_in_seg_cnt_nxt[31:0];

    assign size_in_seg_remain  = ~|size_in_seg_cnt_nxt ? {1'b0,sgl_seg_size} : {1'b0,sgl_seg_size} - {1'b0,size_in_seg_cnt};
    assign size_in_sram_remain = 37'd512 - {2'b0,qword_cnt,3'd0} + {1'b0,sgl_to_addr_cnt,1'b0,3'b0};
    assign size_in_4k_remain   = 13'd4096 - {1'b0,mptr_rd_addr[11:0]};
    assign size_in_seg_cnt_nxt = mptr_rd_state == MPTR_RD_IDLE ? 33'd0 :
                                 (mode_latch && mptr_sram_wr_en_pedge) ? {1'b0,size_in_seg_cnt} + {26'd0,mptr_alg_num_qw,3'b0}- {26'd0,mptr_alg_num_qw_latch,3'b0}:
                                 (mode_latch && mptr_sram_wr_en) ? {1'b0,size_in_seg_cnt} + {26'd0,mptr_alg_num_qw,3'b0} :
                                 sgl_seg_size_init ? 33'd0 :
                                 {1'b0,size_in_seg_cnt};

    assign size_in_seg_cnt_clk_en        = (mptr_rd_state == MPTR_RD_IDLE && size_in_seg_cnt != 32'd0) || (mode_latch && mptr_sram_wr_en) || sgl_seg_size_init;
    assign sgl_trans_type_is_seg_or_last = (sgl_trans_type == DESC_SEG || sgl_trans_type == DESC_LAST_SEG);
    assign sgl_trans_type_is_seg         = sgl_trans_type == DESC_SEG;
    assign sgl_trans_type_is_last        = sgl_trans_type == DESC_LAST_SEG;
    assign sgl_trans_type_is_data_desc   = sgl_trans_type == DESC_DATA;
    assign sgl_type_is_seg_or_last       = (sgl_type == DESC_SEG || sgl_type == DESC_LAST_SEG);
    assign sgl_type_is_seg               = sgl_type == DESC_SEG;
    assign sgl_type_is_last              = sgl_type == DESC_LAST_SEG;
    assign sgl_type_is_data_desc         = sgl_type == DESC_DATA;

    assign mptr_rd_req_nxt = ((mptr_rd_req & mptr_rd_ack) || error_occur_nxt || mptr_fetch_stop) ? 1'b0:
                             (mptr_rd_state == SGL_READ && size_in_sram_remain[12:3] >= 10'd63 && ~error_occur_nxt) ? 1'b1 :
                             mptr_rd_req;
    assign mptr_rd_wait_resp_nxt = mptr_alg_eop_out ? 1'b0 : amst_rd_req && amst_rd_ack && amst_rd_int_id[0] ? 1'b1 : mptr_rd_wait_resp;

    assign mptr_rd_addr_nxt = (mptr_rd_state == SGL_START) ? {1'b0, mptr_latch[63:0]} :
                              (mptr_rd_state == SGL_ANALY && last_desc_in_seg) ? {1'b0, sgl_addr} :
                              (mptr_rd_state == SGL_ANALY) ? {1'b0, mptr_rd_end_addr[63:0]} : {1'b0, mptr_rd_addr};
    assign mptr_rd_addr_latch_nxt = (mptr_rd_req & mptr_rd_ack) ? mptr_rd_addr : mptr_rd_addr_latch;

    wire [28:0] nvmc_min_seg_qw  = size_in_seg_remain[31:3];
    wire [28:0] nvmc_min_sram_qw = size_in_sram_remain[31:3];
    wire [28:0] nvmc_min_4k_qw   = {19'd0, size_in_4k_remain[12:3]};
    wire [28:0] nvmc_min_sram_4k = (nvmc_min_sram_qw > nvmc_min_4k_qw) ? nvmc_min_4k_qw : nvmc_min_sram_qw;
    wire [28:0] nvmc_min_all     = (nvmc_min_seg_qw <= nvmc_min_sram_qw && nvmc_min_seg_qw <= nvmc_min_4k_qw) ? nvmc_min_seg_qw :
                                   (nvmc_min_sram_qw <= nvmc_min_seg_qw && nvmc_min_sram_qw <= nvmc_min_4k_qw) ? nvmc_min_sram_qw :
                                   nvmc_min_4k_qw;
    wire [28:0] nvmc_min_pick    = (|nvmc_min_seg_qw[28:10]) ? nvmc_min_sram_4k : nvmc_min_all;
    wire [12:0] nvmc_min_size    = {nvmc_min_pick[9:0], 3'b0};
    assign mptr_rd_end_addr       = {1'b0,mptr_rd_addr_latch} + {52'd0,mptr_rd_size_latch};


    assign mptr_rd_size_nxt = (mode_latch && mptr_rd_req_nxt && ~mptr_rd_req) ? nvmc_min_size : mptr_rd_size;
    assign mptr_rd_size_latch_nxt = (mptr_rd_req & mptr_rd_ack) ? mptr_rd_size : mptr_rd_size_latch;
    assign mptr_rd_int_id_nxt      = mptr_rd_req_nxt ? {19'b0,1'b1} : mptr_rd_int_id;



    assign ptr_cmb_inf_check       = mptr_rd_state == MPTR_RD_CMB_JUDGE && ~mptr_fetch_stop && ~error_occur && ~ptr_cmb_inf_check_d;
    assign ptr_cmb_inf_check_d_nxt = ptr_cmb_inf_check ? 1'b1 : 1'b0;

    assign ptr_addr = ({64{sgl_get_from_sram_valid}} & sgl_trans_addr) |
                      ({64{mptr_rd_state == MPTR_RD_CMB_JUDGE}} & mptr_rd_addr);
    assign ptr_size = ({32{mptr_rd_state == MPTR_RD_CMB_JUDGE}} & sgl_seg_size) |
                      ({32{sgl_get_from_sram_valid && sgl_trans_type_is_seg_or_last}} & sgl_trans_size);

    wire [65:0] nvmc_ptr_end = {2'b0, ptr_addr} + {34'd0, ptr_size} - 66'd1;
    wire        nvmc_ptr_in  = ptr_size != 32'd0;
    wire        nvmc_ptr_out = (nvmc_ptr_end[63:0] < ctrl_cmb_start_addr) || (ptr_addr > ctrl_cmb_end_addr);
    wire        nvmc_ptr_all = (ptr_addr >= ctrl_cmb_start_addr) && (nvmc_ptr_end[63:0] <= ctrl_cmb_end_addr);
    assign ptr_in_cmb = {2{cmb_en}} & {nvmc_ptr_in & ~nvmc_ptr_out,
                                      nvmc_ptr_out | (nvmc_ptr_in & ~nvmc_ptr_out & ~nvmc_ptr_all)};
    assign ptr_in_cmb_latch_start_nxt = mptr_rd_state == MPTR_RD_IDLE  ? 1'b0 : ptr_cmb_inf_check ? 1'b1 : ptr_in_cmb_latch_start;
    assign ptr_in_cmb_latch_nxt       = ( cmb_en && ~ptr_in_cmb_latch_start && ptr_cmb_inf_check) ? ptr_in_cmb : ptr_in_cmb_latch;
    assign meta_ptr_in_cmb_latch      = ptr_in_cmb_latch;
    assign cmb_info_check             = ptr_cmb_inf_check || (sgl_get_from_sram_valid && sgl_trans_type_is_seg_or_last);
    assign err_cmb_cdpcils_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                 (cmb_en && ~cmb_cdpcils && cmb_info_check
                                 && ((cmd_lct_latch ^ ptr_in_cmb[1]) || (&ptr_in_cmb))) ? 1'b1 : err_cmb_cdpcils;
    assign err_cmb_lists_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                               (cmb_en && ~cmb_cmb_lists && cmb_info_check
                               && ptr_in_cmb[1]) ? 1'b1 : err_cmb_lists;
    assign err_cmb_cdpmls_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                (cmb_en && ~cmb_cmb_cdpmls && cmb_info_check
                                && (&ptr_in_cmb ||(ptr_in_cmb_latch_start & (ptr_in_cmb_latch != ptr_in_cmb)))) ? 1'b1: err_cmb_cdpmls;
    assign err_cmb = err_cmb_cdpcils || err_cmb_cdpmls || err_cmb_lists;



    always@(*)begin
        mptr_trans_state_nxt = mptr_trans_state;
        case(mptr_trans_state)
            MPTR_TRANS_IDLE:begin
                if(error_occur)
                    mptr_trans_state_nxt = MPTR_TRANS_ERR;
                else if(mptr_rd_state == SGL_START)begin
                    mptr_trans_state_nxt = SGL_TRANS;
                end else if(mptr_fetch_start && ~mode_latch)
                    mptr_trans_state_nxt = MPTR_ADDR_CONTI;
            end
            MPTR_ADDR_CONTI:begin
                if(error_occur)
                    mptr_trans_state_nxt = MPTR_TRANS_ERR;
                else if(mptr_fifo_ready && data_to_dma_done)begin
                    mptr_trans_state_nxt = MPTR_TRANS_IDLE;
                end
            end
            SGL_TRANS:begin
                if(error_occur)
                    mptr_trans_state_nxt = MPTR_TRANS_ERR;
                else if((sgl_analy_done && data_to_dma_done) || mptr_fetch_stop)
                    mptr_trans_state_nxt = MPTR_TRANS_IDLE;
            end
            MPTR_TRANS_ERR:begin
                if(mptr_fetch_stop)
                    mptr_trans_state_nxt = MPTR_TRANS_IDLE;
                else if(error_occur & error_ack)
                    mptr_trans_state_nxt = MPTR_TRANS_IDLE;
                else if(~error_occur)
                    mptr_trans_state_nxt = MPTR_TRANS_IDLE;
            end
            default: mptr_trans_state_nxt = MPTR_TRANS_IDLE;
        endcase
    end
    assign jump_mptr_addr_conti      = mptr_trans_state== MPTR_TRANS_IDLE && mptr_fetch_start && ~mode_latch;

    assign sgl_to_addr_cnt_nxt       = mptr_trans_state == MPTR_TRANS_IDLE ? 33'd0 : sgl_get_from_sram ? {1'b0,sgl_to_addr_cnt} + 32'd1 :{1'b0,sgl_to_addr_cnt};

    assign sgl_to_addr_cnt_clk_en    = (mptr_trans_state == MPTR_TRANS_IDLE && sgl_to_addr_cnt != 32'd0) || sgl_get_from_sram;
    assign num_valid_qword_mptr_sram = {2'b0,qword_cnt} - {1'b0,sgl_to_addr_cnt,1'b0};



    wire [1:0]  nvmc_sgl_sel  = sgl_to_addr_cnt[1:0] - 2'd1;
    wire [8:0]  nvmc_sgl_aoff = {nvmc_sgl_sel, 7'b0};
    wire [8:0]  nvmc_sgl_soff = nvmc_sgl_aoff + 9'd64;
    wire [8:0]  nvmc_sgl_toff = nvmc_sgl_aoff + 9'd124;
    wire [8:0]  nvmc_sgl_uoff = nvmc_sgl_aoff + 9'd120;
    assign sgl_trans_addr    = mptr_sram_rd_data[nvmc_sgl_aoff +: 64];
    assign sgl_trans_size    = mptr_sram_rd_data[nvmc_sgl_soff +: 32];
    assign sgl_trans_type    = mptr_sram_rd_data[nvmc_sgl_toff +: 4];
    assign sgl_trans_subtype = mptr_sram_rd_data[nvmc_sgl_uoff +: 4];


    assign sgl_get_from_sram = (mptr_trans_state == SGL_TRANS) && (|num_valid_qword_mptr_sram[9:1]) &&
                               (~mptr_sram_valid | mptr_fifo_ready);
    assign sgl_get_from_sram_valid_nxt = sgl_get_from_sram  ? 1'b1 : 1'b0;
    assign mptr_sram_valid_nxt = mptr_trans_state == MPTR_TRANS_IDLE ? 1'b0 :
                                 (mptr_fifo_ready || ~mptr_sram_valid) ? sgl_get_from_sram:
                                 mptr_sram_valid;

    assign mptr_fifo_wen_nxt = error_occur ? 1'b0 :
                               jump_mptr_addr_conti ? 1'b1 :
                               (mptr_trans_state == SGL_TRANS) ? (mptr_fifo_ready ? (mptr_sram_valid && sgl_trans_type_is_data_desc) : mptr_fifo_wen) :
                               (mptr_trans_state == MPTR_TRANS_IDLE) ? 1'b0 :
                               ((mptr_fifo_wen & mptr_fifo_ready) ? 1'b0 : mptr_fifo_wen);

    assign data_block_split_flag_nxt = jump_mptr_addr_conti ?
                                       {mptr_in_cmb[1], mptr_in_pmr == 2'b10 || mptr_in_cmb == 2'b10, mptr_in_cmb == 2'b11, mptr_in_pmr == 2'b11} :
                                       (mptr_trans_state == SGL_TRANS && mptr_sram_valid & mptr_fifo_ready) ?
                                       {data_in_cmb[1], data_in_pmr == 2'b10 || data_in_cmb == 2'b10, data_in_cmb == 2'b11, data_in_pmr == 2'b11} :
                                       data_block_split_flag;

    assign mptr_sram_valid_addr = (mptr_trans_state == SGL_TRANS && mptr_sram_valid) ? sgl_trans_addr : 64'h0;

    assign mptr_sram_valid_size = (mptr_trans_state == SGL_TRANS && mptr_sram_valid) ? sgl_trans_size : 32'h0;


    assign address_to_mptr_fifo_nxt = jump_mptr_addr_conti ? mptr_latch :
                                      (mptr_trans_state == SGL_TRANS && mptr_sram_valid & mptr_fifo_ready) ? mptr_sram_valid_addr :
                                      address_to_mptr_fifo;

    assign size_to_mptr_fifo_nxt = jump_mptr_addr_conti ? mptr_total_size_latch :
                                   (mptr_trans_state == SGL_TRANS && mptr_sram_valid & mptr_fifo_ready) ? mptr_sram_valid_size :
                                   size_to_mptr_fifo;

    assign size_transed_nxt = (mptr_rd_state == MPTR_TRANS_IDLE || (error_occur && error_ack)) ? 33'd0 :
                              (sgl_get_from_sram_valid && sgl_trans_type_is_data_desc) ? {1'b0,size_transed} + {1'b0,sgl_trans_size} : {1'b0,size_transed};

    assign size_transed_clk_en = ((mptr_rd_state == MPTR_TRANS_IDLE || (error_occur && error_ack)) && size_transed != 32'd0) || (sgl_get_from_sram_valid && sgl_trans_type_is_data_desc);

    assign last_block_to_mptr_fifo_nxt = jump_mptr_addr_conti ? 1'b1:
                                        (mode_latch && mptr_fifo_ready && (size_transed_nxt >= {1'b0,mptr_total_size_latch})) ? 1'b1 :
                                         mptr_trans_state == MPTR_TRANS_IDLE ? 1'b0 : last_block_to_mptr_fifo;
    assign data_size_done_nxt = mptr_rd_state == MPTR_RD_IDLE ? 1'b0 :
                                mode_latch && last_to_mptr_fifo && push_mptr_fifo ? 1'b1 : data_size_done;
    assign data_to_dma_done_nxt = mptr_rd_state == MPTR_RD_IDLE ? 1'b0 :
                                  meta_space_valid && meta_space_ready && meta_last ? 1'b1 : data_to_dma_done;

    assign data_cmb_inf_check_nxt = sgl_get_from_sram ? cmb_en : data_cmb_inf_check;

    wire [65:0] nvmc_dta_end = {2'b0, mptr_sram_valid_addr} + {34'd0, mptr_sram_valid_size} - 66'd1;
    wire        nvmc_dta_in  = mptr_sram_valid_size != 32'd0;
    wire        nvmc_dta_out = (nvmc_dta_end[63:0] < ctrl_cmb_start_addr) || (mptr_sram_valid_addr > ctrl_cmb_end_addr);
    wire        nvmc_dta_all = (mptr_sram_valid_addr >= ctrl_cmb_start_addr) && (nvmc_dta_end[63:0] <= ctrl_cmb_end_addr);
    wire [1:0]  nvmc_cmb_code = {nvmc_dta_in & ~nvmc_dta_out,
                                 nvmc_dta_out | (nvmc_dta_in & ~nvmc_dta_out & ~nvmc_dta_all)};
    assign data_in_cmb = (data_cmb_inf_check && sgl_trans_type_is_data_desc && mptr_sram_valid) ? nvmc_cmb_code : 2'b00;
    assign data_in_cmb_latch_flag_nxt = mptr_rd_state == MPTR_RD_IDLE ? 1'b0 :
                                        (data_cmb_inf_check && ~data_in_cmb_latch_flag && sgl_trans_type_is_data_desc) ? 1'b1 : data_in_cmb_latch_flag;
    assign data_in_cmb_latch_nxt = mptr_rd_state  == MPTR_RD_IDLE ? 2'b0 :
                                   (data_cmb_inf_check && ~data_in_cmb_latch_flag) ? data_in_cmb : data_in_cmb_latch;
    assign meta_in_cmb_latch = data_in_cmb_latch;
    assign err_cmb_wds_nxt    = (~error_check_en || (error_occur & error_ack)) ? 1'b0 :
                                (cmb_en & ~cmb_wds & cmd_write_latch & data_in_cmb[1])  ? 1'b1 : err_cmb_wds;
    assign err_cmb_rds_nxt    = (~error_check_en || (error_occur & error_ack)) ? 1'b0 :
                                (cmb_en & ~cmb_rds & ~cmd_write_latch & data_in_cmb[1])  ? 1'b1 : err_cmb_rds;
    assign err_cmb_cdmmms_nxt = (~error_check_en || (error_occur & error_ack)) ? 1'b0 :
                                (cmb_en & ~cmb_cdmmms &
                                (data_cmb_inf_check && data_in_cmb != 2'b00 && (data_in_cmb == 2'b11 || (data_in_cmb != data_in_cmb_latch && data_in_cmb_latch_flag ))))
                                ? 1'b1 : err_cmb_cdmmms;

    assign data_pmr_inf_check_nxt = sgl_get_from_sram ? pmr_en : data_pmr_inf_check;

    wire [65:0] nvmc_pmr_end = {2'b0, mptr_sram_valid_addr} + {34'd0, mptr_sram_valid_size} - 66'd1;
    wire        nvmc_pmr_in  = mptr_sram_valid_size != 32'd0;
    wire        nvmc_pmr_out = (nvmc_pmr_end[63:0] < ctrl_pmr_start_addr) || (mptr_sram_valid_addr > ctrl_pmr_end_addr);
    wire        nvmc_pmr_all = (mptr_sram_valid_addr >= ctrl_pmr_start_addr) && (nvmc_pmr_end[63:0] <= ctrl_pmr_end_addr);
    wire [1:0]  nvmc_pmr_code = {nvmc_pmr_in & ~nvmc_pmr_out,
                                 nvmc_pmr_out | (nvmc_pmr_in & ~nvmc_pmr_out & ~nvmc_pmr_all)};
    assign data_in_pmr = (data_pmr_inf_check && sgl_trans_type_is_data_desc && mptr_sram_valid) ? nvmc_pmr_code : 2'b00;
    assign err_pmr_wds_nxt    = (~error_check_en || (error_occur & error_ack)) ? 1'b0 :
                                (pmr_en & ~pmr_wds & cmd_write_latch & data_in_pmr[1]) ? 1'b1 : err_pmr_wds;
    assign err_pmr_rds_nxt    = (~error_check_en || (error_occur & error_ack)) ? 1'b0 :
                                (pmr_en & ~pmr_rds & ~cmd_write_latch & data_in_pmr[1]) ? 1'b1 : err_pmr_rds;



    assign mptr_dword_align_err = mptr_dword_align && |mptr_latch[1:0];
    assign err_mptr_dword_align_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                      (mptr_dword_align_err) ? 1'b1 : err_mptr_dword_align;

    assign err_sgl_desc_type_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0:
                                   ((last_seg_or_seg_desc_valid && (!(sgl_type_is_data_desc || sgl_type_is_seg_or_last)|| (|sgl_subtype)))||
                                   (sgl_get_from_sram_valid && (!(sgl_trans_type_is_data_desc || sgl_trans_type_is_seg_or_last) || (|sgl_trans_subtype)))) ? 1'b1 : err_sgl_desc_type;

    assign err_sgl_seg_desc_addr_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0:
                                    ((last_seg_or_seg_desc_valid && (sgl_type_is_seg_or_last && |sgl_addr[2:0]))||
                                    (sgl_get_from_sram_valid && (sgl_trans_type_is_seg_or_last && |sgl_trans_addr[2:0]))) ? 1'b1 : err_sgl_seg_desc_addr;

    assign err_sgl_seg_desc_length_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                    ((last_seg_or_seg_desc_valid && (sgl_type_is_seg_or_last && (|sgl_seg_size[3:0] || ~|sgl_seg_size))) ||
                                    (sgl_get_from_sram_valid && (sgl_trans_type_is_seg_or_last && (|sgl_trans_size[3:0] || ~|sgl_trans_size)))) ? 1'b1 :err_sgl_seg_desc_length;

    assign err_sgl_length_overlap_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                        ((last_seg_or_seg_desc_valid && ({1'b0,sgl_addr} + {33'd0,sgl_seg_size} > 65'h1_00000000_00000000 )) ||
                                        (sgl_get_from_sram_valid &&({1'b0,sgl_trans_addr} + {33'd0,sgl_trans_size} > 65'h1_00000000_00000000))) ? 1'b1 : err_sgl_length_overlap;

    assign err_sgl_granul_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0:
                                (sgl_get_from_sram_valid && sgl_trans_type_is_data_desc && sgl_dword_align && (|sgl_trans_addr[1:0] || |sgl_trans_size[1:0])) ? 1'b1 : err_sgl_granul;

    assign last_seg_desc_received_nxt = mptr_trans_state == MPTR_TRANS_IDLE ? 1'b0 :
                                        (sgl_get_from_sram_valid && sgl_trans_type_is_last) ? 1'b1 : last_seg_desc_received;
    assign err_sgl_last_seg_desc_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                       (sgl_get_from_sram_valid && last_seg_desc_received && sgl_trans_type_is_seg_or_last) ? 1'b1 : err_sgl_last_seg_desc;

    assign num_desc_current_seg_nxt = mptr_rd_state == SGL_START  ? 28'd1 :
                                       (sgl_get_from_sram_valid && sgl_trans_type_is_seg_or_last) ? sgl_trans_size[31:4] : num_desc_current_seg;

    assign desc_cnt_in_seg_nxt = (mptr_rd_state == MPTR_TRANS_IDLE ||
                                 (error_occur && error_ack) ||
                                 (sgl_get_from_sram_valid && sgl_trans_type_is_seg_or_last)) ? 29'd0 :
                                 sgl_get_from_sram_valid ? {1'b0,desc_cnt_in_seg} + 29'd1 : {1'b0,desc_cnt_in_seg};

    assign desc_cnt_in_seg_clk_en = ((mptr_rd_state == MPTR_TRANS_IDLE ||
                                     (error_occur && error_ack) ||
                                     (sgl_get_from_sram_valid && sgl_trans_type_is_seg_or_last)) && desc_cnt_in_seg != 28'd0) || sgl_get_from_sram_valid;
    assign err_sgl_seg_desc_location_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                           (sgl_get_from_sram_valid && sgl_trans_type_is_seg_or_last &&
                                           !({1'b0,desc_cnt_in_seg} == {1'b0,num_desc_current_seg} - 29'd1)) ? 1'b1 : err_sgl_seg_desc_location;

    assign sgl_analy_done_nxt = mptr_rd_state == MPTR_RD_IDLE  ?  1'b0 :
                                mode_latch && |desc_cnt_in_seg && desc_cnt_in_seg == num_desc_current_seg && ~error_occur ? 1'b1:
                                sgl_analy_done;


    assign err_sgl_data_length_insuff_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                            (|desc_cnt_in_seg && desc_cnt_in_seg == num_desc_current_seg && size_transed < mptr_total_size_latch) ? 1'b1 : err_sgl_data_length_insuff;

    assign err_sgl_data_length_overflow_nxt = (~error_check_en || (error_occur && error_ack)) ? 1'b0 :
                                            (~lldts && (size_transed > mptr_total_size_latch)) ? 1'b1 : err_sgl_data_length_overflow;



    assign error_occur_nxt = err_sgl_desc_type_nxt | err_sgl_seg_desc_addr_nxt | err_sgl_seg_desc_length_nxt | err_sgl_length_overlap_nxt | err_sgl_granul_nxt |
                             err_sgl_last_seg_desc_nxt | err_sgl_seg_desc_location_nxt | err_sgl_data_length_insuff_nxt | err_sgl_data_length_overflow_nxt | err_mptr_dword_align_nxt |
                             err_cmb_cdpcils_nxt | err_cmb_lists_nxt | err_cmb_cdpmls_nxt | err_cmb_wds_nxt | err_cmb_rds_nxt | err_cmb_cdmmms_nxt |
                             err_pmr_rds_nxt | err_pmr_wds_nxt;
    assign error_inf = {err_pmr_rds,err_pmr_wds,
                        err_cmb_lists,err_cmb_rds,err_cmb_wds,err_cmb_cdpmls,err_cmb_cdpcils,err_cmb_cdmmms,err_mptr_dword_align,
                        err_sgl_data_length_overflow,err_sgl_data_length_insuff,err_sgl_seg_desc_location,err_sgl_last_seg_desc,
                        err_sgl_granul,err_sgl_length_overlap,err_sgl_seg_desc_length,err_sgl_seg_desc_addr,err_sgl_desc_type} ;

    assign mptr_rd_dval          = amst_rd_dval &  amst_rd_ret_id[0];

    assign mptr_sram_wr_en_d_nxt = mptr_sram_wr_en ? 1'b1 : 1'b0;
    assign mptr_sram_wr_en_pedge = mptr_sram_wr_en & ~ mptr_sram_wr_en_d;
    assign flush_nxt             = mptr_trans_state == MPTR_TRANS_IDLE;
    assign mptr_sram_rd_flag_nxt = mptr_trans_state == MPTR_TRANS_IDLE ? 1'b0 :mptr_sram_wr_en_pedge ? 1'b1 :mptr_sram_rd_en ? 1'b0 : mptr_sram_rd_flag;
    assign mptr_alg_num_qw_latch_nxt =   mptr_trans_state == MPTR_TRANS_IDLE ? 4'd0 :
                                                 mptr_sram_wr_en && mptr_alg_eop_out ? mptr_alg_num_qw :
                                                 mptr_sram_wr_en_pedge ?  4'd0 : mptr_alg_num_qw_latch;

    assign mptr_alg_num_qw_latch_clk_en = (mptr_trans_state == MPTR_TRANS_IDLE && mptr_alg_num_qw_latch != 4'd0) || (mptr_sram_wr_en && mptr_alg_eop_out) || mptr_sram_wr_en_pedge;
    assign qword_cnt_nxt =   mptr_rd_state == MPTR_RD_IDLE ? 33'd0 :
                                  mptr_sram_wr_en_pedge ? {1'b0,qword_cnt} + {29'd0,mptr_alg_num_qw}- {29'd0,mptr_alg_num_qw_latch}:
                                  mptr_sram_wr_en ? {1'b0,qword_cnt} + {29'd0,mptr_alg_num_qw} :
                                 {1'b0,qword_cnt};

    assign qword_cnt_clk_en = (mptr_rd_state == MPTR_RD_IDLE && qword_cnt != 32'd0) || mptr_sram_wr_en;
    assign mptr_sram_wptr_nxt = mptr_rd_state == MPTR_RD_IDLE ? 8'd0 :
                                ((mptr_sram_wr_en && mptr_sram_wptr_inc) ? (mptr_sram_wptr == 7'd7 ? 8'd0 : {1'b0,mptr_sram_wptr} + 8'b1) : {1'b0,mptr_sram_wptr});

    assign mptr_sram_wptr_clk_en = (mptr_rd_state == MPTR_RD_IDLE && mptr_sram_wptr != 7'd0) || (mptr_sram_wr_en && mptr_sram_wptr_inc);
    assign mptr_sram_rd_en       = sgl_get_from_sram & (( mode_latch &&~|sgl_to_addr_cnt[1:0]) || mptr_sram_rd_flag);

    assign mptr_sram_rptr_nxt = (mptr_trans_state == MPTR_TRANS_IDLE) ? 8'd0 :
                                (sgl_get_from_sram & (mode_latch & ~|sgl_to_addr_cnt[1:0])) ?
                                ((mptr_sram_rptr == 7'd7) ? 8'd0 : ({1'b0, mptr_sram_rptr} + 7'd1)) :
                                {1'b0, mptr_sram_rptr};

    assign mptr_sram_rptr_clk_en          = (mptr_trans_state == MPTR_TRANS_IDLE && mptr_sram_rptr != 7'd0) || (sgl_get_from_sram & (mode_latch & ~|sgl_to_addr_cnt[1:0]));
    assign mptr_sram_wr_addr              = mptr_sram_wptr;
    assign mptr_sram_rd_addr              = (mode_latch && |sgl_to_addr_cnt[1:0]) ? mptr_sram_rd_addr_latch :mptr_sram_rptr;
    assign mptr_sram_rd_addr_latch_nxt    = mptr_sram_rd_en ? mptr_sram_rd_addr : mptr_sram_rd_addr_latch;

    assign mptr_sram_rd_addr_latch_clk_en = mptr_sram_rd_en;
    assign mptr_alg_req                   = mptr_rd_req && mptr_rd_ack;
    assign mptr_alg_eop                   = amst_rd_dval && amst_rd_eop && amst_rd_ret_id[0];


    assign clk_mptr_fifo   = clk;
    assign rst_n_mptr_fifo = rst_n;
    assign flush_mptr_fifo = error_occur || (mptr_rd_state == MPTR_RD_IDLE && ~mptr_fetch_start);

    assign push_mptr_fifo = mptr_fifo_wen && ~full_mptr_fifo && (data_block_split_flag[1:0] == 2'b0  || data_block_split_time) && (~data_size_done || ~mode_latch);
    assign mptr_fifo_ready = (~mptr_fifo_wen || (data_block_split_flag[1:0] == 2'b0 && push_mptr_fifo) || (data_block_split_flag[1:0] != 2'b0 && ~data_block_split_time))
                             || data_size_done ;
    assign data_in_mptr_fifo = {last_to_mptr_fifo,addr_type_fifo_in,data_block_split_size[31:0],cur_address[63:0]};

    assign last_to_mptr_fifo     = last_block_to_mptr_fifo && arrive_block_size;
    assign data_block_split_over = push_mptr_fifo && arrive_block_size;
    assign data_block_split_time_nxt = flush_mptr_fifo ? 1'b0 :
                                       data_block_split_flag[1:0] != 2'b0 && data_block_split_over ? 1'b0 :
                                       data_block_split_flag_nxt[1:0] != 2'b0 ? 1'b1 : data_block_split_time;

    assign data_block_split_size_sum_nxt = (flush_mptr_fifo || data_block_split_over) ? 32'd0 :
                                           push_mptr_fifo ? cur_sum_size[31:0] :
                                           data_block_split_size_sum;
    assign cmb_addr_find      = data_block_split_flag[1];
    assign cmb_pmr_start_addr = cmb_addr_find ? ctrl_cmb_start_addr : ctrl_pmr_start_addr;
    assign cmb_pmr_end_addr   = cmb_addr_find ? ctrl_cmb_end_addr : ctrl_pmr_end_addr;
    assign cur_address        = {1'b0,address_to_mptr_fifo} + {33'd0,data_block_split_size_sum};
    assign end_address        = {1'b0,address_to_mptr_fifo} + {33'd0,size_to_mptr_fifo} - 64'd1;
    assign cur_sum_size       = {1'b0,data_block_split_size_sum} + {1'b0,data_block_split_size[31:0]};
    assign arrive_block_size  = cur_sum_size[31:0] == size_to_mptr_fifo;


    wire nvmc_split_below = (cur_address[63:0] < cmb_pmr_start_addr);
    wire nvmc_split_above = (cur_address[63:0] > cmb_pmr_end_addr);
    wire nvmc_split_in    = (end_address[63:0] <= cmb_pmr_end_addr);
    assign split_sub_minuend = nvmc_split_below ? cmb_pmr_start_addr :
                               nvmc_split_above ? end_address[63:0] :
                               nvmc_split_in    ? end_address[63:0] : cmb_pmr_end_addr;
    assign split_add_carry   = ~nvmc_split_below;
    assign split_no_host     = ~nvmc_split_below & (nvmc_split_above | nvmc_split_in);
    assign data_block_split_size = (data_block_split_flag[1:0] != 2'b0) ?
        ({1'b0,split_sub_minuend} - {1'b0,cur_address[63:0]} + {64'd0, split_add_carry}) : {33'd0,size_to_mptr_fifo};
    assign no_host_flag          = (data_block_split_flag[1:0] != 2'b0) ? split_no_host : data_block_split_flag[2];
    assign addr_type_fifo_in [0] = no_host_flag && data_block_split_flag[3];
    assign addr_type_fifo_in [1] = no_host_flag && ~data_block_split_flag[3];


    assign meta_space_valid  = ~empty_mptr_fifo;
    assign meta_address      = data_out_mptr_fifo[63:0];
    assign meta_size         = data_out_mptr_fifo[95:64];
    assign meta_address_type = data_out_mptr_fifo[97:96];
    assign meta_last         = data_out_mptr_fifo[98];
    assign pop_mptr_fifo     = meta_space_valid & meta_space_ready;

    nvmc_prp_sgl_fetch_aligner mptr_sram_aligner (
    .clk         (clk               ),
    .rstn        (rst_n             ),
    .flush       (flush             ),
    .req         (mptr_alg_req      ),
    .length_in   (mptr_rd_size[12:0]),
    .address_in  (mptr_rd_addr[5:0] ),
    .valid       (mptr_rd_dval      ),
    .eop         (mptr_alg_eop      ),
    .data        (amst_rd_data      ),
    .push_out    (mptr_sram_wr_en   ),
    .data_out    (mptr_sram_wr_data ),
    .data_out_be (mptr_sram_wr_be   ),
    .eop_out     (mptr_alg_eop_out  ),
    .num_qw      (mptr_alg_num_qw   ),
    .ptr_inc     (mptr_sram_wptr_inc)
    );

    nvmc_sync_fifo #(
    .WIDTH    (99),
    .DEPTH    (16),
    .DEPTHLOG (4 )
    ) mptr_fifo (
        .clk      (clk_mptr_fifo     ),
        .rst_n    (rst_n_mptr_fifo   ),
        .data_in  (data_in_mptr_fifo ),
        .data_out (data_out_mptr_fifo),
        .full     (full_mptr_fifo    ),
        .empty    (empty_mptr_fifo   ),
        .avail    (),
        .flush    (flush_mptr_fifo   ),
        .push     (push_mptr_fifo    ),
        .pop      (pop_mptr_fifo     )


    );


    always@(posedge clk or negedge rst_n) begin
        if(~rst_n) begin
            mptr_rd_state               <= 4'h0;
            mptr_trans_state            <= 4'h0;
            mptr_fifo_wen               <= 1'h0;
            error_occur                 <= 1'b0;
            err_axi_resp                <= 1'h0;
            err_cmb_cdpcils             <= 1'h0;
            err_cmb_cdpmls              <= 1'h0;
            err_cmb_lists               <= 1'h0;
            err_cmb_cdmmms              <= 1'h0;
            err_cmb_wds                 <= 1'h0;
            err_cmb_rds                 <= 1'h0;
            err_sgl_desc_type           <= 1'b0;
            err_sgl_seg_desc_addr       <= 1'b0;
            err_sgl_seg_desc_length     <= 1'b0;
            err_sgl_length_overlap      <= 1'b0;
            err_sgl_granul              <= 1'b0;
            err_sgl_last_seg_desc       <= 1'b0;
            err_sgl_seg_desc_location   <= 1'b0;
            err_sgl_data_length_insuff  <= 1'b0;
            err_sgl_data_length_overflow<= 1'b0;
            err_pmr_wds                 <= 1'h0;
            err_pmr_rds                 <= 1'h0;
            err_mptr_dword_align        <= 1'b0;
            data_in_cmb_latch_flag      <= 1'b0;
            last_seg_desc_received      <= 1'b0;
            num_desc_current_seg        <= 28'd0;
            ptr_in_cmb_latch            <= 2'h0;
            ptr_in_cmb_latch_start      <= 1'h0;
            ptr_cmb_inf_check_d         <= 1'h0;
            data_cmb_inf_check          <= 1'h0;
            data_in_cmb_latch           <= 2'h0;
            data_pmr_inf_check          <= 1'h0;
            mptr_rd_req                 <= 1'h0;
            mptr_rd_wait_resp           <= 1'h0;
            flush                       <= 1'b0;
            mptr_sram_rd_flag           <= 1'b0;
            mptr_sram_wr_en_d           <= 1'b0;
            mptr_sram_valid             <= 1'b0;
            sgl_seg_size_init           <= 1'b0;
            last_seg_or_seg_desc        <= 128'd0;
            last_seg_or_seg_desc_valid  <= 1'b0;
            last_seg_desc_received      <= 1'b0;
            sgl_get_from_sram_valid     <= 1'b0;
            data_size_done              <= 1'b0;
            sgl_analy_done              <= 1'b0;
            data_to_dma_done            <= 1'b0;
            data_block_split_flag       <= 4'b0;
            data_block_split_size_sum   <= 32'd0;
            data_block_split_time       <= 1'b0;
        end else begin
            mptr_rd_state               <= mptr_rd_state_nxt;
            mptr_trans_state            <= mptr_trans_state_nxt;
            mptr_fifo_wen               <= mptr_fifo_wen_nxt;
            error_occur                 <= error_occur_nxt;
            err_cmb_cdpcils             <= err_cmb_cdpcils_nxt;
            err_cmb_cdpmls              <= err_cmb_cdpmls_nxt;
            err_cmb_lists               <= err_cmb_lists_nxt;
            err_cmb_cdmmms              <= err_cmb_cdmmms_nxt;
            err_cmb_wds                 <= err_cmb_wds_nxt;
            err_cmb_rds                 <= err_cmb_rds_nxt;
            err_sgl_desc_type           <= err_sgl_desc_type_nxt;
            err_sgl_seg_desc_addr       <= err_sgl_seg_desc_addr_nxt;
            err_sgl_seg_desc_length     <= err_sgl_seg_desc_length_nxt;
            err_sgl_length_overlap      <= err_sgl_length_overlap_nxt;
            err_sgl_granul              <= err_sgl_granul_nxt;
            err_sgl_last_seg_desc       <= err_sgl_last_seg_desc_nxt;
            err_sgl_seg_desc_location   <= err_sgl_seg_desc_location_nxt;
            err_sgl_data_length_insuff  <= err_sgl_data_length_insuff_nxt;
            err_pmr_wds                 <= err_pmr_wds_nxt;
            err_pmr_rds                 <= err_pmr_rds_nxt;
            err_mptr_dword_align        <= err_mptr_dword_align_nxt;
            data_in_cmb_latch_flag      <= data_in_cmb_latch_flag_nxt;
            err_sgl_data_length_overflow<= err_sgl_data_length_overflow_nxt;
            last_seg_desc_received      <= last_seg_desc_received_nxt;
            num_desc_current_seg        <= num_desc_current_seg_nxt;
            ptr_in_cmb_latch            <= ptr_in_cmb_latch_nxt;
            ptr_in_cmb_latch_start      <= ptr_in_cmb_latch_start_nxt;
            ptr_cmb_inf_check_d         <= ptr_cmb_inf_check_d_nxt;
            data_cmb_inf_check          <= data_cmb_inf_check_nxt;
            data_in_cmb_latch           <= data_in_cmb_latch_nxt;
            data_pmr_inf_check          <= data_pmr_inf_check_nxt;
            mptr_rd_req                 <= mptr_rd_req_nxt;
            mptr_rd_wait_resp           <= mptr_rd_wait_resp_nxt;
            flush                       <= flush_nxt;
            mptr_sram_rd_flag           <= mptr_sram_rd_flag_nxt;
            mptr_sram_wr_en_d           <= mptr_sram_wr_en_d_nxt;
            mptr_sram_valid             <= mptr_sram_valid_nxt;
            sgl_seg_size_init           <= sgl_seg_size_init_nxt;
            last_seg_or_seg_desc        <= last_seg_or_seg_desc_nxt;
            last_seg_or_seg_desc_valid  <= last_seg_or_seg_desc_valid_nxt;
            last_seg_desc_received      <= last_seg_desc_received_nxt;
            sgl_get_from_sram_valid     <= sgl_get_from_sram_valid_nxt;
            data_size_done              <= data_size_done_nxt;
            sgl_analy_done              <= sgl_analy_done_nxt;
            data_to_dma_done            <= data_to_dma_done_nxt;
            data_block_split_flag       <= data_block_split_flag_nxt;
            data_block_split_size_sum   <= data_block_split_size_sum_nxt[31:0];
            data_block_split_time       <= data_block_split_time_nxt;
        end
    end
    always@(posedge clk ) begin
        address_to_mptr_fifo        <= address_to_mptr_fifo_nxt;
        size_to_mptr_fifo           <= size_to_mptr_fifo_nxt;
        last_block_to_mptr_fifo     <= last_block_to_mptr_fifo_nxt;
        mptr_rd_addr                <= mptr_rd_addr_nxt[63:0];
        mptr_rd_addr_latch          <= mptr_rd_addr_latch_nxt;
        mptr_rd_size                <= mptr_rd_size_nxt[12:0];
        mptr_rd_size_latch          <= mptr_rd_size_latch_nxt;
        mptr_rd_int_id               <= mptr_rd_int_id_nxt;
    end


    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            desc_cnt_in_seg             <= 28'd0;
        else if(desc_cnt_in_seg_clk_en)
            desc_cnt_in_seg             <= desc_cnt_in_seg_nxt[27:0];
        else
            desc_cnt_in_seg             <= desc_cnt_in_seg;
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            size_transed                <= 32'd0;
        else if(size_transed_clk_en)
            size_transed                <= size_transed_nxt[31:0];
        else
            size_transed                <= size_transed;
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            mptr_sram_wptr              <= 7'h0;
        else if(mptr_sram_wptr_clk_en)
            mptr_sram_wptr              <= mptr_sram_wptr_nxt[6:0];
        else
            mptr_sram_wptr              <= mptr_sram_wptr;
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            mptr_sram_rptr              <= 7'h0;
        else if(mptr_sram_rptr_clk_en)
            mptr_sram_rptr              <= mptr_sram_rptr_nxt[6:0];
        else
            mptr_sram_rptr              <= mptr_sram_rptr;
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            mptr_alg_num_qw_latch       <= 4'd0;
        else if(mptr_alg_num_qw_latch_clk_en)
            mptr_alg_num_qw_latch       <= mptr_alg_num_qw_latch_nxt;
        else
            mptr_alg_num_qw_latch       <= mptr_alg_num_qw_latch;
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            sgl_to_addr_cnt             <= 32'd0;
        else if(sgl_to_addr_cnt_clk_en)
            sgl_to_addr_cnt             <= sgl_to_addr_cnt_nxt[31:0];
        else
            sgl_to_addr_cnt             <= sgl_to_addr_cnt;
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            qword_cnt                   <= 32'd0;
        else if(qword_cnt_clk_en)
            qword_cnt                   <= qword_cnt_nxt[31:0];
        else
            qword_cnt                   <= qword_cnt;
    end
    always@(posedge clk or negedge rst_n) begin
        if(~rst_n)
            size_in_seg_cnt             <= 32'd0;
        else if(size_in_seg_cnt_clk_en)
            size_in_seg_cnt             <= size_in_seg_cnt_nxt[31:0];
        else
            size_in_seg_cnt             <= size_in_seg_cnt;
    end
    always@(posedge clk ) begin
        if(mptr_sram_rd_addr_latch_clk_en)
            mptr_sram_rd_addr_latch     <= mptr_sram_rd_addr_latch_nxt;
    end
endmodule
