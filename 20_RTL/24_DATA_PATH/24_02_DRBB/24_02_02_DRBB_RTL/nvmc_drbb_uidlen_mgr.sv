`include "nvmc_drbb_def.svh"
module nvmc_drbb_uidlen_mgr
(
  input                      eng_cq_req,
  input        [9+11-1:0]    eng_cq_req_info,
  output logic               eng_cq_ack,

  input                      cfg_uid_en,
  input        [1+16+11-1:0] cfg_uid_prtinfo,

  output logic               rls_uid_en,
  output logic [10:0]        rls_uid,

  input                      clr_uid_en,
  input        [10:0]        clr_uid,
  input                      hwrls_uid_en,
  input        [10:0]        hwrls_uid,

  input        [10:0]        uid_select_core0,
  output logic [18:0]        uid_sts_core0,
  input        [10:0]        uid_select_core1,
  output logic [18:0]        uid_sts_core1,

  output logic               rd_uidinfo_req,
  output logic [10:0]        rd_uidinfo_uid,
  input                      rd_uidinfo_ack,

  input                      test_mode,
  input                      scan_en,

  input                      clk,
  input                      rst_n
 );

`define NVMC_DRBB_DEF_STRUCT
`include "nvmc_drbb_def.svh"
`undef NVMC_DRBB_DEF_STRUCT
logic        cfg_uid_en_supgrp_0;
logic        cfg_uid_en_supgrp_1;

logic        clr_uid_en_supgrp_0;
logic        clr_uid_en_supgrp_1;
logic        hwrls_uid_en_supgrp_0;
logic        hwrls_uid_en_supgrp_1;

logic        eng_cq_req_supgrp_0;
logic        eng_cq_req_supgrp_1;
logic        eng_cq_ack_supgrp_0;
logic        eng_cq_ack_supgrp_1;

logic        rls_uid_en_supgrp_0;
logic        rls_uid_en_supgrp_1;
logic [9:0]  rls_uid_supgrp_0;
logic [9:0]  rls_uid_supgrp_1;
logic [9:0]  rls_uid_supgrp_0_d;
logic [9:0]  rls_uid_supgrp_1_d;

logic [18:0] uid_sts_core0_supgrp_0;
logic [18:0] uid_sts_core0_supgrp_1;
logic [18:0] uid_sts_core1_supgrp_0;
logic [18:0] uid_sts_core1_supgrp_1;

logic        rd_uidinfo_req_supgrp_0;
logic        rd_uidinfo_req_supgrp_1;
logic        rd_uidinfo_ack_supgrp_0;
logic        rd_uidinfo_ack_supgrp_1;
logic [9:0]  rd_uidinfo_uid_supgrp_0;
logic [9:0]  rd_uidinfo_uid_supgrp_1;

logic [1:0]  rls_uid_en_req;
logic [1:0]  rls_uid_en_hold;
logic [1:0]  rls_uid_arb_sel;
logic        rls_uid_arb_en;
logic        rls_uid_arb_done;
genvar             i;

cq_req_info_s      eng_cq_req_info_st;
cfg_uid_prtinfo_s  cfg_uid_prtinfo_st;


