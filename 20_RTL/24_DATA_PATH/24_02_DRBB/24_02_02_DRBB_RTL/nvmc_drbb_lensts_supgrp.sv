`include "nvmc_drbb_def.svh"
module nvmc_drbb_lensts_supgrp
(
  input                      eng_cq_req_supgrp,
  input        [9+11-1:0]    eng_cq_req_info,
  output logic               eng_cq_ack,

  input                      cfg_uid_en_supgrp,
  input        [1+16+11-1:0] cfg_uid_prtinfo,

  output logic               rls_uid_en,
  output logic [9:0]         rls_uid,

  input                      clr_uid_en,
  input        [9:0]         clr_uid,
  input                      hwrls_uid_en,
  input        [9:0]         hwrls_uid,

  input        [9:0]         uid_select_core0,
  output logic [18:0]        uid_sts_core0,
  input        [9:0]         uid_select_core1,
  output logic [18:0]        uid_sts_core1,

  output logic               rd_uidinfo_req,
  output logic [9:0]         rd_uidinfo_uid,
  input                      rd_uidinfo_ack,

  input                      test_mode,
  input                      scan_en,

  input                      clk,
  input                      rst_n
);

`define NVMC_DRBB_DEF_STRUCT
`include "nvmc_drbb_def.svh"
`undef NVMC_DRBB_DEF_STRUCT
logic        cfg_uid_en_grp_0;
logic        cfg_uid_en_grp_1;
logic        cfg_uid_en_grp_2;
logic        cfg_uid_en_grp_3;
logic        cfg_uid_en_grp_4;
logic        cfg_uid_en_grp_5;
logic        cfg_uid_en_grp_6;
logic        cfg_uid_en_grp_7;
logic        cfg_uid_en_grp_8;
logic        cfg_uid_en_grp_9;
logic        cfg_uid_en_grp_a;
logic        cfg_uid_en_grp_b;
logic        cfg_uid_en_grp_c;
logic        cfg_uid_en_grp_d;
logic        cfg_uid_en_grp_e;
logic        cfg_uid_en_grp_f;

logic        clr_uid_en_grp_0;
logic        clr_uid_en_grp_1;
logic        clr_uid_en_grp_2;
logic        clr_uid_en_grp_3;
logic        clr_uid_en_grp_4;
logic        clr_uid_en_grp_5;
logic        clr_uid_en_grp_6;
logic        clr_uid_en_grp_7;
logic        clr_uid_en_grp_8;
logic        clr_uid_en_grp_9;
logic        clr_uid_en_grp_a;
logic        clr_uid_en_grp_b;
logic        clr_uid_en_grp_c;
logic        clr_uid_en_grp_d;
logic        clr_uid_en_grp_e;
logic        clr_uid_en_grp_f;
logic        hwrls_uid_en_grp_0;
logic        hwrls_uid_en_grp_1;
logic        hwrls_uid_en_grp_2;
logic        hwrls_uid_en_grp_3;
logic        hwrls_uid_en_grp_4;
logic        hwrls_uid_en_grp_5;
logic        hwrls_uid_en_grp_6;
logic        hwrls_uid_en_grp_7;
logic        hwrls_uid_en_grp_8;
logic        hwrls_uid_en_grp_9;
logic        hwrls_uid_en_grp_a;
logic        hwrls_uid_en_grp_b;
logic        hwrls_uid_en_grp_c;
logic        hwrls_uid_en_grp_d;
logic        hwrls_uid_en_grp_e;
logic        hwrls_uid_en_grp_f;

logic        eng_cq_req_grp_0;
logic        eng_cq_req_grp_1;
logic        eng_cq_req_grp_2;
logic        eng_cq_req_grp_3;
logic        eng_cq_req_grp_4;
logic        eng_cq_req_grp_5;
logic        eng_cq_req_grp_6;
logic        eng_cq_req_grp_7;
logic        eng_cq_req_grp_8;
logic        eng_cq_req_grp_9;
logic        eng_cq_req_grp_a;
logic        eng_cq_req_grp_b;
logic        eng_cq_req_grp_c;
logic        eng_cq_req_grp_d;
logic        eng_cq_req_grp_e;
logic        eng_cq_req_grp_f;

logic        eng_cq_ack_grp_0;
logic        eng_cq_ack_grp_1;
logic        eng_cq_ack_grp_2;
logic        eng_cq_ack_grp_3;
logic        eng_cq_ack_grp_4;
logic        eng_cq_ack_grp_5;
logic        eng_cq_ack_grp_6;
logic        eng_cq_ack_grp_7;
logic        eng_cq_ack_grp_8;
logic        eng_cq_ack_grp_9;
logic        eng_cq_ack_grp_a;
logic        eng_cq_ack_grp_b;
logic        eng_cq_ack_grp_c;
logic        eng_cq_ack_grp_d;
logic        eng_cq_ack_grp_e;
logic        eng_cq_ack_grp_f;

