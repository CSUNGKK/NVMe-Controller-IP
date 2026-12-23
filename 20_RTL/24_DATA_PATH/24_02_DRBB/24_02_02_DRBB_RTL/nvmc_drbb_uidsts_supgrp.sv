module nvmc_drbb_uidsts_supgrp
(
  input               cfg_uid_en,
  input        [9:0]  cfg_uid,

  input               rls_uid_en,
  input        [9:0]  rls_uid,

  output logic [63:0] uid_inuse_grp_0,
  output logic [63:0] uid_inuse_grp_1,
  output logic [63:0] uid_inuse_grp_2,
  output logic [63:0] uid_inuse_grp_3,
  output logic [63:0] uid_inuse_grp_4,
  output logic [63:0] uid_inuse_grp_5,
  output logic [63:0] uid_inuse_grp_6,
  output logic [63:0] uid_inuse_grp_7,
  output logic [63:0] uid_inuse_grp_8,
  output logic [63:0] uid_inuse_grp_9,
  output logic [63:0] uid_inuse_grp_a,
  output logic [63:0] uid_inuse_grp_b,
  output logic [63:0] uid_inuse_grp_c,
  output logic [63:0] uid_inuse_grp_d,
  output logic [63:0] uid_inuse_grp_e,
  output logic [63:0] uid_inuse_grp_f,

  input               clk,
  input               rst_n
);



  wire [15:0] cfg_en;
  wire [15:0] rls_en;

  assign cfg_en = cfg_uid_en ? (16'b1 << cfg_uid[9:6]) : 16'h0;
  assign rls_en = rls_uid_en ? (16'b1 << rls_uid[9:6]) : 16'h0;

  wire [1023:0] inuse_p;

  genvar gi;
  generate
    for (gi = 0; gi < 16; gi = gi + 1) begin : g_grp
      nvmc_drbb_uidsts_grp u_grp (
        .cfg_uid_en    (cfg_en[gi]),
        .cfg_uid       (cfg_uid[5:0]),
        .rls_uid_en    (rls_en[gi]),
        .rls_uid       (rls_uid[5:0]),
        .uid_inuse_grp (inuse_p[gi*64 +: 64]),
        .clk           (clk),
        .rst_n         (rst_n));
    end
  endgenerate

  assign uid_inuse_grp_0 = inuse_p[0*64 +: 64];
  assign uid_inuse_grp_1 = inuse_p[1*64 +: 64];
  assign uid_inuse_grp_2 = inuse_p[2*64 +: 64];
  assign uid_inuse_grp_3 = inuse_p[3*64 +: 64];
  assign uid_inuse_grp_4 = inuse_p[4*64 +: 64];
  assign uid_inuse_grp_5 = inuse_p[5*64 +: 64];
  assign uid_inuse_grp_6 = inuse_p[6*64 +: 64];
  assign uid_inuse_grp_7 = inuse_p[7*64 +: 64];
  assign uid_inuse_grp_8 = inuse_p[8*64 +: 64];
  assign uid_inuse_grp_9 = inuse_p[9*64 +: 64];
  assign uid_inuse_grp_a = inuse_p[10*64 +: 64];
  assign uid_inuse_grp_b = inuse_p[11*64 +: 64];
  assign uid_inuse_grp_c = inuse_p[12*64 +: 64];
  assign uid_inuse_grp_d = inuse_p[13*64 +: 64];
  assign uid_inuse_grp_e = inuse_p[14*64 +: 64];
  assign uid_inuse_grp_f = inuse_p[15*64 +: 64];

endmodule