assign cfg_uid_prtinfo_st  = cfg_uid_prtinfo;
assign eng_cq_req_info_st  = eng_cq_req_info;
assign cfg_uid_en_supgrp_0 = cfg_uid_en &(cfg_uid_prtinfo_st.uid[10]==1'b0);
assign cfg_uid_en_supgrp_1 = cfg_uid_en &(cfg_uid_prtinfo_st.uid[10]==1'b1);


assign clr_uid_en_supgrp_0   = clr_uid_en &(clr_uid[10]==1'b0);
assign clr_uid_en_supgrp_1   = clr_uid_en &(clr_uid[10]==1'b1);
assign hwrls_uid_en_supgrp_0 = hwrls_uid_en &(hwrls_uid[10]==1'b0);
assign hwrls_uid_en_supgrp_1 = hwrls_uid_en &(hwrls_uid[10]==1'b1);


assign eng_cq_req_supgrp_0 = eng_cq_req &(eng_cq_req_info_st.uid[10]==1'b0);
assign eng_cq_req_supgrp_1 = eng_cq_req &(eng_cq_req_info_st.uid[10]==1'b1);
assign eng_cq_ack          = eng_cq_ack_supgrp_0|eng_cq_ack_supgrp_1;


assign rls_uid_en_req[0] = rls_uid_en_supgrp_0||rls_uid_en_hold[0];
assign rls_uid_en_req[1] = rls_uid_en_supgrp_1||rls_uid_en_hold[1];
assign rls_uid_arb_en    = (|rls_uid_en_req) &&~rls_uid_arb_done;
assign rls_uid_en        = rls_uid_arb_done;

always_comb begin
  rls_uid = 11'h0;
  case (rls_uid_arb_sel)
    2'b01: rls_uid = {1'b0,rls_uid_supgrp_0_d};
    2'b10: rls_uid = {1'b1,rls_uid_supgrp_1_d};
    default: rls_uid = 11'h0;
  endcase
end



always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_supgrp_0_d <= 10'h0;
  end else if(rls_uid_en_supgrp_0)begin
    rls_uid_supgrp_0_d <= rls_uid_supgrp_0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_supgrp_1_d <= 10'h0;
  end else if(rls_uid_en_supgrp_1)begin
    rls_uid_supgrp_1_d <= rls_uid_supgrp_1;
  end
end


always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_arb_done <= 1'b0;
  end else begin
    rls_uid_arb_done <= rls_uid_arb_en;
  end
end

generate for(i=0;i<2;i=i+1) begin: rls_uid_mgr_block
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


assign uid_sts_core0 = (uid_select_core0[10]==1'b0)? uid_sts_core0_supgrp_0:uid_sts_core0_supgrp_1;
assign uid_sts_core1 = (uid_select_core1[10]==1'b0)? uid_sts_core1_supgrp_0:uid_sts_core1_supgrp_1;


assign rd_uidinfo_req = rd_uidinfo_req_supgrp_0|rd_uidinfo_req_supgrp_1;
assign rd_uidinfo_uid = rd_uidinfo_req_supgrp_0? {1'b0, rd_uidinfo_uid_supgrp_0}:
                        rd_uidinfo_req_supgrp_1? {1'b1, rd_uidinfo_uid_supgrp_1}:11'h0;


assign rd_uidinfo_ack_supgrp_0 = rd_uidinfo_ack &rd_uidinfo_req_supgrp_0;
assign rd_uidinfo_ack_supgrp_1 = rd_uidinfo_ack &rd_uidinfo_req_supgrp_1;


nvmc_drbb_lensts_supgrp u_drbb_lensts_supgrp_0(
  .eng_cq_req_supgrp (eng_cq_req_supgrp_0    ),
  .eng_cq_req_info   (eng_cq_req_info_st     ),
  .eng_cq_ack        (eng_cq_ack_supgrp_0    ),
  .cfg_uid_en_supgrp (cfg_uid_en_supgrp_0    ),
  .cfg_uid_prtinfo   (cfg_uid_prtinfo_st     ),
  .rls_uid_en        (rls_uid_en_supgrp_0    ),
  .rls_uid           (rls_uid_supgrp_0       ),
  .clr_uid_en        (clr_uid_en_supgrp_0    ),
  .clr_uid           (clr_uid[9:0]           ),
  .hwrls_uid_en      (hwrls_uid_en_supgrp_0  ),
  .hwrls_uid         (hwrls_uid[9:0]         ),
  .uid_select_core0  (uid_select_core0[9:0]  ),
  .uid_sts_core0     (uid_sts_core0_supgrp_0 ),
  .uid_select_core1  (uid_select_core1[9:0]  ),
  .uid_sts_core1     (uid_sts_core1_supgrp_0 ),
  .rd_uidinfo_req    (rd_uidinfo_req_supgrp_0),
  .rd_uidinfo_uid    (rd_uidinfo_uid_supgrp_0),
  .rd_uidinfo_ack    (rd_uidinfo_ack_supgrp_0),
  .test_mode         (test_mode              ),
  .scan_en           (scan_en                ),
  .clk               (clk                    ),
  .rst_n             (rst_n                  )
);

nvmc_drbb_lensts_supgrp u_drbb_lensts_supgrp_1(
  .eng_cq_req_supgrp (eng_cq_req_supgrp_1    ),
  .eng_cq_req_info   (eng_cq_req_info_st     ),
  .eng_cq_ack        (eng_cq_ack_supgrp_1    ),
  .cfg_uid_en_supgrp (cfg_uid_en_supgrp_1    ),
  .cfg_uid_prtinfo   (cfg_uid_prtinfo_st     ),
  .rls_uid_en        (rls_uid_en_supgrp_1    ),
  .rls_uid           (rls_uid_supgrp_1       ),
  .clr_uid_en        (clr_uid_en_supgrp_1    ),
  .clr_uid           (clr_uid[9:0]           ),
  .hwrls_uid_en      (hwrls_uid_en_supgrp_1  ),
  .hwrls_uid         (hwrls_uid[9:0]         ),
  .uid_select_core0  (uid_select_core0[9:0]  ),
  .uid_sts_core0     (uid_sts_core0_supgrp_1 ),
  .uid_select_core1  (uid_select_core1[9:0]  ),
  .uid_sts_core1     (uid_sts_core1_supgrp_1 ),
  .rd_uidinfo_req    (rd_uidinfo_req_supgrp_1),
  .rd_uidinfo_uid    (rd_uidinfo_uid_supgrp_1),
  .rd_uidinfo_ack    (rd_uidinfo_ack_supgrp_1),
  .test_mode         (test_mode              ),
  .scan_en           (scan_en                ),
  .clk               (clk                    ),
  .rst_n             (rst_n                  )
);

nvmc_drbb_arb2  u_drbb_arb2(
  .clk     (clk              ),
  .rst_n   (rst_n            ),
  .req_sel (rls_uid_arb_sel  ),
  .a_req   (rls_uid_en_req[0]),
  .b_req   (rls_uid_en_req[1]),
  .arb_en  (rls_uid_arb_en   )
);

endmodule
