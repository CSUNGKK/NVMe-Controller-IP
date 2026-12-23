module cq_fetch_prp #(
    parameter QUEUE_NUM     = 256,
    parameter QUEUE_NUM_LOG = 9
)(
    input                          clk,
    input                          rst_n,
    input      [127:0]             ctrl_rst_n_vec,

    input      [127:0]             ctrl_port_id_vec,
    input      [3:0]               ctrl_mps_vec[127:0],
    input      [1:0]               ctrl_cmb_valid_vec,
    input      [1:0]               ctrl_cmb_lists_vec,
    input      [63:0]              ctrl_cmb_start_addr_vec[1:0],
    input      [63:0]              ctrl_cmb_end_addr_vec[1:0],

    input      [QUEUE_NUM-1:0]     phy_cq_en_vec,
    input      [QUEUE_NUM-1:0]     phy_cq_en_d_vec,
    input      [QUEUE_NUM-1:0]     phy_cq_en_fall_vec,
    input      [63:0]              phy_cq_base_addr_vec[QUEUE_NUM-1:0],
    input      [15:0]              phy_cq_size_vec[QUEUE_NUM-1:0],
    input      [6:0]               phy_cq_ctrl_id_vec[QUEUE_NUM-1:0],
    input      [QUEUE_NUM-1:0]     phy_cq_contiguous_vec,

    output reg                     prp_rd_req,
    output reg [63:0]              prp_rd_addr,
    output reg [12:0]              prp_rd_size,
    output reg [19:0]              prp_rd_int_id,
    output reg [9:0]               prp_rd_aruser,
    input                          prp_rd_ack,
    input      [9:0]               prp_rd_ruser,
    input      [511:0]             prp_rd_data,
    input      [1:0]               prp_rd_resp,
    input      [19:0]              prp_rd_ret_id,
    input                          prp_rd_dval,
    input                          prp_rd_eop,

    input                          prp_over,
    input      [QUEUE_NUM_LOG-2:0] prp_over_phy_cq_id,
    output reg [QUEUE_NUM-1:0]     using_prp_valid_vec,
    output reg [63:0]              using_prp_vec[QUEUE_NUM-1:0],

    output                         resp_err,
    output     [15:0]              resp_err_phy_cq_id,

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

    localparam ARB           = 3'd0;
    localparam ARB_GRANT     = 3'd1;
    localparam WAIT_CHOOSE   = 3'd2;
    localparam MPS_SELECT    = 3'd3;
    localparam WAIT_CMB      = 3'd4;
    localparam PRP_FETCH     = 3'd5;
    reg  [2:0]                  prp_fetch_state_nxt;
    reg  [2:0]                  prp_fetch_state;
    wire [15:0]                 admin_cq_tail_ptr_nxt_vec[127:0];
    wire [15:0]                 phy_cq_tail_ptr_nxt_vec[QUEUE_NUM-1:0];
    wire                        prp_rd_req_nxt;
    wire [64:0]                 prp_rd_addr_nxt;
    wire [12:0]                 prp_rd_size_nxt;
    wire [19:0]                 prp_rd_int_id_nxt;
    wire [9:0]                  prp_rd_aruser_nxt;
    wire                        cur_port_id;


    wire [1:0]                  ctrl_cmb_lists_valid_vec;
    wire                        ctrl_cmb_lists_valid;

    wire [63:0]                 ctrl_cmb_start_addr_nxt;
    reg  [63:0]                 ctrl_cmb_start_addr;
    wire [63:0]                 ctrl_cmb_end_addr_nxt;
    reg  [63:0]                 ctrl_cmb_end_addr;

    wire                        cur_addr_is_cmb;

    wire [QUEUE_NUM-1:0]        prp_fetch_req_vec_nxt;
    reg  [QUEUE_NUM-1:0]        prp_fetch_req_vec;
    wire                        prp_fetch_urgent_req_nxt;
    reg                         prp_fetch_urgent_req;
    reg  [3:0]                  num_prp_in_sram_vec_nxt[QUEUE_NUM-1:0];
    reg  [2:0]                  num_prp_in_sram_vec[QUEUE_NUM-1:0];
    wire [QUEUE_NUM-1:0]        prp_all_in_sram_vec_nxt;
    reg  [QUEUE_NUM-1:0]        prp_all_in_sram_vec;
    wire [2:0]                  num_prp_latch_in_sram_nxt[QUEUE_NUM-1:0];
    reg  [2:0]                  num_prp_latch_in_sram[QUEUE_NUM-1:0];
    reg  [15:0]                 prp_ptr_vec_nxt[QUEUE_NUM-1:0];
    reg  [15:0]                 prp_ptr_vec[QUEUE_NUM-1:0];

    wire [QUEUE_NUM-1:0]        prp_ptr_clk_en_vec;
    wire [QUEUE_NUM-1:0]        arb_done_vec_nxt;
    reg  [QUEUE_NUM-1:0]        arb_done_vec;
    wire [QUEUE_NUM-1:0]        read_period_disable_vec_nxt;
    reg  [QUEUE_NUM-1:0]        read_period_disable_vec;

    reg  [QUEUE_NUM_LOG:0]      last_position_cnt;
    reg  [QUEUE_NUM_LOG:0]      last_position_nxt;
    reg  [QUEUE_NUM_LOG-2:0]    last_position;
    reg  [63:0]                 relative_req;
    wire [QUEUE_NUM+64-1:0]     arb_req;
    wire                        req_found;
    wire [5:0]                  arb_relat_result;
    wire [QUEUE_NUM_LOG-1:0]    arb_result_handel;
    wire [QUEUE_NUM_LOG-2:0]    arb_result;
    wire [63:0]                 req_window_low;
    wire [5:0]                  req_window_idx;
    wire                        req_window_hit;
    wire [3:0]                  mps_entry_sel;
    wire [4:0]                  prp_shift;
    wire [33:0]                 num_entry_shifted;
    wire [9:0]                  num_prp_quot;
    wire                        num_prp_carry;
    wire [2:0]                  prp_state_walk_nxt;


    reg  [5:0]                  prp_rd_wait_resp_cnt_nxt;
    reg  [4:0]                  prp_rd_wait_resp_cnt;
    wire                        fetch_all_prp_nxt;
    reg                         fetch_all_prp;
    wire [16:0]                 nxt_prp_ptr_nxt;
    reg  [15:0]                 nxt_prp_ptr;
    wire                        wait_resp_incr;
    wire                        wait_resp_minu;
    wire [3:0]                  ctrl_mps;
    reg  [16:0]                 num_cq_entry_in_mps_nxt;
    reg  [16:0]                 num_cq_entry_in_mps;
    wire [33:0]                 num_entry_remain;
    reg  [9:0]                  num_prp_remain;
    wire [16:0]                 phy_cq_abs_size;

    wire [9:0]                  prp_rd_ruser_d_nxt;
    wire [511:0]                prp_rd_data_d_nxt;
    wire [1:0]                  prp_rd_resp_d_nxt;
    wire [19:0]                 prp_rd_ret_id_d_nxt;
    wire                        prp_rd_dval_d_nxt;
    wire                        prp_rd_eop_d_nxt;
    reg  [9:0]                  prp_rd_ruser_d;
    reg  [511:0]                prp_rd_data_d;
    reg  [1:0]                  prp_rd_resp_d;
    reg  [19:0]                 prp_rd_ret_id_d;
    reg                         prp_rd_dval_d;
    reg                         prp_rd_eop_d;

    wire [QUEUE_NUM-1:0]        phy_cq_disable_vec;


    wire                        wait_port0_rsp_fifo_push;
    wire                        wait_port1_rsp_fifo_push;
    wire                        wait_cmb_rsp_fifo_push;
    wire [QUEUE_NUM_LOG+27-2:0] wait_rsp_fifo_wdata;

    wire                        wait_port0_rsp_fifo_pop;
    wire                        wait_port1_rsp_fifo_pop;
    wire                        wait_cmb_rsp_fifo_pop;
    wire [QUEUE_NUM_LOG+27-2:0] wait_port0_rsp_fifo_rdata;
    wire [QUEUE_NUM_LOG+27-2:0] wait_port1_rsp_fifo_rdata;
    wire [QUEUE_NUM_LOG+27-2:0] wait_cmb_rsp_fifo_rdata;
    wire [QUEUE_NUM_LOG+27-2:0] wait_rsp_fifo_rdata;
    wire                        wait_port0_rsp_fifo_full;
    wire                        wait_port0_rsp_fifo_empty;
    wire                        wait_port1_rsp_fifo_full;
    wire                        wait_port1_rsp_fifo_empty;
    wire                        wait_cmb_rsp_fifo_full;
    wire                        wait_cmb_rsp_fifo_empty;
    wire                        wait_port0_rsp_fifo_rdata_valid;
    wire                        wait_port1_rsp_fifo_rdata_valid;
    wire                        wait_cmb_rsp_fifo_rdata_valid;
    wire                        wait_rsp_fifo_rdata_valid;

    wire [15:0]                 updated_prp_ptr;
    wire [9:0]                  num_prp_fetched;
    wire                        data_position_in_bus;
    wire [QUEUE_NUM_LOG-2:0]    fetched_prp_phy_cq_id;
    wire                        fetched_prp;
    wire [QUEUE_NUM-1:0]        read_sram_req_vec_nxt;
    reg  [QUEUE_NUM-1:0]        read_sram_req_vec;
    wire [QUEUE_NUM-1:0]        read_sram_forbid_vec_nxt;
    reg  [QUEUE_NUM-1:0]        read_sram_forbid_vec;
    wire [QUEUE_NUM-1:0]        read_sram_ack_vec;
    wire [QUEUE_NUM-1:0]        read_sram_req_ack_d_vec_nxt;
    wire [QUEUE_NUM_LOG-2:0]    read_sram_phy_cq_id;
    wire [QUEUE_NUM-1:0]        prp_valid_from_sram_vec_nxt;
    reg  [QUEUE_NUM-1:0]        prp_valid_from_sram_vec;
    reg  [2:0]                  prp_sram_slice_cnt_vec_nxt[QUEUE_NUM-1:0];
    reg  [1:0]                  prp_sram_slice_cnt_vec[QUEUE_NUM-1:0];
    wire [63:0]                 using_prp_vec_nxt[QUEUE_NUM-1:0];
    reg  [63:0]                 prp_from_sram_vec[QUEUE_NUM-1:0];
    reg  [QUEUE_NUM-1:0]        using_prp_valid_vec_nxt;

    wire [QUEUE_NUM_LOG-2:0]    prp_sram_rd_addr;
    wire                        prp_sram_rd_en;
    wire                        prp_sram_rd_en_n;
    wire [255:0]                prp_sram_rd_data;
    wire [QUEUE_NUM_LOG-2:0]    prp_sram_wr_addr;
    wire                        prp_sram_wr_en;
    wire                        prp_sram_wr_en_n;
    wire [255:0]                prp_sram_wr_data;

    reg  [63:0]                 phy_cq_base_addr_nxt_s0[QUEUE_NUM/32-1:0];
    reg  [63:0]                 phy_cq_base_addr_s0[QUEUE_NUM/32-1:0];
    reg  [15:0]                 phy_cq_size_nxt_s0[QUEUE_NUM/32-1:0];
    reg  [15:0]                 phy_cq_size_s0[QUEUE_NUM/32-1:0];
    reg  [6:0]                  phy_cq_ctrl_id_nxt_s0[QUEUE_NUM/32-1:0];
    reg  [6:0]                  phy_cq_ctrl_id_s0[QUEUE_NUM/32-1:0];
    reg  [15:0]                 prp_ptr_nxt_s0[QUEUE_NUM/32-1:0];
    reg  [15:0]                 prp_ptr_s0[QUEUE_NUM/32-1:0];

    reg  [63:0]                 phy_cq_base_addr_nxt;
    reg  [63:0]                 phy_cq_base_addr;
    reg  [15:0]                 phy_cq_size_nxt;
    reg  [15:0]                 phy_cq_size;
    reg  [6:0]                  phy_cq_ctrl_id_nxt;
    reg  [6:0]                  phy_cq_ctrl_id;
    reg  [15:0]                 prp_ptr_nxt;
    reg  [15:0]                 prp_ptr;

    genvar i;

    assign ctrl_cmb_lists_valid_vec = ctrl_cmb_valid_vec & ctrl_cmb_lists_vec;
    assign ctrl_cmb_lists_valid = phy_cq_ctrl_id == 7'd64 ? ctrl_cmb_lists_valid_vec[1] :
                                  phy_cq_ctrl_id == 7'd0 ? ctrl_cmb_lists_valid_vec[0] : 1'b0;
    assign ctrl_cmb_start_addr_nxt = prp_fetch_state == MPS_SELECT && ctrl_cmb_lists_valid ?
                                     (phy_cq_ctrl_id[6] ? ctrl_cmb_start_addr_vec[1] : ctrl_cmb_start_addr_vec[0]):
                                      ctrl_cmb_start_addr;
    assign ctrl_cmb_end_addr_nxt   = prp_fetch_state == MPS_SELECT && ctrl_cmb_lists_valid ?
                                     (phy_cq_ctrl_id[6] ? ctrl_cmb_end_addr_vec[1] : ctrl_cmb_end_addr_vec[0]):
                                      ctrl_cmb_end_addr;
    always@(posedge clk)begin
        ctrl_cmb_start_addr <= ctrl_cmb_start_addr_nxt;
        ctrl_cmb_end_addr   <= ctrl_cmb_end_addr_nxt;
    end



    generate
        for(i=0;i<QUEUE_NUM/32;i=i+1)begin :comon_property_choice
            always@(*)begin
                phy_cq_base_addr_nxt_s0[i]  = phy_cq_base_addr_s0[i];
                phy_cq_size_nxt_s0[i]       = phy_cq_size_s0[i];
                phy_cq_ctrl_id_nxt_s0[i]    = phy_cq_ctrl_id_s0[i];
                prp_ptr_nxt_s0[i]           = prp_ptr_s0[i];
                if(prp_fetch_state==ARB_GRANT)begin
                    phy_cq_base_addr_nxt_s0[i]  = phy_cq_base_addr_vec[i*32+arb_result[4:0]];
                    phy_cq_size_nxt_s0[i]       = phy_cq_size_vec[i*32+arb_result[4:0]];
                    phy_cq_ctrl_id_nxt_s0[i]    = phy_cq_ctrl_id_vec[i*32+arb_result[4:0]];
                    prp_ptr_nxt_s0[i]           = prp_ptr_vec[i*32+arb_result[4:0]];
                end
            end
            always@(posedge clk )begin
                phy_cq_base_addr_s0[i]  <= phy_cq_base_addr_nxt_s0[i];
                phy_cq_size_s0[i]       <= phy_cq_size_nxt_s0[i];
                phy_cq_ctrl_id_s0[i]    <= phy_cq_ctrl_id_nxt_s0[i];
                prp_ptr_s0[i]           <= prp_ptr_nxt_s0[i];
             end
        end
    endgenerate

    always@(*)begin
        phy_cq_base_addr_nxt    = phy_cq_base_addr;
        phy_cq_size_nxt         = phy_cq_size;
        phy_cq_ctrl_id_nxt      = phy_cq_ctrl_id;
        prp_ptr_nxt             = prp_ptr;
        if(prp_fetch_state==WAIT_CHOOSE)begin
            phy_cq_base_addr_nxt    = phy_cq_base_addr_s0[arb_result[QUEUE_NUM_LOG-2:5]];
            phy_cq_size_nxt         = phy_cq_size_s0[arb_result[QUEUE_NUM_LOG-2:5]];
            phy_cq_ctrl_id_nxt      = phy_cq_ctrl_id_s0[arb_result[QUEUE_NUM_LOG-2:5]];
            prp_ptr_nxt             = prp_ptr_s0[arb_result[QUEUE_NUM_LOG-2:5]];
        end
    end

    always@(posedge clk )begin
        phy_cq_base_addr    <= phy_cq_base_addr_nxt;
        phy_cq_size         <= phy_cq_size_nxt;
        phy_cq_ctrl_id      <= phy_cq_ctrl_id_nxt;
        prp_ptr             <= prp_ptr_nxt;
    end

    assign prp_rd_dval_d_nxt  = prp_rd_dval;
    assign prp_rd_ruser_d_nxt = prp_rd_dval ? prp_rd_ruser : prp_rd_ruser_d;
    assign prp_rd_data_d_nxt  = prp_rd_dval ? prp_rd_data  : prp_rd_data_d;
    assign prp_rd_resp_d_nxt  = prp_rd_dval ? prp_rd_resp  : prp_rd_resp_d;
    assign prp_rd_ret_id_d_nxt = prp_rd_dval ? prp_rd_ret_id : prp_rd_ret_id_d;
    assign prp_rd_eop_d_nxt   = prp_rd_dval ? prp_rd_eop   : prp_rd_eop_d;

    generate
        for(i=0;i<QUEUE_NUM;i=i+1)begin:prp_fetch_group
            assign arb_done_vec_nxt[i] = ( prp_rd_dval_d && prp_rd_eop_d && prp_rd_ret_id_d[15:0] == i[15:0] ) ? 1'b0 :
                                     prp_fetch_state == ARB_GRANT && arb_result == i[QUEUE_NUM_LOG-2:0] ? 1'b1 : arb_done_vec[i];
            assign prp_all_in_sram_vec_nxt[i]   = ~phy_cq_en_vec[i] ? 1'b0 : fetch_all_prp && arb_result == i[QUEUE_NUM_LOG-2:0] ? 1'b1 :prp_all_in_sram_vec[i];
            assign num_prp_latch_in_sram_nxt[i] = ~phy_cq_en_vec[i] ? 3'b0 : fetch_all_prp && arb_result == i[QUEUE_NUM_LOG-2:0] ? num_prp_remain[2:0] : num_prp_latch_in_sram[i];
            assign prp_fetch_req_vec_nxt[i]     = phy_cq_en_vec[i] && ~phy_cq_contiguous_vec[i] && ~prp_all_in_sram_vec[i] && (num_prp_in_sram_vec[i] == 3'd0) && ~arb_done_vec[i] ? 1'b1 : 1'b0;
            assign read_period_disable_vec_nxt[i] =  ( prp_rd_dval_d && prp_rd_eop_d && prp_rd_ret_id_d[15:0] == i[15:0] ) ? 1'b0 :
                                                     arb_done_vec[i] && phy_cq_disable_vec[i] ? 1'b1 : read_period_disable_vec[i];

            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    arb_done_vec[i]             <= 1'b0;
                    prp_all_in_sram_vec[i]      <= 1'b0;
                    num_prp_latch_in_sram[i]    <= 3'b0;
                    prp_fetch_req_vec[i]        <= 1'b0;
                    read_period_disable_vec[i]  <= 1'b0;
                end else begin
                    arb_done_vec[i]             <= arb_done_vec_nxt[i];
                    prp_all_in_sram_vec[i]      <= prp_all_in_sram_vec_nxt[i];
                    num_prp_latch_in_sram[i]    <= num_prp_latch_in_sram_nxt[i];
                    prp_fetch_req_vec[i]        <= prp_fetch_req_vec_nxt[i];
                    read_period_disable_vec[i]  <= read_period_disable_vec_nxt[i];
                end
            end
        end
    endgenerate

    assign prp_state_walk_nxt = prp_fetch_state + 3'd1;
    always@(*)begin
        prp_fetch_state_nxt = prp_state_walk_nxt;
        if(prp_fetch_state == ARB)
            prp_fetch_state_nxt = req_found ? ARB_GRANT : ARB;
        else if(prp_fetch_state == MPS_SELECT)
            prp_fetch_state_nxt = ctrl_cmb_lists_valid ? WAIT_CMB : PRP_FETCH;
        else if(prp_fetch_state == PRP_FETCH)
            prp_fetch_state_nxt = prp_rd_ack ? ARB : PRP_FETCH;
        else if(prp_fetch_state > PRP_FETCH)
            prp_fetch_state_nxt = ARB;
    end

    assign arb_req                      = {prp_fetch_req_vec[63:0],prp_fetch_req_vec};
    assign relative_req                 = arb_req[(last_position+1)+:64];
    assign req_window_hit               = |prp_fetch_req_vec && prp_fetch_state == ARB;
    assign req_window_low               = relative_req & ~(relative_req - 64'd1);
    assign req_window_idx               = { ^(req_window_low & 64'hFFFF_FFFF_0000_0000),
                                            ^(req_window_low & 64'hFFFF_0000_FFFF_0000),
                                            ^(req_window_low & 64'hFF00_FF00_FF00_FF00),
                                            ^(req_window_low & 64'hF0F0_F0F0_F0F0_F0F0),
                                            ^(req_window_low & 64'hCCCC_CCCC_CCCC_CCCC),
                                            ^(req_window_low & 64'hAAAA_AAAA_AAAA_AAAA) };
    assign req_found                    = req_window_hit && (|relative_req);
    assign arb_relat_result             = req_found ? req_window_idx : 6'd0;
    assign arb_result                   = last_position;
    always@(*)begin
        last_position_cnt = {2'b0,last_position};
        if( |prp_fetch_req_vec && prp_fetch_state == ARB)begin
            if(req_found)
                last_position_cnt = {2'b0,last_position} + {1'b0,{QUEUE_NUM_LOG-6{1'b0}},arb_relat_result} + {{QUEUE_NUM_LOG{1'b0}},1'b1};
            else
                last_position_cnt = {2'b0,last_position} + {1'b0,{QUEUE_NUM_LOG-7{1'b0}},7'd64};
        end
        last_position_nxt = {2'b0,last_position_cnt[QUEUE_NUM_LOG-2:0]};
    end

    assign ctrl_mps = ctrl_mps_vec[phy_cq_ctrl_id];
    assign mps_entry_sel = ctrl_mps > 4'd7 ? 4'd8 : ctrl_mps;
    always@(*)begin
        num_cq_entry_in_mps_nxt = num_cq_entry_in_mps;
        if(prp_fetch_state == MPS_SELECT)
            num_cq_entry_in_mps_nxt = 17'd1 << ({1'b0,mps_entry_sel} + 5'd8);
    end

    assign prp_rd_addr_nxt  = prp_fetch_state == PRP_FETCH ? {1'b0,phy_cq_base_addr} + {46'd0,prp_ptr,3'd0} :{1'b0,prp_rd_addr};
    assign cur_port_id      = ctrl_port_id_vec[phy_cq_ctrl_id];
    assign cur_addr_is_cmb  = prp_rd_addr_nxt[63:0] >= ctrl_cmb_start_addr && prp_rd_addr_nxt[63:0] < ctrl_cmb_end_addr && ctrl_cmb_lists_valid;
    assign phy_cq_abs_size  = {1'b0,phy_cq_size} + 17'd1;
    assign num_entry_remain = {17'd0,phy_cq_abs_size} - {17'd0,num_cq_entry_in_mps} * {18'b0,prp_ptr};
    assign prp_shift         = 5'd8 + (ctrl_mps > 4'd7 ? 5'd0 : {1'b0,ctrl_mps});
    assign num_entry_shifted = num_entry_remain >> prp_shift;
    assign num_prp_quot      = num_entry_shifted[9:0] & (10'h3FF >> (prp_shift - 5'd7));
    assign num_prp_carry     = |(num_entry_remain & ~(34'h3_FFFF_FFFF << prp_shift));
    always@(*)begin
        if(phy_cq_abs_size > num_cq_entry_in_mps)begin
            num_prp_remain = num_prp_quot + {9'd0,num_prp_carry};
        end else begin
            num_prp_remain = 10'd1;
        end
    end
    assign fetch_all_prp_nxt = prp_fetch_state == PRP_FETCH && ~prp_rd_req && num_prp_remain[8:0] < 9'd5 && prp_ptr  == 16'd0 ? 1'b1 : 1'b0;
    assign nxt_prp_ptr_nxt   = prp_fetch_state == PRP_FETCH ?
                               (num_prp_remain[8:0] < 9'd5 && prp_ptr != 16'd0 ? 17'd0 : {1'b0,prp_ptr} + {14'd0,prp_rd_size_nxt[5:3]}) : {1'b0,nxt_prp_ptr};
    assign prp_rd_size_nxt   = prp_fetch_state == PRP_FETCH  ?
                               (num_prp_remain[8:0] < 9'd4 ? {1'b0,num_prp_remain[8:0],3'd0} : {10'd4,3'd0}) : prp_rd_size;
    assign prp_rd_int_id_nxt  = prp_fetch_state == PRP_FETCH ? {{20-(QUEUE_NUM_LOG-1){1'b0}},arb_result[QUEUE_NUM_LOG-2:0]} : prp_rd_int_id;
    assign prp_rd_aruser_nxt = prp_fetch_state == PRP_FETCH ? {cur_port_id,1'b0,cur_addr_is_cmb,phy_cq_ctrl_id} : prp_rd_aruser;
    assign prp_rd_req_nxt    = prp_rd_req && prp_rd_ack ? 1'b0 : prp_fetch_state == PRP_FETCH && prp_rd_wait_resp_cnt < 5'd16 ? 1'b1 : prp_rd_req;
    assign wait_resp_incr    = prp_rd_req && prp_rd_ack;
    assign wait_resp_minu    = prp_rd_dval_d && prp_rd_eop_d;
    always@(*)begin
        prp_rd_wait_resp_cnt_nxt = {1'b0,prp_rd_wait_resp_cnt};
        if(wait_resp_incr && ~wait_resp_minu)
            prp_rd_wait_resp_cnt_nxt = {1'b0,prp_rd_wait_resp_cnt} + 5'd1;
        else if(~wait_resp_incr && wait_resp_minu)
            prp_rd_wait_resp_cnt_nxt = {1'b0,prp_rd_wait_resp_cnt} - 5'd1;
    end

    assign wait_port0_rsp_fifo_push = prp_rd_req && prp_rd_ack && ~prp_rd_aruser[9] && ~prp_rd_aruser[7];
    assign wait_port1_rsp_fifo_push = prp_rd_req && prp_rd_ack &&  prp_rd_aruser[9] && ~prp_rd_aruser[7];
    assign wait_cmb_rsp_fifo_push   = prp_rd_req && prp_rd_ack &&  prp_rd_aruser[7];
    assign wait_rsp_fifo_wdata      = {arb_result,prp_rd_addr[5],prp_rd_size[12:3],nxt_prp_ptr};

    assign wait_port0_rsp_fifo_pop  = prp_rd_dval_d && prp_rd_eop_d &&  ~prp_rd_ruser_d[9] && ~prp_rd_ruser_d[7];
    assign wait_port1_rsp_fifo_pop  = prp_rd_dval_d && prp_rd_eop_d &&   prp_rd_ruser_d[9] && ~prp_rd_ruser_d[7];
    assign wait_cmb_rsp_fifo_pop    = prp_rd_dval_d && prp_rd_eop_d &&   prp_rd_ruser_d[7];
    assign wait_rsp_fifo_rdata      = ({(QUEUE_NUM_LOG-1+1+10+16){wait_port0_rsp_fifo_pop}} & wait_port0_rsp_fifo_rdata) |
                                      ({(QUEUE_NUM_LOG-1+1+10+16){wait_port1_rsp_fifo_pop}} & wait_port1_rsp_fifo_rdata) |
                                      ({(QUEUE_NUM_LOG-1+1+10+16){wait_cmb_rsp_fifo_pop}}   & wait_cmb_rsp_fifo_rdata) ;
    assign wait_rsp_fifo_rdata_valid= (wait_port0_rsp_fifo_pop & wait_port0_rsp_fifo_rdata_valid) |
                                      (wait_port1_rsp_fifo_pop & wait_port1_rsp_fifo_rdata_valid) |
                                      (wait_cmb_rsp_fifo_pop   & wait_cmb_rsp_fifo_rdata_valid) ;

    assign updated_prp_ptr       = wait_rsp_fifo_rdata[15:0];
    assign num_prp_fetched       = wait_rsp_fifo_rdata[25:16];
    assign data_position_in_bus  = wait_rsp_fifo_rdata[26];
    assign fetched_prp_phy_cq_id = wait_rsp_fifo_rdata[27+:QUEUE_NUM_LOG-1];
    assign fetched_prp           = prp_rd_dval_d && prp_rd_eop_d && prp_rd_resp_d == 2'b00 && wait_rsp_fifo_rdata_valid;
    assign resp_err              = prp_rd_dval_d && prp_rd_eop_d && prp_rd_resp_d != 2'b00;
    assign resp_err_phy_cq_id    = {{16-QUEUE_NUM_LOG+1{1'b0}},fetched_prp_phy_cq_id};

    generate
        for(i=0;i<QUEUE_NUM;i=i+1)begin:prp_update

            assign read_sram_req_vec_nxt[i] = read_sram_req_vec[i] && read_sram_ack_vec[i] ? 1'b0 :
                                          ~using_prp_valid_vec[i] && num_prp_in_sram_vec[i] != 3'd0 && ~read_sram_forbid_vec[i] ? 1'b1 : read_sram_req_vec[i];
            assign read_sram_forbid_vec_nxt[i]    = read_sram_req_vec[i] && read_sram_ack_vec[i] ? 1'b1 : prp_valid_from_sram_vec[i] ? 1'b0 : read_sram_forbid_vec[i];
            assign prp_valid_from_sram_vec_nxt[i] = read_sram_req_vec[i] && read_sram_ack_vec[i] ? 1'b1 : 1'b0;
            assign using_prp_vec_nxt[i]           = prp_valid_from_sram_vec[i] ? prp_from_sram_vec[i] : using_prp_vec[i];
            always@(*)begin
                prp_from_sram_vec[i] = 64'd0;
                if(prp_valid_from_sram_vec[i])
                    prp_from_sram_vec[i] = prp_sram_rd_data[{prp_sram_slice_cnt_vec[i],6'd0} +: 64];
            end
            always@(*)begin
                using_prp_valid_vec_nxt[i] = using_prp_valid_vec[i];
                if((~phy_cq_en_vec[i])||(prp_over && prp_over_phy_cq_id== i[QUEUE_NUM_LOG-2:0]))
                    using_prp_valid_vec_nxt[i] = 1'b0;
                else if(prp_valid_from_sram_vec[i])
                    using_prp_valid_vec_nxt[i] = 1'b1;
            end
            always@(*)begin
                num_prp_in_sram_vec_nxt[i] = {1'b0,num_prp_in_sram_vec[i]};
                if(~phy_cq_en_vec[i])
                    num_prp_in_sram_vec_nxt[i] = 4'd0;
                else if(prp_valid_from_sram_vec[i])begin
                    if(num_prp_in_sram_vec[i] == 3'd1 && prp_all_in_sram_vec[i])
                        num_prp_in_sram_vec_nxt[i] = {1'b0,num_prp_latch_in_sram[i]};
                    else
                        num_prp_in_sram_vec_nxt[i] = {1'b0,num_prp_in_sram_vec[i]} - 4'd1;
                end
                else if(fetched_prp && fetched_prp_phy_cq_id == i[QUEUE_NUM_LOG-2:0] && ~read_period_disable_vec[i])
                    num_prp_in_sram_vec_nxt[i] = {1'b0,num_prp_fetched[2:0]};
            end
            always@(*)begin
                prp_ptr_vec_nxt[i] = prp_ptr_vec[i];
                if(~phy_cq_en_vec[i])
                    prp_ptr_vec_nxt[i]= 16'd0;
                else if(fetched_prp && fetched_prp_phy_cq_id == i[QUEUE_NUM_LOG-2:0]  && ~read_period_disable_vec[i])begin
                    prp_ptr_vec_nxt[i] = updated_prp_ptr;
                end
            end

            assign prp_ptr_clk_en_vec[i] = phy_cq_en_vec[i] ? (fetched_prp && fetched_prp_phy_cq_id == i[QUEUE_NUM_LOG-2:0] && ~read_period_disable_vec[i]) : phy_cq_en_fall_vec[i];
            always@(*)begin
                prp_sram_slice_cnt_vec_nxt[i] = {1'b0,prp_sram_slice_cnt_vec[i]};
                if((~phy_cq_en_vec[i])||(fetched_prp && fetched_prp_phy_cq_id == i[QUEUE_NUM_LOG-2:0]))
                    prp_sram_slice_cnt_vec_nxt[i] = 3'd0;
                else if(prp_valid_from_sram_vec[i])begin
                    if(num_prp_in_sram_vec[i] == 3'd1 && prp_all_in_sram_vec[i])
                        prp_sram_slice_cnt_vec_nxt[i] = 3'd0;
                    else
                    prp_sram_slice_cnt_vec_nxt[i] = {1'b0,prp_sram_slice_cnt_vec[i]} + 3'd1;
                end
            end

            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    read_sram_req_vec[i]            <= 1'b0;
                    read_sram_forbid_vec[i]         <= 1'b0;
                    prp_valid_from_sram_vec[i]      <= 1'b0;
                    using_prp_vec[i]                <= 64'd0;
                    using_prp_valid_vec[i]          <= 1'b0;
                    num_prp_in_sram_vec[i]          <= 3'd0;
                    prp_sram_slice_cnt_vec[i]       <= 2'd0;
                end else begin
                    read_sram_req_vec[i]            <= read_sram_req_vec_nxt[i];
                    read_sram_forbid_vec[i]         <= read_sram_forbid_vec_nxt[i];
                    prp_valid_from_sram_vec[i]      <= prp_valid_from_sram_vec_nxt[i];
                    using_prp_vec[i]                <= using_prp_vec_nxt[i];
                    using_prp_valid_vec[i]          <= using_prp_valid_vec_nxt[i];
                    num_prp_in_sram_vec[i]          <= num_prp_in_sram_vec_nxt[i][2:0];
                    prp_sram_slice_cnt_vec[i]       <= prp_sram_slice_cnt_vec_nxt[i][1:0];
                end
            end


            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    prp_ptr_vec[i]                  <= 16'd0;
                end else if(prp_ptr_clk_en_vec[i])begin
                    prp_ptr_vec[i]                  <= prp_ptr_vec_nxt[i];
                end else begin
                    prp_ptr_vec[i]                  <= prp_ptr_vec[i];
                end
            end
        end
    endgenerate

    assign prp_sram_wr_en     = prp_rd_dval_d && prp_rd_eop_d;
    assign prp_sram_wr_en_n   = ~prp_sram_wr_en;
    assign prp_sram_wr_data   = data_position_in_bus ? prp_rd_data_d[511:256] : prp_rd_data_d[255:0];
    assign prp_sram_wr_addr   = fetched_prp_phy_cq_id;
    assign prp_sram_rd_en     = (|read_sram_req_vec) && (|read_sram_ack_vec);
    assign prp_sram_rd_en_n   = ~prp_sram_rd_en;
    assign prp_sram_rd_addr   = read_sram_phy_cq_id;

    assign phy_cq_disable_vec = ~phy_cq_en_vec;

    multi_beat_rr_arb #(
        .REQ_NUM     (9'd256),
        .REQ_NUM_LOG (8     )
    ) sram_prp_read_arb_inst (
        .clk              (clk                ),
        .rst_n            (rst_n              ),
        .req              (read_sram_req_vec  ),
        .ack              (read_sram_ack_vec  ),
        .grant            (read_sram_phy_cq_id),
        .arb_result_valid ()
    );

    nvmc_1tpram_b_256x256_wrapper prp_sram(
        .bw_n_i           (256'd0          ),
        .clk_i            (clk             ),

        .ab_i             (prp_sram_rd_addr),
        .ren_i            (prp_sram_rd_en_n),
        .q_o              (prp_sram_rd_data),

        .aa_i             (prp_sram_wr_addr),
        .wen_i            (prp_sram_wr_en_n),
        .d_i              (prp_sram_wr_data),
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

    nvmc_cq_fifo #(
        .depth     (16                     ),
        .log_depth (4                      ),
        .width     (QUEUE_NUM_LOG-1+1+10+16)
    )wait_port0_rsp_fifo(
        .clk             (clk                            ),
        .rst_n           (rst_n                          ),
        .ctrl_rst_n_vec  (ctrl_rst_n_vec                 ),
        .push            (wait_port0_rsp_fifo_push       ),
        .push_ctrl_id    (phy_cq_ctrl_id                 ),
        .push_data       (wait_rsp_fifo_wdata            ),
        .push_data_valid (1'b1                           ),
        .pop             (wait_port0_rsp_fifo_pop        ),
        .pop_data_valid  (wait_port0_rsp_fifo_rdata_valid),
        .pop_data        (wait_port0_rsp_fifo_rdata      ),
        .full            (wait_port0_rsp_fifo_full       ),
        .empty           (wait_port0_rsp_fifo_empty      )
    );

    nvmc_cq_fifo #(
        .depth     (16                     ),
        .log_depth (4                      ),
        .width     (QUEUE_NUM_LOG-1+1+10+16)
    )wait_port1_rsp_fifo(
        .clk             (clk                            ),
        .rst_n           (rst_n                          ),
        .ctrl_rst_n_vec  (ctrl_rst_n_vec                 ),
        .push            (wait_port1_rsp_fifo_push       ),
        .push_ctrl_id    (phy_cq_ctrl_id                 ),
        .push_data       (wait_rsp_fifo_wdata            ),
        .push_data_valid (1'b1                           ),
        .pop             (wait_port1_rsp_fifo_pop        ),
        .pop_data_valid  (wait_port1_rsp_fifo_rdata_valid),
        .pop_data        (wait_port1_rsp_fifo_rdata      ),
        .full            (wait_port1_rsp_fifo_full       ),
        .empty           (wait_port1_rsp_fifo_empty      )
    );

    nvmc_cq_fifo #(
        .depth     (16                     ),
        .log_depth (4                      ),
        .width     (QUEUE_NUM_LOG-1+1+10+16)
    )wait_cmb_rsp_fifo(
        .clk             (clk                          ),
        .rst_n           (rst_n                        ),
        .ctrl_rst_n_vec  (ctrl_rst_n_vec               ),
        .push            (wait_cmb_rsp_fifo_push       ),
        .push_ctrl_id    (phy_cq_ctrl_id               ),
        .push_data       (wait_rsp_fifo_wdata          ),
        .push_data_valid (1'b1                         ),
        .pop             (wait_cmb_rsp_fifo_pop        ),
        .pop_data_valid  (wait_cmb_rsp_fifo_rdata_valid),
        .pop_data        (wait_cmb_rsp_fifo_rdata      ),
        .full            (wait_cmb_rsp_fifo_full       ),
        .empty           (wait_cmb_rsp_fifo_empty      )
    );
    always@(posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            prp_fetch_state         <= ARB                      ;
            prp_rd_req              <= 1'b0                     ;
            prp_rd_addr             <= 64'h0                    ;
            prp_rd_size             <= 13'd0                    ;
            prp_rd_int_id            <= 20'h0                    ;
            prp_rd_aruser           <= 10'h0                    ;
            last_position           <= {QUEUE_NUM_LOG-1{1'b1}}  ;
            prp_rd_wait_resp_cnt    <= 5'd0                     ;
            fetch_all_prp           <= 1'b0                     ;
            nxt_prp_ptr             <= 16'd0                    ;
            num_cq_entry_in_mps     <= 17'h0                    ;
            prp_rd_dval_d           <= 1'b0                     ;
            prp_rd_ruser_d          <= 10'd0                    ;
            prp_rd_data_d           <= 512'd0                   ;
            prp_rd_resp_d           <= 2'b0                     ;
            prp_rd_ret_id_d          <= 20'd0                    ;
            prp_rd_eop_d            <= 1'b1                     ;
        end else begin
            prp_fetch_state         <= prp_fetch_state_nxt                  ;
            prp_rd_req              <= prp_rd_req_nxt                       ;
            prp_rd_addr             <= prp_rd_addr_nxt[63:0]                ;
            prp_rd_size             <= prp_rd_size_nxt[12:0]                ;
            prp_rd_int_id            <= prp_rd_int_id_nxt                     ;
            prp_rd_aruser           <= prp_rd_aruser_nxt                    ;
            last_position           <= last_position_nxt[QUEUE_NUM_LOG-2:0] ;
            prp_rd_wait_resp_cnt    <= prp_rd_wait_resp_cnt_nxt[4:0]        ;
            fetch_all_prp           <= fetch_all_prp_nxt                    ;
            nxt_prp_ptr             <= nxt_prp_ptr_nxt[15:0]                ;
            num_cq_entry_in_mps     <= num_cq_entry_in_mps_nxt              ;
            prp_rd_dval_d           <= prp_rd_dval_d_nxt                    ;
            prp_rd_ruser_d          <= prp_rd_ruser_d_nxt                   ;
            prp_rd_data_d           <= prp_rd_data_d_nxt                    ;
            prp_rd_resp_d           <= prp_rd_resp_d_nxt                    ;
            prp_rd_ret_id_d          <= prp_rd_ret_id_d_nxt                   ;
            prp_rd_eop_d            <= prp_rd_eop_d_nxt                     ;

        end
    end

endmodule
