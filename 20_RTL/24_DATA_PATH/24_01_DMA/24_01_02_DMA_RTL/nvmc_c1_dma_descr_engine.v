`timescale 1ns/1ps

module nvmc_c1_dma_descr_engine #(
    parameter ADDR_W  = 64,
    parameter LEN_W   = 16,
    parameter FLAG_W  = 8,
    parameter TAG_W   = 8,
    parameter DEPTH   = 4,
    parameter PTR_W   = 2,
    parameter CNT_W   = 3
) (
    input  wire                 clk,
    input  wire                 rst_n,

    input  wire                 s_desc_valid,
    output wire                 s_desc_ready,
    input  wire [ADDR_W-1:0]    s_desc_addr,
    input  wire [LEN_W-1:0]     s_desc_len,
    input  wire [FLAG_W-1:0]    s_desc_flags,
    input  wire [TAG_W-1:0]     s_desc_tag,

    output wire                 m_desc_valid,
    input  wire                 m_desc_ready,
    output wire [ADDR_W-1:0]    m_desc_addr,
    output wire [LEN_W-1:0]     m_desc_len,
    output wire [FLAG_W-1:0]    m_desc_flags,
    output wire [TAG_W-1:0]     m_desc_tag,
    output wire                 m_desc_first,
    output wire                 m_desc_last,
    output wire [7:0]           status_o
);

    reg  [ADDR_W-1:0]   mem_addr  [0:DEPTH-1];
    reg  [LEN_W-1:0]    mem_len   [0:DEPTH-1];
    reg  [FLAG_W-1:0]   mem_flags [0:DEPTH-1];
    reg  [TAG_W-1:0]    mem_tag   [0:DEPTH-1];

    reg  [PTR_W-1:0]    wr_ptr;
    reg  [PTR_W-1:0]    rd_ptr;
    reg  [CNT_W-1:0]    count;
    reg                 first_desc;
    reg                 err_sticky;

    wire                push;
    wire                pop;
    wire [PTR_W-1:0]    wr_ptr_nxt;
    wire [PTR_W-1:0]    rd_ptr_nxt;

    assign s_desc_ready  = (count < DEPTH);
    assign m_desc_valid  = (count != {CNT_W{1'b0}});
    assign m_desc_addr   = mem_addr[rd_ptr];
    assign m_desc_len    = mem_len[rd_ptr];
    assign m_desc_flags  = mem_flags[rd_ptr];
    assign m_desc_tag    = mem_tag[rd_ptr];
    assign m_desc_first  = first_desc;
    assign m_desc_last   = ((count == {{(CNT_W-1){1'b0}}, 1'b1}) && m_desc_valid);
    assign status_o      = {7'b0, err_sticky};

    assign push          = s_desc_valid && s_desc_ready;
    assign pop           = m_desc_valid && m_desc_ready;
    assign wr_ptr_nxt    = (wr_ptr == {PTR_W{1'b1}}) ? {PTR_W{1'b0}} : wr_ptr + {{(PTR_W-1){1'b0}}, 1'b1};
    assign rd_ptr_nxt    = (rd_ptr == {PTR_W{1'b1}}) ? {PTR_W{1'b0}} : rd_ptr + {{(PTR_W-1){1'b0}}, 1'b1};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr      <= {PTR_W{1'b0}};
            rd_ptr      <= {PTR_W{1'b0}};
            count       <= {CNT_W{1'b0}};
            first_desc  <= 1'b0;
            err_sticky  <= 1'b0;
        end else begin
            if (push) begin
                mem_addr[wr_ptr]  <= s_desc_addr;
                mem_len[wr_ptr]   <= s_desc_len;
                mem_flags[wr_ptr] <= s_desc_flags;
                mem_tag[wr_ptr]   <= s_desc_tag;
                wr_ptr            <= wr_ptr_nxt;
                if (count == {CNT_W{1'b0}})
                    first_desc <= 1'b1;
                if (s_desc_len == {LEN_W{1'b0}})
                    err_sticky <= 1'b1;
            end

            if (pop) begin
                rd_ptr      <= rd_ptr_nxt;
                first_desc  <= 1'b0;
            end

            if (push && !pop)
                count <= count + {{(CNT_W-1){1'b0}}, 1'b1};
            else if (!push && pop)
                count <= count - {{(CNT_W-1){1'b0}}, 1'b1};
        end
    end

endmodule