logic        rls_uid_en_grp_0;
logic        rls_uid_en_grp_1;
logic        rls_uid_en_grp_2;
logic        rls_uid_en_grp_3;
logic        rls_uid_en_grp_4;
logic        rls_uid_en_grp_5;
logic        rls_uid_en_grp_6;
logic        rls_uid_en_grp_7;
logic        rls_uid_en_grp_8;
logic        rls_uid_en_grp_9;
logic        rls_uid_en_grp_a;
logic        rls_uid_en_grp_b;
logic        rls_uid_en_grp_c;
logic        rls_uid_en_grp_d;
logic        rls_uid_en_grp_e;
logic        rls_uid_en_grp_f;
logic [5:0]  rls_uid_grp_0;
logic [5:0]  rls_uid_grp_1;
logic [5:0]  rls_uid_grp_2;
logic [5:0]  rls_uid_grp_3;
logic [5:0]  rls_uid_grp_4;
logic [5:0]  rls_uid_grp_5;
logic [5:0]  rls_uid_grp_6;
logic [5:0]  rls_uid_grp_7;
logic [5:0]  rls_uid_grp_8;
logic [5:0]  rls_uid_grp_9;
logic [5:0]  rls_uid_grp_a;
logic [5:0]  rls_uid_grp_b;
logic [5:0]  rls_uid_grp_c;
logic [5:0]  rls_uid_grp_d;
logic [5:0]  rls_uid_grp_e;
logic [5:0]  rls_uid_grp_f;
logic [5:0]  rls_uid_grp_0_d;
logic [5:0]  rls_uid_grp_1_d;
logic [5:0]  rls_uid_grp_2_d;
logic [5:0]  rls_uid_grp_3_d;
logic [5:0]  rls_uid_grp_4_d;
logic [5:0]  rls_uid_grp_5_d;
logic [5:0]  rls_uid_grp_6_d;
logic [5:0]  rls_uid_grp_7_d;
logic [5:0]  rls_uid_grp_8_d;
logic [5:0]  rls_uid_grp_9_d;
logic [5:0]  rls_uid_grp_a_d;
logic [5:0]  rls_uid_grp_b_d;
logic [5:0]  rls_uid_grp_c_d;
logic [5:0]  rls_uid_grp_d_d;
logic [5:0]  rls_uid_grp_e_d;
logic [5:0]  rls_uid_grp_f_d;

logic [18:0] uid_sts_core0_grp_0;
logic [18:0] uid_sts_core0_grp_1;
logic [18:0] uid_sts_core0_grp_2;
logic [18:0] uid_sts_core0_grp_3;
logic [18:0] uid_sts_core0_grp_4;
logic [18:0] uid_sts_core0_grp_5;
logic [18:0] uid_sts_core0_grp_6;
logic [18:0] uid_sts_core0_grp_7;
logic [18:0] uid_sts_core0_grp_8;
logic [18:0] uid_sts_core0_grp_9;
logic [18:0] uid_sts_core0_grp_a;
logic [18:0] uid_sts_core0_grp_b;
logic [18:0] uid_sts_core0_grp_c;
logic [18:0] uid_sts_core0_grp_d;
logic [18:0] uid_sts_core0_grp_e;
logic [18:0] uid_sts_core0_grp_f;
logic [18:0] uid_sts_core1_grp_0;
logic [18:0] uid_sts_core1_grp_1;
logic [18:0] uid_sts_core1_grp_2;
logic [18:0] uid_sts_core1_grp_3;
logic [18:0] uid_sts_core1_grp_4;
logic [18:0] uid_sts_core1_grp_5;
logic [18:0] uid_sts_core1_grp_6;
logic [18:0] uid_sts_core1_grp_7;
logic [18:0] uid_sts_core1_grp_8;
logic [18:0] uid_sts_core1_grp_9;
logic [18:0] uid_sts_core1_grp_a;
logic [18:0] uid_sts_core1_grp_b;
logic [18:0] uid_sts_core1_grp_c;
logic [18:0] uid_sts_core1_grp_d;
logic [18:0] uid_sts_core1_grp_e;
logic [18:0] uid_sts_core1_grp_f;

