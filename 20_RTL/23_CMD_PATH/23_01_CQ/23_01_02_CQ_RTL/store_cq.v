module store_cq #(
    parameter QUEUE_NUM     = 256,
    parameter QUEUE_NUM_LOG = 9
)(
    input                          clk,
    input                          rst_n,
    input      [127:0]             ctrl_rst_n_vec,
    input                          delete_phy_sq_true,
    input      [QUEUE_NUM_LOG-2:0] delete_phy_sq_id,
    input      [QUEUE_NUM-1:0]     phy_sq_disable_vec,
    input                          push,
    input      [159:0]             push_data,
    input                          pop,
    output     [159:0]             pop_data,
    output reg                     pop_data_valid,
    output reg                     full,
    output reg                     empty,

    input                          slp_i,
    input                          sd_i,
    input                          dslplv_i,
    input                          dft_scan_en_i,
    input                          dft_mbist_mode_i,
    input                          dft_scan_mode_i,
    input      [2:0]               uhd2prf_rtsel_i,
    input      [2:0]               uhd2prf_wtsel_i,
    input      [1:0]               uhd2prf_mtsel_i
);

    wire                     full_nxt;
    wire                     empty_nxt;
    wire                     pop_data_valid_nxt;

    reg  [4:0]               wr_ptr;
    reg  [4:0]               rd_ptr;
    reg  [5:0]               fifo_cnt;
    wire [5:0]               wr_ptr_nxt;
    wire [5:0]               rd_ptr_nxt;
    wire [6:0]               fifo_cnt_nxt;

    wire                     wr_en;
    wire                     wr_en_n;
    wire [4:0]               wr_addr;
    wire [159:0]             wr_data;
    wire                     rd_en;
    wire                     rd_en_n;
    wire [4:0]               rd_addr;
    wire [159:0]             rd_data;


    reg  [32*QUEUE_NUM_LOG-1:0] seg_cq_id_vec;
    reg  [32*QUEUE_NUM_LOG-1:0] seg_sq_id_vec;
    reg  [32*7-1:0]             seg_ctrl_id_vec;
    reg  [31:0]                 seg_valid_vec;
    wire [32*QUEUE_NUM_LOG-1:0] seg_cq_id_nxt_vec;
    wire [32*QUEUE_NUM_LOG-1:0] seg_sq_id_nxt_vec;
    wire [32*7-1:0]             seg_ctrl_id_nxt_vec;
    wire [31:0]                 seg_valid_nxt_vec;

    wire [QUEUE_NUM_LOG-1:0] seg_cq_id_data;

    wire                     push_data_valid;


    assign seg_cq_id_data = {push_data[111], push_data[128+:QUEUE_NUM_LOG-1]};

    assign push_data_valid   = (~phy_sq_disable_vec[push_data[112+:QUEUE_NUM_LOG-1]] || push_data[111]) &&
                              !(delete_phy_sq_true && delete_phy_sq_id == push_data[112+:QUEUE_NUM_LOG-1] && ~push_data[111]);

    assign full_nxt   = ((fifo_cnt == 6'd31) && push && ~pop) || ((fifo_cnt == 6'd32) && ~pop);
    assign empty_nxt  = ((fifo_cnt == 6'd0) && ~push) || ((fifo_cnt == 6'd1) && ~push && pop);
    assign wr_ptr_nxt = (push && ~full) ? {1'b0,wr_ptr} + 6'd1 : {1'b0,wr_ptr};
    assign rd_ptr_nxt = (pop && ~empty) ? {1'b0,rd_ptr} + 6'd1 : {1'b0,rd_ptr};
    assign fifo_cnt_nxt      = (push && ~full && pop && ~empty) ? {1'b0,fifo_cnt} :
                               (push && ~full) ? {1'b0,fifo_cnt} + 7'd1 :
                               (pop && ~empty) ? {1'b0,fifo_cnt} - 7'd1 : {1'b0,fifo_cnt};

    assign wr_addr            = wr_ptr;
    assign wr_data            = push_data;
    assign wr_en              = push && ~full;
    assign wr_en_n            = ~wr_en;
    assign rd_addr            = rd_ptr;
    assign rd_en              = pop;
    assign rd_en_n            = ~rd_en;
    assign pop_data           = rd_data;
    assign pop_data_valid_nxt = pop ? seg_valid_vec[rd_ptr] : pop_data_valid;

    genvar gs;
    generate
        for (gs = 0; gs < 32; gs = gs + 1) begin : g_seg_attr
            wire [4:0] seg_ptr;
            assign seg_ptr = gs;

            assign seg_cq_id_nxt_vec[gs*QUEUE_NUM_LOG +: QUEUE_NUM_LOG] =
                       (push & ~full & (wr_ptr == seg_ptr)) ? seg_cq_id_data
                                                            : seg_cq_id_vec[gs*QUEUE_NUM_LOG +: QUEUE_NUM_LOG];

            assign seg_sq_id_nxt_vec[gs*QUEUE_NUM_LOG +: QUEUE_NUM_LOG] =
                       (push & ~full & (wr_ptr == seg_ptr))
                           ? {push_data[111], push_data[112 +: QUEUE_NUM_LOG-1]}
                           : seg_sq_id_vec[gs*QUEUE_NUM_LOG +: QUEUE_NUM_LOG];

            assign seg_ctrl_id_nxt_vec[gs*7 +: 7] =
                       (push & ~full & (wr_ptr == seg_ptr)) ? push_data[152 +: 7]
                                                            : seg_ctrl_id_vec[gs*7 +: 7];

            assign seg_valid_nxt_vec[gs] =
                       (((~ctrl_rst_n_vec[seg_ctrl_id_vec[gs*7 +: 7]] ||
                          (delete_phy_sq_true &&
                           (delete_phy_sq_id == seg_sq_id_vec[gs*QUEUE_NUM_LOG +: QUEUE_NUM_LOG-1]) &&
                           ~seg_sq_id_vec[gs*QUEUE_NUM_LOG + QUEUE_NUM_LOG-1])) &&
                         seg_valid_vec[gs]) ||
                        (pop & (rd_ptr == seg_ptr))) ? 1'b0 :
                       (push & ~full & (wr_ptr == seg_ptr)) ? push_data_valid : seg_valid_vec[gs];
        end
    endgenerate

    always@(posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            seg_cq_id_vec   <= {32*QUEUE_NUM_LOG{1'b0}};
            seg_sq_id_vec   <= {32*QUEUE_NUM_LOG{1'b0}};
            seg_ctrl_id_vec <= {32*7{1'b0}};
            seg_valid_vec   <= 32'd0;
        end
        else begin
            seg_cq_id_vec   <= seg_cq_id_nxt_vec;
            seg_sq_id_vec   <= seg_sq_id_nxt_vec;
            seg_ctrl_id_vec <= seg_ctrl_id_nxt_vec;
            seg_valid_vec   <= seg_valid_nxt_vec;
        end
    end
    always@(posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            full                <= 1'b0;
            empty               <= 1'b1;
            wr_ptr              <= 5'd0;
            rd_ptr              <= 5'd0;
            fifo_cnt            <= 6'd0;
            pop_data_valid      <= 1'b0;
        end else begin
            full                <= full_nxt;
            empty               <= empty_nxt;
            wr_ptr              <= wr_ptr_nxt[4:0];
            rd_ptr              <= rd_ptr_nxt[4:0];
            fifo_cnt            <= fifo_cnt_nxt[5:0];
            pop_data_valid      <= pop_data_valid_nxt;
        end
    end

    nvmc_1tpram_b_32x160_wrapper sram_inst(
        .bw_n_i           (160'd0          ),
        .clk_i            (clk             ),

        .ab_i             (rd_addr         ),
        .ren_i            (rd_en_n         ),
        .q_o              (rd_data         ),

        .aa_i             (wr_addr         ),
        .wen_i            (wr_en_n         ),
        .d_i              (wr_data         ),
        .slp_i            (slp_i           ),
        .sd_i             (sd_i            ),
        .dslplv_i         (dslplv_i        ),
        .dft_scan_en_i    (dft_scan_en_i   ),
        .dft_mbist_mode_i (dft_mbist_mode_i),
        .dft_scan_mode_i  (dft_scan_mode_i ),
        .uhd2prf_rtsel_i  (uhd2prf_rtsel_i ),
        .uhd2prf_wtsel_i  (uhd2prf_wtsel_i ),
        .uhd2prf_mtsel_i  (uhd2prf_mtsel_i )
);

endmodule
