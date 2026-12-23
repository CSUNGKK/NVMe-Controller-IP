`include "nvmc_drbb_def.svh"
module nvmc_drbb_lensts_grp
(
  input                      eng_cq_req_grp,
  input        [9+11-1:0]    eng_cq_req_info,
  output logic               eng_cq_ack,

  input                      cfg_uid_en_grp,
  input        [1+16+11-1:0] cfg_uid_prtinfo,

  output logic               rls_uid_en,
  output logic [5:0]         rls_uid,

  input                      clr_uid_en,
  input        [5:0]         clr_uid,
  input                      hwrls_uid_en,
  input        [5:0]         hwrls_uid,

  input        [5:0]         uid_select_core0,
  output logic [18:0]        uid_sts_core0,
  input        [5:0]         uid_select_core1,
  output logic [18:0]        uid_sts_core1,

  output logic               rd_uidinfo_req,
  output logic [5:0]         rd_uidinfo_uid,
  input                      rd_uidinfo_ack,

  input                      test_mode,
  input                      scan_en,

  input                      clk,
  input                      rst_n
);

`define NVMC_DRBB_DEF_STRUCT
`include "nvmc_drbb_def.svh"
`undef NVMC_DRBB_DEF_STRUCT
parameter  RD_UINFO_IDLE         = 2'b00;
parameter  RD_UINFO_REQ          = 2'b01;
parameter  RD_UINFO_ACK          = 2'b10;
localparam CFG_UID_PRTINFO_WIDTH = 11+16+1;
localparam CQ_REQ_INFO_WIDTH     = 11+9;

logic        cfg_uid_en_subgrp_0;
logic        cfg_uid_en_subgrp_1;
logic        cfg_uid_en_subgrp_2;
logic        cfg_uid_en_subgrp_3;

logic        clr_uid_en_subgrp_0;
logic        clr_uid_en_subgrp_1;
logic        clr_uid_en_subgrp_2;
logic        clr_uid_en_subgrp_3;
logic        hwrls_uid_en_subgrp_0;
logic        hwrls_uid_en_subgrp_1;
logic        hwrls_uid_en_subgrp_2;
logic        hwrls_uid_en_subgrp_3;

logic        eng_cq_req_subgrp_0;
logic        eng_cq_req_subgrp_1;
logic        eng_cq_req_subgrp_2;
logic        eng_cq_req_subgrp_3;

logic        eng_cq_ack_subgrp_0;
logic        eng_cq_ack_subgrp_1;
logic        eng_cq_ack_subgrp_2;
logic        eng_cq_ack_subgrp_3;

logic        rls_uid_en_subgrp_0;
logic        rls_uid_en_subgrp_1;
logic        rls_uid_en_subgrp_2;
logic        rls_uid_en_subgrp_3;
logic [3:0]  rls_uid_subgrp_0;
logic [3:0]  rls_uid_subgrp_1;
logic [3:0]  rls_uid_subgrp_2;
logic [3:0]  rls_uid_subgrp_3;
logic [3:0]  rls_uid_subgrp_0_d;
logic [3:0]  rls_uid_subgrp_1_d;
logic [3:0]  rls_uid_subgrp_2_d;
logic [3:0]  rls_uid_subgrp_3_d;

logic [18:0] uid_sts_core0_subgrp_0;
logic [18:0] uid_sts_core0_subgrp_1;
logic [18:0] uid_sts_core0_subgrp_2;
logic [18:0] uid_sts_core0_subgrp_3;
logic [18:0] uid_sts_core1_subgrp_0;
logic [18:0] uid_sts_core1_subgrp_1;
logic [18:0] uid_sts_core1_subgrp_2;
logic [18:0] uid_sts_core1_subgrp_3;

