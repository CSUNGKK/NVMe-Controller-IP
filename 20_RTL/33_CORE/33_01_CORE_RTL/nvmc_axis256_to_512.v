`timescale 1ns/1ps

module nvmc_axis256_to_512 (
  input  wire                  clk,
  input  wire                  rst_n,
  input  wire [255:0]          s_axis_tdata,
  input  wire                  s_axis_tvalid,
  output wire                  s_axis_tready,
  input  wire                  s_axis_tlast,
  input  wire [15:0]           s_axis_tuser,
  output reg                   m_axis_tvalid,
  input  wire                  m_axis_tready,
  output reg  [511:0]          m_axis_tdata,
  output reg                   m_axis_tlast,
  output reg  [15:0]           m_axis_tuser
);

  reg          have_low;
  reg [255:0]  low_data;
  reg [15:0]   low_user;

  assign s_axis_tready = ~m_axis_tvalid;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      have_low     <= 1'b0;
      low_data     <= 256'h0;
      low_user     <= 16'h0;
      m_axis_tvalid <= 1'b0;
      m_axis_tdata  <= 512'h0;
      m_axis_tlast  <= 1'b0;
      m_axis_tuser  <= 16'h0;
    end else begin
      if (m_axis_tvalid && m_axis_tready) begin
        m_axis_tvalid <= 1'b0;
        have_low     <= 1'b0;
      end

      if (s_axis_tvalid && s_axis_tready) begin
        if (!have_low) begin
          if (s_axis_tlast) begin

            m_axis_tvalid <= 1'b1;
            m_axis_tdata  <= {256'h0, s_axis_tdata};
            m_axis_tlast  <= 1'b1;
            m_axis_tuser  <= s_axis_tuser;
            have_low      <= 1'b0;
          end else begin
            have_low  <= 1'b1;
            low_data  <= s_axis_tdata;
            low_user  <= s_axis_tuser;
          end
        end else begin
          m_axis_tvalid <= 1'b1;
          m_axis_tdata  <= {s_axis_tdata, low_data};
          m_axis_tlast  <= s_axis_tlast;
          m_axis_tuser  <= low_user;
          have_low      <= 1'b0;
        end
      end
    end
  end

endmodule
