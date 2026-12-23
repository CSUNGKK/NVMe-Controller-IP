`include "nvmc_drbb_def.svh"
module nvmc_drbb_link_parse_ch4 #(
  parameter CHN_REQID_MAX           = 20,
  parameter BUF1_SEG_NUM_LOG2       = 2,
  parameter BUF1_SEG_RSV_QUEUE_DWID = BUF1_SEG_NUM_LOG2+34+1,
  parameter LKFIFO_ODWID            = 128,
  parameter AXIM_H_WR_AWID          = 64,
  parameter BEID                    = 0
)(
  input                                      buf1_seg_rsv_queue_empty,
  output logic                               buf1_seg_rsv_queue_pop,
  input        [BUF1_SEG_RSV_QUEUE_DWID-1:0] buf1_seg_rsv_queue_dout,

  output logic                               ch0_link_fifo_pop,
  input                                      ch0_link_fifo_empty,
  input        [16*8-1:0]                    ch0_link_fifo_dout,
  output logic                               ch1_link_fifo_pop,
  input                                      ch1_link_fifo_empty,
  input        [16*8-1:0]                    ch1_link_fifo_dout,
  output logic                               ch2_link_fifo_pop,
  input                                      ch2_link_fifo_empty,
  input        [16*8-1:0]                    ch2_link_fifo_dout,
  output logic                               ch3_link_fifo_pop,
  input                                      ch3_link_fifo_empty,
  input        [16*8-1:0]                    ch3_link_fifo_dout,

  output logic [AXIM_H_WR_AWID-1:0]          trans_addr,
  output logic [31:0]                        trans_size,
  output logic [10:0]                        trans_uid,
  output logic [BUF1_SEG_NUM_LOG2-1:0]       trans_seg_num,
  output logic [1:0]                         trans_chid,
  output logic                               trans_lba_last_tr,
  output logic [6:0]                         trans_ctrl_id,
  output logic                               trans_port_id,
  output logic [$clog2(CHN_REQID_MAX)-1:0]   trans_req_id,
  output logic [3:0]                         trans_dpkg_nlb,
  output logic                               trans_last_lba,
  output logic                               trans_push_req,
  input                                      trans_push_ack,
  input        [CHN_REQID_MAX-1:0]           req_id_exec_err_avail_be[3:0],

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
logic [3:0]                       trans_req_arb_sel;
logic [1:0]                       trans_req_state;
logic [1:0]                       trans_req_state_next;
logic                             trans_push_req_next;

logic                             ch0_buf1_seg_rsv_queue_pop;
logic                             ch1_buf1_seg_rsv_queue_pop;
logic                             ch2_buf1_seg_rsv_queue_pop;
logic                             ch3_buf1_seg_rsv_queue_pop;
logic                             ch0_trans_push_req;
logic                             ch1_trans_push_req;
logic                             ch2_trans_push_req;
logic                             ch3_trans_push_req;
logic                             ch0_trans_push_ack;
logic                             ch1_trans_push_ack;
logic                             ch2_trans_push_ack;
logic                             ch3_trans_push_ack;
logic [AXIM_H_WR_AWID-1:0]        ch0_trans_addr;
logic [AXIM_H_WR_AWID-1:0]        ch1_trans_addr;
logic [AXIM_H_WR_AWID-1:0]        ch2_trans_addr;
logic [AXIM_H_WR_AWID-1:0]        ch3_trans_addr;
logic [31:0]                      ch0_trans_size;
logic [31:0]                      ch1_trans_size;
logic [31:0]                      ch2_trans_size;
logic [31:0]                      ch3_trans_size;
logic [10:0]                      ch0_trans_uid;
logic [10:0]                      ch1_trans_uid;
logic [10:0]                      ch2_trans_uid;
logic [10:0]                      ch3_trans_uid;
logic [BUF1_SEG_NUM_LOG2-1:0]     ch0_trans_seg_num;
logic [BUF1_SEG_NUM_LOG2-1:0]     ch1_trans_seg_num;
logic [BUF1_SEG_NUM_LOG2-1:0]     ch2_trans_seg_num;
logic [BUF1_SEG_NUM_LOG2-1:0]     ch3_trans_seg_num;
logic [1:0]                       ch0_trans_chid;
logic [1:0]                       ch1_trans_chid;
logic [1:0]                       ch2_trans_chid;
logic [1:0]                       ch3_trans_chid;
logic                             ch0_trans_lba_last_tr;
logic                             ch1_trans_lba_last_tr;
logic                             ch2_trans_lba_last_tr;
logic                             ch3_trans_lba_last_tr;
logic [6:0]                       ch0_trans_ctrl_id;
logic [6:0]                       ch1_trans_ctrl_id;
logic [6:0]                       ch2_trans_ctrl_id;
logic [6:0]                       ch3_trans_ctrl_id;
logic                             ch0_trans_port_id;
logic                             ch1_trans_port_id;
logic                             ch2_trans_port_id;
logic                             ch3_trans_port_id;
logic [$clog2(CHN_REQID_MAX)-1:0] ch0_trans_req_id;
logic [$clog2(CHN_REQID_MAX)-1:0] ch1_trans_req_id;
logic [$clog2(CHN_REQID_MAX)-1:0] ch2_trans_req_id;
logic [$clog2(CHN_REQID_MAX)-1:0] ch3_trans_req_id;
logic [3:0]                       ch0_trans_dpkg_nlb;
logic [3:0]                       ch1_trans_dpkg_nlb;
logic [3:0]                       ch2_trans_dpkg_nlb;
logic [3:0]                       ch3_trans_dpkg_nlb;
logic                             ch0_trans_last_lba;
logic                             ch1_trans_last_lba;
logic                             ch2_trans_last_lba;
logic                             ch3_trans_last_lba;

logic                             trans_lba_last_tr_int;
logic [AXIM_H_WR_AWID-1:0]        trans_addr_int;
logic [31:0]                      trans_size_int;
logic [10:0]                      trans_uid_int;
logic [BUF1_SEG_NUM_LOG2-1:0]     trans_seg_num_int;
logic [1:0]                       trans_chid_int;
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
logic [1:0]                       trans_chid_next;
logic [6:0]                       trans_ctrl_id_next;
logic                             trans_port_id_next;
logic [$clog2(CHN_REQID_MAX)-1:0] trans_req_id_next;
logic [3:0]                       trans_dpkg_nlb_next;
logic                             trans_last_lba_next;

logic [CHN_REQID_MAX-1:0]         req_id_exec_err_avail_ch0;
logic [CHN_REQID_MAX-1:0]         req_id_exec_err_avail_ch1;
logic [CHN_REQID_MAX-1:0]         req_id_exec_err_avail_ch2;
logic [CHN_REQID_MAX-1:0]         req_id_exec_err_avail_ch3;


assign buf1_seg_rsv_queue_pop = ch0_buf1_seg_rsv_queue_pop|ch1_buf1_seg_rsv_queue_pop|
                                ch2_buf1_seg_rsv_queue_pop|ch3_buf1_seg_rsv_queue_pop;
assign trans_req_ture         = ch0_trans_push_req|ch1_trans_push_req|
                                ch2_trans_push_req|ch3_trans_push_req;
assign trans_req_arb_en = trans_req_ture &(trans_req_state==TRANS_REQ_IDLE);

assign ch0_trans_push_ack = trans_req_arb_sel[0] &trans_push_ack &ch0_trans_push_req;
assign ch1_trans_push_ack = trans_req_arb_sel[1] &trans_push_ack &ch1_trans_push_req;
assign ch2_trans_push_ack = trans_req_arb_sel[2] &trans_push_ack &ch2_trans_push_req;
assign ch3_trans_push_ack = trans_req_arb_sel[3] &trans_push_ack &ch3_trans_push_req;

assign trans_addr_int         = ({AXIM_H_WR_AWID{trans_req_arb_sel[0]}} &ch0_trans_addr)|
                                ({AXIM_H_WR_AWID{trans_req_arb_sel[1]}} &ch1_trans_addr)|
                                ({AXIM_H_WR_AWID{trans_req_arb_sel[2]}} &ch2_trans_addr)|
                                ({AXIM_H_WR_AWID{trans_req_arb_sel[3]}} &ch3_trans_addr);
assign trans_size_int         = ({32{trans_req_arb_sel[0]}} &ch0_trans_size)|
                                ({32{trans_req_arb_sel[1]}} &ch1_trans_size)|
                                ({32{trans_req_arb_sel[2]}} &ch2_trans_size)|
                                ({32{trans_req_arb_sel[3]}} &ch3_trans_size);
assign trans_uid_int          = ({11{trans_req_arb_sel[0]}} &ch0_trans_uid)|
                                ({11{trans_req_arb_sel[1]}} &ch1_trans_uid)|
                                ({11{trans_req_arb_sel[2]}} &ch2_trans_uid)|
                                ({11{trans_req_arb_sel[3]}} &ch3_trans_uid);
assign trans_seg_num_int      = ({BUF1_SEG_NUM_LOG2{trans_req_arb_sel[0]}} &ch0_trans_seg_num)|
                                ({BUF1_SEG_NUM_LOG2{trans_req_arb_sel[1]}} &ch1_trans_seg_num)|
                                ({BUF1_SEG_NUM_LOG2{trans_req_arb_sel[2]}} &ch2_trans_seg_num)|
                                ({BUF1_SEG_NUM_LOG2{trans_req_arb_sel[3]}} &ch3_trans_seg_num);
assign trans_chid_int         = ({2{trans_req_arb_sel[0]}} &ch0_trans_chid)|
                                ({2{trans_req_arb_sel[1]}} &ch1_trans_chid)|
                                ({2{trans_req_arb_sel[2]}} &ch2_trans_chid)|
                                ({2{trans_req_arb_sel[3]}} &ch3_trans_chid);
assign trans_lba_last_tr_int  = (trans_req_arb_sel[0] &ch0_trans_lba_last_tr)|
                                (trans_req_arb_sel[1] &ch1_trans_lba_last_tr)|
                                (trans_req_arb_sel[2] &ch2_trans_lba_last_tr)|
                                (trans_req_arb_sel[3] &ch3_trans_lba_last_tr);


assign trans_ctrl_id_int      = ({7{trans_req_arb_sel[0]}} &ch0_trans_ctrl_id)|
                                ({7{trans_req_arb_sel[1]}} &ch1_trans_ctrl_id)|
                                ({7{trans_req_arb_sel[2]}} &ch2_trans_ctrl_id)|
                                ({7{trans_req_arb_sel[3]}} &ch3_trans_ctrl_id);
assign trans_port_id_int      = (trans_req_arb_sel[0] &ch0_trans_port_id)|
                                (trans_req_arb_sel[1] &ch1_trans_port_id)|
                                (trans_req_arb_sel[2] &ch2_trans_port_id)|
                                (trans_req_arb_sel[3] &ch3_trans_port_id);
assign trans_req_id_int       = ({($clog2(CHN_REQID_MAX)){trans_req_arb_sel[0]}} &ch0_trans_req_id)|
                                ({($clog2(CHN_REQID_MAX)){trans_req_arb_sel[1]}} &ch1_trans_req_id)|
                                ({($clog2(CHN_REQID_MAX)){trans_req_arb_sel[2]}} &ch2_trans_req_id)|
                                ({($clog2(CHN_REQID_MAX)){trans_req_arb_sel[3]}} &ch3_trans_req_id);
assign trans_dpkg_nlb_int     = ({4{trans_req_arb_sel[0]}} &ch0_trans_dpkg_nlb)|
                                ({4{trans_req_arb_sel[1]}} &ch1_trans_dpkg_nlb)|
                                ({4{trans_req_arb_sel[2]}} &ch2_trans_dpkg_nlb)|
                                ({4{trans_req_arb_sel[3]}} &ch3_trans_dpkg_nlb);
assign trans_last_lba_int     = (trans_req_arb_sel[0] &ch0_trans_last_lba)|
                                (trans_req_arb_sel[1] &ch1_trans_last_lba)|
                                (trans_req_arb_sel[2] &ch2_trans_last_lba)|
                                (trans_req_arb_sel[3] &ch3_trans_last_lba);

assign req_id_exec_err_avail_ch0 = req_id_exec_err_avail_be[0];
assign req_id_exec_err_avail_ch1 = req_id_exec_err_avail_be[1];
assign req_id_exec_err_avail_ch2 = req_id_exec_err_avail_be[2];
assign req_id_exec_err_avail_ch3 = req_id_exec_err_avail_be[3];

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
    trans_chid        <= 2'h0;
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


nvmc_drbb_link_parse_ch #(
  .CHN_REQID_MAX           (CHN_REQID_MAX          ),
  .BUF1_SEG_NUM_LOG2       (BUF1_SEG_NUM_LOG2      ),
  .BUF1_SEG_RSV_QUEUE_DWID (BUF1_SEG_RSV_QUEUE_DWID),
  .LKFIFO_ODWID            (LKFIFO_ODWID           ),
  .AXIM_H_WR_AWID          (AXIM_H_WR_AWID         ),
  .CHID                    ({BEID[1:0], 2'd0}      )
  ) u_drbb_link_parse_ch0 (
  .buf1_seg_rsv_queue_empty (buf1_seg_rsv_queue_empty  ),
  .buf1_seg_rsv_queue_pop   (ch0_buf1_seg_rsv_queue_pop),
  .buf1_seg_rsv_queue_dout  (buf1_seg_rsv_queue_dout   ),
  .link_fifo_pop            (ch0_link_fifo_pop         ),
  .link_fifo_empty          (ch0_link_fifo_empty       ),
  .link_fifo_dout           (ch0_link_fifo_dout        ),
  .trans_addr               (ch0_trans_addr            ),
  .trans_size               (ch0_trans_size            ),
  .trans_uid                (ch0_trans_uid             ),
  .trans_seg_num            (ch0_trans_seg_num         ),
  .trans_chid               (ch0_trans_chid            ),
  .trans_lba_last_tr        (ch0_trans_lba_last_tr     ),
  .trans_ctrl_id            (ch0_trans_ctrl_id         ),
  .trans_port_id            (ch0_trans_port_id         ),
  .trans_req_id             (ch0_trans_req_id          ),
  .trans_dpkg_nlb           (ch0_trans_dpkg_nlb        ),
  .trans_last_lba           (ch0_trans_last_lba        ),
  .trans_push_req           (ch0_trans_push_req        ),
  .trans_push_ack           (ch0_trans_push_ack        ),
  .req_id_exec_err_avail_ch (req_id_exec_err_avail_ch0 ),
  .clk                      (clk                       ),
  .rst_n                    (rst_n                     )
);

nvmc_drbb_link_parse_ch #(
  .CHN_REQID_MAX           (CHN_REQID_MAX          ),
  .BUF1_SEG_NUM_LOG2       (BUF1_SEG_NUM_LOG2      ),
  .BUF1_SEG_RSV_QUEUE_DWID (BUF1_SEG_RSV_QUEUE_DWID),
  .LKFIFO_ODWID            (LKFIFO_ODWID           ),
  .AXIM_H_WR_AWID          (AXIM_H_WR_AWID         ),
  .CHID                    ({BEID[1:0], 2'd1}      )
  ) u_drbb_link_parse_ch1 (
  .buf1_seg_rsv_queue_empty (buf1_seg_rsv_queue_empty  ),
  .buf1_seg_rsv_queue_pop   (ch1_buf1_seg_rsv_queue_pop),
  .buf1_seg_rsv_queue_dout  (buf1_seg_rsv_queue_dout   ),
  .link_fifo_pop            (ch1_link_fifo_pop         ),
  .link_fifo_empty          (ch1_link_fifo_empty       ),
  .link_fifo_dout           (ch1_link_fifo_dout        ),
  .trans_addr               (ch1_trans_addr            ),
  .trans_size               (ch1_trans_size            ),
  .trans_uid                (ch1_trans_uid             ),
  .trans_seg_num            (ch1_trans_seg_num         ),
  .trans_chid               (ch1_trans_chid            ),
  .trans_lba_last_tr        (ch1_trans_lba_last_tr     ),
  .trans_ctrl_id            (ch1_trans_ctrl_id         ),
  .trans_port_id            (ch1_trans_port_id         ),
  .trans_req_id             (ch1_trans_req_id          ),
  .trans_dpkg_nlb           (ch1_trans_dpkg_nlb        ),
  .trans_last_lba           (ch1_trans_last_lba        ),
  .trans_push_req           (ch1_trans_push_req        ),
  .trans_push_ack           (ch1_trans_push_ack        ),
  .req_id_exec_err_avail_ch (req_id_exec_err_avail_ch1 ),
  .clk                      (clk                       ),
  .rst_n                    (rst_n                     )
);

nvmc_drbb_link_parse_ch #(
  .CHN_REQID_MAX           (CHN_REQID_MAX          ),
  .BUF1_SEG_NUM_LOG2       (BUF1_SEG_NUM_LOG2      ),
  .BUF1_SEG_RSV_QUEUE_DWID (BUF1_SEG_RSV_QUEUE_DWID),
  .LKFIFO_ODWID            (LKFIFO_ODWID           ),
  .AXIM_H_WR_AWID          (AXIM_H_WR_AWID         ),
  .CHID                    ({BEID[1:0], 2'd2}      )
  ) u_drbb_link_parse_ch2 (
  .buf1_seg_rsv_queue_empty (buf1_seg_rsv_queue_empty  ),
  .buf1_seg_rsv_queue_pop   (ch2_buf1_seg_rsv_queue_pop),
  .buf1_seg_rsv_queue_dout  (buf1_seg_rsv_queue_dout   ),
  .link_fifo_pop            (ch2_link_fifo_pop         ),
  .link_fifo_empty          (ch2_link_fifo_empty       ),
  .link_fifo_dout           (ch2_link_fifo_dout        ),
  .trans_addr               (ch2_trans_addr            ),
  .trans_size               (ch2_trans_size            ),
  .trans_uid                (ch2_trans_uid             ),
  .trans_seg_num            (ch2_trans_seg_num         ),
  .trans_chid               (ch2_trans_chid            ),
  .trans_lba_last_tr        (ch2_trans_lba_last_tr     ),
  .trans_ctrl_id            (ch2_trans_ctrl_id         ),
  .trans_port_id            (ch2_trans_port_id         ),
  .trans_req_id             (ch2_trans_req_id          ),
  .trans_dpkg_nlb           (ch2_trans_dpkg_nlb        ),
  .trans_last_lba           (ch2_trans_last_lba        ),
  .trans_push_req           (ch2_trans_push_req        ),
  .trans_push_ack           (ch2_trans_push_ack        ),
  .req_id_exec_err_avail_ch (req_id_exec_err_avail_ch2 ),
  .clk                      (clk                       ),
  .rst_n                    (rst_n                     )
);

nvmc_drbb_link_parse_ch #(
  .CHN_REQID_MAX           (CHN_REQID_MAX          ),
  .BUF1_SEG_NUM_LOG2       (BUF1_SEG_NUM_LOG2      ),
  .BUF1_SEG_RSV_QUEUE_DWID (BUF1_SEG_RSV_QUEUE_DWID),
  .LKFIFO_ODWID            (LKFIFO_ODWID           ),
  .AXIM_H_WR_AWID          (AXIM_H_WR_AWID         ),
  .CHID                    ({BEID[1:0], 2'd3}      )
  ) u_drbb_link_parse_ch3 (
  .buf1_seg_rsv_queue_empty (buf1_seg_rsv_queue_empty  ),
  .buf1_seg_rsv_queue_pop   (ch3_buf1_seg_rsv_queue_pop),
  .buf1_seg_rsv_queue_dout  (buf1_seg_rsv_queue_dout   ),
  .link_fifo_pop            (ch3_link_fifo_pop         ),
  .link_fifo_empty          (ch3_link_fifo_empty       ),
  .link_fifo_dout           (ch3_link_fifo_dout        ),
  .trans_addr               (ch3_trans_addr            ),
  .trans_size               (ch3_trans_size            ),
  .trans_uid                (ch3_trans_uid             ),
  .trans_seg_num            (ch3_trans_seg_num         ),
  .trans_chid               (ch3_trans_chid            ),
  .trans_lba_last_tr        (ch3_trans_lba_last_tr     ),
  .trans_ctrl_id            (ch3_trans_ctrl_id         ),
  .trans_port_id            (ch3_trans_port_id         ),
  .trans_req_id             (ch3_trans_req_id          ),
  .trans_dpkg_nlb           (ch3_trans_dpkg_nlb        ),
  .trans_last_lba           (ch3_trans_last_lba        ),
  .trans_push_req           (ch3_trans_push_req        ),
  .trans_push_ack           (ch3_trans_push_ack        ),
  .req_id_exec_err_avail_ch (req_id_exec_err_avail_ch3 ),
  .clk                      (clk                       ),
  .rst_n                    (rst_n                     )
);

nvmc_drbb_arb4 u_trans_arb (
  .clk     (clk               ),
  .rst_n   (rst_n             ),
  .req_sel (trans_req_arb_sel ),
  .a_req   (ch0_trans_push_req),
  .b_req   (ch1_trans_push_req),
  .c_req   (ch2_trans_push_req),
  .d_req   (ch3_trans_push_req),
  .arb_en  (trans_req_arb_en  )
);

endmodule
