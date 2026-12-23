module nvmc_drbb_uidsts_mgr
(
  input               cfg_uid_en,
  input        [10:0] cfg_uid,

  input               rls_uid_en,
  input        [10:0] rls_uid,

  output logic [63:0] uid_inuse_grp[31:0],

  input               clk,
  input               rst_n
);

logic        cfg_uid_en_supgrp_0;
logic        cfg_uid_en_supgrp_1;
logic        rls_uid_en_supgrp_0;
logic        rls_uid_en_supgrp_1;

logic [63:0] uid_inuse_grp_0;
logic [63:0] uid_inuse_grp_1;
logic [63:0] uid_inuse_grp_2;
logic [63:0] uid_inuse_grp_3;
logic [63:0] uid_inuse_grp_4;
logic [63:0] uid_inuse_grp_5;
logic [63:0] uid_inuse_grp_6;
logic [63:0] uid_inuse_grp_7;
logic [63:0] uid_inuse_grp_8;
logic [63:0] uid_inuse_grp_9;
logic [63:0] uid_inuse_grp_10;
logic [63:0] uid_inuse_grp_11;
logic [63:0] uid_inuse_grp_12;
logic [63:0] uid_inuse_grp_13;
logic [63:0] uid_inuse_grp_14;
logic [63:0] uid_inuse_grp_15;
logic [63:0] uid_inuse_grp_16;
logic [63:0] uid_inuse_grp_17;
logic [63:0] uid_inuse_grp_18;
logic [63:0] uid_inuse_grp_19;
logic [63:0] uid_inuse_grp_20;
logic [63:0] uid_inuse_grp_21;
logic [63:0] uid_inuse_grp_22;
logic [63:0] uid_inuse_grp_23;
logic [63:0] uid_inuse_grp_24;
logic [63:0] uid_inuse_grp_25;
logic [63:0] uid_inuse_grp_26;
logic [63:0] uid_inuse_grp_27;
logic [63:0] uid_inuse_grp_28;
logic [63:0] uid_inuse_grp_29;
logic [63:0] uid_inuse_grp_30;
logic [63:0] uid_inuse_grp_31;



