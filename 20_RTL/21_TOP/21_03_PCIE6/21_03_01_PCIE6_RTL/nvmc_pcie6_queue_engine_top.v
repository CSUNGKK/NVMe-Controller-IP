module nvmc_pcie6_queue_engine_top #(
    parameter integer QUEUES = 2048,
    parameter integer QIDW   = 11
) (
    input  wire              clk,
    input  wire              rst_n,


    input  wire [15:0]       err_src_status,
    input  wire [15:0]       err_w1c_clear,
    input  wire [1:0]        err_aer_in,
    input  wire [1:0]        err_flr_req,
    input  wire [1:0]        err_flr_done,
    output wire [15:0]       err_status,
    output wire              err_fatal_summary,
    output wire [1:0]        err_aer_out,
    output wire [1:0]        err_flr_ack,


    input  wire [6:0]        func_id,
    input  wire [10:0]       io_q_id,
    input  wire [11:0]       flat_qid,
    output wire              func_port_id,
    output wire [5:0]        func_vf_id,
    output wire [10:0]       func_io_q_base,
    output wire [4:0]        func_io_q_count,
    output wire              flat_is_io,
    output wire              flat_is_vf_admin,
    output wire              flat_is_pf_admin,
    output wire              flat_port_id,
    output wire [6:0]        flat_func_id,
    output wire [3:0]        flat_io_index,
    output wire              io_q_port_id,
    output wire [6:0]        io_q_func_id,
    output wire [3:0]        io_q_index,
    output wire              io_q_valid,


    input  wire              cmb_req,
    input  wire              pmr_req,
    input  wire              cmb_cfg_wr,
    input  wire              cmb_cfg_port,
    input  wire [2:0]        cmb_cfg_fld,
    input  wire [63:0]       cmb_cfg_data,
    input  wire [63:0]       cmb_pmr_addr,


    input  wire              cmb_axi_arvalid,
    input  wire [63:0]       cmb_axi_araddr,
    input  wire              cmb_axi_awvalid,
    input  wire [63:0]       cmb_axi_awaddr,
    output wire              cmb_axi_gnt_arvalid,
    output wire              cmb_axi_gnt_awvalid,
    output wire              cmb_axi_block,
    input  wire              pmr_axi_arvalid,
    input  wire [63:0]       pmr_axi_araddr,
    input  wire              pmr_axi_awvalid,
    input  wire [63:0]       pmr_axi_awaddr,
    output wire              pmr_axi_gnt_arvalid,
    output wire              pmr_axi_gnt_awvalid,
    output wire              pmr_axi_block,
    output wire              guard_is_pf,
    output wire              guard_is_vf,
    output wire              cmb_allowed,
    output wire              pmr_allowed,
    output wire              vf_cmb_pmr_block,
    output wire              cmb_hit,
    output wire              pmr_hit,


    input  wire              q_cfg_wr,
    input  wire [QIDW-1:0]   q_cfg_qid,
    input  wire [2:0]        q_cfg_fld,
    input  wire [63:0]       q_cfg_data,


    input  wire              q_db_wr,
    input  wire [QIDW-1:0]   q_db_qid,
    input  wire [15:0]       q_db_tail,
    output wire [QUEUES-1:0] q_db_pulse,
    output wire [QUEUES-1:0] q_en,


    input  wire [QIDW-1:0]   q_rd_qid,
    output wire [63:0]       q_rd_base,
    output wire [15:0]       q_rd_size,
    output wire [15:0]       q_rd_head,
    output wire [15:0]       q_rd_tail,
    output wire [15:0]       q_rd_cqid,
    output wire [15:0]       q_rd_vector,
    output wire [6:0]        q_rd_ctrl,
    output wire              q_rd_port,
    output wire [3:0]        q_rd_index,
    output wire              q_rd_en,


    input  wire              cq_cfg_wr,
    input  wire [QIDW-1:0]   cq_cfg_qid,
    input  wire [2:0]        cq_cfg_fld,
    input  wire [63:0]       cq_cfg_data,
    input  wire [QIDW-1:0]   cq_rd_qid,
    input  wire [2:0]        cq_rd_fld,
    output wire [63:0]       cq_rd_data,
    output wire [QUEUES-1:0] cq_en_vec,
    output wire [QUEUES-1:0] cq_intr_en_vec,
    output wire [QUEUES-1:0] cq_contiguous_vec,
    output wire [63:0]       cq_base_vec[QUEUES-1:0],
    output wire [15:0]       cq_size_vec[QUEUES-1:0],
    output wire [15:0]       cq_vector_vec[QUEUES-1:0],
    output wire [6:0]        cq_ctrl_vec[QUEUES-1:0],
    output wire [12:0]       cq_af_vec[QUEUES-1:0],


    input  wire              cq_db_wr,
    input  wire [QIDW-1:0]   cq_db_qid,
    input  wire [15:0]       cq_db_tail,
    output wire [QUEUES-1:0] cq_db_pulse_vec,
    output wire [QUEUES-1:0] cq_hdbl_wr_vec,
    output wire [15:0]       cq_tail_vec[QUEUES-1:0],
    output wire              cq_inv_valid,
    output wire [QIDW-1:0]   cq_inv_qid,
    output wire [2:0]        cq_inv_err,


    input  wire [1:0]        pf_cfg_en,
    input  wire [1:0]        pf_cfg_wr,
    input  wire [1:0]        pf_cfg_sel,
    input  wire [63:0]       pf_cfg_base,
    input  wire [15:0]       pf_cfg_size,
    input  wire [15:0]       pf_cfg_head,
    input  wire [15:0]       pf_cfg_tail,
    input  wire [1:0]        pf_db_wr,
    input  wire [15:0]       pf_db_tail,
    output wire [1:0]        pf_q_en,
    output wire [63:0]       pf_q0_base,
    output wire [63:0]       pf_q1_base,
    output wire [15:0]       pf_q0_size,
    output wire [15:0]       pf_q1_size,
    output wire [15:0]       pf_q0_head,
    output wire [15:0]       pf_q1_head,
    output wire [15:0]       pf_q0_tail,
    output wire [15:0]       pf_q1_tail,


    input  wire              adm_cmd_valid,
    output wire              adm_cmd_ready,
    input  wire [511:0]      adm_cmd_data,
    input  wire              adm_cmd_admin_qid,
    input  wire [15:0]       adm_cmd_sq_head,
    input  wire              adm_cmd_event_valid,
    input  wire [15:0]       adm_cmd_event_info,
    output wire              adm_data_valid,
    input  wire              adm_data_ready,
    output wire [63:0]       adm_data_addr,
    output wire [511:0]      adm_data,
    output wire              adm_data_last,


    input  wire              acq_cfg_wr,
    input  wire [0:0]        acq_cfg_qid,
    input  wire [2:0]        acq_cfg_fld,
    input  wire [63:0]       acq_cfg_data,
    input  wire [0:0]        acq_rd_qid,
    input  wire [2:0]        acq_rd_fld,
    output wire [63:0]       acq_rd_data,
    input  wire              acq_db_wr,
    input  wire [0:0]        acq_db_qid,
    input  wire [15:0]       acq_db_tail,
    input  wire              acmp_valid,
    input  wire [0:0]        acmp_qid,
    input  wire [15:0]       acmp_status,
    input  wire [15:0]       acmp_sq_head,
    input  wire [15:0]       acmp_sq_id,
    input  wire [15:0]       acmp_cmd_id,
    input  wire [31:0]       acmp_dw2,
    input  wire [31:0]       acmp_dw3,
    output wire [15:0]       acq_head_vec[1:0],
    output wire [15:0]       acq_tail_vec[1:0],
    output wire              acq_full,
    output wire              acq_inv_valid,
    output wire [0:0]        acq_inv_qid,
    output wire [2:0]        acq_inv_err,
    output wire              acq_intr_valid,
    output wire              acq_intr_port,
    output wire [10:0]       acq_intr_vec,
    output wire [1:0]        acq_contiguous_vec,
    output wire [6:0]        acq_ctrl_vec[1:0],
    output wire [12:0]       acq_af_vec[1:0],
    output wire [1:0]        acq_db_pulse_vec,
    output wire [1:0]        acq_hdbl_wr_vec,


    output wire              m_req_valid,
    input  wire              m_req_ready,
    output wire [63:0]       m_req_addr,
    output wire [9:0]        m_req_size,
    output wire [19:0]       m_req_reqid,
    output wire [9:0]        m_req_aruser,
    input  wire [511:0]      m_rd_data,
    input  wire              m_rd_avail,
    output wire              m_rd_ready,
    input  wire [19:0]       m_rd_respid,
    input  wire [1:0]        m_rd_resp,
    input  wire [9:0]        m_rd_ruser,
    input  wire              m_rd_eop,


    input  wire              cmp_valid,
    input  wire [QIDW-1:0]   cmp_qid,
    input  wire [15:0]       cmp_status,
    input  wire [15:0]       cmp_sq_head,
    input  wire [15:0]       cmp_sq_id,
    input  wire [15:0]       cmp_cmd_id,
    input  wire [31:0]       cmp_dw2,
    input  wire [31:0]       cmp_dw3,


    output wire              m_cq_wr_valid,
    input  wire              m_cq_wr_ready,
    output wire [63:0]       m_cq_wr_addr,
    output wire [511:0]      m_cq_wr_data,
    output wire [63:0]       m_cq_wr_strb,
    output wire              m_cq_wr_last,
    output wire [QIDW-1:0]   m_cq_wr_reqid,
    output wire [15:0]       cq_head_vec[QUEUES-1:0],
    output wire              cq_full,


    output wire              cq_intr_valid,
    output wire              cq_intr_port,
    output wire [10:0]       cq_intr_vec,


    input  wire [5:0]        s_msix_awid,
    input  wire [63:0]       s_msix_awaddr,
    input  wire [7:0]        s_msix_awlen,
    input  wire [2:0]        s_msix_awsize,
    input  wire [1:0]        s_msix_awburst,
    input  wire              s_msix_awvalid,
    output wire              s_msix_awready,
    input  wire [127:0]      s_msix_wdata,
    input  wire [15:0]       s_msix_wstrb,
    input  wire              s_msix_wlast,
    input  wire              s_msix_wvalid,
    output wire              s_msix_wready,
    output wire [5:0]        s_msix_bid,
    output wire [1:0]        s_msix_bresp,
    output wire              s_msix_bvalid,
    input  wire              s_msix_bready,
    input  wire [5:0]        s_msix_arid,
    input  wire [63:0]       s_msix_araddr,
    input  wire [7:0]        s_msix_arlen,
    input  wire [2:0]        s_msix_arsize,
    input  wire [1:0]        s_msix_arburst,
    input  wire              s_msix_arvalid,
    output wire              s_msix_arready,
    output wire [5:0]        s_msix_rid,
    output wire [127:0]      s_msix_rdata,
    output wire [1:0]        s_msix_rresp,
    output wire              s_msix_rlast,
    output wire              s_msix_rvalid,
    input  wire              s_msix_rready,


    output wire [63:0]       msix_msg_addr,
    output wire [127:0]      msix_msg_data,
    output wire              msix_msg_valid,
    output wire [1:0]        msix_pending,
    input  wire [1:0]        msix_clr_pending,
    input  wire [10:0]       msix_clr_vec,


    output wire              m_cmd_valid,
    input  wire              m_cmd_ready,
    output wire [572:0]      m_cmd,


    output wire              med_rd_valid,
    input  wire              med_rd_ready,
    output wire [63:0]       med_rd_addr,
    input  wire [511:0]      med_rd_data,
    output wire              med_rd_last,
    output wire              med_wr_valid,
    input  wire              med_wr_ready,
    output wire [63:0]       med_wr_addr,
    output wire [511:0]      med_wr_data,
    output wire [63:0]       med_wr_strb,
    output wire              med_wr_last,
    output wire [7:0]        sq_fetch_err,


    output wire [15:0]       io_sq_head_ptr[QUEUES-1:0],
    output wire [15:0]       admin_sq_head_ptr[127:0]

`ifdef NVMC_DBG
    , output wire [3:0]         dbg_fetch_state
    , output wire               dbg_have_cmd0
    , output wire               dbg_no_empty0
    , output wire               dbg_pool_exist_cmd
    , output wire               dbg_cmd_buf_full
    , output wire [23:0]        dbg_current_sq_id
    , output wire [63:0]        dbg_sq_rd_addr
    , output wire               dbg_sel_sq_enable
    , output wire               dbg_sel_sq_not_empty
    , output wire [15:0]        dbg_tail0
    , output wire               dbg_en0
    , output wire [15:0]        dbg_req_head0
    , output wire               dbg_b1_not_empty
    , output wire               dbg_b1_enable
    , output wire [15:0]        dbg_b1_tail
    , output wire [15:0]        dbg_b1_head
    , output wire               dbg_adm_comp
    , output wire [15:0]        dbg_adm_status
    , output wire [31:0]        dbg_adm_dw2
    , output wire [2:0]         dbg_adm_state
    , output wire [7:0]         dbg_adm_opcode
    , output wire [10:0]        dbg_adm_qid
    , output wire               dbg_adm_qwr
`endif
);
    wire [63:0]       q_base_vec[QUEUES-1:0];
    wire [15:0]       q_size_vec[QUEUES-1:0];
    wire [15:0]       q_head_vec[QUEUES-1:0];
    wire [15:0]       q_tail_vec[QUEUES-1:0];
    wire [15:0]       q_cqid_vec[QUEUES-1:0];
    wire [15:0]       q_vector_vec[QUEUES-1:0];
    wire [6:0]        q_ctrl_vec[QUEUES-1:0];
    wire [QUEUES-1:0] q_port_vec;
    wire [3:0]        q_index_vec[QUEUES-1:0];

    wire              sq_cmd_valid;
    wire [572:0]      sq_cmd;
    wire              sq_cmd_ready;
    wire              r_adm_valid;
    wire [511:0]      r_adm_cmd;
    wire              r_adm_qid;
    wire              r_m_cmd_valid;
    wire [572:0]      r_m_cmd;
    wire              adm_valid_i;
    wire [511:0]      adm_data_i;
    wire              adm_admin_qid_i;

    wire              media_cmd_ready;

    nvmc_pcie6_admin_cmd_router u_admin_cmd_router (
        .clk           (clk            ),
        .rst_n         (rst_n          ),
        .s_cmd_valid   (sq_cmd_valid   ),
        .s_cmd         (sq_cmd         ),
        .s_cmd_ready   (sq_cmd_ready   ),
        .adm_valid     (r_adm_valid    ),
        .adm_cmd       (r_adm_cmd      ),
        .adm_admin_qid (r_adm_qid      ),
        .adm_ready     (adm_cmd_ready  ),
        .m_cmd_valid   (r_m_cmd_valid  ),
        .m_cmd         (r_m_cmd        ),
        .m_cmd_ready   (media_cmd_ready)
    );

    assign adm_valid_i     = adm_cmd_valid | r_adm_valid;
    assign adm_data_i      = adm_cmd_valid ? adm_cmd_data : r_adm_cmd;
    assign adm_admin_qid_i = adm_cmd_valid ? adm_cmd_admin_qid : r_adm_qid;
    assign m_cmd_valid     = r_m_cmd_valid;
    assign m_cmd           = r_m_cmd;

    wire              media_comp_valid;
    wire [10:0]       media_comp_qid;
    wire [15:0]       media_comp_status;
    wire [15:0]       media_comp_sq_head;
    wire [15:0]       media_comp_sq_id;
    wire [15:0]       media_comp_cmd_id;
    wire [31:0]       media_comp_dw2;
    wire [31:0]       media_comp_dw3;
    wire              cmp_valid_i;
    wire [QIDW-1:0]   cmp_qid_i;
    wire [15:0]       cmp_status_i;
    wire [15:0]       cmp_sq_head_i;
    wire [15:0]       cmp_sq_id_i;
    wire [15:0]       cmp_cmd_id_i;
    wire [31:0]       cmp_dw2_i;
    wire [31:0]       cmp_dw3_i;

    nvmc_pcie6_media_adapter u_media_adapter (
        .clk          (clk               ),
        .rst_n        (rst_n             ),
        .cmd_valid    (r_m_cmd_valid     ),
        .cmd_ready    (media_cmd_ready   ),
        .cmd          (r_m_cmd           ),
        .med_rd_valid (med_rd_valid      ),
        .med_rd_ready (med_rd_ready      ),
        .med_rd_addr  (med_rd_addr       ),
        .med_rd_data  (med_rd_data       ),
        .med_rd_last  (med_rd_last       ),
        .med_wr_valid (med_wr_valid      ),
        .med_wr_ready (med_wr_ready      ),
        .med_wr_addr  (med_wr_addr       ),
        .med_wr_data  (med_wr_data       ),
        .med_wr_strb  (med_wr_strb       ),
        .med_wr_last  (med_wr_last       ),
        .comp_valid   (media_comp_valid  ),
        .comp_qid     (media_comp_qid    ),
        .comp_status  (media_comp_status ),
        .comp_sq_head (media_comp_sq_head),
        .comp_sq_id   (media_comp_sq_id  ),
        .comp_cmd_id  (media_comp_cmd_id ),
        .comp_dw2     (media_comp_dw2    ),
        .comp_dw3     (media_comp_dw3    ),
        .busy         ()
    );

    assign cmp_valid_i   = media_comp_valid | cmp_valid;
    assign cmp_qid_i     = media_comp_valid ? media_comp_qid   : cmp_qid;
    assign cmp_status_i  = media_comp_valid ? media_comp_status: cmp_status;
    assign cmp_sq_head_i = media_comp_valid ? media_comp_sq_head: cmp_sq_head;
    assign cmp_sq_id_i   = media_comp_valid ? media_comp_sq_id  : cmp_sq_id;
    assign cmp_cmd_id_i  = media_comp_valid ? media_comp_cmd_id : cmp_cmd_id;
    assign cmp_dw2_i     = media_comp_valid ? media_comp_dw2    : cmp_dw2;
    assign cmp_dw3_i     = media_comp_valid ? media_comp_dw3    : cmp_dw3;


    wire              adm_q_cfg_wr;
    wire [10:0]       adm_q_cfg_qid;
    wire [2:0]        adm_q_cfg_fld;
    wire [63:0]       adm_q_cfg_data;
    wire              adm_cq_cfg_wr;
    wire [10:0]       adm_cq_cfg_qid;
    wire [2:0]        adm_cq_cfg_fld;
    wire [63:0]       adm_cq_cfg_data;
    wire              adm_comp_valid;
    wire              adm_comp_qid;
    wire [15:0]       adm_comp_status;
    wire [15:0]       adm_comp_sq_head;
    wire [15:0]       adm_comp_sq_id;
    wire [15:0]       adm_comp_cmd_id;
    wire [31:0]       adm_comp_dw2;
    wire [31:0]       adm_comp_dw3;
    wire              adm_cmd_busy;

    wire        q_cfg_wr_i  = adm_q_cfg_wr | q_cfg_wr;
    wire [10:0] q_cfg_qid_i = adm_q_cfg_wr ? adm_q_cfg_qid : q_cfg_qid;
    wire [2:0]  q_cfg_fld_i = adm_q_cfg_wr ? adm_q_cfg_fld : q_cfg_fld;
    wire [63:0] q_cfg_dat_i = adm_q_cfg_wr ? adm_q_cfg_data : q_cfg_data;
    wire        cq_cfg_wr_i  = adm_cq_cfg_wr | cq_cfg_wr;
    wire [10:0] cq_cfg_qid_i = adm_cq_cfg_wr ? adm_cq_cfg_qid : cq_cfg_qid;
    wire [2:0]  cq_cfg_fld_i = adm_cq_cfg_wr ? adm_cq_cfg_fld : cq_cfg_fld;
    wire [63:0] cq_cfg_dat_i = adm_cq_cfg_wr ? adm_cq_cfg_data : cq_cfg_data;

    nvmc_pcie6_queue_map_2048 #(
        .QUEUES (QUEUES),
        .QIDW   (QIDW  )
    ) u_queue_map (
        .clk        (clk         ),
        .rst_n      (rst_n       ),
        .cfg_wr     (q_cfg_wr_i  ),
        .cfg_qid    (q_cfg_qid_i ),
        .cfg_fld    (q_cfg_fld_i ),
        .cfg_data   (q_cfg_dat_i ),
        .db_wr      (q_db_wr     ),
        .db_qid     (q_db_qid    ),
        .db_tail    (q_db_tail   ),
        .db_pulse   (q_db_pulse  ),
        .q_en       (q_en        ),
        .rd_qid     (q_rd_qid    ),
        .rd_base    (q_rd_base   ),
        .rd_size    (q_rd_size   ),
        .rd_head    (q_rd_head   ),
        .rd_tail    (q_rd_tail   ),
        .rd_cqid    (q_rd_cqid   ),
        .rd_vector  (q_rd_vector ),
        .rd_ctrl    (q_rd_ctrl   ),
        .rd_port    (q_rd_port   ),
        .rd_index   (q_rd_index  ),
        .rd_en      (q_rd_en     ),
        .base_vec   (q_base_vec  ),
        .size_vec   (q_size_vec  ),
        .head_vec   (q_head_vec  ),
        .tail_vec   (q_tail_vec  ),
        .cqid_vec   (q_cqid_vec  ),
        .vector_vec (q_vector_vec),
        .ctrl_vec   (q_ctrl_vec  ),
        .port_vec   (q_port_vec  ),
        .index_vec  (q_index_vec )
    );

    nvmc_pcie6_cq_csr_2048 #(
        .QUEUES (QUEUES),
        .QIDW   (QIDW  )
    ) u_cq_csr (
        .clk                 (clk              ),
        .rst_n               (rst_n            ),
        .cfg_wr              (cq_cfg_wr_i      ),
        .cfg_qid             (cq_cfg_qid_i     ),
        .cfg_fld             (cq_cfg_fld_i     ),
        .cfg_data            (cq_cfg_dat_i     ),
        .rd_qid              (cq_rd_qid        ),
        .rd_fld              (cq_rd_fld        ),
        .rd_data             (cq_rd_data       ),
        .q_en_vec            (cq_en_vec        ),
        .q_intr_en_vec       (cq_intr_en_vec   ),
        .q_contiguous_vec    (cq_contiguous_vec),
        .base_vec            (cq_base_vec      ),
        .size_vec            (cq_size_vec      ),
        .vector_vec          (cq_vector_vec    ),
        .ctrl_id_vec         (cq_ctrl_vec      ),
        .almost_full_thr_vec (cq_af_vec        )
    );

    wire [2047:0]     ctrln_sq_map[127:0];
    wire [2:0]        ctrln_ams[127:0];
    wire [7:0]        ctrln_wrr_hi_wt[127:0];
    wire [7:0]        ctrln_wrr_med_wt[127:0];
    wire [7:0]        ctrln_wrr_low_wt[127:0];
    wire [2:0]        ctrln_wrr_ab[127:0];
    wire [3:0]        ctrl_mps_vec[127:0];
    wire [63:0]       adm_sq_base[1:0];
    wire [15:0]       adm_sq_size[1:0];
    wire [15:0]       adm_sq_head[1:0];
    wire [15:0]       adm_sq_tail[1:0];
    wire [1:0]        adm_sq_en;
    wire [63:0]       admin_sq_base_addr[127:0];
    wire [15:0]       admin_sq_size[127:0];
    wire [15:0]       admin_sq_tail_ptr[127:0];
    wire [15:0]       admin_cq_id[127:0];
    wire [127:0]      admin_port_id_vec;
    wire [127:0]      admin_sq_enable;
    wire [127:0]      admin_sq_is_contiguous;

    genvar c;
    generate
        for (c = 0; c < 128; c = c + 1) begin: g_ctrl_cfg
            assign ctrln_sq_map[c]     = ((c == 0) || (c == 64)) ? {QUEUES{1'b1}} : {QUEUES{1'b0}};
            assign ctrln_ams[c]        = 3'b000;
            assign ctrln_wrr_hi_wt[c]  = 8'd0;
            assign ctrln_wrr_med_wt[c] = 8'd0;
            assign ctrln_wrr_low_wt[c] = 8'd0;
            assign ctrln_wrr_ab[c]     = 3'b000;
            assign ctrl_mps_vec[c]     = 4'd0;
            if (c < 2) begin: g_pf_admin_bank
                assign admin_sq_base_addr[c]     = adm_sq_base[c];
                assign admin_sq_size[c]          = adm_sq_size[c];
                assign admin_sq_tail_ptr[c]      = adm_sq_tail[c];
                assign admin_sq_enable[c]        = adm_sq_en[c];
                assign admin_sq_is_contiguous[c] = 1'b1;
                assign admin_cq_id[c]            = c[15:0];
            end
            else begin: g_no_admin_bank
                assign admin_sq_base_addr[c]     = 64'd0;
                assign admin_sq_size[c]          = 16'd0;
                assign admin_sq_tail_ptr[c]      = 16'd0;
                assign admin_sq_enable[c]        = 1'b0;
                assign admin_sq_is_contiguous[c] = 1'b0;
                assign admin_cq_id[c]            = 16'd0;
            end
        end
    endgenerate

    assign admin_port_id_vec = {126'd0, 2'b10};

    wire              io_cq_wr_valid;
    wire              io_cq_wr_ready;
    wire [63:0]       io_cq_wr_addr;
    wire [511:0]      io_cq_wr_data;
    wire [63:0]       io_cq_wr_strb;
    wire              io_cq_wr_last;
    wire [QIDW-1:0]   io_cq_wr_reqid;
    wire              adm_cq_wr_valid;
    wire              adm_cq_wr_ready;
    wire [63:0]       adm_cq_wr_addr;
    wire [511:0]      adm_cq_wr_data;
    wire [63:0]       adm_cq_wr_strb;
    wire              adm_cq_wr_last;
    wire [0:0]        adm_cq_wr_reqid;
    wire              msix_intr_valid;
    wire              msix_intr_port;
    wire [10:0]       msix_intr_vec;
    reg               adm_pend_valid;
    reg               adm_pend_port;
    reg  [10:0]       adm_pend_vec;
    reg               io_pend_valid;
    reg               io_pend_port;
    reg  [10:0]       io_pend_vec;
    wire              adm_intr_send;
    wire              io_intr_send;

    nvmc_pcie6_admin_engine #(
        .PORTS  (2),
        .ADQIDW (1)
    ) u_admin_engine (
        .clk                (clk                                             ),
        .rst_n              (rst_n                                           ),
        .pf_cfg_en          (pf_cfg_en                                       ),
        .pf_cfg_wr          (pf_cfg_wr                                       ),
        .pf_cfg_sel         (pf_cfg_sel                                      ),
        .pf_cfg_base        (pf_cfg_base                                     ),
        .pf_cfg_size        (pf_cfg_size                                     ),
        .pf_cfg_head        (pf_cfg_head                                     ),
        .pf_cfg_tail        (pf_cfg_tail                                     ),
        .pf_db_wr           (pf_db_wr                                        ),
        .pf_db_tail         (pf_db_tail                                      ),
        .pf_q_en            (pf_q_en                                         ),
        .adm_sq_base        (adm_sq_base                                     ),
        .adm_sq_size        (adm_sq_size                                     ),
        .adm_sq_head        (adm_sq_head                                     ),
        .adm_sq_tail        (adm_sq_tail                                     ),
        .acq_cfg_wr         (acq_cfg_wr                                      ),
        .acq_cfg_qid        (acq_cfg_qid                                     ),
        .acq_cfg_fld        (acq_cfg_fld                                     ),
        .acq_cfg_data       (acq_cfg_data                                    ),
        .acq_rd_qid         (acq_rd_qid                                      ),
        .acq_rd_fld         (acq_rd_fld                                      ),
        .acq_rd_data        (acq_rd_data                                     ),
        .acq_db_wr          (acq_db_wr                                       ),
        .acq_db_qid         (acq_db_qid                                      ),
        .acq_db_tail        (acq_db_tail                                     ),
        .acmp_valid         (adm_comp_valid | acmp_valid                     ),
        .acmp_qid           (adm_comp_valid ? adm_comp_qid : acmp_qid        ),
        .acmp_status        (adm_comp_valid ? adm_comp_status : acmp_status  ),
        .acmp_sq_head       (adm_comp_valid ? adm_comp_sq_head : acmp_sq_head),
        .acmp_sq_id         (adm_comp_valid ? adm_comp_sq_id : acmp_sq_id    ),
        .acmp_cmd_id        (adm_comp_valid ? adm_comp_cmd_id : acmp_cmd_id  ),
        .acmp_dw2           (adm_comp_valid ? adm_comp_dw2 : acmp_dw2        ),
        .acmp_dw3           (adm_comp_valid ? adm_comp_dw3 : acmp_dw3        ),
        .acq_wr_valid       (adm_cq_wr_valid                                 ),
        .acq_wr_ready       (adm_cq_wr_ready                                 ),
        .acq_wr_addr        (adm_cq_wr_addr                                  ),
        .acq_wr_data        (adm_cq_wr_data                                  ),
        .acq_wr_strb        (adm_cq_wr_strb                                  ),
        .acq_wr_last        (adm_cq_wr_last                                  ),
        .acq_wr_reqid       (adm_cq_wr_reqid                                 ),
        .acq_head_vec       (acq_head_vec                                    ),
        .acq_tail_vec       (acq_tail_vec                                    ),
        .acq_full           (acq_full                                        ),
        .acq_intr_valid     (acq_intr_valid                                  ),
        .acq_intr_port      (acq_intr_port                                   ),
        .acq_intr_vec       (acq_intr_vec                                    ),
        .acq_inv_valid      (acq_inv_valid                                   ),
        .acq_inv_qid        (acq_inv_qid                                     ),
        .acq_inv_err        (acq_inv_err                                     ),
        .acq_contiguous_vec (acq_contiguous_vec                              ),
        .acq_ctrl_vec       (acq_ctrl_vec                                    ),
        .acq_af_vec         (acq_af_vec                                      ),
        .acq_db_pulse_vec   (acq_db_pulse_vec                                ),
        .acq_hdbl_wr_vec    (acq_hdbl_wr_vec                                 )
    );

    assign pf_q0_base = adm_sq_base[0];
    assign pf_q1_base = adm_sq_base[1];
    assign pf_q0_size = adm_sq_size[0];
    assign pf_q1_size = adm_sq_size[1];
    assign pf_q0_head = adm_sq_head[0];
    assign pf_q1_head = adm_sq_head[1];
    assign pf_q0_tail = adm_sq_tail[0];
    assign pf_q1_tail = adm_sq_tail[1];
    assign adm_sq_en  = pf_q_en;


    assign adm_cq_wr_ready = m_cq_wr_ready && adm_cq_wr_valid;
    assign io_cq_wr_ready  = m_cq_wr_ready && !adm_cq_wr_valid;
    assign m_cq_wr_valid   = adm_cq_wr_valid | io_cq_wr_valid;
    assign m_cq_wr_addr    = adm_cq_wr_valid ? adm_cq_wr_addr : io_cq_wr_addr;
    assign m_cq_wr_data    = adm_cq_wr_valid ? adm_cq_wr_data : io_cq_wr_data;
    assign m_cq_wr_strb    = adm_cq_wr_valid ? adm_cq_wr_strb : io_cq_wr_strb;
    assign m_cq_wr_last    = adm_cq_wr_valid ? adm_cq_wr_last : io_cq_wr_last;
    assign m_cq_wr_reqid   = adm_cq_wr_valid ? {10'd0, adm_cq_wr_reqid} : io_cq_wr_reqid;

    assign adm_intr_send   = adm_pend_valid;
    assign io_intr_send    = !adm_pend_valid && io_pend_valid;
    assign msix_intr_valid = adm_intr_send | io_intr_send;
    assign msix_intr_port  = adm_intr_send ? adm_pend_port : io_pend_port;
    assign msix_intr_vec   = adm_intr_send ? adm_pend_vec : io_pend_vec;




    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            adm_pend_valid <= 1'b0;
            adm_pend_port  <= 1'b0;
            adm_pend_vec   <= 11'd0;
            io_pend_valid  <= 1'b0;
            io_pend_port   <= 1'b0;
            io_pend_vec    <= 11'd0;
        end else begin
            if (adm_intr_send) adm_pend_valid <= 1'b0;
            if (io_intr_send)  io_pend_valid  <= 1'b0;
            if (acq_intr_valid && (!adm_pend_valid || adm_intr_send)) begin
                adm_pend_valid <= 1'b1;
                adm_pend_port  <= acq_intr_port;
                adm_pend_vec   <= acq_intr_vec;
            end
            if (cq_intr_valid && (!io_pend_valid || io_intr_send)) begin
                io_pend_valid <= 1'b1;
                io_pend_port  <= cq_intr_port;
                io_pend_vec   <= cq_intr_vec;
            end
        end
    end

    wire              adm_data_valid_i;
    wire [63:0]       adm_data_addr_i;
    wire [511:0]      adm_data_i_512;
    wire              adm_data_last_i;

    nvmc_pcie6_admin_cmd_proc u_admin_cmd_proc (
        .clk           (clk                ),
        .rst_n         (rst_n              ),
        .cmd_valid     (adm_valid_i        ),
        .cmd_ready     (adm_cmd_ready      ),
        .cmd_data      (adm_data_i         ),
        .cmd_admin_qid (adm_admin_qid_i    ),
        .cmd_sq_head   (adm_cmd_sq_head    ),
        .event_valid   (adm_cmd_event_valid),
        .event_info    (adm_cmd_event_info ),
        .data_valid    (adm_data_valid_i   ),
        .data_ready    (adm_data_ready     ),
        .data_addr     (adm_data_addr_i    ),
        .data          (adm_data_i_512     ),
        .data_last     (adm_data_last_i    ),
        .q_cfg_wr      (adm_q_cfg_wr       ),
        .q_cfg_qid     (adm_q_cfg_qid      ),
        .q_cfg_fld     (adm_q_cfg_fld      ),
        .q_cfg_data    (adm_q_cfg_data     ),
        .cq_cfg_wr     (adm_cq_cfg_wr      ),
        .cq_cfg_qid    (adm_cq_cfg_qid     ),
        .cq_cfg_fld    (adm_cq_cfg_fld     ),
        .cq_cfg_data   (adm_cq_cfg_data    ),
        .comp_valid    (adm_comp_valid     ),
        .comp_qid      (adm_comp_qid       ),
        .comp_status   (adm_comp_status    ),
        .comp_sq_head  (adm_comp_sq_head   ),
        .comp_sq_id    (adm_comp_sq_id     ),
        .comp_cmd_id   (adm_comp_cmd_id    ),
        .comp_dw2      (adm_comp_dw2       ),
        .comp_dw3      (adm_comp_dw3       ),
        .busy          (adm_cmd_busy       )
    );

    nvmc_pcie6_function_map u_function_map (
        .vf_func_id        (func_id         ),
        .vf_port_id        (func_port_id    ),
        .vf_local_id       (func_vf_id      ),
        .vf_io_q_base      (func_io_q_base  ),
        .vf_io_q_count     (func_io_q_count ),
        .io_q_id           (io_q_id         ),
        .io_q_port_id      (io_q_port_id    ),
        .io_q_func_id      (io_q_func_id    ),
        .io_q_index        (io_q_index      ),
        .io_q_valid        (io_q_valid      ),
        .queue_id          (flat_qid        ),
        .queue_is_io       (flat_is_io      ),
        .queue_is_vf_admin (flat_is_vf_admin),
        .queue_is_pf_admin (flat_is_pf_admin),
        .queue_port_id     (flat_port_id    ),
        .queue_func_id     (flat_func_id    ),
        .queue_io_index    (flat_io_index   )
    );

    wire [63:0]       cmb_base[1:0];
    wire [63:0]       cmb_end[1:0];
    wire [63:0]       pmr_base[1:0];
    wire [63:0]       pmr_end[1:0];
    wire [1:0]        cmb_win_en;
    wire [1:0]        pmr_win_en;

    nvmc_pcie6_cmb_pmr_regs u_cmb_pmr_regs (
        .clk        (clk         ),
        .rst_n      (rst_n       ),
        .cfg_wr     (cmb_cfg_wr  ),
        .cfg_port   (cmb_cfg_port),
        .cfg_fld    (cmb_cfg_fld ),
        .cfg_data   (cmb_cfg_data),
        .cmb_base   (cmb_base    ),
        .cmb_end    (cmb_end     ),
        .pmr_base   (pmr_base    ),
        .pmr_end    (pmr_end     ),
        .cmb_win_en (cmb_win_en  ),
        .pmr_win_en (pmr_win_en  )
    );

    wire cmb_axi_req = cmb_axi_arvalid | cmb_axi_awvalid;
    wire pmr_axi_req = pmr_axi_arvalid | pmr_axi_awvalid;
    wire [63:0] cmb_axi_gate_addr = cmb_axi_arvalid ? cmb_axi_araddr : cmb_axi_awaddr;
    wire [63:0] pmr_axi_gate_addr = pmr_axi_arvalid ? pmr_axi_araddr : pmr_axi_awaddr;
    wire              cmb_axi_hit;
    wire              pmr_axi_hit;

    nvmc_pcie6_cmb_pmr_guard u_cmb_axi_guard (
        .func_id     (func_id          ),
        .cmb_req     (cmb_axi_req      ),
        .pmr_req     (1'b0             ),
        .cmb_win_en  (cmb_win_en       ),
        .pmr_win_en  (pmr_win_en       ),
        .addr        (cmb_axi_gate_addr),
        .cmb_base    (cmb_base         ),
        .cmb_end     (cmb_end          ),
        .pmr_base    (pmr_base         ),
        .pmr_end     (pmr_end          ),
        .is_pf       (),
        .is_vf       (),
        .cmb_allowed (),
        .pmr_allowed (),
        .vf_block    (),
        .cmb_hit     (cmb_axi_hit      ),
        .pmr_hit     ()
    );

    nvmc_pcie6_cmb_pmr_guard u_pmr_axi_guard (
        .func_id     (func_id          ),
        .cmb_req     (1'b0             ),
        .pmr_req     (pmr_axi_req      ),
        .cmb_win_en  (cmb_win_en       ),
        .pmr_win_en  (pmr_win_en       ),
        .addr        (pmr_axi_gate_addr),
        .cmb_base    (cmb_base         ),
        .cmb_end     (cmb_end          ),
        .pmr_base    (pmr_base         ),
        .pmr_end     (pmr_end          ),
        .is_pf       (),
        .is_vf       (),
        .cmb_allowed (),
        .pmr_allowed (),
        .vf_block    (),
        .cmb_hit     (),
        .pmr_hit     (pmr_axi_hit      )
    );

    assign cmb_axi_gnt_arvalid = cmb_axi_arvalid & cmb_axi_hit;
    assign cmb_axi_gnt_awvalid = cmb_axi_awvalid & cmb_axi_hit;
    assign cmb_axi_block       = cmb_axi_req & ~cmb_axi_hit;
    assign pmr_axi_gnt_arvalid = pmr_axi_arvalid & pmr_axi_hit;
    assign pmr_axi_gnt_awvalid = pmr_axi_awvalid & pmr_axi_hit;
    assign pmr_axi_block       = pmr_axi_req & ~pmr_axi_hit;

    nvmc_pcie6_cmb_pmr_guard u_cmb_pmr_guard (
        .func_id     (func_id         ),
        .cmb_req     (cmb_req         ),
        .pmr_req     (pmr_req         ),
        .cmb_win_en  (cmb_win_en      ),
        .pmr_win_en  (pmr_win_en      ),
        .addr        (cmb_pmr_addr    ),
        .cmb_base    (cmb_base        ),
        .cmb_end     (cmb_end         ),
        .pmr_base    (pmr_base        ),
        .pmr_end     (pmr_end         ),
        .is_pf       (guard_is_pf     ),
        .is_vf       (guard_is_vf     ),
        .cmb_allowed (cmb_allowed     ),
        .pmr_allowed (pmr_allowed     ),
        .vf_block    (vf_cmb_pmr_block),
        .cmb_hit     (cmb_hit         ),
        .pmr_hit     (pmr_hit         )
    );

    nvmc_pcie6_error u_error (
        .clk           (clk              ),
        .rst_n         (rst_n            ),
        .src_status    (err_src_status   ),
        .w1c_clear     (err_w1c_clear    ),
        .aer_in        (err_aer_in       ),
        .flr_req       (err_flr_req      ),
        .flr_done      (err_flr_done     ),
        .status        (err_status       ),
        .fatal_summary (err_fatal_summary),
        .aer_out       (err_aer_out      ),
        .flr_ack       (err_flr_ack      )
    );

    nvmc_pcie6_cq_wr_2048 #(
        .QUEUES (QUEUES),
        .QIDW   (QIDW  ),
        .DW     (512   )
    ) u_cq_wr (
        .clk            (clk           ),
        .rst_n          (rst_n         ),
        .cq_en_vec      (cq_en_vec     ),
        .cq_intr_en_vec (cq_intr_en_vec),
        .cq_base_vec    (cq_base_vec   ),
        .cq_vector_vec  (cq_vector_vec ),
        .cq_tail_vec    (cq_tail_vec   ),
        .cmp_valid      (cmp_valid     ),
        .cmp_qid        (cmp_qid       ),
        .cmp_status     (cmp_status    ),
        .cmp_sq_head    (cmp_sq_head   ),
        .cmp_sq_id      (cmp_sq_id     ),
        .cmp_cmd_id     (cmp_cmd_id    ),
        .cmp_dw2        (cmp_dw2       ),
        .cmp_dw3        (cmp_dw3       ),
        .m_wr_valid     (io_cq_wr_valid),
        .m_wr_ready     (io_cq_wr_ready),
        .m_wr_addr      (io_cq_wr_addr ),
        .m_wr_data      (io_cq_wr_data ),
        .m_wr_strb      (io_cq_wr_strb ),
        .m_wr_last      (io_cq_wr_last ),
        .m_wr_reqid     (io_cq_wr_reqid),
        .cq_head_vec    (cq_head_vec   ),
        .cq_full        (cq_full       ),
        .intr_valid     (cq_intr_valid ),
        .intr_port      (cq_intr_port  ),
        .intr_vec       (cq_intr_vec   )
    );

    nvmc_pcie6_msix_msg #(
        .PORTS        (2   ),
        .VEC_PER_PORT (1089),
        .ADDRW        (64  ),
        .DATAW        (128 ),
        .IDW          (6   )
    ) u_msix_msg (
        .clk         (clk             ),
        .rst_n       (rst_n           ),
        .s_awid      (s_msix_awid     ),
        .s_awaddr    (s_msix_awaddr   ),
        .s_awlen     (s_msix_awlen    ),
        .s_awsize    (s_msix_awsize   ),
        .s_awburst   (s_msix_awburst  ),
        .s_awvalid   (s_msix_awvalid  ),
        .s_awready   (s_msix_awready  ),
        .s_wdata     (s_msix_wdata    ),
        .s_wstrb     (s_msix_wstrb    ),
        .s_wlast     (s_msix_wlast    ),
        .s_wvalid    (s_msix_wvalid   ),
        .s_wready    (s_msix_wready   ),
        .s_bid       (s_msix_bid      ),
        .s_bresp     (s_msix_bresp    ),
        .s_bvalid    (s_msix_bvalid   ),
        .s_bready    (s_msix_bready   ),
        .s_arid      (s_msix_arid     ),
        .s_araddr    (s_msix_araddr   ),
        .s_arlen     (s_msix_arlen    ),
        .s_arsize    (s_msix_arsize   ),
        .s_arburst   (s_msix_arburst  ),
        .s_arvalid   (s_msix_arvalid  ),
        .s_arready   (s_msix_arready  ),
        .s_rid       (s_msix_rid      ),
        .s_rdata     (s_msix_rdata    ),
        .s_rresp     (s_msix_rresp    ),
        .s_rlast     (s_msix_rlast    ),
        .s_rvalid    (s_msix_rvalid   ),
        .s_rready    (s_msix_rready   ),
        .intr_valid  (msix_intr_valid ),
        .intr_port   (msix_intr_port  ),
        .intr_vec    (msix_intr_vec   ),
        .msg_addr    (msix_msg_addr   ),
        .msg_data    (msix_msg_data   ),
        .msg_valid   (msix_msg_valid  ),
        .clr_pending (msix_clr_pending),
        .clr_vec     (msix_clr_vec    ),
        .pending     (msix_pending    )
    );

    nvmc_pcie6_cq_map_2048 #(
        .QUEUES (QUEUES),
        .QIDW   (QIDW  )
    ) u_cq_map (
        .clk          (clk            ),
        .rst_n        (rst_n          ),
        .cq_en_vec    (cq_en_vec      ),
        .cq_size_vec  (cq_size_vec    ),
        .db_wr        (cq_db_wr       ),
        .db_qid       (cq_db_qid      ),
        .db_tail      (cq_db_tail     ),
        .db_pulse_vec (cq_db_pulse_vec),
        .hdbl_wr_vec  (cq_hdbl_wr_vec ),
        .tail_vec     (cq_tail_vec    ),
        .inv_valid    (cq_inv_valid   ),
        .inv_qid      (cq_inv_qid     ),
        .inv_err      (cq_inv_err     )
    );

    nvmc_pcie6_sq_fetch_bank_top u_sq_bank (
        .clk                      (clk                   ),
        .rst_n                    (rst_n                 ),
        .m_req_valid              (m_req_valid           ),
        .m_req_ready              (m_req_ready           ),
        .m_req_addr               (m_req_addr            ),
        .m_req_size               (m_req_size            ),
        .m_req_reqid              (m_req_reqid           ),
        .m_req_aruser             (m_req_aruser          ),
        .m_rd_data                (m_rd_data             ),
        .m_rd_avail               (m_rd_avail            ),
        .m_rd_ready               (m_rd_ready            ),
        .m_rd_respid              (m_rd_respid           ),
        .m_rd_resp                (m_rd_resp             ),
        .m_rd_ruser               (m_rd_ruser            ),
        .m_rd_eop                 (m_rd_eop              ),
        .m_cmd_valid              (sq_cmd_valid          ),
        .m_cmd_ready              (sq_cmd_ready          ),
        .m_cmd                    (sq_cmd                ),
        .sq_fetch_err             (sq_fetch_err          ),
        .ctrl0_cmb_en             (1'b0                  ),
        .ctrl0_cmb_start_addr     (64'd0                 ),
        .ctrl0_cmb_end_addr       (64'd0                 ),
        .ctrl64_cmb_en            (1'b0                  ),
        .ctrl64_cmb_start_addr    (64'd0                 ),
        .ctrl64_cmb_end_addr      (64'd0                 ),
        .ctrl0_pmr_en             (1'b0                  ),
        .ctrl0_pmr_start_addr     (64'd0                 ),
        .ctrl0_pmr_end_addr       (64'd0                 ),
        .ctrl64_pmr_en            (1'b0                  ),
        .ctrl64_pmr_start_addr    (64'd0                 ),
        .ctrl64_pmr_end_addr      (64'd0                 ),
        .ctrln_sq_map             (ctrln_sq_map          ),
        .ctrln_ams                (ctrln_ams             ),
        .sq_pri_urgent            ({QUEUES{1'b0}}        ),
        .sq_pri_high              ({QUEUES{1'b0}}        ),
        .sq_pri_medium            ({QUEUES{1'b0}}        ),
        .sq_pri_low               ({QUEUES{1'b1}}        ),
        .ctrln_wrr_hi_wt          (ctrln_wrr_hi_wt       ),
        .ctrln_wrr_med_wt         (ctrln_wrr_med_wt      ),
        .ctrln_wrr_low_wt         (ctrln_wrr_low_wt      ),
        .ctrln_wrr_ab             (ctrln_wrr_ab          ),
        .ctrln_wrr_ctrl_burst_max (8'd0                  ),
        .stop_fetch_sq_en         (1'b0                  ),
        .ctrl_mps_vec             (ctrl_mps_vec          ),
        .admin_sq_is_contiguous   (admin_sq_is_contiguous),
        .io_sq_is_contiguous      ({QUEUES{1'b1}}        ),
        .admin_sq_base_addr       (admin_sq_base_addr    ),
        .io_sq_base_addr          (q_base_vec            ),
        .admin_port_id            (admin_port_id_vec     ),
        .io_port_id               (q_port_vec            ),
        .admin_cq_id              (admin_cq_id           ),
        .io_cq_id                 (q_cqid_vec            ),
        .admin_sq_size            (admin_sq_size         ),
        .io_sq_size               (q_size_vec            ),
        .admin_sq_enable          (admin_sq_enable       ),
        .io_sq_enable             (q_en                  ),
        .admin_sq_tail_ptr        (admin_sq_tail_ptr     ),
        .io_sq_tail_ptr           (q_tail_vec            ),
        .admin_sq_head_ptr        (admin_sq_head_ptr     ),
        .io_sq_head_ptr           (io_sq_head_ptr        )
    );

`ifdef NVMC_DBG
    assign dbg_fetch_state      = u_sq_bank.g_bank[0].u_sq_fetch.current_fetch_state;
    assign dbg_have_cmd0        = u_sq_bank.g_bank[0].u_sq_fetch.ctrln_have_cmd[0];
    assign dbg_no_empty0        = u_sq_bank.g_bank[0].u_sq_fetch.io_sq_no_empty[0];
    assign dbg_pool_exist_cmd   = u_sq_bank.g_bank[0].u_sq_fetch.sq_pool_exist_cmd;
    assign dbg_cmd_buf_full     = u_sq_bank.g_bank[0].u_sq_fetch.sq_cmd_buf_full;
    assign dbg_current_sq_id    = u_sq_bank.g_bank[0].u_sq_fetch.current_sq_id;
    assign dbg_sq_rd_addr       = u_sq_bank.g_bank[0].u_sq_fetch.sq_rd_addr;
    assign dbg_sel_sq_enable    = u_sq_bank.g_bank[0].u_sq_fetch.sel_sq_enable;
    assign dbg_b1_not_empty     = u_sq_bank.g_bank[1].u_sq_fetch.sel_sq_not_empty;
    assign dbg_b1_enable        = u_sq_bank.g_bank[1].u_sq_fetch.sel_sq_enable;
    assign dbg_b1_tail          = u_sq_bank.g_bank[1].u_sq_fetch.sel_sq_tail_ptr;
    assign dbg_b1_head          = u_sq_bank.g_bank[1].u_sq_fetch.sel_sq_head_ptr;
    assign dbg_adm_comp         = adm_comp_valid;
    assign dbg_adm_status       = adm_comp_status;
    assign adm_data_valid       = adm_data_valid_i;
    assign adm_data_addr        = adm_data_addr_i;
    assign adm_data             = adm_data_i_512;
    assign adm_data_last        = adm_data_last_i;
    assign dbg_adm_dw2          = adm_comp_dw2;
    assign dbg_adm_state        = u_admin_cmd_proc.state;
    assign dbg_adm_opcode       = u_admin_cmd_proc.opcode_q;
    assign dbg_adm_qid          = u_admin_cmd_proc.qid_q;
    assign dbg_adm_qwr          = adm_q_cfg_wr;
    assign dbg_sel_sq_not_empty = u_sq_bank.g_bank[0].u_sq_fetch.sel_sq_not_empty;
    assign dbg_tail0            = q_tail_vec[0];
    assign dbg_en0              = q_en[0];
    assign dbg_req_head0        = u_sq_bank.g_bank[0].u_sq_fetch.req_sq_head_ptr_io[0];
`endif
endmodule
