`timescale 1ns/1ps








module nvmc_drbb_rx_engine #(
    parameter DATA_W   = 512,
    parameter UID_W    = 16,
    parameter CH_W     = 2,
    parameter LEN_W    = 16,
    parameter CREDIT_W = 8,
    parameter STATUS_W = 12,
    parameter RS_LV    = 0
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  s_axis_tvalid,
    output wire                  s_axis_tready,
    input  wire [DATA_W-1:0]     s_axis_tdata,
    input  wire                  s_axis_tlast,
    input  wire [UID_W-1:0]      s_axis_tuser,
    output wire                  m_parse_valid,
    input  wire                  m_parse_ready,
    output wire [DATA_W-1:0]     m_parse_data,
    output wire                  m_parse_last,
    output wire [UID_W-1:0]      m_parse_uid,
    output wire [CH_W-1:0]       m_parse_channel,
    output wire [3:0]            m_parse_error,
    output wire                  m_len_valid,
    input  wire                  m_len_ready,
    output wire [LEN_W-1:0]      m_len_len,
    output wire [UID_W-1:0]      m_len_uid,
    output wire [CH_W-1:0]       m_len_channel,
    output wire                  m_len_last,
    input  wire [CREDIT_W-1:0]   s_parse_credit,
    input  wire                  s_parse_release,
    output wire [STATUS_W-1:0]   status_o
);

    localparam integer          CH_NUM       = (1 << CH_W);
    localparam [LEN_W-1:0]      BEAT_BYTES   = DATA_W / 8;
    localparam [LEN_W-1:0]      LEN_MAX      = {LEN_W{1'b1}};
    localparam [LEN_W-1:0]      LEN_LIMIT    = LEN_MAX - BEAT_BYTES;
    localparam [CREDIT_W-1:0]   CREDIT_MAX   = {CREDIT_W{1'b1}};
    localparam [CH_NUM-1:0]     CH_ONE       = {{(CH_NUM-1){1'b0}}, 1'b1};
    localparam [1:0]            SKID_FULL    = 2'd2;

    wire rst_n_sync;

    generate
        if (RS_LV == 0) begin : g_rst_low
            reg rst_meta_ff;
            reg rst_sync_ff;

            always @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    rst_meta_ff <= 1'b0;
                    rst_sync_ff <= 1'b0;
                end else begin
                    rst_meta_ff <= 1'b1;
                    rst_sync_ff <= rst_meta_ff;
                end
            end

            assign rst_n_sync = rst_sync_ff;
        end else begin : g_rst_high
            reg rst_meta_ff;
            reg rst_sync_ff;

            always @(posedge clk or posedge rst_n) begin
                if (rst_n) begin
                    rst_meta_ff <= 1'b0;
                    rst_sync_ff <= 1'b0;
                end else begin
                    rst_meta_ff <= 1'b1;
                    rst_sync_ff <= rst_meta_ff;
                end
            end

            assign rst_n_sync = rst_sync_ff;
        end
    endgenerate

    reg [DATA_W-1:0] parse_data_mem    [0:1];
    reg              parse_last_mem    [0:1];
    reg [UID_W-1:0]  parse_uid_mem     [0:1];
    reg [CH_W-1:0]   parse_channel_mem [0:1];
    reg [3:0]        parse_error_mem   [0:1];

    reg [LEN_W-1:0]  len_len_mem       [0:1];
    reg [UID_W-1:0]  len_uid_mem       [0:1];
    reg [CH_W-1:0]   len_channel_mem   [0:1];
    reg              len_last_mem      [0:1];

    reg [1:0] parse_count;
    reg       parse_wr_ptr;
    reg       parse_rd_ptr;
    reg [1:0] len_count;
    reg       len_wr_ptr;
    reg       len_rd_ptr;

    reg                     pkt_active_ff;
    reg                     drop_ff;
    reg [UID_W-1:0]         pkt_uid_ff;
    reg [CH_W-1:0]          pkt_ch_ff;
    reg [LEN_W-1:0]         pkt_len_ff;
    reg [STATUS_W-1:0]      status_ff;

    reg [CREDIT_W-1:0] credit_cnt [0:CH_NUM-1];

    wire [CH_NUM-1:0] credit_inc;
    wire [CH_NUM-1:0] credit_dec;

    wire [CH_W-1:0]   in_channel;
    wire [UID_W-1:0]  in_uid;
    wire [LEN_W-1:0]  in_len_next;
    wire              uid_changed;
    wire              len_overflow;
    wire [3:0]        in_error;
    wire              parse_room;
    wire              len_room;
    wire              credit_ok;
    wire              accept_fire;
    wire              parse_valid;
    wire              len_valid;
    wire              parse_push;
    wire              parse_pop;
    wire              len_push;
    wire              len_pop;
    wire [CH_W-1:0]   release_ch;

    assign in_channel   = s_axis_tuser[CH_W-1:0];
    assign in_uid       = s_axis_tuser;
    assign in_len_next  = pkt_len_ff + BEAT_BYTES;
    assign uid_changed  = pkt_active_ff && (in_uid != pkt_uid_ff);
    assign len_overflow = pkt_active_ff && (pkt_len_ff > LEN_LIMIT);
    assign in_error     = uid_changed ? 4'd1 : (len_overflow ? 4'd2 : 4'd0);

    assign parse_valid  = (parse_count != 2'd0);
    assign len_valid    = (len_count != 2'd0);
    assign parse_room   = (parse_count != SKID_FULL);
    assign len_room     = (len_count != SKID_FULL);
    assign credit_ok    = (s_parse_credit != {CREDIT_W{1'b0}}) &&
                          (credit_cnt[in_channel] != {CREDIT_W{1'b0}});

    assign s_axis_tready = rst_n_sync ?
                           (drop_ff ? 1'b1 : (parse_room && len_room && credit_ok)) :
                           1'b0;

    assign accept_fire  = s_axis_tvalid && s_axis_tready && !drop_ff;
    assign parse_push   = accept_fire && parse_room;
    assign parse_pop    = parse_valid && m_parse_ready;
    assign len_push     = accept_fire && len_room;
    assign len_pop      = len_valid && m_len_ready;

    assign release_ch   = parse_pop ? parse_channel_mem[parse_rd_ptr] : pkt_ch_ff;
    assign credit_dec   = (accept_fire && !(s_parse_release &&
                           (release_ch == in_channel))) ?
                          (CH_ONE << in_channel) : {CH_NUM{1'b0}};
    assign credit_inc   = (s_parse_release && !(accept_fire &&
                           (release_ch == in_channel))) ?
                          (CH_ONE << release_ch) : {CH_NUM{1'b0}};

    assign m_parse_valid   = parse_valid;
    assign m_parse_data    = parse_data_mem[parse_rd_ptr];
    assign m_parse_last    = parse_last_mem[parse_rd_ptr];
    assign m_parse_uid     = parse_uid_mem[parse_rd_ptr];
    assign m_parse_channel = parse_channel_mem[parse_rd_ptr];
    assign m_parse_error   = parse_error_mem[parse_rd_ptr];

    assign m_len_valid     = len_valid;
    assign m_len_len       = len_len_mem[len_rd_ptr];
    assign m_len_uid       = len_uid_mem[len_rd_ptr];
    assign m_len_channel   = len_channel_mem[len_rd_ptr];
    assign m_len_last      = len_last_mem[len_rd_ptr];

    assign status_o        = status_ff;

    genvar ci;

    generate
        for (ci = 0; ci < CH_NUM; ci = ci + 1) begin : g_credit
            always @(posedge clk or negedge rst_n_sync) begin
                if (!rst_n_sync) begin
                    credit_cnt[ci] <= CREDIT_MAX;
                end else begin
                    if (credit_inc[ci]) begin
                        if (credit_cnt[ci] != CREDIT_MAX) begin
                            credit_cnt[ci] <= credit_cnt[ci] + 1'b1;
                        end
                    end else if (credit_dec[ci]) begin
                        if (credit_cnt[ci] != {CREDIT_W{1'b0}}) begin
                            credit_cnt[ci] <= credit_cnt[ci] - 1'b1;
                        end
                    end
                end
            end
        end
    endgenerate

    always @(posedge clk or negedge rst_n_sync) begin
        if (!rst_n_sync) begin
            parse_count  <= 2'd0;
            parse_wr_ptr <= 1'b0;
            parse_rd_ptr <= 1'b0;
        end else begin
            if (parse_push) begin
                parse_data_mem[parse_wr_ptr]    <= s_axis_tdata;
                parse_last_mem[parse_wr_ptr]    <= s_axis_tlast;
                parse_uid_mem[parse_wr_ptr]     <= in_uid;
                parse_channel_mem[parse_wr_ptr] <= in_channel;
                parse_error_mem[parse_wr_ptr]   <= in_error;
                parse_wr_ptr <= ~parse_wr_ptr;
            end
            if (parse_pop) begin
                parse_rd_ptr <= ~parse_rd_ptr;
            end
            if (parse_push && !parse_pop) begin
                parse_count <= parse_count + 1'b1;
            end else if (!parse_push && parse_pop) begin
                parse_count <= parse_count - 1'b1;
            end
        end
    end

    always @(posedge clk or negedge rst_n_sync) begin
        if (!rst_n_sync) begin
            len_count  <= 2'd0;
            len_wr_ptr <= 1'b0;
            len_rd_ptr <= 1'b0;
        end else begin
            if (len_push) begin
                len_len_mem[len_wr_ptr]     <= in_len_next;
                len_uid_mem[len_wr_ptr]     <= in_uid;
                len_channel_mem[len_wr_ptr] <= in_channel;
                len_last_mem[len_wr_ptr]    <= s_axis_tlast;
                len_wr_ptr <= ~len_wr_ptr;
            end
            if (len_pop) begin
                len_rd_ptr <= ~len_rd_ptr;
            end
            if (len_push && !len_pop) begin
                len_count <= len_count + 1'b1;
            end else if (!len_push && len_pop) begin
                len_count <= len_count - 1'b1;
            end
        end
    end

    always @(posedge clk or negedge rst_n_sync) begin
        if (!rst_n_sync) begin
            pkt_active_ff <= 1'b0;
            drop_ff       <= 1'b0;
            pkt_uid_ff    <= {UID_W{1'b0}};
            pkt_ch_ff     <= {CH_W{1'b0}};
            pkt_len_ff    <= {LEN_W{1'b0}};
            status_ff     <= {STATUS_W{1'b0}};
        end else begin
            if (drop_ff) begin
                if (s_axis_tvalid && s_axis_tlast) begin
                    drop_ff       <= 1'b0;
                    pkt_active_ff <= 1'b0;
                    pkt_len_ff    <= {LEN_W{1'b0}};
                end
            end else if (accept_fire) begin
                if (!pkt_active_ff) begin
                    pkt_uid_ff <= in_uid;
                    pkt_ch_ff  <= in_channel;
                end

                if (in_error != 4'd0) begin
                    status_ff <= {1'b1, in_error, {(STATUS_W-5){1'b0}}};
                end

                if (s_axis_tlast) begin
                    pkt_active_ff <= 1'b0;
                    pkt_len_ff    <= {LEN_W{1'b0}};
                    drop_ff       <= 1'b0;
                end else begin
                    pkt_active_ff <= 1'b1;
                    pkt_len_ff    <= in_len_next;
                    if (in_error != 4'd0) begin
                        drop_ff <= 1'b1;
                    end
                end
            end
        end
    end

endmodule
