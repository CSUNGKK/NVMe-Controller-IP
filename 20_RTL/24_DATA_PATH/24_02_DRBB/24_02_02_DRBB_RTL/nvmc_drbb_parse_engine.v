`timescale 1ns/1ps

module nvmc_drbb_parse_engine #(
    parameter DATA_W   = 512,
    parameter UID_W    = 16,
    parameter CH_W     = 2,
    parameter LEN_W    = 16,
    parameter CQ_CMD_W = 128,
    parameter CREDIT_W = 8,
    parameter STATUS_W = 12,
    parameter RS_LV    = 0
) (
    input  wire                     clk,
    input  wire                     rst_n,
    input  wire                     s_rx_valid,
    output wire                     s_rx_ready,
    input  wire [DATA_W-1:0]        s_rx_data,
    input  wire                     s_rx_last,
    input  wire [UID_W-1:0]         s_rx_uid,
    input  wire [CH_W-1:0]          s_rx_channel,
    input  wire [3:0]               s_rx_error,
    output wire                     m_len_valid,
    input  wire                     m_len_ready,
    output wire [LEN_W-1:0]         m_len_len,
    output wire [UID_W-1:0]         m_len_uid,
    output wire [CH_W-1:0]          m_len_channel,
    output wire                     m_len_last,
    output wire                     m_cq_valid,
    input  wire                     m_cq_ready,
    output wire [CQ_CMD_W-1:0]      m_cq_cmd,
    output wire [UID_W-1:0]         m_cq_uid,
    output wire [CH_W-1:0]          m_cq_channel,
    output wire [CREDIT_W-1:0]      m_rx_credit,
    output wire                     m_rx_release,
    output wire [STATUS_W-1:0]      status_o
);

    localparam [1:0] SKID_DEPTH = 2'd2;


    reg  [1:0] rst_sync;
    wire       rst_n_sync;

    generate
        if (RS_LV == 0) begin : g_rst_low
            always @(posedge clk or negedge rst_n) begin
                if (!rst_n)
                    rst_sync <= 2'b00;
                else
                    rst_sync <= {rst_sync[0], 1'b1};
            end
        end else begin : g_rst_high
            always @(posedge clk or posedge rst_n) begin
                if (rst_n)
                    rst_sync <= 2'b00;
                else
                    rst_sync <= {rst_sync[0], 1'b1};
            end
        end
    endgenerate

    assign rst_n_sync = rst_sync[1];


    wire [1:0]  in_type    = s_rx_data[127:126];
    wire [63:0] in_addr    = s_rx_data[125:62];
    wire [15:0] in_len     = s_rx_data[61:46];
    wire [15:0] in_uid     = s_rx_data[45:30];
    wire [11:0] in_id      = s_rx_data[29:18];
    wire [10:0] in_vec     = s_rx_data[17:7];
    wire [6:0]  in_pi      = s_rx_data[6:0];

    reg        pkt_active_ff;
    reg [1:0]  desc_type_ff;
    reg [63:0] desc_addr_ff;
    reg [15:0] desc_len_ff;
    reg [15:0] desc_uid_ff;
    reg [11:0] desc_id_ff;
    reg [10:0] desc_vec_ff;
    reg [6:0]  pi_acc_ff;
    reg        desc_ok_ff;
    reg [15:0] beat_idx_ff;

    wire first_beat = !pkt_active_ff;
    wire in_desc_ok = (in_type <= 2'b10) &&
                      !((in_type == 2'b00) && (in_addr[2:0] != 3'b000)) &&
                      (in_uid == s_rx_uid);
    wire desc_ok_now = first_beat ? in_desc_ok : desc_ok_ff;


    reg [LEN_W-1:0]  len_len_mem [0:1];
    reg [UID_W-1:0]  len_uid_mem [0:1];
    reg [CH_W-1:0]   len_ch_mem  [0:1];
    reg              len_last_mem[0:1];
    reg [1:0]        len_count;
    reg              len_wr_ptr;
    reg              len_rd_ptr;

    wire len_room  = (len_count != SKID_DEPTH);
    wire len_valid = (len_count != 2'd0);
    wire len_pop   = len_valid && m_len_ready;

    assign m_len_valid   = len_valid;
    assign m_len_len     = len_len_mem[len_rd_ptr];
    assign m_len_uid     = len_uid_mem[len_rd_ptr];
    assign m_len_channel = len_ch_mem[len_rd_ptr];
    assign m_len_last    = len_last_mem[len_rd_ptr];


    reg [CQ_CMD_W-1:0] cq_cmd_mem [0:1];
    reg [UID_W-1:0]    cq_uid_mem [0:1];
    reg [CH_W-1:0]     cq_ch_mem  [0:1];
    reg [1:0]          cq_count;
    reg                cq_wr_ptr;
    reg                cq_rd_ptr;

    wire cq_room  = (cq_count != SKID_DEPTH);
    wire cq_valid = (cq_count != 2'd0);
    wire cq_pop   = cq_valid && m_cq_ready;
    wire cq_need  = desc_ok_now;

    assign m_cq_valid   = cq_valid;
    assign m_cq_cmd     = cq_cmd_mem[cq_rd_ptr];
    assign m_cq_uid     = cq_uid_mem[cq_rd_ptr];
    assign m_cq_channel = cq_ch_mem[cq_rd_ptr];

    assign s_rx_ready = rst_n_sync && len_room && (!cq_need || cq_room);
    assign m_rx_credit = {CREDIT_W{1'b1}};
    assign m_rx_release = cq_pop;

    wire in_fire = s_rx_valid && s_rx_ready;
    wire len_push = in_fire && len_room;
    wire cq_push  = in_fire && desc_ok_now && cq_room;


    wire [1:0]  cur_type = first_beat ? in_type : desc_type_ff;


    wire [63:0] cur_addr = (first_beat ? in_addr : desc_addr_ff) +
                           {48'h0, beat_idx_ff, 6'h0};
    wire [15:0] cur_len  = first_beat ? in_len  : desc_len_ff;
    wire [15:0] cur_uid  = first_beat ? in_uid  : desc_uid_ff;
    wire [11:0] cur_id   = first_beat ? in_id   : desc_id_ff;
    wire [10:0] cur_vec  = first_beat ? in_vec  : desc_vec_ff;
    wire [6:0]  cur_pi   = first_beat ? (in_pi ^ s_rx_data[6:0])
                                     : (pi_acc_ff ^ s_rx_data[6:0]);

    wire [CQ_CMD_W-1:0] cq_cmd_next = {cur_type, cur_addr, cur_len, cur_uid,
                                       cur_id, cur_vec, cur_pi};



    reg [STATUS_W-1:0] status_ff;
    assign status_o = status_ff;

    always @(posedge clk) begin
        if (!rst_n_sync) begin
            pkt_active_ff <= 1'b0;
            desc_type_ff  <= 2'd0;
            desc_addr_ff  <= 64'd0;
            desc_len_ff   <= 16'd0;
            desc_uid_ff   <= 16'd0;
            desc_id_ff    <= 12'd0;
            desc_vec_ff   <= 11'd0;
            pi_acc_ff     <= 7'd0;
            desc_ok_ff    <= 1'b0;
            beat_idx_ff   <= 16'd0;

            len_count     <= 2'd0;
            len_wr_ptr    <= 1'b0;
            len_rd_ptr    <= 1'b0;
            cq_count      <= 2'd0;
            cq_wr_ptr     <= 1'b0;
            cq_rd_ptr     <= 1'b0;
            status_ff     <= {STATUS_W{1'b0}};
        end else begin

            if (len_pop) begin
                len_rd_ptr <= len_rd_ptr + 1'b1;
            end
            if (cq_pop) begin
                cq_rd_ptr <= cq_rd_ptr + 1'b1;
            end

            if (in_fire) begin
                if (first_beat) begin
                    desc_type_ff <= in_type;
                    desc_addr_ff <= in_addr;
                    desc_len_ff  <= in_len;
                    desc_uid_ff  <= in_uid;
                    desc_id_ff   <= in_id;
                    desc_vec_ff  <= in_vec;
                    pi_acc_ff    <= in_pi ^ s_rx_data[6:0];
                    desc_ok_ff   <= in_desc_ok;
                    beat_idx_ff  <= 16'd1;

                    if (!in_desc_ok) begin
                        if (in_type > 2'b10)
                            status_ff <= {1'b1, 4'd1, {(STATUS_W-5){1'b0}}};
                        else if ((in_type == 2'b00) && (in_addr[2:0] != 3'b000))
                            status_ff <= {1'b1, 4'd2, {(STATUS_W-5){1'b0}}};
                        else if (in_uid != s_rx_uid)
                            status_ff <= {1'b1, 4'd3, {(STATUS_W-5){1'b0}}};
                    end
                end else begin
                    pi_acc_ff   <= pi_acc_ff ^ s_rx_data[6:0];
                    beat_idx_ff <= beat_idx_ff + 16'd1;
                end


                if (len_room) begin
                    len_len_mem[len_wr_ptr]  <= cur_len;
                    len_uid_mem[len_wr_ptr]  <= s_rx_uid;
                    len_ch_mem[len_wr_ptr]   <= s_rx_channel;
                    len_last_mem[len_wr_ptr] <= s_rx_last;
                    len_wr_ptr <= len_wr_ptr + 1'b1;
                end



                if (desc_ok_now && cq_room) begin
                    cq_cmd_mem[cq_wr_ptr] <= cq_cmd_next;
                    cq_uid_mem[cq_wr_ptr] <= s_rx_uid;
                    cq_ch_mem[cq_wr_ptr]  <= s_rx_channel;
                    cq_wr_ptr <= cq_wr_ptr + 1'b1;
                end

                if (s_rx_error != 4'd0)
                    status_ff <= {1'b1, 4'd4, {(STATUS_W-5){1'b0}}};

                pkt_active_ff <= s_rx_last ? 1'b0 : 1'b1;
            end

            if (len_pop && !len_push)
                len_count <= len_count - 2'd1;
            else if (len_push && !len_pop)
                len_count <= len_count + 2'd1;

            if (cq_pop && !cq_push)
                cq_count <= cq_count - 2'd1;
            else if (cq_push && !cq_pop)
                cq_count <= cq_count + 2'd1;
        end
    end


endmodule
