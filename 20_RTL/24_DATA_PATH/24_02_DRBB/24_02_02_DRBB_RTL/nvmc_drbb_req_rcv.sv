`include "nvmc_drbb_def.svh"
module nvmc_drbb_req_rcv #(
  parameter CHNUM            = 16,
  parameter CHN_REQID_MAX    = 20,
  parameter NFC_INFO_DWID    = 32,
  parameter AXIM_CMD_RD_AID  = 8,
  parameter AXIM_CMD_RD_AWID = 30,
  parameter AXIM_CMD_RD_SIZE = 7,
  parameter AXIM_CMD_RD_DWID = 256
)(
  input                               drbb_be0_req,
  input        [NFC_INFO_DWID-1:0]    drbb_be0_req_info,
  output logic                        drbb_be0_ack,
  input                               drbb_be1_req,
  input        [NFC_INFO_DWID-1:0]    drbb_be1_req_info,
  output logic                        drbb_be1_ack,
  input                               drbb_be2_req,
  input        [NFC_INFO_DWID-1:0]    drbb_be2_req_info,
  output logic                        drbb_be2_ack,
  input                               drbb_be3_req,
  input        [NFC_INFO_DWID-1:0]    drbb_be3_req_info,
  output logic                        drbb_be3_ack,

  output logic                        rdlk_req,
  output logic [AXIM_CMD_RD_AID-1:0]  rdlk_reqid,
  output logic [AXIM_CMD_RD_AWID-1:0] rdlk_addr,
  output logic [AXIM_CMD_RD_SIZE-1:0] rdlk_size,
  input                               rdlk_ack,
  input        [AXIM_CMD_RD_DWID-1:0] rdlk_data,
  input                               rdlk_valid,
  input        [1:0]                  rdlk_resp,
  input        [AXIM_CMD_RD_AID-1:0]  rdlk_retnid,
  input                               rdlk_eop,

  output logic [AXIM_CMD_RD_AWID-1:0] rdlk_resp_err_addr,
  output logic                        rdlk_resp_err_vld,
  output logic                        rdlk_resp_err_vld_de,
  output logic                        rdlk_resp_err_more,
  output logic                        rdlk_resp_err_more_de,
  input                               rdlk_resp_err_cnsm,
  input  logic                        rdlk_resp_err_flush,

  input        [CHNUM-1:0]            chn_lkfifo_pop,
  output logic [CHNUM-1:0]            chn_lkfifo_empty,
  output logic [16*8-1:0]             chn_lkfifo_dout[CHNUM-1:0],

  output logic [7:0]                  chn_req_nlb_reg[CHNUM-1:0],
  output logic [CHNUM-1:0]            chn_rtry_lst_reg,
  output logic [CHNUM-1:0]            chn_req_nlb_reg_vld,
  input        [CHNUM-1:0]            chn_req_nlb_reg_cnsm,
  output logic [16*8-1:0]             chn_ctrllk_reg[CHNUM-1:0],
  output logic [16*8-1:0]             chn_piflk_reg[CHNUM-1:0],
  output logic [16*8-1:0]             chn_pislk_reg[CHNUM-1:0],
  output logic [CHNUM-1:0]            chn_baselk_reg_vld,
  input        [CHNUM-1:0]            chn_baselk_reg_cnsm,

  input        [31:0]                 slk_base_addr_h,
  input        [31:0]                 slk_base_addr_l,
  input        [31:0]                 hlk_base_addr_h,
  input        [31:0]                 hlk_base_addr_l,

  output logic [CHN_REQID_MAX-1:0]    req_id_exec_err_avail[CHNUM-1:0],

  input                               clk,
  input                               rst_n
);

localparam LKFIFO_DWID          = 128;
localparam LKFIFO_DEPLOG2       = 3;
localparam LKFIFO_LENLOG2       = 1;
localparam RDLK_ERR_FIFO_DWID   = 64;
localparam RDLK_ERR_FIFO_DEPLOG = 3;
localparam RDLK_ERR_FIFO_DEP    = 2**RDLK_ERR_FIFO_DEPLOG;

enum logic [2:0] {
  RD_CMD_IDLE   ,
  RD_CMD_ARB_CHK,
  RD_CMD_ARB,
  RD_CMD_REQ    ,
  RD_CMD_RESP   ,
  RD_CMD_DONE
} rdlk_state,rdlk_state_next;

logic                             be0_rdlk_ack;
logic                             be0_rdlk_req;
logic [AXIM_CMD_RD_AWID-1:0]      be0_rdlk_req_addr;
logic [AXIM_CMD_RD_SIZE-1:0]      be0_rdlk_req_size;
logic [5:0]                       be0_rdlk_reqid;
logic [AXIM_CMD_RD_DWID-1:0]      be0_rdlk_data;
logic                             be0_rdlk_valid;
logic [5:0]                       be0_rdlk_retnid;
logic                             be0_rdlk_eop;
logic                             be0_rdlk_resp_err_indr;
logic                             be1_rdlk_ack;
logic                             be1_rdlk_req;
logic [AXIM_CMD_RD_AWID-1:0]      be1_rdlk_req_addr;
logic [AXIM_CMD_RD_SIZE-1:0]      be1_rdlk_req_size;
logic [5:0]                       be1_rdlk_reqid;
logic [AXIM_CMD_RD_DWID-1:0]      be1_rdlk_data;
logic                             be1_rdlk_valid;
logic [5:0]                       be1_rdlk_retnid;
logic                             be1_rdlk_eop;
logic                             be1_rdlk_resp_err_indr;
logic                             be2_rdlk_ack;
logic                             be2_rdlk_req;
logic [AXIM_CMD_RD_AWID-1:0]      be2_rdlk_req_addr;
logic [AXIM_CMD_RD_SIZE-1:0]      be2_rdlk_req_size;
logic [5:0]                       be2_rdlk_reqid;
logic [AXIM_CMD_RD_DWID-1:0]      be2_rdlk_data;
logic                             be2_rdlk_valid;
logic [5:0]                       be2_rdlk_retnid;
logic                             be2_rdlk_eop;
logic                             be2_rdlk_resp_err_indr;
logic                             be3_rdlk_ack;
logic                             be3_rdlk_req;
logic [AXIM_CMD_RD_AWID-1:0]      be3_rdlk_req_addr;
logic [AXIM_CMD_RD_SIZE-1:0]      be3_rdlk_req_size;
logic [5:0]                       be3_rdlk_reqid;
logic [AXIM_CMD_RD_DWID-1:0]      be3_rdlk_data;
logic                             be3_rdlk_valid;
logic [5:0]                       be3_rdlk_retnid;
logic                             be3_rdlk_eop;
logic                             be3_rdlk_resp_err_indr;

logic                             rdlk_req_ture;
logic                             rdlk_req_arb_en;
logic                             rdlk_req_arb_done;
logic [3:0]                       rdlk_req_arb_sel;
logic                             rdlk_req_next;
logic [AXIM_CMD_RD_AID-1:0]       rdlk_reqid_next;
logic [AXIM_CMD_RD_AWID-1:0]      rdlk_addr_next;
logic [AXIM_CMD_RD_SIZE-1:0]      rdlk_size_next;
logic [AXIM_CMD_RD_DWID-1:0]      rdlk_data_d;
logic                             rdlk_valid_d;
logic [AXIM_CMD_RD_AID-1:0]       rdlk_retnid_d;
logic                             rdlk_eop_d;
logic [AXIM_CMD_RD_AWID-1:0]      be_rdlk_addr;
logic [AXIM_CMD_RD_SIZE-1:0]      be_rdlk_size;
logic [AXIM_CMD_RD_AID-1:0]       be_rdlk_reqid;

logic                             chn_lkfifo_push[CHNUM-1:0];
logic [LKFIFO_LENLOG2-1:0]        chn_lkfifo_push_addr[CHNUM-1:0];
logic [LKFIFO_LENLOG2-1:0]        chn_lkfifo_push_size[CHNUM-1:0];
logic                             chn_lkfifo_full[CHNUM-1:0];
logic [AXIM_CMD_RD_DWID-1:0]      chn_lkfifo_din[CHNUM-1:0];
logic [LKFIFO_DEPLOG2:0]          chn_lkfifo_avail[CHNUM-1:0];

logic [$clog2(CHN_REQID_MAX)-1:0] chn_req_id_reg[CHNUM-1:0];
logic [AXIM_CMD_RD_DWID-1:0]      chn_lkfifo_adin[CHNUM-1:0];
logic [$clog2(CHN_REQID_MAX)-1:0] rdlk_resp_err_req_id[CHNUM-1:0];
logic [CHN_REQID_MAX-1:0]         req_id_exec_err_avail_next[CHNUM-1:0];
logic [CHNUM-1:0]                 rdlk_resp_err_indr;
logic                             rdlk_err_fifo_push;
logic                             rdlk_err_fifo_pop;
logic [63:0]                      rdlk_err_fifo_din;
logic [63:0]                      rdlk_err_fifo_dout;
logic                             rdlk_err_fifo_empty;
logic                             rdlk_err_fifo_full;
logic                             rdlk_err_fifo_flush;
logic                             rdlk_err_fifo_push_req;
logic                             rdlk_err_fifo_pop_d;
logic [63:0]                      rdlk_err_fifo_dout_d;
logic [63:0]                      rdlk_err_addr;
logic [$clog2(CHN_REQID_MAX)-1:0] chn_req_cnt[CHNUM-1:0];
genvar                            chi;
genvar                            ri;


assign rdlk_req_ture   = be0_rdlk_req|be1_rdlk_req|be2_rdlk_req|be3_rdlk_req;
assign rdlk_req_arb_en = rdlk_req_ture &&(rdlk_state==RD_CMD_ARB_CHK);
assign be_rdlk_addr    = ({AXIM_CMD_RD_AWID{rdlk_req_arb_sel[0]}} &be0_rdlk_req_addr)|
                         ({AXIM_CMD_RD_AWID{rdlk_req_arb_sel[1]}} &be1_rdlk_req_addr)|
                         ({AXIM_CMD_RD_AWID{rdlk_req_arb_sel[2]}} &be2_rdlk_req_addr)|
                         ({AXIM_CMD_RD_AWID{rdlk_req_arb_sel[3]}} &be3_rdlk_req_addr);
assign be_rdlk_size    = ({AXIM_CMD_RD_SIZE{rdlk_req_arb_sel[0]}} &be0_rdlk_req_size)|
                         ({AXIM_CMD_RD_SIZE{rdlk_req_arb_sel[1]}} &be1_rdlk_req_size)|
                         ({AXIM_CMD_RD_SIZE{rdlk_req_arb_sel[2]}} &be2_rdlk_req_size)|
                         ({AXIM_CMD_RD_SIZE{rdlk_req_arb_sel[3]}} &be3_rdlk_req_size);
assign be_rdlk_reqid   = ({AXIM_CMD_RD_AID{rdlk_req_arb_sel[0]}} &{be0_rdlk_reqid[5:2],2'b00,be0_rdlk_reqid[1:0]})|
                         ({AXIM_CMD_RD_AID{rdlk_req_arb_sel[1]}} &{be1_rdlk_reqid[5:2],2'b01,be1_rdlk_reqid[1:0]})|
                         ({AXIM_CMD_RD_AID{rdlk_req_arb_sel[2]}} &{be2_rdlk_reqid[5:2],2'b10,be2_rdlk_reqid[1:0]})|
                         ({AXIM_CMD_RD_AID{rdlk_req_arb_sel[3]}} &{be3_rdlk_reqid[5:2],2'b11,be3_rdlk_reqid[1:0]});

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_req_arb_done <= 1'b0;
  end else begin
    rdlk_req_arb_done <= rdlk_req_arb_en;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_state  <= RD_CMD_IDLE;
    rdlk_req    <= 1'b0;
    rdlk_reqid  <= {AXIM_CMD_RD_AID{1'b0}};
    rdlk_size   <= {AXIM_CMD_RD_SIZE{1'b0}};
    rdlk_addr   <= {AXIM_CMD_RD_AWID{1'b0}};
  end else begin
    rdlk_state  <= rdlk_state_next;
    rdlk_req    <= rdlk_req_next;
    rdlk_reqid  <= rdlk_reqid_next;
    rdlk_size   <= rdlk_size_next;
    rdlk_addr   <= rdlk_addr_next;
  end
end

always_comb begin
  rdlk_state_next = rdlk_state;
  rdlk_req_next   = rdlk_req;
  rdlk_reqid_next = rdlk_reqid;
  rdlk_addr_next  = rdlk_addr;
  rdlk_size_next  = rdlk_size;
  case(rdlk_state)
    RD_CMD_IDLE     :begin
                      if(~rdlk_err_fifo_full) begin
                        rdlk_state_next = RD_CMD_ARB_CHK;
                      end else begin
                        rdlk_state_next = RD_CMD_IDLE;
                      end
                    end
    RD_CMD_ARB_CHK  :begin
                      if(rdlk_req_ture) begin
                        rdlk_state_next = RD_CMD_ARB;
                      end else begin
                        rdlk_state_next = RD_CMD_ARB_CHK;
                      end
                     end
    RD_CMD_ARB      :begin
                      if(rdlk_req_arb_done) begin
                        rdlk_req_next   = 1'b1;
                        rdlk_addr_next  = be_rdlk_addr;
                        rdlk_size_next  = be_rdlk_size;
                        rdlk_reqid_next = be_rdlk_reqid;
                        rdlk_state_next = RD_CMD_REQ;
                      end else begin
                        rdlk_state_next = RD_CMD_ARB;
                      end
                    end
    RD_CMD_REQ      :begin
                      if(rdlk_ack) begin
                        rdlk_req_next = 1'b0;
                        rdlk_state_next = RD_CMD_RESP;
                      end else begin
                        rdlk_state_next = RD_CMD_REQ;
                      end
                    end
    RD_CMD_RESP     :begin
                     if((rdlk_retnid==rdlk_reqid) &&rdlk_valid &&rdlk_eop) begin
                       rdlk_state_next = RD_CMD_DONE;
                     end else begin
                       rdlk_state_next = RD_CMD_RESP;
                     end
                    end
    RD_CMD_DONE     :begin
                       rdlk_state_next = RD_CMD_IDLE;
                    end
    default        :begin
                       rdlk_state_next = RD_CMD_IDLE;
                    end
  endcase
end


assign be0_rdlk_ack           = be0_rdlk_req &&rdlk_ack &&(rdlk_req_arb_sel[0]) &&(rdlk_state==RD_CMD_REQ);
assign be1_rdlk_ack           = be1_rdlk_req &&rdlk_ack &&(rdlk_req_arb_sel[1]) &&(rdlk_state==RD_CMD_REQ);
assign be2_rdlk_ack           = be2_rdlk_req &&rdlk_ack &&(rdlk_req_arb_sel[2]) &&(rdlk_state==RD_CMD_REQ);
assign be3_rdlk_ack           = be3_rdlk_req &&rdlk_ack &&(rdlk_req_arb_sel[3]) &&(rdlk_state==RD_CMD_REQ);
assign be0_rdlk_data          = rdlk_data_d &{AXIM_CMD_RD_DWID{rdlk_retnid_d[3:2]==2'b00}};
assign be1_rdlk_data          = rdlk_data_d &{AXIM_CMD_RD_DWID{rdlk_retnid_d[3:2]==2'b01}};
assign be2_rdlk_data          = rdlk_data_d &{AXIM_CMD_RD_DWID{rdlk_retnid_d[3:2]==2'b10}};
assign be3_rdlk_data          = rdlk_data_d &{AXIM_CMD_RD_DWID{rdlk_retnid_d[3:2]==2'b11}};
assign be0_rdlk_valid         = rdlk_valid_d &&(rdlk_retnid_d[3:2]==2'b00);
assign be1_rdlk_valid         = rdlk_valid_d &&(rdlk_retnid_d[3:2]==2'b01);
assign be2_rdlk_valid         = rdlk_valid_d &&(rdlk_retnid_d[3:2]==2'b10);
assign be3_rdlk_valid         = rdlk_valid_d &&(rdlk_retnid_d[3:2]==2'b11);
assign be0_rdlk_retnid        = {6{rdlk_retnid_d[3:2]==2'b00}} &{rdlk_retnid_d[7:4],rdlk_retnid_d[1:0]};
assign be1_rdlk_retnid        = {6{rdlk_retnid_d[3:2]==2'b01}} &{rdlk_retnid_d[7:4],rdlk_retnid_d[1:0]};
assign be2_rdlk_retnid        = {6{rdlk_retnid_d[3:2]==2'b10}} &{rdlk_retnid_d[7:4],rdlk_retnid_d[1:0]};
assign be3_rdlk_retnid        = {6{rdlk_retnid_d[3:2]==2'b11}} &{rdlk_retnid_d[7:4],rdlk_retnid_d[1:0]};
assign be0_rdlk_eop           = rdlk_eop_d &&(rdlk_retnid_d[3:2]==2'b00);
assign be1_rdlk_eop           = rdlk_eop_d &&(rdlk_retnid_d[3:2]==2'b01);
assign be2_rdlk_eop           = rdlk_eop_d &&(rdlk_retnid_d[3:2]==2'b10);
assign be3_rdlk_eop           = rdlk_eop_d &&(rdlk_retnid_d[3:2]==2'b11);
assign be0_rdlk_resp_err_indr = rdlk_resp_err_indr[rdlk_retnid_d[3:0]] &&(rdlk_retnid_d[3:2]==2'b00);
assign be1_rdlk_resp_err_indr = rdlk_resp_err_indr[rdlk_retnid_d[3:0]] &&(rdlk_retnid_d[3:2]==2'b01);
assign be2_rdlk_resp_err_indr = rdlk_resp_err_indr[rdlk_retnid_d[3:0]] &&(rdlk_retnid_d[3:2]==2'b10);
assign be3_rdlk_resp_err_indr = rdlk_resp_err_indr[rdlk_retnid_d[3:0]] &&(rdlk_retnid_d[3:2]==2'b11);

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_data_d <= {AXIM_CMD_RD_DWID{1'b0}};
  end else if(rdlk_valid) begin
    rdlk_data_d <= rdlk_data;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_valid_d <= 1'b0;
  end else begin
    rdlk_valid_d <= rdlk_valid;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_retnid_d <= {AXIM_CMD_RD_AID{1'b0}};
  end else if(rdlk_valid)begin
    rdlk_retnid_d <= rdlk_retnid;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_eop_d <= 1'b0;
  end else begin
    rdlk_eop_d <= rdlk_eop;
  end
end

generate for(chi=0;chi<16;chi++) begin: ch_info_block
  assign chn_lkfifo_adin[chi] = {chn_lkfifo_din[chi][255:$clog2(CHN_REQID_MAX)+1+128],
                                 chn_req_id_reg[chi][$clog2(CHN_REQID_MAX)-1:0],
                                 chn_lkfifo_din[chi][128],
                                 chn_lkfifo_din[chi][127:$clog2(CHN_REQID_MAX)+1],
                                 chn_req_id_reg[chi][$clog2(CHN_REQID_MAX)-1:0],
                                 chn_lkfifo_din[chi][0]};

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_req_id_reg[chi] <= {($clog2(CHN_REQID_MAX)){1'b0}};
    end else if(rdlk_req &&rdlk_ack
                &&(rdlk_reqid[5:4]==2'b10)
                &&(rdlk_reqid[3:0]==$unsigned(chi))) begin
      if(chn_req_id_reg[chi]==(CHN_REQID_MAX-1)) begin
        chn_req_id_reg[chi] <= {($clog2(CHN_REQID_MAX)){1'b0}};
      end else begin
        chn_req_id_reg[chi] <= chn_req_id_reg[chi]+1'b1;
      end
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      rdlk_resp_err_indr[chi] <= 1'b0;
    end else if(rdlk_req_next &&~rdlk_req
                &&(rdlk_reqid_next[5:4]==2'b10)
                &&(rdlk_reqid_next[3:0]==$unsigned(chi))) begin
      rdlk_resp_err_indr[chi] <= 1'b0;
    end else if(rdlk_valid &&~rdlk_valid_d
                &&(rdlk_resp!=2'b00) &&(rdlk_retnid[3:0]==$unsigned(chi))) begin
      rdlk_resp_err_indr[chi] <= 1'b1;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      rdlk_resp_err_req_id[chi] <= {($clog2(CHN_REQID_MAX)){1'b0}};
    end else if(rdlk_valid &&(rdlk_resp!=2'b00)) begin
      rdlk_resp_err_req_id[chi] <= chn_req_id_reg[chi];
    end
  end

  for(ri=0;ri<CHN_REQID_MAX;ri++) begin: gen_req_err_block
    logic [$clog2(CHN_REQID_MAX)-1:0] prev_ri;
    logic [$clog2(CHN_REQID_MAX)-1:0] ri_vec;
    assign ri_vec  = $unsigned(ri[$clog2(CHN_REQID_MAX)-1:0]);
    assign prev_ri = (ri_vec=={($clog2(CHN_REQID_MAX)){1'b0}})? (CHN_REQID_MAX-1'b1):(ri_vec-1'b1);
    assign req_id_exec_err_avail_next[chi][ri] = (chn_req_id_reg[chi]==prev_ri)? 1'b0:
                                                 (rdlk_resp_err_indr[chi] &&(rdlk_resp_err_req_id[chi]==ri_vec))? 1'b1:
                                                  req_id_exec_err_avail[chi][ri];
    always_ff @(posedge clk or negedge rst_n) begin
      if(~rst_n) begin
        req_id_exec_err_avail[chi][ri] <= 1'b0;
      end else begin
        req_id_exec_err_avail[chi][ri] <= req_id_exec_err_avail_next[chi][ri];
      end
    end
  end
end endgenerate


assign rdlk_err_fifo_pop   = ~rdlk_err_fifo_empty &&~rdlk_resp_err_vld;
assign rdlk_err_fifo_push  = rdlk_err_fifo_push_req &&~rdlk_err_fifo_full;
assign rdlk_err_fifo_din   = rdlk_err_addr;
assign rdlk_err_fifo_flush = rdlk_resp_err_flush;

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_err_addr <= 64'h0;
  end else if(rdlk_valid &&~rdlk_valid_d &&(rdlk_resp!=2'b00)
              &&~rdlk_err_fifo_push_req) begin
    rdlk_err_addr <= rdlk_addr;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_err_fifo_pop_d <= 1'b0;
  end else begin
    rdlk_err_fifo_pop_d <= rdlk_err_fifo_pop;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_err_fifo_dout_d <= 64'h0;
  end else if(rdlk_err_fifo_pop) begin
    rdlk_err_fifo_dout_d <= rdlk_err_fifo_dout;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_err_fifo_push_req <= 1'b0;
  end else if(rdlk_err_fifo_push) begin
    rdlk_err_fifo_push_req <= 1'b0;
  end else if(rdlk_valid &&~rdlk_valid_d &&(rdlk_resp!=2'b00)) begin
    rdlk_err_fifo_push_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_resp_err_vld <= 1'b0;
  end else if(rdlk_resp_err_flush) begin
    rdlk_resp_err_vld <= 1'b0;
  end else if(rdlk_err_fifo_pop) begin
    rdlk_resp_err_vld <= 1'b1;
  end else if(rdlk_resp_err_cnsm) begin
    rdlk_resp_err_vld <= 1'b0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_resp_err_vld_de <= 1'b0;
  end else begin
    rdlk_resp_err_vld_de <= (rdlk_err_fifo_pop &&~rdlk_resp_err_flush)
                            ||rdlk_resp_err_flush||rdlk_resp_err_cnsm;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_resp_err_more <= 1'b0;
  end else if(rdlk_resp_err_flush) begin
    rdlk_resp_err_more <= 1'b0;
  end else if(rdlk_resp_err_cnsm) begin
    rdlk_resp_err_more <= 1'b0;
  end else if(~rdlk_err_fifo_empty &&rdlk_resp_err_vld) begin
    rdlk_resp_err_more <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_resp_err_more_de <= 1'b0;
  end else begin
    rdlk_resp_err_more_de <= (~rdlk_err_fifo_empty &&rdlk_resp_err_vld
                             &&~rdlk_resp_err_flush &&~rdlk_resp_err_cnsm
                             &&~rdlk_resp_err_more)
                             ||rdlk_resp_err_cnsm ||rdlk_resp_err_flush;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rdlk_resp_err_addr <= {AXIM_CMD_RD_AWID{1'b0}};
  end else if(rdlk_err_fifo_pop) begin
    rdlk_resp_err_addr <= rdlk_err_fifo_dout;
  end
end


nvmc_drbb_arb4 u_rdlk_req_arb (
  .clk     (clk             ),
  .rst_n   (rst_n           ),
  .req_sel (rdlk_req_arb_sel),
  .a_req   (be0_rdlk_req    ),
  .b_req   (be1_rdlk_req    ),
  .c_req   (be2_rdlk_req    ),
  .d_req   (be3_rdlk_req    ),
  .arb_en  (rdlk_req_arb_en )
);

nvmc_drbb_ch4_req_rcv #(
  .NFC_INFO_DWID    (NFC_INFO_DWID   ),
  .AXIM_CMD_RD_AID  (6               ),
  .AXIM_CMD_RD_AWID (AXIM_CMD_RD_AWID),
  .AXIM_CMD_RD_SIZE (AXIM_CMD_RD_SIZE),
  .AXIM_CMD_RD_DWID (AXIM_CMD_RD_DWID),
  .LKFIFO_DEPLOG2   (LKFIFO_DEPLOG2  ),
  .LKFIFO_LENLOG2   (LKFIFO_LENLOG2  )
  ) u_be0_req_rcv (
  .clk                  (clk                    ),
  .rst_n                (rst_n                  ),
  .drbb_be_req          (drbb_be0_req           ),
  .drbb_be_req_info     (drbb_be0_req_info      ),
  .drbb_be_ack          (drbb_be0_ack           ),
  .rdlk_ack             (be0_rdlk_ack           ),
  .rdlk_req             (be0_rdlk_req           ),
  .rdlk_req_addr        (be0_rdlk_req_addr      ),
  .rdlk_req_size        (be0_rdlk_req_size      ),
  .rdlk_reqid           (be0_rdlk_reqid[5:0]    ),
  .rdlk_data            (be0_rdlk_data          ),
  .rdlk_valid           (be0_rdlk_valid         ),
  .rdlk_retnid          (be0_rdlk_retnid[5:0]   ),
  .rdlk_eop             (be0_rdlk_eop           ),
  .rdlk_resp_err_indr   (be0_rdlk_resp_err_indr ),
  .ch0_lkfifo_push      (chn_lkfifo_push[0]     ),
  .ch0_lkfifo_push_addr (chn_lkfifo_push_addr[0]),
  .ch0_lkfifo_push_size (chn_lkfifo_push_size[0]),
  .ch0_lkfifo_full      (chn_lkfifo_full[0]     ),
  .ch0_lkfifo_din       (chn_lkfifo_din[0]      ),
  .ch0_lkfifo_avail     (chn_lkfifo_avail[0]    ),
  .ch1_lkfifo_push      (chn_lkfifo_push[1]     ),
  .ch1_lkfifo_push_addr (chn_lkfifo_push_addr[1]),
  .ch1_lkfifo_push_size (chn_lkfifo_push_size[1]),
  .ch1_lkfifo_full      (chn_lkfifo_full[1]     ),
  .ch1_lkfifo_din       (chn_lkfifo_din[1]      ),
  .ch1_lkfifo_avail     (chn_lkfifo_avail[1]    ),
  .ch2_lkfifo_push      (chn_lkfifo_push[2]     ),
  .ch2_lkfifo_push_addr (chn_lkfifo_push_addr[2]),
  .ch2_lkfifo_push_size (chn_lkfifo_push_size[2]),
  .ch2_lkfifo_full      (chn_lkfifo_full[2]     ),
  .ch2_lkfifo_din       (chn_lkfifo_din[2]      ),
  .ch2_lkfifo_avail     (chn_lkfifo_avail[2]    ),
  .ch3_lkfifo_push      (chn_lkfifo_push[3]     ),
  .ch3_lkfifo_push_addr (chn_lkfifo_push_addr[3]),
  .ch3_lkfifo_push_size (chn_lkfifo_push_size[3]),
  .ch3_lkfifo_full      (chn_lkfifo_full[3]     ),
  .ch3_lkfifo_din       (chn_lkfifo_din[3]      ),
  .ch3_lkfifo_avail     (chn_lkfifo_avail[3]    ),
  .slk_base_addr_h      (slk_base_addr_h        ),
  .slk_base_addr_l      (slk_base_addr_l        ),
  .hlk_base_addr_h      (hlk_base_addr_h        ),
  .hlk_base_addr_l      (hlk_base_addr_l        ),
  .ch0_req_nlb_reg      (chn_req_nlb_reg[0]     ),
  .ch1_req_nlb_reg      (chn_req_nlb_reg[1]     ),
  .ch2_req_nlb_reg      (chn_req_nlb_reg[2]     ),
  .ch3_req_nlb_reg      (chn_req_nlb_reg[3]     ),
  .ch0_rtry_lst_reg     (chn_rtry_lst_reg[0]    ),
  .ch1_rtry_lst_reg     (chn_rtry_lst_reg[1]    ),
  .ch2_rtry_lst_reg     (chn_rtry_lst_reg[2]    ),
  .ch3_rtry_lst_reg     (chn_rtry_lst_reg[3]    ),
  .ch0_req_nlb_reg_vld  (chn_req_nlb_reg_vld[0] ),
  .ch0_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[0]),
  .ch1_req_nlb_reg_vld  (chn_req_nlb_reg_vld[1] ),
  .ch1_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[1]),
  .ch2_req_nlb_reg_vld  (chn_req_nlb_reg_vld[2] ),
  .ch2_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[2]),
  .ch3_req_nlb_reg_vld  (chn_req_nlb_reg_vld[3] ),
  .ch3_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[3]),
  .ch0_ctrllk_reg       (chn_ctrllk_reg[0]      ),
  .ch0_piflk_reg        (chn_piflk_reg[0]       ),
  .ch0_pislk_reg        (chn_pislk_reg[0]       ),
  .ch0_baselk_reg_vld   (chn_baselk_reg_vld[0]  ),
  .ch0_baselk_reg_cnsm  (chn_baselk_reg_cnsm[0] ),
  .ch1_ctrllk_reg       (chn_ctrllk_reg[1]      ),
  .ch1_piflk_reg        (chn_piflk_reg[1]       ),
  .ch1_pislk_reg        (chn_pislk_reg[1]       ),
  .ch1_baselk_reg_vld   (chn_baselk_reg_vld[1]  ),
  .ch1_baselk_reg_cnsm  (chn_baselk_reg_cnsm[1] ),
  .ch2_ctrllk_reg       (chn_ctrllk_reg[2]      ),
  .ch2_piflk_reg        (chn_piflk_reg[2]       ),
  .ch2_pislk_reg        (chn_pislk_reg[2]       ),
  .ch2_baselk_reg_vld   (chn_baselk_reg_vld[2]  ),
  .ch2_baselk_reg_cnsm  (chn_baselk_reg_cnsm[2] ),
  .ch3_ctrllk_reg       (chn_ctrllk_reg[3]      ),
  .ch3_piflk_reg        (chn_piflk_reg[3]       ),
  .ch3_pislk_reg        (chn_pislk_reg[3]       ),
  .ch3_baselk_reg_vld   (chn_baselk_reg_vld[3]  ),
  .ch3_baselk_reg_cnsm  (chn_baselk_reg_cnsm[3] )
);

nvmc_drbb_ch4_req_rcv #(
  .NFC_INFO_DWID    (NFC_INFO_DWID   ),
  .AXIM_CMD_RD_AID  (6               ),
  .AXIM_CMD_RD_AWID (AXIM_CMD_RD_AWID),
  .AXIM_CMD_RD_SIZE (AXIM_CMD_RD_SIZE),
  .AXIM_CMD_RD_DWID (AXIM_CMD_RD_DWID),
  .LKFIFO_DEPLOG2   (LKFIFO_DEPLOG2  ),
  .LKFIFO_LENLOG2   (LKFIFO_LENLOG2  )
  ) u_be1_req_rcv (
  .clk                  (clk                    ),
  .rst_n                (rst_n                  ),
  .drbb_be_req          (drbb_be1_req           ),
  .drbb_be_req_info     (drbb_be1_req_info      ),
  .drbb_be_ack          (drbb_be1_ack           ),
  .rdlk_ack             (be1_rdlk_ack           ),
  .rdlk_req             (be1_rdlk_req           ),
  .rdlk_req_addr        (be1_rdlk_req_addr      ),
  .rdlk_req_size        (be1_rdlk_req_size      ),
  .rdlk_reqid           (be1_rdlk_reqid[5:0]    ),
  .rdlk_data            (be1_rdlk_data          ),
  .rdlk_valid           (be1_rdlk_valid         ),
  .rdlk_retnid          (be1_rdlk_retnid[5:0]   ),
  .rdlk_eop             (be1_rdlk_eop           ),
  .rdlk_resp_err_indr   (be1_rdlk_resp_err_indr ),
  .ch0_lkfifo_push      (chn_lkfifo_push[4]     ),
  .ch0_lkfifo_push_addr (chn_lkfifo_push_addr[4]),
  .ch0_lkfifo_push_size (chn_lkfifo_push_size[4]),
  .ch0_lkfifo_full      (chn_lkfifo_full[4]     ),
  .ch0_lkfifo_din       (chn_lkfifo_din[4]      ),
  .ch0_lkfifo_avail     (chn_lkfifo_avail[4]    ),
  .ch1_lkfifo_push      (chn_lkfifo_push[5]     ),
  .ch1_lkfifo_push_addr (chn_lkfifo_push_addr[5]),
  .ch1_lkfifo_push_size (chn_lkfifo_push_size[5]),
  .ch1_lkfifo_full      (chn_lkfifo_full[5]     ),
  .ch1_lkfifo_din       (chn_lkfifo_din[5]      ),
  .ch1_lkfifo_avail     (chn_lkfifo_avail[5]    ),
  .ch2_lkfifo_push      (chn_lkfifo_push[6]     ),
  .ch2_lkfifo_push_addr (chn_lkfifo_push_addr[6]),
  .ch2_lkfifo_push_size (chn_lkfifo_push_size[6]),
  .ch2_lkfifo_full      (chn_lkfifo_full[6]     ),
  .ch2_lkfifo_din       (chn_lkfifo_din[6]      ),
  .ch2_lkfifo_avail     (chn_lkfifo_avail[6]    ),
  .ch3_lkfifo_push      (chn_lkfifo_push[7]     ),
  .ch3_lkfifo_push_addr (chn_lkfifo_push_addr[7]),
  .ch3_lkfifo_push_size (chn_lkfifo_push_size[7]),
  .ch3_lkfifo_full      (chn_lkfifo_full[7]     ),
  .ch3_lkfifo_din       (chn_lkfifo_din[7]      ),
  .ch3_lkfifo_avail     (chn_lkfifo_avail[7]    ),
  .slk_base_addr_h      (slk_base_addr_h        ),
  .slk_base_addr_l      (slk_base_addr_l        ),
  .hlk_base_addr_h      (hlk_base_addr_h        ),
  .hlk_base_addr_l      (hlk_base_addr_l        ),
  .ch0_req_nlb_reg      (chn_req_nlb_reg[4]     ),
  .ch1_req_nlb_reg      (chn_req_nlb_reg[5]     ),
  .ch2_req_nlb_reg      (chn_req_nlb_reg[6]     ),
  .ch3_req_nlb_reg      (chn_req_nlb_reg[7]     ),
  .ch0_rtry_lst_reg     (chn_rtry_lst_reg[4]    ),
  .ch1_rtry_lst_reg     (chn_rtry_lst_reg[5]    ),
  .ch2_rtry_lst_reg     (chn_rtry_lst_reg[6]    ),
  .ch3_rtry_lst_reg     (chn_rtry_lst_reg[7]    ),
  .ch0_req_nlb_reg_vld  (chn_req_nlb_reg_vld[4] ),
  .ch0_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[4]),
  .ch1_req_nlb_reg_vld  (chn_req_nlb_reg_vld[5] ),
  .ch1_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[5]),
  .ch2_req_nlb_reg_vld  (chn_req_nlb_reg_vld[6] ),
  .ch2_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[6]),
  .ch3_req_nlb_reg_vld  (chn_req_nlb_reg_vld[7] ),
  .ch3_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[7]),
  .ch0_ctrllk_reg       (chn_ctrllk_reg[4]      ),
  .ch0_piflk_reg        (chn_piflk_reg[4]       ),
  .ch0_pislk_reg        (chn_pislk_reg[4]       ),
  .ch0_baselk_reg_vld   (chn_baselk_reg_vld[4]  ),
  .ch0_baselk_reg_cnsm  (chn_baselk_reg_cnsm[4] ),
  .ch1_ctrllk_reg       (chn_ctrllk_reg[5]      ),
  .ch1_piflk_reg        (chn_piflk_reg[5]       ),
  .ch1_pislk_reg        (chn_pislk_reg[5]       ),
  .ch1_baselk_reg_vld   (chn_baselk_reg_vld[5]  ),
  .ch1_baselk_reg_cnsm  (chn_baselk_reg_cnsm[5] ),
  .ch2_ctrllk_reg       (chn_ctrllk_reg[6]      ),
  .ch2_piflk_reg        (chn_piflk_reg[6]       ),
  .ch2_pislk_reg        (chn_pislk_reg[6]       ),
  .ch2_baselk_reg_vld   (chn_baselk_reg_vld[6]  ),
  .ch2_baselk_reg_cnsm  (chn_baselk_reg_cnsm[6] ),
  .ch3_ctrllk_reg       (chn_ctrllk_reg[7]      ),
  .ch3_piflk_reg        (chn_piflk_reg[7]       ),
  .ch3_pislk_reg        (chn_pislk_reg[7]       ),
  .ch3_baselk_reg_vld   (chn_baselk_reg_vld[7]  ),
  .ch3_baselk_reg_cnsm  (chn_baselk_reg_cnsm[7] )
);

nvmc_drbb_ch4_req_rcv #(
  .NFC_INFO_DWID    (NFC_INFO_DWID   ),
  .AXIM_CMD_RD_AID  (6               ),
  .AXIM_CMD_RD_AWID (AXIM_CMD_RD_AWID),
  .AXIM_CMD_RD_SIZE (AXIM_CMD_RD_SIZE),
  .AXIM_CMD_RD_DWID (AXIM_CMD_RD_DWID),
  .LKFIFO_DEPLOG2   (LKFIFO_DEPLOG2  ),
  .LKFIFO_LENLOG2   (LKFIFO_LENLOG2  )
  ) u_be2_req_rcv (
  .clk                  (clk                     ),
  .rst_n                (rst_n                   ),
  .drbb_be_req          (drbb_be2_req            ),
  .drbb_be_req_info     (drbb_be2_req_info       ),
  .drbb_be_ack          (drbb_be2_ack            ),
  .rdlk_ack             (be2_rdlk_ack            ),
  .rdlk_req             (be2_rdlk_req            ),
  .rdlk_req_addr        (be2_rdlk_req_addr       ),
  .rdlk_req_size        (be2_rdlk_req_size       ),
  .rdlk_reqid           (be2_rdlk_reqid[5:0]     ),
  .rdlk_data            (be2_rdlk_data           ),
  .rdlk_valid           (be2_rdlk_valid          ),
  .rdlk_retnid          (be2_rdlk_retnid[5:0]    ),
  .rdlk_eop             (be2_rdlk_eop            ),
  .rdlk_resp_err_indr   (be2_rdlk_resp_err_indr  ),
  .ch0_lkfifo_push      (chn_lkfifo_push[8]      ),
  .ch0_lkfifo_push_addr (chn_lkfifo_push_addr[8] ),
  .ch0_lkfifo_push_size (chn_lkfifo_push_size[8] ),
  .ch0_lkfifo_full      (chn_lkfifo_full[8]      ),
  .ch0_lkfifo_din       (chn_lkfifo_din[8]       ),
  .ch0_lkfifo_avail     (chn_lkfifo_avail[8]     ),
  .ch1_lkfifo_push      (chn_lkfifo_push[9]      ),
  .ch1_lkfifo_push_addr (chn_lkfifo_push_addr[9] ),
  .ch1_lkfifo_push_size (chn_lkfifo_push_size[9] ),
  .ch1_lkfifo_full      (chn_lkfifo_full[9]      ),
  .ch1_lkfifo_din       (chn_lkfifo_din[9]       ),
  .ch1_lkfifo_avail     (chn_lkfifo_avail[9]     ),
  .ch2_lkfifo_push      (chn_lkfifo_push[10]     ),
  .ch2_lkfifo_push_addr (chn_lkfifo_push_addr[10]),
  .ch2_lkfifo_push_size (chn_lkfifo_push_size[10]),
  .ch2_lkfifo_full      (chn_lkfifo_full[10]     ),
  .ch2_lkfifo_din       (chn_lkfifo_din[10]      ),
  .ch2_lkfifo_avail     (chn_lkfifo_avail[10]    ),
  .ch3_lkfifo_push      (chn_lkfifo_push[11]     ),
  .ch3_lkfifo_push_addr (chn_lkfifo_push_addr[11]),
  .ch3_lkfifo_push_size (chn_lkfifo_push_size[11]),
  .ch3_lkfifo_full      (chn_lkfifo_full[11]     ),
  .ch3_lkfifo_din       (chn_lkfifo_din[11]      ),
  .ch3_lkfifo_avail     (chn_lkfifo_avail[11]    ),
  .slk_base_addr_h      (slk_base_addr_h         ),
  .slk_base_addr_l      (slk_base_addr_l         ),
  .hlk_base_addr_h      (hlk_base_addr_h         ),
  .hlk_base_addr_l      (hlk_base_addr_l         ),
  .ch0_req_nlb_reg      (chn_req_nlb_reg[8]      ),
  .ch1_req_nlb_reg      (chn_req_nlb_reg[9]      ),
  .ch2_req_nlb_reg      (chn_req_nlb_reg[10]     ),
  .ch3_req_nlb_reg      (chn_req_nlb_reg[11]     ),
  .ch0_rtry_lst_reg     (chn_rtry_lst_reg[8]     ),
  .ch1_rtry_lst_reg     (chn_rtry_lst_reg[9]     ),
  .ch2_rtry_lst_reg     (chn_rtry_lst_reg[10]    ),
  .ch3_rtry_lst_reg     (chn_rtry_lst_reg[11]    ),
  .ch0_req_nlb_reg_vld  (chn_req_nlb_reg_vld[8]  ),
  .ch0_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[8] ),
  .ch1_req_nlb_reg_vld  (chn_req_nlb_reg_vld[9]  ),
  .ch1_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[9] ),
  .ch2_req_nlb_reg_vld  (chn_req_nlb_reg_vld[10] ),
  .ch2_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[10]),
  .ch3_req_nlb_reg_vld  (chn_req_nlb_reg_vld[11] ),
  .ch3_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[11]),
  .ch0_ctrllk_reg       (chn_ctrllk_reg[8]       ),
  .ch0_piflk_reg        (chn_piflk_reg[8]        ),
  .ch0_pislk_reg        (chn_pislk_reg[8]        ),
  .ch0_baselk_reg_vld   (chn_baselk_reg_vld[8]   ),
  .ch0_baselk_reg_cnsm  (chn_baselk_reg_cnsm[8]  ),
  .ch1_ctrllk_reg       (chn_ctrllk_reg[9]       ),
  .ch1_piflk_reg        (chn_piflk_reg[9]        ),
  .ch1_pislk_reg        (chn_pislk_reg[9]        ),
  .ch1_baselk_reg_vld   (chn_baselk_reg_vld[9]   ),
  .ch1_baselk_reg_cnsm  (chn_baselk_reg_cnsm[9]  ),
  .ch2_ctrllk_reg       (chn_ctrllk_reg[10]      ),
  .ch2_piflk_reg        (chn_piflk_reg[10]       ),
  .ch2_pislk_reg        (chn_pislk_reg[10]       ),
  .ch2_baselk_reg_vld   (chn_baselk_reg_vld[10]  ),
  .ch2_baselk_reg_cnsm  (chn_baselk_reg_cnsm[10] ),
  .ch3_ctrllk_reg       (chn_ctrllk_reg[11]      ),
  .ch3_piflk_reg        (chn_piflk_reg[11]       ),
  .ch3_pislk_reg        (chn_pislk_reg[11]       ),
  .ch3_baselk_reg_vld   (chn_baselk_reg_vld[11]  ),
  .ch3_baselk_reg_cnsm  (chn_baselk_reg_cnsm[11] )
);

nvmc_drbb_ch4_req_rcv #(
  .NFC_INFO_DWID    (NFC_INFO_DWID   ),
  .AXIM_CMD_RD_AID  (6               ),
  .AXIM_CMD_RD_AWID (AXIM_CMD_RD_AWID),
  .AXIM_CMD_RD_SIZE (AXIM_CMD_RD_SIZE),
  .AXIM_CMD_RD_DWID (AXIM_CMD_RD_DWID),
  .LKFIFO_DEPLOG2   (LKFIFO_DEPLOG2  ),
  .LKFIFO_LENLOG2   (LKFIFO_LENLOG2  )
  ) u_be3_req_rcv (
  .clk                  (clk                     ),
  .rst_n                (rst_n                   ),
  .drbb_be_req          (drbb_be3_req            ),
  .drbb_be_req_info     (drbb_be3_req_info       ),
  .drbb_be_ack          (drbb_be3_ack            ),
  .rdlk_ack             (be3_rdlk_ack            ),
  .rdlk_req             (be3_rdlk_req            ),
  .rdlk_req_addr        (be3_rdlk_req_addr       ),
  .rdlk_req_size        (be3_rdlk_req_size       ),
  .rdlk_reqid           (be3_rdlk_reqid[5:0]     ),
  .rdlk_data            (be3_rdlk_data           ),
  .rdlk_valid           (be3_rdlk_valid          ),
  .rdlk_retnid          (be3_rdlk_retnid[5:0]    ),
  .rdlk_eop             (be3_rdlk_eop            ),
  .rdlk_resp_err_indr   (be3_rdlk_resp_err_indr  ),
  .ch0_lkfifo_push      (chn_lkfifo_push[12]     ),
  .ch0_lkfifo_push_addr (chn_lkfifo_push_addr[12]),
  .ch0_lkfifo_push_size (chn_lkfifo_push_size[12]),
  .ch0_lkfifo_full      (chn_lkfifo_full[12]     ),
  .ch0_lkfifo_din       (chn_lkfifo_din[12]      ),
  .ch0_lkfifo_avail     (chn_lkfifo_avail[12]    ),
  .ch1_lkfifo_push      (chn_lkfifo_push[13]     ),
  .ch1_lkfifo_push_addr (chn_lkfifo_push_addr[13]),
  .ch1_lkfifo_push_size (chn_lkfifo_push_size[13]),
  .ch1_lkfifo_full      (chn_lkfifo_full[13]     ),
  .ch1_lkfifo_din       (chn_lkfifo_din[13]      ),
  .ch1_lkfifo_avail     (chn_lkfifo_avail[13]    ),
  .ch2_lkfifo_push      (chn_lkfifo_push[14]     ),
  .ch2_lkfifo_push_addr (chn_lkfifo_push_addr[14]),
  .ch2_lkfifo_push_size (chn_lkfifo_push_size[14]),
  .ch2_lkfifo_full      (chn_lkfifo_full[14]     ),
  .ch2_lkfifo_din       (chn_lkfifo_din[14]      ),
  .ch2_lkfifo_avail     (chn_lkfifo_avail[14]    ),
  .ch3_lkfifo_push      (chn_lkfifo_push[15]     ),
  .ch3_lkfifo_push_addr (chn_lkfifo_push_addr[15]),
  .ch3_lkfifo_push_size (chn_lkfifo_push_size[15]),
  .ch3_lkfifo_full      (chn_lkfifo_full[15]     ),
  .ch3_lkfifo_din       (chn_lkfifo_din[15]      ),
  .ch3_lkfifo_avail     (chn_lkfifo_avail[15]    ),
  .slk_base_addr_h      (slk_base_addr_h         ),
  .slk_base_addr_l      (slk_base_addr_l         ),
  .hlk_base_addr_h      (hlk_base_addr_h         ),
  .hlk_base_addr_l      (hlk_base_addr_l         ),
  .ch0_req_nlb_reg      (chn_req_nlb_reg[12]     ),
  .ch1_req_nlb_reg      (chn_req_nlb_reg[13]     ),
  .ch2_req_nlb_reg      (chn_req_nlb_reg[14]     ),
  .ch3_req_nlb_reg      (chn_req_nlb_reg[15]     ),
  .ch0_rtry_lst_reg     (chn_rtry_lst_reg[12]    ),
  .ch1_rtry_lst_reg     (chn_rtry_lst_reg[13]    ),
  .ch2_rtry_lst_reg     (chn_rtry_lst_reg[14]    ),
  .ch3_rtry_lst_reg     (chn_rtry_lst_reg[15]    ),
  .ch0_req_nlb_reg_vld  (chn_req_nlb_reg_vld[12] ),
  .ch0_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[12]),
  .ch1_req_nlb_reg_vld  (chn_req_nlb_reg_vld[13] ),
  .ch1_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[13]),
  .ch2_req_nlb_reg_vld  (chn_req_nlb_reg_vld[14] ),
  .ch2_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[14]),
  .ch3_req_nlb_reg_vld  (chn_req_nlb_reg_vld[15] ),
  .ch3_req_nlb_reg_cnsm (chn_req_nlb_reg_cnsm[15]),
  .ch0_ctrllk_reg       (chn_ctrllk_reg[12]      ),
  .ch0_piflk_reg        (chn_piflk_reg[12]       ),
  .ch0_pislk_reg        (chn_pislk_reg[12]       ),
  .ch0_baselk_reg_vld   (chn_baselk_reg_vld[12]  ),
  .ch0_baselk_reg_cnsm  (chn_baselk_reg_cnsm[12] ),
  .ch1_ctrllk_reg       (chn_ctrllk_reg[13]      ),
  .ch1_piflk_reg        (chn_piflk_reg[13]       ),
  .ch1_pislk_reg        (chn_pislk_reg[13]       ),
  .ch1_baselk_reg_vld   (chn_baselk_reg_vld[13]  ),
  .ch1_baselk_reg_cnsm  (chn_baselk_reg_cnsm[13] ),
  .ch2_ctrllk_reg       (chn_ctrllk_reg[14]      ),
  .ch2_piflk_reg        (chn_piflk_reg[14]       ),
  .ch2_pislk_reg        (chn_pislk_reg[14]       ),
  .ch2_baselk_reg_vld   (chn_baselk_reg_vld[14]  ),
  .ch2_baselk_reg_cnsm  (chn_baselk_reg_cnsm[14] ),
  .ch3_ctrllk_reg       (chn_ctrllk_reg[15]      ),
  .ch3_piflk_reg        (chn_piflk_reg[15]       ),
  .ch3_pislk_reg        (chn_pislk_reg[15]       ),
  .ch3_baselk_reg_vld   (chn_baselk_reg_vld[15]  ),
  .ch3_baselk_reg_cnsm  (chn_baselk_reg_cnsm[15] )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch0_lkfifo (
  .push      (chn_lkfifo_push[0]     ),
  .push_addr (chn_lkfifo_push_addr[0]),
  .push_size (chn_lkfifo_push_size[0]),
  .din       (chn_lkfifo_adin[0]     ),
  .pop       (chn_lkfifo_pop[0]      ),
  .dout      (chn_lkfifo_dout[0]     ),
  .full      (chn_lkfifo_full[0]     ),
  .empty     (chn_lkfifo_empty[0]    ),
  .avail     (chn_lkfifo_avail[0]    ),
  .clk       (clk                    ),
  .rst_n     (rst_n                  )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch1_lkfifo (
  .push      (chn_lkfifo_push[1]     ),
  .push_addr (chn_lkfifo_push_addr[1]),
  .push_size (chn_lkfifo_push_size[1]),
  .din       (chn_lkfifo_adin[1]     ),
  .pop       (chn_lkfifo_pop[1]      ),
  .dout      (chn_lkfifo_dout[1]     ),
  .full      (chn_lkfifo_full[1]     ),
  .empty     (chn_lkfifo_empty[1]    ),
  .avail     (chn_lkfifo_avail[1]    ),
  .clk       (clk                    ),
  .rst_n     (rst_n                  )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch2_lkfifo (
  .push      (chn_lkfifo_push[2]     ),
  .push_addr (chn_lkfifo_push_addr[2]),
  .push_size (chn_lkfifo_push_size[2]),
  .din       (chn_lkfifo_adin[2]     ),
  .pop       (chn_lkfifo_pop[2]      ),
  .dout      (chn_lkfifo_dout[2]     ),
  .full      (chn_lkfifo_full[2]     ),
  .empty     (chn_lkfifo_empty[2]    ),
  .avail     (chn_lkfifo_avail[2]    ),
  .clk       (clk                    ),
  .rst_n     (rst_n                  )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch3_lkfifo (
  .push      (chn_lkfifo_push[3]     ),
  .push_addr (chn_lkfifo_push_addr[3]),
  .push_size (chn_lkfifo_push_size[3]),
  .din       (chn_lkfifo_adin[3]     ),
  .pop       (chn_lkfifo_pop[3]      ),
  .dout      (chn_lkfifo_dout[3]     ),
  .full      (chn_lkfifo_full[3]     ),
  .empty     (chn_lkfifo_empty[3]    ),
  .avail     (chn_lkfifo_avail[3]    ),
  .clk       (clk                    ),
  .rst_n     (rst_n                  )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch4_lkfifo (
  .push      (chn_lkfifo_push[4]     ),
  .push_addr (chn_lkfifo_push_addr[4]),
  .push_size (chn_lkfifo_push_size[4]),
  .din       (chn_lkfifo_adin[4]     ),
  .pop       (chn_lkfifo_pop[4]      ),
  .dout      (chn_lkfifo_dout[4]     ),
  .full      (chn_lkfifo_full[4]     ),
  .empty     (chn_lkfifo_empty[4]    ),
  .avail     (chn_lkfifo_avail[4]    ),
  .clk       (clk                    ),
  .rst_n     (rst_n                  )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch5_lkfifo (
  .push      (chn_lkfifo_push[5]     ),
  .push_addr (chn_lkfifo_push_addr[5]),
  .push_size (chn_lkfifo_push_size[5]),
  .din       (chn_lkfifo_adin[5]     ),
  .pop       (chn_lkfifo_pop[5]      ),
  .dout      (chn_lkfifo_dout[5]     ),
  .full      (chn_lkfifo_full[5]     ),
  .empty     (chn_lkfifo_empty[5]    ),
  .avail     (chn_lkfifo_avail[5]    ),
  .clk       (clk                    ),
  .rst_n     (rst_n                  )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch6_lkfifo (
  .push      (chn_lkfifo_push[6]     ),
  .push_addr (chn_lkfifo_push_addr[6]),
  .push_size (chn_lkfifo_push_size[6]),
  .din       (chn_lkfifo_adin[6]     ),
  .pop       (chn_lkfifo_pop[6]      ),
  .dout      (chn_lkfifo_dout[6]     ),
  .full      (chn_lkfifo_full[6]     ),
  .empty     (chn_lkfifo_empty[6]    ),
  .avail     (chn_lkfifo_avail[6]    ),
  .clk       (clk                    ),
  .rst_n     (rst_n                  )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch7_lkfifo (
  .push      (chn_lkfifo_push[7]     ),
  .push_addr (chn_lkfifo_push_addr[7]),
  .push_size (chn_lkfifo_push_size[7]),
  .din       (chn_lkfifo_adin[7]     ),
  .pop       (chn_lkfifo_pop[7]      ),
  .dout      (chn_lkfifo_dout[7]     ),
  .full      (chn_lkfifo_full[7]     ),
  .empty     (chn_lkfifo_empty[7]    ),
  .avail     (chn_lkfifo_avail[7]    ),
  .clk       (clk                    ),
  .rst_n     (rst_n                  )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch8_lkfifo (
  .push      (chn_lkfifo_push[8]     ),
  .push_addr (chn_lkfifo_push_addr[8]),
  .push_size (chn_lkfifo_push_size[8]),
  .din       (chn_lkfifo_adin[8]     ),
  .pop       (chn_lkfifo_pop[8]      ),
  .dout      (chn_lkfifo_dout[8]     ),
  .full      (chn_lkfifo_full[8]     ),
  .empty     (chn_lkfifo_empty[8]    ),
  .avail     (chn_lkfifo_avail[8]    ),
  .clk       (clk                    ),
  .rst_n     (rst_n                  )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch9_lkfifo (
  .push      (chn_lkfifo_push[9]     ),
  .push_addr (chn_lkfifo_push_addr[9]),
  .push_size (chn_lkfifo_push_size[9]),
  .din       (chn_lkfifo_adin[9]     ),
  .pop       (chn_lkfifo_pop[9]      ),
  .dout      (chn_lkfifo_dout[9]     ),
  .full      (chn_lkfifo_full[9]     ),
  .empty     (chn_lkfifo_empty[9]    ),
  .avail     (chn_lkfifo_avail[9]    ),
  .clk       (clk                    ),
  .rst_n     (rst_n                  )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch10_lkfifo (
  .push      (chn_lkfifo_push[10]     ),
  .push_addr (chn_lkfifo_push_addr[10]),
  .push_size (chn_lkfifo_push_size[10]),
  .din       (chn_lkfifo_adin[10]     ),
  .pop       (chn_lkfifo_pop[10]      ),
  .dout      (chn_lkfifo_dout[10]     ),
  .full      (chn_lkfifo_full[10]     ),
  .empty     (chn_lkfifo_empty[10]    ),
  .avail     (chn_lkfifo_avail[10]    ),
  .clk       (clk                     ),
  .rst_n     (rst_n                   )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch11_lkfifo (
  .push      (chn_lkfifo_push[11]     ),
  .push_addr (chn_lkfifo_push_addr[11]),
  .push_size (chn_lkfifo_push_size[11]),
  .din       (chn_lkfifo_adin[11]     ),
  .pop       (chn_lkfifo_pop[11]      ),
  .dout      (chn_lkfifo_dout[11]     ),
  .full      (chn_lkfifo_full[11]     ),
  .empty     (chn_lkfifo_empty[11]    ),
  .avail     (chn_lkfifo_avail[11]    ),
  .clk       (clk                     ),
  .rst_n     (rst_n                   )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch12_lkfifo (
  .push      (chn_lkfifo_push[12]     ),
  .push_addr (chn_lkfifo_push_addr[12]),
  .push_size (chn_lkfifo_push_size[12]),
  .din       (chn_lkfifo_adin[12]     ),
  .pop       (chn_lkfifo_pop[12]      ),
  .dout      (chn_lkfifo_dout[12]     ),
  .full      (chn_lkfifo_full[12]     ),
  .empty     (chn_lkfifo_empty[12]    ),
  .avail     (chn_lkfifo_avail[12]    ),
  .clk       (clk                     ),
  .rst_n     (rst_n                   )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch13_lkfifo (
  .push      (chn_lkfifo_push[13]     ),
  .push_addr (chn_lkfifo_push_addr[13]),
  .push_size (chn_lkfifo_push_size[13]),
  .din       (chn_lkfifo_adin[13]     ),
  .pop       (chn_lkfifo_pop[13]      ),
  .dout      (chn_lkfifo_dout[13]     ),
  .full      (chn_lkfifo_full[13]     ),
  .empty     (chn_lkfifo_empty[13]    ),
  .avail     (chn_lkfifo_avail[13]    ),
  .clk       (clk                     ),
  .rst_n     (rst_n                   )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch14_lkfifo (
  .push      (chn_lkfifo_push[14]     ),
  .push_addr (chn_lkfifo_push_addr[14]),
  .push_size (chn_lkfifo_push_size[14]),
  .din       (chn_lkfifo_adin[14]     ),
  .pop       (chn_lkfifo_pop[14]      ),
  .dout      (chn_lkfifo_dout[14]     ),
  .full      (chn_lkfifo_full[14]     ),
  .empty     (chn_lkfifo_empty[14]    ),
  .avail     (chn_lkfifo_avail[14]    ),
  .clk       (clk                     ),
  .rst_n     (rst_n                   )
);

nvmc_drbb_w2nfifo #(
  .DWIDTH     (LKFIFO_DWID      ),
  .LEN        (2**LKFIFO_LENLOG2),
  .LEN_LOG2   (LKFIFO_LENLOG2   ),
  .DEPTH      (2**LKFIFO_DEPLOG2),
  .DEPTH_LOG2 (LKFIFO_DEPLOG2   )
) u_ch15_lkfifo (
  .push      (chn_lkfifo_push[15]     ),
  .push_addr (chn_lkfifo_push_addr[15]),
  .push_size (chn_lkfifo_push_size[15]),
  .din       (chn_lkfifo_adin[15]     ),
  .pop       (chn_lkfifo_pop[15]      ),
  .dout      (chn_lkfifo_dout[15]     ),
  .full      (chn_lkfifo_full[15]     ),
  .empty     (chn_lkfifo_empty[15]    ),
  .avail     (chn_lkfifo_avail[15]    ),
  .clk       (clk                     ),
  .rst_n     (rst_n                   )
);

nvmc_sync_fifo #(
  .WIDTH    (RDLK_ERR_FIFO_DWID  ),
  .DEPTH    (RDLK_ERR_FIFO_DEP   ),
  .DEPTHLOG (RDLK_ERR_FIFO_DEPLOG)
) u_rdlk_err_fifo (
  .clk      (clk                ),
  .rst_n    (rst_n              ),
  .push     (rdlk_err_fifo_push ),
  .pop      (rdlk_err_fifo_pop  ),
  .flush    (rdlk_err_fifo_flush),
  .data_in  (rdlk_err_fifo_din  ),
  .data_out (rdlk_err_fifo_dout ),
  .empty    (rdlk_err_fifo_empty),
  .full     (rdlk_err_fifo_full ),
  .avail    ()
);

endmodule
