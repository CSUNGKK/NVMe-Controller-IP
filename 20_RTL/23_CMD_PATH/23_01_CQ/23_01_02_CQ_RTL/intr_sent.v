module intr_sent #(
    parameter QUEUE_NUM     = 256,
    parameter QUEUE_NUM_LOG = 9
)(
    input                          clk,
    input                          rst_n,
    input      [127:0]             ctrl_rst_n_vec,
    input      [127:0]             ctrl_port_id_vec,
    input      [127:0]             ctrl_msi_en_vec,
    input      [127:0]             ctrl_msix_en_vec,
    input      [63:0]              ctrl_msi_addr_vec[127:0],
    input      [31:0]              ctrl_msi_data_vec[127:0],
    input      [2:0]               ctrl_multi_msi_num_vec[127:0],

    input                          intr_fifo_push,
    input      [QUEUE_NUM_LOG+6:0] intr_fifo_wdata,
    output                         intr_fifo_full,

    input                          iip_msix_table_read,


    output                         msix_table_read,
    output     [6:0]               msix_table_ctrl,
    output     [QUEUE_NUM_LOG-1:0] msix_table_vector,
    input      [63:0]              msix_intr_addr,
    input      [31:0]              msix_intr_data,
    input                          msix_table_read_ack,

    output reg                     intr_update_wr_req,
    output reg [63:0]              intr_update_wr_addr,
    output     [12:0]              intr_update_wr_size,
    output     [19:0]              intr_update_wr_int_id,
    output     [9:0]               intr_update_wr_user,
    output reg [511:0]             intr_update_wr_data,
    input                          intr_update_wr_ack,
    input      [9:0]               bresp_wrbuser,
    input      [19:0]              bresp_wr_ret_id,
    input      [1:0]               bresp_wrbresp,
    input                          bresp_wrvalid,

    output                         resp_err,
    output     [16-1:0]            resp_err_vector

);


    localparam [2:0] PH_IDLE = 3'd0;
    localparam [2:0] PH_TABL = 3'd1;
    localparam [2:0] PH_RDON = 3'd2;
    localparam [2:0] PH_SEND = 3'd3;

    reg  [2:0]               ph, ph_nxt;

    reg                      msix_sel, msix_sel_nxt;
    reg  [31:0]              msi_pay_q, msi_pay_nxt;
    reg  [2:0]               msi_vnum_q, msi_vnum_nxt;
    reg  [31:0]              msix_pay_q, msix_pay_nxt;

    wire                     fifo_hit;
    wire                     wr_shake;
    wire [31:0]              vnum_msk;
    wire [QUEUE_NUM_LOG-1:0] vec_bits;
    wire [31:0]              msi_body;
    wire [31:0]              pay_sel;
    wire [511:0]             pay_word;

    reg                      intr_update_wr_req_nxt;
    reg  [63:0]              intr_update_wr_addr_nxt;
    reg  [511:0]             intr_update_wr_data_nxt;

    wire [QUEUE_NUM_LOG+6:0] intr_fifo_pop_data;
    wire                     intr_fifo_pop;
    wire                     intr_fifo_pop_data_valid;
    wire                     intr_fifo_empty;
    wire [QUEUE_NUM_LOG-1:0] intr_vector;
    wire [6:0]               intr_ctrl_id;

    wire [63:0]              msi_addr_sel;
    wire [31:0]              msi_data_sel;
    wire [2:0]               msi_vnum_sel;
    wire                     msix_en_sel;

    assign intr_vector   = intr_fifo_pop_data[QUEUE_NUM_LOG-1:0];
    assign intr_ctrl_id  = intr_fifo_pop_data[QUEUE_NUM_LOG+:7];
    assign msi_addr_sel  = ctrl_msi_addr_vec[intr_ctrl_id];
    assign msi_data_sel  = ctrl_msi_data_vec[intr_ctrl_id];
    assign msi_vnum_sel  = ctrl_multi_msi_num_vec[intr_ctrl_id];
    assign msix_en_sel   = ctrl_msix_en_vec[intr_ctrl_id];

    assign fifo_hit = (~intr_fifo_empty) & intr_fifo_pop_data_valid;
    assign wr_shake = intr_update_wr_req & intr_update_wr_ack;


    always @(*) begin
        ph_nxt = ph;
        case (ph)
            PH_IDLE : if (fifo_hit) ph_nxt = msix_en_sel? PH_TABL : PH_SEND;
            PH_TABL : if (~iip_msix_table_read) ph_nxt = PH_RDON;
            PH_RDON : if (msix_table_read_ack) ph_nxt = PH_SEND;
            PH_SEND : if (wr_shake) ph_nxt = PH_IDLE;
            default : ph_nxt = PH_IDLE;
        endcase
    end


    assign vnum_msk = (32'd1 << msi_vnum_q) - 32'd1;
    assign vec_bits = intr_vector &vnum_msk[QUEUE_NUM_LOG-1:0];
    assign msi_body = (msi_vnum_q > 3'd5)? 32'd0
                    : (msi_pay_q &~vnum_msk) | {{(32-QUEUE_NUM_LOG){1'b0}},vec_bits};
    assign pay_sel  = (ph == PH_SEND)? (msix_sel? msix_pay_q : msi_body) : 32'd0;
    assign pay_word = {{(512-32){1'b0}}, pay_sel} << {intr_update_wr_addr[5:2], 5'b00000};


    always @(*) begin
        msix_sel_nxt  = msix_sel;
        msi_pay_nxt   = msi_pay_q;
        msi_vnum_nxt  = msi_vnum_q;
        msix_pay_nxt  = msix_pay_q;
        if (ph_nxt == PH_TABL)
            msix_sel_nxt = 1'b1;
        else if (ph_nxt == PH_IDLE)
            msix_sel_nxt = 1'b0;
        if ((ph == PH_IDLE) & (ph_nxt == PH_SEND)) begin
            msi_pay_nxt  = msi_data_sel;
            msi_vnum_nxt = msi_vnum_sel;
        end
        if ((ph == PH_RDON) & msix_table_read_ack)
            msix_pay_nxt = msix_intr_data;
    end

    always @(*) begin
        intr_update_wr_req_nxt  = wr_shake? 1'b0 : (ph_nxt == PH_SEND)? 1'b1 : intr_update_wr_req;
        intr_update_wr_addr_nxt = ((ph != PH_SEND) & (ph_nxt == PH_SEND))
                                ? (msix_sel? msix_intr_addr : msi_addr_sel) : intr_update_wr_addr;
        intr_update_wr_data_nxt = (ph == PH_SEND)? pay_word : intr_update_wr_data;
    end

    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            ph                  <= PH_IDLE;
            msix_sel            <= 1'b0;
            msi_pay_q           <= 32'd0;
            msi_vnum_q          <= 3'd0;
            msix_pay_q          <= 32'd0;
            intr_update_wr_req  <= 1'b0;
            intr_update_wr_addr <= 64'd0;
            intr_update_wr_data <= 512'd0;
        end else begin
            ph                  <= ph_nxt;
            msix_sel            <= msix_sel_nxt;
            msi_pay_q           <= msi_pay_nxt;
            msi_vnum_q          <= msi_vnum_nxt;
            msix_pay_q          <= msix_pay_nxt;
            intr_update_wr_req  <= intr_update_wr_req_nxt;
            intr_update_wr_addr <= intr_update_wr_addr_nxt;
            intr_update_wr_data <= intr_update_wr_data_nxt;
        end
    end

    assign intr_fifo_pop = (~intr_fifo_empty) & (wr_shake | ((ph == PH_IDLE) & ~intr_fifo_pop_data_valid));

    assign msix_table_read   = (ph == PH_TABL) & (~iip_msix_table_read);
    assign msix_table_ctrl   = intr_ctrl_id;
    assign msix_table_vector = intr_vector;

    assign intr_update_wr_size   = 13'd4;
    assign intr_update_wr_user   = {ctrl_port_id_vec[intr_ctrl_id],2'b0,intr_ctrl_id};
    assign intr_update_wr_int_id = {msix_sel,{20-QUEUE_NUM_LOG-1{1'b0}},intr_vector};

    assign resp_err        = bresp_wrvalid && bresp_wrbresp != 2'b00;
    assign resp_err_vector = {{16-QUEUE_NUM_LOG{1'b0}},bresp_wr_ret_id[QUEUE_NUM_LOG-1:0]};

    nvmc_cq_fifo #(
        .depth     (16             ),
        .log_depth (4              ),
        .width     (QUEUE_NUM_LOG+7)
        ) intr_fifo_inst (
        .clk             (clk                              ),
        .rst_n           (rst_n                            ),
        .ctrl_rst_n_vec  (ctrl_rst_n_vec                   ),
        .push            (intr_fifo_push                   ),
        .push_ctrl_id    (intr_fifo_wdata[QUEUE_NUM_LOG+:7]),
        .push_data       (intr_fifo_wdata                  ),
        .push_data_valid (1'b1                             ),
        .pop             (intr_fifo_pop                    ),
        .pop_data_valid  (intr_fifo_pop_data_valid         ),
        .pop_data        (intr_fifo_pop_data               ),
        .full            (intr_fifo_full                   ),
        .empty           (intr_fifo_empty                  )
    );

endmodule
