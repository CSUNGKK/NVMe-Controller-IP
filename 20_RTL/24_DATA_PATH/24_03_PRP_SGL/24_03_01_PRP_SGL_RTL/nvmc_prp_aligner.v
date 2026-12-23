`timescale 1ns/1ps

module nvmc_prp_aligner #(
    parameter ADDR_W = 64,
    parameter LEN_W  = 16,
    parameter TAG_W  = 8,
    parameter PAGE_W = 12
) (
    input  wire                 clk,
    input  wire                 rst_n,

    input  wire                 s_valid,
    output wire                 s_ready,
    input  wire [ADDR_W-1:0]    s_addr,
    input  wire [LEN_W-1:0]     s_len,
    input  wire [TAG_W-1:0]     s_tag,
    input  wire                 s_last,

    output wire                 m_valid,
    input  wire                 m_ready,
    output wire [ADDR_W-1:0]    m_addr,
    output wire [LEN_W-1:0]     m_len,
    output wire [TAG_W-1:0]     m_tag,
    output wire                 m_last,
    output wire [7:0]           status_o
);

    localparam [LEN_W-1:0] PAGE_SIZE = {{(LEN_W-PAGE_W-1){1'b0}}, 1'b1, {PAGE_W{1'b0}}};

    reg                     hold_valid;
    reg  [ADDR_W-1:0]       hold_addr;
    reg  [LEN_W-1:0]        hold_len;
    reg  [TAG_W-1:0]        hold_tag;
    reg                     hold_last;

    reg                     split_valid;
    reg  [ADDR_W-1:0]       split_addr;
    reg  [LEN_W-1:0]        split_len;
    reg  [TAG_W-1:0]        split_tag;
    reg                     split_last;

    reg                     err_sticky;

    wire [PAGE_W-1:0]       offset;
    wire [LEN_W-1:0]        offset_plus_len;
    wire                    cross_page;
    wire [LEN_W-1:0]        first_len;
    wire [LEN_W-1:0]        second_len;
    wire                    mergeable;
    wire                    out_fire;
    wire                    in_fire;

    assign offset          = s_addr[PAGE_W-1:0];
    assign offset_plus_len = {{(LEN_W-PAGE_W){1'b0}}, offset} + s_len;
    assign cross_page      = (s_len != {LEN_W{1'b0}}) &&
                             (offset_plus_len > PAGE_SIZE);
    assign first_len       = PAGE_SIZE - {{(LEN_W-PAGE_W){1'b0}}, offset};
    assign second_len      = s_len - first_len;

    assign mergeable       = hold_valid && !hold_last &&
                             (s_tag == hold_tag) &&
                             (s_addr == hold_addr + {{(ADDR_W-LEN_W){1'b0}}, hold_len}) &&
                             ((hold_len + s_len) <= PAGE_SIZE);

    assign out_fire        = (hold_valid || split_valid) && m_ready;
    assign in_fire         = s_valid && s_ready;

    assign s_ready         = !split_valid && (!hold_valid || mergeable) && !out_fire;

    assign m_valid         = hold_valid || split_valid;
    assign m_addr          = hold_valid ? hold_addr : split_addr;
    assign m_len           = hold_valid ? hold_len  : split_len;
    assign m_tag           = hold_valid ? hold_tag  : split_tag;
    assign m_last          = hold_valid ? hold_last : split_last;
    assign status_o        = {7'b0, err_sticky};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hold_valid  <= 1'b0;
            hold_addr   <= {ADDR_W{1'b0}};
            hold_len    <= {LEN_W{1'b0}};
            hold_tag    <= {TAG_W{1'b0}};
            hold_last   <= 1'b0;
            split_valid <= 1'b0;
            split_addr  <= {ADDR_W{1'b0}};
            split_len   <= {LEN_W{1'b0}};
            split_tag   <= {TAG_W{1'b0}};
            split_last  <= 1'b0;
            err_sticky  <= 1'b0;
        end else begin
            if (in_fire) begin
                if (s_len == {LEN_W{1'b0}}) begin
                    err_sticky <= 1'b1;
                end else if (mergeable) begin
                    hold_len  <= hold_len + s_len;
                    hold_last <= s_last;
                end else if (cross_page) begin
                    hold_valid  <= 1'b1;
                    hold_addr   <= s_addr;
                    hold_len    <= first_len;
                    hold_tag    <= s_tag;
                    hold_last   <= 1'b0;
                    split_valid <= 1'b1;
                    split_addr  <= s_addr + {{(ADDR_W-LEN_W){1'b0}}, first_len};
                    split_len   <= second_len;
                    split_tag   <= s_tag;
                    split_last  <= s_last;
                end else begin
                    hold_valid <= 1'b1;
                    hold_addr  <= s_addr;
                    hold_len   <= s_len;
                    hold_tag   <= s_tag;
                    hold_last  <= s_last;
                end
            end

            if (out_fire) begin
                if (hold_valid) begin
                    if (split_valid) begin
                        hold_valid  <= 1'b1;
                        hold_addr   <= split_addr;
                        hold_len    <= split_len;
                        hold_tag    <= split_tag;
                        hold_last   <= split_last;
                        split_valid <= 1'b0;
                    end else begin
                        hold_valid <= 1'b0;
                    end
                end else begin
                    split_valid <= 1'b0;
                end
            end
        end
    end

endmodule
