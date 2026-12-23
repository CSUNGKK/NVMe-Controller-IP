`include "pcie_cap_addr.vh"
module nvmc_intr_process #(
    parameter QUEUE_NUM     = 256,
    parameter QUEUE_NUM_LOG = 9
)(
    input                            clk,
    input                            rst_n,
    input      [127:0]               ctrl_rst_n_vec,
    input      [11:0]                nvmc_us_cnt_thr,

    input      [127:0]               ctrl_port_id_vec,
    input      [127:0]               ctrl_msi_en_vec,
    input      [127:0]               ctrl_msix_en_vec,
    input      [31:0]                ctrl_intr_mask_vec[127:0],
    input      [127:0]               ctrl_msix_vec0_mask_vec,
    input      [127:0]               ctrl_msix_funmask_vec,
    input      [QUEUE_NUM-1:0]       ctrl_phy_cq_bit_map_vec[127:0],

    input                            pcie0_reg_wr,
    input      [31:0]                pcie0_reg_waddr,
    input      [31:0]                pcie0_reg_wdata,
    output     [127:0]               pcie0_intx_set_vec,
    input                            pcie1_reg_wr,
    input      [31:0]                pcie1_reg_waddr,
    input      [31:0]                pcie1_reg_wdata,
    output     [127:0]               pcie1_intx_set_vec,

    output                           msix_table_read,
    output     [6:0]                 msix_table_ctrl,
    output     [QUEUE_NUM_LOG-1:0]   msix_table_vector,
    input                            msix_intr_mask,
    input                            msix_table_read_ack,
    input                            msix_mask_wr,
    input      [6:0]                 msix_mask_wr_ctrl,
    input      [QUEUE_NUM_LOG-1:0]   msix_mask_wr_vec,
    input                            msix_mask_wr_data,

    input      [7:0]                 ctrl_intr_time_thr_vec[127:0],
    input      [7:0]                 ctrl_intr_num_thr_vec[127:0],

    input      [127:0]               admin_cq_en_vec,
    input      [127:0]               admin_cq_intr_en_vec,
    input      [127:0]               admin_cq_empty_vec,

    input      [QUEUE_NUM-1:0]       phy_cq_en_vec,
    input      [QUEUE_NUM-1:0]       phy_cq_intr_en_vec,
    input      [15:0]                phy_cq_vector_vec[QUEUE_NUM-1:0],
    input      [6:0]                 phy_cq_ctrl_id_vec[QUEUE_NUM-1:0],
    input      [QUEUE_NUM-1:0]       phy_cq_empty_vec,

    input                            phy_cq_dist_clear,
    input      [6:0]                 phy_cq_dist_clear_ctrl,

    input                            csr_creat_phy_cq,
    input      [QUEUE_NUM_LOG-2:0]   csr_creat_phy_cq_id,

    input                            csr_delete_phy_cq,
    input      [QUEUE_NUM_LOG-2:0]   csr_delete_phy_cq_id,

    input                            csr_intr_cc_wr,
    input                            csr_intr_cc_update,
    input                            csr_intr_cc_en,
    input      [6:0]                 csr_intr_cc_ctrl,
    input      [15:0]                csr_intr_cc_vector,

    input                            csr_custom_coalesce_en,
    input      [7:0]                 csr_custom_coalesce_time,

    input                            moniter_wr,
    input      [15:0]                moniter_time_thr,
    input      [6:0]                 moniter_ctrl,
    output reg                       moniter_finish_flag,
    output reg [31:0]                moniter_rec_intr_cnt_latch,
    output reg [31:0]                moniter_sent_intr_cnt_latch,

    input                            intr_trigger,
    input      [QUEUE_NUM_LOG*2+7:0] intr_inf,

    output reg                       intr_fifo_push,
    output reg [QUEUE_NUM_LOG+6:0]   intr_fifo_wdata,
    input                            intr_fifo_full,

    output reg                       pend_set_fifo_push,
    output reg [QUEUE_NUM_LOG+6:0]   pend_set_fifo_wdata,
    input                            pend_set_fifo_full,
    output reg                       pend_clear,
    output     [6:0]                 pend_clear_ctrl,
    output     [QUEUE_NUM_LOG-1:0]   pend_clear_vector
);


    wire                         cq_sel_op;
    wire [QUEUE_NUM_LOG-2:0]     cq_sel_id;
    wire [6:0]                   cq_sel_ctrl;
    wire [QUEUE_NUM_LOG-1:0]     cq_sel_vec;
    wire                         cq_sel_en;


    reg                          creat_true;
    reg  [6:0]                   creat_ctrl;
    reg  [QUEUE_NUM_LOG-1:0]     creat_vec;
    reg  [QUEUE_NUM_LOG-2:0]     creat_id;
    wire                         creat_true_nxt;
    wire [6:0]                   creat_ctrl_nxt;
    wire [QUEUE_NUM_LOG-1:0]     creat_vec_nxt;
    wire [QUEUE_NUM_LOG-2:0]     creat_id_nxt;
    reg                          delete_true;
    reg  [6:0]                   delete_ctrl;
    reg  [QUEUE_NUM_LOG-1:0]     delete_vec;
    reg  [QUEUE_NUM_LOG-2:0]     delete_id;
    wire                         delete_true_nxt;
    wire [6:0]                   delete_ctrl_nxt;
    wire [QUEUE_NUM_LOG-1:0]     delete_vec_nxt;
    wire [QUEUE_NUM_LOG-2:0]     delete_id_nxt;
    wire [6:0]                   creat_ctrl_d_nxt;
    wire [QUEUE_NUM_LOG-1:0]     creat_vec_d_nxt;
    wire [QUEUE_NUM_LOG-2:0]     creat_id_d_nxt;
    reg  [6:0]                   creat_ctrl_d;
    reg  [QUEUE_NUM_LOG-1:0]     creat_vec_d;
    reg  [QUEUE_NUM_LOG-2:0]     creat_id_d;
    wire [6:0]                   creat_ctrl_dd_nxt;
    wire [QUEUE_NUM_LOG-1:0]     creat_vec_dd_nxt;
    wire [QUEUE_NUM_LOG-2:0]     creat_id_dd_nxt;
    reg  [6:0]                   creat_ctrl_dd;
    reg  [QUEUE_NUM_LOG-1:0]     creat_vec_dd;
    reg  [QUEUE_NUM_LOG-2:0]     creat_id_dd;
    wire                         q_creat_phase;
    wire                         proc_reen_phase_nxt;
    reg                          proc_reen_phase;
    wire                         proc_reen_exist;
    wire                         find_idle_phase_nxt;
    reg                          find_idle_phase;
    reg                          p1_enc_set;
    reg  [6:0]                   p1_enc_id;
    reg                          p2_enc_set;
    reg  [6:0]                   p2_enc_id;
    wire                         phase1_set_nxt;
    reg                          phase1_set;
    wire [6:0]                   phase1_id_nxt;
    reg  [6:0]                   phase1_id;
    wire                         phase2_set;
    wire [6:0]                   phase2_id;
    wire                         iip_set_nxt;
    reg                          iip_set;
    wire [QUEUE_NUM_LOG-2:0]     iip_set_id_nxt;
    reg  [QUEUE_NUM_LOG-2:0]     iip_set_id;
    wire                         iip_set_msix_en;
    wire                         iip_set_mask;
    wire                         iip_set_func_mask;


    wire                         msix_mask_data_d_nxt;
    reg                          msix_mask_data_d;
    wire                         msix_mask_flag_nxt;
    reg                          msix_mask_flag;
    wire                         p0_fmask_vld;
    wire                         p0_fmask;
    wire                         p1_fmask_vld;
    wire                         p1_fmask;
    wire [8:0]                   p1_ctrl_id;


    reg                          intr_trigger_d;
    wire [6:0]                   intr_ctrl_id_nxt;
    reg  [6:0]                   intr_ctrl_id;
    wire [QUEUE_NUM_LOG-2:0]     intr_phy_cq_id;
    wire                         intr_err_nxt;
    reg                          intr_err_in_cq;
    wire [QUEUE_NUM_LOG-1:0]     intr_vec_nxt;
    reg  [QUEUE_NUM_LOG-1:0]     intr_vector;
    wire                         intr_admin_nxt;
    reg                          intr_admin;
    wire                         intr_cq_en;
    wire                         intr_cq_intr_en;
    wire                         intr_valid_nxt;
    reg                          intr_valid;


    wire                         mon_rec_intr;
    wire [32:0]                  mon_rec_cnt_nxt;
    wire [32:0]                  mon_sent_cnt_nxt;
    wire [16:0]                  mon_time_cnt_nxt;
    reg  [15:0]                  mon_time_cnt;
    wire                         mon_time_arrive;
    wire [12:0]                  mon_us_cnt_nxt;
    reg  [11:0]                  mon_us_cnt;
    wire                         mon_us_valid;
    wire                         mon_ms_valid;
    wire [10:0]                  mon_ms_cnt_nxt;
    reg  [9:0]                   mon_ms_cnt;
    reg                          mon_ctrl_valid_nxt;
    reg                          mon_ctrl_valid;
    reg                          mon_ctrl_valid_d;
    wire                         mon_clk_en;
    wire                         mon_finish_nxt;
    wire [31:0]                  mon_rec_latch_nxt;
    wire [31:0]                  mon_sent_latch_nxt;
    reg  [31:0]                  mon_rec_cnt;
    reg  [31:0]                  mon_sent_cnt;


    wire [6:0]                   cc_ctrl_sel;
    wire [7:0]                   cc_tthr_sel;
    wire [7:0]                   cc_nthr_sel;
    wire                         custom_valid;


    reg  [QUEUE_NUM-1:0]         slot_en;
    reg  [QUEUE_NUM-1:0]         slot_reen_d;
    reg  [QUEUE_NUM-1:0]         slot_msix_en;
    reg  [QUEUE_NUM-1:0]         slot_msix_msk;
    reg  [QUEUE_NUM-1:0]         slot_msix_fmsk;
    reg  [QUEUE_NUM_LOG-1:0]     slot_qcnt [0:QUEUE_NUM-1];
    reg  [QUEUE_NUM-1:0]         slot_ccgen;
    reg  [QUEUE_NUM-1:0]         slot_cgen;
    reg  [QUEUE_NUM-1:0]         slot_tbs;
    reg  [QUEUE_NUM-1:0]         slot_sreq;
    reg  [QUEUE_NUM-1:0]         slot_preq;
    reg  [QUEUE_NUM-1:0]         slot_psent;
    reg  [6:0]                   slot_ctrl [0:QUEUE_NUM-1];
    reg  [QUEUE_NUM_LOG-1:0]     slot_vec [0:QUEUE_NUM-1];

    reg  [QUEUE_NUM-1:0]         q_cc_en;
    reg  [7:0]                   q_time_thr [0:QUEUE_NUM-1];
    reg  [7:0]                   q_num_thr [0:QUEUE_NUM-1];
    reg  [QUEUE_NUM-1:0]         q_tmr_on;
    reg  [QUEUE_NUM-1:0]         q_tmr_on_d;
    reg  [QUEUE_NUM-1:0]         q_cc_ok_d;
    reg  [QUEUE_NUM-1:0]         q_cust_act_d;
    reg  [11:0]                  q_us_cnt [0:QUEUE_NUM-1];
    reg  [6:0]                   q_u100_cnt [0:QUEUE_NUM-1];
    reg  [7:0]                   q_time_cnt [0:QUEUE_NUM-1];
    reg  [7:0]                   q_num_cnt [0:QUEUE_NUM-1];
    reg  [7:0]                   q_cust_tcnt [0:QUEUE_NUM-1];
    reg  [QUEUE_NUM-1:0]         q_cust_ncnt;

    reg  [QUEUE_NUM-1:0]         q_set;
    reg  [QUEUE_NUM-1:0]         q_reen;
    reg  [QUEUE_NUM-1:0]         q_clr;
    reg  [QUEUE_NUM-1:0]         q_rcv;
    reg  [QUEUE_NUM-1:0]         q_det_admin;
    reg  [QUEUE_NUM-1:0]         q_cc_ok;
    reg  [QUEUE_NUM-1:0]         q_tarr;
    reg  [QUEUE_NUM-1:0]         q_narr;
    reg  [QUEUE_NUM-1:0]         q_ctarr;
    reg  [QUEUE_NUM-1:0]         q_cnarr;
    reg  [QUEUE_NUM-1:0]         q_us_hit;
    reg  [QUEUE_NUM-1:0]         q_u100_hit;
    reg  [QUEUE_NUM-1:0]         q_mask;
    reg  [QUEUE_NUM-1:0]         q_pend;
    reg  [31:0]                  q_cmask [0:QUEUE_NUM-1];


    reg  [127:0]                 adm_tbs;
    reg  [127:0]                 adm_sreq;
    reg  [127:0]                 adm_psent;
    reg  [127:0]                 adm_preq;
    reg  [127:0]                 adm_rcv;
    reg  [127:0]                 adm_mask;
    reg  [127:0]                 adm_det0;
    reg  [127:0]                 adm_pend;


    reg  [127:0]                 intx_mask_d;
    reg  [127:0]                 intx_latch;
    reg  [127:0]                 intx_set;
    reg  [127:0]                 intx_mask_bit;
    reg  [127:0]                 intx_latch_nxt;
    reg  [127:0]                 intx_set_nxt;


    wire [QUEUE_NUM+128-1:0]     arb_req;
    wire [QUEUE_NUM+128-1:0]     arb_ack;
    wire [QUEUE_NUM_LOG-1:0]     arb_gnt;
    wire                         arb_vld;
    wire [QUEUE_NUM+128-1:0]     pend_req;
    wire [QUEUE_NUM+128-1:0]     pend_ack;
    wire [QUEUE_NUM_LOG-1:0]     pend_gnt;
    wire                         pend_vld;
    wire [127:0]                 adm_arb_ack;
    wire [QUEUE_NUM-1:0]         slot_arb_ack;
    wire [127:0]                 adm_pend_ack;
    wire [QUEUE_NUM-1:0]         slot_pend_ack;
    reg  [QUEUE_NUM_LOG+6:0]     arb_w0_r;
    reg  [QUEUE_NUM_LOG+6:0]     arb_w1_r;
    reg  [QUEUE_NUM_LOG+6:0]     arb_wg [0:QUEUE_NUM/64-1];
    reg  [QUEUE_NUM_LOG+6:0]     intr_wdata_nxt;
    wire [QUEUE_NUM_LOG:0]       arb_iip_idx;
    wire                         arb_mask_valid;
    wire                         arb_done_nxt;
    reg                          arb_done;
    wire                         intr_push_nxt;
    wire                         pend_push_nxt;
    wire                         pend_clear_nxt;


    assign cq_sel_op = csr_creat_phy_cq | csr_delete_phy_cq;
    assign cq_sel_id = csr_creat_phy_cq ? csr_creat_phy_cq_id : csr_delete_phy_cq_id;
    assign cq_sel_ctrl = cq_sel_op ? phy_cq_ctrl_id_vec[cq_sel_id] : 7'd0;
    assign cq_sel_vec = cq_sel_op ? phy_cq_vector_vec[cq_sel_id][QUEUE_NUM_LOG-1:0] : {QUEUE_NUM_LOG{1'b0}};
    assign cq_sel_en = cq_sel_op ? phy_cq_en_vec[cq_sel_id] : 1'b0;

    assign creat_true_nxt = csr_creat_phy_cq && ~cq_sel_en;
    assign creat_ctrl_nxt = csr_creat_phy_cq ? cq_sel_ctrl : creat_ctrl;
    assign creat_vec_nxt = csr_creat_phy_cq ? cq_sel_vec : creat_vec;
    assign creat_id_nxt = csr_creat_phy_cq ? csr_creat_phy_cq_id : creat_id;
    assign delete_true_nxt = csr_delete_phy_cq && cq_sel_en;
    assign delete_ctrl_nxt = csr_delete_phy_cq ? cq_sel_ctrl : delete_ctrl;
    assign delete_vec_nxt = csr_delete_phy_cq ? cq_sel_vec : delete_vec;
    assign delete_id_nxt = csr_delete_phy_cq ? csr_delete_phy_cq_id : delete_id;

    assign q_creat_phase = creat_true;
    assign proc_reen_phase_nxt = q_creat_phase;
    assign creat_ctrl_d_nxt = q_creat_phase ? creat_ctrl : creat_ctrl_d;
    assign creat_vec_d_nxt = q_creat_phase ? creat_vec : creat_vec_d;
    assign creat_id_d_nxt = q_creat_phase ? creat_id : creat_id_d;
    assign proc_reen_exist = proc_reen_phase && (|slot_reen_d);
    assign find_idle_phase_nxt = ~proc_reen_exist && proc_reen_phase;
    assign creat_ctrl_dd_nxt = find_idle_phase_nxt ? creat_ctrl_d : creat_ctrl_dd;
    assign creat_vec_dd_nxt = find_idle_phase_nxt ? creat_vec_d : creat_vec_dd;
    assign creat_id_dd_nxt = find_idle_phase_nxt ? creat_id_d : creat_id_dd;

    always @(*) begin : enc_p1
        integer n;
        reg found;
        reg [6:0] idx;
        found = 1'b0;
        idx = 7'd0;
        for (n = 0; n < 128; n = n + 1) begin
            if (proc_reen_phase && !found && !slot_en[n]) begin
                found = 1'b1;
                idx = n[6:0];
            end
        end
        p1_enc_set = found;
        p1_enc_id = idx;
    end

    always @(*) begin : enc_p2
        integer n;
        reg found;
        reg [6:0] idx;
        found = 1'b0;
        idx = 7'd0;
        for (n = 0; n < 128; n = n + 1) begin
            if (find_idle_phase && !found && !slot_en[128+n]) begin
                found = 1'b1;
                idx = n[6:0];
            end
        end
        p2_enc_set = found;
        p2_enc_id = idx;
    end

    assign phase1_set_nxt = proc_reen_phase ? p1_enc_set : 1'b0;
    assign phase1_id_nxt = proc_reen_phase ? p1_enc_id : phase1_id;
    assign phase2_set = p2_enc_set;
    assign phase2_id = p2_enc_id;
    assign iip_set_nxt = find_idle_phase && (phase1_set || phase2_set);
    assign iip_set_id_nxt = phase1_set ? {1'b0, phase1_id} :
                            phase2_set ? ({1'b0, phase2_id} + 8'd128) :
                            iip_set_id;
    assign iip_set_msix_en = ctrl_msix_en_vec[creat_ctrl_dd];
    assign msix_mask_flag_nxt = iip_set ? 1'b0 :
                                ((find_idle_phase && msix_mask_wr &&
                                  (msix_mask_wr_ctrl == creat_ctrl_dd) &&
                                  (msix_mask_wr_vec == creat_vec_dd)) ? 1'b1 : msix_mask_flag);
    assign msix_mask_data_d_nxt = msix_mask_wr ? msix_mask_wr_data : msix_mask_data_d;
    assign iip_set_mask = (iip_set && msix_mask_wr &&
                           (msix_mask_wr_ctrl == creat_ctrl_dd) &&
                           (msix_mask_wr_vec == creat_vec_dd)) ? msix_mask_wr_data :
                          msix_mask_flag ? msix_mask_data_d : msix_intr_mask;
    assign p0_fmask_vld = pcie0_reg_wr && (pcie0_reg_waddr[11:0] == `MSIXCAP_DW0);
    assign p0_fmask = pcie0_reg_wdata[30];
    assign p1_fmask_vld = pcie1_reg_wr && (pcie1_reg_waddr[11:0] == `MSIXCAP_DW0);
    assign p1_fmask = pcie1_reg_wdata[30];
    assign p1_ctrl_id = {2'b0, pcie1_reg_waddr[18:12]};
    assign iip_set_func_mask = (iip_set && pcie0_reg_wr &&
                                (pcie0_reg_waddr[18:12] == creat_ctrl_dd)) ? p0_fmask :
                               (iip_set && pcie1_reg_wr &&
                                (p1_ctrl_id[6:0] == creat_ctrl_dd)) ? p1_fmask :
                               ctrl_msix_funmask_vec[creat_ctrl_dd];

    assign intr_phy_cq_id = intr_inf[QUEUE_NUM_LOG+5:7];
    assign intr_err_nxt = intr_trigger ? intr_inf[QUEUE_NUM_LOG*2+7] : intr_err_in_cq;
    assign intr_vec_nxt = intr_trigger ? intr_inf[QUEUE_NUM_LOG*2+6:QUEUE_NUM_LOG+7] : intr_vector;
    assign intr_admin_nxt = intr_trigger ? intr_inf[QUEUE_NUM_LOG+6] : intr_admin;
    assign intr_ctrl_id_nxt = intr_trigger ? intr_inf[6:0] : intr_ctrl_id;
    assign intr_cq_en = phy_cq_en_vec[intr_phy_cq_id];
    assign intr_cq_intr_en = phy_cq_intr_en_vec[intr_phy_cq_id];
    assign intr_valid_nxt = intr_trigger && intr_cq_en && intr_cq_intr_en;


    assign mon_rec_intr = (((intr_valid && ~intr_admin) ||
                            (intr_trigger_d && intr_admin &&
                             admin_cq_en_vec[intr_ctrl_id] &&
                             admin_cq_intr_en_vec[intr_ctrl_id])) &&
                           (intr_ctrl_id == moniter_ctrl));
    assign mon_rec_cnt_nxt = (mon_time_arrive || ~mon_ctrl_valid) ? 33'd0 :
                             mon_rec_intr ? ({1'b0, mon_rec_cnt} + 33'd1) : {1'b0, mon_rec_cnt};
    assign mon_us_cnt_nxt = ~mon_ctrl_valid ? 13'd0 :
                            (mon_us_cnt == nvmc_us_cnt_thr) ? 13'd0 : ({1'b0, mon_us_cnt} + 13'd1);
    assign mon_us_valid = (mon_us_cnt == nvmc_us_cnt_thr) ? 1'b1 : 1'b0;
    assign mon_ms_cnt_nxt = ~mon_ctrl_valid ? 11'd0 :
                            mon_us_valid ? ((mon_ms_cnt == 10'd999) ? 11'd0 : ({1'b0, mon_ms_cnt} + 11'd1)) :
                            {1'b0, mon_ms_cnt};
    assign mon_ms_valid = (mon_ms_cnt == 10'd999) && mon_us_valid;
    assign mon_time_cnt_nxt = ~mon_ctrl_valid ? 17'd0 :
                              mon_time_arrive ? 17'd0 :
                              mon_ms_valid ? ({1'b0, mon_time_cnt} + 17'd1) : {1'b0, mon_time_cnt};
    assign mon_time_arrive = (({1'b0, mon_time_cnt} == ({1'b0, moniter_time_thr} - 17'b1)) && mon_ms_valid);
    assign mon_clk_en = mon_ctrl_valid || mon_ctrl_valid_d;
    assign mon_finish_nxt = moniter_wr ? 1'b0 : (mon_time_arrive ? 1'b1 : moniter_finish_flag);
    assign mon_rec_latch_nxt = mon_time_arrive ? mon_rec_cnt : moniter_rec_intr_cnt_latch;
    assign mon_sent_latch_nxt = mon_time_arrive ? mon_sent_cnt : moniter_sent_intr_cnt_latch;
    assign mon_sent_cnt_nxt = (mon_time_arrive || ~mon_ctrl_valid) ? 33'd0 :
                              ((arb_done && (intr_fifo_wdata[QUEUE_NUM_LOG+6:QUEUE_NUM_LOG] == moniter_ctrl)) ?
                               ({1'b0, mon_sent_cnt} + 33'd1) : {1'b0, mon_sent_cnt});

    always @(*) begin
        mon_ctrl_valid_nxt = mon_ctrl_valid;
        if (moniter_wr)
            mon_ctrl_valid_nxt = 1'b1;
        else if (mon_time_arrive)
            mon_ctrl_valid_nxt = 1'b0;
    end

    assign cc_ctrl_sel = csr_intr_cc_wr ? csr_intr_cc_ctrl : creat_ctrl_dd;
    assign cc_tthr_sel = ctrl_intr_time_thr_vec[cc_ctrl_sel];
    assign cc_nthr_sel = ctrl_intr_num_thr_vec[cc_ctrl_sel];
    assign custom_valid = csr_custom_coalesce_en && (csr_custom_coalesce_time != 8'd0);


    assign msix_table_read = find_idle_phase_nxt;
    assign msix_table_ctrl = creat_ctrl_d;
    assign msix_table_vector = creat_vec_d;


    always @(*) begin : comb_q_a
        integer q;
        for (q = 0; q < QUEUE_NUM; q = q + 1) begin
            q_set[q] = iip_set && (iip_set_id == q[QUEUE_NUM_LOG-2:0]);
            q_reen[q] = slot_en[q] && creat_true &&
                        (creat_ctrl == slot_ctrl[q]) &&
                        (creat_vec == slot_vec[q]);
            q_clr[q] = slot_en[q] && phy_cq_dist_clear &&
                       (phy_cq_dist_clear_ctrl == slot_ctrl[q]);
            q_rcv[q] = slot_en[q] &&
                       (slot_vec[q] == intr_vector) &&
                       (slot_ctrl[q] == intr_ctrl_id) &&
                       ~intr_admin && intr_valid;
            q_cc_ok[q] = q_cc_en[q] && (|q_time_thr[q]) && (|q_num_thr[q]) && slot_en[q];
            q_us_hit[q] = (q_us_cnt[q] == nvmc_us_cnt_thr);
            q_narr[q] = (q_num_cnt[q] >= q_num_thr[q]);
            q_ctarr[q] = (q_cust_tcnt[q] >= csr_custom_coalesce_time);
            q_cmask[q] = ctrl_intr_mask_vec[slot_ctrl[q]];
        end
    end


    always @(*) begin : comb_q_b
        integer q;
        for (q = 0; q < QUEUE_NUM; q = q + 1) begin
            q_u100_hit[q] = (q_u100_cnt[q] == 7'd99) && q_us_hit[q];
            q_tarr[q] = ((({1'b0, q_time_cnt[q]} == ({1'b0, q_time_thr[q]} - 9'b1)) &&
                          (q_u100_cnt[q] == 7'd99) && q_us_hit[q]) ||
                         (q_time_cnt[q] >= q_time_thr[q]));
            q_cnarr[q] = q_cust_ncnt[q] && q_rcv[q];
            q_mask[q] = slot_msix_en[q] ?
                        (slot_msix_msk[q] || slot_msix_fmsk[q]) :
                        q_cmask[q][slot_vec[q][4:0]];
        end
    end


    always @(*) begin : comb_q_c
        integer q;
        for (q = 0; q < QUEUE_NUM; q = q + 1) begin
            q_pend[q] = (slot_tbs[q] && q_mask[q] && slot_msix_en[q]) || slot_psent[q];
            q_det_admin[q] = slot_en[q] && (~|slot_vec[q]) &&
                             (slot_ctrl[q] == arb_gnt[6:0]) &&
                             (~|arb_gnt[QUEUE_NUM_LOG-1:7]) &&
                             arb_vld && ~arb_mask_valid;
        end
    end


    always @(*) begin : comb_adm
        integer k;
        for (k = 0; k < 128; k = k + 1) begin
            adm_rcv[k] = intr_trigger_d && (intr_ctrl_id == k[6:0]) &&
                         intr_admin && admin_cq_en_vec[k] && admin_cq_intr_en_vec[k];
            adm_mask[k] = (ctrl_msix_en_vec[k] &&
                           (ctrl_msix_vec0_mask_vec[k] || ctrl_msix_funmask_vec[k])) ||
                          (~ctrl_msix_en_vec[k] && ctrl_intr_mask_vec[k][0]);
            adm_det0[k] = pend_clear && (pend_clear_ctrl == k[6:0]) &&
                          (pend_clear_vector == {QUEUE_NUM_LOG{1'b0}});
            adm_pend[k] = (adm_tbs[k] && ctrl_msix_en_vec[k] &&
                           (ctrl_msix_vec0_mask_vec[k] || ctrl_msix_funmask_vec[k])) ||
                          adm_psent[k];
            intx_mask_bit[k] = ctrl_intr_mask_vec[k][0];
        end
    end


    always @(*) begin : comb_intx_latch
        integer k;
        for (k = 0; k < 128; k = k + 1) begin
            intx_latch_nxt[k] = intx_latch[k];
            if (intx_latch[k] && admin_cq_empty_vec[k] &&
                (&(~ctrl_phy_cq_bit_map_vec[k] | phy_cq_empty_vec)))
                intx_latch_nxt[k] = 1'b0;
            else if (intx_set[k] && intx_mask_bit[k] && ~intx_mask_d[k])
                intx_latch_nxt[k] = 1'b0;
            else if (~(ctrl_msi_en_vec[k] || ctrl_msix_en_vec[k]) &&
                     arb_done && (intr_fifo_wdata[QUEUE_NUM_LOG+6:QUEUE_NUM_LOG] == k[6:0]))
                intx_latch_nxt[k] = 1'b1;
        end
    end


    always @(*) begin : comb_intx_set
        integer k;
        for (k = 0; k < 128; k = k + 1) begin
            intx_set_nxt[k] = intx_latch_nxt[k] && ~intx_mask_bit[k];
        end
    end

    assign pcie0_intx_set_vec = ctrl_port_id_vec[64] ? {64'd0, intx_set_nxt[63:0]} : intx_set_nxt;
    assign pcie1_intx_set_vec = ctrl_port_id_vec[64] ? {64'd0, intx_set_nxt[127:64]} : 128'd0;



    assign arb_req = {slot_sreq, adm_sreq} & {(QUEUE_NUM+128){~intr_fifo_full}};
    assign pend_req = {slot_preq, adm_preq};
    assign arb_iip_idx = {1'b0, arb_gnt} - 10'd128;
    assign arb_mask_valid = (arb_gnt[8:6] < 3'd2) ?
                            adm_mask[arb_gnt[6:0]] :
                            q_mask[arb_iip_idx[7:0]];
    assign arb_done_nxt = arb_vld && ~arb_mask_valid;
    assign intr_push_nxt = arb_vld && ~arb_mask_valid &&
                           (ctrl_msi_en_vec[intr_wdata_nxt[QUEUE_NUM_LOG+6:QUEUE_NUM_LOG]] ||
                            ctrl_msix_en_vec[intr_wdata_nxt[QUEUE_NUM_LOG+6:QUEUE_NUM_LOG]]);
    assign pend_push_nxt = arb_vld && arb_mask_valid &&
                           ctrl_msix_en_vec[intr_wdata_nxt[QUEUE_NUM_LOG+6:QUEUE_NUM_LOG]];
    assign pend_clear_nxt = (|({slot_psent, adm_psent} & arb_ack)) && ~arb_mask_valid;
    assign pend_clear_ctrl = intr_fifo_wdata[QUEUE_NUM_LOG+6:QUEUE_NUM_LOG];
    assign pend_clear_vector = intr_fifo_wdata[QUEUE_NUM_LOG-1:0];
    assign adm_arb_ack = arb_ack[127:0];
    assign slot_arb_ack = arb_ack[QUEUE_NUM+128-1:128];
    assign adm_pend_ack = arb_ack[127:0] & {128{pend_push_nxt}};
    assign slot_pend_ack = arb_ack[QUEUE_NUM+128-1:128] & {QUEUE_NUM{pend_push_nxt}};

    always @(*) begin : comb_arb_wdata
        integer k;
        integer w;
        for (k = 0; k < 1; k = k + 1) begin
            arb_w0_r = {(QUEUE_NUM_LOG+7){1'b0}};
            arb_w1_r = {(QUEUE_NUM_LOG+7){1'b0}};
        end
        for (w = 0; w < QUEUE_NUM/64; w = w + 1)
            arb_wg[w] = {(QUEUE_NUM_LOG+7){1'b0}};
        for (k = 63; k >= 0; k = k - 1) begin
            if (arb_ack[k])
                arb_w0_r[QUEUE_NUM_LOG+6:QUEUE_NUM_LOG] = k[6:0];
            if (arb_ack[64+k])
                arb_w1_r[QUEUE_NUM_LOG+6:QUEUE_NUM_LOG] = 7'd64 + k[6:0];
        end
        for (w = 0; w < QUEUE_NUM/64; w = w + 1) begin
            for (k = 63; k >= 0; k = k - 1) begin
                if (arb_ack[128+64*w+k]) begin
                    arb_wg[w][QUEUE_NUM_LOG+6:QUEUE_NUM_LOG] = slot_ctrl[64*w+k];
                    arb_wg[w][QUEUE_NUM_LOG-1:0] = slot_vec[64*w+k];
                end
            end
        end
    end

    always @(*) begin : comb_wdata_mux
        if (arb_vld) begin
            case (arb_gnt[8:6])
                3'd0: intr_wdata_nxt = arb_w0_r;
                3'd1: intr_wdata_nxt = arb_w1_r;
                3'd2: intr_wdata_nxt = arb_wg[0];
                3'd3: intr_wdata_nxt = arb_wg[1];
                3'd4: intr_wdata_nxt = arb_wg[2];
                3'd5: intr_wdata_nxt = arb_wg[3];
                default: intr_wdata_nxt = {(QUEUE_NUM_LOG+7){1'b0}};
            endcase
        end else begin
            intr_wdata_nxt = intr_fifo_wdata;
        end
    end


    always @(posedge clk or negedge rst_n) begin : seq_q_state
        integer q;
        if (!rst_n) begin
            for (q = 0; q < QUEUE_NUM; q = q + 1) begin
                q_tmr_on_d[q] <= 1'b0;
                q_cc_ok_d[q] <= 1'b0;
                q_cc_en[q] <= 1'b1;
                q_time_thr[q] <= 8'd0;
                q_num_thr[q] <= 8'd0;
                q_tmr_on[q] <= 1'b0;
                q_us_cnt[q] <= 12'd0;
                q_u100_cnt[q] <= 7'd0;
                q_time_cnt[q] <= 8'd0;
                q_num_cnt[q] <= 8'd0;
                q_cust_act_d[q] <= 1'b0;
                q_cust_ncnt[q] <= 1'b0;
                q_cust_tcnt[q] <= 8'd0;
                slot_en[q] <= 1'b0;
                slot_reen_d[q] <= 1'b0;
                slot_msix_en[q] <= 1'b0;
                slot_msix_msk[q] <= 1'b0;
                slot_msix_fmsk[q] <= 1'b0;
                slot_qcnt[q] <= {QUEUE_NUM_LOG{1'b0}};
                slot_ccgen[q] <= 1'b0;
                slot_cgen[q] <= 1'b0;
                slot_tbs[q] <= 1'b0;
                slot_sreq[q] <= 1'b0;
                slot_preq[q] <= 1'b0;
                slot_psent[q] <= 1'b0;
            end
        end else begin
            for (q = 0; q < QUEUE_NUM; q = q + 1) begin
                q_tmr_on_d[q] <= q_tmr_on[q];
                q_cc_ok_d[q] <= q_cc_ok[q];
                q_cust_act_d[q] <= custom_valid && slot_en[q];

                if (!slot_en[q])
                    q_cc_en[q] <= 1'b1;
                else if (csr_intr_cc_wr && !csr_intr_cc_update &&
                         (csr_intr_cc_ctrl == slot_ctrl[q]) &&
                         (csr_intr_cc_vector[QUEUE_NUM_LOG-1:0] == slot_vec[q]))
                    q_cc_en[q] <= csr_intr_cc_en;

                if ((csr_intr_cc_wr && csr_intr_cc_update &&
                     (csr_intr_cc_ctrl == slot_ctrl[q])) || q_set[q]) begin
                    q_time_thr[q] <= cc_tthr_sel;
                    q_num_thr[q] <= cc_nthr_sel;
                end

                if (!q_cc_ok[q])
                    q_tmr_on[q] <= 1'b0;
                else if (slot_ccgen[q] || slot_tbs[q] || q_det_admin[q])
                    q_tmr_on[q] <= 1'b0;
                else if (!q_tmr_on[q] && q_rcv[q])
                    q_tmr_on[q] <= 1'b1;

                if (q_tmr_on[q] || q_tmr_on_d[q]) begin
                    if (!q_tmr_on[q]) begin
                        q_us_cnt[q] <= 12'd0;
                        q_u100_cnt[q] <= 7'd0;
                        q_time_cnt[q] <= 8'd0;
                    end else begin
                        if (q_us_cnt[q] == nvmc_us_cnt_thr)
                            q_us_cnt[q] <= 12'd0;
                        else
                            q_us_cnt[q] <= q_us_cnt[q] + 12'd1;
                        if (q_us_hit[q]) begin
                            if (q_u100_cnt[q] == 7'd99)
                                q_u100_cnt[q] <= 7'd0;
                            else
                                q_u100_cnt[q] <= q_u100_cnt[q] + 7'd1;
                        end
                        if (q_tarr[q] || q_narr[q])
                            q_time_cnt[q] <= 8'd0;
                        else if (q_u100_hit[q])
                            q_time_cnt[q] <= q_time_cnt[q] + 8'd1;
                    end
                end

                if (q_cc_ok[q] || q_cc_ok_d[q]) begin
                    if (!q_cc_ok[q])
                        q_num_cnt[q] <= 8'd0;
                    else if (q_tarr[q] || q_narr[q] || slot_ccgen[q] ||
                             slot_tbs[q] || q_det_admin[q])
                        q_num_cnt[q] <= 8'd0;
                    else if (q_rcv[q])
                        q_num_cnt[q] <= q_num_cnt[q] + 8'd1;
                end

                if (!custom_valid || q_cc_ok[q] || !slot_en[q])
                    q_cust_ncnt[q] <= 1'b0;
                else if (q_ctarr[q] || q_cnarr[q] || slot_cgen[q] ||
                         slot_tbs[q] || q_det_admin[q])
                    q_cust_ncnt[q] <= 1'b0;
                else if (q_rcv[q])
                    q_cust_ncnt[q] <= 1'b1;

                if ((custom_valid && slot_en[q]) || q_cust_act_d[q]) begin
                    if (!(custom_valid && slot_en[q]))
                        q_cust_tcnt[q] <= 8'd0;
                    else if (q_cc_ok[q] || q_ctarr[q] || q_cnarr[q] ||
                             slot_cgen[q] || slot_tbs[q] || q_det_admin[q])
                        q_cust_tcnt[q] <= 8'd0;
                    else if (q_cust_ncnt[q])
                        q_cust_tcnt[q] <= q_cust_tcnt[q] + 8'd1;
                end

                slot_reen_d[q] <= q_creat_phase ? q_reen[q] : 1'b0;

                if (q_clr[q])
                    slot_en[q] <= 1'b0;
                else if (q_set[q] || q_reen[q])
                    slot_en[q] <= 1'b1;
                else if (~|slot_qcnt[q])
                    slot_en[q] <= 1'b0;
                else
                    slot_en[q] <= slot_en[q];

                if (q_clr[q])
                    slot_qcnt[q] <= {QUEUE_NUM_LOG{1'b0}};
                else if ((q_set[q] || slot_reen_d[q]) && slot_en[q] &&
                         delete_true && (delete_vec == slot_vec[q]) &&
                         (delete_ctrl == slot_ctrl[q]))
                    slot_qcnt[q] <= slot_qcnt[q];
                else if (q_set[q] || slot_reen_d[q])
                    slot_qcnt[q] <= slot_qcnt[q] + {{QUEUE_NUM_LOG-1{1'b0}}, 1'b1};
                else if (slot_en[q] && delete_true &&
                         (delete_vec == slot_vec[q]) &&
                         (delete_ctrl == slot_ctrl[q]))
                    slot_qcnt[q] <= slot_qcnt[q] - {{QUEUE_NUM_LOG-1{1'b0}}, 1'b1};

                if (q_set[q]) begin
                    slot_msix_en[q] <= iip_set_msix_en;
                    slot_msix_msk[q] <= iip_set_mask;
                    slot_msix_fmsk[q] <= iip_set_func_mask;
                end else begin
                    if (msix_mask_wr && (msix_mask_wr_ctrl == slot_ctrl[q]) &&
                        (msix_mask_wr_vec == slot_vec[q]))
                        slot_msix_msk[q] <= msix_mask_wr_data;
                    if (p0_fmask_vld && (pcie0_reg_waddr[18:12] == slot_ctrl[q]))
                        slot_msix_fmsk[q] <= p0_fmask;
                    else if (p1_fmask_vld && (p1_ctrl_id[6:0] == slot_ctrl[q]))
                        slot_msix_fmsk[q] <= p1_fmask;
                end

                if (q_det_admin[q])
                    slot_ccgen[q] <= 1'b0;
                else if ((q_cc_ok[q] && (q_tarr[q] || q_narr[q] ||
                                         (q_rcv[q] && intr_err_in_cq))) ||
                         (~q_cc_ok[q] && (|q_num_cnt[q])))
                    slot_ccgen[q] <= 1'b1;
                else
                    slot_ccgen[q] <= 1'b0;

                if (q_det_admin[q])
                    slot_cgen[q] <= 1'b0;
                else if ((custom_valid && (q_ctarr[q] || q_cnarr[q] ||
                                           (q_rcv[q] && intr_err_in_cq))) ||
                         ((~custom_valid || q_cc_ok[q]) && q_cust_ncnt[q]))
                    slot_cgen[q] <= 1'b1;
                else
                    slot_cgen[q] <= 1'b0;

                if (!slot_en[q] ||
                    ((slot_arb_ack[q] && ~q_mask[q]) || q_det_admin[q]))
                    slot_tbs[q] <= 1'b0;
                else if ((~q_cc_ok[q] && ~custom_valid && q_rcv[q]) ||
                         slot_ccgen[q] || slot_cgen[q])
                    slot_tbs[q] <= 1'b1;
                else
                    slot_tbs[q] <= slot_tbs[q];

                if (!slot_en[q] ||
                    (slot_sreq[q] && slot_arb_ack[q]) || q_det_admin[q])
                    slot_sreq[q] <= 1'b0;
                else if (slot_tbs[q] && ~q_mask[q])
                    slot_sreq[q] <= 1'b1;
                else if (slot_tbs[q] && q_mask[q] && ~slot_psent[q])
                    slot_sreq[q] <= 1'b1;
                else
                    slot_sreq[q] <= slot_sreq[q];

                if (!slot_en[q])
                    slot_psent[q] <= 1'b0;
                else if (!slot_psent[q] && slot_pend_ack[q])
                    slot_psent[q] <= 1'b1;
                else if ((slot_arb_ack[q] && ~q_mask[q]) || q_det_admin[q])
                    slot_psent[q] <= 1'b0;
                else
                    slot_psent[q] <= slot_psent[q];

                if (slot_preq[q] && slot_pend_ack[q])
                    slot_preq[q] <= 1'b0;
                else if (q_pend[q] && ~slot_psent[q] && ~slot_sreq[q])
                    slot_preq[q] <= 1'b1;
                else
                    slot_preq[q] <= slot_preq[q];
            end
        end
    end


    always @(posedge clk or negedge rst_n) begin : seq_a_state
        integer k;
        if (!rst_n) begin
            for (k = 0; k < 128; k = k + 1) begin
                adm_tbs[k] <= 1'b0;
                adm_sreq[k] <= 1'b0;
                adm_psent[k] <= 1'b0;
                adm_preq[k] <= 1'b0;
                intx_mask_d[k] <= 1'b0;
                intx_latch[k] <= 1'b0;
                intx_set[k] <= 1'b0;
            end
        end else begin
            for (k = 0; k < 128; k = k + 1) begin
                if (!admin_cq_en_vec[k] || (adm_arb_ack[k] && ~adm_mask[k]))
                    adm_tbs[k] <= 1'b0;
                else if (adm_rcv[k])
                    adm_tbs[k] <= 1'b1;
                else
                    adm_tbs[k] <= adm_tbs[k];

                if (!admin_cq_en_vec[k] || (adm_sreq[k] && adm_arb_ack[k]))
                    adm_sreq[k] <= 1'b0;
                else if (adm_tbs[k] && ~adm_mask[k])
                    adm_sreq[k] <= 1'b1;
                else if (adm_tbs[k] && adm_mask[k] && ~adm_psent[k])
                    adm_sreq[k] <= 1'b1;
                else
                    adm_sreq[k] <= adm_sreq[k];

                if (!admin_cq_en_vec[k])
                    adm_psent[k] <= 1'b0;
                else if (!adm_psent[k] && adm_pend_ack[k])
                    adm_psent[k] <= 1'b1;
                else if ((adm_arb_ack[k] || adm_det0[k]) && ~adm_mask[k])
                    adm_psent[k] <= 1'b0;
                else
                    adm_psent[k] <= adm_psent[k];

                if (adm_preq[k] && adm_pend_ack[k])
                    adm_preq[k] <= 1'b0;
                else if (adm_pend[k] && ~adm_psent[k] && ~adm_sreq[k])
                    adm_preq[k] <= 1'b1;
                else
                    adm_preq[k] <= adm_preq[k];

                intx_mask_d[k] <= (~ctrl_msi_en_vec[k] && ~ctrl_msix_en_vec[k]) ?
                                  intx_mask_bit[k] : 1'b0;
                intx_latch[k] <= intx_latch_nxt[k];
                intx_set[k] <= intx_set_nxt[k];
            end
        end
    end


    always @(posedge clk or negedge rst_n) begin : seq_scalar
        if (!rst_n) begin
            creat_true <= 1'b0;
            proc_reen_phase <= 1'b0;
            find_idle_phase <= 1'b0;
            phase1_set <= 1'b0;
            phase1_id <= 7'd0;
            delete_true <= 1'b0;
            iip_set <= 1'b0;
            iip_set_id <= {QUEUE_NUM_LOG-1{1'b0}};
            msix_mask_flag <= 1'b0;
            msix_mask_data_d <= 1'b0;
            intr_trigger_d <= 1'b0;
            intr_valid <= 1'b0;
            arb_done <= 1'b0;
            intr_fifo_push <= 1'b0;
            pend_set_fifo_push <= 1'b0;
            pend_clear <= 1'b0;
            mon_ctrl_valid <= 1'b0;
            moniter_finish_flag <= 1'b0;
            mon_ctrl_valid_d <= 1'b0;
            mon_rec_cnt <= 32'd0;
            mon_sent_cnt <= 32'd0;
            mon_us_cnt <= 12'd0;
            mon_ms_cnt <= 10'd0;
            mon_time_cnt <= 16'd0;
            moniter_rec_intr_cnt_latch <= 32'd0;
            moniter_sent_intr_cnt_latch <= 32'd0;
        end else begin
            creat_true <= creat_true_nxt;
            proc_reen_phase <= proc_reen_phase_nxt;
            find_idle_phase <= find_idle_phase_nxt;
            phase1_set <= phase1_set_nxt;
            phase1_id <= phase1_id_nxt;
            delete_true <= delete_true_nxt;
            iip_set <= iip_set_nxt;
            iip_set_id <= iip_set_id_nxt;
            msix_mask_flag <= msix_mask_flag_nxt;
            msix_mask_data_d <= msix_mask_data_d_nxt;
            intr_trigger_d <= intr_trigger;
            intr_valid <= intr_valid_nxt;
            arb_done <= arb_done_nxt;
            intr_fifo_push <= intr_push_nxt;
            pend_set_fifo_push <= pend_push_nxt;
            pend_clear <= pend_clear_nxt;
            mon_ctrl_valid <= mon_ctrl_valid_nxt;
            moniter_finish_flag <= mon_finish_nxt;
            mon_ctrl_valid_d <= mon_ctrl_valid;
            if (mon_clk_en) begin
                mon_rec_cnt <= mon_rec_cnt_nxt[31:0];
                mon_sent_cnt <= mon_sent_cnt_nxt[31:0];
                mon_us_cnt <= mon_us_cnt_nxt[11:0];
                mon_ms_cnt <= mon_ms_cnt_nxt[9:0];
                mon_time_cnt <= mon_time_cnt_nxt[15:0];
            end
            if (mon_time_arrive) begin
                moniter_rec_intr_cnt_latch <= mon_rec_latch_nxt;
                moniter_sent_intr_cnt_latch <= mon_sent_latch_nxt;
            end
        end
    end


    always @(posedge clk) begin : seq_pipe
        integer q;
        creat_ctrl <= creat_ctrl_nxt;
        creat_vec <= creat_vec_nxt;
        creat_id <= creat_id_nxt;
        creat_ctrl_d <= creat_ctrl_d_nxt;
        creat_vec_d <= creat_vec_d_nxt;
        creat_id_d <= creat_id_d_nxt;
        creat_ctrl_dd <= creat_ctrl_dd_nxt;
        creat_vec_dd <= creat_vec_dd_nxt;
        creat_id_dd <= creat_id_dd_nxt;
        delete_ctrl <= delete_ctrl_nxt;
        delete_vec <= delete_vec_nxt;
        delete_id <= delete_id_nxt;
        intr_err_in_cq <= intr_err_nxt;
        intr_vector <= intr_vec_nxt;
        intr_admin <= intr_admin_nxt;
        intr_ctrl_id <= intr_ctrl_id_nxt;
        intr_fifo_wdata <= intr_wdata_nxt;
        pend_set_fifo_wdata <= intr_wdata_nxt;
        for (q = 0; q < QUEUE_NUM; q = q + 1) begin
            if (q_set[q]) begin
                slot_ctrl[q] <= creat_ctrl_dd;
                slot_vec[q] <= creat_vec_dd;
            end
        end
    end

    multi_beat_rr_arb #(
        .REQ_NUM     (10'd384),
        .REQ_NUM_LOG (9      ),
        .INIT_POS    (9'd383 )
    ) u_intr_arb (
        .clk              (clk),
        .rst_n            (rst_n),
        .req              (arb_req),
        .ack              (arb_ack),
        .grant            (arb_gnt),
        .arb_result_valid (arb_vld)
    );

    multi_beat_rr_arb #(
        .REQ_NUM     (10'd384),
        .REQ_NUM_LOG (9      ),
        .INIT_POS    (9'd383 )
    ) u_pend_arb (
        .clk              (clk),
        .rst_n            (rst_n),
        .req              (pend_req),
        .ack              (pend_ack),
        .grant            (pend_gnt),
        .arb_result_valid (pend_vld)
    );

endmodule
