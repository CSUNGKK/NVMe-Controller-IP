module nvmc_drbb_uidsts_subgrp
(
  input               cfg_uid_en,
  input        [3:0]  cfg_uid,

  input               rls_uid_en,
  input        [3:0]  rls_uid,

  output logic [15:0] uid_inuse_subgrp,

  input               clk,
  input               rst_n
);



  wire [15:0] set_msk;
  wire [15:0] clr_msk;

  assign set_msk = cfg_uid_en ? (16'b1 << cfg_uid) : 16'h0;
  assign clr_msk = rls_uid_en ? (16'b1 << rls_uid) : 16'h0;

  always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) uid_inuse_subgrp <= 16'h0;
    else        uid_inuse_subgrp <= (uid_inuse_subgrp & ~clr_msk) | set_msk;
  end

endmodule