logic        rd_uidinfo_req_subgrp_0;
logic        rd_uidinfo_req_subgrp_1;
logic        rd_uidinfo_req_subgrp_2;
logic        rd_uidinfo_req_subgrp_3;
logic [3:0]  rd_uidinfo_uid_subgrp_0;
logic [3:0]  rd_uidinfo_uid_subgrp_1;
logic [3:0]  rd_uidinfo_uid_subgrp_2;
logic [3:0]  rd_uidinfo_uid_subgrp_3;
logic        rd_uidinfo_ack_subgrp_0;
logic        rd_uidinfo_ack_subgrp_1;
logic        rd_uidinfo_ack_subgrp_2;
logic        rd_uidinfo_ack_subgrp_3;


logic        cfg_uid_en_grp_d;
logic        clr_uid_en_d;
logic [5:0]  clr_uid_d;
logic        hwrls_uid_en_d;
logic [5:0]  hwrls_uid_d;

logic        eng_cq_req_grp_reg_next;
logic        eng_cq_req_grp_reg;
logic        eng_cq_ack_next;
cq_req_info_s      eng_cq_req_info_d;
cfg_uid_prtinfo_s  cfg_uid_prtinfo_d;

logic        rls_uid_en_next;
logic [5:0]  rls_uid_next;
logic [3:0]  rls_uid_en_hold;
logic [3:0]  rls_uid_arb_sel;
logic        rls_uid_arb_en;
logic        rls_uid_arb_done;
logic [3:0]  rls_uid_en_req;
genvar             i;

logic [5:0]  uid_select_core0_d;
logic [5:0]  uid_select_core1_d;



logic        rd_uidinfo_req_subgrp_ture;
logic [1:0]  rd_uidinfo_state;
logic [1:0]  rd_uidinfo_state_next;


