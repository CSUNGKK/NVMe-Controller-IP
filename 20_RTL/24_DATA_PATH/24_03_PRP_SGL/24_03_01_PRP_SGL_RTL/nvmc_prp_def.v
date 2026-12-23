`timescale 1ns/1ps

module nvmc_prp_def #(
    parameter ADDR_W = 64,
    parameter LEN_W  = 16,
    parameter FLAG_W = 8,
    parameter TAG_W  = 8
) (
    input  wire [127:0]         desc_i,
    output wire [ADDR_W-1:0]    addr_o,
    output wire [LEN_W-1:0]     len_o,
    output wire [FLAG_W-1:0]    flags_o,
    output wire [TAG_W-1:0]     tag_o,
    output wire                 valid_o
);

    assign addr_o  = desc_i[ADDR_W-1:0];
    assign len_o   = desc_i[ADDR_W +: LEN_W];
    assign flags_o = desc_i[ADDR_W+LEN_W +: FLAG_W];
    assign tag_o   = desc_i[ADDR_W+LEN_W+FLAG_W +: TAG_W];
    assign valid_o = (desc_i[ADDR_W +: LEN_W] != {LEN_W{1'b0}});

endmodule
