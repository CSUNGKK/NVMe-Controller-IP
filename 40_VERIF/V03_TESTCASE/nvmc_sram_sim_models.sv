module nvmc_sram_model_1rw1r #(
  parameter DEPTH      = 1024,
  parameter WIDTH      = 32,
  parameter ADDR_W     = 10,
  parameter ACTIVE_LOW = 0
) (
  input                  clk,
  input                  wen,
  input                  ren,
  input  [ADDR_W-1:0]    aa,
  input  [ADDR_W-1:0]    ab,
  input  [WIDTH-1:0]     d,
  output reg [WIDTH-1:0] q
);
  reg [WIDTH-1:0] mem [0:DEPTH-1];
  wire we = ACTIVE_LOW ? ~wen : wen;
  wire re = ACTIVE_LOW ? ~ren : ren;

  always @(posedge clk) begin
    if (we && (aa < DEPTH)) begin
      mem[aa] <= d;
    end
    if (re && (ab < DEPTH)) begin
      q <= mem[ab];
    end
  end
endmodule

module nvmc_sram_model_1rw1r_be #(
  parameter DEPTH  = 1024,
  parameter WIDTH  = 32,
  parameter ADDR_W = 10
) (
  input                  clk,
  input                  wen_n,
  input                  ren_n,
  input  [ADDR_W-1:0]    aa,
  input  [ADDR_W-1:0]    ab,
  input  [WIDTH-1:0]     d,
  input  [WIDTH-1:0]     bw_n,
  output reg [WIDTH-1:0] q
);
  reg [WIDTH-1:0] mem [0:DEPTH-1];
  integer i;

  always @(posedge clk) begin
    if (!wen_n && (aa < DEPTH)) begin
      for (i = 0; i < WIDTH; i = i + 1) begin
        if (!bw_n[i]) begin
          mem[aa][i] <= d[i];
        end
      end
    end
    if (!ren_n && (ab < DEPTH)) begin
      q <= mem[ab];
    end
  end
endmodule

module nvmc_sram_model_sp #(
  parameter DEPTH  = 1024,
  parameter WIDTH  = 32,
  parameter ADDR_W = 10
) (
  input                  clk,
  input                  csb_n,
  input                  wen_n,
  input  [ADDR_W-1:0]    a,
  input  [WIDTH-1:0]     d,
  output reg [WIDTH-1:0] q
);
  reg [WIDTH-1:0] mem [0:DEPTH-1];

  always @(posedge clk) begin
    if (!csb_n) begin
      if (!wen_n && (a < DEPTH)) begin
        mem[a] <= d;
      end else if (a < DEPTH) begin
        q <= mem[a];
      end
    end
  end
endmodule

module nvmc_sram_model_sp_be #(
  parameter DEPTH  = 1024,
  parameter WIDTH  = 32,
  parameter ADDR_W = 10
) (
  input                  clk,
  input                  csb_n,
  input                  wen_n,
  input  [ADDR_W-1:0]    a,
  input  [WIDTH-1:0]     d,
  input  [WIDTH-1:0]     bw_n,
  output reg [WIDTH-1:0] q
);
  reg [WIDTH-1:0] mem [0:DEPTH-1];
  integer i;

  always @(posedge clk) begin
    if (!csb_n && (a < DEPTH)) begin
      if (!wen_n) begin
        for (i = 0; i < WIDTH; i = i + 1) begin
          if (!bw_n[i]) begin
            mem[a][i] <= d[i];
          end
        end
      end else begin
        q <= mem[a];
      end
    end
  end
endmodule