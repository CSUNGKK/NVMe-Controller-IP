module nvmc_cq #(
    parameter QUEUE_NUM     = 256,
    parameter QUEUE_NUM_LOG = 9
)(
    input                      clk,
    input                      rst_n,
    input  [127:0]             ctrl_rst_n_vec,
    input  [11:0]              nvmc_us_cnt_thr,

    input  [3:0]               ctrl_mps_vec[127:0],
    input  [127:0]             ctrl_port_id_vec,
    input                      ctrl0_cmb_en,
    input                      ctrl0_cmb_cqs,
    input                      ctrl0_cmb_lists,
    input  [63:0]              ctrl0_cmb_start_addr,
    input  [63:0]              ctrl0_cmb_end_addr,
    input                      ctrl64_cmb_en,
    input                      ctrl64_cmb_cqs,
    input                      ctrl64_cmb_lists,
    input  [63:0]              ctrl64_cmb_start_addr,
    input  [63:0]              ctrl64_cmb_end_addr,
    input  [31:0]              ctrl_msi_intx_mask_vec[127:0],
    input  [7:0]               ctrl_intr_time_thr_vec[127:0],
    input  [7:0]               ctrl_intr_num_thr_vec[127:0],
    input  [QUEUE_NUM-1:0]     ctrl_phy_cq_bit_map_vec[127:0],

    input                      pcie0_reg_wr,
    input  [31:0]              pcie0_reg_waddr,
    input  [31:0]              pcie0_reg_wdata,
    output [127:0]             pcie0_intx_set_vec,
    input                      pcie1_reg_wr,
    input  [31:0]              pcie1_reg_waddr,
    input  [31:0]              pcie1_reg_wdata,
    output [127:0]             pcie1_intx_set_vec,

    input  [127:0]             admin_cq_en_vec,
    input  [127:0]             admin_cq_intr_en_vec,
    input  [63:0]              admin_cq_base_addr_vec[127:0],
    input  [15:0]              admin_cq_size_vec[127:0],
    output [15:0]              admin_cq_tail_ptr_vec[127:0],
    input  [15:0]              admin_cq_head_ptr_vec[127:0],
    input  [127:0]             admin_cq_hdbl_wr_vec,
    input  [15:0]              admin_sq_head_ptr_vec[127:0],
    input  [15:0]              admin_cq_almost_full_thr_vec[127:0],

    input  [QUEUE_NUM-1:0]     phy_cq_en_vec,
    input  [QUEUE_NUM-1:0]     phy_cq_intr_en_vec,
    input  [63:0]              phy_cq_base_addr_vec[QUEUE_NUM-1:0],
    input  [15:0]              phy_cq_size_vec[QUEUE_NUM-1:0],
    input  [15:0]              phy_cq_vector_vec[QUEUE_NUM-1:0],
    input  [6:0]               phy_cq_ctrl_id_vec[QUEUE_NUM-1:0],
    input  [QUEUE_NUM-1:0]     phy_cq_contiguous_vec,
    output [15:0]              phy_cq_tail_ptr_vec[QUEUE_NUM-1:0],
    input  [15:0]              phy_cq_head_ptr_vec[QUEUE_NUM-1:0],
    input  [QUEUE_NUM-1:0]     phy_cq_hdbl_wr_vec,
    input  [QUEUE_NUM-1:0]     phy_sq_disable_vec,
    input  [15:0]              phy_sq_head_ptr_vec[QUEUE_NUM-1:0],
    input  [12:0]              phy_cq_almost_full_thr_vec[QUEUE_NUM-1:0],

    input  [63:0]              cq_buffer_base_addr,
    input  [15:0]              cq_buffer_size,
    input                      cq_buffer_head_wr,
    input  [15:0]              cq_buffer_head,
    output [15:0]              cq_buffer_tail,

    input                      intr_clr_mask,
    input  [15:0]              intr_clr_mask_qid,
    output                     intr_cq_almost_full,
    output [255:0]             intr_status_phy_cq,
    output [127:0]             intr_status_admin_cq,


    input                      phy_cq_dist,
    input  [6:0]               phy_cq_dist_ctrl,
    input  [QUEUE_NUM_LOG-1:0] phy_cq_dist_num,
    output                     phy_cq_dist_done,
    input                      phy_cq_dist_clear,
    input  [6:0]               phy_cq_dist_clear_ctrl,

    output                     delete_phy_sq_true,
    output [QUEUE_NUM_LOG-2:0] delete_phy_sq_id,
    input                      csr_creat_phy_cq,
    input  [QUEUE_NUM_LOG-2:0] csr_creat_phy_cq_id,
    input                      csr_delete_phy_cq,
    input  [QUEUE_NUM_LOG-2:0] csr_delete_phy_cq_id,

    input                      csr_intr_cc_wr,
    input                      csr_intr_cc_update,
    input                      csr_intr_cc_en,
    input  [6:0]               csr_intr_cc_ctrl,
    input  [15:0]              csr_intr_cc_vector,

    input                      csr_custom_coalesce_en,
    input  [7:0]               csr_custom_coalesce_time,

    input                      moniter_wr,
    input  [15:0]              moniter_time_thr,
    input  [6:0]               moniter_ctrl,
    output                     moniter_finish_flag,
    output [31:0]              moniter_rec_intr_cnt,
    output [31:0]              moniter_sent_intr_cnt,

    input                      csr_cq_status_wr,
    output [31:0]              cq_status,

    input                      mcu_intr_inf_rd,
    input  [6:0]               mcu_intr_inf_ctrl,
    input  [15:0]              mcu_intr_inf_vector,
    output                     mcu_intr_inf_rd_done,
    output [63:0]              intr_address,
    output [31:0]              intr_data,
    output [31:0]              intr_ctrl_inf,


    input                      mcu0_fwcq_wr,
    input  [159:0]             mcu0_fwcq_data,
    input                      mcu1_fwcq_wr,
    input  [159:0]             mcu1_fwcq_data,
    input                      mcu2_fwcq_wr,
    input  [159:0]             mcu2_fwcq_data,
    input                      mcu3_fwcq_wr,
    input  [159:0]             mcu3_fwcq_data,
    input                      mcu4_fwcq_wr,
    input  [159:0]             mcu4_fwcq_data,
    input                      mcu5_fwcq_wr,
    input  [159:0]             mcu5_fwcq_data,
    input                      mcu6_fwcq_wr,
    input  [159:0]             mcu6_fwcq_data,
    input                      mcu7_fwcq_wr,
    input  [159:0]             mcu7_fwcq_data,
    input                      admin_fwcq_wr,
    input  [159:0]             admin_fwcq_data,

    output                     rls_read_cq,

    input                      dmacq_push,
    input  [159:0]             dmacq_push_data,
    output                     dmacq_full,

    output                     dmacq_release_valid,
    output [2:0]               dmacq_release_inf,
    input                      dmacq_release_ready,

    input                      ldcq_push,
    input  [159:0]             ldcq_push_data,
    output                     ldcq_full,

    output                     ldcq_release_valid,
    output [2:0]               ldcq_release_inf,
    input                      ldcq_release_ready,

    output                     cq_prp_rd_req,
    output [63:0]              cq_prp_rd_addr,
    output [12:0]              cq_prp_rd_size,
    output [19:0]              cq_prp_rd_int_id,
    output [9:0]               cq_prp_rd_aruser,
    input                      cq_prp_rd_ack,
    input  [9:0]               cq_prp_rd_ruser,
    input  [511:0]             cq_prp_rd_data,
    input  [1:0]               cq_prp_rd_resp,
    input  [19:0]              cq_prp_rd_ret_id,
    input                      cq_prp_rd_dval,
    input                      cq_prp_rd_eop,

    output                     cq_update_wr_req,
    output [63:0]              cq_update_wr_addr,
    output [12:0]              cq_update_wr_size,
    output [19:0]              cq_update_wr_int_id,
    output [9:0]               cq_update_wr_user,
    output [511:0]             cq_update_wr_data,
    input                      cq_update_wr_ack,
    input  [9:0]               cq_update_bresp_wrbuser,
    input  [19:0]              cq_update_bresp_wr_ret_id,
    input  [1:0]               cq_update_bresp_wrbresp,
    input                      cq_update_bresp_wrvalid,

    output                     intr_update_wr_req,
    output [63:0]              intr_update_wr_addr,
    output [12:0]              intr_update_wr_size,
    output [19:0]              intr_update_wr_int_id,
    output [9:0]               intr_update_wr_user,
    output [511:0]             intr_update_wr_data,
    input                      intr_update_wr_ack,
    input  [9:0]               intr_update_bresp_wrbuser,
    input  [19:0]              intr_update_bresp_wr_ret_id,
    input  [1:0]               intr_update_bresp_wrbresp,
    input                      intr_update_bresp_wrvalid,

    output                     cq_back_wr_req,
    output [63:0]              cq_back_wr_addr,
    output [12:0]              cq_back_wr_size,
    output [19:0]              cq_back_wr_int_id,
    output [7:0]               cq_back_wr_user,
    output [255:0]             cq_back_wr_data,
    input                      cq_back_wr_ack,
    input  [7:0]               cq_back_bresp_wrbuser,
    input  [19:0]              cq_back_bresp_wr_ret_id,
    input  [1:0]               cq_back_bresp_wrbresp,
    input                      cq_back_bresp_wrvalid,

    input  [5:0]               axi_s_msix_arid,
    input  [7:0]               axi_s_msix_aruser,
    input  [31:0]              axi_s_msix_araddr,
    input  [6:0]               axi_s_msix_arlen,
    input  [2:0]               axi_s_msix_arsize,
    input  [1:0]               axi_s_msix_arburst,
    input                      axi_s_msix_arvalid,
    output                     axi_s_msix_arready,

    output [5:0]               axi_s_msix_rid,
    output [7:0]               axi_s_msix_ruser,
    output [255:0]             axi_s_msix_rdata,
    output [1:0]               axi_s_msix_rresp,
    output                     axi_s_msix_rlast,
    output                     axi_s_msix_rvalid,
    input                      axi_s_msix_rready,

    input  [5:0]               axi_s_msix_awid,
    input  [7:0]               axi_s_msix_awuser,
    input  [31:0]              axi_s_msix_awaddr,
    input  [6:0]               axi_s_msix_awlen,
    input  [2:0]               axi_s_msix_awsize,
    input  [1:0]               axi_s_msix_awburst,
    input                      axi_s_msix_awvalid,
    output                     axi_s_msix_awready,

    input  [5:0]               axi_s_msix_wid,
    input  [255:0]             axi_s_msix_wdata,
    input  [31:0]              axi_s_msix_wstrb,
    input                      axi_s_msix_wlast,
    input                      axi_s_msix_wvalid,
    output                     axi_s_msix_wready,

    output [5:0]               axi_s_msix_bid,
    output [7:0]               axi_s_msix_buser,
    output [1:0]               axi_s_msix_bresp,
    output                     axi_s_msix_bvalid,
    input                      axi_s_msix_bready,

    input                      slp_i,
    input                      sd_i,
    input                      dslplv_i,
    input                      dft_scan_en_i,
    input                      dft_mbist_mode_i,
    input                      dft_scan_mode_i,
    input  [2:0]               uhd2prf_rtsel_i,
    input  [2:0]               uhd2prf_wtsel_i,
    input  [1:0]               uhd2prf_mtsel_i
);
    localparam FWCQ_ARB      = 1'b0;
    localparam FWCQ_ARB_DONE = 1'b1;

    wire [1:0]                 ctrl_cmb_valid_vec;
    wire [1:0]                 ctrl_cmb_cqs_vec;
    wire [1:0]                 ctrl_cmb_lists_vec;
    wire [63:0]                ctrl_cmb_start_addr_vec[1:0];
    wire [63:0]                ctrl_cmb_end_addr_vec[1:0];

    wire                       phy_cq_dist_done_reg_nxt;
    reg                        phy_cq_dist_done_reg;

    wire [QUEUE_NUM-1:0]       phy_sq_en_vec;

    wire                       mcu0_fwcq_release;
    wire                       mcu1_fwcq_release;
    wire                       mcu2_fwcq_release;
    wire                       mcu3_fwcq_release;
    wire                       mcu4_fwcq_release;
    wire                       mcu5_fwcq_release;
    wire                       mcu6_fwcq_release;
    wire                       mcu7_fwcq_release;
    wire                       admin_fwcq_release;

    wire                       mcu0_fwcq_wr_flag_nxt;
    wire                       mcu1_fwcq_wr_flag_nxt;
    wire                       mcu2_fwcq_wr_flag_nxt;
    wire                       mcu3_fwcq_wr_flag_nxt;
    wire                       mcu4_fwcq_wr_flag_nxt;
    wire                       mcu5_fwcq_wr_flag_nxt;
    wire                       mcu6_fwcq_wr_flag_nxt;
    wire                       mcu7_fwcq_wr_flag_nxt;
    wire                       admin_fwcq_wr_flag_nxt;
    reg                        mcu0_fwcq_wr_flag;
    reg                        mcu1_fwcq_wr_flag;
    reg                        mcu2_fwcq_wr_flag;
    reg                        mcu3_fwcq_wr_flag;
    reg                        mcu4_fwcq_wr_flag;
    reg                        mcu5_fwcq_wr_flag;
    reg                        mcu6_fwcq_wr_flag;
    reg                        mcu7_fwcq_wr_flag;
    reg                        admin_fwcq_wr_flag;

    reg                        fwcq_arb_state_nxt;
    reg                        fwcq_arb_state;
    wire [3:0]                 fwcq_arb_result_nxt;
    reg  [3:0]                 fwcq_arb_result;
    wire [8:0]                 relative_req;
    wire                       fwcq_push;
    wire                       fwcq_push_eop;
    wire [159:0]               fwcq_push_data;
    wire [8:0]                 fwcq_req_vec;
    wire [8:0]                 fwcq_gnt_vec;
    wire [3:0]                 fwcq_push_ptr;
    wire [9*160-1:0]           fwcq_push_vec;

    wire                       fwcq_pop;
    wire                       fwcq_pop_eop;
    wire [159:0]               fwcq_pop_data;
    wire                       fwcq_full;
    wire                       fwcq_empty;
    wire                       fwcq_pop_data_valid;

    wire                       dmacq_pop;
    wire                       dmacq_pop_eop;
    wire [159:0]               dmacq_pop_data;
    wire                       dmacq_empty;
    wire                       dmacq_pop_data_valid;

    wire                       ldcq_pop;
    wire                       ldcq_pop_eop;
    wire [159:0]               ldcq_pop_data;
    wire                       ldcq_empty;
    wire                       ldcq_pop_data_valid;

    wire [127:0]               admin_cq_empty_vec;
    wire [QUEUE_NUM-1:0]       phy_cq_empty_vec;

    wire                       sent_fifo_full;
    wire                       sent_fifo_push;
    wire [6:0]                 sent_fifo_push_ctrl_id;
    wire [159:0]               sent_fifo_wdata;
    wire                       sent_fifo_wdata_valid;
    wire [1:0]                 sent_fifo_wdata_source;

    wire                       intr_trigger;
    wire [QUEUE_NUM_LOG*2+7:0] intr_inf;

    wire                       intr_fifo_push;
    wire [QUEUE_NUM_LOG+6:0]   intr_fifo_wdata;
    wire                       intr_fifo_full;
    wire                       pend_set_fifo_push;
    wire [QUEUE_NUM_LOG+6:0]   pend_set_fifo_wdata;
    wire                       pend_set_fifo_full;
    wire                       pend_clear;
    wire [6:0]                 pend_clear_ctrl;
    wire [QUEUE_NUM_LOG-1:0]   pend_clear_vector;

    wire                       phy_cq_dist_done_pulse;
    wire [127:0]               ctrl_msi_en_vec;
    wire [63:0]                ctrl_msi_addr_vec[127:0];
    wire [31:0]                ctrl_msi_data_vec[127:0];
    wire [2:0]                 ctrl_multi_msi_num_vec[127:0];
    wire [127:0]               ctrl_msix_en_vec;
    wire [127:0]               ctrl_msix_vec0_mask_vec;
    wire [127:0]               ctrl_msix_funmask_vec;

    wire [31:0]                ctrl_intr_mask_vec[127:0];

    wire                       msix_mask_wr;
    wire [6:0]                 msix_mask_wr_ctrl;
    wire [QUEUE_NUM_LOG-1:0]   msix_mask_wr_vec;
    wire                       msix_mask_wr_data;

    wire                       iip_msix_table_read;
    wire [6:0]                 iip_msix_table_ctrl;
    wire [QUEUE_NUM_LOG-1:0]   iip_msix_table_vector;
    wire                       is_msix_table_read;
    wire [6:0]                 is_msix_table_ctrl;
    wire [QUEUE_NUM_LOG-1:0]   is_msix_table_vector;
    wire                       msix_table_read;
    wire [6:0]                 msix_table_ctrl;
    wire [QUEUE_NUM_LOG-1:0]   msix_table_vector;
    wire [63:0]                msix_intr_addr;
    wire [31:0]                msix_intr_data;
    wire                       msix_intr_mask;
    wire                       msix_table_read_ack;


    wire                       resp_err_cq_back;
    wire [15:0]                resp_err_cq_back_phy_cq;
    wire                       resp_err_prp_rd;
    wire [15:0]                resp_err_prp_rd_phy_cq;
    wire                       resp_err_cq_wr;
    wire [15:0]                resp_err_cq_wr_phy_cq;
    wire                       resp_err_intr_wr;
    wire [15:0]                resp_err_intr_wr_vector;

    assign ctrl_cmb_valid_vec[0]      = ctrl0_cmb_en;
    assign ctrl_cmb_valid_vec[1]      = ctrl64_cmb_en;
    assign ctrl_cmb_cqs_vec[0]        = ctrl0_cmb_cqs;
    assign ctrl_cmb_cqs_vec[1]        = ctrl64_cmb_cqs;
    assign ctrl_cmb_lists_vec[0]      = ctrl0_cmb_lists;
    assign ctrl_cmb_lists_vec[1]      = ctrl64_cmb_lists;
    assign ctrl_cmb_start_addr_vec[0] = ctrl0_cmb_start_addr;
    assign ctrl_cmb_start_addr_vec[1] = ctrl64_cmb_start_addr;
    assign ctrl_cmb_end_addr_vec[0]   = ctrl0_cmb_end_addr;
    assign ctrl_cmb_end_addr_vec[1]   = ctrl64_cmb_end_addr;

    assign phy_sq_en_vec = ~phy_sq_disable_vec;

    assign cq_status = {23'd0,admin_fwcq_wr_flag,mcu7_fwcq_wr_flag,mcu6_fwcq_wr_flag,mcu5_fwcq_wr_flag,mcu4_fwcq_wr_flag,
                              mcu3_fwcq_wr_flag,mcu2_fwcq_wr_flag,mcu1_fwcq_wr_flag,mcu0_fwcq_wr_flag};

    assign phy_cq_dist_done_reg_nxt = phy_cq_dist ? 1'b0 : phy_cq_dist_done_pulse ? 1'b1 : phy_cq_dist_done_reg;

    assign phy_cq_dist_done = phy_cq_dist_done_reg;



    assign mcu0_fwcq_wr_flag_nxt  = mcu0_fwcq_wr ? 1'b1 : mcu0_fwcq_release ? 1'b0 : mcu0_fwcq_wr_flag;
    assign mcu1_fwcq_wr_flag_nxt  = mcu1_fwcq_wr ? 1'b1 : mcu1_fwcq_release ? 1'b0 : mcu1_fwcq_wr_flag;
    assign mcu2_fwcq_wr_flag_nxt  = mcu2_fwcq_wr ? 1'b1 : mcu2_fwcq_release ? 1'b0 : mcu2_fwcq_wr_flag;
    assign mcu3_fwcq_wr_flag_nxt  = mcu3_fwcq_wr ? 1'b1 : mcu3_fwcq_release ? 1'b0 : mcu3_fwcq_wr_flag;
    assign mcu4_fwcq_wr_flag_nxt  = mcu4_fwcq_wr ? 1'b1 : mcu4_fwcq_release ? 1'b0 : mcu4_fwcq_wr_flag;
    assign mcu5_fwcq_wr_flag_nxt  = mcu5_fwcq_wr ? 1'b1 : mcu5_fwcq_release ? 1'b0 : mcu5_fwcq_wr_flag;
    assign mcu6_fwcq_wr_flag_nxt  = mcu6_fwcq_wr ? 1'b1 : mcu6_fwcq_release ? 1'b0 : mcu6_fwcq_wr_flag;
    assign mcu7_fwcq_wr_flag_nxt  = mcu7_fwcq_wr ? 1'b1 : mcu7_fwcq_release ? 1'b0 : mcu7_fwcq_wr_flag;
    assign admin_fwcq_wr_flag_nxt = admin_fwcq_wr ? 1'b1 : admin_fwcq_release ? 1'b0 : admin_fwcq_wr_flag;

    always@(posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            mcu0_fwcq_wr_flag       <= 1'b0;
            mcu1_fwcq_wr_flag       <= 1'b0;
            mcu2_fwcq_wr_flag       <= 1'b0;
            mcu3_fwcq_wr_flag       <= 1'b0;
            mcu4_fwcq_wr_flag       <= 1'b0;
            mcu5_fwcq_wr_flag       <= 1'b0;
            mcu6_fwcq_wr_flag       <= 1'b0;
            mcu7_fwcq_wr_flag       <= 1'b0;
            admin_fwcq_wr_flag      <= 1'b0;
            phy_cq_dist_done_reg    <= 1'b0;
        end else begin
            mcu0_fwcq_wr_flag       <= mcu0_fwcq_wr_flag_nxt;
            mcu1_fwcq_wr_flag       <= mcu1_fwcq_wr_flag_nxt;
            mcu2_fwcq_wr_flag       <= mcu2_fwcq_wr_flag_nxt;
            mcu3_fwcq_wr_flag       <= mcu3_fwcq_wr_flag_nxt;
            mcu4_fwcq_wr_flag       <= mcu4_fwcq_wr_flag_nxt;
            mcu5_fwcq_wr_flag       <= mcu5_fwcq_wr_flag_nxt;
            mcu6_fwcq_wr_flag       <= mcu6_fwcq_wr_flag_nxt;
            mcu7_fwcq_wr_flag       <= mcu7_fwcq_wr_flag_nxt;
            admin_fwcq_wr_flag      <= admin_fwcq_wr_flag_nxt;
            phy_cq_dist_done_reg    <= phy_cq_dist_done_reg_nxt;
        end
    end

    always@(*)begin
        fwcq_arb_state_nxt = fwcq_arb_state;
        case(fwcq_arb_state)
            FWCQ_ARB:begin
                if(~fwcq_full && |relative_req)
                    fwcq_arb_state_nxt =  FWCQ_ARB_DONE;
            end
            FWCQ_ARB_DONE:begin
                fwcq_arb_state_nxt =  FWCQ_ARB;
            end
            default: fwcq_arb_state_nxt = fwcq_arb_state;
        endcase
    end
    always@(posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            fwcq_arb_state  <= 1'b0;
            fwcq_arb_result <= 4'd8;
        end else begin
            fwcq_arb_state  <= fwcq_arb_state_nxt;
            fwcq_arb_result <= fwcq_arb_result_nxt;
        end
    end


    assign fwcq_req_vec = {admin_fwcq_wr_flag,mcu7_fwcq_wr_flag,mcu6_fwcq_wr_flag,mcu5_fwcq_wr_flag,mcu4_fwcq_wr_flag,
                           mcu3_fwcq_wr_flag,mcu2_fwcq_wr_flag,mcu1_fwcq_wr_flag,mcu0_fwcq_wr_flag};

    nvmc_fwcq_rr9 u_fwcq_rr9 (
        .req_vec            (fwcq_req_vec                      ),
        .ptr                (fwcq_arb_result                   ),
        .arb_done           (fwcq_arb_state == FWCQ_ARB_DONE   ),
        .arb_next           (fwcq_arb_state_nxt == FWCQ_ARB_DONE),
        .req_rot            (relative_req                      ),
        .ptr_nxt            (fwcq_arb_result_nxt               ),
        .gnt_vec            (fwcq_gnt_vec                      )
    );
    assign fwcq_push     = fwcq_arb_state == FWCQ_ARB_DONE;
    assign fwcq_push_eop = fwcq_push;
    assign fwcq_push_ptr = (fwcq_arb_result > 4'd8) ? 4'd8 : fwcq_arb_result;
    assign fwcq_push_vec = {admin_fwcq_data,mcu7_fwcq_data,mcu6_fwcq_data,mcu5_fwcq_data,mcu4_fwcq_data,
                            mcu3_fwcq_data,mcu2_fwcq_data,mcu1_fwcq_data,mcu0_fwcq_data};
    assign fwcq_push_data = fwcq_push_vec[fwcq_push_ptr*160 +: 160];
    assign mcu0_fwcq_release  = fwcq_gnt_vec[0];
    assign mcu1_fwcq_release  = fwcq_gnt_vec[1];
    assign mcu2_fwcq_release  = fwcq_gnt_vec[2];
    assign mcu3_fwcq_release  = fwcq_gnt_vec[3];
    assign mcu4_fwcq_release  = fwcq_gnt_vec[4];
    assign mcu5_fwcq_release  = fwcq_gnt_vec[5];
    assign mcu6_fwcq_release  = fwcq_gnt_vec[6];
    assign mcu7_fwcq_release  = fwcq_gnt_vec[7];
    assign admin_fwcq_release = fwcq_gnt_vec[8];

    assign msix_table_read    = is_msix_table_read || iip_msix_table_read;
    assign msix_table_ctrl    = ({7{is_msix_table_read}} & is_msix_table_ctrl) | ({7{iip_msix_table_read}} & iip_msix_table_ctrl);
    assign msix_table_vector  = ({QUEUE_NUM_LOG{is_msix_table_read}} & is_msix_table_vector) | ({QUEUE_NUM_LOG{iip_msix_table_read}} & iip_msix_table_vector);

    store_cq #(
        .QUEUE_NUM     (QUEUE_NUM    ),
        .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
        ) fwcq_inst (
        .clk                (clk                ),
        .rst_n              (rst_n              ),
        .ctrl_rst_n_vec     (ctrl_rst_n_vec     ),
        .delete_phy_sq_true (delete_phy_sq_true ),
        .delete_phy_sq_id   (delete_phy_sq_id   ),
        .phy_sq_disable_vec (phy_sq_disable_vec ),
        .push               (fwcq_push          ),
        .push_data          (fwcq_push_data     ),
        .pop                (fwcq_pop           ),
        .pop_data           (fwcq_pop_data      ),
        .pop_data_valid     (fwcq_pop_data_valid),
        .full               (fwcq_full          ),
        .empty              (fwcq_empty         ),
        .slp_i              (slp_i              ),
        .sd_i               (sd_i               ),
        .dslplv_i           (dslplv_i           ),
        .dft_scan_en_i      (dft_scan_en_i      ),
        .dft_mbist_mode_i   (dft_mbist_mode_i   ),
        .dft_scan_mode_i    (dft_scan_mode_i    ),
        .uhd2prf_rtsel_i    (uhd2prf_rtsel_i    ),
        .uhd2prf_wtsel_i    (uhd2prf_wtsel_i    ),
        .uhd2prf_mtsel_i    (uhd2prf_mtsel_i    )
    );

    store_cq #(
        .QUEUE_NUM     (QUEUE_NUM    ),
        .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
        ) dmacq_inst (
        .clk                (clk                 ),
        .rst_n              (rst_n               ),
        .ctrl_rst_n_vec     (ctrl_rst_n_vec      ),
        .delete_phy_sq_true (delete_phy_sq_true  ),
        .delete_phy_sq_id   (delete_phy_sq_id    ),
        .phy_sq_disable_vec (phy_sq_disable_vec  ),
        .push               (dmacq_push          ),
        .push_data          (dmacq_push_data     ),
        .pop                (dmacq_pop           ),
        .pop_data           (dmacq_pop_data      ),
        .pop_data_valid     (dmacq_pop_data_valid),
        .full               (dmacq_full          ),
        .empty              (dmacq_empty         ),
        .slp_i              (slp_i               ),
        .sd_i               (sd_i                ),
        .dslplv_i           (dslplv_i            ),
        .dft_scan_en_i      (dft_scan_en_i       ),
        .dft_mbist_mode_i   (dft_mbist_mode_i    ),
        .dft_scan_mode_i    (dft_scan_mode_i     ),
        .uhd2prf_rtsel_i    (uhd2prf_rtsel_i     ),
        .uhd2prf_wtsel_i    (uhd2prf_wtsel_i     ),
        .uhd2prf_mtsel_i    (uhd2prf_mtsel_i     )
    );

    store_cq #(
        .QUEUE_NUM     (QUEUE_NUM    ),
        .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
        ) ldcq_inst (
        .clk                (clk                ),
        .rst_n              (rst_n              ),
        .ctrl_rst_n_vec     (ctrl_rst_n_vec     ),
        .delete_phy_sq_true (delete_phy_sq_true ),
        .delete_phy_sq_id   (delete_phy_sq_id   ),
        .phy_sq_disable_vec (phy_sq_disable_vec ),
        .push               (ldcq_push          ),
        .push_data          (ldcq_push_data     ),
        .pop                (ldcq_pop           ),
        .pop_data           (ldcq_pop_data      ),
        .pop_data_valid     (ldcq_pop_data_valid),
        .full               (ldcq_full          ),
        .empty              (ldcq_empty         ),
        .slp_i              (slp_i              ),
        .sd_i               (sd_i               ),
        .dslplv_i           (dslplv_i           ),
        .dft_scan_en_i      (dft_scan_en_i      ),
        .dft_mbist_mode_i   (dft_mbist_mode_i   ),
        .dft_scan_mode_i    (dft_scan_mode_i    ),
        .uhd2prf_rtsel_i    (uhd2prf_rtsel_i    ),
        .uhd2prf_wtsel_i    (uhd2prf_wtsel_i    ),
        .uhd2prf_mtsel_i    (uhd2prf_mtsel_i    )
    );

    cq_completor #(
        .QUEUE_NUM     (QUEUE_NUM    ),
        .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
        ) cq_completor_inst (
        .clk                        (clk                   ),
        .rst_n                      (rst_n                 ),

        .fwcq_empty                 (fwcq_empty            ),
        .fwcq_pop                   (fwcq_pop              ),
        .fwcq_pop_data              (fwcq_pop_data         ),
        .fwcq_pop_data_valid        (fwcq_pop_data_valid   ),
        .dmacq_empty                (dmacq_empty           ),
        .dmacq_pop                  (dmacq_pop             ),
        .dmacq_pop_data             (dmacq_pop_data        ),
        .dmacq_pop_data_valid       (dmacq_pop_data_valid  ),
        .ldcq_empty                 (ldcq_empty            ),
        .ldcq_pop                   (ldcq_pop              ),
        .ldcq_pop_data              (ldcq_pop_data         ),
        .ldcq_pop_data_valid        (ldcq_pop_data_valid   ),

        .delete_phy_sq_true         (delete_phy_sq_true    ),
        .delete_phy_sq_id           (delete_phy_sq_id      ),

        .sent_fifo_full             (sent_fifo_full        ),
        .sent_fifo_push             (sent_fifo_push        ),
        .sent_fifo_push_ctrl_id     (sent_fifo_push_ctrl_id),
        .sent_fifo_push_data        (sent_fifo_wdata       ),
        .sent_fifo_push_data_valid  (sent_fifo_wdata_valid ),
        .sent_fifo_push_data_source (sent_fifo_wdata_source)
      );
    nvmc_cq_ctrl_top #(
        .QUEUE_NUM     (QUEUE_NUM    ),
        .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
        ) cq_ctrl_top_inst (
        .clk                          (clk                         ),
        .rst_n                        (rst_n                       ),
        .ctrl_rst_n_vec               (ctrl_rst_n_vec              ),

        .ctrl_port_id_vec             (ctrl_port_id_vec            ),
        .ctrl_mps_vec                 (ctrl_mps_vec                ),
        .ctrl_cmb_valid_vec           (ctrl_cmb_valid_vec          ),
        .ctrl_cmb_cqs_vec             (ctrl_cmb_cqs_vec            ),
        .ctrl_cmb_lists_vec           (ctrl_cmb_lists_vec          ),
        .ctrl_cmb_start_addr_vec      (ctrl_cmb_start_addr_vec     ),
        .ctrl_cmb_end_addr_vec        (ctrl_cmb_end_addr_vec       ),

        .admin_cq_en_vec              (admin_cq_en_vec             ),
        .admin_cq_base_addr_vec       (admin_cq_base_addr_vec      ),
        .admin_cq_size_vec            (admin_cq_size_vec           ),
        .admin_cq_tail_ptr_vec        (admin_cq_tail_ptr_vec       ),
        .admin_cq_head_ptr_vec        (admin_cq_head_ptr_vec       ),
        .admin_cq_empty_vec           (admin_cq_empty_vec          ),
        .admin_cq_hdbl_wr_vec         (admin_cq_hdbl_wr_vec        ),
        .admin_cq_almost_full_thr_vec (admin_cq_almost_full_thr_vec),

        .phy_cq_en_vec                (phy_cq_en_vec               ),
        .phy_cq_base_addr_vec         (phy_cq_base_addr_vec        ),
        .phy_cq_size_vec              (phy_cq_size_vec             ),
        .phy_cq_vector_vec            (phy_cq_vector_vec           ),
        .phy_cq_ctrl_id_vec           (phy_cq_ctrl_id_vec          ),
        .phy_cq_contiguous_vec        (phy_cq_contiguous_vec       ),
        .phy_cq_tail_ptr_vec          (phy_cq_tail_ptr_vec         ),
        .phy_cq_head_ptr_vec          (phy_cq_head_ptr_vec         ),
        .phy_cq_empty_vec             (phy_cq_empty_vec            ),
        .phy_cq_hdbl_wr_vec           (phy_cq_hdbl_wr_vec          ),
        .phy_cq_almost_full_thr_vec   (phy_cq_almost_full_thr_vec  ),

        .admin_sq_head_ptr_vec        (admin_sq_head_ptr_vec       ),

        .phy_sq_en_vec                (phy_sq_en_vec               ),
        .phy_sq_head_ptr_vec          (phy_sq_head_ptr_vec         ),

        .cq_buffer_base_addr          (cq_buffer_base_addr         ),
        .cq_buffer_size               (cq_buffer_size              ),
        .cq_buffer_head_wr            (cq_buffer_head_wr           ),
        .cq_buffer_head               (cq_buffer_head              ),
        .cq_buffer_tail               (cq_buffer_tail              ),

        .intr_clr_mask                (intr_clr_mask               ),
        .intr_clr_mask_qid            (intr_clr_mask_qid           ),
        .intr_cq_almost_full          (intr_cq_almost_full         ),
        .intr_status_phy_cq           (intr_status_phy_cq          ),
        .intr_status_admin_cq         (intr_status_admin_cq        ),

        .delete_phy_sq_true           (delete_phy_sq_true          ),
        .delete_phy_sq_id             (delete_phy_sq_id            ),

        .sent_fifo_push               (sent_fifo_push              ),
        .sent_fifo_wdata              (sent_fifo_wdata             ),
        .sent_fifo_wdata_valid        (sent_fifo_wdata_valid       ),
        .sent_fifo_wdata_source       (sent_fifo_wdata_source      ),
        .sent_fifo_full               (sent_fifo_full              ),

        .cq_update_wr_req             (cq_update_wr_req            ),
        .cq_update_wr_addr            (cq_update_wr_addr           ),
        .cq_update_wr_size            (cq_update_wr_size           ),
        .cq_update_wr_int_id           (cq_update_wr_int_id          ),
        .cq_update_wr_user            (cq_update_wr_user           ),
        .cq_update_wr_data            (cq_update_wr_data           ),
        .cq_update_wr_ack             (cq_update_wr_ack            ),
        .cq_update_bresp_wrbuser      (cq_update_bresp_wrbuser     ),
        .cq_update_bresp_wr_ret_id      (cq_update_bresp_wr_ret_id     ),
        .cq_update_bresp_wrbresp      (cq_update_bresp_wrbresp     ),
        .cq_update_bresp_wrvalid      (cq_update_bresp_wrvalid     ),

        .prp_rd_req                   (cq_prp_rd_req               ),
        .prp_rd_addr                  (cq_prp_rd_addr              ),
        .prp_rd_size                  (cq_prp_rd_size              ),
        .prp_rd_int_id                 (cq_prp_rd_int_id             ),
        .prp_rd_aruser                (cq_prp_rd_aruser            ),
        .prp_rd_ack                   (cq_prp_rd_ack               ),
        .prp_rd_ruser                 (cq_prp_rd_ruser             ),
        .prp_rd_data                  (cq_prp_rd_data              ),
        .prp_rd_resp                  (cq_prp_rd_resp              ),
        .prp_rd_ret_id                 (cq_prp_rd_ret_id             ),
        .prp_rd_dval                  (cq_prp_rd_dval              ),
        .prp_rd_eop                   (cq_prp_rd_eop               ),

        .cq_back_wr_req               (cq_back_wr_req              ),
        .cq_back_wr_addr              (cq_back_wr_addr             ),
        .cq_back_wr_size              (cq_back_wr_size             ),
        .cq_back_wr_int_id             (cq_back_wr_int_id            ),
        .cq_back_wr_user              (cq_back_wr_user             ),
        .cq_back_wr_data              (cq_back_wr_data             ),
        .cq_back_wr_ack               (cq_back_wr_ack              ),
        .cq_back_bresp_wrbuser        (cq_back_bresp_wrbuser       ),
        .cq_back_bresp_wr_ret_id        (cq_back_bresp_wr_ret_id       ),
        .cq_back_bresp_wrbresp        (cq_back_bresp_wrbresp       ),
        .cq_back_bresp_wrvalid        (cq_back_bresp_wrvalid       ),

        .rls_read_cq                  (rls_read_cq                 ),

        .dmacq_release_valid          (dmacq_release_valid         ),
        .dmacq_release_inf            (dmacq_release_inf           ),
        .dmacq_release_ready          (dmacq_release_ready         ),

        .ldcq_release_valid           (ldcq_release_valid          ),
        .ldcq_release_inf             (ldcq_release_inf            ),
        .ldcq_release_ready           (ldcq_release_ready          ),

        .resp_err_cq_back             (resp_err_cq_back            ),
        .resp_err_cq_back_phy_cq      (resp_err_cq_back_phy_cq     ),

        .resp_err_cq_wr               (resp_err_cq_wr              ),
        .resp_err_cq_wr_phy_cq        (resp_err_cq_wr_phy_cq       ),
        .resp_err_prp_rd              (resp_err_prp_rd             ),
        .resp_err_prp_rd_phy_cq       (resp_err_prp_rd_phy_cq      ),

        .intr_trigger                 (intr_trigger                ),
        .intr_inf                     (intr_inf                    ),
        .slp_i                        (slp_i                       ),
        .sd_i                         (sd_i                        ),
        .dslplv_i                     (dslplv_i                    ),
        .dft_scan_en_i                (dft_scan_en_i               ),
        .dft_mbist_mode_i             (dft_mbist_mode_i            ),
        .dft_scan_mode_i              (dft_scan_mode_i             ),
        .uhd2prf_rtsel_i              (uhd2prf_rtsel_i             ),
        .uhd2prf_wtsel_i              (uhd2prf_wtsel_i             ),
        .uhd2prf_mtsel_i              (uhd2prf_mtsel_i             )
    );

    nvmc_intr_process #(
        .QUEUE_NUM     (QUEUE_NUM    ),
        .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
        ) intr_process_inst (
        .clk                         (clk                     ),
        .rst_n                       (rst_n                   ),
        .ctrl_rst_n_vec              (ctrl_rst_n_vec          ),
        .nvmc_us_cnt_thr             (nvmc_us_cnt_thr         ),

        .ctrl_port_id_vec            (ctrl_port_id_vec        ),
        .ctrl_msi_en_vec             (ctrl_msi_en_vec         ),
        .ctrl_msix_en_vec            (ctrl_msix_en_vec        ),
        .ctrl_intr_mask_vec          (ctrl_msi_intx_mask_vec  ),
        .ctrl_msix_vec0_mask_vec     (ctrl_msix_vec0_mask_vec ),
        .ctrl_msix_funmask_vec       (ctrl_msix_funmask_vec   ),
        .ctrl_phy_cq_bit_map_vec     (ctrl_phy_cq_bit_map_vec ),

        .pcie0_reg_wr                (pcie0_reg_wr            ),
        .pcie0_reg_waddr             (pcie0_reg_waddr         ),
        .pcie0_reg_wdata             (pcie0_reg_wdata         ),
        .pcie0_intx_set_vec          (pcie0_intx_set_vec      ),
        .pcie1_reg_wr                (pcie1_reg_wr            ),
        .pcie1_reg_waddr             (pcie1_reg_waddr         ),
        .pcie1_reg_wdata             (pcie1_reg_wdata         ),
        .pcie1_intx_set_vec          (pcie1_intx_set_vec      ),

        .msix_table_read             (iip_msix_table_read     ),
        .msix_table_ctrl             (iip_msix_table_ctrl     ),
        .msix_table_vector           (iip_msix_table_vector   ),
        .msix_intr_mask              (msix_intr_mask          ),
        .msix_table_read_ack         (msix_table_read_ack     ),
        .msix_mask_wr                (msix_mask_wr            ),
        .msix_mask_wr_ctrl           (msix_mask_wr_ctrl       ),
        .msix_mask_wr_vec            (msix_mask_wr_vec        ),
        .msix_mask_wr_data           (msix_mask_wr_data       ),

        .ctrl_intr_time_thr_vec      (ctrl_intr_time_thr_vec  ),
        .ctrl_intr_num_thr_vec       (ctrl_intr_num_thr_vec   ),

        .admin_cq_en_vec             (admin_cq_en_vec         ),
        .admin_cq_intr_en_vec        (admin_cq_intr_en_vec    ),
        .admin_cq_empty_vec          (admin_cq_empty_vec      ),

        .phy_cq_en_vec               (phy_cq_en_vec           ),
        .phy_cq_intr_en_vec          (phy_cq_intr_en_vec      ),
        .phy_cq_vector_vec           (phy_cq_vector_vec       ),
        .phy_cq_ctrl_id_vec          (phy_cq_ctrl_id_vec      ),
        .phy_cq_empty_vec            (phy_cq_empty_vec        ),

        .phy_cq_dist_clear           (phy_cq_dist_clear       ),
        .phy_cq_dist_clear_ctrl      (phy_cq_dist_clear_ctrl  ),

        .csr_creat_phy_cq            (csr_creat_phy_cq        ),
        .csr_creat_phy_cq_id         (csr_creat_phy_cq_id     ),

        .csr_delete_phy_cq           (csr_delete_phy_cq       ),
        .csr_delete_phy_cq_id        (csr_delete_phy_cq_id    ),

        .csr_intr_cc_wr              (csr_intr_cc_wr          ),
        .csr_intr_cc_update          (csr_intr_cc_update      ),
        .csr_intr_cc_en              (csr_intr_cc_en          ),
        .csr_intr_cc_ctrl            (csr_intr_cc_ctrl        ),
        .csr_intr_cc_vector          (csr_intr_cc_vector      ),

        .csr_custom_coalesce_en      (csr_custom_coalesce_en  ),
        .csr_custom_coalesce_time    (csr_custom_coalesce_time),

        .moniter_wr                  (moniter_wr              ),
        .moniter_time_thr            (moniter_time_thr        ),
        .moniter_ctrl                (moniter_ctrl            ),
        .moniter_finish_flag         (moniter_finish_flag     ),
        .moniter_rec_intr_cnt_latch  (moniter_rec_intr_cnt    ),
        .moniter_sent_intr_cnt_latch (moniter_sent_intr_cnt   ),

        .intr_trigger                (intr_trigger            ),
        .intr_inf                    (intr_inf                ),

        .intr_fifo_push              (intr_fifo_push          ),
        .intr_fifo_wdata             (intr_fifo_wdata         ),
        .intr_fifo_full              (intr_fifo_full          ),

        .pend_set_fifo_push          (pend_set_fifo_push      ),
        .pend_set_fifo_wdata         (pend_set_fifo_wdata     ),
        .pend_set_fifo_full          (pend_set_fifo_full      ),
        .pend_clear                  (pend_clear              ),
        .pend_clear_ctrl             (pend_clear_ctrl         ),
        .pend_clear_vector           (pend_clear_vector       )
    );
    nvmc_intr_table #(
        .QUEUE_NUM     (QUEUE_NUM    ),
        .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
    ) nvmc_intr_table_inst (
        .clk                     (clk                    ),
        .rst_n                   (rst_n                  ),
        .ctrl_rst_n_vec          (ctrl_rst_n_vec         ),
        .ctrl_msi_intx_mask_vec  (ctrl_msi_intx_mask_vec ),

        .mcu_intr_inf_rd         (mcu_intr_inf_rd        ),
        .mcu_intr_inf_ctrl       (mcu_intr_inf_ctrl      ),
        .mcu_intr_inf_vector     (mcu_intr_inf_vector    ),
        .mcu_intr_inf_rd_done    (mcu_intr_inf_rd_done   ),
        .intr_address            (intr_address           ),
        .intr_data               (intr_data              ),
        .intr_ctrl_inf           (intr_ctrl_inf          ),

        .pcie0_reg_wr            (pcie0_reg_wr           ),
        .pcie0_reg_waddr         (pcie0_reg_waddr        ),
        .pcie0_reg_wdata         (pcie0_reg_wdata        ),
        .pcie1_reg_wr            (pcie1_reg_wr           ),
        .pcie1_reg_waddr         (pcie1_reg_waddr        ),
        .pcie1_reg_wdata         (pcie1_reg_wdata        ),
        .msix_mask_wr            (msix_mask_wr           ),
        .msix_mask_wr_ctrl       (msix_mask_wr_ctrl      ),
        .msix_mask_wr_vec        (msix_mask_wr_vec       ),
        .msix_mask_wr_data       (msix_mask_wr_data      ),

        .ctrl_msi_en_vec         (ctrl_msi_en_vec        ),
        .ctrl_msi_addr_vec       (ctrl_msi_addr_vec      ),
        .ctrl_msi_data_vec       (ctrl_msi_data_vec      ),
        .ctrl_multi_msi_num_vec  (ctrl_multi_msi_num_vec ),
        .ctrl_msix_en_vec        (ctrl_msix_en_vec       ),
        .ctrl_msix_vec0_mask_vec (ctrl_msix_vec0_mask_vec),
        .ctrl_msix_funmask_vec   (ctrl_msix_funmask_vec  ),


        .phy_cq_dist            (phy_cq_dist           ),
        .phy_cq_dist_ctrl       (phy_cq_dist_ctrl      ),
        .phy_cq_dist_num        (phy_cq_dist_num       ),
        .phy_cq_dist_done       (phy_cq_dist_done_pulse),
        .phy_cq_dist_clear      (phy_cq_dist_clear     ),
        .phy_cq_dist_clear_ctrl (phy_cq_dist_clear_ctrl),

        .pend_set_fifo_push     (pend_set_fifo_push    ),
        .pend_set_fifo_wdata    (pend_set_fifo_wdata   ),
        .pend_set_fifo_full     (pend_set_fifo_full    ),
        .pend_clear             (pend_clear            ),
        .pend_clear_ctrl        (pend_clear_ctrl       ),
        .pend_clear_vector      (pend_clear_vector     ),

        .msix_table_read        (msix_table_read       ),
        .msix_table_ctrl        (msix_table_ctrl       ),
        .msix_table_vector      (msix_table_vector     ),
        .msix_intr_addr         (msix_intr_addr        ),
        .msix_intr_data         (msix_intr_data        ),
        .msix_intr_mask         (msix_intr_mask        ),
        .msix_table_read_ack    (msix_table_read_ack   ),

        .axi_s_msix_arid        (axi_s_msix_arid       ),
        .axi_s_msix_aruser      (axi_s_msix_aruser     ),
        .axi_s_msix_araddr      (axi_s_msix_araddr     ),
        .axi_s_msix_arlen       (axi_s_msix_arlen      ),
        .axi_s_msix_arsize      (axi_s_msix_arsize     ),
        .axi_s_msix_arburst     (axi_s_msix_arburst    ),
        .axi_s_msix_arvalid     (axi_s_msix_arvalid    ),
        .axi_s_msix_arready     (axi_s_msix_arready    ),

        .axi_s_msix_rid         (axi_s_msix_rid        ),
        .axi_s_msix_ruser       (axi_s_msix_ruser      ),
        .axi_s_msix_rdata       (axi_s_msix_rdata      ),
        .axi_s_msix_rresp       (axi_s_msix_rresp      ),
        .axi_s_msix_rlast       (axi_s_msix_rlast      ),
        .axi_s_msix_rvalid      (axi_s_msix_rvalid     ),
        .axi_s_msix_rready      (axi_s_msix_rready     ),

        .axi_s_msix_awid        (axi_s_msix_awid       ),
        .axi_s_msix_awuser      (axi_s_msix_awuser     ),
        .axi_s_msix_awaddr      (axi_s_msix_awaddr     ),
        .axi_s_msix_awlen       (axi_s_msix_awlen      ),
        .axi_s_msix_awsize      (axi_s_msix_awsize     ),
        .axi_s_msix_awburst     (axi_s_msix_awburst    ),
        .axi_s_msix_awvalid     (axi_s_msix_awvalid    ),
        .axi_s_msix_awready     (axi_s_msix_awready    ),

        .axi_s_msix_wid         (axi_s_msix_wid        ),
        .axi_s_msix_wdata       (axi_s_msix_wdata      ),
        .axi_s_msix_wstrb       (axi_s_msix_wstrb      ),
        .axi_s_msix_wlast       (axi_s_msix_wlast      ),
        .axi_s_msix_wvalid      (axi_s_msix_wvalid     ),
        .axi_s_msix_wready      (axi_s_msix_wready     ),

        .axi_s_msix_bid         (axi_s_msix_bid        ),
        .axi_s_msix_buser       (axi_s_msix_buser      ),
        .axi_s_msix_bresp       (axi_s_msix_bresp      ),
        .axi_s_msix_bvalid      (axi_s_msix_bvalid     ),
        .axi_s_msix_bready      (axi_s_msix_bready     ),

        .slp_i                  (slp_i                 ),
        .sd_i                   (sd_i                  ),
        .dslplv_i               (dslplv_i              ),
        .dft_scan_en_i          (dft_scan_en_i         ),
        .dft_mbist_mode_i       (dft_mbist_mode_i      ),
        .dft_scan_mode_i        (dft_scan_mode_i       ),
        .uhd2prf_rtsel_i        (uhd2prf_rtsel_i       ),
        .uhd2prf_wtsel_i        (uhd2prf_wtsel_i       ),
        .uhd2prf_mtsel_i        (uhd2prf_mtsel_i       )
    );

    intr_sent #(
        .QUEUE_NUM     (QUEUE_NUM    ),
        .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
    ) intr_sent_inst (
        .clk                    (clk                      ),
        .rst_n                  (rst_n                    ),
        .ctrl_rst_n_vec         (ctrl_rst_n_vec           ),
        .ctrl_port_id_vec       (ctrl_port_id_vec         ),
        .ctrl_msi_en_vec        (ctrl_msi_en_vec          ),
        .ctrl_msix_en_vec       (ctrl_msix_en_vec         ),
        .ctrl_msi_addr_vec      (ctrl_msi_addr_vec        ),
        .ctrl_msi_data_vec      (ctrl_msi_data_vec        ),
        .ctrl_multi_msi_num_vec (ctrl_multi_msi_num_vec   ),

        .intr_fifo_push         (intr_fifo_push           ),
        .intr_fifo_wdata        (intr_fifo_wdata          ),
        .intr_fifo_full         (intr_fifo_full           ),

        .iip_msix_table_read    (iip_msix_table_read      ),

        .msix_table_read        (is_msix_table_read       ),
        .msix_table_ctrl        (is_msix_table_ctrl       ),
        .msix_table_vector      (is_msix_table_vector     ),
        .msix_intr_addr         (msix_intr_addr           ),
        .msix_intr_data         (msix_intr_data           ),
        .msix_table_read_ack    (msix_table_read_ack      ),

        .intr_update_wr_req     (intr_update_wr_req       ),
        .intr_update_wr_addr    (intr_update_wr_addr      ),
        .intr_update_wr_size    (intr_update_wr_size      ),
        .intr_update_wr_int_id   (intr_update_wr_int_id     ),
        .intr_update_wr_user    (intr_update_wr_user      ),
        .intr_update_wr_data    (intr_update_wr_data      ),
        .intr_update_wr_ack     (intr_update_wr_ack       ),
        .bresp_wrbuser          (intr_update_bresp_wrbuser),
        .bresp_wr_ret_id          (intr_update_bresp_wr_ret_id),
        .bresp_wrbresp          (intr_update_bresp_wrbresp),
        .bresp_wrvalid          (intr_update_bresp_wrvalid),
        .resp_err               (resp_err_intr_wr         ),
        .resp_err_vector        (resp_err_intr_wr_vector  )
    );
endmodule
