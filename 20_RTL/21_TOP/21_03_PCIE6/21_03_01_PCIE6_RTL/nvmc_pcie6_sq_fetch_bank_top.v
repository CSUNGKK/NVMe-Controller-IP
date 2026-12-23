`include "nvmc_sq_def.svh"

module nvmc_pcie6_sq_fetch_bank_top (
    input  wire          clk,
    input  wire          rst_n,

    output wire          m_req_valid,
    input  wire          m_req_ready,
    output wire [63:0]   m_req_addr,
    output wire [9:0]    m_req_size,
    output wire [19:0]   m_req_reqid,
    output wire [9:0]    m_req_aruser,

    input  wire [511:0]  m_rd_data,
    input  wire          m_rd_avail,
    output wire          m_rd_ready,
    input  wire [19:0]   m_rd_respid,
    input  wire [1:0]    m_rd_resp,
    input  wire [9:0]    m_rd_ruser,
    input  wire          m_rd_eop,

    output wire          m_cmd_valid,
    input  wire          m_cmd_ready,
    output wire [572:0]  m_cmd,

    output wire [7:0]    sq_fetch_err,

    input  wire          ctrl0_cmb_en,
    input  wire [63:0]   ctrl0_cmb_start_addr,
    input  wire [63:0]   ctrl0_cmb_end_addr,
    input  wire          ctrl64_cmb_en,
    input  wire [63:0]   ctrl64_cmb_start_addr,
    input  wire [63:0]   ctrl64_cmb_end_addr,
    input  wire          ctrl0_pmr_en,
    input  wire [63:0]   ctrl0_pmr_start_addr,
    input  wire [63:0]   ctrl0_pmr_end_addr,
    input  wire          ctrl64_pmr_en,
    input  wire [63:0]   ctrl64_pmr_start_addr,
    input  wire [63:0]   ctrl64_pmr_end_addr,

    input  wire [2047:0] ctrln_sq_map[127:0],
    input  wire [2:0]    ctrln_ams[127:0],
    input  wire [2047:0] sq_pri_urgent,
    input  wire [2047:0] sq_pri_high,
    input  wire [2047:0] sq_pri_medium,
    input  wire [2047:0] sq_pri_low,
    input  wire [7:0]    ctrln_wrr_hi_wt[127:0],
    input  wire [7:0]    ctrln_wrr_med_wt[127:0],
    input  wire [7:0]    ctrln_wrr_low_wt[127:0],
    input  wire [2:0]    ctrln_wrr_ab[127:0],
    input  wire [7:0]    ctrln_wrr_ctrl_burst_max,

    input  wire          stop_fetch_sq_en,
    input  wire [3:0]    ctrl_mps_vec[127:0],

    input  wire [127:0]  admin_sq_is_contiguous,
    input  wire [2047:0] io_sq_is_contiguous,
    input  wire [63:0]   admin_sq_base_addr[127:0],
    input  wire [63:0]   io_sq_base_addr[2047:0],
    input  wire [127:0]  admin_port_id,
    input  wire [2047:0] io_port_id,
    input  wire [15:0]   admin_cq_id[127:0],
    input  wire [15:0]   io_cq_id[2047:0],
    input  wire [15:0]   admin_sq_size[127:0],
    input  wire [15:0]   io_sq_size[2047:0],
    input  wire [127:0]  admin_sq_enable,
    input  wire [2047:0] io_sq_enable,
    input  wire [15:0]   admin_sq_tail_ptr[127:0],
    input  wire [15:0]   io_sq_tail_ptr[2047:0],

    output wire [15:0]   admin_sq_head_ptr[127:0],
    output wire [15:0]   io_sq_head_ptr[2047:0]
);

    wire [7:0]   s_req_valid;
    wire [7:0]   s_req_ready;
    wire [63:0]  s_req_addr[7:0];
    wire [9:0]   s_req_size[7:0];
    wire [19:0]  s_req_reqid[7:0];
    wire [9:0]   s_req_aruser[7:0];

    wire [511:0] s_rd_data[7:0];
    wire [7:0]   s_rd_avail;
    wire [7:0]   s_rd_ready;
    wire [19:0]  s_rd_respid[7:0];
    wire [1:0]   s_rd_resp[7:0];
    wire [9:0]   s_rd_ruser[7:0];
    wire [7:0]   s_rd_eop;

    wire [7:0]   s_cmd_valid;
    wire [7:0]   s_cmd_ready;
    wire [572:0] s_cmd[7:0];

    nvmc_pcie6_sq_read_arb u_read_arb (
        .clk          (clk         ),
        .rst_n        (rst_n       ),
        .s_req_valid  (s_req_valid ),
        .s_req_ready  (s_req_ready ),
        .s_req_addr   (s_req_addr  ),
        .s_req_size   (s_req_size  ),
        .s_req_reqid  (s_req_reqid ),
        .s_req_aruser (s_req_aruser),
        .s_rd_data    (s_rd_data   ),
        .s_rd_avail   (s_rd_avail  ),
        .s_rd_ready   (s_rd_ready  ),
        .s_rd_respid  (s_rd_respid ),
        .s_rd_resp    (s_rd_resp   ),
        .s_rd_ruser   (s_rd_ruser  ),
        .s_rd_eop     (s_rd_eop    ),
        .m_req_valid  (m_req_valid ),
        .m_req_ready  (m_req_ready ),
        .m_req_addr   (m_req_addr  ),
        .m_req_size   (m_req_size  ),
        .m_req_reqid  (m_req_reqid ),
        .m_req_aruser (m_req_aruser),
        .m_rd_data    (m_rd_data   ),
        .m_rd_avail   (m_rd_avail  ),
        .m_rd_ready   (m_rd_ready  ),
        .m_rd_respid  (m_rd_respid ),
        .m_rd_resp    (m_rd_resp   ),
        .m_rd_ruser   (m_rd_ruser  ),
        .m_rd_eop     (m_rd_eop    )
    );

    nvmc_pcie6_sq_cmd_arb u_cmd_arb (
        .clk         (clk        ),
        .rst_n       (rst_n      ),
        .s_cmd_valid (s_cmd_valid),
        .s_cmd_ready (s_cmd_ready),
        .s_cmd       (s_cmd      ),
        .m_cmd_valid (m_cmd_valid),
        .m_cmd_ready (m_cmd_ready),
        .m_cmd       (m_cmd      )
    );

    genvar b;
    genvar i;
    genvar c;
    generate
        for (b = 0; b < 8; b = b + 1) begin: g_bank
            wire [63:0]  b_io_base[255:0];
            wire [15:0]  b_io_size[255:0];
            wire [15:0]  b_io_tail[255:0];
            wire [15:0]  b_io_head[255:0];
            wire [15:0]  b_io_cqid[255:0];
            wire [255:0] b_io_port;
            wire [255:0] b_io_contig;
            wire [255:0] b_io_enable;
            wire [255:0] b_ctrln_map[127:0];
            wire [255:0] b_pri_urgent;
            wire [255:0] b_pri_high;
            wire [255:0] b_pri_medium;
            wire [255:0] b_pri_low;

            wire [63:0]  b_admin_base[127:0];
            wire [15:0]  b_admin_size[127:0];
            wire [15:0]  b_admin_tail[127:0];
            wire [15:0]  b_admin_head[127:0];
            wire [15:0]  b_admin_cqid[127:0];
            wire [127:0] b_admin_enable;
            wire [127:0] b_admin_port;
            wire [127:0] b_admin_contig;

            for (i = 0; i < 256; i = i + 1) begin: g_io_slice
                assign b_io_base[i]            = io_sq_base_addr[b*256+i];
                assign b_io_size[i]            = io_sq_size[b*256+i];
                assign b_io_tail[i]            = io_sq_tail_ptr[b*256+i];
                assign b_io_cqid[i]            = io_cq_id[b*256+i];
                assign b_io_port[i]            = io_port_id[b*256+i];
                assign b_io_contig[i]          = io_sq_is_contiguous[b*256+i];
                assign io_sq_head_ptr[b*256+i] = b_io_head[i];
            end

            for (c = 0; c < 128; c = c + 1) begin: g_ctrl_slice
                assign b_ctrln_map[c]  = ctrln_sq_map[c][b*256 +: 256];
                assign b_admin_base[c] = (b == 0) ? admin_sq_base_addr[c] : 64'd0;
                assign b_admin_size[c] = (b == 0) ? admin_sq_size[c] : 16'd0;
                assign b_admin_tail[c] = (b == 0) ? admin_sq_tail_ptr[c] : 16'd0;
                assign b_admin_cqid[c] = (b == 0) ? admin_cq_id[c] : 16'd0;
                if (b == 0) begin: g_admin_head
                    assign admin_sq_head_ptr[c] = b_admin_head[c];
                end
            end

            assign b_io_enable    = io_sq_enable[b*256 +: 256];
            assign b_pri_urgent   = sq_pri_urgent[b*256 +: 256];
            assign b_pri_high     = sq_pri_high[b*256 +: 256];
            assign b_pri_medium   = sq_pri_medium[b*256 +: 256];
            assign b_pri_low      = sq_pri_low[b*256 +: 256];
            assign b_admin_enable = (b == 0) ? admin_sq_enable : 128'd0;
            assign b_admin_port   = (b == 0) ? admin_port_id : 128'd0;
            assign b_admin_contig = (b == 0) ? admin_sq_is_contiguous : 128'd0;

            nvmc_sq_fetch u_sq_fetch (
                .clk                      (clk                     ),
                .rst_n                    (rst_n                   ),
                .sq_rd_req                (s_req_valid[b]          ),
                .sq_rd_ack                (s_req_ready[b]          ),
                .sq_rd_addr               (s_req_addr[b]           ),
                .sq_rd_size               (s_req_size[b]           ),
                .sq_rd_reqid              (s_req_reqid[b]          ),
                .sq_rd_aruser             (s_req_aruser[b]         ),
                .sq_rd_data               (s_rd_data[b]            ),
                .sq_rd_avail              (s_rd_avail[b]           ),
                .sq_rd_ready              (s_rd_ready[b]           ),
                .sq_rd_respid             (s_rd_respid[b]          ),
                .sq_rd_resp               (s_rd_resp[b]            ),
                .sq_fetch_err             (sq_fetch_err[b]         ),
                .sq_fetch_cmd_val         (s_cmd_valid[b]          ),
                .sq_fetch_cmd_ack         (s_cmd_ready[b]          ),
                .sq_fetch_cmd             (s_cmd[b]                ),
                .ctrl0_cmb_en             (ctrl0_cmb_en            ),
                .ctrl0_cmb_start_addr     (ctrl0_cmb_start_addr    ),
                .ctrl0_cmb_end_addr       (ctrl0_cmb_end_addr      ),
                .ctrl64_cmb_en            (ctrl64_cmb_en           ),
                .ctrl64_cmb_start_addr    (ctrl64_cmb_start_addr   ),
                .ctrl64_cmb_end_addr      (ctrl64_cmb_end_addr     ),
                .ctrl0_pmr_en             (ctrl0_pmr_en            ),
                .ctrl0_pmr_start_addr     (ctrl0_pmr_start_addr    ),
                .ctrl0_pmr_end_addr       (ctrl0_pmr_end_addr      ),
                .ctrl64_pmr_en            (ctrl64_pmr_en           ),
                .ctrl64_pmr_start_addr    (ctrl64_pmr_start_addr   ),
                .ctrl64_pmr_end_addr      (ctrl64_pmr_end_addr     ),
                .ctrln_sq_map             (b_ctrln_map             ),
                .ctrln_ams                (ctrln_ams               ),
                .sq_pri_urgent            (b_pri_urgent            ),
                .sq_pri_high              (b_pri_high              ),
                .sq_pri_medium            (b_pri_medium            ),
                .sq_pri_low               (b_pri_low               ),
                .ctrln_wrr_hi_wt          (ctrln_wrr_hi_wt         ),
                .ctrln_wrr_med_wt         (ctrln_wrr_med_wt        ),
                .ctrln_wrr_low_wt         (ctrln_wrr_low_wt        ),
                .ctrln_wrr_ab             (ctrln_wrr_ab            ),
                .ctrln_wrr_ctrl_burst_max (ctrln_wrr_ctrl_burst_max),
                .stop_fetch_sq_en         (stop_fetch_sq_en        ),
                .ctrl_mps_vec             (ctrl_mps_vec            ),
                .admin_sq_is_contiguous   (b_admin_contig          ),
                .io_sq_is_contiguous      (b_io_contig             ),
                .admin_sq_base_addr       (b_admin_base            ),
                .io_sq_base_addr          (b_io_base               ),
                .admin_port_id            (b_admin_port            ),
                .io_port_id               (b_io_port               ),
                .admin_cq_id              (b_admin_cqid            ),
                .io_cq_id                 (b_io_cqid               ),
                .admin_sq_size            (b_admin_size            ),
                .io_sq_size               (b_io_size               ),
                .admin_sq_enable          (b_admin_enable          ),
                .io_sq_enable             (b_io_enable             ),
                .admin_sq_tail_ptr        (b_admin_tail            ),
                .io_sq_tail_ptr           (b_io_tail               ),
                .admin_sq_head_ptr        (b_admin_head            ),
                .io_sq_head_ptr           (b_io_head               )
            );
        end
    endgenerate

    genvar e;
    generate
        for (e = 0; e < 8; e = e + 1) begin: g_eop_unused
            wire         unused_eop;
            assign unused_eop = s_rd_eop[e];
        end
    endgenerate
endmodule
