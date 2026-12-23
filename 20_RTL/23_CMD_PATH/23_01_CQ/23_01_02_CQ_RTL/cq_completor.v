module cq_completor #(
    parameter QUEUE_NUM     = 256,
    parameter QUEUE_NUM_LOG = 9
)(
    input                      clk,
    input                      rst_n,

    input                      fwcq_empty,
    output                     fwcq_pop,
    input  [159:0]             fwcq_pop_data,
    input                      fwcq_pop_data_valid,
    input                      dmacq_empty,
    output                     dmacq_pop,
    input  [159:0]             dmacq_pop_data,
    input                      dmacq_pop_data_valid,
    input                      ldcq_empty,
    output                     ldcq_pop,
    input  [159:0]             ldcq_pop_data,
    input                      ldcq_pop_data_valid,

    input                      delete_phy_sq_true,
    input  [QUEUE_NUM_LOG-2:0] delete_phy_sq_id,

    input                      sent_fifo_full,
    output                     sent_fifo_push,
    output [6:0]               sent_fifo_push_ctrl_id,
    output [159:0]             sent_fifo_push_data,
    output                     sent_fifo_push_data_valid,
    output [1:0]               sent_fifo_push_data_source
);






    localparam [1:0] STEP_IDLE = 2'd0;
    localparam [1:0] STEP_POP  = 2'd1;
    localparam [1:0] STEP_FWD  = 2'd2;

    reg  [1:0] step;
    reg  [1:0] sel_q;

    reg                       delete_phy_sq_true_d;
    reg  [QUEUE_NUM_LOG-2:0]  delete_phy_sq_id_d;


    wire fwcq_seg_exist_req  = !fwcq_empty;
    wire dmacq_seg_exist_req = !dmacq_empty;
    wire ldcq_seg_exist_req  = !ldcq_empty;
    wire any_req             = fwcq_seg_exist_req | dmacq_seg_exist_req | ldcq_seg_exist_req;
    wire [2:0] req_vec       = {ldcq_seg_exist_req, dmacq_seg_exist_req, fwcq_seg_exist_req};

    assign sent_fifo_push = (step == STEP_FWD);
    wire start = !sent_fifo_push && !sent_fifo_full && any_req;



    wire [5:0] req_dbl   = {req_vec, req_vec};
    wire [2:0] rot_base  = (sel_q == 2'd2) ? 3'd3 : {1'b0, sel_q} + 3'd1;
    wire [2:0] rot_vec   = req_dbl[rot_base +: 3];
    wire       win_0     = rot_vec[0];
    wire       win_1     = ~rot_vec[0] &  rot_vec[1];
    wire       win_2     = ~rot_vec[0] & ~rot_vec[1] & rot_vec[2];

    wire [1:0] sel_inc1 = (sel_q == 2'd2) ? 2'd0 : sel_q + 2'd1;
    wire [1:0] sel_inc2 = (sel_q == 2'd0) ? 2'd2 : sel_q - 2'd1;
    wire [1:0] sel_win  = win_0 ? sel_inc1 : (win_1 ? sel_inc2 : sel_q);


    wire [159:0] pop_data_arr [0:2];
    wire         pop_vld_arr  [0:2];
    assign pop_data_arr[0] = fwcq_pop_data;
    assign pop_data_arr[1] = dmacq_pop_data;
    assign pop_data_arr[2] = ldcq_pop_data;
    assign pop_vld_arr[0]  = fwcq_pop_data_valid;
    assign pop_vld_arr[1]  = dmacq_pop_data_valid;
    assign pop_vld_arr[2]  = ldcq_pop_data_valid;

    assign fwcq_pop  = (step == STEP_POP) && (sel_q == 2'd0);
    assign dmacq_pop = (step == STEP_POP) && (sel_q == 2'd1);
    assign ldcq_pop  = (step == STEP_POP) && (sel_q == 2'd2);

    assign sent_fifo_push_data        = pop_data_arr[sel_q];
    assign sent_fifo_push_ctrl_id     = pop_data_arr[sel_q][152 +: 7];
    assign sent_fifo_push_data_source = sel_q;





    wire [QUEUE_NUM_LOG-2:0] pkt_sq_id  = sent_fifo_push_data[112 +: QUEUE_NUM_LOG-1];
    wire                     pkt_is_cmd = ~sent_fifo_push_data[111];
    wire del_hit_d = delete_phy_sq_true_d && (delete_phy_sq_id_d == pkt_sq_id);
    wire del_hit   = delete_phy_sq_true   && (delete_phy_sq_id   == pkt_sq_id);
    wire phy_sq_nodeleted = !((del_hit_d && pkt_is_cmd) || (del_hit && pkt_is_cmd));

    assign sent_fifo_push_data_valid = pop_vld_arr[sel_q] && phy_sq_nodeleted;



    wire delete_phy_sq_true_d_nxt = delete_phy_sq_true;
    wire [QUEUE_NUM_LOG-2:0] delete_phy_sq_id_d_nxt =
        delete_phy_sq_true ? delete_phy_sq_id : delete_phy_sq_id_d;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            step                 <= STEP_IDLE;
            sel_q                <= 2'd2;
            delete_phy_sq_true_d <= 1'b0;
        end else begin
            delete_phy_sq_true_d <= delete_phy_sq_true_d_nxt;
            if (step == STEP_IDLE) begin
                if (start) begin
                    step  <= STEP_POP;
                    sel_q <= sel_win;
                end
            end else if (step == STEP_POP) begin
                step <= STEP_FWD;
            end else begin
                step <= STEP_IDLE;
            end
        end
    end

    always @(posedge clk) begin
        delete_phy_sq_id_d <= delete_phy_sq_id_d_nxt;
    end

endmodule
