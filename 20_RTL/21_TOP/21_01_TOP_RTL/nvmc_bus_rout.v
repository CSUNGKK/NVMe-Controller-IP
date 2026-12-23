module nvmc_bus_rout(
    input            clk,
    input            rst_n,

    input            sq_fetch_rd_req,
    output           sq_fetch_rd_ack,
    input  [63:0]    sq_fetch_rd_addr,
    input  [10-1:0]  sq_fetch_rd_size,
    input  [20-1:0]  sq_fetch_rd_reqid,
    input  [9:0]     sq_fetch_rd_aruser,
    output [512-1:0] sq_fetch_rd_data,
    output           sq_fetch_rd_avail,
    input            sq_fetch_rd_ready,
    output [9:0]     sq_fetch_rd_ruser,
    output [20-1:0]  sq_fetch_rd_respid,
    output [1:0]     sq_fetch_rd_resp,
    output           sq_fetch_rd_eop,


    input            dma_host_rd_req,
    output           dma_host_rd_ack,
    input  [63:0]    dma_host_rd_addr,
    input  [12:0]    dma_host_rd_size,
    input  [18:0]    dma_host_rd_intid,
    input  [9:0]     dma_host_rd_aruser,
    output           dma_host_rd_avail,
    input            dma_host_rd_ready,
    output [511:0]   dma_host_rd_data,
    output [9:0]     dma_host_rd_ruser,
    output [1:0]     dma_host_rd_resp,
    output [18:0]    dma_host_rd_retid,
    output           dma_host_rd_eop,

    input            dma_host_wr_req,
    output           dma_host_wr_ack,
    input  [63:0]    dma_host_wr_addr,
    input  [12:0]    dma_host_wr_size,
    input  [18:0]    dma_host_wr_intid,
    input  [9:0]     dma_host_wr_wuser,
    input  [511:0]   dma_host_wr_data,
    output           dma_host_wr_bvalid,
    output [9:0]     dma_host_wr_buser,
    output [18:0]    dma_host_wr_bretid,
    output [1:0]     dma_host_wr_bresp,
    input            dma_host_wr_bready,

    input            prpsgl_rd_req,
    output           prpsgl_rd_ack,
    input  [63:0]    prpsgl_rd_addr,
    input  [12:0]    prpsgl_rd_size,
    input  [18:0]    prpsgl_rd_intid,
    input  [9:0]     prpsgl_rd_aruser,
    output           prpsgl_rd_avail,
    input            prpsgl_rd_ready,
    output [511:0]   prpsgl_rd_data,
    output [1:0]     prpsgl_rd_resp,
    output [18:0]    prpsgl_rd_retid,
    output           prpsgl_rd_eop,
    output [9:0]     prpsgl_rd_ruser,

    input            drbb_h_wr_req,
    output           drbb_h_wr_ack,
    input  [13-1:0]  drbb_h_wr_intid,
    input  [64-1:0]  drbb_h_wr_addr,
    input  [10-1:0]  drbb_h_wr_user,
    input  [13-1:0]  drbb_h_wr_size,
    input  [512-1:0] drbb_h_wr_data,
    output [10-1:0]  drbb_h_wr_buser,
    output [13-1:0]  drbb_h_wr_bretnid,
    output [1:0]     drbb_h_wr_bresp,
    output           drbb_h_wr_bvalid,
    input            drbb_h_wr_bready,

    input            cq_prp_rd_req,
    input  [63:0]    cq_prp_rd_addr,
    input  [12:0]    cq_prp_rd_size,
    input  [19:0]    cq_prp_rd_int_id,
    input  [9:0]     cq_prp_rd_aruser,
    output           cq_prp_rd_ack,
    output [9:0]     cq_prp_rd_ruser,
    output [511:0]   cq_prp_rd_data,
    output [1:0]     cq_prp_rd_resp,
    output [19:0]    cq_prp_rd_ret_id,
    output           cq_prp_rd_dval,
    output           cq_prp_rd_eop,
    input            cq_prp_rd_ready,

    input            cq_update_wr_req,
    input  [63:0]    cq_update_wr_addr,
    input  [12:0]    cq_update_wr_size,
    input  [19:0]    cq_update_wr_int_id,
    input  [9:0]     cq_update_wr_user,
    input  [511:0]   cq_update_wr_data,
    output           cq_update_wr_ack,
    output [9:0]     cq_update_bresp_wrbuser,
    output [19:0]    cq_update_bresp_wr_ret_id,
    output [1:0]     cq_update_bresp_wrbresp,
    output           cq_update_bresp_wrvalid,
    input            cq_update_bresp_wrready,

    input            intr_update_wr_req,
    input  [63:0]    intr_update_wr_addr,
    input  [12:0]    intr_update_wr_size,
    input  [19:0]    intr_update_wr_int_id,
    input  [9:0]     intr_update_wr_user,
    input  [511:0]   intr_update_wr_data,
    output           intr_update_wr_ack,
    output [9:0]     intr_update_bresp_wrbuser,
    output [19:0]    intr_update_bresp_wr_ret_id,
    output [1:0]     intr_update_bresp_wrbresp,
    output           intr_update_bresp_wrvalid,
    input            intr_update_bresp_wrready,


    output           dp0_amst_wr_req_0,
    output [64-1:0]  dp0_amst_wr_addr_0,
    output [13-1:0]  dp0_amst_wr_size_0,
    output [10-1:0]  dp0_amst_wr_wuser_0,
    output [512-1:0] dp0_amst_wr_data_0,
    output [20-1:0]  dp0_amst_wr_int_id_0,
    input            dp0_amst_wr_ack_0,

    output           dp0_amst_wr_req_1,
    output [64-1:0]  dp0_amst_wr_addr_1,
    output [13-1:0]  dp0_amst_wr_size_1,
    output [10-1:0]  dp0_amst_wr_wuser_1,
    output [512-1:0] dp0_amst_wr_data_1,
    output [20-1:0]  dp0_amst_wr_int_id_1,
    input            dp0_amst_wr_ack_1,

    output           dp0_amst_wr_req_2,
    output [64-1:0]  dp0_amst_wr_addr_2,
    output [13-1:0]  dp0_amst_wr_size_2,
    output [10-1:0]  dp0_amst_wr_wuser_2,
    output [512-1:0] dp0_amst_wr_data_2,
    output [20-1:0]  dp0_amst_wr_int_id_2,

    input            dp0_amst_wr_ack_2,
    output           dp0_amst_wr_req_3,
    output [64-1:0]  dp0_amst_wr_addr_3,
    output [13-1:0]  dp0_amst_wr_size_3,
    output [10-1:0]  dp0_amst_wr_wuser_3,
    output [512-1:0] dp0_amst_wr_data_3,
    output [20-1:0]  dp0_amst_wr_int_id_3,
    input            dp0_amst_wr_ack_3,

    input  [10-1:0]  dp0_bresp_wrbuser_0,
    input  [20-1:0]  dp0_bresp_wr_ret_id_0,
    input  [1:0]     dp0_bresp_wrbresp_0,
    input            dp0_bresp_wrvalid_0,
    output           dp0_bresp_wrready_0,

    input  [10-1:0]  dp0_bresp_wrbuser_1,
    input  [20-1:0]  dp0_bresp_wr_ret_id_1,
    input  [1:0]     dp0_bresp_wrbresp_1,
    input            dp0_bresp_wrvalid_1,
    output           dp0_bresp_wrready_1,

    input  [10-1:0]  dp0_bresp_wrbuser_2,
    input  [20-1:0]  dp0_bresp_wr_ret_id_2,
    input  [1:0]     dp0_bresp_wrbresp_2,
    input            dp0_bresp_wrvalid_2,
    output           dp0_bresp_wrready_2,

    input  [10-1:0]  dp0_bresp_wrbuser_3,
    input  [20-1:0]  dp0_bresp_wr_ret_id_3,
    input  [1:0]     dp0_bresp_wrbresp_3,
    input            dp0_bresp_wrvalid_3,
    output           dp0_bresp_wrready_3,


    output           dp0_amst_rd_req_0,
    output [64-1:0]  dp0_amst_rd_addr_0,
    output [13-1:0]  dp0_amst_rd_size_0,
    output [20-1:0]  dp0_amst_rd_int_id_0,
    output [10-1:0]  dp0_amst_rd_aruser_0,
    input            dp0_amst_rd_ack_0,
    input            dp0_amst_rd_avail_0,
    output           dp0_amst_rd_ready_0,

    output           dp0_amst_rd_req_1,
    output [64-1:0]  dp0_amst_rd_addr_1,
    output [13-1:0]  dp0_amst_rd_size_1,
    output [20-1:0]  dp0_amst_rd_int_id_1,
    output [10-1:0]  dp0_amst_rd_aruser_1,
    input            dp0_amst_rd_ack_1,
    input            dp0_amst_rd_avail_1,
    output           dp0_amst_rd_ready_1,

    output           dp0_amst_rd_req_2,
    output [64-1:0]  dp0_amst_rd_addr_2,
    output [13-1:0]  dp0_amst_rd_size_2,
    output [20-1:0]  dp0_amst_rd_int_id_2,
    output [10-1:0]  dp0_amst_rd_aruser_2,
    input            dp0_amst_rd_ack_2,
    input            dp0_amst_rd_avail_2,
    output           dp0_amst_rd_ready_2,

    output           dp0_amst_rd_req_3,
    output [64-1:0]  dp0_amst_rd_addr_3,
    output [13-1:0]  dp0_amst_rd_size_3,
    output [20-1:0]  dp0_amst_rd_int_id_3,
    output [10-1:0]  dp0_amst_rd_aruser_3,
    input            dp0_amst_rd_ack_3,
    input            dp0_amst_rd_avail_3,
    output           dp0_amst_rd_ready_3,

    input  [20-1:0]  dp0_amst_rd_ret_id,
    input  [1:0]     dp0_amst_rd_resp,
    input  [10-1:0]  dp0_amst_rd_ruser,
    input  [511:0]   dp0_amst_rd_data,
    input            dp0_amst_rd_sop,
    input            dp0_amst_rd_eop,


    output           dp1_amst_wr_req_0,
    output [64-1:0]  dp1_amst_wr_addr_0,
    output [13-1:0]  dp1_amst_wr_size_0,
    output [10-1:0]  dp1_amst_wr_wuser_0,
    output [512-1:0] dp1_amst_wr_data_0,
    output [20-1:0]  dp1_amst_wr_int_id_0,
    input            dp1_amst_wr_ack_0,

    output           dp1_amst_wr_req_1,
    output [64-1:0]  dp1_amst_wr_addr_1,
    output [13-1:0]  dp1_amst_wr_size_1,
    output [10-1:0]  dp1_amst_wr_wuser_1,
    output [512-1:0] dp1_amst_wr_data_1,
    output [20-1:0]  dp1_amst_wr_int_id_1,
    input            dp1_amst_wr_ack_1,

    output           dp1_amst_wr_req_2,
    output [64-1:0]  dp1_amst_wr_addr_2,
    output [13-1:0]  dp1_amst_wr_size_2,
    output [10-1:0]  dp1_amst_wr_wuser_2,
    output [512-1:0] dp1_amst_wr_data_2,
    output [20-1:0]  dp1_amst_wr_int_id_2,

    input            dp1_amst_wr_ack_2,
    output           dp1_amst_wr_req_3,
    output [64-1:0]  dp1_amst_wr_addr_3,
    output [13-1:0]  dp1_amst_wr_size_3,
    output [10-1:0]  dp1_amst_wr_wuser_3,
    output [512-1:0] dp1_amst_wr_data_3,
    output [20-1:0]  dp1_amst_wr_int_id_3,
    input            dp1_amst_wr_ack_3,

    input  [10-1:0]  dp1_bresp_wrbuser_0,
    input  [20-1:0]  dp1_bresp_wr_ret_id_0,
    input  [1:0]     dp1_bresp_wrbresp_0,
    input            dp1_bresp_wrvalid_0,
    output           dp1_bresp_wrready_0,

    input  [10-1:0]  dp1_bresp_wrbuser_1,
    input  [20-1:0]  dp1_bresp_wr_ret_id_1,
    input  [1:0]     dp1_bresp_wrbresp_1,
    input            dp1_bresp_wrvalid_1,
    output           dp1_bresp_wrready_1,

    input  [10-1:0]  dp1_bresp_wrbuser_2,
    input  [20-1:0]  dp1_bresp_wr_ret_id_2,
    input  [1:0]     dp1_bresp_wrbresp_2,
    input            dp1_bresp_wrvalid_2,
    output           dp1_bresp_wrready_2,

    input  [10-1:0]  dp1_bresp_wrbuser_3,
    input  [20-1:0]  dp1_bresp_wr_ret_id_3,
    input  [1:0]     dp1_bresp_wrbresp_3,
    input            dp1_bresp_wrvalid_3,
    output           dp1_bresp_wrready_3,

    output           dp1_amst_rd_req_0,
    output [64-1:0]  dp1_amst_rd_addr_0,
    output [13-1:0]  dp1_amst_rd_size_0,
    output [20-1:0]  dp1_amst_rd_int_id_0,
    output [10-1:0]  dp1_amst_rd_aruser_0,
    input            dp1_amst_rd_ack_0,
    input            dp1_amst_rd_avail_0,
    output           dp1_amst_rd_ready_0,

    output           dp1_amst_rd_req_1,
    output [64-1:0]  dp1_amst_rd_addr_1,
    output [13-1:0]  dp1_amst_rd_size_1,
    output [20-1:0]  dp1_amst_rd_int_id_1,
    output [10-1:0]  dp1_amst_rd_aruser_1,
    input            dp1_amst_rd_ack_1,
    input            dp1_amst_rd_avail_1,
    output           dp1_amst_rd_ready_1,

    output           dp1_amst_rd_req_2,
    output [64-1:0]  dp1_amst_rd_addr_2,
    output [13-1:0]  dp1_amst_rd_size_2,
    output [20-1:0]  dp1_amst_rd_int_id_2,
    output [10-1:0]  dp1_amst_rd_aruser_2,
    input            dp1_amst_rd_ack_2,
    input            dp1_amst_rd_avail_2,
    output           dp1_amst_rd_ready_2,

    output           dp1_amst_rd_req_3,
    output [64-1:0]  dp1_amst_rd_addr_3,
    output [13-1:0]  dp1_amst_rd_size_3,
    output [20-1:0]  dp1_amst_rd_int_id_3,
    output [10-1:0]  dp1_amst_rd_aruser_3,
    input            dp1_amst_rd_ack_3,
    input            dp1_amst_rd_avail_3,
    output           dp1_amst_rd_ready_3,

    input  [20-1:0]  dp1_amst_rd_ret_id,
    input  [1:0]     dp1_amst_rd_resp,
    input  [10-1:0]  dp1_amst_rd_ruser,
    input  [511:0]   dp1_amst_rd_data,
    input            dp1_amst_rd_sop,
    input            dp1_amst_rd_eop,



    output           cmb_amst_wr_req_0,
    output [64-1:0]  cmb_amst_wr_addr_0,
    output [13-1:0]  cmb_amst_wr_size_0,
    output [10-1:0]  cmb_amst_wr_wuser_0,
    output [512-1:0] cmb_amst_wr_data_0,
    output [20-1:0]  cmb_amst_wr_int_id_0,
    input            cmb_amst_wr_ack_0,

    input  [10-1:0]  cmb_bresp_wrbuser_0,
    input  [20-1:0]  cmb_bresp_wr_ret_id_0,
    input  [1:0]     cmb_bresp_wrbresp_0,
    input            cmb_bresp_wrvalid_0,
    output           cmb_bresp_wrready_0,

    output           cmb_amst_wr_req_1,
    output [64-1:0]  cmb_amst_wr_addr_1,
    output [13-1:0]  cmb_amst_wr_size_1,
    output [10-1:0]  cmb_amst_wr_wuser_1,
    output [512-1:0] cmb_amst_wr_data_1,
    output [20-1:0]  cmb_amst_wr_int_id_1,
    input            cmb_amst_wr_ack_1,

    input  [10-1:0]  cmb_bresp_wrbuser_1,
    input  [20-1:0]  cmb_bresp_wr_ret_id_1,
    input  [1:0]     cmb_bresp_wrbresp_1,
    input            cmb_bresp_wrvalid_1,
    output           cmb_bresp_wrready_1,

    output           cmb_amst_wr_req_2,
    output [64-1:0]  cmb_amst_wr_addr_2,
    output [13-1:0]  cmb_amst_wr_size_2,
    output [10-1:0]  cmb_amst_wr_wuser_2,
    output [512-1:0] cmb_amst_wr_data_2,
    output [20-1:0]  cmb_amst_wr_int_id_2,
    input            cmb_amst_wr_ack_2,

    input  [10-1:0]  cmb_bresp_wrbuser_2,
    input  [20-1:0]  cmb_bresp_wr_ret_id_2,
    input  [1:0]     cmb_bresp_wrbresp_2,
    input            cmb_bresp_wrvalid_2,
    output           cmb_bresp_wrready_2,

    output           cmb_amst_rd_req_0,
    output [64-1:0]  cmb_amst_rd_addr_0,
    output [13-1:0]  cmb_amst_rd_size_0,
    output [20-1:0]  cmb_amst_rd_int_id_0,
    output [10-1:0]  cmb_amst_rd_aruser_0,
    input            cmb_amst_rd_ack_0,
    input            cmb_amst_rd_avail_0,
    output           cmb_amst_rd_ready_0,


    output           cmb_amst_rd_req_1,
    output [64-1:0]  cmb_amst_rd_addr_1,
    output [13-1:0]  cmb_amst_rd_size_1,
    output [20-1:0]  cmb_amst_rd_int_id_1,
    output [10-1:0]  cmb_amst_rd_aruser_1,
    input            cmb_amst_rd_ack_1,
    input            cmb_amst_rd_avail_1,
    output           cmb_amst_rd_ready_1,


    output           cmb_amst_rd_req_2,
    output [64-1:0]  cmb_amst_rd_addr_2,
    output [13-1:0]  cmb_amst_rd_size_2,
    output [20-1:0]  cmb_amst_rd_int_id_2,
    output [10-1:0]  cmb_amst_rd_aruser_2,
    input            cmb_amst_rd_ack_2,
    input            cmb_amst_rd_avail_2,
    output           cmb_amst_rd_ready_2,


    output           cmb_amst_rd_req_3,
    output [64-1:0]  cmb_amst_rd_addr_3,
    output [13-1:0]  cmb_amst_rd_size_3,
    output [20-1:0]  cmb_amst_rd_int_id_3,
    output [10-1:0]  cmb_amst_rd_aruser_3,
    input            cmb_amst_rd_ack_3,
    input            cmb_amst_rd_avail_3,
    output           cmb_amst_rd_ready_3,

    input  [20-1:0]  cmb_amst_rd_ret_id,
    input  [1:0]     cmb_amst_rd_resp,
    input  [10-1:0]  cmb_amst_rd_ruser,
    input  [511:0]   cmb_amst_rd_data,
    input            cmb_amst_rd_sop,
    input            cmb_amst_rd_eop
 );

    wire [2:0] dma_host_wr_bvalid_arb_req;
    wire       dma_host_wr_bvalid_re_arb;
    wire [2:0] dma_host_wr_bvalid_arb_grant;
    wire [2:0] drbb_h_wr_bvalid_arb_req;
    wire       drbb_h_wr_bvalid_re_arb;
    wire [2:0] drbb_h_wr_bvalid_arb_grant;
    wire [2:0] cq_update_bresp_wrvalid_arb_req;
    wire       cq_update_bresp_wrvalid_re_arb;
    wire [2:0] cq_update_bresp_wrvalid_arb_grant;
    wire [2:0] intr_update_bresp_wrvalid_arb_req;
    wire       intr_update_bresp_wrvalid_re_arb;
    wire [2:0] intr_update_bresp_wrvalid_arb_grant;

    wire [2:0] dma_host_rd_avail_arb_req;
    wire       dma_host_rd_avail_re_arb;
    wire [2:0] dma_host_rd_avail_grant;
    wire [2:0] prpsgl_rd_avail_arb_req;
    wire       prpsgl_rd_avail_re_arb;
    wire [2:0] prpsgl_rd_avail_grant;
    wire [2:0] sq_fetch_rd_avail_arb_req;
    wire       sq_fetch_rd_avail_re_arb;
    wire [2:0] sq_fetch_rd_avail_grant;
    wire [2:0] cq_prp_rd_avail_arb_req;
    wire       cq_prp_rd_avail_re_arb;
    wire [2:0] cq_prp_rd_avail_grant;













    assign dma_host_wr_ack    = dp0_amst_wr_ack_0 || dp1_amst_wr_ack_0 || cmb_amst_wr_ack_0;
    assign drbb_h_wr_ack      = dp0_amst_wr_ack_1 || dp1_amst_wr_ack_1 || cmb_amst_wr_ack_1;
    assign cq_update_wr_ack   = dp0_amst_wr_ack_2 || dp1_amst_wr_ack_2 || cmb_amst_wr_ack_2;
    assign intr_update_wr_ack = dp0_amst_wr_ack_3 || dp1_amst_wr_ack_3;



    assign dma_host_wr_bvalid_arb_req = {cmb_bresp_wrvalid_0,dp1_bresp_wrvalid_0,dp0_bresp_wrvalid_0};
    assign dma_host_wr_bvalid_re_arb  = dma_host_wr_bready;
    assign dma_host_wr_buser            = ({10{dma_host_wr_bvalid_arb_grant[0]}} & dp0_bresp_wrbuser_0) |
                                          ({10{dma_host_wr_bvalid_arb_grant[1]}} & dp1_bresp_wrbuser_0) |
                                          ({10{dma_host_wr_bvalid_arb_grant[2]}} & cmb_bresp_wrbuser_0);

    assign dma_host_wr_bretid           = ({19{dma_host_wr_bvalid_arb_grant[0]}} & dp0_bresp_wr_ret_id_0[18:0]) |
                                          ({19{dma_host_wr_bvalid_arb_grant[1]}} & dp1_bresp_wr_ret_id_0[18:0]) |
                                          ({19{dma_host_wr_bvalid_arb_grant[2]}} & cmb_bresp_wr_ret_id_0[18:0]);

    assign dma_host_wr_bresp            = ({ 2{dma_host_wr_bvalid_arb_grant[0]}} & dp0_bresp_wrbresp_0) |
                                          ({ 2{dma_host_wr_bvalid_arb_grant[1]}} & dp1_bresp_wrbresp_0) |
                                          ({ 2{dma_host_wr_bvalid_arb_grant[2]}} & cmb_bresp_wrbresp_0);

    assign dma_host_wr_bvalid           = (dma_host_wr_bvalid_arb_grant[0] & dp0_bresp_wrvalid_0) |
                                          (dma_host_wr_bvalid_arb_grant[1] & dp1_bresp_wrvalid_0) |
                                          (dma_host_wr_bvalid_arb_grant[2] & cmb_bresp_wrvalid_0);


    assign drbb_h_wr_bvalid_arb_req = {cmb_bresp_wrvalid_1,dp1_bresp_wrvalid_1,dp0_bresp_wrvalid_1};
    assign drbb_h_wr_bvalid_re_arb  = drbb_h_wr_bready;
    assign drbb_h_wr_buser               = ({10{drbb_h_wr_bvalid_arb_grant[0]}} & dp0_bresp_wrbuser_1) |
                                          ({10{drbb_h_wr_bvalid_arb_grant[1]}} & dp1_bresp_wrbuser_1) |
                                          ({10{drbb_h_wr_bvalid_arb_grant[2]}} & cmb_bresp_wrbuser_1);

    assign drbb_h_wr_bretnid             = ({13{drbb_h_wr_bvalid_arb_grant[0]}} & dp0_bresp_wr_ret_id_1[12:0]) |
                                          ({13{drbb_h_wr_bvalid_arb_grant[1]}} & dp1_bresp_wr_ret_id_1[12:0]) |
                                          ({13{drbb_h_wr_bvalid_arb_grant[2]}} & cmb_bresp_wr_ret_id_1[12:0]);

    assign drbb_h_wr_bresp               = ({ 2{drbb_h_wr_bvalid_arb_grant[0]}} & dp0_bresp_wrbresp_1) |
                                          ({ 2{drbb_h_wr_bvalid_arb_grant[1]}} & dp1_bresp_wrbresp_1) |
                                          ({ 2{drbb_h_wr_bvalid_arb_grant[2]}} & cmb_bresp_wrbresp_1);

    assign drbb_h_wr_bvalid              = (drbb_h_wr_bvalid_arb_grant[0] & dp0_bresp_wrvalid_1) |
                                          (drbb_h_wr_bvalid_arb_grant[1] & dp1_bresp_wrvalid_1) |
                                          (drbb_h_wr_bvalid_arb_grant[2] & cmb_bresp_wrvalid_1);

    assign cq_update_bresp_wrvalid_arb_req = {cmb_bresp_wrvalid_2,dp1_bresp_wrvalid_2,dp0_bresp_wrvalid_2};
    assign cq_update_bresp_wrvalid_re_arb  = cq_update_bresp_wrready;
    assign cq_update_bresp_wrbuser              = ({10{cq_update_bresp_wrvalid_arb_grant[0]}} & dp0_bresp_wrbuser_2) |
                                                  ({10{cq_update_bresp_wrvalid_arb_grant[1]}} & dp1_bresp_wrbuser_2) |
                                                  ({10{cq_update_bresp_wrvalid_arb_grant[2]}} & cmb_bresp_wrbuser_2);

    assign cq_update_bresp_wr_ret_id              = ({20{cq_update_bresp_wrvalid_arb_grant[0]}} & dp0_bresp_wr_ret_id_2) |
                                                  ({20{cq_update_bresp_wrvalid_arb_grant[1]}} & dp1_bresp_wr_ret_id_2) |
                                                  ({20{cq_update_bresp_wrvalid_arb_grant[2]}} & cmb_bresp_wr_ret_id_2);

    assign cq_update_bresp_wrbresp              = ({ 2{cq_update_bresp_wrvalid_arb_grant[0]}} & dp0_bresp_wrbresp_2) |
                                                  ({ 2{cq_update_bresp_wrvalid_arb_grant[1]}} & dp1_bresp_wrbresp_2) |
                                                  ({ 2{cq_update_bresp_wrvalid_arb_grant[2]}} & cmb_bresp_wrbresp_2);

    assign cq_update_bresp_wrvalid              = (cq_update_bresp_wrvalid_arb_grant[0] & dp0_bresp_wrvalid_2) |
                                                  (cq_update_bresp_wrvalid_arb_grant[1] & dp1_bresp_wrvalid_2) |
                                                  (cq_update_bresp_wrvalid_arb_grant[2] & cmb_bresp_wrvalid_2);

    assign intr_update_bresp_wrvalid_arb_req = {1'b0,dp1_bresp_wrvalid_3,dp0_bresp_wrvalid_3};
    assign intr_update_bresp_wrvalid_re_arb  = intr_update_bresp_wrready;
    assign intr_update_bresp_wrbuser              = ({10{intr_update_bresp_wrvalid_arb_grant[0]}} & dp0_bresp_wrbuser_3) |
                                                    ({10{intr_update_bresp_wrvalid_arb_grant[1]}} & dp1_bresp_wrbuser_3);

    assign intr_update_bresp_wr_ret_id              = ({20{intr_update_bresp_wrvalid_arb_grant[0]}} & dp0_bresp_wr_ret_id_3) |
                                                    ({20{intr_update_bresp_wrvalid_arb_grant[1]}} & dp1_bresp_wr_ret_id_3);

    assign intr_update_bresp_wrbresp              = ({ 2{intr_update_bresp_wrvalid_arb_grant[0]}} & dp0_bresp_wrbresp_3) |
                                                    ({ 2{intr_update_bresp_wrvalid_arb_grant[1]}} & dp1_bresp_wrbresp_3);

    assign intr_update_bresp_wrvalid              = (intr_update_bresp_wrvalid_arb_grant[0] & dp0_bresp_wrvalid_3) |
                                                    (intr_update_bresp_wrvalid_arb_grant[1] & dp1_bresp_wrvalid_3);


    assign dp0_bresp_wrready_0 = dma_host_wr_bvalid_arb_grant[0] && dma_host_wr_bready;
    assign dp1_bresp_wrready_0 = dma_host_wr_bvalid_arb_grant[1] && dma_host_wr_bready;
    assign cmb_bresp_wrready_0 = dma_host_wr_bvalid_arb_grant[2] && dma_host_wr_bready;
    assign dp0_bresp_wrready_1 = drbb_h_wr_bvalid_arb_grant[0] && drbb_h_wr_bready;
    assign dp1_bresp_wrready_1 = drbb_h_wr_bvalid_arb_grant[1] && drbb_h_wr_bready;
    assign cmb_bresp_wrready_1 = drbb_h_wr_bvalid_arb_grant[2] && drbb_h_wr_bready;
    assign dp0_bresp_wrready_2 = cq_update_bresp_wrvalid_arb_grant[0] && cq_update_bresp_wrready;
    assign dp1_bresp_wrready_2 = cq_update_bresp_wrvalid_arb_grant[1] && cq_update_bresp_wrready;
    assign cmb_bresp_wrready_2 = cq_update_bresp_wrvalid_arb_grant[2] && cq_update_bresp_wrready;
    assign dp0_bresp_wrready_3 = intr_update_bresp_wrvalid_arb_grant[0] && intr_update_bresp_wrready;
    assign dp1_bresp_wrready_3 = intr_update_bresp_wrvalid_arb_grant[1] && intr_update_bresp_wrready;















    assign dma_host_rd_ack = dp0_amst_rd_ack_0 || dp1_amst_rd_ack_0 || cmb_amst_rd_ack_0;
    assign prpsgl_rd_ack   = dp0_amst_rd_ack_1 || dp1_amst_rd_ack_1 || cmb_amst_rd_ack_1;
    assign sq_fetch_rd_ack = dp0_amst_rd_ack_2 || dp1_amst_rd_ack_2 || cmb_amst_rd_ack_2;
    assign cq_prp_rd_ack   = dp0_amst_rd_ack_3 || dp1_amst_rd_ack_3 || cmb_amst_rd_ack_3;









    wire [255:0]  wr_addr_bnd;
    wire [51:0]   wr_size_bnd;
    wire [2047:0] wr_data_bnd;
    wire [79:0]   wr_int_id_bnd;
    wire [39:0]   wr_wuser_bnd;
    wire [3:0]    wr_req_bnd;
    wire [11:0]   wr_code_bnd;
    wire [3:0]    dp0_wr_sel;
    wire [3:0]    dp1_wr_sel;
    wire [2:0]    cmb_wr_sel;

    wire [255:0]  rd_addr_bnd;
    wire [51:0]   rd_size_bnd;
    wire [79:0]   rd_int_id_bnd;
    wire [39:0]   rd_aruser_bnd;
    wire [3:0]    rd_req_bnd;
    wire [11:0]   rd_code_bnd;
    wire [3:0]    dp0_rd_sel;
    wire [3:0]    dp1_rd_sel;
    wire [3:0]    cmb_rd_sel;

    assign wr_addr_bnd   = {intr_update_wr_addr, cq_update_wr_addr, drbb_h_wr_addr, dma_host_wr_addr};
    assign wr_size_bnd   = {intr_update_wr_size, cq_update_wr_size, drbb_h_wr_size, dma_host_wr_size};
    assign wr_data_bnd   = {intr_update_wr_data, cq_update_wr_data, drbb_h_wr_data, dma_host_wr_data};
    assign wr_int_id_bnd = {intr_update_wr_int_id, cq_update_wr_int_id, {7'd0,drbb_h_wr_intid},
                            {1'b0,dma_host_wr_intid}};
    assign wr_wuser_bnd  = {intr_update_wr_user, cq_update_wr_user, drbb_h_wr_user, dma_host_wr_wuser};
    assign wr_req_bnd    = {intr_update_wr_req, cq_update_wr_req, drbb_h_wr_req, dma_host_wr_req};
    assign wr_code_bnd   = {intr_update_wr_user[7+:3], cq_update_wr_user[7+:3],
                            drbb_h_wr_user[7+:3], dma_host_wr_wuser[7+:3]};

    assign dp0_wr_sel = {(wr_code_bnd[11:9] == 3'b000), (wr_code_bnd[8:6] == 3'b000),
                         (wr_code_bnd[5:3]  == 3'b000), (wr_code_bnd[2:0] == 3'b000)};
    assign dp1_wr_sel = {(wr_code_bnd[11:9] == 3'b100), (wr_code_bnd[8:6] == 3'b100),
                         (wr_code_bnd[5:3]  == 3'b100), (wr_code_bnd[2:0] == 3'b100)};
    assign cmb_wr_sel = {(wr_code_bnd[7:6] != 2'b00), (wr_code_bnd[4:3] != 2'b00),
                         (wr_code_bnd[1:0] != 2'b00)};

    assign rd_addr_bnd   = {cq_prp_rd_addr, sq_fetch_rd_addr, prpsgl_rd_addr, dma_host_rd_addr};
    assign rd_size_bnd   = {cq_prp_rd_size, {3'b0,sq_fetch_rd_size}, prpsgl_rd_size, dma_host_rd_size};
    assign rd_int_id_bnd = {cq_prp_rd_int_id, sq_fetch_rd_reqid, {1'b0,prpsgl_rd_intid},
                            {1'b0,dma_host_rd_intid}};
    assign rd_aruser_bnd = {cq_prp_rd_aruser, sq_fetch_rd_aruser, prpsgl_rd_aruser, dma_host_rd_aruser};
    assign rd_req_bnd    = {cq_prp_rd_req, sq_fetch_rd_req, prpsgl_rd_req, dma_host_rd_req};
    assign rd_code_bnd   = {cq_prp_rd_aruser[7+:3], sq_fetch_rd_aruser[7+:3],
                            prpsgl_rd_aruser[7+:3], dma_host_rd_aruser[7+:3]};

    assign dp0_rd_sel = {(rd_code_bnd[11:9] == 3'b000), (rd_code_bnd[8:6] == 3'b000),
                         (rd_code_bnd[5:3]  == 3'b000), (rd_code_bnd[2:0] == 3'b000)};
    assign dp1_rd_sel = {(rd_code_bnd[11:9] == 3'b100), (rd_code_bnd[8:6] == 3'b100),
                         (rd_code_bnd[5:3]  == 3'b100), (rd_code_bnd[2:0] == 3'b100)};
    assign cmb_rd_sel = {(rd_code_bnd[10:9] != 2'b00), (rd_code_bnd[7:6] != 2'b00),
                         (rd_code_bnd[4:3]  != 2'b00), (rd_code_bnd[1:0] != 2'b00)};

    assign {dp0_amst_wr_req_3, dp0_amst_wr_req_2, dp0_amst_wr_req_1, dp0_amst_wr_req_0} = wr_req_bnd & dp0_wr_sel;
    assign {dp1_amst_wr_req_3, dp1_amst_wr_req_2, dp1_amst_wr_req_1, dp1_amst_wr_req_0} = wr_req_bnd & dp1_wr_sel;
    assign {cmb_amst_wr_req_2, cmb_amst_wr_req_1, cmb_amst_wr_req_0} = wr_req_bnd[2:0] & cmb_wr_sel;

    assign {dp0_amst_wr_addr_3, dp0_amst_wr_addr_2, dp0_amst_wr_addr_1, dp0_amst_wr_addr_0} = wr_addr_bnd;
    assign {dp1_amst_wr_addr_3, dp1_amst_wr_addr_2, dp1_amst_wr_addr_1, dp1_amst_wr_addr_0} = wr_addr_bnd;
    assign {cmb_amst_wr_addr_2, cmb_amst_wr_addr_1, cmb_amst_wr_addr_0} = wr_addr_bnd[191:0];

    assign {dp0_amst_wr_size_3, dp0_amst_wr_size_2, dp0_amst_wr_size_1, dp0_amst_wr_size_0} = wr_size_bnd;
    assign {dp1_amst_wr_size_3, dp1_amst_wr_size_2, dp1_amst_wr_size_1, dp1_amst_wr_size_0} = wr_size_bnd;
    assign {cmb_amst_wr_size_2, cmb_amst_wr_size_1, cmb_amst_wr_size_0} = wr_size_bnd[38:0];

    assign {dp0_amst_wr_data_3, dp0_amst_wr_data_2, dp0_amst_wr_data_1, dp0_amst_wr_data_0} = wr_data_bnd;
    assign {dp1_amst_wr_data_3, dp1_amst_wr_data_2, dp1_amst_wr_data_1, dp1_amst_wr_data_0} = wr_data_bnd;
    assign {cmb_amst_wr_data_2, cmb_amst_wr_data_1, cmb_amst_wr_data_0} = wr_data_bnd[1535:0];

    assign {dp0_amst_wr_int_id_3, dp0_amst_wr_int_id_2, dp0_amst_wr_int_id_1, dp0_amst_wr_int_id_0} = wr_int_id_bnd;
    assign {dp1_amst_wr_int_id_3, dp1_amst_wr_int_id_2, dp1_amst_wr_int_id_1, dp1_amst_wr_int_id_0} = wr_int_id_bnd;
    assign {cmb_amst_wr_int_id_2, cmb_amst_wr_int_id_1, cmb_amst_wr_int_id_0} = wr_int_id_bnd[59:0];

    assign {dp0_amst_wr_wuser_3, dp0_amst_wr_wuser_2, dp0_amst_wr_wuser_1, dp0_amst_wr_wuser_0} =
           wr_wuser_bnd & {4{10'h07F}};
    assign {dp1_amst_wr_wuser_3, dp1_amst_wr_wuser_2, dp1_amst_wr_wuser_1, dp1_amst_wr_wuser_0} =
           (wr_wuser_bnd & {4{10'h07F}}) | {4{10'h200}};
    assign {cmb_amst_wr_wuser_2, cmb_amst_wr_wuser_1, cmb_amst_wr_wuser_0} = wr_wuser_bnd[29:0];

    assign {dp0_amst_rd_req_3, dp0_amst_rd_req_2, dp0_amst_rd_req_1, dp0_amst_rd_req_0} = rd_req_bnd & dp0_rd_sel;
    assign {dp1_amst_rd_req_3, dp1_amst_rd_req_2, dp1_amst_rd_req_1, dp1_amst_rd_req_0} = rd_req_bnd & dp1_rd_sel;
    assign {cmb_amst_rd_req_3, cmb_amst_rd_req_2, cmb_amst_rd_req_1, cmb_amst_rd_req_0} = rd_req_bnd & cmb_rd_sel;

    assign {dp0_amst_rd_addr_3, dp0_amst_rd_addr_2, dp0_amst_rd_addr_1, dp0_amst_rd_addr_0} = rd_addr_bnd;
    assign {dp1_amst_rd_addr_3, dp1_amst_rd_addr_2, dp1_amst_rd_addr_1, dp1_amst_rd_addr_0} = rd_addr_bnd;
    assign {cmb_amst_rd_addr_3, cmb_amst_rd_addr_2, cmb_amst_rd_addr_1, cmb_amst_rd_addr_0} = rd_addr_bnd;

    assign {dp0_amst_rd_size_3, dp0_amst_rd_size_2, dp0_amst_rd_size_1, dp0_amst_rd_size_0} = rd_size_bnd;
    assign {dp1_amst_rd_size_3, dp1_amst_rd_size_2, dp1_amst_rd_size_1, dp1_amst_rd_size_0} = rd_size_bnd;
    assign {cmb_amst_rd_size_3, cmb_amst_rd_size_2, cmb_amst_rd_size_1, cmb_amst_rd_size_0} = rd_size_bnd;

    assign {dp0_amst_rd_int_id_3, dp0_amst_rd_int_id_2, dp0_amst_rd_int_id_1, dp0_amst_rd_int_id_0} = rd_int_id_bnd;
    assign {dp1_amst_rd_int_id_3, dp1_amst_rd_int_id_2, dp1_amst_rd_int_id_1, dp1_amst_rd_int_id_0} = rd_int_id_bnd;
    assign {cmb_amst_rd_int_id_3, cmb_amst_rd_int_id_2, cmb_amst_rd_int_id_1, cmb_amst_rd_int_id_0} = rd_int_id_bnd;

    assign {dp0_amst_rd_aruser_3, dp0_amst_rd_aruser_2, dp0_amst_rd_aruser_1, dp0_amst_rd_aruser_0} = rd_aruser_bnd;
    assign {dp1_amst_rd_aruser_3, dp1_amst_rd_aruser_2, dp1_amst_rd_aruser_1, dp1_amst_rd_aruser_0} = rd_aruser_bnd;
    assign {cmb_amst_rd_aruser_3, cmb_amst_rd_aruser_2, cmb_amst_rd_aruser_1, cmb_amst_rd_aruser_0} = rd_aruser_bnd;

    assign dp0_amst_rd_ready_0 = dma_host_rd_avail_grant[0] && dma_host_rd_ready;
    assign dp0_amst_rd_ready_1 = prpsgl_rd_avail_grant[0] && prpsgl_rd_ready;
    assign dp0_amst_rd_ready_2 = sq_fetch_rd_avail_grant[0] && sq_fetch_rd_ready;
    assign dp0_amst_rd_ready_3 = cq_prp_rd_avail_grant[0] && cq_prp_rd_ready;
    assign dp1_amst_rd_ready_0 = dma_host_rd_avail_grant[1] && dma_host_rd_ready;
    assign dp1_amst_rd_ready_1 = prpsgl_rd_avail_grant[1] && prpsgl_rd_ready;
    assign dp1_amst_rd_ready_2 = sq_fetch_rd_avail_grant[1] && sq_fetch_rd_ready;
    assign dp1_amst_rd_ready_3 = cq_prp_rd_avail_grant[1] && cq_prp_rd_ready;
    assign cmb_amst_rd_ready_0 = dma_host_rd_avail_grant[2] && dma_host_rd_ready;
    assign cmb_amst_rd_ready_1 = prpsgl_rd_avail_grant[2] && prpsgl_rd_ready;
    assign cmb_amst_rd_ready_2 = sq_fetch_rd_avail_grant[2] && sq_fetch_rd_ready;
    assign cmb_amst_rd_ready_3 = cq_prp_rd_avail_grant[2] && cq_prp_rd_ready;

    assign dma_host_rd_avail_arb_req = {cmb_amst_rd_avail_0,dp1_amst_rd_avail_0,dp0_amst_rd_avail_0};
    assign dma_host_rd_avail_re_arb  = dma_host_rd_eop && dma_host_rd_ready;

    assign dma_host_rd_retid    = ({ 19{dma_host_rd_avail_grant[0]}} & dp0_amst_rd_ret_id[18:0]) |
                                  ({ 19{dma_host_rd_avail_grant[1]}} & dp1_amst_rd_ret_id[18:0]) |
                                  ({ 19{dma_host_rd_avail_grant[2]}} & cmb_amst_rd_ret_id[18:0]);

    assign dma_host_rd_resp     = ({  2{dma_host_rd_avail_grant[0]}} & dp0_amst_rd_resp) |
                                  ({  2{dma_host_rd_avail_grant[1]}} & dp1_amst_rd_resp) |
                                  ({  2{dma_host_rd_avail_grant[2]}} & cmb_amst_rd_resp);

    assign dma_host_rd_ruser    = ({ 10{dma_host_rd_avail_grant[0]}} & dp0_amst_rd_ruser) |
                                  ({ 10{dma_host_rd_avail_grant[1]}} & dp1_amst_rd_ruser) |
                                  ({ 10{dma_host_rd_avail_grant[2]}} & cmb_amst_rd_ruser);

    assign dma_host_rd_data     = ({512{dma_host_rd_avail_grant[0]}} & dp0_amst_rd_data) |
                                  ({512{dma_host_rd_avail_grant[1]}} & dp1_amst_rd_data) |
                                  ({512{dma_host_rd_avail_grant[2]}} & cmb_amst_rd_data);

    assign dma_host_rd_eop      = (    dma_host_rd_avail_grant[0] & dp0_amst_rd_avail_0 & dp0_amst_rd_eop) |
                                  (    dma_host_rd_avail_grant[1] & dp1_amst_rd_avail_0 & dp1_amst_rd_eop) |
                                  (    dma_host_rd_avail_grant[2] & cmb_amst_rd_avail_0 & cmb_amst_rd_eop);

    assign dma_host_rd_avail    = (    dma_host_rd_avail_grant[0] & dp0_amst_rd_avail_0) |
                                  (    dma_host_rd_avail_grant[1] & dp1_amst_rd_avail_0) |
                                  (    dma_host_rd_avail_grant[2] & cmb_amst_rd_avail_0);

    assign prpsgl_rd_avail_arb_req = {cmb_amst_rd_avail_1,dp1_amst_rd_avail_1,dp0_amst_rd_avail_1};
    assign prpsgl_rd_avail_re_arb  = prpsgl_rd_eop && prpsgl_rd_ready;

    assign prpsgl_rd_retid      = ({ 19{prpsgl_rd_avail_grant[0]}} & dp0_amst_rd_ret_id[18:0]) |
                                  ({ 19{prpsgl_rd_avail_grant[1]}} & dp1_amst_rd_ret_id[18:0]) |
                                  ({ 19{prpsgl_rd_avail_grant[2]}} & cmb_amst_rd_ret_id[18:0]);

    assign prpsgl_rd_resp       = ({  2{prpsgl_rd_avail_grant[0]}} & dp0_amst_rd_resp) |
                                  ({  2{prpsgl_rd_avail_grant[1]}} & dp1_amst_rd_resp) |
                                  ({  2{prpsgl_rd_avail_grant[2]}} & cmb_amst_rd_resp);

    assign prpsgl_rd_ruser      = ({ 10{prpsgl_rd_avail_grant[0]}} & dp0_amst_rd_ruser) |
                                  ({ 10{prpsgl_rd_avail_grant[1]}} & dp1_amst_rd_ruser) |
                                  ({ 10{prpsgl_rd_avail_grant[2]}} & cmb_amst_rd_ruser);

    assign prpsgl_rd_data       = ({512{prpsgl_rd_avail_grant[0]}} & dp0_amst_rd_data) |
                                  ({512{prpsgl_rd_avail_grant[1]}} & dp1_amst_rd_data) |
                                  ({512{prpsgl_rd_avail_grant[2]}} & cmb_amst_rd_data);

    assign prpsgl_rd_eop        = (    prpsgl_rd_avail_grant[0] & dp0_amst_rd_avail_1 & dp0_amst_rd_eop) |
                                  (    prpsgl_rd_avail_grant[1] & dp1_amst_rd_avail_1 & dp1_amst_rd_eop) |
                                  (    prpsgl_rd_avail_grant[2] & cmb_amst_rd_avail_1 & cmb_amst_rd_eop);

    assign prpsgl_rd_avail      = (    prpsgl_rd_avail_grant[0] & dp0_amst_rd_avail_1) |
                                  (    prpsgl_rd_avail_grant[1] & dp1_amst_rd_avail_1) |
                                  (    prpsgl_rd_avail_grant[2] & cmb_amst_rd_avail_1);

    assign sq_fetch_rd_avail_arb_req = {cmb_amst_rd_avail_2,dp1_amst_rd_avail_2,dp0_amst_rd_avail_2};
    assign sq_fetch_rd_avail_re_arb  = sq_fetch_rd_eop && sq_fetch_rd_ready;

    assign sq_fetch_rd_respid   = ({ 20{sq_fetch_rd_avail_grant[0]}} & dp0_amst_rd_ret_id) |
                                  ({ 20{sq_fetch_rd_avail_grant[1]}} & dp1_amst_rd_ret_id) |
                                  ({ 20{sq_fetch_rd_avail_grant[2]}} & cmb_amst_rd_ret_id);

    assign sq_fetch_rd_resp     = ({  2{sq_fetch_rd_avail_grant[0]}} & dp0_amst_rd_resp) |
                                  ({  2{sq_fetch_rd_avail_grant[1]}} & dp1_amst_rd_resp) |
                                  ({  2{sq_fetch_rd_avail_grant[2]}} & cmb_amst_rd_resp);

    assign sq_fetch_rd_ruser    = ({ 10{sq_fetch_rd_avail_grant[0]}} & dp0_amst_rd_ruser) |
                                  ({ 10{sq_fetch_rd_avail_grant[1]}} & dp1_amst_rd_ruser) |
                                  ({ 10{sq_fetch_rd_avail_grant[2]}} & cmb_amst_rd_ruser);

    assign sq_fetch_rd_data     = ({512{sq_fetch_rd_avail_grant[0]}} & dp0_amst_rd_data) |
                                  ({512{sq_fetch_rd_avail_grant[1]}} & dp1_amst_rd_data) |
                                  ({512{sq_fetch_rd_avail_grant[2]}} & cmb_amst_rd_data);

    assign sq_fetch_rd_eop      = (    sq_fetch_rd_avail_grant[0] & dp0_amst_rd_avail_2 & dp0_amst_rd_eop) |
                                  (    sq_fetch_rd_avail_grant[1] & dp1_amst_rd_avail_2 & dp1_amst_rd_eop) |
                                  (    sq_fetch_rd_avail_grant[2] & cmb_amst_rd_avail_2 & cmb_amst_rd_eop);

    assign sq_fetch_rd_avail    = (    sq_fetch_rd_avail_grant[0] & dp0_amst_rd_avail_2) |
                                  (    sq_fetch_rd_avail_grant[1] & dp1_amst_rd_avail_2) |
                                  (    sq_fetch_rd_avail_grant[2] & cmb_amst_rd_avail_2);

    assign cq_prp_rd_avail_arb_req = {cmb_amst_rd_avail_3,dp1_amst_rd_avail_3,dp0_amst_rd_avail_3};
    assign cq_prp_rd_avail_re_arb  = cq_prp_rd_eop && cq_prp_rd_ready;

    assign cq_prp_rd_ret_id      = ({ 20{cq_prp_rd_avail_grant[0]}} & dp0_amst_rd_ret_id) |
                                  ({ 20{cq_prp_rd_avail_grant[1]}} & dp1_amst_rd_ret_id) |
                                  ({ 20{cq_prp_rd_avail_grant[2]}} & cmb_amst_rd_ret_id);

    assign cq_prp_rd_resp       = ({  2{cq_prp_rd_avail_grant[0]}} & dp0_amst_rd_resp) |
                                  ({  2{cq_prp_rd_avail_grant[1]}} & dp1_amst_rd_resp) |
                                  ({  2{cq_prp_rd_avail_grant[2]}} & cmb_amst_rd_resp);

    assign cq_prp_rd_ruser      = ({ 10{cq_prp_rd_avail_grant[0]}} & dp0_amst_rd_ruser) |
                                  ({ 10{cq_prp_rd_avail_grant[1]}} & dp1_amst_rd_ruser) |
                                  ({ 10{cq_prp_rd_avail_grant[2]}} & cmb_amst_rd_ruser);

    assign cq_prp_rd_data       = ({512{cq_prp_rd_avail_grant[0]}} & dp0_amst_rd_data) |
                                  ({512{cq_prp_rd_avail_grant[1]}} & dp1_amst_rd_data) |
                                  ({512{cq_prp_rd_avail_grant[2]}} & cmb_amst_rd_data);

    assign cq_prp_rd_eop        = (cq_prp_rd_avail_grant[0] & dp0_amst_rd_avail_3 & dp0_amst_rd_eop) |
                                  (cq_prp_rd_avail_grant[1] & dp1_amst_rd_avail_3 & dp1_amst_rd_eop) |
                                  (cq_prp_rd_avail_grant[2] & cmb_amst_rd_avail_3 & cmb_amst_rd_eop);

    assign cq_prp_rd_dval       = (cq_prp_rd_avail_grant[0] & dp0_amst_rd_avail_3) |
                                  (cq_prp_rd_avail_grant[1] & dp1_amst_rd_avail_3) |
                                  (cq_prp_rd_avail_grant[2] & cmb_amst_rd_avail_3);







    nvmc_rr_3req_with_ctrl dma_wr_dp_cmb_arb(
        .clk    (clk                         ),
        .rst_n  (rst_n                       ),
        .req    (dma_host_wr_bvalid_arb_req  ),
        .re_arb (dma_host_wr_bvalid_re_arb   ),
        .grant  (dma_host_wr_bvalid_arb_grant)
    );
    nvmc_rr_3req_with_ctrl drbb_wr_dp_cmb_arb(
        .clk    (clk                       ),
        .rst_n  (rst_n                     ),
        .req    (drbb_h_wr_bvalid_arb_req  ),
        .re_arb (drbb_h_wr_bvalid_re_arb   ),
        .grant  (drbb_h_wr_bvalid_arb_grant)
    );
    nvmc_rr_3req_with_ctrl cq_wr_dp_cmb_arb(
        .clk    (clk                              ),
        .rst_n  (rst_n                            ),
        .req    (cq_update_bresp_wrvalid_arb_req  ),
        .re_arb (cq_update_bresp_wrvalid_re_arb   ),
        .grant  (cq_update_bresp_wrvalid_arb_grant)
    );
    nvmc_rr_3req_with_ctrl intr_wr_dp_arb(
        .clk    (clk                                ),
        .rst_n  (rst_n                              ),
        .req    (intr_update_bresp_wrvalid_arb_req  ),
        .re_arb (intr_update_bresp_wrvalid_re_arb   ),
        .grant  (intr_update_bresp_wrvalid_arb_grant)
    );


    nvmc_rr_3req_with_ctrl dma_host_rd_avail_arb(
        .clk    (clk                      ),
        .rst_n  (rst_n                    ),
        .req    (dma_host_rd_avail_arb_req),
        .re_arb (dma_host_rd_avail_re_arb ),
        .grant  (dma_host_rd_avail_grant  )
    );
    nvmc_rr_3req_with_ctrl prpsgl_rd_avail_arb(
        .clk    (clk                    ),
        .rst_n  (rst_n                  ),
        .req    (prpsgl_rd_avail_arb_req),
        .re_arb (prpsgl_rd_avail_re_arb ),
        .grant  (prpsgl_rd_avail_grant  )
    );
    nvmc_rr_3req_with_ctrl sq_fetch_rd_avail_arb(
        .clk    (clk                      ),
        .rst_n  (rst_n                    ),
        .req    (sq_fetch_rd_avail_arb_req),
        .re_arb (sq_fetch_rd_avail_re_arb ),
        .grant  (sq_fetch_rd_avail_grant  )
    );
    nvmc_rr_3req_with_ctrl cq_prp_rd_avail_arb(
        .clk    (clk                    ),
        .rst_n  (rst_n                  ),
        .req    (cq_prp_rd_avail_arb_req),
        .re_arb (cq_prp_rd_avail_re_arb ),
        .grant  (cq_prp_rd_avail_grant  )
    );

endmodule
