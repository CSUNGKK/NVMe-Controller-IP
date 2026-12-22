`timescale 1ns/1ps
module tc06_bfm_prio_enc32_tb;
  reg [31:0] data_in;
  wire [4:0] pos_out;

  bfm_prio_enc32 dut (
    .data_in(data_in),
    .pos_out(pos_out)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  initial begin
    data_in = 32'h0000_0000;
    #1;
    check(pos_out === 5'd0, "zero input");
    data_in = 32'h0000_0001;
    #1;
    check(pos_out === 5'd0, "bit0");
    data_in = 32'h0000_0002;
    #1;
    check(pos_out === 5'd1, "bit1");
    data_in = 32'h0000_0080;
    #1;
    check(pos_out === 5'd7, "bit7");
    data_in = 32'h0000_0100;
    #1;
    check(pos_out === 5'd8, "bit8");
    data_in = 32'h0001_0004;
    #1;
    check(pos_out === 5'd2, "lower byte priority");
    data_in = 32'h0100_0000;
    #1;
    check(pos_out === 5'd24, "bit24");
    data_in = 32'h8000_0000;
    #1;
    check(pos_out === 5'd31, "bit31");

    $display("TEST_PASS tc06_bfm_prio_enc32");
    $finish;
  end
endmodule