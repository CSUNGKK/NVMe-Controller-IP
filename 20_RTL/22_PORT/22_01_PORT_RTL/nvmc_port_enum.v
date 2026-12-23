module nvmc_port_enum #(
  parameter PORT_NUM    = 2,
  parameter CTRL_ID_W   = 4,
  parameter FUNC_W      = 3,
  parameter BAR_W       = 64,
  parameter SIZE_W      = 32,
  parameter MSIX_BAR_W  = 3
) (
  input  wire                       clk,
  input  wire                       rst_n,
  input  wire [PORT_NUM-1:0]        port_rst_n,

  input  wire [PORT_NUM-1:0]        cfg_wr,
  input  wire [CTRL_ID_W-1:0]       cfg_ctrl_id0,
  input  wire [CTRL_ID_W-1:0]       cfg_ctrl_id1,
  input  wire [FUNC_W-1:0]          cfg_func0,
  input  wire [FUNC_W-1:0]          cfg_func1,
  input  wire [BAR_W-1:0]           cfg_bar_base0,
  input  wire [BAR_W-1:0]           cfg_bar_base1,
  input  wire [SIZE_W-1:0]          cfg_bar_size0,
  input  wire [SIZE_W-1:0]          cfg_bar_size1,
  input  wire [MSIX_BAR_W-1:0]      cfg_msix_bar0,
  input  wire [MSIX_BAR_W-1:0]      cfg_msix_bar1,
  input  wire [PORT_NUM-1:0]        cfg_en,

  output wire [CTRL_ID_W-1:0]       ctrl_id0,
  output wire [CTRL_ID_W-1:0]       ctrl_id1,
  output wire [FUNC_W-1:0]          func0,
  output wire [FUNC_W-1:0]          func1,
  output wire [BAR_W-1:0]           bar_base0,
  output wire [BAR_W-1:0]           bar_base1,
  output wire [SIZE_W-1:0]          bar_size0,
  output wire [SIZE_W-1:0]          bar_size1,
  output wire [MSIX_BAR_W-1:0]      msix_bar0,
  output wire [MSIX_BAR_W-1:0]      msix_bar1,
  output wire [PORT_NUM-1:0]        en,
  output wire                       enum_ready,
  output wire                       cfg_err,
  output wire [2:0]                 err_code
);

  reg [CTRL_ID_W-1:0]  ctrl_id0_q;
  reg [CTRL_ID_W-1:0]  ctrl_id1_q;
  reg [FUNC_W-1:0]     func0_q;
  reg [FUNC_W-1:0]     func1_q;
  reg [BAR_W-1:0]      bar_base0_q;
  reg [BAR_W-1:0]      bar_base1_q;
  reg [SIZE_W-1:0]     bar_size0_q;
  reg [SIZE_W-1:0]     bar_size1_q;
  reg [MSIX_BAR_W-1:0] msix_bar0_q;
  reg [MSIX_BAR_W-1:0] msix_bar1_q;
  reg [PORT_NUM-1:0]   en_q;

  wire size_ok0;
  wire size_ok1;
  wire [BAR_W:0] bar_end0;
  wire [BAR_W:0] bar_end1;
  wire bar_overlap;
  wire ctrl_conflict;
  wire func_conflict;
  wire msix_conflict;
  reg  [2:0] err_comb;

  assign ctrl_id0  = ctrl_id0_q;
  assign ctrl_id1  = ctrl_id1_q;
  assign func0     = func0_q;
  assign func1     = func1_q;
  assign bar_base0 = bar_base0_q;
  assign bar_base1 = bar_base1_q;
  assign bar_size0 = bar_size0_q;
  assign bar_size1 = bar_size1_q;
  assign msix_bar0 = msix_bar0_q;
  assign msix_bar1 = msix_bar1_q;
  assign en        = en_q;

  assign size_ok0 = (bar_size0_q >= 32'd4096) &&
                    ((bar_size0_q & (bar_size0_q - 1'b1)) == {SIZE_W{1'b0}});
  assign size_ok1 = (bar_size1_q >= 32'd4096) &&
                    ((bar_size1_q & (bar_size1_q - 1'b1)) == {SIZE_W{1'b0}});

  assign bar_end0 = {1'b0, bar_base0_q} + {1'b0, bar_size0_q};
  assign bar_end1 = {1'b0, bar_base1_q} + {1'b0, bar_size1_q};
  assign bar_overlap = ({1'b0, bar_base0_q} < bar_end1) &&
                       ({1'b0, bar_base1_q} < bar_end0);

  assign ctrl_conflict = en_q[0] && en_q[1] && (ctrl_id0_q == ctrl_id1_q);
  assign func_conflict = en_q[0] && en_q[1] && (func0_q == func1_q);
  assign msix_conflict = en_q[0] && en_q[1] && (msix_bar0_q == msix_bar1_q);

  always @(*) begin
    err_comb = 3'd0;
    if (ctrl_conflict)
      err_comb = 3'd1;
    else if (func_conflict)
      err_comb = 3'd2;
    else if ((en_q[0] && !size_ok0) || (en_q[1] && !size_ok1))
      err_comb = 3'd4;
    else if (en_q[0] && en_q[1] && bar_overlap)
      err_comb = 3'd3;
    else if (msix_conflict)
      err_comb = 3'd5;
  end

  assign err_code  = err_comb;
  assign cfg_err   = (err_comb != 3'd0);
  assign enum_ready = en_q[0] && en_q[1] && !cfg_err;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ctrl_id0_q  <= {CTRL_ID_W{1'b0}};
      ctrl_id1_q  <= {CTRL_ID_W{1'b0}};
      func0_q     <= {FUNC_W{1'b0}};
      func1_q     <= {FUNC_W{1'b0}};
      bar_base0_q <= {BAR_W{1'b0}};
      bar_base1_q <= {BAR_W{1'b0}};
      bar_size0_q <= {SIZE_W{1'b0}};
      bar_size1_q <= {SIZE_W{1'b0}};
      msix_bar0_q <= {MSIX_BAR_W{1'b0}};
      msix_bar1_q <= {MSIX_BAR_W{1'b0}};
      en_q        <= {PORT_NUM{1'b0}};
    end else begin
      if (!port_rst_n[0])
        en_q[0] <= 1'b0;
      else if (cfg_wr[0]) begin
        ctrl_id0_q  <= cfg_ctrl_id0;
        func0_q     <= cfg_func0;
        bar_base0_q <= cfg_bar_base0;
        bar_size0_q <= cfg_bar_size0;
        msix_bar0_q <= cfg_msix_bar0;
        en_q[0]     <= cfg_en[0];
      end

      if (!port_rst_n[1])
        en_q[1] <= 1'b0;
      else if (cfg_wr[1]) begin
        ctrl_id1_q  <= cfg_ctrl_id1;
        func1_q     <= cfg_func1;
        bar_base1_q <= cfg_bar_base1;
        bar_size1_q <= cfg_bar_size1;
        msix_bar1_q <= cfg_msix_bar1;
        en_q[1]     <= cfg_en[1];
      end
    end
  end

endmodule
