module nvmc_pcie6_cmb_pmr_regs (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        cfg_wr,
    input  wire        cfg_port,
    input  wire [2:0]  cfg_fld,
    input  wire [63:0] cfg_data,

    output reg  [63:0] cmb_base[1:0],
    output reg  [63:0] cmb_end[1:0],
    output reg  [63:0] pmr_base[1:0],
    output reg  [63:0] pmr_end[1:0],
    output reg  [1:0]  cmb_win_en,
    output reg  [1:0]  pmr_win_en
);
    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 2; i = i + 1) begin
                cmb_base[i] <= 64'd0;
                cmb_end[i]  <= 64'd0;
                pmr_base[i] <= 64'd0;
                pmr_end[i]  <= 64'd0;
            end
            cmb_win_en <= 2'b00;
            pmr_win_en <= 2'b00;
        end else if (cfg_wr) begin
            case (cfg_fld)
                3'd0: cmb_base[cfg_port] <= cfg_data;
                3'd1: cmb_end[cfg_port]  <= cfg_data;
                3'd2: pmr_base[cfg_port] <= cfg_data;
                3'd3: pmr_end[cfg_port]  <= cfg_data;
                3'd4: cmb_win_en[cfg_port] <= cfg_data[0];
                3'd5: pmr_win_en[cfg_port] <= cfg_data[0];
                default: ;
            endcase
        end
    end
endmodule
