`include "nvmc_drbb_def.svh"
module nvmc_drbb_pi_calc
(
  input        [1:0]  e2e_pt_fmt,
  input        [1:0]  e2e_pt_type,
  input        [79:0] raw_lbst_lbrt,
  input        [6:0]  e2e_sts,
  input        [11:0] lba_ofs,
  output logic [79:0] calc_lbst_lbrt
);



  wire [63:0] ref_tag;
  wire [63:0] stg_tag;

  assign ref_tag = (e2e_pt_type == 2'b11) ? raw_lbst_lbrt[63:0]
                                         : (raw_lbst_lbrt[63:0] + {52'h0, lba_ofs});
  assign stg_tag = (e2e_pt_fmt == 2'b01) ? raw_lbst_lbrt[79:16] : raw_lbst_lbrt[63:0];




  wire [31:0] keep_16bg;
  wire [47:0] keep_64bg;
  wire [79:0] keep_32bg;

  assign keep_16bg = (e2e_sts >= 7'd32) ? 32'h0000_0000
                                       : ((32'h0000_0001 << (7'd32 - e2e_sts)) - 32'h1);
  assign keep_64bg = (e2e_sts >= 7'd48) ? 48'h0
                                       : ((48'h1 << (7'd48 - e2e_sts)) - 48'h1);
  assign keep_32bg = (e2e_sts >= 7'd64) ? 80'h0
                                       : ((80'h1 << (7'd80 - e2e_sts)) - 80'h1);

  wire [31:0] tag_16bg;
  wire [47:0] tag_64bg;
  wire [79:0] tag_32bg;



  wire [79:0] stg_win;
  wire [79:0] ref_win;

  assign stg_win = {stg_tag[63:0], 16'h0};
  assign ref_win = {16'h0, ref_tag[63:0]};

  assign tag_16bg = (ref_tag[31:0] & keep_16bg) | (stg_tag[31:0] & ~keep_16bg);
  assign tag_64bg = (ref_tag[47:0] & keep_64bg) | (stg_tag[47:0] & ~keep_64bg);



  assign tag_32bg = ((e2e_sts < 7'd16) || (e2e_sts >= 7'd64))
                  ? {stg_tag[63:0], ref_tag[15:0]}
                  : ((stg_win & ~keep_32bg) | (ref_win & keep_32bg));

  assign calc_lbst_lbrt = (e2e_pt_fmt == 2'b01) ? tag_32bg
                        : (e2e_pt_fmt == 2'b10) ? {32'h0, tag_64bg}
                        : {48'h0, tag_16bg};

endmodule
