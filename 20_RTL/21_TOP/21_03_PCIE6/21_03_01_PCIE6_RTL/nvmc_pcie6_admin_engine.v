module nvmc_pcie6_admin_engine #(
    parameter integer PORTS  = 2,
    parameter integer ADQIDW = 1
) (
    input  wire              clk,
    input  wire              rst_n,


    input  wire [PORTS-1:0]  pf_cfg_en,
    input  wire [PORTS-1:0]  pf_cfg_wr,
    input  wire [PORTS-1:0]  pf_cfg_sel,
    input  wire [63:0]       pf_cfg_base,
    input  wire [15:0]       pf_cfg_size,
    input  wire [15:0]       pf_cfg_head,
    input  wire [15:0]       pf_cfg_tail,
    input  wire [PORTS-1:0]  pf_db_wr,
    input  wire [15:0]       pf_db_tail,

    output wire [PORTS-1:0]  pf_q_en,
    output wire [63:0]       adm_sq_base[PORTS-1:0],
    output wire [15:0]       adm_sq_size[PORTS-1:0],
    output wire [15:0]       adm_sq_head[PORTS-1:0],
    output wire [15:0]       adm_sq_tail[PORTS-1:0],


    input  wire              acq_cfg_wr,
    input  wire [ADQIDW-1:0] acq_cfg_qid,
    input  wire [2:0]        acq_cfg_fld,
    input  wire [63:0]       acq_cfg_data,
    input  wire [ADQIDW-1:0] acq_rd_qid,
    input  wire [2:0]        acq_rd_fld,
    output wire [63:0]       acq_rd_data,


    input  wire              acq_db_wr,
    input  wire [ADQIDW-1:0] acq_db_qid,
    input  wire [15:0]       acq_db_tail,


    input  wire              acmp_valid,
    input  wire [ADQIDW-1:0] acmp_qid,
    input  wire [15:0]       acmp_status,
    input  wire [15:0]       acmp_sq_head,
    input  wire [15:0]       acmp_sq_id,
    input  wire [15:0]       acmp_cmd_id,
    input  wire [31:0]       acmp_dw2,
    input  wire [31:0]       acmp_dw3,


    output wire              acq_wr_valid,
    input  wire              acq_wr_ready,
    output wire [63:0]       acq_wr_addr,
    output wire [511:0]      acq_wr_data,
    output wire [63:0]       acq_wr_strb,
    output wire              acq_wr_last,
    output wire [ADQIDW-1:0] acq_wr_reqid,
    output wire [15:0]       acq_head_vec[PORTS-1:0],
    output wire [15:0]       acq_tail_vec[PORTS-1:0],
    output wire              acq_full,


    output wire              acq_intr_valid,
    output wire              acq_intr_port,
    output wire [10:0]       acq_intr_vec,


    output wire [PORTS-1:0]  acq_contiguous_vec,
    output wire [6:0]        acq_ctrl_vec[PORTS-1:0],
    output wire [12:0]       acq_af_vec[PORTS-1:0],
    output wire [PORTS-1:0]  acq_db_pulse_vec,
    output wire [PORTS-1:0]  acq_hdbl_wr_vec,


    output wire              acq_inv_valid,
    output wire [ADQIDW-1:0] acq_inv_qid,
    output wire [2:0]        acq_inv_err
);
    wire [PORTS-1:0] acq_en_vec;
    wire [PORTS-1:0] acq_intr_en_vec;
    wire [63:0]      acq_base_vec[PORTS-1:0];
    wire [15:0]      acq_size_vec[PORTS-1:0];
    wire [15:0]      acq_vector_vec[PORTS-1:0];
    wire [15:0]      acq_tail_vec_w[PORTS-1:0];
    wire [PORTS-1:0] acq_contiguous_vec_w;
    wire [6:0]       acq_ctrl_vec_w[PORTS-1:0];
    wire [12:0]      acq_af_vec_w[PORTS-1:0];
    wire [PORTS-1:0] acq_db_pulse_vec_w;
    wire [PORTS-1:0] acq_hdbl_wr_vec_w;

    genvar p;
    generate
        for (p = 0; p < PORTS; p = p + 1) begin: g_pf_admin
            nvmc_pcie6_pf_admin_q #(
                .PORT (p)
            ) u_pf_admin (
                .clk      (clk           ),
                .rst_n    (rst_n         ),
                .cfg_en   (pf_cfg_en[p]  ),
                .cfg_wr   (pf_cfg_wr[p]  ),
                .cfg_sel  (pf_cfg_sel[p] ),
                .cfg_base (pf_cfg_base   ),
                .cfg_size (pf_cfg_size   ),
                .cfg_head (pf_cfg_head   ),
                .cfg_tail (pf_cfg_tail   ),
                .db_wr    (pf_db_wr[p]   ),
                .db_tail  (pf_db_tail    ),
                .q_en     (pf_q_en[p]    ),
                .q_base   (adm_sq_base[p]),
                .q_size   (adm_sq_size[p]),
                .q_head   (adm_sq_head[p]),
                .q_tail   (adm_sq_tail[p])
            );
        end
    endgenerate

    nvmc_pcie6_cq_csr_2048 #(
        .QUEUES (PORTS ),
        .QIDW   (ADQIDW)
    ) u_acq_csr (
        .clk                 (clk                 ),
        .rst_n               (rst_n               ),
        .cfg_wr              (acq_cfg_wr          ),
        .cfg_qid             (acq_cfg_qid         ),
        .cfg_fld             (acq_cfg_fld         ),
        .cfg_data            (acq_cfg_data        ),
        .rd_qid              (acq_rd_qid          ),
        .rd_fld              (acq_rd_fld          ),
        .rd_data             (acq_rd_data         ),
        .q_en_vec            (acq_en_vec          ),
        .q_intr_en_vec       (acq_intr_en_vec     ),
        .base_vec            (acq_base_vec        ),
        .size_vec            (acq_size_vec        ),
        .vector_vec          (acq_vector_vec      ),
        .q_contiguous_vec    (acq_contiguous_vec_w),
        .ctrl_id_vec         (acq_ctrl_vec_w      ),
        .almost_full_thr_vec (acq_af_vec_w        )
    );

    nvmc_pcie6_cq_map_2048 #(
        .QUEUES (PORTS ),
        .QIDW   (ADQIDW)
    ) u_acq_map (
        .clk          (clk               ),
        .rst_n        (rst_n             ),
        .cq_en_vec    (acq_en_vec        ),
        .cq_size_vec  (acq_size_vec      ),
        .db_wr        (acq_db_wr         ),
        .db_qid       (acq_db_qid        ),
        .db_tail      (acq_db_tail       ),
        .tail_vec     (acq_tail_vec_w    ),
        .db_pulse_vec (acq_db_pulse_vec_w),
        .hdbl_wr_vec  (acq_hdbl_wr_vec_w ),
        .inv_valid    (acq_inv_valid     ),
        .inv_qid      (acq_inv_qid       ),
        .inv_err      (acq_inv_err       )
    );

    nvmc_pcie6_cq_wr_2048 #(
        .QUEUES (PORTS ),
        .QIDW   (ADQIDW),
        .DW     (512   )
    ) u_acq_wr (
        .clk            (clk            ),
        .rst_n          (rst_n          ),
        .cq_en_vec      (acq_en_vec     ),
        .cq_intr_en_vec (acq_intr_en_vec),
        .cq_base_vec    (acq_base_vec   ),
        .cq_vector_vec  (acq_vector_vec ),
        .cq_tail_vec    (acq_tail_vec_w ),
        .cmp_valid      (acmp_valid     ),
        .cmp_qid        (acmp_qid       ),
        .cmp_status     (acmp_status    ),
        .cmp_sq_head    (acmp_sq_head   ),
        .cmp_sq_id      (acmp_sq_id     ),
        .cmp_cmd_id     (acmp_cmd_id    ),
        .cmp_dw2        (acmp_dw2       ),
        .cmp_dw3        (acmp_dw3       ),
        .m_wr_valid     (acq_wr_valid   ),
        .m_wr_ready     (acq_wr_ready   ),
        .m_wr_addr      (acq_wr_addr    ),
        .m_wr_data      (acq_wr_data    ),
        .m_wr_strb      (acq_wr_strb    ),
        .m_wr_last      (acq_wr_last    ),
        .m_wr_reqid     (acq_wr_reqid   ),
        .cq_head_vec    (acq_head_vec   ),
        .cq_full        (acq_full       ),
        .intr_valid     (acq_intr_valid ),
        .intr_port      (acq_intr_port  ),
        .intr_vec       (acq_intr_vec   )
    );
    assign acq_tail_vec       = acq_tail_vec_w;
    assign acq_contiguous_vec = acq_contiguous_vec_w;
    assign acq_ctrl_vec       = acq_ctrl_vec_w;
    assign acq_af_vec         = acq_af_vec_w;
    assign acq_db_pulse_vec   = acq_db_pulse_vec_w;
    assign acq_hdbl_wr_vec    = acq_hdbl_wr_vec_w;
endmodule