logic        rd_uidinfo_req_grp_0;
logic        rd_uidinfo_req_grp_1;
logic        rd_uidinfo_req_grp_2;
logic        rd_uidinfo_req_grp_3;
logic        rd_uidinfo_req_grp_4;
logic        rd_uidinfo_req_grp_5;
logic        rd_uidinfo_req_grp_6;
logic        rd_uidinfo_req_grp_7;
logic        rd_uidinfo_req_grp_8;
logic        rd_uidinfo_req_grp_9;
logic        rd_uidinfo_req_grp_a;
logic        rd_uidinfo_req_grp_b;
logic        rd_uidinfo_req_grp_c;
logic        rd_uidinfo_req_grp_d;
logic        rd_uidinfo_req_grp_e;
logic        rd_uidinfo_req_grp_f;
logic        rd_uidinfo_ack_grp_0;
logic        rd_uidinfo_ack_grp_1;
logic        rd_uidinfo_ack_grp_2;
logic        rd_uidinfo_ack_grp_3;
logic        rd_uidinfo_ack_grp_4;
logic        rd_uidinfo_ack_grp_5;
logic        rd_uidinfo_ack_grp_6;
logic        rd_uidinfo_ack_grp_7;
logic        rd_uidinfo_ack_grp_8;
logic        rd_uidinfo_ack_grp_9;
logic        rd_uidinfo_ack_grp_a;
logic        rd_uidinfo_ack_grp_b;
logic        rd_uidinfo_ack_grp_c;
logic        rd_uidinfo_ack_grp_d;
logic        rd_uidinfo_ack_grp_e;
logic        rd_uidinfo_ack_grp_f;
logic [5:0]  rd_uidinfo_uid_grp_0;
logic [5:0]  rd_uidinfo_uid_grp_1;
logic [5:0]  rd_uidinfo_uid_grp_2;
logic [5:0]  rd_uidinfo_uid_grp_3;
logic [5:0]  rd_uidinfo_uid_grp_4;
logic [5:0]  rd_uidinfo_uid_grp_5;
logic [5:0]  rd_uidinfo_uid_grp_6;
logic [5:0]  rd_uidinfo_uid_grp_7;
logic [5:0]  rd_uidinfo_uid_grp_8;
logic [5:0]  rd_uidinfo_uid_grp_9;
logic [5:0]  rd_uidinfo_uid_grp_a;
logic [5:0]  rd_uidinfo_uid_grp_b;
logic [5:0]  rd_uidinfo_uid_grp_c;
logic [5:0]  rd_uidinfo_uid_grp_d;
logic [5:0]  rd_uidinfo_uid_grp_e;
logic [5:0]  rd_uidinfo_uid_grp_f;

logic [15:0] rls_uid_en_hold;
logic [15:0] rls_uid_en_req;
logic        rls_uid_arb_en;
logic        rls_uid_arb_done;
logic [15:0] rls_uid_arb_sel;
genvar       i;

cq_req_info_s      eng_cq_req_info_st;
cfg_uid_prtinfo_s  cfg_uid_prtinfo_st;


assign cfg_uid_prtinfo_st = cfg_uid_prtinfo;
assign eng_cq_req_info_st = eng_cq_req_info;

