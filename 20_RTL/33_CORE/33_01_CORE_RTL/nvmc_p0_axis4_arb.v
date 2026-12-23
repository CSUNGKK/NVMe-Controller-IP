`timescale 1ns/1ps

module nvmc_p0_axis4_arb #(
  parameter USER_W      = 16
) (
  input  wire          clk,
  input  wire          rst_n,
  input  wire [3:0]    s_valid,
  output reg  [3:0]    s_ready,
  input  wire [511:0]  s_data0,
  input  wire [511:0]  s_data1,
  input  wire [511:0]  s_data2,
  input  wire [511:0]  s_data3,
  input  wire          s_last0,
  input  wire          s_last1,
  input  wire          s_last2,
  input  wire          s_last3,
  input  wire [USER_W-1:0] s_user0,
  input  wire [USER_W-1:0] s_user1,
  input  wire [USER_W-1:0] s_user2,
  input  wire [USER_W-1:0] s_user3,
  output reg           m_valid,
  input  wire          m_ready,
  output reg  [511:0]  m_data,
  output reg           m_last,
  output reg  [USER_W-1:0] m_user
);

  reg [1:0] grant;

  always @(*) begin
    s_ready = 4'b0000;
    m_valid = 1'b0;
    m_data  = 512'h0;
    m_last  = 1'b0;
    m_user  = {USER_W{1'b0}};

    case (grant)
      2'd0: begin
        if (s_valid[0]) begin
          s_ready[0] = m_ready;
          m_valid = 1'b1;
          m_data = s_data0; m_last = s_last0; m_user = s_user0;
        end else if (s_valid[1]) begin
          s_ready[1] = m_ready;
          m_valid = 1'b1;
          m_data = s_data1; m_last = s_last1; m_user = s_user1;
        end else if (s_valid[2]) begin
          s_ready[2] = m_ready;
          m_valid = 1'b1;
          m_data = s_data2; m_last = s_last2; m_user = s_user2;
        end else if (s_valid[3]) begin
          s_ready[3] = m_ready;
          m_valid = 1'b1;
          m_data = s_data3; m_last = s_last3; m_user = s_user3;
        end
      end
      2'd1: begin
        if (s_valid[1]) begin
          s_ready[1] = m_ready;
          m_valid = 1'b1;
          m_data = s_data1; m_last = s_last1; m_user = s_user1;
        end else if (s_valid[2]) begin
          s_ready[2] = m_ready;
          m_valid = 1'b1;
          m_data = s_data2; m_last = s_last2; m_user = s_user2;
        end else if (s_valid[3]) begin
          s_ready[3] = m_ready;
          m_valid = 1'b1;
          m_data = s_data3; m_last = s_last3; m_user = s_user3;
        end else if (s_valid[0]) begin
          s_ready[0] = m_ready;
          m_valid = 1'b1;
          m_data = s_data0; m_last = s_last0; m_user = s_user0;
        end
      end
      2'd2: begin
        if (s_valid[2]) begin
          s_ready[2] = m_ready;
          m_valid = 1'b1;
          m_data = s_data2; m_last = s_last2; m_user = s_user2;
        end else if (s_valid[3]) begin
          s_ready[3] = m_ready;
          m_valid = 1'b1;
          m_data = s_data3; m_last = s_last3; m_user = s_user3;
        end else if (s_valid[0]) begin
          s_ready[0] = m_ready;
          m_valid = 1'b1;
          m_data = s_data0; m_last = s_last0; m_user = s_user0;
        end else if (s_valid[1]) begin
          s_ready[1] = m_ready;
          m_valid = 1'b1;
          m_data = s_data1; m_last = s_last1; m_user = s_user1;
        end
      end
      default: begin
        if (s_valid[3]) begin
          s_ready[3] = m_ready;
          m_valid = 1'b1;
          m_data = s_data3; m_last = s_last3; m_user = s_user3;
        end else if (s_valid[0]) begin
          s_ready[0] = m_ready;
          m_valid = 1'b1;
          m_data = s_data0; m_last = s_last0; m_user = s_user0;
        end else if (s_valid[1]) begin
          s_ready[1] = m_ready;
          m_valid = 1'b1;
          m_data = s_data1; m_last = s_last1; m_user = s_user1;
        end else if (s_valid[2]) begin
          s_ready[2] = m_ready;
          m_valid = 1'b1;
          m_data = s_data2; m_last = s_last2; m_user = s_user2;
        end
      end
    endcase
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      grant <= 2'd0;
    else if (m_valid && m_ready)
      grant <= grant + 1'b1;
  end

endmodule