assign cfg_uid_en_subgrp_0 = cfg_uid_en_grp_d &(cfg_uid_prtinfo_d.uid[5:4]==2'h0);
assign cfg_uid_en_subgrp_1 = cfg_uid_en_grp_d &(cfg_uid_prtinfo_d.uid[5:4]==2'h1);
assign cfg_uid_en_subgrp_2 = cfg_uid_en_grp_d &(cfg_uid_prtinfo_d.uid[5:4]==2'h2);
assign cfg_uid_en_subgrp_3 = cfg_uid_en_grp_d &(cfg_uid_prtinfo_d.uid[5:4]==2'h3);

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    cfg_uid_en_grp_d <= 1'b0;
  end else begin
    cfg_uid_en_grp_d <= cfg_uid_en_grp;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    cfg_uid_prtinfo_d <= {CFG_UID_PRTINFO_WIDTH{1'b0}};


  end else if(cfg_uid_en_grp)begin
    cfg_uid_prtinfo_d <= cfg_uid_prtinfo;
  end
end


assign clr_uid_en_subgrp_0 = clr_uid_en_d &(clr_uid_d[5:4]==2'h0);
assign clr_uid_en_subgrp_1 = clr_uid_en_d &(clr_uid_d[5:4]==2'h1);
assign clr_uid_en_subgrp_2 = clr_uid_en_d &(clr_uid_d[5:4]==2'h2);
assign clr_uid_en_subgrp_3 = clr_uid_en_d &(clr_uid_d[5:4]==2'h3);

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    clr_uid_en_d <= 1'b0;
  end else begin
    clr_uid_en_d <= clr_uid_en;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    clr_uid_d <= 6'h0;
  end else if(clr_uid_en) begin
    clr_uid_d <= clr_uid;
  end
end

assign hwrls_uid_en_subgrp_0 = hwrls_uid_en_d &(hwrls_uid_d[5:4]==2'h0);
assign hwrls_uid_en_subgrp_1 = hwrls_uid_en_d &(hwrls_uid_d[5:4]==2'h1);
assign hwrls_uid_en_subgrp_2 = hwrls_uid_en_d &(hwrls_uid_d[5:4]==2'h2);
assign hwrls_uid_en_subgrp_3 = hwrls_uid_en_d &(hwrls_uid_d[5:4]==2'h3);

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    hwrls_uid_en_d <= 1'b0;
  end else begin
    hwrls_uid_en_d <= hwrls_uid_en;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    hwrls_uid_d <= 6'h0;
  end else if(hwrls_uid_en) begin
    hwrls_uid_d <= hwrls_uid;
  end
end



assign eng_cq_ack_next         = eng_cq_ack_subgrp_0|eng_cq_ack_subgrp_1|eng_cq_ack_subgrp_2|eng_cq_ack_subgrp_3;
assign eng_cq_req_grp_reg_next = (eng_cq_ack_next|eng_cq_ack)? 1'b0: eng_cq_req_grp? 1'b1: eng_cq_req_grp_reg;
assign eng_cq_req_subgrp_0     = eng_cq_req_grp_reg &(eng_cq_req_info_d.uid[5:4]==2'h0);
assign eng_cq_req_subgrp_1     = eng_cq_req_grp_reg &(eng_cq_req_info_d.uid[5:4]==2'h1);
assign eng_cq_req_subgrp_2     = eng_cq_req_grp_reg &(eng_cq_req_info_d.uid[5:4]==2'h2);
assign eng_cq_req_subgrp_3     = eng_cq_req_grp_reg &(eng_cq_req_info_d.uid[5:4]==2'h3);

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    eng_cq_req_grp_reg <= 1'b0;
  end else begin
    eng_cq_req_grp_reg <= eng_cq_req_grp_reg_next;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    eng_cq_req_info_d <= {CQ_REQ_INFO_WIDTH{1'b0}};
  end else if(eng_cq_req_grp)begin
    eng_cq_req_info_d <= eng_cq_req_info;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    eng_cq_ack <= 1'b0;
  end else begin
    eng_cq_ack <= eng_cq_ack_next;
  end
end


assign rls_uid_en_req[0] = rls_uid_en_subgrp_0||rls_uid_en_hold[0];
assign rls_uid_en_req[1] = rls_uid_en_subgrp_1||rls_uid_en_hold[1];
assign rls_uid_en_req[2] = rls_uid_en_subgrp_2||rls_uid_en_hold[2];
assign rls_uid_en_req[3] = rls_uid_en_subgrp_3||rls_uid_en_hold[3];
assign rls_uid_arb_en    = (|rls_uid_en_req) &&~rls_uid_arb_done;
assign rls_uid_en_next   = rls_uid_arb_done;

always_comb begin
  rls_uid_next = 6'h0;
  case(rls_uid_arb_sel)
  4'b0001: rls_uid_next = {2'h0,rls_uid_subgrp_0_d};
  4'b0010: rls_uid_next = {2'h1,rls_uid_subgrp_1_d};
  4'b0100: rls_uid_next = {2'h2,rls_uid_subgrp_2_d};
  4'b1000: rls_uid_next = {2'h3,rls_uid_subgrp_3_d};
  default: rls_uid_next = 6'h0;
  endcase
end



always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_subgrp_0_d <= 4'h0;
  end else if(rls_uid_en_subgrp_0) begin
    rls_uid_subgrp_0_d <= rls_uid_subgrp_0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_subgrp_1_d <= 4'h0;
  end else if(rls_uid_en_subgrp_1) begin
    rls_uid_subgrp_1_d <= rls_uid_subgrp_1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_subgrp_2_d <= 4'h0;
  end else if(rls_uid_en_subgrp_2) begin
    rls_uid_subgrp_2_d <= rls_uid_subgrp_2;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_subgrp_3_d <= 4'h0;
  end else if(rls_uid_en_subgrp_3) begin
    rls_uid_subgrp_3_d <= rls_uid_subgrp_3;
  end
end


always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_arb_done <= 1'b0;
  end else begin
    rls_uid_arb_done <= rls_uid_arb_en;
  end
end

generate for(i=0;i<4;i=i+1) begin: rls_uid_grp_block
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

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid_en <= 1'b0;
  end else begin
    rls_uid_en <= rls_uid_en_next;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rls_uid <= 6'h0;
  end else if(rls_uid_en_next) begin
    rls_uid <= rls_uid_next;
  end
end









always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    uid_select_core0_d <= 6'h0;
  end else begin
    uid_select_core0_d <= uid_select_core0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    uid_select_core1_d <= 6'h0;
  end else begin
    uid_select_core1_d <= uid_select_core1;
  end
end


always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    uid_sts_core0 <= 19'h0;
  end else if(uid_select_core0_d[5:4]==2'h0) begin
    uid_sts_core0 <= uid_sts_core0_subgrp_0;
  end else if(uid_select_core0_d[5:4]==2'h1) begin
    uid_sts_core0 <= uid_sts_core0_subgrp_1;
  end else if(uid_select_core0_d[5:4]==2'h2) begin
    uid_sts_core0 <= uid_sts_core0_subgrp_2;
  end else if(uid_select_core0_d[5:4]==2'h3) begin
    uid_sts_core0 <= uid_sts_core0_subgrp_3;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    uid_sts_core1 <= 19'h0;
  end else if(uid_select_core1_d[5:4]==2'h0) begin
    uid_sts_core1 <= uid_sts_core1_subgrp_0;
  end else if(uid_select_core1_d[5:4]==2'h1) begin
    uid_sts_core1 <= uid_sts_core1_subgrp_1;
  end else if(uid_select_core1_d[5:4]==2'h2) begin
    uid_sts_core1 <= uid_sts_core1_subgrp_2;
  end else if(uid_select_core1_d[5:4]==2'h3) begin
    uid_sts_core1 <= uid_sts_core1_subgrp_3;
  end
end


assign rd_uidinfo_req_subgrp_ture =rd_uidinfo_req_subgrp_0|rd_uidinfo_req_subgrp_1|
                                   rd_uidinfo_req_subgrp_2|rd_uidinfo_req_subgrp_3;




always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rd_uidinfo_state <= RD_UINFO_IDLE;
  end else begin
    rd_uidinfo_state <= rd_uidinfo_state_next;
  end
end

always_comb begin
  rd_uidinfo_state_next = rd_uidinfo_state;
  case(rd_uidinfo_state)
  RD_UINFO_IDLE:begin
                  if(rd_uidinfo_req_subgrp_ture) begin
                    rd_uidinfo_state_next= RD_UINFO_REQ;
                  end else begin
                    rd_uidinfo_state_next= RD_UINFO_IDLE;
                  end
                end
  RD_UINFO_REQ :begin
                  if(rd_uidinfo_ack) begin
                    rd_uidinfo_state_next = RD_UINFO_ACK;
                  end else begin
                    rd_uidinfo_state_next = RD_UINFO_REQ;
                  end
                end
  RD_UINFO_ACK  :begin
                  rd_uidinfo_state_next = RD_UINFO_IDLE;
                end
  default       : rd_uidinfo_state_next = RD_UINFO_IDLE;
  endcase
end



always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rd_uidinfo_req <= 1'b0;
    rd_uidinfo_ack_subgrp_0 <= 1'b0;
    rd_uidinfo_ack_subgrp_1 <= 1'b0;
    rd_uidinfo_ack_subgrp_2 <= 1'b0;
    rd_uidinfo_ack_subgrp_3 <= 1'b0;
  end else begin
    rd_uidinfo_req <= (rd_uidinfo_state_next==RD_UINFO_REQ);
    rd_uidinfo_ack_subgrp_0 <= (rd_uidinfo_state_next==RD_UINFO_ACK) &&rd_uidinfo_req_subgrp_0;
    rd_uidinfo_ack_subgrp_1 <= (rd_uidinfo_state_next==RD_UINFO_ACK) &&rd_uidinfo_req_subgrp_1;
    rd_uidinfo_ack_subgrp_2 <= (rd_uidinfo_state_next==RD_UINFO_ACK) &&rd_uidinfo_req_subgrp_2;
    rd_uidinfo_ack_subgrp_3 <= (rd_uidinfo_state_next==RD_UINFO_ACK) &&rd_uidinfo_req_subgrp_3;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rd_uidinfo_uid <= 6'b0;
  end else if(rd_uidinfo_req_subgrp_0) begin
    rd_uidinfo_uid <= {2'h0,rd_uidinfo_uid_subgrp_0};
  end else if(rd_uidinfo_req_subgrp_1) begin
    rd_uidinfo_uid <= {2'h1,rd_uidinfo_uid_subgrp_1};
  end else if(rd_uidinfo_req_subgrp_2) begin
    rd_uidinfo_uid <= {2'h2,rd_uidinfo_uid_subgrp_2};
  end else if(rd_uidinfo_req_subgrp_3) begin
    rd_uidinfo_uid <= {2'h3,rd_uidinfo_uid_subgrp_3};
  end
end


nvmc_drbb_lensts_subgrp u_drbb_lensts_subgrp_0(
  .eng_cq_req_subgrp (eng_cq_req_subgrp_0    ),
  .eng_cq_req_info   (eng_cq_req_info_d      ),
  .eng_cq_ack        (eng_cq_ack_subgrp_0    ),
  .cfg_uid_en_subgrp (cfg_uid_en_subgrp_0    ),
  .cfg_uid_prtinfo   (cfg_uid_prtinfo_d      ),
  .rls_uid_en        (rls_uid_en_subgrp_0    ),
  .rls_uid           (rls_uid_subgrp_0       ),
  .clr_uid_en        (clr_uid_en_subgrp_0    ),
  .clr_uid           (clr_uid_d[3:0]         ),
  .hwrls_uid_en      (hwrls_uid_en_subgrp_0  ),
  .hwrls_uid         (hwrls_uid_d[3:0]       ),
  .uid_select_core0  (uid_select_core0_d[3:0]),
  .uid_sts_core0     (uid_sts_core0_subgrp_0 ),
  .uid_select_core1  (uid_select_core1_d[3:0]),
  .uid_sts_core1     (uid_sts_core1_subgrp_0 ),
  .rd_uidinfo_req    (rd_uidinfo_req_subgrp_0),
  .rd_uidinfo_uid    (rd_uidinfo_uid_subgrp_0),
  .rd_uidinfo_ack    (rd_uidinfo_ack_subgrp_0),
  .test_mode         (test_mode              ),
  .scan_en           (scan_en                ),
  .clk               (clk                    ),
  .rst_n             (rst_n                  )
);

nvmc_drbb_lensts_subgrp u_drbb_lensts_subgrp_1(
  .eng_cq_req_subgrp (eng_cq_req_subgrp_1    ),
  .eng_cq_req_info   (eng_cq_req_info_d      ),
  .eng_cq_ack        (eng_cq_ack_subgrp_1    ),
  .cfg_uid_en_subgrp (cfg_uid_en_subgrp_1    ),
  .cfg_uid_prtinfo   (cfg_uid_prtinfo_d      ),
  .rls_uid_en        (rls_uid_en_subgrp_1    ),
  .rls_uid           (rls_uid_subgrp_1       ),
  .clr_uid_en        (clr_uid_en_subgrp_1    ),
  .clr_uid           (clr_uid_d[3:0]         ),
  .hwrls_uid_en      (hwrls_uid_en_subgrp_1  ),
  .hwrls_uid         (hwrls_uid_d[3:0]       ),
  .uid_select_core0  (uid_select_core0_d[3:0]),
  .uid_sts_core0     (uid_sts_core0_subgrp_1 ),
  .uid_select_core1  (uid_select_core1_d[3:0]),
  .uid_sts_core1     (uid_sts_core1_subgrp_1 ),
  .rd_uidinfo_req    (rd_uidinfo_req_subgrp_1),
  .rd_uidinfo_uid    (rd_uidinfo_uid_subgrp_1),
  .rd_uidinfo_ack    (rd_uidinfo_ack_subgrp_1),
  .test_mode         (test_mode              ),
  .scan_en           (scan_en                ),
  .clk               (clk                    ),
  .rst_n             (rst_n                  )
);

nvmc_drbb_lensts_subgrp u_drbb_lensts_subgrp_2(
  .eng_cq_req_subgrp (eng_cq_req_subgrp_2    ),
  .eng_cq_req_info   (eng_cq_req_info_d      ),
  .eng_cq_ack        (eng_cq_ack_subgrp_2    ),
  .cfg_uid_en_subgrp (cfg_uid_en_subgrp_2    ),
  .cfg_uid_prtinfo   (cfg_uid_prtinfo_d      ),
  .rls_uid_en        (rls_uid_en_subgrp_2    ),
  .rls_uid           (rls_uid_subgrp_2       ),
  .clr_uid_en        (clr_uid_en_subgrp_2    ),
  .clr_uid           (clr_uid_d[3:0]         ),
  .hwrls_uid_en      (hwrls_uid_en_subgrp_2  ),
  .hwrls_uid         (hwrls_uid_d[3:0]       ),
  .uid_select_core0  (uid_select_core0_d[3:0]),
  .uid_sts_core0     (uid_sts_core0_subgrp_2 ),
  .uid_select_core1  (uid_select_core1_d[3:0]),
  .uid_sts_core1     (uid_sts_core1_subgrp_2 ),
  .rd_uidinfo_req    (rd_uidinfo_req_subgrp_2),
  .rd_uidinfo_uid    (rd_uidinfo_uid_subgrp_2),
  .rd_uidinfo_ack    (rd_uidinfo_ack_subgrp_2),
  .test_mode         (test_mode              ),
  .scan_en           (scan_en                ),
  .clk               (clk                    ),
  .rst_n             (rst_n                  )
);

nvmc_drbb_lensts_subgrp u_drbb_lensts_subgrp_3(
  .eng_cq_req_subgrp (eng_cq_req_subgrp_3    ),
  .eng_cq_req_info   (eng_cq_req_info_d      ),
  .eng_cq_ack        (eng_cq_ack_subgrp_3    ),
  .cfg_uid_en_subgrp (cfg_uid_en_subgrp_3    ),
  .cfg_uid_prtinfo   (cfg_uid_prtinfo_d      ),
  .rls_uid_en        (rls_uid_en_subgrp_3    ),
  .rls_uid           (rls_uid_subgrp_3       ),
  .clr_uid_en        (clr_uid_en_subgrp_3    ),
  .clr_uid           (clr_uid_d[3:0]         ),
  .hwrls_uid_en      (hwrls_uid_en_subgrp_3  ),
  .hwrls_uid         (hwrls_uid_d[3:0]       ),
  .uid_select_core0  (uid_select_core0_d[3:0]),
  .uid_sts_core0     (uid_sts_core0_subgrp_3 ),
  .uid_select_core1  (uid_select_core1_d[3:0]),
  .uid_sts_core1     (uid_sts_core1_subgrp_3 ),
  .rd_uidinfo_req    (rd_uidinfo_req_subgrp_3),
  .rd_uidinfo_uid    (rd_uidinfo_uid_subgrp_3),
  .rd_uidinfo_ack    (rd_uidinfo_ack_subgrp_3),
  .test_mode         (test_mode              ),
  .scan_en           (scan_en                ),
  .clk               (clk                    ),
  .rst_n             (rst_n                  )
);

nvmc_drbb_arb4  u_drbb_arb4(
  .clk     (clk              ),
  .rst_n   (rst_n            ),
  .req_sel (rls_uid_arb_sel  ),
  .a_req   (rls_uid_en_req[0]),
  .b_req   (rls_uid_en_req[1]),
  .c_req   (rls_uid_en_req[2]),
  .d_req   (rls_uid_en_req[3]),
  .arb_en  (rls_uid_arb_en   )
);

endmodule
