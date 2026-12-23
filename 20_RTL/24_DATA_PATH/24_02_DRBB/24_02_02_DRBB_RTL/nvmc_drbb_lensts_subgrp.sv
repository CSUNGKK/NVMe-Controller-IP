`include "nvmc_drbb_def.svh"
module nvmc_drbb_lensts_subgrp
(
 input                      eng_cq_req_subgrp,
 input        [9+11-1:0]    eng_cq_req_info,
 output logic               eng_cq_ack,

 input                      cfg_uid_en_subgrp,
 input        [1+16+11-1:0] cfg_uid_prtinfo,

 output logic               rls_uid_en,
 output logic [3:0]         rls_uid,

 input                      clr_uid_en,
 input        [3:0]         clr_uid,
 input                      hwrls_uid_en,
 input        [3:0]         hwrls_uid,

 input        [3:0]         uid_select_core0,
 output logic [18:0]        uid_sts_core0,
 input        [3:0]         uid_select_core1,
 output logic [18:0]        uid_sts_core1,

 output logic               rd_uidinfo_req,
 output logic [3:0]         rd_uidinfo_uid,
 input                      rd_uidinfo_ack,

 input                      test_mode,
 input                      scan_en,

 input                      clk,
 input                      rst_n
);

`define NVMC_DRBB_DEF_STRUCT
`include "nvmc_drbb_def.svh"
`undef NVMC_DRBB_DEF_STRUCT
logic        cfg_uid_en_0;
logic        cfg_uid_en_1;
logic        cfg_uid_en_2;
logic        cfg_uid_en_3;
logic        cfg_uid_en_4;
logic        cfg_uid_en_5;
logic        cfg_uid_en_6;
logic        cfg_uid_en_7;
logic        cfg_uid_en_8;
logic        cfg_uid_en_9;
logic        cfg_uid_en_a;
logic        cfg_uid_en_b;
logic        cfg_uid_en_c;
logic        cfg_uid_en_d;
logic        cfg_uid_en_e;
logic        cfg_uid_en_f;

logic        clr_uid_en_0;
logic        clr_uid_en_1;
logic        clr_uid_en_2;
logic        clr_uid_en_3;
logic        clr_uid_en_4;
logic        clr_uid_en_5;
logic        clr_uid_en_6;
logic        clr_uid_en_7;
logic        clr_uid_en_8;
logic        clr_uid_en_9;
logic        clr_uid_en_a;
logic        clr_uid_en_b;
logic        clr_uid_en_c;
logic        clr_uid_en_d;
logic        clr_uid_en_e;
logic        clr_uid_en_f;

logic        hwrls_uid_en_0;
logic        hwrls_uid_en_1;
logic        hwrls_uid_en_2;
logic        hwrls_uid_en_3;
logic        hwrls_uid_en_4;
logic        hwrls_uid_en_5;
logic        hwrls_uid_en_6;
logic        hwrls_uid_en_7;
logic        hwrls_uid_en_8;
logic        hwrls_uid_en_9;
logic        hwrls_uid_en_a;
logic        hwrls_uid_en_b;
logic        hwrls_uid_en_c;
logic        hwrls_uid_en_d;
logic        hwrls_uid_en_e;
logic        hwrls_uid_en_f;

logic        eng_cq_req_0;
logic        eng_cq_req_1;
logic        eng_cq_req_2;
logic        eng_cq_req_3;
logic        eng_cq_req_4;
logic        eng_cq_req_5;
logic        eng_cq_req_6;
logic        eng_cq_req_7;
logic        eng_cq_req_8;
logic        eng_cq_req_9;
logic        eng_cq_req_a;
logic        eng_cq_req_b;
logic        eng_cq_req_c;
logic        eng_cq_req_d;
logic        eng_cq_req_e;
logic        eng_cq_req_f;

logic        eng_cq_ack_0;
logic        eng_cq_ack_1;
logic        eng_cq_ack_2;
logic        eng_cq_ack_3;
logic        eng_cq_ack_4;
logic        eng_cq_ack_5;
logic        eng_cq_ack_6;
logic        eng_cq_ack_7;
logic        eng_cq_ack_8;
logic        eng_cq_ack_9;
logic        eng_cq_ack_a;
logic        eng_cq_ack_b;
logic        eng_cq_ack_c;
logic        eng_cq_ack_d;
logic        eng_cq_ack_e;
logic        eng_cq_ack_f;

