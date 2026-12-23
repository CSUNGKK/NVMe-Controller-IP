`include "nvmc_drbb_def.svh"
module nvmc_drbb_link_parse #(
  parameter CHN_REQID_MAX           = 20,
  parameter BUF1_SEG_NUM_LOG2       = 2,
  parameter BUF1_SEG_RSV_QUEUE_DWID = BUF1_SEG_NUM_LOG2+36+$clog2(CHN_REQID_MAX),
  parameter LKFIFO_ODWID            = 128,
  parameter AXIM_H_WR_AWID          = 64,
  parameter CHNUM                   = 16
)(
  input                                      buf1_seg_rsv_queue_empty,
  output logic                               buf1_seg_rsv_queue_pop,
  input        [BUF1_SEG_RSV_QUEUE_DWID-1:0] buf1_seg_rsv_queue_dout,

  output logic [CHNUM-1:0]                   link_fifo_pop,
  input        [CHNUM-1:0]                   link_fifo_empty,
  input        [LKFIFO_ODWID-1:0]            link_fifo_dout[CHNUM-1:0],

  output logic [AXIM_H_WR_AWID-1:0]          trans_addr,
  output logic [31:0]                        trans_size,
  output logic [10:0]                        trans_uid,
  output logic [BUF1_SEG_NUM_LOG2-1:0]       trans_seg_num,
  output logic [3:0]                         trans_chid,
  output logic                               trans_lba_last_tr,
  output logic [6:0]                         trans_ctrl_id,
  output logic                               trans_port_id,
  output logic [$clog2(CHN_REQID_MAX)-1:0]   trans_req_id,
  output logic [3:0]                         trans_dpkg_nlb,
  output logic                               trans_last_lba,
  output logic                               trans_push_req,
  input                                      trans_push_ack,
  input        [CHN_REQID_MAX-1:0]           req_id_exec_err_avail[CHNUM-1:0],

  input                                      clk,
  input                                      rst_n
);


`define NVMC_DRBB_DEF_STRUCT
`include "nvmc_drbb_def.svh"
`undef NVMC_DRBB_DEF_STRUCT
parameter TRANS_REQ_IDLE = 2'b00;
parameter TRANS_REQ_ARB  = 2'b01;
parameter TRANS_REQ_BUSY = 2'b10;

logic                             trans_req_ture;
logic                             trans_req_arb_en;
logic                             trans_req_arb_done;
logic [1:0]                       trans_req_state;
logic [1:0]                       trans_req_state_next;
logic                             trans_push_req_next;
logic [3:0]                       trans_req_arb_sel;

logic [AXIM_H_WR_AWID-1:0]        be0_trans_addr;
logic [31:0]                      be0_trans_size;
logic [10:0]                      be0_trans_uid;
logic [BUF1_SEG_NUM_LOG2-1:0]     be0_trans_seg_num;
logic [1:0]                       be0_trans_chid;
logic                             be0_trans_lba_last_tr;
logic [6:0]                       be0_trans_ctrl_id;
logic                             be0_trans_port_id;
logic [$clog2(CHN_REQID_MAX)-1:0] be0_trans_req_id;
logic [3:0]                       be0_trans_dpkg_nlb;
logic                             be0_trans_last_lba;
logic                             be0_trans_push_req;
logic                             be0_trans_push_ack;
logic                             be0_buf1_seg_rsv_queue_pop;
logic [AXIM_H_WR_AWID-1:0]        be1_trans_addr;
logic [31:0]                      be1_trans_size;
logic [10:0]                      be1_trans_uid;
logic [BUF1_SEG_NUM_LOG2-1:0]     be1_trans_seg_num;
logic [1:0]                       be1_trans_chid;
logic                             be1_trans_lba_last_tr;
logic [6:0]                       be1_trans_ctrl_id;
logic                             be1_trans_port_id;
logic [$clog2(CHN_REQID_MAX)-1:0] be1_trans_req_id;
logic [3:0]                       be1_trans_dpkg_nlb;
logic                             be1_trans_last_lba;
logic                             be1_trans_push_req;
logic                             be1_trans_push_ack;
logic                             be1_buf1_seg_rsv_queue_pop;
logic [AXIM_H_WR_AWID-1:0]        be2_trans_addr;
logic [31:0]                      be2_trans_size;
logic [10:0]                      be2_trans_uid;
logic [BUF1_SEG_NUM_LOG2-1:0]     be2_trans_seg_num;
logic [1:0]                       be2_trans_chid;
logic                             be2_trans_lba_last_tr;
logic [6:0]                       be2_trans_ctrl_id;
logic                             be2_trans_port_id;
logic [$clog2(CHN_REQID_MAX)-1:0] be2_trans_req_id;
logic [3:0]                       be2_trans_dpkg_nlb;
logic                             be2_trans_last_lba;
logic                             be2_trans_push_req;
logic                             be2_trans_push_ack;
logic                             be2_buf1_seg_rsv_queue_pop;
logic [AXIM_H_WR_AWID-1:0]        be3_trans_addr;
logic [31:0]                      be3_trans_size;
logic [10:0]                      be3_trans_uid;
logic [BUF1_SEG_NUM_LOG2-1:0]     be3_trans_seg_num;
logic [1:0]                       be3_trans_chid;
logic                             be3_trans_lba_last_tr;
logic [6:0]                       be3_trans_ctrl_id;
logic                             be3_trans_port_id;
logic [$clog2(CHN_REQID_MAX)-1:0] be3_trans_req_id;
logic [3:0]                       be3_trans_dpkg_nlb;
logic                             be3_trans_last_lba;
logic                             be3_trans_push_req;
logic                             be3_trans_push_ack;
logic                             be3_buf1_seg_rsv_queue_pop;

