`timescale 1ns/1ps

module nvmc_drbb_len_uid_engine #(
    parameter UID_W       = 16,
    parameter CH_W        = 2,
    parameter LEN_W       = 16,
    parameter DRBB_ADDR_W = 32,
    parameter STATUS_W    = 12,
    parameter RS_LV       = 0
) (
    input  wire                       clk,
    input  wire                       rst_n,
    input  wire                       flush,
    input  wire                       s_rx_valid,
    output wire                       s_rx_ready,
    input  wire [LEN_W-1:0]           s_rx_len,
    input  wire [UID_W-1:0]           s_rx_uid,
    input  wire [CH_W-1:0]            s_rx_channel,
    input  wire                       s_rx_last,
    input  wire                       s_parse_valid,
    output wire                       s_parse_ready,
    input  wire [LEN_W-1:0]           s_parse_len,
    input  wire [UID_W-1:0]           s_parse_uid,
    input  wire [CH_W-1:0]            s_parse_channel,
    input  wire                       s_parse_last,
    output wire                       m_mem_valid,
    input  wire                       m_mem_ready,
    output wire [DRBB_ADDR_W-1:0]     m_mem_addr,
    output wire [LEN_W-1:0]           m_mem_len,
    output wire [UID_W-1:0]           m_mem_uid,
    output wire [CH_W-1:0]            m_mem_channel,
    output wire [2:0]                 m_mem_op,
    output wire [STATUS_W-1:0]        status_o
);

    localparam [4:0] SLOT_COUNT = 5'd16;

    reg [1:0] rst_sync;
    wire      rst_n_sync;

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

    reg [SLOT_COUNT-1:0] slot_valid;
    reg [CH_W-1:0]       slot_ch    [0:SLOT_COUNT-1];
    reg [UID_W-1:0]      slot_uid   [0:SLOT_COUNT-1];
    reg [LEN_W-1:0]      slot_len   [0:SLOT_COUNT-1];
    reg [DRBB_ADDR_W-1:0] slot_base [0:SLOT_COUNT-1];
    reg [LEN_W-1:0]      slot_beat  [0:SLOT_COUNT-1];
    reg                  slot_parse_seen [0:SLOT_COUNT-1];
    reg                  slot_error      [0:SLOT_COUNT-1];


    reg        rx_hit;
    reg [4:0]  rx_hit_idx;
    reg [4:0]  rx_free_idx;
    integer    i;

    always @(*) begin
        rx_hit      = 1'b0;
        rx_hit_idx  = 5'd0;
        rx_free_idx = SLOT_COUNT;
        for (i = 0; i < SLOT_COUNT; i = i + 1) begin
            if (slot_valid[i] && (slot_ch[i] == s_rx_channel) &&
                (slot_uid[i] == s_rx_uid)) begin
                rx_hit     = 1'b1;
                rx_hit_idx = i[4:0];
            end
            if (!slot_valid[i] && (rx_free_idx == SLOT_COUNT))
                rx_free_idx = i[4:0];
        end
    end


    reg        parse_hit;
    reg [4:0]  parse_hit_idx;
    reg [4:0]  parse_free_idx;
    integer    j;

    always @(*) begin
        parse_hit      = 1'b0;
        parse_hit_idx  = 5'd0;
        parse_free_idx = SLOT_COUNT;
        for (j = 0; j < SLOT_COUNT; j = j + 1) begin
            if (slot_valid[j] && (slot_ch[j] == s_parse_channel) &&
                (slot_uid[j] == s_parse_uid)) begin
                parse_hit     = 1'b1;
                parse_hit_idx = j[4:0];
            end
            if (!slot_valid[j] && (parse_free_idx == SLOT_COUNT))
                parse_free_idx = j[4:0];
        end
    end


    reg uid_dup;
    integer k;
    always @(*) begin
        uid_dup = 1'b0;
        for (k = 0; k < SLOT_COUNT; k = k + 1) begin
            if (slot_valid[k] && (slot_uid[k] == s_rx_uid) &&
                (slot_ch[k] != s_rx_channel))
                uid_dup = 1'b1;
        end
    end

    wire rx_can    = rx_hit || (rx_free_idx != SLOT_COUNT);
    wire parse_can = parse_hit || (parse_free_idx != SLOT_COUNT);
    wire rx_fire   = s_rx_valid && s_rx_ready;
    wire parse_fire = s_parse_valid && s_parse_ready;


    wire parse_block = rx_fire && !rx_hit && !parse_hit;
    assign s_rx_ready    = !flush && rx_can && m_mem_ready && !uid_dup;
    assign s_parse_ready = !flush && parse_can && !parse_block;

    assign m_mem_valid   = !flush && s_rx_valid && rx_can && !uid_dup;
    assign m_mem_op      = 3'd1;
    assign m_mem_channel = rx_hit ? slot_ch[rx_hit_idx[3:0]] : s_rx_channel;
    assign m_mem_uid     = rx_hit ? slot_uid[rx_hit_idx[3:0]] : s_rx_uid;
    assign m_mem_len     = (s_rx_len != {LEN_W{1'b0}}) ? s_rx_len :
                           (rx_hit ? slot_len[rx_hit_idx[3:0]] : s_rx_len);
    assign m_mem_addr    = (rx_hit ? slot_base[rx_hit_idx[3:0]] :
                            {14'b0, s_rx_uid, s_rx_channel}) +
                           {10'b0, (rx_hit ? slot_beat[rx_hit_idx[3:0]] :
                                     {LEN_W{1'b0}}), 6'b0};

    reg [STATUS_W-1:0] status_ff;
    assign status_o = status_ff;

    integer s;

    always @(posedge clk) begin
        if (!rst_n_sync) begin
            slot_valid      <= 16'd0;
            status_ff       <= {STATUS_W{1'b0}};
            for (s = 0; s < SLOT_COUNT; s = s + 1) begin
                slot_ch[s]        <= {CH_W{1'b0}};
                slot_uid[s]       <= {UID_W{1'b0}};
                slot_len[s]       <= {LEN_W{1'b0}};
                slot_base[s]      <= {DRBB_ADDR_W{1'b0}};
                slot_beat[s]      <= {LEN_W{1'b0}};
                slot_parse_seen[s] <= 1'b0;
                slot_error[s]     <= 1'b0;
            end
        end else if (flush) begin
            slot_valid <= 16'd0;
            status_ff  <= {STATUS_W{1'b0}};
        end else begin
            if (s_rx_valid && !rx_can)
                status_ff <= {1'b1, 4'd2, {(STATUS_W-5){1'b0}}};
            if (s_parse_valid && !parse_can)
                status_ff <= {1'b1, 4'd2, {(STATUS_W-5){1'b0}}};
            if (s_rx_valid && uid_dup)
                status_ff <= {1'b1, 4'd1, {(STATUS_W-5){1'b0}}};

            if (rx_fire) begin
                if (rx_hit) begin
                    slot_len[rx_hit_idx[3:0]] <= (s_rx_len != {LEN_W{1'b0}}) ?
                                                  s_rx_len :
                                                  slot_len[rx_hit_idx[3:0]];
                    slot_beat[rx_hit_idx[3:0]] <= slot_beat[rx_hit_idx[3:0]] +
                                                  {{(LEN_W-1){1'b0}}, 1'b1};
                    if (s_rx_last)
                        slot_valid[rx_hit_idx[3:0]] <= 1'b0;
                end else begin
                    slot_valid[rx_free_idx[3:0]]  <= 1'b1;
                    slot_ch[rx_free_idx[3:0]]     <= s_rx_channel;
                    slot_uid[rx_free_idx[3:0]]    <= s_rx_uid;
                    slot_len[rx_free_idx[3:0]]    <= s_rx_len;
                    slot_base[rx_free_idx[3:0]]   <= {14'b0, s_rx_uid, s_rx_channel};
                    slot_beat[rx_free_idx[3:0]]   <= {{(LEN_W-1){1'b0}}, 1'b1};
                    slot_parse_seen[rx_free_idx[3:0]] <= 1'b0;
                    slot_error[rx_free_idx[3:0]]  <= 1'b0;
                    if (s_rx_last)
                        slot_valid[rx_free_idx[3:0]] <= 1'b0;
                end
            end

            if (parse_fire) begin
                if (parse_hit) begin
                    slot_len[parse_hit_idx[3:0]] <= s_parse_len;
                    slot_parse_seen[parse_hit_idx[3:0]] <= 1'b1;
                end else begin
                    slot_valid[parse_free_idx[3:0]] <= 1'b1;
                    slot_ch[parse_free_idx[3:0]]    <= s_parse_channel;
                    slot_uid[parse_free_idx[3:0]]   <= s_parse_uid;
                    slot_len[parse_free_idx[3:0]]   <= s_parse_len;
                    slot_base[parse_free_idx[3:0]]  <= {14'b0, s_parse_uid,
                                                        s_parse_channel};
                    slot_beat[parse_free_idx[3:0]]  <= {LEN_W{1'b0}};
                    slot_parse_seen[parse_free_idx[3:0]] <= 1'b1;
                    slot_error[parse_free_idx[3:0]] <= 1'b0;
                end
            end
        end
    end


endmodule
