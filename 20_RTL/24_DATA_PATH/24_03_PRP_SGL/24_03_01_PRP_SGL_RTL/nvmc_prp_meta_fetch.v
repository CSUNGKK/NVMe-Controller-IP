`timescale 1ns/1ps

module nvmc_prp_meta_fetch #(
    parameter ADDR_W = 64,
    parameter DATA_W = 128,
    parameter TAG_W  = 8,
    parameter BEAT_W = 8
) (
    input  wire                 clk,
    input  wire                 rst_n,

    input  wire                 s_req_valid,
    output wire                 s_req_ready,
    input  wire [ADDR_W-1:0]    s_req_addr,
    input  wire [BEAT_W-1:0]    s_req_beats,
    input  wire [TAG_W-1:0]     s_req_tag,

    output wire                 m_mem_valid,
    input  wire                 m_mem_ready,
    output wire [ADDR_W-1:0]    m_mem_addr,

    input  wire                 s_mem_valid,
    output wire                 s_mem_ready,
    input  wire [DATA_W-1:0]    s_mem_data,
    input  wire [1:0]           s_mem_resp,

    output wire                 m_meta_valid,
    input  wire                 m_meta_ready,
    output wire [DATA_W-1:0]    m_meta_data,
    output wire [TAG_W-1:0]     m_meta_tag,
    output wire                 m_meta_last,
    output wire [7:0]           status_o
);

    localparam [1:0] ST_IDLE = 2'd0;
    localparam [1:0] ST_REQ  = 2'd1;
    localparam [1:0] ST_WAIT = 2'd2;
    localparam [1:0] ST_OUT  = 2'd3;

    reg  [1:0]              state;
    reg  [ADDR_W-1:0]       addr_ff;
    reg  [BEAT_W-1:0]       beats_ff;
    reg  [BEAT_W-1:0]       beat_cnt;
    reg  [TAG_W-1:0]        tag_ff;
    reg                     meta_valid_ff;
    reg  [DATA_W-1:0]       meta_data_ff;
    reg  [TAG_W-1:0]        meta_tag_ff;
    reg                     meta_last_ff;
    reg                     err_sticky;

    wire [BEAT_W-1:0]       beats_use;
    wire                    mem_fire;
    wire                    meta_fire;
    wire                    resp_err;

    assign beats_use    = (s_req_beats == {BEAT_W{1'b0}}) ? {{(BEAT_W-1){1'b0}}, 1'b1}
                                                         : s_req_beats;
    assign s_req_ready  = (state == ST_IDLE);
    assign m_mem_valid  = (state == ST_REQ) && !meta_valid_ff;
    assign m_mem_addr   = addr_ff;
    assign s_mem_ready  = (state == ST_WAIT) && !meta_valid_ff;
    assign m_meta_valid = meta_valid_ff;
    assign m_meta_data  = meta_data_ff;
    assign m_meta_tag   = meta_tag_ff;
    assign m_meta_last  = meta_last_ff;
    assign status_o     = {7'b0, err_sticky};

    assign mem_fire     = m_mem_valid && m_mem_ready;
    assign meta_fire    = meta_valid_ff && m_meta_ready;
    assign resp_err     = (s_mem_resp != 2'b00);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state         <= ST_IDLE;
            addr_ff       <= {ADDR_W{1'b0}};
            beats_ff      <= {BEAT_W{1'b0}};
            beat_cnt      <= {BEAT_W{1'b0}};
            tag_ff        <= {TAG_W{1'b0}};
            meta_valid_ff <= 1'b0;
            meta_data_ff  <= {DATA_W{1'b0}};
            meta_tag_ff   <= {TAG_W{1'b0}};
            meta_last_ff  <= 1'b0;
            err_sticky    <= 1'b0;
        end else begin
            case (state)
                ST_IDLE: begin
                    if (s_req_valid && s_req_ready) begin
                        addr_ff    <= s_req_addr;
                        beats_ff   <= beats_use;
                        beat_cnt   <= {BEAT_W{1'b0}};
                        tag_ff     <= s_req_tag;
                        state      <= ST_REQ;
                    end
                end
                ST_REQ: begin
                    if (mem_fire) begin
                        addr_ff  <= addr_ff + (DATA_W/8);
                        beat_cnt <= beat_cnt + {{(BEAT_W-1){1'b0}}, 1'b1};
                        state    <= ST_WAIT;
                    end
                end
                ST_WAIT: begin
                    if (s_mem_valid && s_mem_ready) begin
                        meta_valid_ff <= 1'b1;
                        meta_data_ff  <= s_mem_data;
                        meta_tag_ff   <= tag_ff;
                        meta_last_ff  <= (beat_cnt == beats_ff);
                        if (resp_err)
                            err_sticky <= 1'b1;
                        state         <= ST_OUT;
                    end
                end
                ST_OUT: begin
                    if (meta_fire) begin
                        meta_valid_ff <= 1'b0;
                        if (meta_last_ff)
                            state <= ST_IDLE;
                        else
                            state <= ST_REQ;
                    end
                end
                default: state <= ST_IDLE;
            endcase
        end
    end

endmodule