logic                             trans_lba_last_tr_int;
logic [AXIM_H_WR_AWID-1:0]        trans_addr_int;
logic [31:0]                      trans_size_int;
logic [10:0]                      trans_uid_int;
logic [BUF1_SEG_NUM_LOG2-1:0]     trans_seg_num_int;
logic [3:0]                       trans_chid_int;
logic [6:0]                       trans_ctrl_id_int;
logic                             trans_port_id_int;
logic [$clog2(CHN_REQID_MAX)-1:0] trans_req_id_int;
logic [3:0]                       trans_dpkg_nlb_int;
logic                             trans_last_lba_int;
logic                             trans_lba_last_tr_next;
logic [AXIM_H_WR_AWID-1:0]        trans_addr_next;
logic [31:0]                      trans_size_next;
logic [10:0]                      trans_uid_next;
logic [BUF1_SEG_NUM_LOG2-1:0]     trans_seg_num_next;
logic [3:0]                       trans_chid_next;
logic [6:0]                       trans_ctrl_id_next;
logic                             trans_port_id_next;
logic [$clog2(CHN_REQID_MAX)-1:0] trans_req_id_next;
logic [3:0]                       trans_dpkg_nlb_next;
logic                             trans_last_lba_next;

logic [CHN_REQID_MAX-1:0]         req_id_exec_err_avail_be0[3:0];
logic [CHN_REQID_MAX-1:0]         req_id_exec_err_avail_be1[3:0];
logic [CHN_REQID_MAX-1:0]         req_id_exec_err_avail_be2[3:0];
logic [CHN_REQID_MAX-1:0]         req_id_exec_err_avail_be3[3:0];


assign buf1_seg_rsv_queue_pop    = be0_buf1_seg_rsv_queue_pop|be1_buf1_seg_rsv_queue_pop|
                                   be2_buf1_seg_rsv_queue_pop|be3_buf1_seg_rsv_queue_pop;
assign trans_req_ture   = be0_trans_push_req|be1_trans_push_req|be2_trans_push_req|be3_trans_push_req;
assign trans_req_arb_en = trans_req_ture &(trans_req_state==TRANS_REQ_IDLE);

assign be0_trans_push_ack = trans_req_arb_sel[0] &trans_push_ack &be0_trans_push_req;
assign be1_trans_push_ack = trans_req_arb_sel[1] &trans_push_ack &be1_trans_push_req;
assign be2_trans_push_ack = trans_req_arb_sel[2] &trans_push_ack &be2_trans_push_req;
assign be3_trans_push_ack = trans_req_arb_sel[3] &trans_push_ack &be3_trans_push_req;

