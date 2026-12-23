module nvmc_dma_descr_stage (
  input                  clk,
  input                  rst_n,
  input                  i_stage_hit,
  input  [1:0]           i_stage_cnt,
  input  [255:0]         i_stage_data,
  output [767:0]         o_descr
);

  reg  [767:0] descr_q;
  wire         dw0_md_true;
  wire         dw0_mptr_true;
  wire         dw0_pi_en;
  wire         dw0_copyw_pi_en;
  wire         h_mptr_qual;
  wire         pi_group_qual;
  wire [255:0] dwr8_grp;
  wire [255:0] dwr16_grp;

  assign dw0_md_true     = descr_q[15];
  assign dw0_mptr_true   = descr_q[20];
  assign dw0_pi_en       = descr_q[22];
  assign dw0_copyw_pi_en = descr_q[23];
  assign h_mptr_qual     = dw0_md_true & dw0_mptr_true;
  assign pi_group_qual   = dw0_md_true & (dw0_pi_en | dw0_copyw_pi_en);

  assign dwr8_grp = { h_mptr_qual ? i_stage_data[255:224] : 32'h0,
                      h_mptr_qual ? i_stage_data[223:192] : 32'h0,
                      dw0_md_true ? i_stage_data[191:160] : 32'h0,
                      i_stage_data[159:128],
                      i_stage_data[127:96],
                      i_stage_data[95:64],
                      i_stage_data[63:32],
                      i_stage_data[31:0] };

  assign dwr16_grp = pi_group_qual ? i_stage_data : 256'h0;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      descr_q <= 768'h0;
    end else if (i_stage_hit) begin
      case (i_stage_cnt)
        2'd0: descr_q <= { descr_q[767:256], i_stage_data };
        2'd1: descr_q <= { descr_q[767:512], dwr8_grp, descr_q[255:0] };
        2'd2: descr_q <= { dwr16_grp, descr_q[511:0] };
        default: descr_q <= descr_q;
      endcase
    end
  end

  assign o_descr = descr_q;

endmodule
