module nvmc_cq_ctrl_top #(
    parameter QUEUE_NUM     = 256,
    parameter QUEUE_NUM_LOG = 9
)(
    input                        clk,
    input                        rst_n,
    input  [127:0]               ctrl_rst_n_vec,

    input  [127:0]               ctrl_port_id_vec,
    input  [3:0]                 ctrl_mps_vec[127:0],
    input  [1:0]                 ctrl_cmb_valid_vec,
    input  [1:0]                 ctrl_cmb_cqs_vec,
    input  [1:0]                 ctrl_cmb_lists_vec,
    input  [63:0]                ctrl_cmb_start_addr_vec[1:0],
    input  [63:0]                ctrl_cmb_end_addr_vec[1:0],

    input  [127:0]               admin_cq_en_vec,
    input  [63:0]                admin_cq_base_addr_vec[127:0],
    input  [15:0]                admin_cq_size_vec[127:0],
    output [15:0]                admin_cq_tail_ptr_vec[127:0],
    input  [15:0]                admin_cq_head_ptr_vec[127:0],
    output [127:0]               admin_cq_empty_vec,
    input  [127:0]               admin_cq_hdbl_wr_vec,
    input  [15:0]                admin_cq_almost_full_thr_vec[127:0],

    input  [QUEUE_NUM-1:0]       phy_cq_en_vec,
    input  [63:0]                phy_cq_base_addr_vec[QUEUE_NUM-1:0],
    input  [15:0]                phy_cq_size_vec[QUEUE_NUM-1:0],
    input  [15:0]                phy_cq_vector_vec[QUEUE_NUM-1:0],
    input  [6:0]                 phy_cq_ctrl_id_vec[QUEUE_NUM-1:0],
    input  [QUEUE_NUM-1:0]       phy_cq_contiguous_vec,
    output [15:0]                phy_cq_tail_ptr_vec[QUEUE_NUM-1:0],
    input  [15:0]                phy_cq_head_ptr_vec[QUEUE_NUM-1:0],
    output [QUEUE_NUM-1:0]       phy_cq_empty_vec,
    input  [QUEUE_NUM-1:0]       phy_cq_hdbl_wr_vec,
    input  [12:0]                phy_cq_almost_full_thr_vec[QUEUE_NUM-1:0],

    input  [15:0]                admin_sq_head_ptr_vec[127:0],

    input  [QUEUE_NUM-1:0]       phy_sq_en_vec,
    input  [15:0]                phy_sq_head_ptr_vec[QUEUE_NUM-1:0],

    output                       delete_phy_sq_true,
    output [QUEUE_NUM_LOG-2:0]   delete_phy_sq_id,

    input                        sent_fifo_push,
    input  [159:0]               sent_fifo_wdata,
    input                        sent_fifo_wdata_valid,
    input  [1:0]                 sent_fifo_wdata_source,
    output                       sent_fifo_full,

    input  [63:0]                cq_buffer_base_addr,
    input  [15:0]                cq_buffer_size,
    input                        cq_buffer_head_wr,
    input  [15:0]                cq_buffer_head,
    output [15:0]                cq_buffer_tail,

    input                        intr_clr_mask,
    input  [15:0]                intr_clr_mask_qid,
    output                       intr_cq_almost_full,
    output [255:0]               intr_status_phy_cq,
    output [127:0]               intr_status_admin_cq,

    output                       cq_update_wr_req,
    output [63:0]                cq_update_wr_addr,
    output [12:0]                cq_update_wr_size,
    output [19:0]                cq_update_wr_int_id,
    output [9:0]                 cq_update_wr_user,
    output [511:0]               cq_update_wr_data,
    input                        cq_update_wr_ack,
    input  [9:0]                 cq_update_bresp_wrbuser,
    input  [19:0]                cq_update_bresp_wr_ret_id,
    input  [1:0]                 cq_update_bresp_wrbresp,
    input                        cq_update_bresp_wrvalid,

    output                       prp_rd_req,
    output [63:0]                prp_rd_addr,
    output [12:0]                prp_rd_size,
    output [19:0]                prp_rd_int_id,
    output [9:0]                 prp_rd_aruser,
    input                        prp_rd_ack,
    input  [9:0]                 prp_rd_ruser,
    input  [511:0]               prp_rd_data,
    input  [1:0]                 prp_rd_resp,
    input  [19:0]                prp_rd_ret_id,
    input                        prp_rd_dval,
    input                        prp_rd_eop,

    output                       cq_back_wr_req,
    output [63:0]                cq_back_wr_addr,
    output [12:0]                cq_back_wr_size,
    output [19:0]                cq_back_wr_int_id,
    output [7:0]                 cq_back_wr_user,
    output [255:0]               cq_back_wr_data,
    input                        cq_back_wr_ack,
    input  [7:0]                 cq_back_bresp_wrbuser,
    input  [19:0]                cq_back_bresp_wr_ret_id,
    input  [1:0]                 cq_back_bresp_wrbresp,
    input                        cq_back_bresp_wrvalid,

    output                       rls_read_cq,

    output                       dmacq_release_valid,
    output [2:0]                 dmacq_release_inf,
    input                        dmacq_release_ready,

    output                       ldcq_release_valid,
    output [2:0]                 ldcq_release_inf,
    input                        ldcq_release_ready,


    output                       intr_trigger,
    output [QUEUE_NUM_LOG*2+7:0] intr_inf,

    output                       resp_err_cq_wr,
    output [15:0]                resp_err_cq_wr_phy_cq,
    output                       resp_err_prp_rd,
    output [15:0]                resp_err_prp_rd_phy_cq,

    output                       resp_err_cq_back,
    output [15:0]                resp_err_cq_back_phy_cq,

    input                        slp_i,
    input                        sd_i,
    input                        dslplv_i,
    input                        dft_scan_en_i,
    input                        dft_mbist_mode_i,
    input                        dft_scan_mode_i,
    input  [2:0]                 uhd2prf_rtsel_i,
    input  [2:0]                 uhd2prf_wtsel_i,
    input  [1:0]                 uhd2prf_mtsel_i

);
    wire [63:0]              phy_cq_prp_vec[QUEUE_NUM-1:0];
    wire [QUEUE_NUM-1:0]     phy_cq_prp_valid_vec;
    wire                     prp_over;
    wire [QUEUE_NUM_LOG-2:0] prp_over_phy_cq_id;


    reg  [QUEUE_NUM-1:0]     phy_cq_en_d_vec;
    wire [QUEUE_NUM-1:0]     phy_cq_en_fall_vec;
    assign phy_cq_en_fall_vec = phy_cq_en_d_vec & ~phy_cq_en_vec;
    always@(posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            phy_cq_en_d_vec              <= {QUEUE_NUM{1'b0}};
        end else begin
            phy_cq_en_d_vec              <= phy_cq_en_vec;
        end
    end

    cq_fetch_prp #(
    .QUEUE_NUM     (QUEUE_NUM    ),
    .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
    ) cq_fetch_prp_inst (
    .*,




    .using_prp_valid_vec     (phy_cq_prp_valid_vec   ),
    .using_prp_vec           (phy_cq_prp_vec         ),

    .resp_err                (resp_err_prp_rd        ),
    .resp_err_phy_cq_id      (resp_err_prp_rd_phy_cq )
    );

    cq_sent #(
    .QUEUE_NUM     (QUEUE_NUM    ),
    .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
    ) cq_sent_inst (
    .clk                          (clk                         ),
    .rst_n                        (rst_n                       ),
    .ctrl_rst_n_vec               (ctrl_rst_n_vec              ),

    .ctrl_mps_vec                 (ctrl_mps_vec                ),
    .ctrl_cmb_valid_vec           (ctrl_cmb_valid_vec          ),
    .ctrl_cmb_cqs_vec             (ctrl_cmb_cqs_vec            ),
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
    .phy_cq_en_d_vec              (phy_cq_en_d_vec             ),
    .phy_cq_en_fall_vec           (phy_cq_en_fall_vec          ),
    .phy_cq_base_addr_vec         (phy_cq_base_addr_vec        ),
    .phy_cq_size_vec              (phy_cq_size_vec             ),
    .phy_cq_contiguous_vec        (phy_cq_contiguous_vec       ),
    .phy_cq_vector_vec            (phy_cq_vector_vec           ),
    .phy_cq_prp_vec               (phy_cq_prp_vec              ),
    .phy_cq_prp_valid_vec         (phy_cq_prp_valid_vec        ),
    .phy_cq_tail_ptr_vec          (phy_cq_tail_ptr_vec         ),
    .phy_cq_head_ptr_vec          (phy_cq_head_ptr_vec         ),
    .phy_cq_empty_vec             (phy_cq_empty_vec            ),
    .phy_cq_hdbl_wr_vec           (phy_cq_hdbl_wr_vec          ),
    .phy_cq_almost_full_thr_vec   (phy_cq_almost_full_thr_vec  ),
    .prp_over                     (prp_over                    ),
    .prp_over_phy_cq_id           (prp_over_phy_cq_id          ),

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
    .sent_fifo_full               (sent_fifo_full              ),
    .sent_fifo_wdata_valid        (sent_fifo_wdata_valid       ),
    .sent_fifo_wdata_source       (sent_fifo_wdata_source      ),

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

    .intr_trigger                 (intr_trigger                ),
    .intr_inf                     (intr_inf                    ),

    .resp_err_cq_wr               (resp_err_cq_wr              ),
    .resp_err_cq_wr_phy_cq        (resp_err_cq_wr_phy_cq       ),
    .resp_err_cq_back             (resp_err_cq_back            ),
    .resp_err_cq_back_phy_cq      (resp_err_cq_back_phy_cq     )

 );

endmodule