assign trans_addr_int            = ({AXIM_H_WR_AWID{trans_req_arb_sel[0]}} &be0_trans_addr)|
                                   ({AXIM_H_WR_AWID{trans_req_arb_sel[1]}} &be1_trans_addr)|
                                   ({AXIM_H_WR_AWID{trans_req_arb_sel[2]}} &be2_trans_addr)|
                                   ({AXIM_H_WR_AWID{trans_req_arb_sel[3]}} &be3_trans_addr);
assign trans_size_int            = ({32{trans_req_arb_sel[0]}} &be0_trans_size)|
                                   ({32{trans_req_arb_sel[1]}} &be1_trans_size)|
                                   ({32{trans_req_arb_sel[2]}} &be2_trans_size)|
                                   ({32{trans_req_arb_sel[3]}} &be3_trans_size);
assign trans_uid_int             = ({11{trans_req_arb_sel[0]}} &be0_trans_uid)|
                                   ({11{trans_req_arb_sel[1]}} &be1_trans_uid)|
                                   ({11{trans_req_arb_sel[2]}} &be2_trans_uid)|
                                   ({11{trans_req_arb_sel[3]}} &be3_trans_uid);
assign trans_seg_num_int         = ({BUF1_SEG_NUM_LOG2{trans_req_arb_sel[0]}} &be0_trans_seg_num)|
                                   ({BUF1_SEG_NUM_LOG2{trans_req_arb_sel[1]}} &be1_trans_seg_num)|
                                   ({BUF1_SEG_NUM_LOG2{trans_req_arb_sel[2]}} &be2_trans_seg_num)|
                                   ({BUF1_SEG_NUM_LOG2{trans_req_arb_sel[3]}} &be3_trans_seg_num);
