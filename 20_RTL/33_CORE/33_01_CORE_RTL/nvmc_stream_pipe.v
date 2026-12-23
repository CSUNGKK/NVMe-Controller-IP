`timescale 1ns/1ps








module nvmc_stream_pipe #(
    parameter DATA_W   = 512,
    parameter UID_W    = 16,
    parameter SEG_LEN  = 4096,
    parameter OFFSET_W = 6,
    parameter STATUS_W = 12,
    parameter RS_LV    = 0
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  s_media_tvalid,
    output wire                  s_media_tready,
    input  wire [DATA_W-1:0]     s_media_tdata,
    input  wire                  s_media_tlast,
    input  wire [UID_W-1:0]      s_media_tuser,
    input  wire [OFFSET_W-1:0]   s_media_toffset,
    input  wire                  s_media_tdir,
    output wire                  m_axis_tvalid,
    input  wire                  m_axis_tready,
    output wire [DATA_W-1:0]     m_axis_tdata,
    output wire                  m_axis_tlast,
    output wire [UID_W-1:0]      m_axis_tuser,
    input  wire                  status_clr,
    output wire [STATUS_W-1:0]   status_o
);

    localparam integer BEAT_BYTES    = DATA_W / 8;
    localparam integer BEATS_PER_SEG = SEG_LEN / BEAT_BYTES;
    localparam integer BEAT_CNT_W    = (BEATS_PER_SEG <= 1) ? 1 : $clog2(BEATS_PER_SEG);
    localparam integer SLOT_NUM      = 4;

    localparam [BEAT_CNT_W-1:0] ONE_BEAT     = {{(BEAT_CNT_W-1){1'b0}}, 1'b1};
    localparam integer          LAST_IN_BEAT_INT = BEATS_PER_SEG - 1;
    localparam [BEAT_CNT_W-1:0] LAST_IN_BEAT = LAST_IN_BEAT_INT[BEAT_CNT_W-1:0];
    localparam [BEAT_CNT_W:0]   INIT_NBEATS  = {{BEAT_CNT_W{1'b0}}, 1'b1};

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

    reg [DATA_W-1:0]   seg_mem [0:SLOT_NUM-1][0:BEATS_PER_SEG-1];
    reg [SLOT_NUM-1:0] slot_busy;
    reg [SLOT_NUM-1:0] slot_ready;
    reg [UID_W-1:0]    slot_uid [0:SLOT_NUM-1];
    reg [BEAT_CNT_W:0] slot_nbeats [0:SLOT_NUM-1];

    reg [1:0]            in_slot;
    reg [BEAT_CNT_W-1:0] in_beat;
    reg                  in_active;
    reg [UID_W-1:0]      in_uid;

    reg                  out_active;
    reg [1:0]            out_slot;
    reg [BEAT_CNT_W-1:0] out_beat;

    reg                  status_valid_ff;
    reg [3:0]            error_code_ff;
    reg                  halt_ff;

    wire [DATA_W-1:0] first_aligned;

    assign first_aligned = s_media_tdir ? (s_media_tdata >> (s_media_toffset * 8))
                                        : (s_media_tdata << (s_media_toffset * 8));

    wire        alloc_valid;
    wire [1:0]  alloc_slot;

    assign alloc_valid = (!slot_busy[0] && !slot_ready[0]) ||
                         (!slot_busy[1] && !slot_ready[1]) ||
                         (!slot_busy[2] && !slot_ready[2]) ||
                         (!slot_busy[3] && !slot_ready[3]);

    assign alloc_slot = (!slot_busy[0] && !slot_ready[0]) ? 2'd0 :
                        (!slot_busy[1] && !slot_ready[1]) ? 2'd1 :
                        (!slot_busy[2] && !slot_ready[2]) ? 2'd2 : 2'd3;

    assign s_media_tready = rst_n_sync && !halt_ff && (in_active || alloc_valid);
    assign m_axis_tvalid  = out_active;
    assign m_axis_tdata   = seg_mem[out_slot][out_beat];
    assign m_axis_tuser   = slot_uid[out_slot];
    assign m_axis_tlast   = out_active && (slot_nbeats[out_slot] != 0) &&
                            ({1'b0, out_beat} == (slot_nbeats[out_slot] - 1'b1));

    assign status_o = {status_valid_ff, error_code_ff,
                       {(STATUS_W-5){1'b0}}};

    always @(posedge clk) begin
        if (!rst_n_sync) begin
            slot_busy        <= {SLOT_NUM{1'b0}};
            slot_ready       <= {SLOT_NUM{1'b0}};
            in_slot          <= 2'd0;
            in_beat          <= {BEAT_CNT_W{1'b0}};
            in_active        <= 1'b0;
            in_uid           <= {UID_W{1'b0}};
            out_active       <= 1'b0;
            out_slot         <= 2'd0;
            out_beat         <= {BEAT_CNT_W{1'b0}};
            status_valid_ff  <= 1'b0;
            error_code_ff    <= 4'd0;
            halt_ff          <= 1'b0;
        end else if (status_clr) begin
            slot_busy        <= {SLOT_NUM{1'b0}};
            slot_ready       <= {SLOT_NUM{1'b0}};
            in_active        <= 1'b0;
            in_beat          <= {BEAT_CNT_W{1'b0}};
            out_active       <= 1'b0;
            out_beat         <= {BEAT_CNT_W{1'b0}};
            status_valid_ff  <= 1'b0;
            error_code_ff    <= 4'd0;
            halt_ff          <= 1'b0;
        end else begin
            if (s_media_tvalid && s_media_tready) begin
                if (in_active) begin
                    if (s_media_tuser != in_uid) begin
                        halt_ff         <= 1'b1;
                        status_valid_ff <= 1'b1;
                        error_code_ff   <= 4'd1;
                        in_active       <= 1'b0;
                    end else begin
                        seg_mem[in_slot][in_beat] <= s_media_tdata;

                        if (s_media_tlast || (in_beat == LAST_IN_BEAT)) begin
                            slot_nbeats[in_slot] <= {1'b0, in_beat} + INIT_NBEATS;
                            slot_busy[in_slot]   <= 1'b0;
                            slot_ready[in_slot]  <= 1'b1;
                            in_active            <= 1'b0;
                            in_beat              <= {BEAT_CNT_W{1'b0}};
                        end else begin
                            in_beat <= in_beat + 1'b1;
                        end
                    end
                end else if (!halt_ff) begin
                    seg_mem[alloc_slot][0] <= first_aligned;
                    slot_uid[alloc_slot]   <= s_media_tuser;
                    slot_busy[alloc_slot]  <= 1'b1;
                    in_slot                <= alloc_slot;
                    in_uid                 <= s_media_tuser;
                    in_active              <= 1'b1;

                    if (s_media_tlast || (BEATS_PER_SEG == 1)) begin
                        slot_nbeats[alloc_slot] <= INIT_NBEATS;
                        slot_busy[alloc_slot]   <= 1'b0;
                        slot_ready[alloc_slot]  <= 1'b1;
                        in_active               <= 1'b0;
                        in_beat                 <= {BEAT_CNT_W{1'b0}};
                    end else begin
                        in_beat <= ONE_BEAT;
                    end
                end
            end

            if (!out_active) begin
                if (slot_ready[0]) begin
                    out_slot   <= 2'd0;
                    out_beat   <= {BEAT_CNT_W{1'b0}};
                    out_active <= 1'b1;
                end else if (slot_ready[1]) begin
                    out_slot   <= 2'd1;
                    out_beat   <= {BEAT_CNT_W{1'b0}};
                    out_active <= 1'b1;
                end else if (slot_ready[2]) begin
                    out_slot   <= 2'd2;
                    out_beat   <= {BEAT_CNT_W{1'b0}};
                    out_active <= 1'b1;
                end else if (slot_ready[3]) begin
                    out_slot   <= 2'd3;
                    out_beat   <= {BEAT_CNT_W{1'b0}};
                    out_active <= 1'b1;
                end
            end else if (m_axis_tready) begin
                if ({1'b0, out_beat} == (slot_nbeats[out_slot] - 1'b1)) begin
                    slot_ready[out_slot] <= 1'b0;
                    out_active           <= 1'b0;
                    out_beat             <= {BEAT_CNT_W{1'b0}};
                end else begin
                    out_beat <= out_beat + 1'b1;
                end
            end
        end
    end

endmodule
