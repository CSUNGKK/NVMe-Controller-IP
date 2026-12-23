`timescale 1ns/1ps









module nvmc_queue_engine #(
    parameter DATA_W      = 512,
    parameter UID_W       = 16,
    parameter CH_W        = 2,
    parameter AXI_DATA_W  = 128,
    parameter AXI_ADDR_W  = 64,
    parameter AXI_ID_W    = 12,
    parameter QUEUE_DEPTH = 16,
    parameter STATUS_W    = 12,
    parameter RS_LV       = 0
) (
    input  wire                    clk,
    input  wire                    rst_n,
    input  wire                    s_cq_valid,
    output wire                    s_cq_ready,
    input  wire [DATA_W-1:0]       s_cq_data,
    input  wire [UID_W-1:0]        s_cq_uid,
    input  wire [CH_W-1:0]         s_cq_channel,
    input  wire [AXI_ADDR_W-1:0]   s_cq_addr,
    input  wire [AXI_ID_W-1:0]     s_cq_id,
    input  wire                    s_cq_last,
    input  wire                    s_flush,
    output wire                    m_axi_valid,
    input  wire                    m_axi_ready,
    output wire [AXI_DATA_W-1:0]   m_axi_data,
    output wire [AXI_ADDR_W-1:0]   m_axi_addr,
    output wire [AXI_ID_W-1:0]     m_axi_id,
    output wire                    m_axi_last,
    output wire [STATUS_W-1:0]     status_o
);


    localparam integer PTR_W          = $clog2(QUEUE_DEPTH) + 1;
    localparam integer ADDR_W         = $clog2(QUEUE_DEPTH);
    localparam integer BEATS_PER_ENTRY = DATA_W / AXI_DATA_W;
    localparam integer BEAT_SEL_W     = $clog2(BEATS_PER_ENTRY);
    localparam integer          LAST_BEAT_INT = BEATS_PER_ENTRY - 1;
    localparam [BEAT_SEL_W-1:0] LAST_BEAT = LAST_BEAT_INT[BEAT_SEL_W-1:0];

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

    reg [DATA_W-1:0]          queue_mem  [0:QUEUE_DEPTH-1];
    reg [AXI_ADDR_W-1:0]      queue_addr [0:QUEUE_DEPTH-1];
    reg [AXI_ID_W-1:0]        queue_id   [0:QUEUE_DEPTH-1];
    reg                       queue_last [0:QUEUE_DEPTH-1];

    reg [PTR_W-1:0]           wr_ptr_bin;
    reg [PTR_W-1:0]           wr_ptr_gray;
    reg [PTR_W-1:0]           rd_ptr_bin;
    reg [PTR_W-1:0]           rd_ptr_gray;
    reg [PTR_W-1:0]           count;

    reg [DATA_W-1:0]          rd_data_ff;
    reg [AXI_ADDR_W-1:0]      rd_addr_ff;
    reg [AXI_ID_W-1:0]        rd_id_ff;
    reg                       rd_last_ff;

    reg                       out_active;
    reg [BEAT_SEL_W-1:0]      beat_sel;

    reg [PTR_W-1:0]           pkt_len_cnt;

    reg                       flush_pending_ff;
    reg                       status_valid_ff;
    reg [3:0]                 error_code_ff;
    reg                       error_active_ff;

    wire [PTR_W-1:0]          wr_ptr_bin_nxt;
    wire [PTR_W-1:0]          rd_ptr_bin_nxt;

    assign wr_ptr_bin_nxt = wr_ptr_bin + 1'b1;
    assign rd_ptr_bin_nxt = rd_ptr_bin + 1'b1;

    wire full;
    wire empty;

    assign full  = (count == QUEUE_DEPTH);
    assign empty = (wr_ptr_gray == rd_ptr_gray);

    wire invalid_uid;
    assign invalid_uid = (s_cq_uid == {UID_W{1'b1}});

    assign s_cq_ready = rst_n_sync && !full && !flush_pending_ff && !error_active_ff;

    wire wr_en;
    assign wr_en = s_cq_valid && s_cq_ready && !invalid_uid;

    wire rd_en;
    assign rd_en = !out_active && !empty && !flush_pending_ff;

    wire dec_en;
    assign dec_en = out_active && m_axi_ready && (beat_sel == LAST_BEAT);

    reg [AXI_DATA_W-1:0] m_axi_data_mux;
    always @(*) begin
        m_axi_data_mux = {AXI_DATA_W{1'b0}};
        case (beat_sel)
            2'd0: m_axi_data_mux = rd_data_ff[AXI_DATA_W-1:0];
            2'd1: m_axi_data_mux = rd_data_ff[(2*AXI_DATA_W)-1:AXI_DATA_W];
            2'd2: m_axi_data_mux = rd_data_ff[(3*AXI_DATA_W)-1:(2*AXI_DATA_W)];
            default: m_axi_data_mux = rd_data_ff[(4*AXI_DATA_W)-1:(3*AXI_DATA_W)];
        endcase
    end

    reg [AXI_ADDR_W-1:0] m_axi_addr_mux;
    always @(*) begin
        m_axi_addr_mux = {AXI_ADDR_W{1'b0}};
        case (beat_sel)
            2'd0: m_axi_addr_mux = {AXI_ADDR_W{1'b0}};
            2'd1: m_axi_addr_mux = AXI_DATA_W/8;
            2'd2: m_axi_addr_mux = (2*AXI_DATA_W)/8;
            default: m_axi_addr_mux = (3*AXI_DATA_W)/8;
        endcase
    end

    assign m_axi_valid = out_active;
    assign m_axi_data  = m_axi_data_mux;
    assign m_axi_addr  = rd_addr_ff + m_axi_addr_mux;
    assign m_axi_id    = rd_id_ff;
    assign m_axi_last  = out_active && rd_last_ff && (beat_sel == LAST_BEAT);

    assign status_o = {status_valid_ff, error_code_ff,
                       {(STATUS_W-5){1'b0}}};

    always @(posedge clk) begin
        if (!rst_n_sync) begin
            wr_ptr_bin        <= {PTR_W{1'b0}};
            wr_ptr_gray       <= {PTR_W{1'b0}};
            rd_ptr_bin        <= {PTR_W{1'b0}};
            rd_ptr_gray       <= {PTR_W{1'b0}};
            count             <= {PTR_W{1'b0}};
            rd_data_ff        <= {DATA_W{1'b0}};
            rd_addr_ff        <= {AXI_ADDR_W{1'b0}};
            rd_id_ff          <= {AXI_ID_W{1'b0}};
            rd_last_ff        <= 1'b0;
            out_active        <= 1'b0;
            beat_sel          <= {BEAT_SEL_W{1'b0}};
            pkt_len_cnt       <= {PTR_W{1'b0}};
            flush_pending_ff  <= 1'b0;
            status_valid_ff   <= 1'b0;
            error_code_ff     <= 4'd0;
            error_active_ff   <= 1'b0;
        end else begin
            if (s_flush) begin
                flush_pending_ff <= 1'b1;
            end

            if (flush_pending_ff && !out_active) begin
                wr_ptr_bin       <= rd_ptr_bin;
                wr_ptr_gray      <= rd_ptr_gray;
                count            <= {PTR_W{1'b0}};
                pkt_len_cnt      <= {PTR_W{1'b0}};
                flush_pending_ff <= 1'b0;
                status_valid_ff  <= 1'b0;
                error_code_ff    <= 4'd0;
                error_active_ff  <= 1'b0;
            end else begin
                if (s_cq_valid && full) begin
                    status_valid_ff <= 1'b1;
                    error_code_ff   <= 4'd1;
                end

                if (s_cq_valid && s_cq_ready && invalid_uid) begin
                    status_valid_ff <= 1'b1;
                    error_code_ff   <= 4'd3;
                    error_active_ff <= 1'b1;
                end

                if (wr_en && !s_cq_last &&
                    (pkt_len_cnt == (QUEUE_DEPTH - 1))) begin
                    status_valid_ff <= 1'b1;
                    error_code_ff   <= 4'd2;
                    error_active_ff <= 1'b1;
                end

                if (wr_en) begin
                    queue_mem[wr_ptr_bin[ADDR_W-1:0]]  <= s_cq_data;
                    queue_addr[wr_ptr_bin[ADDR_W-1:0]] <= s_cq_addr;
                    queue_id[wr_ptr_bin[ADDR_W-1:0]]   <= s_cq_id;
                    queue_last[wr_ptr_bin[ADDR_W-1:0]] <= s_cq_last;

                    wr_ptr_bin  <= wr_ptr_bin_nxt;
                    wr_ptr_gray <= wr_ptr_bin_nxt ^ (wr_ptr_bin_nxt >> 1);

                    if (s_cq_last) begin
                        pkt_len_cnt <= {PTR_W{1'b0}};
                    end else begin
                        pkt_len_cnt <= pkt_len_cnt + 1'b1;
                    end
                end

                if (rd_en) begin
                    rd_ptr_bin  <= rd_ptr_bin_nxt;
                    rd_ptr_gray <= rd_ptr_bin_nxt ^ (rd_ptr_bin_nxt >> 1);

                    if (wr_en &&
                        (wr_ptr_bin[ADDR_W-1:0] == rd_ptr_bin[ADDR_W-1:0])) begin
                        rd_data_ff <= s_cq_data;
                        rd_addr_ff <= s_cq_addr;
                        rd_id_ff   <= s_cq_id;
                        rd_last_ff <= s_cq_last;
                    end else begin
                        rd_data_ff <= queue_mem[rd_ptr_bin[ADDR_W-1:0]];
                        rd_addr_ff <= queue_addr[rd_ptr_bin[ADDR_W-1:0]];
                        rd_id_ff   <= queue_id[rd_ptr_bin[ADDR_W-1:0]];
                        rd_last_ff <= queue_last[rd_ptr_bin[ADDR_W-1:0]];
                    end

                    beat_sel   <= {BEAT_SEL_W{1'b0}};
                    out_active <= 1'b1;
                end else if (out_active && m_axi_ready) begin
                    if (beat_sel == LAST_BEAT) begin
                        out_active <= 1'b0;
                        beat_sel   <= {BEAT_SEL_W{1'b0}};
                    end else begin
                        beat_sel <= beat_sel + 1'b1;
                    end
                end

                if (wr_en && dec_en) begin
                    count <= count;
                end else if (wr_en) begin
                    count <= count + 1'b1;
                end else if (dec_en) begin
                    count <= count - 1'b1;
                end
            end
        end
    end

endmodule