assign trans_chid_int            = ({4{trans_req_arb_sel[0]}} &{2'd0,be0_trans_chid})|
                                   ({4{trans_req_arb_sel[1]}} &{2'd1,be1_trans_chid})|
                                   ({4{trans_req_arb_sel[2]}} &{2'd2,be2_trans_chid})|
                                   ({4{trans_req_arb_sel[3]}} &{2'd3,be3_trans_chid});
assign trans_lba_last_tr_int     = (trans_req_arb_sel[0] &be0_trans_lba_last_tr)|
                                   (trans_req_arb_sel[1] &be1_trans_lba_last_tr)|
                                   (trans_req_arb_sel[2] &be2_trans_lba_last_tr)|
                                   (trans_req_arb_sel[3] &be3_trans_lba_last_tr);


assign trans_ctrl_id_int         = ({7{trans_req_arb_sel[0]}} &be0_trans_ctrl_id)|
                                   ({7{trans_req_arb_sel[1]}} &be1_trans_ctrl_id)|
                                   ({7{trans_req_arb_sel[2]}} &be2_trans_ctrl_id)|
                                   ({7{trans_req_arb_sel[3]}} &be3_trans_ctrl_id);
assign trans_port_id_int         = (trans_req_arb_sel[0] &be0_trans_port_id)|
                                   (trans_req_arb_sel[1] &be1_trans_port_id)|
                                   (trans_req_arb_sel[2] &be2_trans_port_id)|
                                   (trans_req_arb_sel[3] &be3_trans_port_id);
assign trans_req_id_int          = ({($clog2(CHN_REQID_MAX)){trans_req_arb_sel[0]}} &be0_trans_req_id)|
                                   ({($clog2(CHN_REQID_MAX)){trans_req_arb_sel[1]}} &be1_trans_req_id)|
                                   ({($clog2(CHN_REQID_MAX)){trans_req_arb_sel[2]}} &be2_trans_req_id)|
                                   ({($clog2(CHN_REQID_MAX)){trans_req_arb_sel[3]}} &be3_trans_req_id);
assign trans_dpkg_nlb_int        = ({4{trans_req_arb_sel[0]}} &be0_trans_dpkg_nlb)|
                                   ({4{trans_req_arb_sel[1]}} &be1_trans_dpkg_nlb)|
                                   ({4{trans_req_arb_sel[2]}} &be2_trans_dpkg_nlb)|
                                   ({4{trans_req_arb_sel[3]}} &be3_trans_dpkg_nlb);
assign trans_last_lba_int        = (trans_req_arb_sel[0] &be0_trans_last_lba)|
                                   (trans_req_arb_sel[1] &be1_trans_last_lba)|
                                   (trans_req_arb_sel[2] &be2_trans_last_lba)|
                                   (trans_req_arb_sel[3] &be3_trans_last_lba);

assign req_id_exec_err_avail_be0[0] = req_id_exec_err_avail[0];
assign req_id_exec_err_avail_be0[1] = req_id_exec_err_avail[1];
assign req_id_exec_err_avail_be0[2] = req_id_exec_err_avail[2];
assign req_id_exec_err_avail_be0[3] = req_id_exec_err_avail[3];
assign req_id_exec_err_avail_be1[0] = req_id_exec_err_avail[4];
assign req_id_exec_err_avail_be1[1] = req_id_exec_err_avail[5];
assign req_id_exec_err_avail_be1[2] = req_id_exec_err_avail[6];
assign req_id_exec_err_avail_be1[3] = req_id_exec_err_avail[7];
assign req_id_exec_err_avail_be2[0] = req_id_exec_err_avail[8];
assign req_id_exec_err_avail_be2[1] = req_id_exec_err_avail[9];
assign req_id_exec_err_avail_be2[2] = req_id_exec_err_avail[10];
assign req_id_exec_err_avail_be2[3] = req_id_exec_err_avail[11];
assign req_id_exec_err_avail_be3[0] = req_id_exec_err_avail[12];
assign req_id_exec_err_avail_be3[1] = req_id_exec_err_avail[13];
assign req_id_exec_err_avail_be3[2] = req_id_exec_err_avail[14];
assign req_id_exec_err_avail_be3[3] = req_id_exec_err_avail[15];

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    trans_req_arb_done <= 1'b0;
  end else begin
    trans_req_arb_done <= trans_req_arb_en;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    trans_req_state   <= TRANS_REQ_IDLE;
    trans_push_req    <= 1'b0;
    trans_addr        <= {AXIM_H_WR_AWID{1'b0}};
    trans_size        <= 32'h0;
    trans_uid         <= 11'h0;
    trans_seg_num     <= {BUF1_SEG_NUM_LOG2{1'b0}};
    trans_chid        <= 4'h0;
    trans_ctrl_id     <= 7'h0;
    trans_port_id     <= 1'b0;
    trans_req_id      <= {($clog2(CHN_REQID_MAX)){1'b0}};
    trans_dpkg_nlb<= 4'h0;
    trans_last_lba    <= 1'b0;
    trans_lba_last_tr <= 1'b0;
  end else begin
    trans_req_state   <= trans_req_state_next;
    trans_push_req    <= trans_push_req_next;
    trans_addr        <= trans_addr_next;
    trans_size        <= trans_size_next;
    trans_uid         <= trans_uid_next;
    trans_seg_num     <= trans_seg_num_next;
    trans_chid        <= trans_chid_next;
    trans_ctrl_id     <= trans_ctrl_id_next;
    trans_port_id     <= trans_port_id_next;
    trans_req_id      <= trans_req_id_next;
    trans_dpkg_nlb<= trans_dpkg_nlb_next;
    trans_last_lba    <= trans_last_lba_next;
    trans_lba_last_tr <= trans_lba_last_tr_next;
  end
end

always_comb begin
  trans_req_state_next   = trans_req_state;
  trans_push_req_next    = trans_push_req;
  trans_addr_next        = trans_addr;
  trans_size_next        = trans_size;
  trans_uid_next         = trans_uid;
  trans_seg_num_next     = trans_seg_num;
  trans_chid_next        = trans_chid;
  trans_ctrl_id_next     = trans_ctrl_id;
  trans_port_id_next     = trans_port_id;
  trans_req_id_next      = trans_req_id;
  trans_dpkg_nlb_next= trans_dpkg_nlb;
  trans_last_lba_next    = trans_last_lba;
  trans_lba_last_tr_next = trans_lba_last_tr;
  case(trans_req_state)
  TRANS_REQ_IDLE: begin
                    if(trans_req_ture) begin
                      trans_req_state_next = TRANS_REQ_ARB;
                    end else begin
                      trans_req_state_next = TRANS_REQ_IDLE;
                    end
                  end
  TRANS_REQ_ARB : begin
                    if(trans_req_arb_done) begin
                      trans_push_req_next    = 1'b1;
                      trans_addr_next        = trans_addr_int;
                      trans_size_next        = trans_size_int;
                      trans_uid_next         = trans_uid_int;
                      trans_seg_num_next     = trans_seg_num_int;
                      trans_chid_next        = trans_chid_int;
                      trans_ctrl_id_next     = trans_ctrl_id_int;
                      trans_port_id_next     = trans_port_id_int;
                      trans_req_id_next      = trans_req_id_int;
                      trans_dpkg_nlb_next= trans_dpkg_nlb_int;
                      trans_last_lba_next    = trans_last_lba_int;
                      trans_lba_last_tr_next = trans_lba_last_tr_int;
                      trans_req_state_next   = TRANS_REQ_BUSY;
                    end else begin
                      trans_push_req_next = 1'b0;
                      trans_req_state_next = TRANS_REQ_ARB;
                    end
                  end
  TRANS_REQ_BUSY: begin
                    if(trans_push_req &trans_push_ack) begin
                      trans_push_req_next = 1'b0;
                      trans_req_state_next = TRANS_REQ_IDLE;
                    end else begin
                      trans_req_state_next = TRANS_REQ_BUSY;
                    end
                  end
  default:        trans_req_state_next = TRANS_REQ_IDLE;
  endcase
end


nvmc_drbb_link_parse_ch4 #(
  .CHN_REQID_MAX           (CHN_REQID_MAX          ),
  .BUF1_SEG_NUM_LOG2       (BUF1_SEG_NUM_LOG2      ),
  .BUF1_SEG_RSV_QUEUE_DWID (BUF1_SEG_RSV_QUEUE_DWID),
  .LKFIFO_ODWID            (LKFIFO_ODWID           ),
  .AXIM_H_WR_AWID          (AXIM_H_WR_AWID         ),
  .BEID                    (0                      )
  ) u_drbb_link_parse_be0 (
  .buf1_seg_rsv_queue_empty (buf1_seg_rsv_queue_empty  ),
  .buf1_seg_rsv_queue_pop   (be0_buf1_seg_rsv_queue_pop),
  .buf1_seg_rsv_queue_dout  (buf1_seg_rsv_queue_dout   ),
  .ch0_link_fifo_pop        (link_fifo_pop[0]          ),
  .ch0_link_fifo_empty      (link_fifo_empty[0]        ),
  .ch0_link_fifo_dout       (link_fifo_dout[0]         ),
  .ch1_link_fifo_pop        (link_fifo_pop[1]          ),
  .ch1_link_fifo_empty      (link_fifo_empty[1]        ),
  .ch1_link_fifo_dout       (link_fifo_dout[1]         ),
  .ch2_link_fifo_pop        (link_fifo_pop[2]          ),
  .ch2_link_fifo_empty      (link_fifo_empty[2]        ),
  .ch2_link_fifo_dout       (link_fifo_dout[2]         ),
  .ch3_link_fifo_pop        (link_fifo_pop[3]          ),
  .ch3_link_fifo_empty      (link_fifo_empty[3]        ),
  .ch3_link_fifo_dout       (link_fifo_dout[3]         ),
  .trans_addr               (be0_trans_addr            ),
  .trans_size               (be0_trans_size            ),
  .trans_uid                (be0_trans_uid             ),
  .trans_seg_num            (be0_trans_seg_num         ),
  .trans_chid               (be0_trans_chid            ),
  .trans_lba_last_tr        (be0_trans_lba_last_tr     ),
  .trans_ctrl_id            (be0_trans_ctrl_id         ),
  .trans_port_id            (be0_trans_port_id         ),
  .trans_req_id             (be0_trans_req_id          ),
  .trans_dpkg_nlb           (be0_trans_dpkg_nlb        ),
  .trans_last_lba           (be0_trans_last_lba        ),
  .trans_push_req           (be0_trans_push_req        ),
  .trans_push_ack           (be0_trans_push_ack        ),
  .req_id_exec_err_avail_be (req_id_exec_err_avail_be0 ),
  .clk                      (clk                       ),
  .rst_n                    (rst_n                     )
);

nvmc_drbb_link_parse_ch4 #(
  .CHN_REQID_MAX           (CHN_REQID_MAX          ),
  .BUF1_SEG_NUM_LOG2       (BUF1_SEG_NUM_LOG2      ),
  .BUF1_SEG_RSV_QUEUE_DWID (BUF1_SEG_RSV_QUEUE_DWID),
  .LKFIFO_ODWID            (LKFIFO_ODWID           ),
  .AXIM_H_WR_AWID          (AXIM_H_WR_AWID         ),
  .BEID                    (1                      )
  ) u_drbb_link_parse_be1 (
  .buf1_seg_rsv_queue_empty (buf1_seg_rsv_queue_empty  ),
  .buf1_seg_rsv_queue_pop   (be1_buf1_seg_rsv_queue_pop),
  .buf1_seg_rsv_queue_dout  (buf1_seg_rsv_queue_dout   ),
  .ch0_link_fifo_pop        (link_fifo_pop[4]          ),
  .ch0_link_fifo_empty      (link_fifo_empty[4]        ),
  .ch0_link_fifo_dout       (link_fifo_dout[4]         ),
  .ch1_link_fifo_pop        (link_fifo_pop[5]          ),
  .ch1_link_fifo_empty      (link_fifo_empty[5]        ),
  .ch1_link_fifo_dout       (link_fifo_dout[5]         ),
  .ch2_link_fifo_pop        (link_fifo_pop[6]          ),
  .ch2_link_fifo_empty      (link_fifo_empty[6]        ),
  .ch2_link_fifo_dout       (link_fifo_dout[6]         ),
  .ch3_link_fifo_pop        (link_fifo_pop[7]          ),
  .ch3_link_fifo_empty      (link_fifo_empty[7]        ),
  .ch3_link_fifo_dout       (link_fifo_dout[7]         ),
  .trans_addr               (be1_trans_addr            ),
  .trans_size               (be1_trans_size            ),
  .trans_uid                (be1_trans_uid             ),
  .trans_seg_num            (be1_trans_seg_num         ),
  .trans_chid               (be1_trans_chid            ),
  .trans_lba_last_tr        (be1_trans_lba_last_tr     ),
  .trans_ctrl_id            (be1_trans_ctrl_id         ),
  .trans_port_id            (be1_trans_port_id         ),
  .trans_req_id             (be1_trans_req_id          ),
  .trans_dpkg_nlb           (be1_trans_dpkg_nlb        ),
  .trans_last_lba           (be1_trans_last_lba        ),
  .trans_push_req           (be1_trans_push_req        ),
  .trans_push_ack           (be1_trans_push_ack        ),
  .req_id_exec_err_avail_be (req_id_exec_err_avail_be1 ),
  .clk                      (clk                       ),
  .rst_n                    (rst_n                     )
);

nvmc_drbb_link_parse_ch4 #(
  .CHN_REQID_MAX           (CHN_REQID_MAX          ),
  .BUF1_SEG_NUM_LOG2       (BUF1_SEG_NUM_LOG2      ),
  .BUF1_SEG_RSV_QUEUE_DWID (BUF1_SEG_RSV_QUEUE_DWID),
  .LKFIFO_ODWID            (LKFIFO_ODWID           ),
  .AXIM_H_WR_AWID          (AXIM_H_WR_AWID         ),
  .BEID                    (2                      )
  ) u_drbb_link_parse_be2 (
  .buf1_seg_rsv_queue_empty (buf1_seg_rsv_queue_empty  ),
  .buf1_seg_rsv_queue_pop   (be2_buf1_seg_rsv_queue_pop),
  .buf1_seg_rsv_queue_dout  (buf1_seg_rsv_queue_dout   ),
  .ch0_link_fifo_pop        (link_fifo_pop[8]          ),
  .ch0_link_fifo_empty      (link_fifo_empty[8]        ),
  .ch0_link_fifo_dout       (link_fifo_dout[8]         ),
  .ch1_link_fifo_pop        (link_fifo_pop[9]          ),
  .ch1_link_fifo_empty      (link_fifo_empty[9]        ),
  .ch1_link_fifo_dout       (link_fifo_dout[9]         ),
  .ch2_link_fifo_pop        (link_fifo_pop[10]         ),
  .ch2_link_fifo_empty      (link_fifo_empty[10]       ),
  .ch2_link_fifo_dout       (link_fifo_dout[10]        ),
  .ch3_link_fifo_pop        (link_fifo_pop[11]         ),
  .ch3_link_fifo_empty      (link_fifo_empty[11]       ),
  .ch3_link_fifo_dout       (link_fifo_dout[11]        ),
  .trans_addr               (be2_trans_addr            ),
  .trans_size               (be2_trans_size            ),
  .trans_uid                (be2_trans_uid             ),
  .trans_seg_num            (be2_trans_seg_num         ),
  .trans_chid               (be2_trans_chid            ),
  .trans_lba_last_tr        (be2_trans_lba_last_tr     ),
  .trans_ctrl_id            (be2_trans_ctrl_id         ),
  .trans_port_id            (be2_trans_port_id         ),
  .trans_req_id             (be2_trans_req_id          ),
  .trans_dpkg_nlb           (be2_trans_dpkg_nlb        ),
  .trans_last_lba           (be2_trans_last_lba        ),
  .trans_push_req           (be2_trans_push_req        ),
  .trans_push_ack           (be2_trans_push_ack        ),
  .req_id_exec_err_avail_be (req_id_exec_err_avail_be2 ),
  .clk                      (clk                       ),
  .rst_n                    (rst_n                     )
);

nvmc_drbb_link_parse_ch4 #(
  .CHN_REQID_MAX           (CHN_REQID_MAX          ),
  .BUF1_SEG_NUM_LOG2       (BUF1_SEG_NUM_LOG2      ),
  .BUF1_SEG_RSV_QUEUE_DWID (BUF1_SEG_RSV_QUEUE_DWID),
  .LKFIFO_ODWID            (LKFIFO_ODWID           ),
  .AXIM_H_WR_AWID          (AXIM_H_WR_AWID         ),
  .BEID                    (3                      )
  ) u_drbb_link_parse_be3 (
  .buf1_seg_rsv_queue_empty (buf1_seg_rsv_queue_empty  ),
  .buf1_seg_rsv_queue_pop   (be3_buf1_seg_rsv_queue_pop),
  .buf1_seg_rsv_queue_dout  (buf1_seg_rsv_queue_dout   ),
  .ch0_link_fifo_pop        (link_fifo_pop[12]         ),
  .ch0_link_fifo_empty      (link_fifo_empty[12]       ),
  .ch0_link_fifo_dout       (link_fifo_dout[12]        ),
  .ch1_link_fifo_pop        (link_fifo_pop[13]         ),
  .ch1_link_fifo_empty      (link_fifo_empty[13]       ),
  .ch1_link_fifo_dout       (link_fifo_dout[13]        ),
  .ch2_link_fifo_pop        (link_fifo_pop[14]         ),
  .ch2_link_fifo_empty      (link_fifo_empty[14]       ),
  .ch2_link_fifo_dout       (link_fifo_dout[14]        ),
  .ch3_link_fifo_pop        (link_fifo_pop[15]         ),
  .ch3_link_fifo_empty      (link_fifo_empty[15]       ),
  .ch3_link_fifo_dout       (link_fifo_dout[15]        ),
  .trans_addr               (be3_trans_addr            ),
  .trans_size               (be3_trans_size            ),
  .trans_uid                (be3_trans_uid             ),
  .trans_seg_num            (be3_trans_seg_num         ),
  .trans_chid               (be3_trans_chid            ),
  .trans_lba_last_tr        (be3_trans_lba_last_tr     ),
  .trans_ctrl_id            (be3_trans_ctrl_id         ),
  .trans_port_id            (be3_trans_port_id         ),
  .trans_req_id             (be3_trans_req_id          ),
  .trans_dpkg_nlb           (be3_trans_dpkg_nlb        ),
  .trans_last_lba           (be3_trans_last_lba        ),
  .trans_push_req           (be3_trans_push_req        ),
  .trans_push_ack           (be3_trans_push_ack        ),
  .req_id_exec_err_avail_be (req_id_exec_err_avail_be3 ),
  .clk                      (clk                       ),
  .rst_n                    (rst_n                     )
);

nvmc_drbb_arb4 u_trans_arb (
  .clk     (clk               ),
  .rst_n   (rst_n             ),
  .req_sel (trans_req_arb_sel ),
  .a_req   (be0_trans_push_req),
  .b_req   (be1_trans_push_req),
  .c_req   (be2_trans_push_req),
  .d_req   (be3_trans_push_req),
  .arb_en  (trans_req_arb_en  )
);

endmodule