logic        rls_uid_en_0;
logic        rls_uid_en_1;
logic        rls_uid_en_2;
logic        rls_uid_en_3;
logic        rls_uid_en_4;
logic        rls_uid_en_5;
logic        rls_uid_en_6;
logic        rls_uid_en_7;
logic        rls_uid_en_8;
logic        rls_uid_en_9;
logic        rls_uid_en_a;
logic        rls_uid_en_b;
logic        rls_uid_en_c;
logic        rls_uid_en_d;
logic        rls_uid_en_e;
logic        rls_uid_en_f;

logic [18:0] uid_sts_0;
logic [18:0] uid_sts_1;
logic [18:0] uid_sts_2;
logic [18:0] uid_sts_3;
logic [18:0] uid_sts_4;
logic [18:0] uid_sts_5;
logic [18:0] uid_sts_6;
logic [18:0] uid_sts_7;
logic [18:0] uid_sts_8;
logic [18:0] uid_sts_9;
logic [18:0] uid_sts_a;
logic [18:0] uid_sts_b;
logic [18:0] uid_sts_c;
logic [18:0] uid_sts_d;
logic [18:0] uid_sts_e;
logic [18:0] uid_sts_f;

logic        rd_uidinfo_req_0;
logic        rd_uidinfo_req_1;
logic        rd_uidinfo_req_2;
logic        rd_uidinfo_req_3;
logic        rd_uidinfo_req_4;
logic        rd_uidinfo_req_5;
logic        rd_uidinfo_req_6;
logic        rd_uidinfo_req_7;
logic        rd_uidinfo_req_8;
logic        rd_uidinfo_req_9;
logic        rd_uidinfo_req_a;
logic        rd_uidinfo_req_b;
logic        rd_uidinfo_req_c;
logic        rd_uidinfo_req_d;
logic        rd_uidinfo_req_e;
logic        rd_uidinfo_req_f;

logic [15:0] rls_uid_en_hold;
logic [15:0] rls_uid_en_req;
logic        rls_uid_arb_en;
logic        rls_uid_arb_done;
logic [15:0] rls_uid_arb_sel;
genvar            i;

cq_req_info_s     eng_cq_req_info_st;
cfg_uid_prtinfo_s cfg_uid_prtinfo_st;


assign cfg_uid_prtinfo_st = cfg_uid_prtinfo;
assign eng_cq_req_info_st = eng_cq_req_info;

