`timescale 1ns/1ps

module nvmc_dma_addr_engine #(
    parameter ADDR_W = 64,
    parameter LEN_W  = 16,
    parameter TAG_W  = 8,
    parameter PAGE_W = 12
) (
    input  wire                 clk,
    input  wire                 rst_n,

    input  wire                 s_cmd_valid,
    output wire                 s_cmd_ready,
    input  wire                 s_cmd_dir,
    input  wire [ADDR_W-1:0]    s_cmd_base,
    input  wire [ADDR_W-1:0]    s_cmd_offset,
    input  wire [LEN_W-1:0]     s_cmd_len,
    input  wire [TAG_W-1:0]     s_cmd_tag,

    output wire                 m_req_valid,
    input  wire                 m_req_ready,
    output wire [ADDR_W-1:0]    m_req_addr,
    output wire [LEN_W-1:0]     m_req_len,
    output wire                 m_req_last,
    output wire                 m_req_dir,
    output wire [TAG_W-1:0]     m_req_tag,
    output wire [7:0]           status_o
);

    localparam [LEN_W-1:0] PAGE_SIZE = {{(LEN_W-PAGE_W-1){1'b0}}, 1'b1, {PAGE_W{1'b0}}};

    reg  [ADDR_W-1:0]   addr_ff;
    reg  [LEN_W-1:0]    remain_ff;
    reg  [TAG_W-1:0]    tag_ff;
    reg                 dir_ff;
    reg                 active;
    reg                 err_sticky;

    wire [PAGE_W-1:0]   addr_offset;
    wire [LEN_W-1:0]    page_space;
    wire [LEN_W-1:0]    chunk_len;
    wire                req_fire;
    wire                cmd_fire;

    assign addr_offset = addr_ff[PAGE_W-1:0];
    assign page_space  = PAGE_SIZE - {{(LEN_W-PAGE_W){1'b0}}, addr_offset};
    assign chunk_len   = (remain_ff <= page_space) ? remain_ff : page_space;

    assign s_cmd_ready  = !active;
    assign m_req_valid  = active && (remain_ff != {LEN_W{1'b0}});
    assign m_req_addr   = addr_ff;
    assign m_req_len    = chunk_len;
    assign m_req_last   = (remain_ff <= page_space);
    assign m_req_dir    = dir_ff;
    assign m_req_tag    = tag_ff;
    assign status_o     = {7'b0, err_sticky};

    assign req_fire     = m_req_valid && m_req_ready;
    assign cmd_fire     = s_cmd_valid && s_cmd_ready;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            addr_ff    <= {ADDR_W{1'b0}};
            remain_ff  <= {LEN_W{1'b0}};
            tag_ff     <= {TAG_W{1'b0}};
            dir_ff     <= 1'b0;
            active     <= 1'b0;
            err_sticky <= 1'b0;
        end else begin
            if (cmd_fire) begin
                addr_ff   <= s_cmd_base + s_cmd_offset;
                remain_ff <= s_cmd_len;
                tag_ff    <= s_cmd_tag;
                dir_ff    <= s_cmd_dir;
                active    <= (s_cmd_len != {LEN_W{1'b0}});
                if (s_cmd_len == {LEN_W{1'b0}})
                    err_sticky <= 1'b1;
            end else if (req_fire) begin
                addr_ff   <= addr_ff + {{(ADDR_W-LEN_W){1'b0}}, chunk_len};
                remain_ff <= remain_ff - chunk_len;
                if (remain_ff <= page_space)
                    active <= 1'b0;
            end
        end
    end

endmodule
