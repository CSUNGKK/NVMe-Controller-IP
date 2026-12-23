module cq_rb #(
    parameter QUEUE_NUM     = 256,
    parameter QUEUE_NUM_LOG = 9
)(
    input                          clk,
    input                          rst_n,

    input                          phy_cq_dist,
    input      [6:0]               phy_cq_dist_ctrl,
    input      [QUEUE_NUM_LOG-1:0] phy_cq_dist_num,
    output                         phy_cq_dist_done,
    input                          phy_cq_dist_clear,
    input      [6:0]               phy_cq_dist_clear_ctrl,

    output reg [QUEUE_NUM-1:0]     seg_en_vec,
    output reg [6:0]               seg_ctrl_vec[QUEUE_NUM-1:0],
    output reg [QUEUE_NUM_LOG-1:0] seg_vector_vec[QUEUE_NUM-1:0],

    output reg                     seg256_0_en,
    output reg [6:0]               seg256_0_for_ctrl,
    output reg                     seg128_0_en,
    output reg [6:0]               seg128_0_for_ctrl,
    output reg                     seg128_1_en,
    output reg [6:0]               seg128_1_for_ctrl,
    output reg                     seg64_0_en,
    output reg [6:0]               seg64_0_for_ctrl
);

    localparam [1:0] ST_IDLE = 2'd0;
    localparam [1:0] ST_SCAN = 2'd1;
    localparam [1:0] ST_LAST = 2'd2;

    reg  [1:0]               state_q;
    reg  [1:0]               state_d;
    reg                      dist_q;

    reg  [QUEUE_NUM_LOG-2:0] scan_ptr;
    reg  [QUEUE_NUM_LOG:0]   alloc_cnt;




    reg                      commit_vld;
    reg  [QUEUE_NUM_LOG-2:0] commit_idx;
    reg  [QUEUE_NUM_LOG-1:0] commit_vec;

    wire [QUEUE_NUM_LOG-2:0] scan_idx    = scan_ptr;
    wire                     scan_hit    = (state_q == ST_SCAN) && !seg_en_vec[scan_idx];
    wire [QUEUE_NUM_LOG:0]   cnt_probe   = scan_hit ? (alloc_cnt + 1'b1) : alloc_cnt;
    wire                     cnt_reached = (cnt_probe[QUEUE_NUM_LOG-1:0] == phy_cq_dist_num);





    always @(*) begin
        state_d = state_q;
        case (state_q)
            ST_IDLE : if (phy_cq_dist && !dist_q) state_d = ST_SCAN;
            ST_SCAN : if (cnt_reached)            state_d = ST_LAST;
            ST_LAST :                             state_d = ST_IDLE;
            default :                             state_d = ST_IDLE;
        endcase
    end

    assign phy_cq_dist_done = (state_q == ST_LAST);






    wire win_64  = (phy_cq_dist_num == 9'd64);
    wire win_128 = (phy_cq_dist_num >  9'd64) && (phy_cq_dist_num <= 9'd128);
    wire win_256 = (phy_cq_dist_num > 9'd128);
    wire arm     = dist_q;

    wire s64_set   = arm && !seg64_0_en   && win_64;
    wire s128a_set = arm && !seg128_0_en  && ((win_64 && seg64_0_en) || win_128);
    wire s128b_set = arm && !seg128_1_en  && ((win_64 && seg64_0_en && seg128_0_en) ||
                                              (win_128 && seg128_0_en));
    wire s256_set  = arm && !seg256_0_en  && ((win_64  && seg64_0_en && seg128_0_en && seg128_1_en) ||
                                              (win_128 && seg128_0_en && seg128_1_en) ||
                                              win_256);


    wire s64_clr   = phy_cq_dist_clear && seg64_0_en  && (phy_cq_dist_clear_ctrl == seg64_0_for_ctrl);
    wire s128a_clr = phy_cq_dist_clear && seg128_0_en && (phy_cq_dist_clear_ctrl == seg128_0_for_ctrl);
    wire s128b_clr = phy_cq_dist_clear && seg128_1_en && (phy_cq_dist_clear_ctrl == seg128_1_for_ctrl);
    wire s256_clr  = phy_cq_dist_clear && seg256_0_en && (phy_cq_dist_clear_ctrl == seg256_0_for_ctrl);

    integer k;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_q     <= ST_IDLE;
            dist_q      <= 1'b0;
            scan_ptr    <= {(QUEUE_NUM_LOG-1){1'b0}};
            alloc_cnt   <= {(QUEUE_NUM_LOG+1){1'b0}};
            commit_vld  <= 1'b0;
            commit_idx  <= {(QUEUE_NUM_LOG-1){1'b0}};
            commit_vec  <= {QUEUE_NUM_LOG{1'b0}};
            seg64_0_en  <= 1'b0;
            seg64_0_for_ctrl <= 7'd0;
            seg128_0_en <= 1'b0;
            seg128_0_for_ctrl <= 7'd0;
            seg128_1_en <= 1'b0;
            seg128_1_for_ctrl <= 7'd0;
            seg256_0_en <= 1'b0;
            seg256_0_for_ctrl <= 7'd0;
            for (k = 0; k < QUEUE_NUM; k = k + 1) begin
                seg_en_vec[k]     <= 1'b0;
                seg_ctrl_vec[k]   <= 7'd0;
                seg_vector_vec[k] <= {QUEUE_NUM_LOG{1'b0}};
            end
        end else begin
            state_q    <= state_d;
            dist_q     <= phy_cq_dist;
            commit_vld <= scan_hit;
            commit_idx <= scan_ptr;
            commit_vec <= cnt_probe[QUEUE_NUM_LOG-1:0];

            if (state_q == ST_IDLE) begin
                scan_ptr  <= {(QUEUE_NUM_LOG-1){1'b0}};
                alloc_cnt <= {(QUEUE_NUM_LOG+1){1'b0}};
            end else if (state_q == ST_SCAN) begin
                scan_ptr  <= scan_ptr + 1'b1;
                alloc_cnt <= cnt_probe;
            end

            for (k = 0; k < QUEUE_NUM; k = k + 1) begin
                if (commit_vld && (commit_idx == k[QUEUE_NUM_LOG-2:0])) begin


                    seg_ctrl_vec[k]   <= phy_cq_dist_ctrl;
                    seg_vector_vec[k] <= commit_vec;
                    if (seg_en_vec[k] && phy_cq_dist_clear &&
                        (phy_cq_dist_clear_ctrl == seg_ctrl_vec[k])) begin
                        seg_en_vec[k] <= 1'b0;
                    end else begin
                        seg_en_vec[k] <= 1'b1;
                    end
                end else if (seg_en_vec[k] && phy_cq_dist_clear &&
                             (phy_cq_dist_clear_ctrl == seg_ctrl_vec[k])) begin
                    seg_en_vec[k] <= 1'b0;
                end
            end

            if (s64_clr) begin
                seg64_0_en <= 1'b0;
            end else if (s64_set) begin
                seg64_0_en <= 1'b1;
            end
            if (s64_set && !s64_clr) seg64_0_for_ctrl <= phy_cq_dist_ctrl;

            if (s128a_clr) begin
                seg128_0_en <= 1'b0;
            end else if (s128a_set) begin
                seg128_0_en <= 1'b1;
            end
            if (s128a_set && !s128a_clr) seg128_0_for_ctrl <= phy_cq_dist_ctrl;

            if (s128b_clr) begin
                seg128_1_en <= 1'b0;
            end else if (s128b_set) begin
                seg128_1_en <= 1'b1;
            end
            if (s128b_set && !s128b_clr) seg128_1_for_ctrl <= phy_cq_dist_ctrl;

            if (s256_clr) begin
                seg256_0_en <= 1'b0;
            end else if (s256_set) begin
                seg256_0_en <= 1'b1;
            end
            if (s256_set && !s256_clr) seg256_0_for_ctrl <= phy_cq_dist_ctrl;
        end
    end

endmodule