assign cfg_uid_en_grp_0 = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'h0);
assign cfg_uid_en_grp_1 = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'h1);
assign cfg_uid_en_grp_2 = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'h2);
assign cfg_uid_en_grp_3 = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'h3);
assign cfg_uid_en_grp_4 = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'h4);
assign cfg_uid_en_grp_5 = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'h5);
assign cfg_uid_en_grp_6 = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'h6);
assign cfg_uid_en_grp_7 = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'h7);
assign cfg_uid_en_grp_8 = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'h8);
assign cfg_uid_en_grp_9 = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'h9);
assign cfg_uid_en_grp_a = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'ha);
assign cfg_uid_en_grp_b = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'hb);
assign cfg_uid_en_grp_c = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'hc);
assign cfg_uid_en_grp_d = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'hd);
assign cfg_uid_en_grp_e = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'he);
assign cfg_uid_en_grp_f = cfg_uid_en_supgrp &(cfg_uid_prtinfo_st.uid[9:6]==4'hf);

assign clr_uid_en_grp_0 = clr_uid_en &(clr_uid[9:6]==4'h0);
assign clr_uid_en_grp_1 = clr_uid_en &(clr_uid[9:6]==4'h1);
assign clr_uid_en_grp_2 = clr_uid_en &(clr_uid[9:6]==4'h2);
assign clr_uid_en_grp_3 = clr_uid_en &(clr_uid[9:6]==4'h3);
assign clr_uid_en_grp_4 = clr_uid_en &(clr_uid[9:6]==4'h4);
assign clr_uid_en_grp_5 = clr_uid_en &(clr_uid[9:6]==4'h5);
assign clr_uid_en_grp_6 = clr_uid_en &(clr_uid[9:6]==4'h6);
assign clr_uid_en_grp_7 = clr_uid_en &(clr_uid[9:6]==4'h7);
assign clr_uid_en_grp_8 = clr_uid_en &(clr_uid[9:6]==4'h8);
assign clr_uid_en_grp_9 = clr_uid_en &(clr_uid[9:6]==4'h9);
assign clr_uid_en_grp_a = clr_uid_en &(clr_uid[9:6]==4'ha);
assign clr_uid_en_grp_b = clr_uid_en &(clr_uid[9:6]==4'hb);
assign clr_uid_en_grp_c = clr_uid_en &(clr_uid[9:6]==4'hc);
assign clr_uid_en_grp_d = clr_uid_en &(clr_uid[9:6]==4'hd);
assign clr_uid_en_grp_e = clr_uid_en &(clr_uid[9:6]==4'he);
assign clr_uid_en_grp_f = clr_uid_en &(clr_uid[9:6]==4'hf);

assign hwrls_uid_en_grp_0 = hwrls_uid_en &(hwrls_uid[9:6]==4'h0);
assign hwrls_uid_en_grp_1 = hwrls_uid_en &(hwrls_uid[9:6]==4'h1);
assign hwrls_uid_en_grp_2 = hwrls_uid_en &(hwrls_uid[9:6]==4'h2);
assign hwrls_uid_en_grp_3 = hwrls_uid_en &(hwrls_uid[9:6]==4'h3);
assign hwrls_uid_en_grp_4 = hwrls_uid_en &(hwrls_uid[9:6]==4'h4);
assign hwrls_uid_en_grp_5 = hwrls_uid_en &(hwrls_uid[9:6]==4'h5);
assign hwrls_uid_en_grp_6 = hwrls_uid_en &(hwrls_uid[9:6]==4'h6);
assign hwrls_uid_en_grp_7 = hwrls_uid_en &(hwrls_uid[9:6]==4'h7);
assign hwrls_uid_en_grp_8 = hwrls_uid_en &(hwrls_uid[9:6]==4'h8);
assign hwrls_uid_en_grp_9 = hwrls_uid_en &(hwrls_uid[9:6]==4'h9);
assign hwrls_uid_en_grp_a = hwrls_uid_en &(hwrls_uid[9:6]==4'ha);
assign hwrls_uid_en_grp_b = hwrls_uid_en &(hwrls_uid[9:6]==4'hb);
assign hwrls_uid_en_grp_c = hwrls_uid_en &(hwrls_uid[9:6]==4'hc);
assign hwrls_uid_en_grp_d = hwrls_uid_en &(hwrls_uid[9:6]==4'hd);
assign hwrls_uid_en_grp_e = hwrls_uid_en &(hwrls_uid[9:6]==4'he);
assign hwrls_uid_en_grp_f = hwrls_uid_en &(hwrls_uid[9:6]==4'hf);

assign eng_cq_req_grp_0 = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'h0);
assign eng_cq_req_grp_1 = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'h1);
assign eng_cq_req_grp_2 = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'h2);
assign eng_cq_req_grp_3 = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'h3);
assign eng_cq_req_grp_4 = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'h4);
assign eng_cq_req_grp_5 = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'h5);
assign eng_cq_req_grp_6 = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'h6);
assign eng_cq_req_grp_7 = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'h7);
assign eng_cq_req_grp_8 = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'h8);
assign eng_cq_req_grp_9 = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'h9);
assign eng_cq_req_grp_a = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'ha);
assign eng_cq_req_grp_b = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'hb);
assign eng_cq_req_grp_c = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'hc);
assign eng_cq_req_grp_d = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'hd);
assign eng_cq_req_grp_e = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'he);
assign eng_cq_req_grp_f = eng_cq_req_supgrp &(eng_cq_req_info_st.uid[9:6]==4'hf);

assign eng_cq_ack = eng_cq_ack_grp_0|eng_cq_ack_grp_1|eng_cq_ack_grp_2|eng_cq_ack_grp_3|
                    eng_cq_ack_grp_4|eng_cq_ack_grp_5|eng_cq_ack_grp_6|eng_cq_ack_grp_7|
                    eng_cq_ack_grp_8|eng_cq_ack_grp_9|eng_cq_ack_grp_a|eng_cq_ack_grp_b|
                    eng_cq_ack_grp_c|eng_cq_ack_grp_d|eng_cq_ack_grp_e|eng_cq_ack_grp_f;

assign rls_uid_en_req[0]  = rls_uid_en_grp_0||rls_uid_en_hold[0];
assign rls_uid_en_req[1]  = rls_uid_en_grp_1||rls_uid_en_hold[1];
assign rls_uid_en_req[2]  = rls_uid_en_grp_2||rls_uid_en_hold[2];
assign rls_uid_en_req[3]  = rls_uid_en_grp_3||rls_uid_en_hold[3];
assign rls_uid_en_req[4]  = rls_uid_en_grp_4||rls_uid_en_hold[4];
assign rls_uid_en_req[5]  = rls_uid_en_grp_5||rls_uid_en_hold[5];
assign rls_uid_en_req[6]  = rls_uid_en_grp_6||rls_uid_en_hold[6];
assign rls_uid_en_req[7]  = rls_uid_en_grp_7||rls_uid_en_hold[7];
assign rls_uid_en_req[8]  = rls_uid_en_grp_8||rls_uid_en_hold[8];
assign rls_uid_en_req[9]  = rls_uid_en_grp_9||rls_uid_en_hold[9];
assign rls_uid_en_req[10] = rls_uid_en_grp_a||rls_uid_en_hold[10];
assign rls_uid_en_req[11] = rls_uid_en_grp_b||rls_uid_en_hold[11];
assign rls_uid_en_req[12] = rls_uid_en_grp_c||rls_uid_en_hold[12];
assign rls_uid_en_req[13] = rls_uid_en_grp_d||rls_uid_en_hold[13];
assign rls_uid_en_req[14] = rls_uid_en_grp_e||rls_uid_en_hold[14];
assign rls_uid_en_req[15] = rls_uid_en_grp_f||rls_uid_en_hold[15];
assign rls_uid_arb_en     = (|rls_uid_en_req) &&~rls_uid_arb_done;
assign rls_uid_en         = rls_uid_arb_done;

always_comb begin
  rls_uid = 10'h0;
  case (rls_uid_arb_sel)
    16'b0000_0000_0000_0001: rls_uid = {4'h0, rls_uid_grp_0_d};
    16'b0000_0000_0000_0010: rls_uid = {4'h1, rls_uid_grp_1_d};
    16'b0000_0000_0000_0100: rls_uid = {4'h2, rls_uid_grp_2_d};
    16'b0000_0000_0000_1000: rls_uid = {4'h3, rls_uid_grp_3_d};
    16'b0000_0000_0001_0000: rls_uid = {4'h4, rls_uid_grp_4_d};
    16'b0000_0000_0010_0000: rls_uid = {4'h5, rls_uid_grp_5_d};
    16'b0000_0000_0100_0000: rls_uid = {4'h6, rls_uid_grp_6_d};
    16'b0000_0000_1000_0000: rls_uid = {4'h7, rls_uid_grp_7_d};
    16'b0000_0001_0000_0000: rls_uid = {4'h8, rls_uid_grp_8_d};
    16'b0000_0010_0000_0000: rls_uid = {4'h9, rls_uid_grp_9_d};
    16'b0000_0100_0000_0000: rls_uid = {4'ha, rls_uid_grp_a_d};
    16'b0000_1000_0000_0000: rls_uid = {4'hb, rls_uid_grp_b_d};
    16'b0001_0000_0000_0000: rls_uid = {4'hc, rls_uid_grp_c_d};
    16'b0010_0000_0000_0000: rls_uid = {4'hd, rls_uid_grp_d_d};
    16'b0100_0000_0000_0000: rls_uid = {4'he, rls_uid_grp_e_d};
    16'b1000_0000_0000_0000: rls_uid = {4'hf, rls_uid_grp_f_d};
    default: rls_uid = 10'h0;
  endcase
end



always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_0_d <= 6'h0;
  end else if(rls_uid_en_grp_0) begin
    rls_uid_grp_0_d <= rls_uid_grp_0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_1_d <= 6'h0;
  end else if(rls_uid_en_grp_1) begin
    rls_uid_grp_1_d <= rls_uid_grp_1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_2_d <= 6'h0;
  end else if(rls_uid_en_grp_2) begin
    rls_uid_grp_2_d <= rls_uid_grp_2;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_3_d <= 6'h0;
  end else if(rls_uid_en_grp_3) begin
    rls_uid_grp_3_d <= rls_uid_grp_3;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_4_d <= 6'h0;
  end else if(rls_uid_en_grp_4) begin
    rls_uid_grp_4_d <= rls_uid_grp_4;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_5_d <= 6'h0;
  end else if(rls_uid_en_grp_5) begin
    rls_uid_grp_5_d <= rls_uid_grp_5;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_6_d <= 6'h0;
  end else if(rls_uid_en_grp_6) begin
    rls_uid_grp_6_d <= rls_uid_grp_6;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_7_d <= 6'h0;
  end else if(rls_uid_en_grp_7) begin
    rls_uid_grp_7_d <= rls_uid_grp_7;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_8_d <= 6'h0;
  end else if(rls_uid_en_grp_8) begin
    rls_uid_grp_8_d <= rls_uid_grp_8;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_9_d <= 6'h0;
  end else if(rls_uid_en_grp_9) begin
    rls_uid_grp_9_d <= rls_uid_grp_9;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_a_d <= 6'h0;
  end else if(rls_uid_en_grp_a) begin
    rls_uid_grp_a_d <= rls_uid_grp_a;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_b_d <= 6'h0;
  end else if(rls_uid_en_grp_b) begin
    rls_uid_grp_b_d <= rls_uid_grp_b;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_c_d <= 6'h0;
  end else if(rls_uid_en_grp_c) begin
    rls_uid_grp_c_d <= rls_uid_grp_c;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_d_d <= 6'h0;
  end else if(rls_uid_en_grp_d) begin
    rls_uid_grp_d_d <= rls_uid_grp_d;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_e_d <= 6'h0;
  end else if(rls_uid_en_grp_e) begin
    rls_uid_grp_e_d <= rls_uid_grp_e;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_grp_f_d <= 6'h0;
  end else if(rls_uid_en_grp_f) begin
    rls_uid_grp_f_d <= rls_uid_grp_f;
  end
end


always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_arb_done <= 1'b0;
  end else begin
    rls_uid_arb_done <= rls_uid_arb_en;
  end
end

generate for(i=0;i<16;i=i+1) begin: rls_uid_supgrp_block
  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      rls_uid_en_hold[i] <= 1'b0;
    end else if(rls_uid_en_req[i] &&~rls_uid_en_hold[i]) begin
      rls_uid_en_hold[i] <= 1'b1;
    end else if(rls_uid_arb_done &&rls_uid_arb_sel[i]) begin
      rls_uid_en_hold[i] <= 1'b0;
    end
  end
end endgenerate


assign uid_sts_core0 = (uid_select_core0[9:6]==4'h0)? uid_sts_core0_grp_0:
                       (uid_select_core0[9:6]==4'h1)? uid_sts_core0_grp_1:
                       (uid_select_core0[9:6]==4'h2)? uid_sts_core0_grp_2:
                       (uid_select_core0[9:6]==4'h3)? uid_sts_core0_grp_3:
                       (uid_select_core0[9:6]==4'h4)? uid_sts_core0_grp_4:
                       (uid_select_core0[9:6]==4'h5)? uid_sts_core0_grp_5:
                       (uid_select_core0[9:6]==4'h6)? uid_sts_core0_grp_6:
                       (uid_select_core0[9:6]==4'h7)? uid_sts_core0_grp_7:
                       (uid_select_core0[9:6]==4'h8)? uid_sts_core0_grp_8:
                       (uid_select_core0[9:6]==4'h9)? uid_sts_core0_grp_9:
                       (uid_select_core0[9:6]==4'ha)? uid_sts_core0_grp_a:
                       (uid_select_core0[9:6]==4'hb)? uid_sts_core0_grp_b:
                       (uid_select_core0[9:6]==4'hc)? uid_sts_core0_grp_c:
                       (uid_select_core0[9:6]==4'hd)? uid_sts_core0_grp_d:
                       (uid_select_core0[9:6]==4'he)? uid_sts_core0_grp_e:
                       (uid_select_core0[9:6]==4'hf)? uid_sts_core0_grp_f:19'h0;

assign uid_sts_core1 = (uid_select_core1[9:6]==4'h0)? uid_sts_core1_grp_0:
                       (uid_select_core1[9:6]==4'h1)? uid_sts_core1_grp_1:
                       (uid_select_core1[9:6]==4'h2)? uid_sts_core1_grp_2:
                       (uid_select_core1[9:6]==4'h3)? uid_sts_core1_grp_3:
                       (uid_select_core1[9:6]==4'h4)? uid_sts_core1_grp_4:
                       (uid_select_core1[9:6]==4'h5)? uid_sts_core1_grp_5:
                       (uid_select_core1[9:6]==4'h6)? uid_sts_core1_grp_6:
                       (uid_select_core1[9:6]==4'h7)? uid_sts_core1_grp_7:
                       (uid_select_core1[9:6]==4'h8)? uid_sts_core1_grp_8:
                       (uid_select_core1[9:6]==4'h9)? uid_sts_core1_grp_9:
                       (uid_select_core1[9:6]==4'ha)? uid_sts_core1_grp_a:
                       (uid_select_core1[9:6]==4'hb)? uid_sts_core1_grp_b:
                       (uid_select_core1[9:6]==4'hc)? uid_sts_core1_grp_c:
                       (uid_select_core1[9:6]==4'hd)? uid_sts_core1_grp_d:
                       (uid_select_core1[9:6]==4'he)? uid_sts_core1_grp_e:
                       (uid_select_core1[9:6]==4'hf)? uid_sts_core1_grp_f:19'h0;

assign rd_uidinfo_req = rd_uidinfo_req_grp_0|rd_uidinfo_req_grp_1|rd_uidinfo_req_grp_2|rd_uidinfo_req_grp_3|
                        rd_uidinfo_req_grp_4|rd_uidinfo_req_grp_5|rd_uidinfo_req_grp_6|rd_uidinfo_req_grp_7|
                        rd_uidinfo_req_grp_8|rd_uidinfo_req_grp_9|rd_uidinfo_req_grp_a|rd_uidinfo_req_grp_b|
                        rd_uidinfo_req_grp_c|rd_uidinfo_req_grp_d|rd_uidinfo_req_grp_e|rd_uidinfo_req_grp_f;

assign rd_uidinfo_uid = rd_uidinfo_req_grp_0? {4'h0, rd_uidinfo_uid_grp_0}:
                        rd_uidinfo_req_grp_1? {4'h1, rd_uidinfo_uid_grp_1}:
                        rd_uidinfo_req_grp_2? {4'h2, rd_uidinfo_uid_grp_2}:
                        rd_uidinfo_req_grp_3? {4'h3, rd_uidinfo_uid_grp_3}:
                        rd_uidinfo_req_grp_4? {4'h4, rd_uidinfo_uid_grp_4}:
                        rd_uidinfo_req_grp_5? {4'h5, rd_uidinfo_uid_grp_5}:
                        rd_uidinfo_req_grp_6? {4'h6, rd_uidinfo_uid_grp_6}:
                        rd_uidinfo_req_grp_7? {4'h7, rd_uidinfo_uid_grp_7}:
                        rd_uidinfo_req_grp_8? {4'h8, rd_uidinfo_uid_grp_8}:
                        rd_uidinfo_req_grp_9? {4'h9, rd_uidinfo_uid_grp_9}:
                        rd_uidinfo_req_grp_a? {4'ha, rd_uidinfo_uid_grp_a}:
                        rd_uidinfo_req_grp_b? {4'hb, rd_uidinfo_uid_grp_b}:
                        rd_uidinfo_req_grp_c? {4'hc, rd_uidinfo_uid_grp_c}:
                        rd_uidinfo_req_grp_d? {4'hd, rd_uidinfo_uid_grp_d}:
                        rd_uidinfo_req_grp_e? {4'he, rd_uidinfo_uid_grp_e}:
                        rd_uidinfo_req_grp_f? {4'hf, rd_uidinfo_uid_grp_f}: 10'h0;

assign rd_uidinfo_ack_grp_0 = rd_uidinfo_ack &rd_uidinfo_req_grp_0;
assign rd_uidinfo_ack_grp_1 = rd_uidinfo_ack &rd_uidinfo_req_grp_1;
assign rd_uidinfo_ack_grp_2 = rd_uidinfo_ack &rd_uidinfo_req_grp_2;
assign rd_uidinfo_ack_grp_3 = rd_uidinfo_ack &rd_uidinfo_req_grp_3;
assign rd_uidinfo_ack_grp_4 = rd_uidinfo_ack &rd_uidinfo_req_grp_4;
assign rd_uidinfo_ack_grp_5 = rd_uidinfo_ack &rd_uidinfo_req_grp_5;
assign rd_uidinfo_ack_grp_6 = rd_uidinfo_ack &rd_uidinfo_req_grp_6;
assign rd_uidinfo_ack_grp_7 = rd_uidinfo_ack &rd_uidinfo_req_grp_7;
assign rd_uidinfo_ack_grp_8 = rd_uidinfo_ack &rd_uidinfo_req_grp_8;
assign rd_uidinfo_ack_grp_9 = rd_uidinfo_ack &rd_uidinfo_req_grp_9;
assign rd_uidinfo_ack_grp_a = rd_uidinfo_ack &rd_uidinfo_req_grp_a;
assign rd_uidinfo_ack_grp_b = rd_uidinfo_ack &rd_uidinfo_req_grp_b;
assign rd_uidinfo_ack_grp_c = rd_uidinfo_ack &rd_uidinfo_req_grp_c;
assign rd_uidinfo_ack_grp_d = rd_uidinfo_ack &rd_uidinfo_req_grp_d;
assign rd_uidinfo_ack_grp_e = rd_uidinfo_ack &rd_uidinfo_req_grp_e;
assign rd_uidinfo_ack_grp_f = rd_uidinfo_ack &rd_uidinfo_req_grp_f;


nvmc_drbb_lensts_grp u_drbb_lensts_grp_0 (
  .eng_cq_req_grp   (eng_cq_req_grp_0     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_0     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_0     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_0     ),
  .rls_uid          (rls_uid_grp_0        ),
  .clr_uid_en       (clr_uid_en_grp_0     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_0   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_0  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_0  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_0 ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_0 ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_0 ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_1 (
  .eng_cq_req_grp   (eng_cq_req_grp_1     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_1     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_1     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_1     ),
  .rls_uid          (rls_uid_grp_1        ),
  .clr_uid_en       (clr_uid_en_grp_1     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_1   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_1  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_1  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_1 ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_1 ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_1 ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_2 (
  .eng_cq_req_grp   (eng_cq_req_grp_2     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_2     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_2     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_2     ),
  .rls_uid          (rls_uid_grp_2        ),
  .clr_uid_en       (clr_uid_en_grp_2     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_2   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_2  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_2  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_2 ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_2 ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_2 ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_3 (
  .eng_cq_req_grp   (eng_cq_req_grp_3     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_3     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_3     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_3     ),
  .rls_uid          (rls_uid_grp_3        ),
  .clr_uid_en       (clr_uid_en_grp_3     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_3   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_3  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_3  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_3 ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_3 ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_3 ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_4 (
  .eng_cq_req_grp   (eng_cq_req_grp_4     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_4     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_4     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_4     ),
  .rls_uid          (rls_uid_grp_4        ),
  .clr_uid_en       (clr_uid_en_grp_4     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_4   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_4  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_4  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_4 ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_4 ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_4 ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_5 (
  .eng_cq_req_grp   (eng_cq_req_grp_5     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_5     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_5     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_5     ),
  .rls_uid          (rls_uid_grp_5        ),
  .clr_uid_en       (clr_uid_en_grp_5     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_5   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_5  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_5  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_5 ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_5 ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_5 ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_6 (
  .eng_cq_req_grp   (eng_cq_req_grp_6     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_6     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_6     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_6     ),
  .rls_uid          (rls_uid_grp_6        ),
  .clr_uid_en       (clr_uid_en_grp_6     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_6   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_6  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_6  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_6 ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_6 ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_6 ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_7 (
  .eng_cq_req_grp   (eng_cq_req_grp_7     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_7     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_7     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_7     ),
  .rls_uid          (rls_uid_grp_7        ),
  .clr_uid_en       (clr_uid_en_grp_7     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_7   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_7  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_7  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_7 ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_7 ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_7 ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_8 (
  .eng_cq_req_grp   (eng_cq_req_grp_8     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_8     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_8     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_8     ),
  .rls_uid          (rls_uid_grp_8        ),
  .clr_uid_en       (clr_uid_en_grp_8     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_8   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_8  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_8  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_8 ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_8 ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_8 ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_9 (
  .eng_cq_req_grp   (eng_cq_req_grp_9     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_9     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_9     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_9     ),
  .rls_uid          (rls_uid_grp_9        ),
  .clr_uid_en       (clr_uid_en_grp_9     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_9   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_9  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_9  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_9 ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_9 ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_9 ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_a (
  .eng_cq_req_grp   (eng_cq_req_grp_a     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_a     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_a     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_a     ),
  .rls_uid          (rls_uid_grp_a        ),
  .clr_uid_en       (clr_uid_en_grp_a     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_a   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_a  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_a  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_a ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_a ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_a ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_b (
  .eng_cq_req_grp   (eng_cq_req_grp_b     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_b     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_b     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_b     ),
  .rls_uid          (rls_uid_grp_b        ),
  .clr_uid_en       (clr_uid_en_grp_b     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_b   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_b  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_b  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_b ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_b ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_b ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_c (
  .eng_cq_req_grp   (eng_cq_req_grp_c     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_c     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_c     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_c     ),
  .rls_uid          (rls_uid_grp_c        ),
  .clr_uid_en       (clr_uid_en_grp_c     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_c   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_c  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_c  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_c ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_c ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_c ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_d (
  .eng_cq_req_grp   (eng_cq_req_grp_d     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_d     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_d     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_d     ),
  .rls_uid          (rls_uid_grp_d        ),
  .clr_uid_en       (clr_uid_en_grp_d     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_d   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_d  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_d  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_d ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_d ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_d ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_e (
  .eng_cq_req_grp   (eng_cq_req_grp_e     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_e     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_e     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_e     ),
  .rls_uid          (rls_uid_grp_e        ),
  .clr_uid_en       (clr_uid_en_grp_e     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_e   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_e  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_e  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_e ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_e ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_e ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_lensts_grp u_drbb_lensts_grp_f (
  .eng_cq_req_grp   (eng_cq_req_grp_f     ),
  .eng_cq_req_info  (eng_cq_req_info_st   ),
  .eng_cq_ack       (eng_cq_ack_grp_f     ),
  .cfg_uid_en_grp   (cfg_uid_en_grp_f     ),
  .cfg_uid_prtinfo  (cfg_uid_prtinfo_st   ),
  .rls_uid_en       (rls_uid_en_grp_f     ),
  .rls_uid          (rls_uid_grp_f        ),
  .clr_uid_en       (clr_uid_en_grp_f     ),
  .clr_uid          (clr_uid[5:0]         ),
  .hwrls_uid_en     (hwrls_uid_en_grp_f   ),
  .hwrls_uid        (hwrls_uid[5:0]       ),
  .uid_select_core0 (uid_select_core0[5:0]),
  .uid_sts_core0    (uid_sts_core0_grp_f  ),
  .uid_select_core1 (uid_select_core1[5:0]),
  .uid_sts_core1    (uid_sts_core1_grp_f  ),
  .rd_uidinfo_req   (rd_uidinfo_req_grp_f ),
  .rd_uidinfo_uid   (rd_uidinfo_uid_grp_f ),
  .rd_uidinfo_ack   (rd_uidinfo_ack_grp_f ),
  .test_mode        (test_mode            ),
  .scan_en          (scan_en              ),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_drbb_arb16  u_drbb_arb16(
  .clk     (clk               ),
  .rst_n   (rst_n             ),
  .req_sel (rls_uid_arb_sel   ),
  .req_0   (rls_uid_en_req[0] ),
  .req_1   (rls_uid_en_req[1] ),
  .req_2   (rls_uid_en_req[2] ),
  .req_3   (rls_uid_en_req[3] ),
  .req_4   (rls_uid_en_req[4] ),
  .req_5   (rls_uid_en_req[5] ),
  .req_6   (rls_uid_en_req[6] ),
  .req_7   (rls_uid_en_req[7] ),
  .req_8   (rls_uid_en_req[8] ),
  .req_9   (rls_uid_en_req[9] ),
  .req_10  (rls_uid_en_req[10]),
  .req_11  (rls_uid_en_req[11]),
  .req_12  (rls_uid_en_req[12]),
  .req_13  (rls_uid_en_req[13]),
  .req_14  (rls_uid_en_req[14]),
  .req_15  (rls_uid_en_req[15]),
  .arb_en  (rls_uid_arb_en    )
);
endmodule