assign cfg_uid_en_0 = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'h0);
assign cfg_uid_en_1 = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'h1);
assign cfg_uid_en_2 = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'h2);
assign cfg_uid_en_3 = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'h3);
assign cfg_uid_en_4 = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'h4);
assign cfg_uid_en_5 = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'h5);
assign cfg_uid_en_6 = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'h6);
assign cfg_uid_en_7 = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'h7);
assign cfg_uid_en_8 = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'h8);
assign cfg_uid_en_9 = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'h9);
assign cfg_uid_en_a = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'ha);
assign cfg_uid_en_b = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'hb);
assign cfg_uid_en_c = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'hc);
assign cfg_uid_en_d = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'hd);
assign cfg_uid_en_e = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'he);
assign cfg_uid_en_f = cfg_uid_en_subgrp &(cfg_uid_prtinfo_st.uid[3:0]==4'hf);

assign clr_uid_en_0   = clr_uid_en &(clr_uid[3:0]==4'h0);
assign clr_uid_en_1   = clr_uid_en &(clr_uid[3:0]==4'h1);
assign clr_uid_en_2   = clr_uid_en &(clr_uid[3:0]==4'h2);
assign clr_uid_en_3   = clr_uid_en &(clr_uid[3:0]==4'h3);
assign clr_uid_en_4   = clr_uid_en &(clr_uid[3:0]==4'h4);
assign clr_uid_en_5   = clr_uid_en &(clr_uid[3:0]==4'h5);
assign clr_uid_en_6   = clr_uid_en &(clr_uid[3:0]==4'h6);
assign clr_uid_en_7   = clr_uid_en &(clr_uid[3:0]==4'h7);
assign clr_uid_en_8   = clr_uid_en &(clr_uid[3:0]==4'h8);
assign clr_uid_en_9   = clr_uid_en &(clr_uid[3:0]==4'h9);
assign clr_uid_en_a   = clr_uid_en &(clr_uid[3:0]==4'ha);
assign clr_uid_en_b   = clr_uid_en &(clr_uid[3:0]==4'hb);
assign clr_uid_en_c   = clr_uid_en &(clr_uid[3:0]==4'hc);
assign clr_uid_en_d   = clr_uid_en &(clr_uid[3:0]==4'hd);
assign clr_uid_en_e   = clr_uid_en &(clr_uid[3:0]==4'he);
assign clr_uid_en_f   = clr_uid_en &(clr_uid[3:0]==4'hf);
assign hwrls_uid_en_0 = hwrls_uid_en &(hwrls_uid[3:0]==4'h0);
assign hwrls_uid_en_1 = hwrls_uid_en &(hwrls_uid[3:0]==4'h1);
assign hwrls_uid_en_2 = hwrls_uid_en &(hwrls_uid[3:0]==4'h2);
assign hwrls_uid_en_3 = hwrls_uid_en &(hwrls_uid[3:0]==4'h3);
assign hwrls_uid_en_4 = hwrls_uid_en &(hwrls_uid[3:0]==4'h4);
assign hwrls_uid_en_5 = hwrls_uid_en &(hwrls_uid[3:0]==4'h5);
assign hwrls_uid_en_6 = hwrls_uid_en &(hwrls_uid[3:0]==4'h6);
assign hwrls_uid_en_7 = hwrls_uid_en &(hwrls_uid[3:0]==4'h7);
assign hwrls_uid_en_8 = hwrls_uid_en &(hwrls_uid[3:0]==4'h8);
assign hwrls_uid_en_9 = hwrls_uid_en &(hwrls_uid[3:0]==4'h9);
assign hwrls_uid_en_a = hwrls_uid_en &(hwrls_uid[3:0]==4'ha);
assign hwrls_uid_en_b = hwrls_uid_en &(hwrls_uid[3:0]==4'hb);
assign hwrls_uid_en_c = hwrls_uid_en &(hwrls_uid[3:0]==4'hc);
assign hwrls_uid_en_d = hwrls_uid_en &(hwrls_uid[3:0]==4'hd);
assign hwrls_uid_en_e = hwrls_uid_en &(hwrls_uid[3:0]==4'he);
assign hwrls_uid_en_f = hwrls_uid_en &(hwrls_uid[3:0]==4'hf);

assign eng_cq_req_0 = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'h0);
assign eng_cq_req_1 = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'h1);
assign eng_cq_req_2 = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'h2);
assign eng_cq_req_3 = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'h3);
assign eng_cq_req_4 = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'h4);
assign eng_cq_req_5 = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'h5);
assign eng_cq_req_6 = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'h6);
assign eng_cq_req_7 = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'h7);
assign eng_cq_req_8 = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'h8);
assign eng_cq_req_9 = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'h9);
assign eng_cq_req_a = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'ha);
assign eng_cq_req_b = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'hb);
assign eng_cq_req_c = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'hc);
assign eng_cq_req_d = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'hd);
assign eng_cq_req_e = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'he);
assign eng_cq_req_f = eng_cq_req_subgrp &(eng_cq_req_info_st.uid[3:0]==4'hf);

assign eng_cq_ack = eng_cq_ack_0|eng_cq_ack_1|eng_cq_ack_2|eng_cq_ack_3|
                    eng_cq_ack_4|eng_cq_ack_5|eng_cq_ack_6|eng_cq_ack_7|
                    eng_cq_ack_8|eng_cq_ack_9|eng_cq_ack_a|eng_cq_ack_b|
                    eng_cq_ack_c|eng_cq_ack_d|eng_cq_ack_e|eng_cq_ack_f;

assign rls_uid_en_req[0]  = rls_uid_en_0||rls_uid_en_hold[0];
assign rls_uid_en_req[1]  = rls_uid_en_1||rls_uid_en_hold[1];
assign rls_uid_en_req[2]  = rls_uid_en_2||rls_uid_en_hold[2];
assign rls_uid_en_req[3]  = rls_uid_en_3||rls_uid_en_hold[3];
assign rls_uid_en_req[4]  = rls_uid_en_4||rls_uid_en_hold[4];
assign rls_uid_en_req[5]  = rls_uid_en_5||rls_uid_en_hold[5];
assign rls_uid_en_req[6]  = rls_uid_en_6||rls_uid_en_hold[6];
assign rls_uid_en_req[7]  = rls_uid_en_7||rls_uid_en_hold[7];
assign rls_uid_en_req[8]  = rls_uid_en_8||rls_uid_en_hold[8];
assign rls_uid_en_req[9]  = rls_uid_en_9||rls_uid_en_hold[9];
assign rls_uid_en_req[10] = rls_uid_en_a||rls_uid_en_hold[10];
assign rls_uid_en_req[11] = rls_uid_en_b||rls_uid_en_hold[11];
assign rls_uid_en_req[12] = rls_uid_en_c||rls_uid_en_hold[12];
assign rls_uid_en_req[13] = rls_uid_en_d||rls_uid_en_hold[13];
assign rls_uid_en_req[14] = rls_uid_en_e||rls_uid_en_hold[14];
assign rls_uid_en_req[15] = rls_uid_en_f||rls_uid_en_hold[15];
assign rls_uid_arb_en     = (|rls_uid_en_req) &&~rls_uid_arb_done;
assign rls_uid_en         = rls_uid_arb_done;

always_comb begin
  rls_uid = 4'h0;
  case (rls_uid_arb_sel)
    16'b0000_0000_0000_0001: rls_uid = 4'h0;
    16'b0000_0000_0000_0010: rls_uid = 4'h1;
    16'b0000_0000_0000_0100: rls_uid = 4'h2;
    16'b0000_0000_0000_1000: rls_uid = 4'h3;
    16'b0000_0000_0001_0000: rls_uid = 4'h4;
    16'b0000_0000_0010_0000: rls_uid = 4'h5;
    16'b0000_0000_0100_0000: rls_uid = 4'h6;
    16'b0000_0000_1000_0000: rls_uid = 4'h7;
    16'b0000_0001_0000_0000: rls_uid = 4'h8;
    16'b0000_0010_0000_0000: rls_uid = 4'h9;
    16'b0000_0100_0000_0000: rls_uid = 4'ha;
    16'b0000_1000_0000_0000: rls_uid = 4'hb;
    16'b0001_0000_0000_0000: rls_uid = 4'hc;
    16'b0010_0000_0000_0000: rls_uid = 4'hd;
    16'b0100_0000_0000_0000: rls_uid = 4'he;
    16'b1000_0000_0000_0000: rls_uid = 4'hf;
    default: rls_uid = 4'h0;
  endcase
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_arb_done <= 1'b0;
  end else begin
    rls_uid_arb_done <= rls_uid_arb_en;
  end
end

generate for(i=0;i<16;i=i+1) begin: rls_uid_subgrp_block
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

assign uid_sts_core0 = (uid_select_core0==4'h0)? uid_sts_0:
                       (uid_select_core0==4'h1)? uid_sts_1:
                       (uid_select_core0==4'h2)? uid_sts_2:
                       (uid_select_core0==4'h3)? uid_sts_3:
                       (uid_select_core0==4'h4)? uid_sts_4:
                       (uid_select_core0==4'h5)? uid_sts_5:
                       (uid_select_core0==4'h6)? uid_sts_6:
                       (uid_select_core0==4'h7)? uid_sts_7:
                       (uid_select_core0==4'h8)? uid_sts_8:
                       (uid_select_core0==4'h9)? uid_sts_9:
                       (uid_select_core0==4'ha)? uid_sts_a:
                       (uid_select_core0==4'hb)? uid_sts_b:
                       (uid_select_core0==4'hc)? uid_sts_c:
                       (uid_select_core0==4'hd)? uid_sts_d:
                       (uid_select_core0==4'he)? uid_sts_e:
                       (uid_select_core0==4'hf)? uid_sts_f:19'h0;
assign uid_sts_core1 = (uid_select_core1==4'h0)? uid_sts_0:
                       (uid_select_core1==4'h1)? uid_sts_1:
                       (uid_select_core1==4'h2)? uid_sts_2:
                       (uid_select_core1==4'h3)? uid_sts_3:
                       (uid_select_core1==4'h4)? uid_sts_4:
                       (uid_select_core1==4'h5)? uid_sts_5:
                       (uid_select_core1==4'h6)? uid_sts_6:
                       (uid_select_core1==4'h7)? uid_sts_7:
                       (uid_select_core1==4'h8)? uid_sts_8:
                       (uid_select_core1==4'h9)? uid_sts_9:
                       (uid_select_core1==4'ha)? uid_sts_a:
                       (uid_select_core1==4'hb)? uid_sts_b:
                       (uid_select_core1==4'hc)? uid_sts_c:
                       (uid_select_core1==4'hd)? uid_sts_d:
                       (uid_select_core1==4'he)? uid_sts_e:
                       (uid_select_core1==4'hf)? uid_sts_f:19'h0;

assign rd_uidinfo_req = rd_uidinfo_req_0|rd_uidinfo_req_1|rd_uidinfo_req_2|rd_uidinfo_req_3|
                        rd_uidinfo_req_4|rd_uidinfo_req_5|rd_uidinfo_req_6|rd_uidinfo_req_7|
                        rd_uidinfo_req_8|rd_uidinfo_req_9|rd_uidinfo_req_a|rd_uidinfo_req_b|
                        rd_uidinfo_req_c|rd_uidinfo_req_d|rd_uidinfo_req_e|rd_uidinfo_req_f;

assign rd_uidinfo_uid = rd_uidinfo_req_0? 4'h0:
                        rd_uidinfo_req_1? 4'h1:
                        rd_uidinfo_req_2? 4'h2:
                        rd_uidinfo_req_3? 4'h3:
                        rd_uidinfo_req_4? 4'h4:
                        rd_uidinfo_req_5? 4'h5:
                        rd_uidinfo_req_6? 4'h6:
                        rd_uidinfo_req_7? 4'h7:
                        rd_uidinfo_req_8? 4'h8:
                        rd_uidinfo_req_9? 4'h9:
                        rd_uidinfo_req_a? 4'ha:
                        rd_uidinfo_req_b? 4'hb:
                        rd_uidinfo_req_c? 4'hc:
                        rd_uidinfo_req_d? 4'hd:
                        rd_uidinfo_req_e? 4'he:
                        rd_uidinfo_req_f? 4'hf: 4'h0;


nvmc_drbb_lensts u_drbb_lensts_0(
  .eng_cq_req      (eng_cq_req_0      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_0      ),
  .cfg_uid_en      (cfg_uid_en_0      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_0      ),
  .uid_sts         (uid_sts_0         ),
  .clr_uid_en      (clr_uid_en_0      ),
  .hwrls_uid_en    (hwrls_uid_en_0    ),
  .rd_uidinfo_req  (rd_uidinfo_req_0  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);

nvmc_drbb_lensts u_drbb_lensts_1(
  .eng_cq_req      (eng_cq_req_1      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_1      ),
  .cfg_uid_en      (cfg_uid_en_1      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_1      ),
  .uid_sts         (uid_sts_1         ),
  .clr_uid_en      (clr_uid_en_1      ),
  .hwrls_uid_en    (hwrls_uid_en_1    ),
  .rd_uidinfo_req  (rd_uidinfo_req_1  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);

nvmc_drbb_lensts u_drbb_lensts_2(
  .eng_cq_req      (eng_cq_req_2      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_2      ),
  .cfg_uid_en      (cfg_uid_en_2      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_2      ),
  .uid_sts         (uid_sts_2         ),
  .clr_uid_en      (clr_uid_en_2      ),
  .hwrls_uid_en    (hwrls_uid_en_2    ),
  .rd_uidinfo_req  (rd_uidinfo_req_2  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);

nvmc_drbb_lensts u_drbb_lensts_3(
  .eng_cq_req      (eng_cq_req_3      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_3      ),
  .cfg_uid_en      (cfg_uid_en_3      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_3      ),
  .uid_sts         (uid_sts_3         ),
  .clr_uid_en      (clr_uid_en_3      ),
  .hwrls_uid_en    (hwrls_uid_en_3    ),
  .rd_uidinfo_req  (rd_uidinfo_req_3  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_4(
  .eng_cq_req      (eng_cq_req_4      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_4      ),
  .cfg_uid_en      (cfg_uid_en_4      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_4      ),
  .uid_sts         (uid_sts_4         ),
  .clr_uid_en      (clr_uid_en_4      ),
  .hwrls_uid_en    (hwrls_uid_en_4    ),
  .rd_uidinfo_req  (rd_uidinfo_req_4  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_5(
  .eng_cq_req      (eng_cq_req_5      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_5      ),
  .cfg_uid_en      (cfg_uid_en_5      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_5      ),
  .uid_sts         (uid_sts_5         ),
  .clr_uid_en      (clr_uid_en_5      ),
  .hwrls_uid_en    (hwrls_uid_en_5    ),
  .rd_uidinfo_req  (rd_uidinfo_req_5  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_6(
  .eng_cq_req      (eng_cq_req_6      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_6      ),
  .cfg_uid_en      (cfg_uid_en_6      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_6      ),
  .uid_sts         (uid_sts_6         ),
  .clr_uid_en      (clr_uid_en_6      ),
  .hwrls_uid_en    (hwrls_uid_en_6    ),
  .rd_uidinfo_req  (rd_uidinfo_req_6  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_7(
  .eng_cq_req      (eng_cq_req_7      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_7      ),
  .cfg_uid_en      (cfg_uid_en_7      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_7      ),
  .uid_sts         (uid_sts_7         ),
  .clr_uid_en      (clr_uid_en_7      ),
  .hwrls_uid_en    (hwrls_uid_en_7    ),
  .rd_uidinfo_req  (rd_uidinfo_req_7  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_8(
  .eng_cq_req      (eng_cq_req_8      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_8      ),
  .cfg_uid_en      (cfg_uid_en_8      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_8      ),
  .uid_sts         (uid_sts_8         ),
  .clr_uid_en      (clr_uid_en_8      ),
  .hwrls_uid_en    (hwrls_uid_en_8    ),
  .rd_uidinfo_req  (rd_uidinfo_req_8  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_9(
  .eng_cq_req      (eng_cq_req_9      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_9      ),
  .cfg_uid_en      (cfg_uid_en_9      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_9      ),
  .uid_sts         (uid_sts_9         ),
  .clr_uid_en      (clr_uid_en_9      ),
  .hwrls_uid_en    (hwrls_uid_en_9    ),
  .rd_uidinfo_req  (rd_uidinfo_req_9  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_a(
  .eng_cq_req      (eng_cq_req_a      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_a      ),
  .cfg_uid_en      (cfg_uid_en_a      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_a      ),
  .uid_sts         (uid_sts_a         ),
  .clr_uid_en      (clr_uid_en_a      ),
  .hwrls_uid_en    (hwrls_uid_en_a    ),
  .rd_uidinfo_req  (rd_uidinfo_req_a  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_b(
  .eng_cq_req      (eng_cq_req_b      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_b      ),
  .cfg_uid_en      (cfg_uid_en_b      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_b      ),
  .uid_sts         (uid_sts_b         ),
  .clr_uid_en      (clr_uid_en_b      ),
  .hwrls_uid_en    (hwrls_uid_en_b    ),
  .rd_uidinfo_req  (rd_uidinfo_req_b  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_c(
  .eng_cq_req      (eng_cq_req_c      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_c      ),
  .cfg_uid_en      (cfg_uid_en_c      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_c      ),
  .uid_sts         (uid_sts_c         ),
  .clr_uid_en      (clr_uid_en_c      ),
  .hwrls_uid_en    (hwrls_uid_en_c    ),
  .rd_uidinfo_req  (rd_uidinfo_req_c  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_d(
  .eng_cq_req      (eng_cq_req_d      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_d      ),
  .cfg_uid_en      (cfg_uid_en_d      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_d      ),
  .uid_sts         (uid_sts_d         ),
  .clr_uid_en      (clr_uid_en_d      ),
  .hwrls_uid_en    (hwrls_uid_en_d    ),
  .rd_uidinfo_req  (rd_uidinfo_req_d  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_e(
  .eng_cq_req      (eng_cq_req_e      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_e      ),
  .cfg_uid_en      (cfg_uid_en_e      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_e      ),
  .uid_sts         (uid_sts_e         ),
  .clr_uid_en      (clr_uid_en_e      ),
  .hwrls_uid_en    (hwrls_uid_en_e    ),
  .rd_uidinfo_req  (rd_uidinfo_req_e  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
);
nvmc_drbb_lensts u_drbb_lensts_f(
  .eng_cq_req      (eng_cq_req_f      ),
  .eng_cq_req_info (eng_cq_req_info_st),
  .eng_cq_ack      (eng_cq_ack_f      ),
  .cfg_uid_en      (cfg_uid_en_f      ),
  .cfg_uid_prtinfo (cfg_uid_prtinfo_st),
  .rls_uid_en      (rls_uid_en_f      ),
  .uid_sts         (uid_sts_f         ),
  .clr_uid_en      (clr_uid_en_f      ),
  .hwrls_uid_en    (hwrls_uid_en_f    ),
  .rd_uidinfo_req  (rd_uidinfo_req_f  ),
  .rd_uidinfo_ack  (rd_uidinfo_ack    ),
  .test_mode       (test_mode         ),
  .scan_en         (scan_en           ),
  .clk             (clk               ),
  .rst_n           (rst_n             )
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
