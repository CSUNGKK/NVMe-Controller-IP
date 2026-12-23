module cq_sent #(
    parameter QUEUE_NUM     = 256,
    parameter QUEUE_NUM_LOG = 9
)(
    input                            clk,
    input                            rst_n,
    input      [127:0]               ctrl_rst_n_vec,

    input      [3:0]                 ctrl_mps_vec[127:0],
    input      [1:0]                 ctrl_cmb_valid_vec,
    input      [1:0]                 ctrl_cmb_cqs_vec,
    input      [63:0]                ctrl_cmb_start_addr_vec[1:0],
    input      [63:0]                ctrl_cmb_end_addr_vec[1:0],

    input      [127:0]               admin_cq_en_vec,
    input      [63:0]                admin_cq_base_addr_vec[127:0],
    input      [15:0]                admin_cq_size_vec[127:0],
    output reg [15:0]                admin_cq_tail_ptr_vec[127:0],
    input      [15:0]                admin_cq_head_ptr_vec[127:0],
    output reg [127:0]               admin_cq_empty_vec,
    input      [127:0]               admin_cq_hdbl_wr_vec,
    input      [15:0]                admin_cq_almost_full_thr_vec[127:0],

    input      [QUEUE_NUM-1:0]       phy_cq_en_vec,
    input      [QUEUE_NUM-1:0]       phy_cq_en_d_vec,
    input      [QUEUE_NUM-1:0]       phy_cq_en_fall_vec,
    input      [63:0]                phy_cq_base_addr_vec[QUEUE_NUM-1:0],
    input      [15:0]                phy_cq_size_vec[QUEUE_NUM-1:0],
    input      [QUEUE_NUM-1:0]       phy_cq_contiguous_vec,
    input      [15:0]                phy_cq_vector_vec[QUEUE_NUM-1:0],
    input      [63:0]                phy_cq_prp_vec[QUEUE_NUM-1:0],
    input      [QUEUE_NUM-1:0]       phy_cq_prp_valid_vec,
    output reg [15:0]                phy_cq_tail_ptr_vec[QUEUE_NUM-1:0],
    input      [15:0]                phy_cq_head_ptr_vec[QUEUE_NUM-1:0],
    output reg [QUEUE_NUM-1:0]       phy_cq_empty_vec,
    input      [QUEUE_NUM-1:0]       phy_cq_hdbl_wr_vec,
    input      [12:0]                phy_cq_almost_full_thr_vec[QUEUE_NUM-1:0],
    output reg                       prp_over,
    output reg [QUEUE_NUM_LOG-2:0]   prp_over_phy_cq_id,

    input      [15:0]                admin_sq_head_ptr_vec[127:0],

    input      [QUEUE_NUM-1:0]       phy_sq_en_vec,
    input      [15:0]                phy_sq_head_ptr_vec[QUEUE_NUM-1:0],

    input      [63:0]                cq_buffer_base_addr,
    input      [15:0]                cq_buffer_size,
    input                            cq_buffer_head_wr,
    input      [15:0]                cq_buffer_head,
    output reg [15:0]                cq_buffer_tail,

    input                            intr_clr_mask,
    input      [15:0]                intr_clr_mask_qid,
    output                           intr_cq_almost_full,
    output     [255:0]               intr_status_phy_cq,
    output     [127:0]               intr_status_admin_cq,

    output reg                       delete_phy_sq_true,
    output reg [QUEUE_NUM_LOG-2:0]   delete_phy_sq_id,

    input                            sent_fifo_push,
    input      [159:0]               sent_fifo_wdata,
    input                            sent_fifo_wdata_valid,
    input      [1:0]                 sent_fifo_wdata_source,
    output                           sent_fifo_full,

    output reg                       cq_update_wr_req,
    output reg [63:0]                cq_update_wr_addr,
    output reg [12:0]                cq_update_wr_size,
    output reg [19:0]                cq_update_wr_int_id,
    output reg [9:0]                 cq_update_wr_user,
    output reg [511:0]               cq_update_wr_data,
    input                            cq_update_wr_ack,
    input      [9:0]                 cq_update_bresp_wrbuser,
    input      [19:0]                cq_update_bresp_wr_ret_id,
    input      [1:0]                 cq_update_bresp_wrbresp,
    input                            cq_update_bresp_wrvalid,

    output reg                       cq_back_wr_req,
    output reg [63:0]                cq_back_wr_addr,
    output reg [12:0]                cq_back_wr_size,
    output reg [19:0]                cq_back_wr_int_id,
    output     [7:0]                 cq_back_wr_user,
    output reg [255:0]               cq_back_wr_data,
    input                            cq_back_wr_ack,
    input      [7:0]                 cq_back_bresp_wrbuser,
    input      [19:0]                cq_back_bresp_wr_ret_id,
    input      [1:0]                 cq_back_bresp_wrbresp,
    input                            cq_back_bresp_wrvalid,

    output reg                       dmacq_release_valid,
    output     [2:0]                 dmacq_release_inf,
    input                            dmacq_release_ready,

    output reg                       ldcq_release_valid,
    output     [2:0]                 ldcq_release_inf,
    input                            ldcq_release_ready,

    output reg                       intr_trigger,
    output reg [QUEUE_NUM_LOG*2+7:0] intr_inf,

    output reg                       rls_read_cq,

    output                           resp_err_cq_wr,
    output     [15:0]                resp_err_cq_wr_phy_cq,
    output                           resp_err_cq_back,
    output     [15:0]                resp_err_cq_back_phy_cq

);
    localparam GET_PROPERTY   = 3'd0;
    localparam WAITE_CHOOSE   = 3'd1;
    localparam GET_PRP        = 3'd2;
    localparam GET_DONE       = 3'd3;
    localparam CQ_RELEASE     = 3'd4;

    localparam CQ_UPDATE_REQ  = 2'd0;
    localparam CQ_UPDATE_ACK  = 2'd1;
    localparam CQ_UPDATE_DATA = 2'd2;

    reg  [2:0]                 state_handle_nxt;
    reg  [2:0]                 state_handle;
    reg  [1:0]                 state_update_nxt;
    reg  [1:0]                 state_update;

    wire [15:0]                admin_cq_tail_ptr_vec_nxt[127:0];
    wire [15:0]                phy_cq_tail_ptr_vec_nxt[QUEUE_NUM-1:0];

    wire [QUEUE_NUM-1:0]       phy_cq_tail_ptr_clk_en_vec;
    wire [QUEUE_NUM-1:0]       phy_cq_ptr_in_mps_clk_en_vec;
    reg  [127:0]               admin_cq_en_d_vec;
    wire [127:0]               admin_cq_en_fall_vec;
    wire [127:0]               admin_cq_tail_ptr_clk_en_vec;
    reg                        prp_over_nxt;
    wire [QUEUE_NUM_LOG-2:0]   prp_over_phy_cq_id_nxt;
    wire                       cq_update_wr_req_nxt;
    wire [63:0]                cq_update_wr_addr_nxt;
    wire [12:0]                cq_update_wr_size_nxt;
    wire [19:0]                cq_update_wr_int_id_nxt;
    wire [9:0]                 cq_update_wr_user_nxt;
    wire [511:0]               cq_update_wr_data_nxt;
    wire                       intr_trigger_nxt;
    wire [QUEUE_NUM_LOG*2+7:0] intr_inf_nxt;


    wire [161:0]               sent_fifo_wdata_comb;
    wire                       sent_fifo_pop;
    wire [161:0]               sent_fifo_rdata;
    wire                       sent_fifo_rdata_valid;
    wire                       sent_fifo_empty;
    wire [31:0]                cq_entry_dw0;
    wire [31:0]                cq_entry_dw1;
    wire [31:0]                cq_entry_dw2;
    wire [31:0]                cq_entry_dw3;
    wire [15:0]                sent_fifo_sqid;
    wire [15:0]                sent_fifo_cid;
    wire [14:0]                sent_fifo_status;
    wire [15:0]                cur_sq_id;
    wire [15:0]                cur_cq_id;
    wire                       cur_cq_en;
    wire                       abort_cmd_complt;
    wire                       async_req_notif_complt;
    wire                       delete_io_sq_complt;
    wire                       delete_io_cq_complt;
    wire                       cur_cmd_is_read;
    wire [15:0]                special_id;
    wire                       cur_cq_port_id;
    wire [6:0]                 cur_ctrl_id;
    wire                       cur_cq_is_admin;
    wire                       cur_sq_is_admin;
    wire                       cur_sq_en;
    wire                       cur_cq_from_dma;
    wire                       cur_cq_from_ld;
    wire                       cur_cq_invalid;

    wire [127:0]               admin_cq_property_update_vec;
    wire                       admin_cq_phase_bit_vec_nxt[127:0];
    reg                        admin_cq_phase_bit_vec[127:0];
    wire [127:0]               admin_cq_db_wr_rd_vec_nxt;
    reg  [127:0]               admin_cq_db_wr_rd_vec;
    wire [127:0]               admin_cq_empty_vec_nxt;
    wire [17:0]                admin_cq_entry_num_vec[127:0];
    wire [127:0]               admin_cq_almost_full_vec_nxt;
    reg  [127:0]               admin_cq_almost_full_vec;
    wire [127:0]               admin_cq_full_vec_nxt;
    reg  [127:0]               admin_cq_full_vec;
    wire [127:0]               admin_cq_intr_mask_vec_nxt;
    reg  [127:0]               admin_cq_intr_mask_vec;

    wire [QUEUE_NUM-1:0]       phy_cq_property_update_vec;
    wire                       phy_cq_phase_bit_vec_nxt[QUEUE_NUM-1:0];
    reg                        phy_cq_phase_bit_vec[QUEUE_NUM-1:0];
    wire [15:0]                phy_cq_ptr_in_mps_vec_nxt[QUEUE_NUM-1:0];
    reg  [15:0]                phy_cq_ptr_in_mps_vec[QUEUE_NUM-1:0];
    wire [QUEUE_NUM-1:0]       phy_cq_db_wr_rd_vec_nxt;
    reg  [QUEUE_NUM-1:0]       phy_cq_db_wr_rd_vec;
    wire [QUEUE_NUM-1:0]       phy_cq_empty_vec_nxt;
    wire [17:0]                phy_cq_entry_num_vec[QUEUE_NUM-1:0];
    wire [QUEUE_NUM-1:0]       phy_cq_almost_full_vec_nxt;
    reg  [QUEUE_NUM-1:0]       phy_cq_almost_full_vec;
    wire [QUEUE_NUM-1:0]       phy_cq_full_vec_nxt;
    reg  [QUEUE_NUM-1:0]       phy_cq_full_vec;
    wire [QUEUE_NUM-1:0]       phy_cq_intr_mask_vec_nxt;
    reg  [QUEUE_NUM-1:0]       phy_cq_intr_mask_vec;

    reg  [3:0]                 ctrl_mps_s0[8-1:0];
    reg  [3:0]                 ctrl_mps;

    wire [1:0]                 ctrl_cmb_cqs_valid_vec;
    wire                       ctrl_cmb_cqs_valid;

    wire [63:0]                ctrl_cmb_start_addr_nxt;
    reg  [63:0]                ctrl_cmb_start_addr;
    wire [63:0]                ctrl_cmb_end_addr_nxt;
    reg  [63:0]                ctrl_cmb_end_addr;

    reg  [63:0]                admin_cq_base_addr_s0[8-1:0];
    reg  [15:0]                admin_cq_size_s0[8-1:0];
    reg                        admin_cq_phase_bit_s0[8-1:0];
    reg  [15:0]                admin_cq_tail_ptr_s0[8-1:0];
    reg  [15:0]                admin_sq_head_ptr_s0[8-1:0];

    reg  [63:0]                admin_cq_base_addr;
    reg  [15:0]                admin_cq_size;
    reg  [16:0]                admin_cq_abs_size;
    reg                        admin_cq_phase_bit;
    reg  [15:0]                admin_cq_tail_ptr;
    reg  [15:0]                admin_sq_head_ptr;

    reg  [63:0]                phy_cq_base_addr_s0[QUEUE_NUM/32-1:0];
    reg  [15:0]                phy_cq_size_s0[QUEUE_NUM/32-1:0];
    reg                        phy_cq_contiguous_s0[QUEUE_NUM/32-1:0];
    reg                        phy_cq_phase_bit_s0[QUEUE_NUM/32-1:0];
    reg  [15:0]                phy_cq_ptr_in_mps_s0[QUEUE_NUM/32-1:0];
    reg  [15:0]                phy_cq_tail_ptr_s0[QUEUE_NUM/32-1:0];
    reg  [63:0]                phy_cq_prp_s0[QUEUE_NUM/32-1:0];
    reg                        phy_cq_prp_valid_s0[QUEUE_NUM/32-1:0];
    reg  [15:0]                phy_cq_vector_s0[QUEUE_NUM/32-1:0];
    reg  [15:0]                phy_sq_head_ptr_s0[QUEUE_NUM/32-1:0];

    reg  [63:0]                phy_cq_base_addr;
    reg  [15:0]                phy_cq_size;
    reg                        phy_cq_contiguous;
    reg                        phy_cq_phase_bit;
    reg  [15:0]                phy_cq_ptr_in_mps;
    reg  [15:0]                phy_cq_tail_ptr;
    reg  [63:0]                phy_cq_prp;
    reg                        phy_cq_prp_valid;
    reg  [15:0]                phy_cq_vector;
    reg  [15:0]                phy_sq_head_ptr;

    reg  [15:0]                max_value_ptr_in_mps;
    wire                       get_cq_property_start_nxt;
    reg                        get_cq_property_start;

    wire                       cur_cq_to_cmb;
    wire [64:0]                cur_cq_update_addr;
    wire                       cur_cq_full;
    wire                       cur_cq_contiguous;
    wire [15:0]                cur_cq_vector;
    reg  [63:0]                cur_cq_base_addr;
    wire [15:0]                cur_cq_size;
    wire [15:0]                cur_cq_tail_ptr;
    wire                       cur_cq_phase_bit;
    wire [15:0]                cur_cq_ptr;
    wire [15:0]                cur_sq_head_ptr;
    wire [15:0]                cur_cq_ptr_in_mps;
    wire                       property_update_nxt;
    reg                        property_update;
    wire                       property_update_amdin_nxt;
    reg                        property_update_amdin;
    wire [6:0]                 property_update_ctrl_nxt;
    reg  [6:0]                 property_update_ctrl;
    wire [QUEUE_NUM_LOG-2:0]   property_update_qid_nxt;
    reg  [QUEUE_NUM_LOG-2:0]   property_update_qid;
    reg  [16:0]                nxt_cq_tail_ptr_nxt;
    reg  [15:0]                nxt_cq_tail_ptr;
    reg  [16:0]                nxt_nxt_cq_tail_ptr_nxt;
    reg  [15:0]                nxt_nxt_cq_tail_ptr;
    reg  [16:0]                nxt_cq_ptr_in_mps_nxt;
    reg  [15:0]                nxt_cq_ptr_in_mps;
    wire                       cq_entry_status_err;

    wire                       rls_read_cq_nxt;

    wire                       release_valid;
    wire [2:0]                 release_inf_nxt;
    reg  [2:0]                 release_inf;
    wire                       dmacq_release_valid_nxt;
    wire                       ldcq_release_valid_nxt;

    wire                       cq_entry_fifo_push;
    wire [233:0]               cq_entry_fifo_wdata;
    wire                       cq_entry_fifo_pop;
    wire                       cq_entry_fifo_rdata_valid;
    wire [233:0]               cq_entry_fifo_rdata;
    wire                       cq_entry_fifo_full;
    wire                       cq_entry_fifo_empty;

    wire                       delete_phy_sq_true_nxt;
    wire [QUEUE_NUM_LOG-2:0]   delete_phy_sq_id_nxt;

    wire                       wait_port0_resp_fifo_push;
    wire [QUEUE_NUM_LOG:0]     wait_resp_fifo_wdata;
    wire [6:0]                 wait_resp_fifo_wctrl;
    wire                       wait_port0_resp_fifo_pop;
    wire                       wait_port0_resp_fifo_rdata_valid;
    wire [QUEUE_NUM_LOG:0]     wait_port0_resp_fifo_rdata;
    wire                       wait_port0_resp_fifo_full;
    wire                       wait_port0_resp_fifo_empty;

    wire                       wait_port1_resp_fifo_push;
    wire                       wait_port1_resp_fifo_pop;
    wire                       wait_port1_resp_fifo_rdata_valid;
    wire [QUEUE_NUM_LOG:0]     wait_port1_resp_fifo_rdata;
    wire                       wait_port1_resp_fifo_full;
    wire                       wait_port1_resp_fifo_empty;

    wire                       wait_cmb_resp_fifo_push;
    wire                       wait_cmb_resp_fifo_pop;
    wire                       wait_cmb_resp_fifo_rdata_valid;
    wire [QUEUE_NUM_LOG:0]     wait_cmb_resp_fifo_rdata;
    wire                       wait_cmb_resp_fifo_full;
    wire                       wait_cmb_resp_fifo_empty;

    wire [QUEUE_NUM_LOG:0]     wait_resp_fifo_rdata;

    wire [127:0]               intr_status_admin_cq_nxt;
    wire [QUEUE_NUM-1:0]       intr_status_phy_cq_nxt;

    wire                       cq_back_flag;

    wire                       cq_back_fifo_push;
    wire [6:0]                 cq_back_fifo_push_ctrl_id;
    wire [159:0]               cq_back_fifo_wdata;
    wire                       cq_back_fifo_pop;
    wire                       cq_back_fifo_rdata_valid;
    wire [159:0]               cq_back_fifo_rdata;
    wire                       cq_back_fifo_full;
    wire                       cq_back_fifo_empty;


    wire                       cq_back_wr_other_nxt;
    reg                        cq_back_wr_other;
    wire                       cq_back_wr_req_nxt;
    wire [64:0]                cq_back_wr_addr_nxt;
    wire [64:0]                cq_back_wr_end_addr_nxt;
    wire [64:0]                cq_back_wr_real_end_addr;
    reg  [63:0]                cq_back_wr_end_addr;
    wire [64:0]                cq_back_wr_4k_addr;
    wire [12:0]                cq_back_wr_size_nxt;
    wire [19:0]                cq_back_wr_int_id_nxt;
    wire [9:0]                 cq_back_wr_user_nxt;
    wire [255:0]               cq_back_wr_data_nxt;
    wire [511:0]               cq_back_data;

    wire [16:0]                cq_buffer_tail_nxt;
    wire [17:0]                cq_buffer_tail_nxt_nxt;
    wire                       cq_buffer_full_nxt;
    reg                        cq_buffer_full;

    wire                       cq_back_req_ready;
    wire                       cq_back_wr_flag_nxt;
    reg                        cq_back_wr_flag;
    wire                       cq_back_wr_4k_flag_nxt;
    reg                        cq_back_wr_4k_flag;


    genvar i;
    generate
        for(i=0;i<8;i=i+1)begin:select_ctrl_mps
            always@(posedge clk)begin
                if(get_cq_property_start && ~cur_cq_is_admin)begin
                    ctrl_mps_s0[i] <= ctrl_mps_vec[i*16+ cur_ctrl_id[3:0]];
                end
            end
        end
    endgenerate
    always@(posedge clk)begin
        if(state_handle == WAITE_CHOOSE && ~cur_cq_is_admin)begin
            ctrl_mps <= ctrl_mps_s0[cur_ctrl_id[6:4]];
        end
    end



    assign ctrl_cmb_cqs_valid_vec = ctrl_cmb_valid_vec & ctrl_cmb_cqs_vec;
    assign ctrl_cmb_cqs_valid = cur_ctrl_id == 7'd64 ? ctrl_cmb_cqs_valid_vec[1] :
                                cur_ctrl_id == 7'd0 ? ctrl_cmb_cqs_valid_vec[0]: 1'b0;
    assign ctrl_cmb_start_addr_nxt = (get_cq_property_start || state_handle == WAITE_CHOOSE) && ctrl_cmb_cqs_valid ?
                                    (cur_ctrl_id[6] ? ctrl_cmb_start_addr_vec[1] : ctrl_cmb_start_addr_vec[0]):
                                     ctrl_cmb_start_addr;
    assign ctrl_cmb_end_addr_nxt   = (get_cq_property_start || state_handle == WAITE_CHOOSE) && ctrl_cmb_cqs_valid ?
                                    (cur_ctrl_id[6] ? ctrl_cmb_end_addr_vec[1] : ctrl_cmb_end_addr_vec[0]):
                                     ctrl_cmb_end_addr;
    always@(posedge clk)begin
        ctrl_cmb_start_addr <= ctrl_cmb_start_addr_nxt;
        ctrl_cmb_end_addr   <= ctrl_cmb_end_addr_nxt;
    end



    generate
        for(i=0;i<8;i=i+1)begin:select_admin_property
            always@(posedge clk)begin
                if(get_cq_property_start && cur_cq_is_admin)begin
                    admin_cq_base_addr_s0[i] <= admin_cq_base_addr_vec[i*16+ cur_ctrl_id[3:0]];
                    admin_cq_size_s0[i] <= admin_cq_size_vec[i*16+ cur_ctrl_id[3:0]];
                    admin_cq_phase_bit_s0[i] <= admin_cq_phase_bit_vec[i*16+ cur_ctrl_id[3:0]];
                    admin_cq_tail_ptr_s0[i] <= admin_cq_tail_ptr_vec[i*16+ cur_ctrl_id[3:0]];
                end
            end
        end
    endgenerate
    always@(posedge clk)begin
        if(cur_cq_is_admin && state_handle == WAITE_CHOOSE)begin
            admin_cq_base_addr <= admin_cq_base_addr_s0[cur_ctrl_id[6:4]];
            admin_cq_size <= admin_cq_size_s0[cur_ctrl_id[6:4]];
            admin_cq_phase_bit <= admin_cq_phase_bit_s0[cur_ctrl_id[6:4]];
            admin_cq_tail_ptr <= admin_cq_tail_ptr_s0[cur_ctrl_id[6:4]];
        end
    end



    generate
        for(i=0;i<128/16;i=i+1)begin:select_admin_sq_head
            always@(posedge clk)begin
                if(get_cq_property_start && cur_cq_is_admin)begin
                    admin_sq_head_ptr_s0[i] <= admin_sq_head_ptr_vec[i*16+ cur_ctrl_id[3:0]];
                end
            end
        end
    endgenerate
    always@(posedge clk)begin
        if(state_handle == WAITE_CHOOSE && cur_cq_is_admin)begin
            admin_sq_head_ptr <= admin_sq_head_ptr_s0[cur_ctrl_id[6:4]];
        end
    end



    generate
        for(i=0;i<QUEUE_NUM/32;i=i+1)begin:select_io_property
            always@(posedge clk)begin
                if(get_cq_property_start && ~cur_cq_is_admin)begin
                    phy_cq_base_addr_s0[i] <= phy_cq_base_addr_vec[i*32+ cur_cq_id[4:0]];
                    phy_cq_size_s0[i] <= phy_cq_size_vec[i*32+ cur_cq_id[4:0]];
                    phy_cq_contiguous_s0[i] <= phy_cq_contiguous_vec[i*32+ cur_cq_id[4:0]];
                    phy_cq_phase_bit_s0[i] <= phy_cq_phase_bit_vec[i*32+ cur_cq_id[4:0]];
                    phy_cq_ptr_in_mps_s0[i] <= phy_cq_ptr_in_mps_vec[i*32+ cur_cq_id[4:0]];
                    phy_cq_tail_ptr_s0[i] <= phy_cq_tail_ptr_vec[i*32+ cur_cq_id[4:0]];
                    phy_cq_vector_s0[i] <= phy_cq_vector_vec[i*32+ cur_cq_id[4:0]];
                end
                if((get_cq_property_start && ~cur_cq_is_admin) || state_handle == GET_PRP)begin
                    phy_cq_prp_s0[i] <= phy_cq_prp_vec[i*32+ cur_cq_id[4:0]];
                    phy_cq_prp_valid_s0[i] <= phy_cq_prp_valid_vec[i*32+ cur_cq_id[4:0]];
                end
            end
        end
    endgenerate
    always@(posedge clk)begin
        if(~cur_cq_is_admin && state_handle == WAITE_CHOOSE)begin
            phy_cq_base_addr <= phy_cq_base_addr_s0[cur_cq_id[QUEUE_NUM_LOG-2:5]];
            phy_cq_size <= phy_cq_size_s0[cur_cq_id[QUEUE_NUM_LOG-2:5]];
            phy_cq_contiguous <= phy_cq_contiguous_s0[cur_cq_id[QUEUE_NUM_LOG-2:5]];
            phy_cq_phase_bit <= phy_cq_phase_bit_s0[cur_cq_id[QUEUE_NUM_LOG-2:5]];
            phy_cq_ptr_in_mps <= phy_cq_ptr_in_mps_s0[cur_cq_id[QUEUE_NUM_LOG-2:5]];
            phy_cq_tail_ptr <= phy_cq_tail_ptr_s0[cur_cq_id[QUEUE_NUM_LOG-2:5]];
            phy_cq_vector <= phy_cq_vector_s0[cur_cq_id[QUEUE_NUM_LOG-2:5]];
        end
        if((~cur_cq_is_admin && state_handle == WAITE_CHOOSE) || (state_handle == GET_PRP))begin
            phy_cq_prp <= phy_cq_prp_s0[cur_cq_id[QUEUE_NUM_LOG-2:5]];
            phy_cq_prp_valid <= phy_cq_prp_valid_s0[cur_cq_id[QUEUE_NUM_LOG-2:5]];
        end
    end



    generate
        for(i=0;i<QUEUE_NUM/32;i=i+1)begin:select_phy_sq_head
            always@(posedge clk)begin
                if(get_cq_property_start && ~cur_cq_is_admin)begin
                    phy_sq_head_ptr_s0[i] <= phy_sq_head_ptr_vec[i*32+ cur_sq_id[4:0]];
                end
            end
        end
    endgenerate
    always@(posedge clk)begin
        if(state_handle == WAITE_CHOOSE && ~cur_cq_is_admin)begin
            phy_sq_head_ptr <= phy_sq_head_ptr_s0[cur_sq_id[QUEUE_NUM_LOG-2:5]];
        end
    end



    always@(*)begin
        state_handle_nxt = state_handle;
        case(state_handle)
            GET_PROPERTY:begin
                if(~sent_fifo_empty && cur_cq_invalid)begin
                    state_handle_nxt = CQ_RELEASE;
                end else if(get_cq_property_start)begin
                    state_handle_nxt = WAITE_CHOOSE;
                end
            end
            WAITE_CHOOSE:begin
                if(cur_cq_is_admin)
                    state_handle_nxt = GET_DONE;
                else
                    state_handle_nxt = GET_PRP;
            end
            GET_PRP:begin
                if(~sent_fifo_rdata_valid || ~cur_cq_en)
                    state_handle_nxt = CQ_RELEASE;
                else if(~cur_cq_is_admin && ~phy_cq_contiguous && ~phy_cq_prp_valid)
                    state_handle_nxt = GET_PRP;
                else
                    state_handle_nxt = GET_DONE;
            end
            GET_DONE:begin
                if((~cur_cq_full && ~cq_entry_fifo_full) || (cur_cq_full && ~cq_back_fifo_full))
                    state_handle_nxt = CQ_RELEASE;
            end
            CQ_RELEASE:begin
                if(~dmacq_release_valid && ~ldcq_release_valid)
                    state_handle_nxt = GET_PROPERTY;
                else if((dmacq_release_valid && dmacq_release_ready) || (ldcq_release_valid && ldcq_release_ready))
                    state_handle_nxt = GET_PROPERTY;
            end
            default: state_handle_nxt = GET_PROPERTY;
        endcase
    end

    assign get_cq_property_start_nxt = state_handle == GET_PROPERTY && ~sent_fifo_empty && sent_fifo_rdata_valid && cur_cq_en && cur_sq_en;
    assign cur_cq_invalid            = ~sent_fifo_rdata_valid || ~cur_cq_en || ~cur_sq_en;


    always@(*)begin
        if(ctrl_mps <= 4'd7)
            max_value_ptr_in_mps = 16'hFFFF >> (4'd8 - ctrl_mps);
        else
            max_value_ptr_in_mps = 16'hFFFF;
    end
    assign cur_cq_full       = cur_cq_is_admin ? admin_cq_full_vec[cur_ctrl_id] : phy_cq_full_vec[cur_cq_id[QUEUE_NUM_LOG-1:0]];
    assign cur_cq_contiguous = (cur_cq_is_admin || (~cur_cq_is_admin && phy_cq_contiguous));
    assign cur_cq_vector     = ({16{cur_cq_is_admin}} & 16'd0)              | ({16{~cur_cq_is_admin}} & phy_cq_vector);
    assign cur_cq_size       = ({16{cur_cq_is_admin}} & admin_cq_size)      | ({16{~cur_cq_is_admin}} & phy_cq_size);
    assign cur_cq_tail_ptr   = ({16{cur_cq_is_admin}} & admin_cq_tail_ptr)  | ({16{~cur_cq_is_admin}} & phy_cq_tail_ptr);
    assign cur_cq_phase_bit  = (cur_cq_is_admin & admin_cq_phase_bit)       | (~cur_cq_is_admin & phy_cq_phase_bit);
    assign cur_cq_ptr = ({16{cur_cq_is_admin}} & admin_cq_tail_ptr) |
                        ({16{~cur_cq_is_admin & cur_cq_contiguous}} & phy_cq_tail_ptr) |
                        ({16{~cur_cq_is_admin & ~cur_cq_contiguous}} & phy_cq_ptr_in_mps);
    assign cur_sq_head_ptr   = ({16{cur_cq_is_admin}} & admin_sq_head_ptr) | ({16{~cur_cq_is_admin}} & phy_sq_head_ptr);
    assign cur_cq_ptr_in_mps = phy_cq_ptr_in_mps;
    always@(*)begin
        cur_cq_base_addr = 64'h0;
        if(cur_cq_is_admin)
            cur_cq_base_addr = admin_cq_base_addr;
        else if(phy_cq_contiguous)
            cur_cq_base_addr = phy_cq_base_addr;
        else
            cur_cq_base_addr = phy_cq_prp;
    end
    assign cur_cq_update_addr        = {1'b0,cur_cq_base_addr} + {45'h0,cur_cq_ptr,4'b0};
    assign cur_cq_to_cmb             = ctrl_cmb_cqs_valid && (cur_cq_update_addr[63:0] >= ctrl_cmb_start_addr && cur_cq_update_addr[63:0] < ctrl_cmb_end_addr);
    assign property_update_nxt       = state_handle == GET_DONE && ~cq_entry_fifo_full && sent_fifo_rdata_valid && cur_cq_en && ~cur_cq_full;
    assign property_update_amdin_nxt = cur_cq_is_admin;
    assign property_update_qid_nxt   = property_update_nxt && ~cur_cq_is_admin ? cur_cq_id[QUEUE_NUM_LOG-2:0] : property_update_qid;
    assign property_update_ctrl_nxt  = property_update_nxt && cur_cq_is_admin ? cur_ctrl_id : property_update_ctrl;
    always@(*)begin
        nxt_cq_tail_ptr_nxt = {1'b0,nxt_cq_tail_ptr};
        if(state_handle == GET_DONE && ~cq_entry_fifo_full)begin
            if(cur_cq_tail_ptr == cur_cq_size)
                nxt_cq_tail_ptr_nxt = 17'd0;
            else
                nxt_cq_tail_ptr_nxt = {1'b0,cur_cq_tail_ptr} + 17'd1;
        end
    end
    always@(*)begin
        nxt_nxt_cq_tail_ptr_nxt = {1'b0,nxt_nxt_cq_tail_ptr};
        if(state_handle == GET_DONE && ~cq_entry_fifo_full)begin
            if({1'b0,cur_cq_tail_ptr}+ 17'd1 == {1'b0,cur_cq_size})
                nxt_nxt_cq_tail_ptr_nxt = 17'd0;
            else
                nxt_nxt_cq_tail_ptr_nxt = {1'b0,nxt_cq_tail_ptr_nxt[15:0]} + 17'd1;
        end
    end
    always@(*)begin
        nxt_cq_ptr_in_mps_nxt = {1'b0,nxt_cq_ptr_in_mps};
        if(state_handle == GET_DONE  && ~cq_entry_fifo_full && ~cur_cq_contiguous)begin
            if(cur_cq_ptr_in_mps == max_value_ptr_in_mps || (nxt_cq_tail_ptr_nxt == 17'd0))
                nxt_cq_ptr_in_mps_nxt = 17'd0;
            else
                nxt_cq_ptr_in_mps_nxt = {1'b0,cur_cq_ptr_in_mps} + 17'd1;
        end
    end
    always@(*)begin
        prp_over_nxt = 1'b0;
        if(state_handle == GET_DONE  && ~cq_entry_fifo_full && ~cur_cq_contiguous && sent_fifo_rdata_valid && cur_cq_en && ~cur_cq_full)begin
            if(cur_cq_ptr_in_mps == max_value_ptr_in_mps || (nxt_cq_tail_ptr_nxt == 17'd0))
                prp_over_nxt = 1'b1;
        end
    end
    assign prp_over_phy_cq_id_nxt = prp_over_nxt ? cur_cq_id[QUEUE_NUM_LOG-2:0]: prp_over_phy_cq_id;

    assign cq_entry_fifo_push = state_handle == GET_DONE && ~cq_entry_fifo_full && sent_fifo_rdata_valid && cur_cq_en && ~cur_cq_full;
    assign cq_entry_dw0       = sent_fifo_rdata[31:0];
    assign cq_entry_dw1       = sent_fifo_rdata[63:32];
    assign sent_fifo_sqid    = sent_fifo_rdata[79:64];
    assign sent_fifo_cid     = sent_fifo_rdata[95:80];
    assign sent_fifo_status  = sent_fifo_rdata[110:96];
    assign cq_entry_dw2       = {sent_fifo_sqid,cur_sq_head_ptr};
    assign cq_entry_dw3       = {cur_cq_phase_bit,sent_fifo_status,sent_fifo_cid};
    assign cq_entry_fifo_wdata  = {cur_cq_port_id,cur_cq_to_cmb,cur_cq_vector,cur_cq_is_admin,cur_cq_id,cur_ctrl_id,cur_cq_update_addr[63:0],
                                  cq_entry_dw3,cq_entry_dw2,cq_entry_dw1,cq_entry_dw0};

    assign delete_phy_sq_true_nxt    = state_handle == GET_DONE && ~cq_entry_fifo_full  && cur_cq_is_admin && delete_io_sq_complt && sent_fifo_rdata_valid && cur_cq_en ? 1'b1 : 1'b0;
    assign delete_phy_sq_id_nxt      = delete_phy_sq_true_nxt ? special_id[QUEUE_NUM_LOG-2:0] : delete_phy_sq_id;

    assign cq_back_fifo_push         = state_handle == GET_DONE && ~cq_back_fifo_full && sent_fifo_rdata_valid && cur_cq_en && cur_cq_full;
    assign cq_back_fifo_wdata        = sent_fifo_rdata[159:0];
    assign cq_back_fifo_push_ctrl_id = sent_fifo_rdata[152+:7];

    assign rls_read_cq_nxt           = (cq_entry_fifo_push || cq_back_fifo_push) && cur_cmd_is_read;

    assign cq_back_flag              = cq_back_fifo_push;
    assign release_valid = (state_handle == GET_PROPERTY && (~sent_fifo_empty && cur_cq_invalid)) ||
                           (state_handle == GET_PRP      && (~sent_fifo_rdata_valid || ~cur_cq_en)) ||
                           (state_handle == GET_DONE     && ((~cur_cq_full && ~cq_entry_fifo_full) || (cur_cq_full && ~cq_back_fifo_full)));
    assign dmacq_release_valid_nxt = dmacq_release_valid && dmacq_release_ready ? 1'b0 :
                                     cur_cq_from_dma && release_valid ? 1'b1 : dmacq_release_valid;
    assign ldcq_release_valid_nxt  = ldcq_release_valid && ldcq_release_ready ? 1'b0 :
                                     cur_cq_from_ld && release_valid ? 1'b1 : ldcq_release_valid;
    assign release_inf_nxt = (dmacq_release_valid_nxt && ~dmacq_release_valid) ||
                             (ldcq_release_valid_nxt && ~ldcq_release_valid) ? {cq_back_flag,~cur_cq_en,(~cur_sq_en || ~sent_fifo_rdata_valid)} : release_inf;
    assign dmacq_release_inf = release_inf;
    assign ldcq_release_inf  = release_inf;
    generate
        for(i=0;i<128;i=i+1)begin :admin_cq_property
            assign admin_cq_property_update_vec[i] = property_update_amdin && property_update && property_update_ctrl[6:0] == i[6:0];
            assign admin_cq_tail_ptr_vec_nxt[i] = ~admin_cq_en_vec[i] ? 16'b0 :
                                                  admin_cq_property_update_vec[i] ? nxt_cq_tail_ptr : admin_cq_tail_ptr_vec[i];

            assign admin_cq_en_fall_vec[i]         = admin_cq_en_d_vec[i] && ~admin_cq_en_vec[i];
            assign admin_cq_tail_ptr_clk_en_vec[i] = admin_cq_en_vec[i] ? admin_cq_property_update_vec[i] : admin_cq_en_fall_vec[i];

            assign admin_cq_phase_bit_vec_nxt[i] = ~admin_cq_en_vec[i] ? 1'b1:
                                                   admin_cq_property_update_vec[i] && admin_cq_tail_ptr_vec[i] == admin_cq_size_vec[i] ?
                                                   ~admin_cq_phase_bit_vec[i] : admin_cq_phase_bit_vec[i];

            assign admin_cq_db_wr_rd_vec_nxt[i] = admin_cq_hdbl_wr_vec[i] || ~admin_cq_en_vec[i] ? 1'b0 :
                                                  admin_cq_property_update_vec[i] ? 1'b1 :
                                                  admin_cq_db_wr_rd_vec[i];

            assign admin_cq_empty_vec_nxt[i] = (!admin_cq_en_vec[i] || (admin_cq_tail_ptr_vec[i] == admin_cq_head_ptr_vec[i] && ~admin_cq_db_wr_rd_vec[i])) ? 1'b1 : 1'b0;

            assign admin_cq_full_vec_nxt[i] = admin_cq_property_update_vec[i] && (nxt_nxt_cq_tail_ptr == admin_cq_head_ptr_vec[i]) && ~admin_cq_hdbl_wr_vec[i] ? 1'b1 :
                                              admin_cq_hdbl_wr_vec[i] ? 1'b0 :admin_cq_full_vec[i];

            assign admin_cq_entry_num_vec[i] = admin_cq_tail_ptr_vec[i] < admin_cq_head_ptr_vec[i] ?
                                               {2'b0,admin_cq_tail_ptr_vec[i]} + {2'b0,admin_cq_size_vec[i]} - {2'b0,admin_cq_head_ptr_vec[i]} :
                                               {2'b0,admin_cq_tail_ptr_vec[i]} - {2'b0,admin_cq_head_ptr_vec[i]};

            assign admin_cq_intr_mask_vec_nxt[i] = intr_clr_mask && intr_clr_mask_qid[15] && intr_clr_mask_qid[6:0] == i[6:0] ? intr_clr_mask_qid[14] : admin_cq_intr_mask_vec[i];

            assign admin_cq_almost_full_vec_nxt[i]  = intr_clr_mask && intr_clr_mask_qid[15] && (intr_clr_mask_qid[6:0] == i[6:0]) && intr_clr_mask_qid[13] ? 1'b0:
                                           admin_cq_en_vec[i] && ~admin_cq_intr_mask_vec[i] && (admin_cq_entry_num_vec[i][15:0] >= admin_cq_almost_full_thr_vec[i]) ? 1'b1:
                                           admin_cq_almost_full_vec[i];


            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    admin_cq_en_d_vec[i]              <= 1'b0;
                end else begin
                    admin_cq_en_d_vec[i]              <= admin_cq_en_vec[i];
                end
            end

            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    admin_cq_phase_bit_vec [i]       <= 1'b0;
                    admin_cq_db_wr_rd_vec[i]         <= 1'b0;
                    admin_cq_empty_vec[i]            <= 1'b0;
                    admin_cq_full_vec[i]             <= 1'b0;
                    admin_cq_almost_full_vec[i]      <= 1'b0;
                    admin_cq_intr_mask_vec[i]        <= 1'b0;
                    admin_cq_almost_full_vec[i]      <= 1'b0;
                end else begin
                    admin_cq_phase_bit_vec [i]       <= admin_cq_phase_bit_vec_nxt[i];
                    admin_cq_db_wr_rd_vec[i]         <= admin_cq_db_wr_rd_vec_nxt[i];
                    admin_cq_empty_vec[i]            <= admin_cq_empty_vec_nxt[i];
                    admin_cq_full_vec[i]             <= admin_cq_full_vec_nxt[i];
                    admin_cq_intr_mask_vec[i]        <= admin_cq_intr_mask_vec_nxt[i];
                    admin_cq_almost_full_vec[i]      <= admin_cq_almost_full_vec_nxt[i];
                end
            end


            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    admin_cq_tail_ptr_vec[i]         <= 16'd0;
                end else if(admin_cq_tail_ptr_clk_en_vec[i])begin
                    admin_cq_tail_ptr_vec[i]         <= admin_cq_tail_ptr_vec_nxt[i];
                end else begin
                    admin_cq_tail_ptr_vec[i]         <= admin_cq_tail_ptr_vec[i];
                end
            end
        end

        for(i=0;i<QUEUE_NUM;i=i+1)begin:phy_cq_property
            assign phy_cq_property_update_vec[i]   = ~property_update_amdin && property_update && property_update_qid[QUEUE_NUM_LOG-2:0] == i[QUEUE_NUM_LOG-2:0];

            assign phy_cq_tail_ptr_clk_en_vec[i]   = phy_cq_en_vec[i] ? phy_cq_property_update_vec[i] : phy_cq_en_fall_vec[i];
            assign phy_cq_ptr_in_mps_clk_en_vec[i] = phy_cq_en_vec[i] ? phy_cq_property_update_vec[i] : phy_cq_en_fall_vec[i];
            assign phy_cq_tail_ptr_vec_nxt[i] = ~phy_cq_en_vec[i] ? 16'b0 :
                                                phy_cq_property_update_vec[i] ? nxt_cq_tail_ptr :
                                                phy_cq_tail_ptr_vec[i];

            assign phy_cq_ptr_in_mps_vec_nxt[i] = ~phy_cq_en_vec[i] ? 16'b0 :
                                                  phy_cq_property_update_vec[i] ? nxt_cq_ptr_in_mps :
                                                  phy_cq_ptr_in_mps_vec[i];

            assign phy_cq_phase_bit_vec_nxt[i] = ~phy_cq_en_vec[i] ? 1'b1 :
                                                 phy_cq_property_update_vec[i] && phy_cq_tail_ptr_vec[i] == phy_cq_size_vec[i] ? ~phy_cq_phase_bit_vec[i] :
                                                 phy_cq_phase_bit_vec[i];

            assign phy_cq_db_wr_rd_vec_nxt[i] = phy_cq_hdbl_wr_vec[i] || ~phy_cq_en_vec[i] ? 1'b0 :
                                                phy_cq_property_update_vec[i] ? 1'b1 :
                                                phy_cq_db_wr_rd_vec[i];

            assign phy_cq_empty_vec_nxt[i] = (!phy_cq_en_vec[i] || phy_cq_tail_ptr_vec[i] == phy_cq_head_ptr_vec[i] && ~phy_cq_db_wr_rd_vec[i]) ? 1'b1 : 1'b0;

            assign phy_cq_full_vec_nxt[i] = phy_cq_property_update_vec[i] && (nxt_nxt_cq_tail_ptr == phy_cq_head_ptr_vec[i]) && ~phy_cq_hdbl_wr_vec[i] ? 1'b1 :
                                            phy_cq_hdbl_wr_vec[i] ? 1'b0 :phy_cq_full_vec[i];

            assign phy_cq_entry_num_vec[i] = phy_cq_tail_ptr_vec[i] < phy_cq_head_ptr_vec[i] ?
                                             {2'b0,phy_cq_tail_ptr_vec[i]} + {2'b0,phy_cq_size_vec[i]} - {2'b0,phy_cq_head_ptr_vec[i]} :
                                             {2'b0,phy_cq_tail_ptr_vec[i]} - {2'b0,phy_cq_head_ptr_vec[i]};

            assign phy_cq_intr_mask_vec_nxt[i] = intr_clr_mask && ~intr_clr_mask_qid[15] && intr_clr_mask_qid[12:0] == i[12:0] ? intr_clr_mask_qid[14] : phy_cq_intr_mask_vec[i];

            assign phy_cq_almost_full_vec_nxt[i]  = intr_clr_mask && ~intr_clr_mask_qid[15] && intr_clr_mask_qid[12:0] == i[12:0] && intr_clr_mask_qid[13] ? 1'b0:
                                                    phy_cq_en_vec[i] && ~phy_cq_intr_mask_vec[i] && (phy_cq_entry_num_vec[i][15:0] >= {3'd0,phy_cq_almost_full_thr_vec[i]}) ? 1'b1:
                                                    phy_cq_almost_full_vec[i];
            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    phy_cq_phase_bit_vec [i]       <= 1'b1;
                    phy_cq_db_wr_rd_vec[i]         <= 1'b0;
                    phy_cq_empty_vec[i]            <= 1'b0;
                    phy_cq_full_vec[i]             <= 1'b0;
                    phy_cq_intr_mask_vec[i]        <= 1'b0;
                    phy_cq_almost_full_vec[i]      <= 1'b0;
                end else begin
                    phy_cq_phase_bit_vec [i]       <= phy_cq_phase_bit_vec_nxt[i];
                    phy_cq_db_wr_rd_vec[i]         <= phy_cq_db_wr_rd_vec_nxt[i];
                    phy_cq_empty_vec[i]            <= phy_cq_empty_vec_nxt[i];
                    phy_cq_full_vec[i]             <= phy_cq_full_vec_nxt[i];
                    phy_cq_intr_mask_vec[i]        <= phy_cq_intr_mask_vec_nxt[i];
                    phy_cq_almost_full_vec[i]      <= phy_cq_almost_full_vec_nxt[i];
                end
            end


            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    phy_cq_tail_ptr_vec[i]         <= 16'd0;
                end else if(phy_cq_tail_ptr_clk_en_vec[i])begin
                    phy_cq_tail_ptr_vec[i]         <= phy_cq_tail_ptr_vec_nxt[i];
                end else begin
                    phy_cq_tail_ptr_vec[i]         <= phy_cq_tail_ptr_vec[i];
                end
            end

            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    phy_cq_ptr_in_mps_vec[i]       <= 16'd0;
                end else if(phy_cq_ptr_in_mps_clk_en_vec[i])begin
                    phy_cq_ptr_in_mps_vec[i]       <= phy_cq_ptr_in_mps_vec_nxt[i];
                end else begin
                    phy_cq_ptr_in_mps_vec[i]       <= phy_cq_ptr_in_mps_vec[i];
                end
            end
        end
    endgenerate

    assign intr_status_admin_cq = admin_cq_almost_full_vec;
    assign intr_status_phy_cq   = phy_cq_almost_full_vec;
    assign intr_cq_almost_full  = |intr_status_admin_cq || |intr_status_phy_cq;


    always@(*)begin
        state_update_nxt = state_update;
        case(state_update)
            CQ_UPDATE_REQ:begin
                if(~cq_entry_fifo_empty && cq_entry_fifo_rdata_valid &&(
                ({cq_entry_fifo_rdata[233],cq_entry_fifo_rdata[232]} == 2'b00 && ~wait_port0_resp_fifo_full) ||
                ({cq_entry_fifo_rdata[233],cq_entry_fifo_rdata[232]} == 2'b10 && ~wait_port1_resp_fifo_full) ||
                (cq_entry_fifo_rdata[232] == 1'b1 && ~wait_cmb_resp_fifo_full)
                ))
                    state_update_nxt = CQ_UPDATE_ACK;
            end
            CQ_UPDATE_ACK:begin
                if(cq_update_wr_ack)
                    state_update_nxt = CQ_UPDATE_DATA;
            end
            CQ_UPDATE_DATA:begin
                state_update_nxt = CQ_UPDATE_REQ;
            end
            default: state_update_nxt = CQ_UPDATE_REQ;
        endcase
    end
    assign cq_update_wr_req_nxt     = state_update_nxt == CQ_UPDATE_ACK ? 1'b1 :
                                      cq_update_wr_req && cq_update_wr_ack ? 1'b0 : cq_update_wr_req;
    assign cq_update_wr_addr_nxt  = state_update == CQ_UPDATE_REQ && ~cq_entry_fifo_empty  ? cq_entry_fifo_rdata[128+:64] : cq_update_wr_addr;
    assign cq_update_wr_size_nxt  = state_update == CQ_UPDATE_REQ && ~cq_entry_fifo_empty  ? 13'd16 : cq_update_wr_size;
    assign cq_update_wr_int_id_nxt = state_update == CQ_UPDATE_REQ && ~cq_entry_fifo_empty  ? {{20-1-QUEUE_NUM_LOG+1-7{1'b0}},cq_entry_fifo_rdata[215],cq_entry_fifo_rdata[199+:QUEUE_NUM_LOG-1],cq_entry_fifo_rdata[192+:7]} : cq_update_wr_int_id;
    assign cq_update_wr_user_nxt  = state_update == CQ_UPDATE_REQ && ~cq_entry_fifo_empty  ? {cq_entry_fifo_rdata[233],1'b0,cq_entry_fifo_rdata[232],cq_entry_fifo_rdata[192+:7]} : cq_update_wr_user;

    assign cq_update_wr_data_nxt    = state_update == CQ_UPDATE_REQ && ~cq_entry_fifo_empty  ?
                                      {384'h0,cq_entry_fifo_rdata[127:0]} << {cq_update_wr_addr_nxt[5:4],7'd0} :
                                      cq_update_wr_data;
    assign cq_entry_status_err       = |cq_entry_fifo_rdata[96+30:96+16];
    assign cq_entry_fifo_pop         = state_update == CQ_UPDATE_DATA || (~cq_entry_fifo_empty && ~cq_entry_fifo_rdata_valid);
    assign wait_port0_resp_fifo_push = state_update == CQ_UPDATE_DATA && ~cq_update_wr_user[9] && ~cq_update_wr_user[7];
    assign wait_port1_resp_fifo_push = state_update == CQ_UPDATE_DATA &&  cq_update_wr_user[9] && ~cq_update_wr_user[7];
    assign wait_cmb_resp_fifo_push   = state_update == CQ_UPDATE_DATA &&  cq_update_wr_user[7];
    assign wait_resp_fifo_wdata      = {cq_entry_status_err,cq_entry_fifo_rdata[216+:QUEUE_NUM_LOG]};
    assign wait_resp_fifo_wctrl      = cq_entry_fifo_rdata[192+:7];
    assign wait_port0_resp_fifo_pop  = cq_update_bresp_wrvalid && ~cq_update_bresp_wrbuser[9] &&  ~cq_update_bresp_wrbuser[7];
    assign wait_port1_resp_fifo_pop  = cq_update_bresp_wrvalid &&  cq_update_bresp_wrbuser[9] &&  ~cq_update_bresp_wrbuser[7];
    assign wait_cmb_resp_fifo_pop    = cq_update_bresp_wrvalid &&  cq_update_bresp_wrbuser[7];
    assign intr_trigger_nxt = cq_update_bresp_wrvalid && cq_update_bresp_wrbresp == 2'b00 &&
                             ((wait_port0_resp_fifo_pop & wait_port0_resp_fifo_rdata_valid) ||
                              (wait_port1_resp_fifo_pop & wait_port1_resp_fifo_rdata_valid) ||
                              (wait_cmb_resp_fifo_pop   & wait_cmb_resp_fifo_rdata_valid)
                             );
    assign wait_resp_fifo_rdata = ({(QUEUE_NUM_LOG+1){wait_port0_resp_fifo_pop}} & wait_port0_resp_fifo_rdata) |
                                  ({(QUEUE_NUM_LOG+1){wait_port1_resp_fifo_pop}} & wait_port1_resp_fifo_rdata) |
                                  ({(QUEUE_NUM_LOG+1){wait_cmb_resp_fifo_pop}}   & wait_cmb_resp_fifo_rdata);
    assign intr_inf_nxt = intr_trigger_nxt ? {wait_resp_fifo_rdata,cq_update_bresp_wr_ret_id[QUEUE_NUM_LOG+7-1:0]} : intr_inf;

    assign resp_err_cq_wr        = cq_update_bresp_wrvalid && cq_update_bresp_wrbresp != 2'b00;
    assign resp_err_cq_wr_phy_cq = {{16-QUEUE_NUM_LOG{1'b0}},cq_update_bresp_wr_ret_id[7+:QUEUE_NUM_LOG]};


    assign cq_back_req_ready   = cq_back_wr_req_nxt && ~cq_back_wr_req;
    assign cq_back_wr_flag_nxt = cq_back_wr_req && cq_back_wr_ack && cq_back_wr_int_id[19] ? 1'b1 : cq_back_bresp_wrvalid && cq_back_bresp_wr_ret_id[19] ? 1'b0 : cq_back_wr_flag;
    assign cq_back_wr_other_nxt     = cq_back_req_ready ? (cq_back_wr_real_end_addr[5] ^ cq_back_wr_addr_nxt[5]) :
                                      cq_back_wr_ack ? 1'b0 : cq_back_wr_other;
    assign cq_back_wr_req_nxt       = cq_back_wr_req && cq_back_wr_ack && ~cq_back_wr_other ? 1'b0 :
                                       ~cq_back_fifo_empty && cq_back_fifo_rdata_valid && ~cq_buffer_full &&~cq_back_wr_flag ? 1'b1 : cq_back_wr_req;
    assign cq_back_wr_addr_nxt      = cq_back_req_ready ?
                                      (~cq_back_wr_4k_flag ? {1'b0,cq_buffer_base_addr} + {45'd0,cq_buffer_tail,4'b0} + {47'd0,cq_buffer_tail,2'b0} :
                                      {1'b0,cq_back_wr_4k_addr[63:12],12'd0}) :
                                      {1'b0,cq_back_wr_addr};
    assign cq_back_wr_end_addr_nxt  = cq_back_req_ready ? {1'b0,cq_back_wr_addr_nxt[63:0]} + {52'd0,13'd19} : {1'b0,cq_back_wr_end_addr};
    assign cq_back_wr_real_end_addr = {1'b0,cq_back_wr_addr_nxt[63:0]} + {52'b0,cq_back_wr_size_nxt[12:0]} - 65'd1;
    assign cq_back_wr_4k_addr       = {1'b0,cq_back_wr_end_addr} + 65'd1;
    assign cq_back_wr_4k_flag_nxt   = cq_back_req_ready ? (cq_back_wr_addr_nxt[12] ^ cq_back_wr_end_addr_nxt[12]) : cq_back_wr_4k_flag;
    assign cq_back_wr_size_nxt      = cq_back_req_ready ? (
                                                    cq_back_wr_addr_nxt[12] ^ cq_back_wr_end_addr_nxt[12] ? 13'd4096 - {1'b0,cq_back_wr_addr_nxt[11:0]} :
                                                    cq_back_wr_4k_flag ? {1'b0,cq_back_wr_4k_addr[11:0]} :
                                                    13'd20) : cq_back_wr_size;
    assign cq_back_wr_int_id_nxt = cq_back_req_ready ? {~cq_back_wr_4k_flag_nxt,{19-QUEUE_NUM_LOG{1'b0}},cq_back_fifo_rdata[111],cq_back_fifo_rdata[128 +:QUEUE_NUM_LOG-1]} : cq_back_wr_int_id;
    assign cq_back_wr_user      = 8'd0;
    assign cq_back_data             = cq_back_wr_4k_flag ? {352'd0,cq_back_fifo_rdata} >> {cq_back_wr_size[4:0],3'b0} :
                                                           {352'd0,cq_back_fifo_rdata} << {cq_back_wr_addr_nxt[4:0],3'b0};
    assign cq_back_wr_data_nxt      = cq_back_req_ready ? cq_back_data[255:0] :
                                      cq_back_wr_req &&  cq_back_wr_ack ? cq_back_data[511:256] : cq_back_wr_data;
    assign cq_buffer_tail_nxt     = cq_back_bresp_wrvalid && cq_back_bresp_wr_ret_id[19] ? (cq_buffer_tail == cq_buffer_size ? 17'd0 : {1'b0,cq_buffer_tail} + 17'd1) : {1'b0,cq_buffer_tail};
    assign cq_buffer_tail_nxt_nxt = (cq_buffer_tail_nxt[15:0] == cq_buffer_size ? 18'd0 : {1'b0,cq_buffer_tail_nxt} + 18'd1);
    assign cq_buffer_full_nxt     = cq_buffer_head_wr ? 1'b0 : cq_back_bresp_wrvalid && cq_back_bresp_wr_ret_id[19] && cq_buffer_tail_nxt_nxt[15:0] == cq_buffer_head ? 1'b1 : cq_buffer_full;

    assign cq_back_fifo_pop        = cq_back_bresp_wrvalid && cq_back_bresp_wr_ret_id[19];

    assign resp_err_cq_back        = cq_back_bresp_wrvalid && cq_back_bresp_wrbresp != 2'b0;
    assign resp_err_cq_back_phy_cq = {{16-QUEUE_NUM_LOG{1'b0}},cq_back_bresp_wr_ret_id[QUEUE_NUM_LOG-1:0]};



    assign cur_sq_id              = sent_fifo_rdata[112+:16];
    assign cur_cq_id              = sent_fifo_rdata[128+:16];
    assign cur_cq_is_admin        = sent_fifo_rdata[111];
    assign cur_sq_is_admin        = sent_fifo_rdata[111];
    assign abort_cmd_complt       = sent_fifo_rdata[144];
    assign async_req_notif_complt = sent_fifo_rdata[145];
    assign delete_io_sq_complt    = sent_fifo_rdata[146];
    assign delete_io_cq_complt    = sent_fifo_rdata[147];
    assign cur_cmd_is_read        = sent_fifo_rdata[148];
    assign cur_cq_port_id         = sent_fifo_rdata[159];
    assign cur_ctrl_id            = sent_fifo_rdata[152+:7];
    assign special_id             = sent_fifo_rdata[112+:16];
    assign cur_cq_from_dma        = sent_fifo_rdata[160];
    assign cur_cq_from_ld         = sent_fifo_rdata[161];
    assign sent_fifo_pop = (state_handle == GET_DONE && ((~cur_cq_full && ~cq_entry_fifo_full) || (cur_cq_full && ~cq_back_fifo_full))) ||
                           (state_handle == GET_PRP && ~cur_cq_en) ||
                           (~sent_fifo_empty && (state_handle == GET_PROPERTY) && ~get_cq_property_start && (~sent_fifo_rdata_valid || ~cur_cq_en || ~cur_sq_en));
    assign cur_cq_en = ~cur_cq_is_admin ? phy_cq_en_vec[cur_cq_id[7:0]] : admin_cq_en_vec[cur_ctrl_id];
    assign cur_sq_en = ~cur_sq_is_admin ? phy_sq_en_vec[cur_sq_id[7:0]] : admin_cq_en_vec[cur_ctrl_id];

    always@(posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            state_handle            <= GET_PROPERTY;
            state_update            <= CQ_UPDATE_REQ;
            get_cq_property_start   <= 1'b0;
            property_update         <= 1'b0;
            nxt_cq_tail_ptr         <= 16'h0;
            nxt_nxt_cq_tail_ptr     <= 16'h0;
            nxt_cq_ptr_in_mps       <= 16'h0;
            prp_over                <= 1'b0;
            delete_phy_sq_true      <= 1'b0;
            cq_update_wr_req        <= 1'b0;
            intr_trigger            <= 1'b0;
            cq_back_wr_flag         <= 1'b0;
            cq_back_wr_other        <= 1'b0;
            cq_back_wr_req          <= 1'b0;
            cq_back_wr_4k_flag      <= 1'b0;
            cq_buffer_tail          <= 16'd0;
            cq_buffer_full          <= 1'b0;
            dmacq_release_valid     <= 1'b0;
            ldcq_release_valid      <= 1'b0;
            rls_read_cq             <= 1'b0;
        end else begin
            state_handle            <= state_handle_nxt;
            state_update            <= state_update_nxt;
            get_cq_property_start   <= get_cq_property_start_nxt;
            property_update         <= property_update_nxt;
            nxt_cq_tail_ptr         <= nxt_cq_tail_ptr_nxt[15:0];
            nxt_nxt_cq_tail_ptr     <= nxt_nxt_cq_tail_ptr_nxt[15:0];
            nxt_cq_ptr_in_mps       <= nxt_cq_ptr_in_mps_nxt[15:0];
            prp_over                <= prp_over_nxt;
            delete_phy_sq_true      <= delete_phy_sq_true_nxt;
            cq_update_wr_req        <= cq_update_wr_req_nxt;
            intr_trigger            <= intr_trigger_nxt;
            cq_back_wr_flag         <= cq_back_wr_flag_nxt;
            cq_back_wr_other        <= cq_back_wr_other_nxt;
            cq_back_wr_req          <= cq_back_wr_req_nxt;
            cq_back_wr_4k_flag      <= cq_back_wr_4k_flag_nxt;
            cq_buffer_tail          <= cq_buffer_tail_nxt[15:0];
            cq_buffer_full          <= cq_buffer_full_nxt;
            dmacq_release_valid     <= dmacq_release_valid_nxt;
            ldcq_release_valid      <= ldcq_release_valid_nxt;
            rls_read_cq             <= rls_read_cq_nxt;
        end
    end
    always@(posedge clk)begin
        property_update_amdin   <= property_update_amdin_nxt;
        property_update_ctrl    <= property_update_ctrl_nxt;
        property_update_qid     <= property_update_qid_nxt;
        prp_over_phy_cq_id      <= prp_over_phy_cq_id_nxt;
        delete_phy_sq_id        <= delete_phy_sq_id_nxt;
        intr_inf                <= intr_inf_nxt;
        cq_update_wr_addr       <= cq_update_wr_addr_nxt;
        cq_update_wr_size       <= cq_update_wr_size_nxt;
        cq_update_wr_int_id      <= cq_update_wr_int_id_nxt;
        cq_update_wr_user       <= cq_update_wr_user_nxt;
        cq_update_wr_data       <= cq_update_wr_data_nxt;
        cq_back_wr_addr         <= cq_back_wr_addr_nxt[63:0];
        cq_back_wr_end_addr     <= cq_back_wr_end_addr_nxt[63:0];
        cq_back_wr_size         <= cq_back_wr_size_nxt[12:0];
        cq_back_wr_int_id        <= cq_back_wr_int_id_nxt;
        cq_back_wr_data         <= cq_back_wr_data_nxt;
        release_inf             <= release_inf_nxt;
    end

    assign sent_fifo_wdata_comb = {sent_fifo_wdata_source,sent_fifo_wdata};
    nvmc_cq_fifo #(
        .depth     (2  ),
        .log_depth (1  ),
        .width     (162)
    )sent_fifo(
        .clk             (clk                    ),
        .rst_n           (rst_n                  ),
        .ctrl_rst_n_vec  (ctrl_rst_n_vec         ),
        .push            (sent_fifo_push         ),
        .push_ctrl_id    (sent_fifo_wdata[152+:7]),
        .push_data       (sent_fifo_wdata_comb   ),
        .push_data_valid (sent_fifo_wdata_valid  ),
        .pop             (sent_fifo_pop          ),
        .pop_data_valid  (sent_fifo_rdata_valid  ),
        .pop_data        (sent_fifo_rdata        ),
        .full            (sent_fifo_full         ),
        .empty           (sent_fifo_empty        )
    );
    nvmc_cq_fifo #(
        .depth     (2  ),
        .log_depth (1  ),
        .width     (234)
    )cq_entry_fifo(
        .clk             (clk                        ),
        .rst_n           (rst_n                      ),
        .ctrl_rst_n_vec  (ctrl_rst_n_vec             ),
        .push            (cq_entry_fifo_push         ),
        .push_ctrl_id    (cq_entry_fifo_wdata[192+:7]),
        .push_data       (cq_entry_fifo_wdata        ),
        .push_data_valid (1'b1                       ),
        .pop             (cq_entry_fifo_pop          ),
        .pop_data_valid  (cq_entry_fifo_rdata_valid  ),
        .pop_data        (cq_entry_fifo_rdata        ),
        .full            (cq_entry_fifo_full         ),
        .empty           (cq_entry_fifo_empty        )
    );
   nvmc_cq_fifo #(
        .depth     (4  ),
        .log_depth (2  ),
        .width     (160)
    )back_fifo(
        .clk             (clk                       ),
        .rst_n           (rst_n                     ),
        .ctrl_rst_n_vec  (ctrl_rst_n_vec            ),
        .push            (cq_back_fifo_push         ),
        .push_ctrl_id    (cq_back_fifo_wdata[152+:7]),
        .push_data       (cq_back_fifo_wdata        ),
        .push_data_valid (1'b1                      ),
        .pop             (cq_back_fifo_pop          ),
        .pop_data_valid  (cq_back_fifo_rdata_valid  ),
        .pop_data        (cq_back_fifo_rdata        ),
        .full            (cq_back_fifo_full         ),
        .empty           (cq_back_fifo_empty        )
    );
    nvmc_cq_fifo #(
        .depth     (16             ),
        .log_depth (4              ),
        .width     (QUEUE_NUM_LOG+1)
    )wait_port0_resp_fifo(
        .clk             (clk                             ),
        .rst_n           (rst_n                           ),
        .ctrl_rst_n_vec  (ctrl_rst_n_vec                  ),
        .push            (wait_port0_resp_fifo_push       ),
        .push_ctrl_id    (wait_resp_fifo_wctrl            ),
        .push_data       (wait_resp_fifo_wdata            ),
        .push_data_valid (1'b1                            ),
        .pop             (wait_port0_resp_fifo_pop        ),
        .pop_data_valid  (wait_port0_resp_fifo_rdata_valid),
        .pop_data        (wait_port0_resp_fifo_rdata      ),
        .full            (wait_port0_resp_fifo_full       ),
        .empty           (wait_port0_resp_fifo_empty      )
    );
    nvmc_cq_fifo #(
        .depth     (16             ),
        .log_depth (4              ),
        .width     (QUEUE_NUM_LOG+1)
    )wait_port1_resp_fifo(
        .clk             (clk                             ),
        .rst_n           (rst_n                           ),
        .ctrl_rst_n_vec  (ctrl_rst_n_vec                  ),
        .push            (wait_port1_resp_fifo_push       ),
        .push_ctrl_id    (wait_resp_fifo_wctrl            ),
        .push_data       (wait_resp_fifo_wdata            ),
        .push_data_valid (1'b1                            ),
        .pop             (wait_port1_resp_fifo_pop        ),
        .pop_data_valid  (wait_port1_resp_fifo_rdata_valid),
        .pop_data        (wait_port1_resp_fifo_rdata      ),
        .full            (wait_port1_resp_fifo_full       ),
        .empty           (wait_port1_resp_fifo_empty      )
    );
    nvmc_cq_fifo #(
        .depth     (16             ),
        .log_depth (4              ),
        .width     (QUEUE_NUM_LOG+1)
    )wait_cmb_resp_fifo(
        .clk             (clk                           ),
        .rst_n           (rst_n                         ),
        .ctrl_rst_n_vec  (ctrl_rst_n_vec                ),
        .push            (wait_cmb_resp_fifo_push       ),
        .push_ctrl_id    (wait_resp_fifo_wctrl          ),
        .push_data       (wait_resp_fifo_wdata          ),
        .push_data_valid (1'b1                          ),
        .pop             (wait_cmb_resp_fifo_pop        ),
        .pop_data_valid  (wait_cmb_resp_fifo_rdata_valid),
        .pop_data        (wait_cmb_resp_fifo_rdata      ),
        .full            (wait_cmb_resp_fifo_full       ),
        .empty           (wait_cmb_resp_fifo_empty      )
    );

 endmodule
