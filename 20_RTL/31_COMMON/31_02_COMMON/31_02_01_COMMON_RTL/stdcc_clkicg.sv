module stdcc_clkicg (
    input  clk,
    input  en,
    input  scan_en,
    output gclk
    );

reg enable_q;

always @(negedge clk) begin
    enable_q <= en | scan_en;
end

assign gclk = clk & enable_q;

endmodule