assign cfg_uid_en_supgrp_0 = cfg_uid_en &(cfg_uid[10]==1'b0);
assign cfg_uid_en_supgrp_1 = cfg_uid_en &(cfg_uid[10]==1'b1);


assign rls_uid_en_supgrp_0 = rls_uid_en &(rls_uid[10]==1'b0);
assign rls_uid_en_supgrp_1 = rls_uid_en &(rls_uid[10]==1'b1);


assign uid_inuse_grp[0]  = uid_inuse_grp_0;
assign uid_inuse_grp[1]  = uid_inuse_grp_1;
assign uid_inuse_grp[2]  = uid_inuse_grp_2;
assign uid_inuse_grp[3]  = uid_inuse_grp_3;
assign uid_inuse_grp[4]  = uid_inuse_grp_4;
assign uid_inuse_grp[5]  = uid_inuse_grp_5;
assign uid_inuse_grp[6]  = uid_inuse_grp_6;
assign uid_inuse_grp[7]  = uid_inuse_grp_7;
assign uid_inuse_grp[8]  = uid_inuse_grp_8;
assign uid_inuse_grp[9]  = uid_inuse_grp_9;
assign uid_inuse_grp[10] = uid_inuse_grp_10;
assign uid_inuse_grp[11] = uid_inuse_grp_11;
assign uid_inuse_grp[12] = uid_inuse_grp_12;
assign uid_inuse_grp[13] = uid_inuse_grp_13;
assign uid_inuse_grp[14] = uid_inuse_grp_14;
assign uid_inuse_grp[15] = uid_inuse_grp_15;
assign uid_inuse_grp[16] = uid_inuse_grp_16;
assign uid_inuse_grp[17] = uid_inuse_grp_17;
assign uid_inuse_grp[18] = uid_inuse_grp_18;
assign uid_inuse_grp[19] = uid_inuse_grp_19;
assign uid_inuse_grp[20] = uid_inuse_grp_20;
assign uid_inuse_grp[21] = uid_inuse_grp_21;
assign uid_inuse_grp[22] = uid_inuse_grp_22;
assign uid_inuse_grp[23] = uid_inuse_grp_23;
assign uid_inuse_grp[24] = uid_inuse_grp_24;
assign uid_inuse_grp[25] = uid_inuse_grp_25;
assign uid_inuse_grp[26] = uid_inuse_grp_26;
assign uid_inuse_grp[27] = uid_inuse_grp_27;
assign uid_inuse_grp[28] = uid_inuse_grp_28;
assign uid_inuse_grp[29] = uid_inuse_grp_29;
assign uid_inuse_grp[30] = uid_inuse_grp_30;
assign uid_inuse_grp[31] = uid_inuse_grp_31;


nvmc_drbb_uidsts_supgrp u_drbb_uidsts_supgrp_0(
  .cfg_uid_en      (cfg_uid_en_supgrp_0),
  .cfg_uid         (cfg_uid[9:0]       ),
  .rls_uid_en      (rls_uid_en_supgrp_0),
  .rls_uid         (rls_uid[9:0]       ),
  .uid_inuse_grp_0 (uid_inuse_grp_0    ),
  .uid_inuse_grp_1 (uid_inuse_grp_1    ),
  .uid_inuse_grp_2 (uid_inuse_grp_2    ),
  .uid_inuse_grp_3 (uid_inuse_grp_3    ),
  .uid_inuse_grp_4 (uid_inuse_grp_4    ),
  .uid_inuse_grp_5 (uid_inuse_grp_5    ),
  .uid_inuse_grp_6 (uid_inuse_grp_6    ),
  .uid_inuse_grp_7 (uid_inuse_grp_7    ),
  .uid_inuse_grp_8 (uid_inuse_grp_8    ),
  .uid_inuse_grp_9 (uid_inuse_grp_9    ),
  .uid_inuse_grp_a (uid_inuse_grp_10   ),
  .uid_inuse_grp_b (uid_inuse_grp_11   ),
  .uid_inuse_grp_c (uid_inuse_grp_12   ),
  .uid_inuse_grp_d (uid_inuse_grp_13   ),
  .uid_inuse_grp_e (uid_inuse_grp_14   ),
  .uid_inuse_grp_f (uid_inuse_grp_15   ),
  .clk             (clk                ),
  .rst_n           (rst_n              )
);

nvmc_drbb_uidsts_supgrp u_drbb_uidsts_supgrp_1(
  .cfg_uid_en      (cfg_uid_en_supgrp_1),
  .cfg_uid         (cfg_uid[9:0]       ),
  .rls_uid_en      (rls_uid_en_supgrp_1),
  .rls_uid         (rls_uid[9:0]       ),
  .uid_inuse_grp_0 (uid_inuse_grp_16   ),
  .uid_inuse_grp_1 (uid_inuse_grp_17   ),
  .uid_inuse_grp_2 (uid_inuse_grp_18   ),
  .uid_inuse_grp_3 (uid_inuse_grp_19   ),
  .uid_inuse_grp_4 (uid_inuse_grp_20   ),
  .uid_inuse_grp_5 (uid_inuse_grp_21   ),
  .uid_inuse_grp_6 (uid_inuse_grp_22   ),
  .uid_inuse_grp_7 (uid_inuse_grp_23   ),
  .uid_inuse_grp_8 (uid_inuse_grp_24   ),
  .uid_inuse_grp_9 (uid_inuse_grp_25   ),
  .uid_inuse_grp_a (uid_inuse_grp_26   ),
  .uid_inuse_grp_b (uid_inuse_grp_27   ),
  .uid_inuse_grp_c (uid_inuse_grp_28   ),
  .uid_inuse_grp_d (uid_inuse_grp_29   ),
  .uid_inuse_grp_e (uid_inuse_grp_30   ),
  .uid_inuse_grp_f (uid_inuse_grp_31   ),
  .clk             (clk                ),
  .rst_n           (rst_n              )
);

endmodule
