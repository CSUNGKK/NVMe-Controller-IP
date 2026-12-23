`timescale 1ns/1ps

module nvmc_c1_reset_sync (
    input  wire clk,
    input  wire rst_n,
    output wire rst_n_sync
);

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

endmodule
