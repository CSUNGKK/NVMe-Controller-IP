module nvmc_drbb_errsts_col #
(
 parameter ERRSTS_DWID = 12
 )
(
 output logic                   errsts_rpt_cnsm,
 input                          errsts_rpt_vld,
 input        [10:0]            errsts_rpt_uid,
 input        [10:0]            errsts_rpt_data,
 output logic [2048-1:0]        uid_exec_err_avail,
 output logic                   errsts_wr_usram_req,
 output logic [10:0]            errsts_wr_usram_addr,
 output logic [ERRSTS_DWID-1:0] errsts_wr_usram_data,
 input                          errsts_wr_usram_ack,
 input                          cfg_uid_en,
 input        [10:0]            cfg_uid_data,

 input                          clk,
 input                          rst_n
);


    logic       errsts_ph_idle_q;
    logic       errsts_ph_req_q;
    logic       errsts_ph_done_q;
    logic       errsts_ph_idle_d;
    logic       errsts_ph_req_d;
    logic       errsts_ph_done_d;

    logic       errsts_uid_hit;
    logic       errsts_wback_fire;
    logic       errsts_launch_wr;
    logic       errsts_finish;
    logic [2047:0] errsts_one_bit;
    logic [2047:0] errsts_set_mask;
    logic [2047:0] errsts_clr_mask;
    logic [2047:0] errsts_avail_d;

    assign errsts_uid_hit    = uid_exec_err_avail[errsts_rpt_uid];
    assign errsts_wback_fire = errsts_wr_usram_req & errsts_wr_usram_ack;
    assign errsts_launch_wr  = errsts_ph_idle_q & errsts_rpt_vld & ~errsts_uid_hit;
    assign errsts_finish     = (errsts_ph_idle_q & errsts_rpt_vld & errsts_uid_hit) |
                               (errsts_ph_req_q & errsts_wr_usram_ack);

    assign errsts_ph_idle_d  = (errsts_ph_idle_q & ~errsts_rpt_vld) |
                               errsts_ph_done_q |
                               ~(errsts_ph_idle_q | errsts_ph_req_q | errsts_ph_done_q);
    assign errsts_ph_req_d   = errsts_launch_wr |
                               (errsts_ph_req_q & ~errsts_wr_usram_ack);
    assign errsts_ph_done_d  = errsts_finish;

    assign errsts_one_bit    = {{2047{1'b0}}, 1'b1};
    assign errsts_set_mask   = errsts_wback_fire ? (errsts_one_bit << errsts_wr_usram_addr)
                                                 : 2048'b0;
    assign errsts_clr_mask   = cfg_uid_en ? (errsts_one_bit << cfg_uid_data)
                                          : 2048'b0;
    assign errsts_avail_d    = (uid_exec_err_avail | errsts_set_mask) & ~errsts_clr_mask;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            errsts_ph_idle_q       <= 1'b1;
            errsts_ph_req_q        <= 1'b0;
            errsts_ph_done_q       <= 1'b0;
            errsts_rpt_cnsm        <= 1'b0;
            errsts_wr_usram_req    <= 1'b0;
            errsts_wr_usram_addr   <= 11'b0;
            errsts_wr_usram_data   <= {ERRSTS_DWID{1'b0}};
            uid_exec_err_avail     <= 2048'b0;
        end else begin
            errsts_ph_idle_q       <= errsts_ph_idle_d;
            errsts_ph_req_q        <= errsts_ph_req_d;
            errsts_ph_done_q       <= errsts_ph_done_d;
            errsts_rpt_cnsm        <= errsts_finish;
            if (errsts_launch_wr) begin
                errsts_wr_usram_req  <= 1'b1;
                errsts_wr_usram_addr <= errsts_rpt_uid;
                errsts_wr_usram_data <= {errsts_rpt_data, 1'b1};
            end else if (errsts_ph_req_q & errsts_wr_usram_ack) begin
                errsts_wr_usram_req  <= 1'b0;
            end
            uid_exec_err_avail     <= errsts_avail_d;
        end
    end

endmodule
