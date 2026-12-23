`include "nvmc_sq_def.svh"

module nvmc_sq_cmd_deal (
clk,
rst_n,

fwrq_cmd,
fwrq_cmd_val,
fwrq_cmd_ack,

hwrq_cmd,
hwrq_cmd_val,
hwrq_cmd_ack,

hwr_rc_val,
hwr_rc_ack,
hwr_rc_cmd,

sq_deal_wr_req,
sq_deal_wr_ack,
sq_deal_wr_addr,
sq_deal_wr_size,
sq_deal_wr_int_id,
sq_deal_wr_data,
sq_deal_bresp_wr_ret_id,
sq_deal_bresp_wrvalid,
sq_deal_bresp_wrbresp,

cpu_core_en,
auto_cmd_fetch_en,

io_cmd_buf_base_addr0,
io_cmd_buf_base_addr1,
io_cmd_buf_base_addr2,
io_cmd_buf_base_addr3,
io_cmd_buf_base_addr4,
io_cmd_buf_base_addr5,
io_cmd_buf_base_addr6,
io_cmd_buf_base_addr7,
wc_cmd_buf_base_addr0,
wc_cmd_buf_base_addr1,
wc_cmd_buf_base_addr2,
wc_cmd_buf_base_addr3,
wc_cmd_buf_base_addr4,
wc_cmd_buf_base_addr5,
wc_cmd_buf_base_addr6,
wc_cmd_buf_base_addr7,
cmd_admin_buf_base_addr,
hwrq_cmd_buf_base_addr0,
hwrq_cmd_buf_base_addr1,
hwrq_cmd_buf_base_addr2,
hwrq_cmd_buf_base_addr3,
hwrq_cmd_buf_base_addr4,
hwrq_cmd_buf_base_addr5,
hwrq_cmd_buf_base_addr6,
hwrq_cmd_buf_base_addr7,
rc_cmd_buf_base_addr0,
rc_cmd_buf_base_addr1,
rc_cmd_buf_base_addr2,
rc_cmd_buf_base_addr3,
rc_cmd_buf_base_addr4,
rc_cmd_buf_base_addr5,
rc_cmd_buf_base_addr6,
rc_cmd_buf_base_addr7,


cmd_io0_head,
cmd_io1_head,
cmd_io2_head,
cmd_io3_head,
cmd_io4_head,
cmd_io5_head,
cmd_io6_head,
cmd_io7_head,
cmd_wc0_head,
cmd_wc1_head,
cmd_wc2_head,
cmd_wc3_head,
cmd_wc4_head,
cmd_wc5_head,
cmd_wc6_head,
cmd_wc7_head,
cmd_admin_head,
cmd_hwrq0_head,
cmd_hwrq1_head,
cmd_hwrq2_head,
cmd_hwrq3_head,
cmd_hwrq4_head,
cmd_hwrq5_head,
cmd_hwrq6_head,
cmd_hwrq7_head,
cmd_rc0_head,
cmd_rc1_head,
cmd_rc2_head,
cmd_rc3_head,
cmd_rc4_head,
cmd_rc5_head,
cmd_rc6_head,
cmd_rc7_head,

cmd_io0_tail,
cmd_io1_tail,
cmd_io2_tail,
cmd_io3_tail,
cmd_io4_tail,
cmd_io5_tail,
cmd_io6_tail,
cmd_io7_tail,
cmd_wc0_tail,
cmd_wc1_tail,
cmd_wc2_tail,
cmd_wc3_tail,
cmd_wc4_tail,
cmd_wc5_tail,
cmd_wc6_tail,
cmd_wc7_tail,
cmd_admin_tail,
cmd_hwrq0_tail,
cmd_hwrq1_tail,
cmd_hwrq2_tail,
cmd_hwrq3_tail,
cmd_hwrq4_tail,
cmd_hwrq5_tail,
cmd_hwrq6_tail,
cmd_hwrq7_tail,
cmd_rc0_tail,
cmd_rc1_tail,
cmd_rc2_tail,
cmd_rc3_tail,
cmd_rc4_tail,
cmd_rc5_tail,
cmd_rc6_tail,
cmd_rc7_tail,

cmd_admin_full,
cmd_admin_empty,

hwrq_cmd_buf0_full,
hwrq_cmd_buf1_full,
hwrq_cmd_buf2_full,
hwrq_cmd_buf3_full,
hwrq_cmd_buf4_full,
hwrq_cmd_buf5_full,
hwrq_cmd_buf6_full,
hwrq_cmd_buf7_full,
hwrq_cmd_buf0_empty,
hwrq_cmd_buf1_empty,
hwrq_cmd_buf2_empty,
hwrq_cmd_buf3_empty,
hwrq_cmd_buf4_empty,
hwrq_cmd_buf5_empty,
hwrq_cmd_buf6_empty,
hwrq_cmd_buf7_empty,
rc_cmd_buf0_full,
rc_cmd_buf1_full,
rc_cmd_buf2_full,
rc_cmd_buf3_full,
rc_cmd_buf4_full,
rc_cmd_buf5_full,
rc_cmd_buf6_full,
rc_cmd_buf7_full,
rc_cmd_buf0_empty,
rc_cmd_buf1_empty,
rc_cmd_buf2_empty,
rc_cmd_buf3_empty,
rc_cmd_buf4_empty,
rc_cmd_buf5_empty,
rc_cmd_buf6_empty,
rc_cmd_buf7_empty,

io_cmd_buf0_full,
io_cmd_buf1_full,
io_cmd_buf2_full,
io_cmd_buf3_full,
io_cmd_buf4_full,
io_cmd_buf5_full,
io_cmd_buf6_full,
io_cmd_buf7_full,

wc_cmd_buf0_full,
wc_cmd_buf1_full,
wc_cmd_buf2_full,
wc_cmd_buf3_full,
wc_cmd_buf4_full,
wc_cmd_buf5_full,
wc_cmd_buf6_full,
wc_cmd_buf7_full,

io_cmd_buf0_empty,
io_cmd_buf1_empty,
io_cmd_buf2_empty,
io_cmd_buf3_empty,
io_cmd_buf4_empty,
io_cmd_buf5_empty,
io_cmd_buf6_empty,
io_cmd_buf7_empty,

wc_cmd_buf0_empty,
wc_cmd_buf1_empty,
wc_cmd_buf2_empty,
wc_cmd_buf3_empty,
wc_cmd_buf4_empty,
wc_cmd_buf5_empty,
wc_cmd_buf6_empty,
wc_cmd_buf7_empty,

cmdio_buf_cmd_num,
cmdwc_buf_cmd_num,
cmdadm_buf_cmd_num,
cmdhwrq_buf_cmd_num,
cmdrc_buf_cmd_num,

cmd_resp_intr,
errcmd_proc_ready
);

input           clk;
input           rst_n;

input  [640:0]  fwrq_cmd;
input           fwrq_cmd_val;
output          fwrq_cmd_ack;

input  [255:0]  hwrq_cmd;
input           hwrq_cmd_val;
output          hwrq_cmd_ack;

input           hwr_rc_val;
output          hwr_rc_ack;
input  [640:0]  hwr_rc_cmd;

output          sq_deal_wr_req;
input           sq_deal_wr_ack;
output [63:0]   sq_deal_wr_addr;
output [10-1:0] sq_deal_wr_size;
output [20-1:0] sq_deal_wr_int_id;
output [255:0]  sq_deal_wr_data;
input  [20-1:0] sq_deal_bresp_wr_ret_id;
input           sq_deal_bresp_wrvalid;
input  [1:0]    sq_deal_bresp_wrbresp;

input  [7:0]    cpu_core_en;
input           auto_cmd_fetch_en;

input  [63:0]   io_cmd_buf_base_addr0;
input  [63:0]   io_cmd_buf_base_addr1;
input  [63:0]   io_cmd_buf_base_addr2;
input  [63:0]   io_cmd_buf_base_addr3;
input  [63:0]   io_cmd_buf_base_addr4;
input  [63:0]   io_cmd_buf_base_addr5;
input  [63:0]   io_cmd_buf_base_addr6;
input  [63:0]   io_cmd_buf_base_addr7;
input  [63:0]   wc_cmd_buf_base_addr0;
input  [63:0]   wc_cmd_buf_base_addr1;
input  [63:0]   wc_cmd_buf_base_addr2;
input  [63:0]   wc_cmd_buf_base_addr3;
input  [63:0]   wc_cmd_buf_base_addr4;
input  [63:0]   wc_cmd_buf_base_addr5;
input  [63:0]   wc_cmd_buf_base_addr6;
input  [63:0]   wc_cmd_buf_base_addr7;
input  [63:0]   cmd_admin_buf_base_addr;
input  [63:0]   hwrq_cmd_buf_base_addr0;
input  [63:0]   hwrq_cmd_buf_base_addr1;
input  [63:0]   hwrq_cmd_buf_base_addr2;
input  [63:0]   hwrq_cmd_buf_base_addr3;
input  [63:0]   hwrq_cmd_buf_base_addr4;
input  [63:0]   hwrq_cmd_buf_base_addr5;
input  [63:0]   hwrq_cmd_buf_base_addr6;
input  [63:0]   hwrq_cmd_buf_base_addr7;
input  [63:0]   rc_cmd_buf_base_addr0;
input  [63:0]   rc_cmd_buf_base_addr1;
input  [63:0]   rc_cmd_buf_base_addr2;
input  [63:0]   rc_cmd_buf_base_addr3;
input  [63:0]   rc_cmd_buf_base_addr4;
input  [63:0]   rc_cmd_buf_base_addr5;
input  [63:0]   rc_cmd_buf_base_addr6;
input  [63:0]   rc_cmd_buf_base_addr7;

input  [15:0]   cmd_io0_head;
input  [15:0]   cmd_io1_head;
input  [15:0]   cmd_io2_head;
input  [15:0]   cmd_io3_head;
input  [15:0]   cmd_io4_head;
input  [15:0]   cmd_io5_head;
input  [15:0]   cmd_io6_head;
input  [15:0]   cmd_io7_head;
input  [15:0]   cmd_wc0_head;
input  [15:0]   cmd_wc1_head;
input  [15:0]   cmd_wc2_head;
input  [15:0]   cmd_wc3_head;
input  [15:0]   cmd_wc4_head;
input  [15:0]   cmd_wc5_head;
input  [15:0]   cmd_wc6_head;
input  [15:0]   cmd_wc7_head;
input  [15:0]   cmd_admin_head;
input  [15:0]   cmd_hwrq0_head;
input  [15:0]   cmd_hwrq1_head;
input  [15:0]   cmd_hwrq2_head;
input  [15:0]   cmd_hwrq3_head;
input  [15:0]   cmd_hwrq4_head;
input  [15:0]   cmd_hwrq5_head;
input  [15:0]   cmd_hwrq6_head;
input  [15:0]   cmd_hwrq7_head;
input  [15:0]   cmd_rc0_head;
input  [15:0]   cmd_rc1_head;
input  [15:0]   cmd_rc2_head;
input  [15:0]   cmd_rc3_head;
input  [15:0]   cmd_rc4_head;
input  [15:0]   cmd_rc5_head;
input  [15:0]   cmd_rc6_head;
input  [15:0]   cmd_rc7_head;
output [15:0]   cmd_io0_tail;
output [15:0]   cmd_io1_tail;
output [15:0]   cmd_io2_tail;
output [15:0]   cmd_io3_tail;
output [15:0]   cmd_io4_tail;
output [15:0]   cmd_io5_tail;
output [15:0]   cmd_io6_tail;
output [15:0]   cmd_io7_tail;
output [15:0]   cmd_wc0_tail;
output [15:0]   cmd_wc1_tail;
output [15:0]   cmd_wc2_tail;
output [15:0]   cmd_wc3_tail;
output [15:0]   cmd_wc4_tail;
output [15:0]   cmd_wc5_tail;
output [15:0]   cmd_wc6_tail;
output [15:0]   cmd_wc7_tail;
output [15:0]   cmd_admin_tail;
output [15:0]   cmd_hwrq0_tail;
output [15:0]   cmd_hwrq1_tail;
output [15:0]   cmd_hwrq2_tail;
output [15:0]   cmd_hwrq3_tail;
output [15:0]   cmd_hwrq4_tail;
output [15:0]   cmd_hwrq5_tail;
output [15:0]   cmd_hwrq6_tail;
output [15:0]   cmd_hwrq7_tail;
output [15:0]   cmd_rc0_tail;
output [15:0]   cmd_rc1_tail;
output [15:0]   cmd_rc2_tail;
output [15:0]   cmd_rc3_tail;
output [15:0]   cmd_rc4_tail;
output [15:0]   cmd_rc5_tail;
output [15:0]   cmd_rc6_tail;
output [15:0]   cmd_rc7_tail;

output          cmd_admin_full;
output          cmd_admin_empty;

output          hwrq_cmd_buf0_full;
output          hwrq_cmd_buf1_full;
output          hwrq_cmd_buf2_full;
output          hwrq_cmd_buf3_full;
output          hwrq_cmd_buf4_full;
output          hwrq_cmd_buf5_full;
output          hwrq_cmd_buf6_full;
output          hwrq_cmd_buf7_full;
output          hwrq_cmd_buf0_empty;
output          hwrq_cmd_buf1_empty;
output          hwrq_cmd_buf2_empty;
output          hwrq_cmd_buf3_empty;
output          hwrq_cmd_buf4_empty;
output          hwrq_cmd_buf5_empty;
output          hwrq_cmd_buf6_empty;
output          hwrq_cmd_buf7_empty;
output          rc_cmd_buf0_full;
output          rc_cmd_buf1_full;
output          rc_cmd_buf2_full;
output          rc_cmd_buf3_full;
output          rc_cmd_buf4_full;
output          rc_cmd_buf5_full;
output          rc_cmd_buf6_full;
output          rc_cmd_buf7_full;
output          rc_cmd_buf0_empty;
output          rc_cmd_buf1_empty;
output          rc_cmd_buf2_empty;
output          rc_cmd_buf3_empty;
output          rc_cmd_buf4_empty;
output          rc_cmd_buf5_empty;
output          rc_cmd_buf6_empty;
output          rc_cmd_buf7_empty;

output          io_cmd_buf0_full;
output          io_cmd_buf1_full;
output          io_cmd_buf2_full;
output          io_cmd_buf3_full;
output          io_cmd_buf4_full;
output          io_cmd_buf5_full;
output          io_cmd_buf6_full;
output          io_cmd_buf7_full;

output          wc_cmd_buf0_full;
output          wc_cmd_buf1_full;
output          wc_cmd_buf2_full;
output          wc_cmd_buf3_full;
output          wc_cmd_buf4_full;
output          wc_cmd_buf5_full;
output          wc_cmd_buf6_full;
output          wc_cmd_buf7_full;

output          io_cmd_buf0_empty;
output          io_cmd_buf1_empty;
output          io_cmd_buf2_empty;
output          io_cmd_buf3_empty;
output          io_cmd_buf4_empty;
output          io_cmd_buf5_empty;
output          io_cmd_buf6_empty;
output          io_cmd_buf7_empty;

output          wc_cmd_buf0_empty;
output          wc_cmd_buf1_empty;
output          wc_cmd_buf2_empty;
output          wc_cmd_buf3_empty;
output          wc_cmd_buf4_empty;
output          wc_cmd_buf5_empty;
output          wc_cmd_buf6_empty;
output          wc_cmd_buf7_empty;

input  [15:0]   cmdio_buf_cmd_num;
input  [15:0]   cmdwc_buf_cmd_num;
input  [15:0]   cmdadm_buf_cmd_num;
input  [15:0]   cmdhwrq_buf_cmd_num;
input  [15:0]   cmdrc_buf_cmd_num;

output          cmd_resp_intr;
input           errcmd_proc_ready;

wire         fwrq_cmd_ack;

wire         cmd_deal_fwrq_buf_push;
reg          cmd_deal_fwrq_buf_pop;
reg          next_cmd_deal_fwrq_buf_pop;
wire             cmd_deal_fwrq_buf_flush = 1'b0;
wire         cmd_deal_fwrq_buf_empty;
wire         cmd_deal_fwrq_buf_full;
wire [640:0] cmd_deal_fwrq_buf_data_in;
wire [640:0] cmd_deal_fwrq_buf_data_out;

wire         cmd_deal_hwrq_buf_push;
reg          cmd_deal_hwrq_buf_pop;
reg          next_cmd_deal_hwrq_buf_pop;
wire             cmd_deal_hwrq_buf_flush = 1'b0;
wire         cmd_deal_hwrq_buf_empty;
wire         cmd_deal_hwrq_buf_full;
wire [255:0] cmd_deal_hwrq_buf_data_in;
wire [255:0] cmd_deal_hwrq_buf_data_out;

wire         cmd_deal_rc_buf_push;
reg          cmd_deal_rc_buf_pop;
reg          next_cmd_deal_rc_buf_pop;
wire             cmd_deal_rc_buf_flush = 1'b0;
wire         cmd_deal_rc_buf_empty;
wire         cmd_deal_rc_buf_full;
wire [640:0] cmd_deal_rc_buf_data_in;
wire [640:0] cmd_deal_rc_buf_data_out;

reg  [640:0] next_cmd;
reg  [640:0] current_cmd;

wire         io_buf_full_req_all;
wire [7:0]   io_buf_full_req;
wire         wc_buf_full_req_all;
wire [7:0]   wc_buf_full_req;
wire         hwrq_buf_full_req_all;
wire [7:0]   hwrq_buf_full_req;
wire         admin_full_req;
wire         rc_buf_full_req_all;
wire [7:0]   rc_buf_full_req;

reg  [7:0]   io_buf_arb_req;
wire [7:0]   next_io_buf_arb_req;
wire         io_buf_arb_gnt;
wire [6:0]   io_buf_arb_sel;
reg          update_io_buf_arb_req;

reg  [7:0]   wc_buf_arb_req;
wire [7:0]   next_wc_buf_arb_req;
wire         wc_buf_arb_gnt;
wire [6:0]   wc_buf_arb_sel;
reg          update_wc_buf_arb_req;

reg  [7:0]   hwrq_buf_arb_req;
wire [7:0]   next_hwrq_buf_arb_req;
wire         hwrq_buf_arb_gnt;
wire [6:0]   hwrq_buf_arb_sel;
reg          update_hwrq_buf_arb_req;

reg  [7:0]   rc_buf_arb_req;
wire [7:0]   next_rc_buf_arb_req;
wire         rc_buf_arb_gnt;
wire [6:0]   rc_buf_arb_sel;
reg          update_rc_buf_arb_req;

wire [63:0]  sel_cmd_io_buf_base_addr;
wire [15:0]  sel_cmd_io_tail_req;
wire [63:0]  sel_cmd_wc_buf_base_addr;
wire [15:0]  sel_cmd_wc_tail_req;
wire [63:0]  sel_cmd_hwrq_buf_base_addr;
wire [15:0]  sel_cmd_hwrq_tail_req;
wire [63:0]  sel_cmd_rc_buf_base_addr;
wire [15:0]  sel_cmd_rc_tail_req;

reg  [2:0]   next_deal_state;
reg  [2:0]   current_deal_state;
wire         cur_cmd_type;

reg          next_sq_deal_wr_req;
reg          sq_deal_wr_req;
reg  [64:0]  next_sq_deal_wr_addr;
wire [22:0]  hwrq_buf_ofs;
wire [22:0]  rc_buf_ofs;
wire [22:0]  adm_buf_ofs;
wire [22:0]  io_buf_ofs;
wire [22:0]  wc_buf_ofs;
reg  [63:0]  sq_deal_wr_addr;
reg  [9:0]   next_sq_deal_wr_size;
reg  [9:0]   sq_deal_wr_size;
reg  [19:0]  next_sq_deal_wr_int_id;
reg  [19:0]  sq_deal_wr_int_id;
reg  [255:0] sq_deal_wr_data;
reg  [255:0] next_sq_deal_wr_data;

wire [16:0]  next_cmd_admin_tail_req;
reg  [15:0]  cmd_admin_tail_req;
wire [16:0]  next_cmd_hwrq_tail_req;
wire [16:0]  next_cmd_rc_tail_req;
reg  [15:0]  cmd_rc_tail_req;


reg          incr_hwrq_tail_req;
reg          incr_rc_tail_req;
reg          incr_admin_tail_req;
reg          incr_io_tail_req;
reg          incr_wc_tail_req;
wire [3:0]   cur_io_buf_id;
wire [3:0]   cur_wc_buf_id;
wire [3:0]   cur_hwrq_buf_id;
wire [3:0]   cur_rc_buf_id;


reg  [15:0]  cmd_admin_tail;
wire [16:0]  next_cmd_admin_tail;

reg  [127:0]  cmd_io_tail_v;
wire [135:0]  next_cmd_io_tail_v;
wire [7:0]    io_full_v;
wire [7:0]    io_empty_v;

reg  [127:0]  cmd_wc_tail_v;
wire [135:0]  next_cmd_wc_tail_v;
wire [7:0]    wc_full_v;
wire [7:0]    wc_empty_v;

reg  [127:0]  cmd_hwrq_tail_v;
wire [135:0]  next_cmd_hwrq_tail_v;
wire [7:0]    hwrq_full_v;
wire [7:0]    hwrq_empty_v;

reg  [127:0]  cmd_rc_tail_v;
wire [135:0]  next_cmd_rc_tail_v;
wire [7:0]    rc_full_v;
wire [7:0]    rc_empty_v;









reg          next_cmd_is_hwrq;
reg          cur_cmd_is_hwrq;
reg          next_cmd_is_rc;
reg          cur_cmd_is_rc;
reg          next_cmd_is_wc;
reg          cur_cmd_is_wc;


assign cmd_resp_intr = 1'b0;

wire [16:0]  IO_BUF_CMD_NUM;
wire [16:0]  WC_BUF_CMD_NUM;
wire [16:0]  ADM_BUF_CMD_NUM;
wire [16:0]  HWRQ_BUF_CMD_NUM;
wire [16:0]  RC_BUF_CMD_NUM;

assign IO_BUF_CMD_NUM   = {1'b0, cmdio_buf_cmd_num};
assign WC_BUF_CMD_NUM   = {1'b0, cmdwc_buf_cmd_num};
assign ADM_BUF_CMD_NUM  = {1'b0, cmdadm_buf_cmd_num};
assign HWRQ_BUF_CMD_NUM = {1'b0, cmdhwrq_buf_cmd_num};
assign RC_BUF_CMD_NUM   = {1'b0, cmdrc_buf_cmd_num};


assign fwrq_cmd_ack              = !cmd_deal_fwrq_buf_full;
assign cmd_deal_fwrq_buf_push    = fwrq_cmd_val & fwrq_cmd_ack;
assign cmd_deal_fwrq_buf_data_in = fwrq_cmd;

nvmc_flop_based_queue_flush #(641, 4, 2) cmd_deal_fwrq_buf (
    .clk      (clk                       ),
    .rst_n    (rst_n                     ),
    .push     (cmd_deal_fwrq_buf_push    ),
    .pop      (cmd_deal_fwrq_buf_pop     ),
    .empty    (cmd_deal_fwrq_buf_empty   ),
    .flush    (cmd_deal_fwrq_buf_flush   ),
    .full     (cmd_deal_fwrq_buf_full    ),
    .data_in  (cmd_deal_fwrq_buf_data_in ),
    .data_out (cmd_deal_fwrq_buf_data_out)
);


assign hwrq_cmd_ack              = !cmd_deal_hwrq_buf_full;
assign cmd_deal_hwrq_buf_push    = hwrq_cmd_val & hwrq_cmd_ack;
assign cmd_deal_hwrq_buf_data_in = hwrq_cmd;

nvmc_flop_based_queue_flush #(256, 4, 2) cmd_deal_hwrq_buf (
    .clk      (clk                       ),
    .rst_n    (rst_n                     ),
    .push     (cmd_deal_hwrq_buf_push    ),
    .pop      (cmd_deal_hwrq_buf_pop     ),
    .empty    (cmd_deal_hwrq_buf_empty   ),
    .flush    (cmd_deal_hwrq_buf_flush   ),
    .full     (cmd_deal_hwrq_buf_full    ),
    .data_in  (cmd_deal_hwrq_buf_data_in ),
    .data_out (cmd_deal_hwrq_buf_data_out)
);


assign hwr_rc_ack              = !cmd_deal_rc_buf_full;
assign cmd_deal_rc_buf_push    = hwr_rc_val & hwr_rc_ack;
assign cmd_deal_rc_buf_data_in = hwr_rc_cmd;

nvmc_flop_based_queue_flush #(641, 4, 2) cmd_deal_rc_buf (
    .clk      (clk                     ),
    .rst_n    (rst_n                   ),
    .push     (cmd_deal_rc_buf_push    ),
    .pop      (cmd_deal_rc_buf_pop     ),
    .empty    (cmd_deal_rc_buf_empty   ),
    .flush    (cmd_deal_rc_buf_flush   ),
    .full     (cmd_deal_rc_buf_full    ),
    .data_in  (cmd_deal_rc_buf_data_in ),
    .data_out (cmd_deal_rc_buf_data_out)
);



assign io_buf_full_req_all = &io_buf_full_req;




assign wc_buf_full_req_all = &wc_buf_full_req;




assign admin_full_req = ({1'b0, cmd_admin_tail_req} + 1'b1 == ADM_BUF_CMD_NUM) ? (cmd_admin_head == 16'h0) : ({1'b0, cmd_admin_tail_req} + 1'b1 == {1'b0, cmd_admin_head});


assign hwrq_buf_full_req_all = &hwrq_buf_full_req;




assign rc_buf_full_req_all = &rc_buf_full_req;








genvar i;
generate
  for(i = 0; i < 8; i = i+1) begin : for_io_buf_arb_req
    assign next_io_buf_arb_req[i] = !(io_buf_arb_req[i] & io_buf_arb_gnt) & (!io_buf_full_req[i] & update_io_buf_arb_req);

    always @(posedge clk or negedge rst_n) begin
      if(!rst_n)
        io_buf_arb_req[i] <= 1'b0;
      else if((io_buf_arb_req[i] & io_buf_arb_gnt) | (!io_buf_full_req[i] & update_io_buf_arb_req))
        io_buf_arb_req[i] <= next_io_buf_arb_req[i];
      else
        io_buf_arb_req[i] <= io_buf_arb_req[i];
    end

  end
endgenerate

nvmc_sq_cmd_arb8 io_buf_rr_arb (
    .clk (clk        ),
    .rst_n (rst_n    ),
    .req (io_buf_arb_req),
    .gnt (io_buf_arb_gnt),
    .sel (io_buf_arb_sel)
);


genvar j;
generate
  for(j = 0; j < 8; j = j+1) begin : for_wc_buf_arb_req
    assign next_wc_buf_arb_req[j] = !(wc_buf_arb_req[j] & wc_buf_arb_gnt) & (!wc_buf_full_req[j] & update_wc_buf_arb_req);

    always @(posedge clk or negedge rst_n) begin
      if(!rst_n)
        wc_buf_arb_req[j] <= 1'b0;
      else if((wc_buf_arb_req[j] & wc_buf_arb_gnt) | (!wc_buf_full_req[j] & update_wc_buf_arb_req))
        wc_buf_arb_req[j] <= next_wc_buf_arb_req[j];
      else
        wc_buf_arb_req[j] <= wc_buf_arb_req[j];
    end

  end
endgenerate


nvmc_sq_cmd_arb8 wc_buf_rr_arb (
    .clk (clk        ),
    .rst_n (rst_n    ),
    .req (wc_buf_arb_req),
    .gnt (wc_buf_arb_gnt),
    .sel (wc_buf_arb_sel)
);


genvar k;
generate
  for(k = 0; k < 8; k = k+1) begin : for_hwrq_buf_arb_req
    assign next_hwrq_buf_arb_req[k] = !(hwrq_buf_arb_req[k] & hwrq_buf_arb_gnt) & (!hwrq_buf_full_req[k] & update_hwrq_buf_arb_req);

    always @(posedge clk or negedge rst_n) begin
      if(!rst_n)
        hwrq_buf_arb_req[k] <= 1'b0;
      else if((hwrq_buf_arb_req[k] & hwrq_buf_arb_gnt) | (!hwrq_buf_full_req[k] & update_hwrq_buf_arb_req))
        hwrq_buf_arb_req[k] <= next_hwrq_buf_arb_req[k];
      else
        hwrq_buf_arb_req[k] <= hwrq_buf_arb_req[k];
    end

  end
endgenerate


nvmc_sq_cmd_arb8 hwrq_buf_rr_arb (
    .clk (clk        ),
    .rst_n (rst_n    ),
    .req (hwrq_buf_arb_req),
    .gnt (hwrq_buf_arb_gnt),
    .sel (hwrq_buf_arb_sel)
);


genvar l;
generate
  for(l = 0; l < 8; l = l+1) begin : for_rc_buf_arb_req
    assign next_rc_buf_arb_req[l] = !(rc_buf_arb_req[l] & rc_buf_arb_gnt) & (!rc_buf_full_req[l] & update_rc_buf_arb_req);

    always @(posedge clk or negedge rst_n) begin
      if(!rst_n)
        rc_buf_arb_req[l] <= 1'b0;
      else if((rc_buf_arb_req[l] & rc_buf_arb_gnt) | (!rc_buf_full_req[l] & update_rc_buf_arb_req))
        rc_buf_arb_req[l] <= next_rc_buf_arb_req[l];
      else
        rc_buf_arb_req[l] <= rc_buf_arb_req[l];
    end


  end
endgenerate


nvmc_sq_cmd_arb8 rc_buf_rr_arb (
    .clk (clk        ),
    .rst_n (rst_n    ),
    .req (rc_buf_arb_req),
    .gnt (rc_buf_arb_gnt),
    .sel (rc_buf_arb_sel)
);


wire [511:0] io_base_pack = {io_cmd_buf_base_addr7, io_cmd_buf_base_addr6, io_cmd_buf_base_addr5, io_cmd_buf_base_addr4,
                             io_cmd_buf_base_addr3, io_cmd_buf_base_addr2, io_cmd_buf_base_addr1, io_cmd_buf_base_addr0};
assign sel_cmd_io_buf_base_addr = io_base_pack[{io_buf_arb_sel[2:0], 6'h0} +: 64];

reg  [127:0]  cmd_io_tail_req_v;
wire [135:0]  next_io_tail_req_v;
wire [127:0]  io_head_pack;

assign io_head_pack = {cmd_io7_head, cmd_io6_head, cmd_io5_head, cmd_io4_head, cmd_io3_head, cmd_io2_head, cmd_io1_head, cmd_io0_head};

genvar gi_io;
generate
  for (gi_io = 0; gi_io < 8; gi_io = gi_io + 1) begin : g_io_tail_req
    assign next_io_tail_req_v[gi_io*17 +: 17] =
             (io_buf_arb_sel[2:0] != gi_io) ? {1'b0, cmd_io_tail_req_v[gi_io*16 +: 16]} :
             ({1'b0, cmd_io_tail_req_v[gi_io*16 +: 16]} + 1'b1 == IO_BUF_CMD_NUM) ? 17'h0 :
             ({1'b0, cmd_io_tail_req_v[gi_io*16 +: 16]} + 1'b1);
    assign io_buf_full_req[gi_io] = !cpu_core_en[gi_io] ? 1'b1 :
             ({1'b0, cmd_io_tail_req_v[gi_io*16 +: 16]} + 1'b1 == IO_BUF_CMD_NUM)
               ? (io_head_pack[gi_io*16 +: 16] == 16'h0)
               : ({1'b0, cmd_io_tail_req_v[gi_io*16 +: 16]} + 1'b1 == {1'b0, io_head_pack[gi_io*16 +: 16]});
  end
endgenerate

integer t_io;
always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    cmd_io_tail_req_v <= 128'h0;
  end
  else if(incr_io_tail_req) begin
    for (t_io = 0; t_io < 8; t_io = t_io + 1)
      cmd_io_tail_req_v[t_io*16 +: 16] <= next_io_tail_req_v[t_io*17 +: 16];
  end
end
assign sel_cmd_io_tail_req = cmd_io_tail_req_v[{io_buf_arb_sel[2:0], 4'h0} +: 16];

wire [511:0] wc_base_pack = {wc_cmd_buf_base_addr7, wc_cmd_buf_base_addr6, wc_cmd_buf_base_addr5, wc_cmd_buf_base_addr4,
                             wc_cmd_buf_base_addr3, wc_cmd_buf_base_addr2, wc_cmd_buf_base_addr1, wc_cmd_buf_base_addr0};
assign sel_cmd_wc_buf_base_addr = wc_base_pack[{wc_buf_arb_sel[2:0], 6'h0} +: 64];

reg  [127:0]  cmd_wc_tail_req_v;
wire [135:0]  next_wc_tail_req_v;
wire [127:0]  wc_head_pack;

assign wc_head_pack = {cmd_wc7_head, cmd_wc6_head, cmd_wc5_head, cmd_wc4_head, cmd_wc3_head, cmd_wc2_head, cmd_wc1_head, cmd_wc0_head};

genvar gi_wc;
generate
  for (gi_wc = 0; gi_wc < 8; gi_wc = gi_wc + 1) begin : g_wc_tail_req
    assign next_wc_tail_req_v[gi_wc*17 +: 17] =
             (wc_buf_arb_sel[2:0] != gi_wc) ? {1'b0, cmd_wc_tail_req_v[gi_wc*16 +: 16]} :
             ({1'b0, cmd_wc_tail_req_v[gi_wc*16 +: 16]} + 1'b1 == WC_BUF_CMD_NUM) ? 17'h0 :
             ({1'b0, cmd_wc_tail_req_v[gi_wc*16 +: 16]} + 1'b1);
    assign wc_buf_full_req[gi_wc] = !cpu_core_en[gi_wc] ? 1'b1 :
             ({1'b0, cmd_wc_tail_req_v[gi_wc*16 +: 16]} + 1'b1 == WC_BUF_CMD_NUM)
               ? (wc_head_pack[gi_wc*16 +: 16] == 16'h0)
               : ({1'b0, cmd_wc_tail_req_v[gi_wc*16 +: 16]} + 1'b1 == {1'b0, wc_head_pack[gi_wc*16 +: 16]});
  end
endgenerate

integer t_wc;
always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    cmd_wc_tail_req_v <= 128'h0;
  end
  else if(incr_wc_tail_req) begin
    for (t_wc = 0; t_wc < 8; t_wc = t_wc + 1)
      cmd_wc_tail_req_v[t_wc*16 +: 16] <= next_wc_tail_req_v[t_wc*17 +: 16];
  end
end
assign sel_cmd_wc_tail_req = cmd_wc_tail_req_v[{wc_buf_arb_sel[2:0], 4'h0} +: 16];

wire [511:0] hwrq_base_pack = {hwrq_cmd_buf_base_addr7, hwrq_cmd_buf_base_addr6, hwrq_cmd_buf_base_addr5, hwrq_cmd_buf_base_addr4,
                             hwrq_cmd_buf_base_addr3, hwrq_cmd_buf_base_addr2, hwrq_cmd_buf_base_addr1, hwrq_cmd_buf_base_addr0};
assign sel_cmd_hwrq_buf_base_addr = hwrq_base_pack[{hwrq_buf_arb_sel[2:0], 6'h0} +: 64];

reg  [127:0]  cmd_hwrq_tail_req_v;
wire [135:0]  next_hwrq_tail_req_v;
wire [127:0]  hwrq_head_pack;

assign hwrq_head_pack = {cmd_hwrq7_head, cmd_hwrq6_head, cmd_hwrq5_head, cmd_hwrq4_head, cmd_hwrq3_head, cmd_hwrq2_head, cmd_hwrq1_head, cmd_hwrq0_head};

genvar gi_hwrq;
generate
  for (gi_hwrq = 0; gi_hwrq < 8; gi_hwrq = gi_hwrq + 1) begin : g_hwrq_tail_req
    assign next_hwrq_tail_req_v[gi_hwrq*17 +: 17] =
             (hwrq_buf_arb_sel[2:0] != gi_hwrq) ? {1'b0, cmd_hwrq_tail_req_v[gi_hwrq*16 +: 16]} :
             ({1'b0, cmd_hwrq_tail_req_v[gi_hwrq*16 +: 16]} + 1'b1 == HWRQ_BUF_CMD_NUM) ? 17'h0 :
             ({1'b0, cmd_hwrq_tail_req_v[gi_hwrq*16 +: 16]} + 1'b1);
    assign hwrq_buf_full_req[gi_hwrq] = !cpu_core_en[gi_hwrq] ? 1'b1 :
             ({1'b0, cmd_hwrq_tail_req_v[gi_hwrq*16 +: 16]} + 1'b1 == HWRQ_BUF_CMD_NUM)
               ? (hwrq_head_pack[gi_hwrq*16 +: 16] == 16'h0)
               : ({1'b0, cmd_hwrq_tail_req_v[gi_hwrq*16 +: 16]} + 1'b1 == {1'b0, hwrq_head_pack[gi_hwrq*16 +: 16]});
  end
endgenerate

integer t_hwrq;
always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    cmd_hwrq_tail_req_v <= 128'h0;
  end
  else if(incr_hwrq_tail_req) begin
    for (t_hwrq = 0; t_hwrq < 8; t_hwrq = t_hwrq + 1)
      cmd_hwrq_tail_req_v[t_hwrq*16 +: 16] <= next_hwrq_tail_req_v[t_hwrq*17 +: 16];
  end
end
assign sel_cmd_hwrq_tail_req = cmd_hwrq_tail_req_v[{hwrq_buf_arb_sel[2:0], 4'h0} +: 16];

wire [511:0] rc_base_pack = {rc_cmd_buf_base_addr7, rc_cmd_buf_base_addr6, rc_cmd_buf_base_addr5, rc_cmd_buf_base_addr4,
                             rc_cmd_buf_base_addr3, rc_cmd_buf_base_addr2, rc_cmd_buf_base_addr1, rc_cmd_buf_base_addr0};
assign sel_cmd_rc_buf_base_addr = rc_base_pack[{rc_buf_arb_sel[2:0], 6'h0} +: 64];

reg  [127:0]  cmd_rc_tail_req_v;
wire [135:0]  next_rc_tail_req_v;
wire [127:0]  rc_head_pack;

assign rc_head_pack = {cmd_rc7_head, cmd_rc6_head, cmd_rc5_head, cmd_rc4_head, cmd_rc3_head, cmd_rc2_head, cmd_rc1_head, cmd_rc0_head};

genvar gi_rc;
generate
  for (gi_rc = 0; gi_rc < 8; gi_rc = gi_rc + 1) begin : g_rc_tail_req
    assign next_rc_tail_req_v[gi_rc*17 +: 17] =
             (rc_buf_arb_sel[2:0] != gi_rc) ? {1'b0, cmd_rc_tail_req_v[gi_rc*16 +: 16]} :
             ({1'b0, cmd_rc_tail_req_v[gi_rc*16 +: 16]} + 1'b1 == RC_BUF_CMD_NUM) ? 17'h0 :
             ({1'b0, cmd_rc_tail_req_v[gi_rc*16 +: 16]} + 1'b1);
    assign rc_buf_full_req[gi_rc] = !cpu_core_en[gi_rc] ? 1'b1 :
             ({1'b0, cmd_rc_tail_req_v[gi_rc*16 +: 16]} + 1'b1 == RC_BUF_CMD_NUM)
               ? (rc_head_pack[gi_rc*16 +: 16] == 16'h0)
               : ({1'b0, cmd_rc_tail_req_v[gi_rc*16 +: 16]} + 1'b1 == {1'b0, rc_head_pack[gi_rc*16 +: 16]});
  end
endgenerate

integer t_rc;
always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    cmd_rc_tail_req_v <= 128'h0;
  end
  else if(incr_rc_tail_req) begin
    for (t_rc = 0; t_rc < 8; t_rc = t_rc + 1)
      cmd_rc_tail_req_v[t_rc*16 +: 16] <= next_rc_tail_req_v[t_rc*17 +: 16];
  end
end
assign sel_cmd_rc_tail_req = cmd_rc_tail_req_v[{rc_buf_arb_sel[2:0], 4'h0} +: 16];










assign next_cmd_admin_tail_req = ({1'b0, cmd_admin_tail_req} + 1'b1 == ADM_BUF_CMD_NUM) ? 17'h0 : ({1'b0, cmd_admin_tail_req} + 1'b1);

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    cmd_admin_tail_req <= 16'h0;
  end
  else if(incr_admin_tail_req) begin
    cmd_admin_tail_req <= next_cmd_admin_tail_req[15:0];
  end
  else begin
    cmd_admin_tail_req <= cmd_admin_tail_req;
  end
end















wire [21:0]  adm_buf_ofs_p1;
wire [21:0]  adm_buf_ofs_p2;
wire [21:0]  io_buf_ofs_p1;
wire [21:0]  io_buf_ofs_p2;
wire [21:0]  wc_buf_ofs_p1;
wire [21:0]  wc_buf_ofs_p2;
wire [21:0]  rc_buf_ofs_p1;
wire [21:0]  rc_buf_ofs_p2;
wire [64:0]  cur_cmd_wr_addr;
wire         cur_cmd_cross4k;
wire [12:0]  cur_cmd_len0;
wire [12:0]  cur_cmd_len1;
reg  [6:0]   next_trans_len;
reg  [6:0]   cur_trans_len;
reg  [7:0]   next_total_len;
reg  [6:0]   cur_total_len;




assign adm_buf_ofs_p1 = {6'h0, cmd_admin_tail_req } << 6;
assign adm_buf_ofs_p2 = {6'h0, cmd_admin_tail_req } << 4;
assign io_buf_ofs_p1  = {6'h0, sel_cmd_io_tail_req} << 6;
assign io_buf_ofs_p2  = {6'h0, sel_cmd_io_tail_req} << 4;
assign wc_buf_ofs_p1  = {6'h0, sel_cmd_wc_tail_req} << 6;
assign wc_buf_ofs_p2  = {6'h0, sel_cmd_wc_tail_req} << 4;
assign rc_buf_ofs_p1  = {6'h0, sel_cmd_rc_tail_req} << 6;
assign rc_buf_ofs_p2  = {6'h0, sel_cmd_rc_tail_req} << 4;

assign adm_buf_ofs  = {1'b0, adm_buf_ofs_p1} + {1'h0, adm_buf_ofs_p2};
assign io_buf_ofs   = {1'h0, io_buf_ofs_p1} + {1'h0, io_buf_ofs_p2};
assign wc_buf_ofs   = {1'h0, wc_buf_ofs_p1} + {1'h0, wc_buf_ofs_p2};
assign hwrq_buf_ofs = {7'h0, sel_cmd_hwrq_tail_req} << 5;
assign rc_buf_ofs   = {1'h0, rc_buf_ofs_p1} + {1'h0, rc_buf_ofs_p2};

assign cur_cmd_wr_addr = cur_cmd_is_hwrq ? {1'b0, sel_cmd_hwrq_buf_base_addr} + {42'h0, hwrq_buf_ofs[22:0]}:
                         cur_cmd_is_rc ? {1'b0, sel_cmd_rc_buf_base_addr} + {42'h0, rc_buf_ofs[22:0]}:
                         cur_cmd_type ? {1'b0, cmd_admin_buf_base_addr} + {42'h0, adm_buf_ofs[22:0]} :
                         !cur_cmd_type & cur_cmd_is_wc ? {1'b0, sel_cmd_wc_buf_base_addr} + {42'h0, wc_buf_ofs[22:0]} :
                         {1'b0, sel_cmd_io_buf_base_addr} + {42'h0, io_buf_ofs[22:0]};
assign cur_cmd_cross4k = cur_cmd_is_hwrq ? 1'b0 : cur_cmd_wr_addr[11:0] > 12'hFB0;
assign cur_cmd_len0    = cur_cmd_is_hwrq ? 13'h20 : cur_cmd_cross4k ? 13'h1000 - {1'b0, cur_cmd_wr_addr[11:0]} : 13'h50;
assign cur_cmd_len1    = cur_cmd_is_hwrq ? 13'h0 : 13'h50 - cur_cmd_len0;

assign cur_io_buf_id   = {1'b0, io_buf_arb_sel[2:0]} + 1'b1;
assign cur_wc_buf_id   = {1'b0, wc_buf_arb_sel[2:0]} + 1'b1;
assign cur_hwrq_buf_id = {1'b0, hwrq_buf_arb_sel[2:0]} + 1'b1;
assign cur_rc_buf_id   = {1'b0, rc_buf_arb_sel[2:0]} + 1'b1;

assign cur_cmd_type = current_cmd[640];



always@(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    current_deal_state <= 3'h0;
    cur_cmd_is_hwrq    <= 1'b0;
    cur_cmd_is_rc      <= 1'b0;
    cur_cmd_is_wc     <= 1'b0;
    cmd_deal_hwrq_buf_pop   <= 1'b0;
    cmd_deal_rc_buf_pop     <= 1'b0;
    cmd_deal_fwrq_buf_pop   <= 1'b0;
    sq_deal_wr_req     <= 1'b0;
    cmd_deal_hwrq_buf_pop   <= 1'b0;
    cmd_deal_rc_buf_pop     <= 1'b0;
    cmd_deal_fwrq_buf_pop   <= 1'b0;
    sq_deal_wr_req     <= 1'b0;
  end
  else begin
    current_deal_state <= next_deal_state;
    cur_cmd_is_hwrq    <= next_cmd_is_hwrq;
    cur_cmd_is_rc      <= next_cmd_is_rc;
    cur_cmd_is_wc      <= next_cmd_is_wc;
    cmd_deal_hwrq_buf_pop   <= next_cmd_deal_hwrq_buf_pop;
    cmd_deal_rc_buf_pop     <= next_cmd_deal_rc_buf_pop;
    cmd_deal_fwrq_buf_pop   <= next_cmd_deal_fwrq_buf_pop;
    sq_deal_wr_req     <= next_sq_deal_wr_req;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    sq_deal_wr_addr    <= 64'h0;
    sq_deal_wr_size    <= 10'h0;
    sq_deal_wr_int_id   <= 20'h0;
    sq_deal_wr_data    <= 256'h0;
  end
  else if(next_sq_deal_wr_req) begin
    sq_deal_wr_addr    <= next_sq_deal_wr_addr[63:0];
    sq_deal_wr_size    <= next_sq_deal_wr_size;
    sq_deal_wr_int_id   <= next_sq_deal_wr_int_id;
    sq_deal_wr_data    <= next_sq_deal_wr_data;
  end
  else begin
    sq_deal_wr_addr    <= sq_deal_wr_addr;
    sq_deal_wr_size    <= sq_deal_wr_size;
    sq_deal_wr_int_id   <= sq_deal_wr_int_id;
    sq_deal_wr_data    <= sq_deal_wr_data;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    current_cmd        <= 641'h0;
  end
  else if(current_deal_state==`CMD_DEAL_IDLE & !(cmd_deal_hwrq_buf_empty & cmd_deal_rc_buf_empty & cmd_deal_fwrq_buf_empty)) begin
    current_cmd        <= next_cmd;
  end
  else begin
    current_cmd        <= current_cmd;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    cur_trans_len      <= 7'h0;
    cur_total_len      <= 7'h0;
  end
  else if(current_deal_state==`CMD_DEAL_REQ0 | current_deal_state==`CMD_DEAL_REQ) begin
    cur_trans_len      <= next_trans_len;
    cur_total_len      <= next_total_len[6:0];
  end
  else begin
    cur_trans_len      <= cur_trans_len;
    cur_total_len      <= cur_total_len;
  end
end

always@(*) begin
  next_deal_state       = current_deal_state;
  next_cmd_is_hwrq      = cur_cmd_is_hwrq;
  next_cmd_is_rc        = cur_cmd_is_rc;
  next_cmd_is_wc       = cur_cmd_is_wc;
  next_cmd_deal_hwrq_buf_pop = 1'b0;
  next_cmd_deal_fwrq_buf_pop = 1'b0;
  next_cmd_deal_rc_buf_pop   = 1'b0;
  next_cmd              = current_cmd;
  update_io_buf_arb_req = 1'b0;
  update_wc_buf_arb_req = 1'b0;
  update_hwrq_buf_arb_req = 1'b0;
  update_rc_buf_arb_req = 1'b0;
  incr_hwrq_tail_req    = 1'b0;
  incr_rc_tail_req      = 1'b0;
  incr_admin_tail_req   = 1'b0;
  incr_io_tail_req      = 1'b0;
  incr_wc_tail_req      = 1'b0;
  next_sq_deal_wr_req   = sq_deal_wr_req;
  next_sq_deal_wr_addr  = {1'b0, sq_deal_wr_addr};
  next_sq_deal_wr_size  = sq_deal_wr_size;
  next_sq_deal_wr_int_id = sq_deal_wr_int_id;
  next_sq_deal_wr_data  = sq_deal_wr_data;
  next_trans_len        = cur_trans_len;
  next_total_len        = {1'b0, cur_total_len};

  case(current_deal_state)
    `CMD_DEAL_IDLE : begin
                       if(!cmd_deal_hwrq_buf_empty) begin
                         next_deal_state            = `CMD_DEAL_ARB;
                         next_cmd_deal_hwrq_buf_pop = 1'b1;
                         next_cmd                   = {385'h0, cmd_deal_hwrq_buf_data_out};
                         next_cmd_is_hwrq           = 1'b1;
                         next_cmd_is_rc             = 1'b0;
                         next_cmd_is_wc            = 1'b0;
                       end
                       else if(!cmd_deal_rc_buf_empty) begin
                         next_deal_state            = `CMD_DEAL_ARB;
                         next_cmd_deal_rc_buf_pop   = 1'b1;
                         next_cmd                   = cmd_deal_rc_buf_data_out;
                         next_cmd_is_hwrq           = 1'b0;
                         next_cmd_is_rc             = 1'b1;
                         next_cmd_is_wc            = 1'b0;
                       end
                       else if(!cmd_deal_fwrq_buf_empty) begin
                         next_cmd_is_hwrq           = 1'b0;
                         next_cmd_is_rc             = 1'b0;
                         next_cmd_deal_fwrq_buf_pop = 1'b1;
                         next_cmd                   = cmd_deal_fwrq_buf_data_out;
                         next_cmd_is_wc             = !next_cmd[640] & (next_cmd[7:0]==8'h01);
                         if(next_cmd[640]) next_deal_state = `CMD_DEAL_REQ0;
                         else next_deal_state = `CMD_DEAL_ARB;
                       end
                       else next_deal_state    = `CMD_DEAL_IDLE;
                     end
    `CMD_DEAL_ARB  : begin
                       if(cur_cmd_is_hwrq & !hwrq_buf_full_req_all) begin
                         update_hwrq_buf_arb_req = 1'b1;
                         next_deal_state       = `CMD_DEAL_REQ0;
                       end
                       else if(cur_cmd_is_rc & !rc_buf_full_req_all) begin
                         update_rc_buf_arb_req = 1'b1;
                         next_deal_state       = `CMD_DEAL_REQ0;
                       end
                       else if(!cur_cmd_is_hwrq & !cur_cmd_is_rc & !cur_cmd_is_wc & !io_buf_full_req_all) begin
                         update_io_buf_arb_req = 1'b1;
                         next_deal_state       = `CMD_DEAL_REQ0;
                       end
                       else if(!cur_cmd_is_hwrq & !cur_cmd_is_rc & cur_cmd_is_wc & !wc_buf_full_req_all) begin
                         update_wc_buf_arb_req = 1'b1;
                         next_deal_state       = `CMD_DEAL_REQ0;
                       end
                       else
                         next_deal_state       = `CMD_DEAL_ARB;
                     end
    `CMD_DEAL_REQ0 : begin
                       next_sq_deal_wr_addr  = cur_cmd_wr_addr;
                       next_sq_deal_wr_size  = cur_cmd_len0[9:0];
                       next_sq_deal_wr_int_id[5:0]  = cur_cmd_is_hwrq ? {2'h2, cur_hwrq_buf_id} : cur_cmd_is_rc ? {2'h3, cur_rc_buf_id} :
                                                     cur_cmd_type ? 6'h0 : cur_cmd_is_wc ? {2'b1, cur_wc_buf_id} : {2'b0, cur_io_buf_id};
                       next_sq_deal_wr_int_id[19:6] = cur_cmd_cross4k ? 14'h1 : 14'h0;
                       next_sq_deal_wr_data  = (next_sq_deal_wr_addr[4] == 1'b0) ? current_cmd[255:0] : {current_cmd[127:0], 128'h0};
                       if(cur_cmd_is_hwrq & hwrq_buf_arb_gnt) begin
                         next_deal_state       = `CMD_DEAL_REQ;
                         next_sq_deal_wr_req   = 1'b1;
                         next_trans_len        = 7'h20;
                         next_total_len        = 8'h20;
                       end
                       else if(cur_cmd_is_rc & rc_buf_arb_gnt) begin
                         next_deal_state       = `CMD_DEAL_REQ;
                         next_sq_deal_wr_req   = 1'b1;
                         next_trans_len        = (next_sq_deal_wr_addr[4] == 1'b0) ? 7'h20 : 7'h10;
                         next_total_len        = {1'b0, next_trans_len};
                       end
                       else if(!cur_cmd_is_hwrq & !cur_cmd_is_rc & ((cur_cmd_type & !admin_full_req) | (!cur_cmd_type & cur_cmd_is_wc & wc_buf_arb_gnt) | (!cur_cmd_type & !cur_cmd_is_wc & io_buf_arb_gnt))) begin
                         next_deal_state       = `CMD_DEAL_REQ;
                         next_sq_deal_wr_req   = 1'b1;
                         next_trans_len        = (next_sq_deal_wr_addr[4] == 1'b0) ? 7'h20 : 7'h10;
                         next_total_len        = {1'b0, next_trans_len};
                       end
                       else
                         next_deal_state       = `CMD_DEAL_REQ0;
                     end
    `CMD_DEAL_REQ  : begin
                       if ((sq_deal_wr_req & sq_deal_wr_ack) & ({3'b0, cur_trans_len} == sq_deal_wr_size))
                         if(cur_cmd_cross4k & cur_total_len!=7'h50) begin
                           next_deal_state       = `CMD_DEAL_REQ;
                           next_sq_deal_wr_req   = 1'b0;
                         end
                         else begin
                           next_deal_state     = `CMD_DEAL_IDLE;
                           next_sq_deal_wr_req = 1'b0;
                           next_trans_len      = 7'h0;
                           next_total_len      = 8'h0;
                           if(cur_cmd_is_hwrq) begin
                             incr_hwrq_tail_req  = 1'b1;
                           end
                           else if(cur_cmd_is_rc) begin
                             incr_rc_tail_req  = 1'b1;
                           end
                           else if(cur_cmd_type)
                             incr_admin_tail_req = 1'b1;
                           else if(cur_cmd_is_wc)
                             incr_wc_tail_req = 1'b1;
                           else
                             incr_io_tail_req = 1'b1;
                         end
                       else if (sq_deal_wr_req & sq_deal_wr_ack) begin
                         next_deal_state      = `CMD_DEAL_REQ;
                         next_sq_deal_wr_req  = 1'b1;
                         next_sq_deal_wr_data = (cur_total_len == 7'h10) ? current_cmd[383:128] :
                                                (cur_total_len == 7'h20) ? current_cmd[511:256] :
                                                (cur_total_len == 7'h30) ? current_cmd[639:384] :
                                                (cur_total_len == 7'h40) ? {128'h0, current_cmd[639:512]} : 256'h0;
                         next_trans_len       = (cur_total_len == 7'h40) ? cur_trans_len + 6'h10 : cur_trans_len + 6'h20;
                         next_total_len       = (cur_total_len == 7'h40) ? {1'b0, cur_total_len} + 6'h10 : {1'b0, cur_total_len} + 6'h20;
                       end
                       else if(!sq_deal_wr_req & cur_cmd_cross4k & cur_total_len!=7'h50) begin
                         next_deal_state       = `CMD_DEAL_REQ;
                         next_sq_deal_wr_req   = 1'b1;
                         next_sq_deal_wr_addr  = {1'b0, cur_cmd_wr_addr[63:0]} + {58'b0, cur_trans_len};
                         next_sq_deal_wr_size  = cur_cmd_len1[9:0];
                         next_sq_deal_wr_int_id = {14'h0, sq_deal_wr_int_id[5:0]};
                         next_sq_deal_wr_data  = (cur_total_len == 7'h10) ? current_cmd[383:128] :
                                                 (cur_total_len == 7'h20) ? current_cmd[511:256] :
                                                 (cur_total_len == 7'h30) ? current_cmd[639:384] :
                                                 (cur_total_len == 7'h40) ? {128'h0, current_cmd[639:512]} : 256'h0;
                         next_trans_len        = (cur_total_len == 7'h40) ? 7'h10 : 7'h20;
                         next_total_len        = {1'b0, cur_total_len} + {1'b0, next_trans_len};
                       end
                       else
                         next_deal_state      = `CMD_DEAL_REQ;
                     end
    default        : begin
                       next_deal_state       = `CMD_DEAL_IDLE;
                     end
  endcase
end










assign next_cmd_admin_tail = ({1'b0, cmd_admin_tail} + 1'b1 == ADM_BUF_CMD_NUM) ? 17'h0 : ({1'b0, cmd_admin_tail} + 1'b1);

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cmd_admin_tail <= 16'h0;
  else if(sq_deal_bresp_wrvalid & sq_deal_bresp_wr_ret_id==20'h0)
    cmd_admin_tail <= next_cmd_admin_tail[15:0];
  else
    cmd_admin_tail <= cmd_admin_tail;
end

assign cmd_admin_full  = ({1'b0, cmd_admin_tail} + 1'b1 == ADM_BUF_CMD_NUM) ? (cmd_admin_head == 16'h0) : ({1'b0, cmd_admin_tail} + 1'b1 == {1'b0, cmd_admin_head});
assign cmd_admin_empty = cmd_admin_tail == cmd_admin_head;


genvar gj_io;
generate
  for (gj_io = 0; gj_io < 8; gj_io = gj_io + 1) begin : g_io_dp_tail

    assign next_cmd_io_tail_v[gj_io*17 +: 17] =
             (sq_deal_bresp_wr_ret_id != (20'h1 + gj_io)) ? {1'b0, cmd_io_tail_v[gj_io*16 +: 16]} :
             ({1'b0, cmd_io_tail_v[gj_io*16 +: 16]} + 1'b1 == IO_BUF_CMD_NUM) ? 17'h0 :
             ({1'b0, cmd_io_tail_v[gj_io*16 +: 16]} + 1'b1);
    assign io_full_v[gj_io] = !cpu_core_en[gj_io] ? 1'b1 :
             ({1'b0, cmd_io_tail_v[gj_io*16 +: 16]} + 1'b1 == IO_BUF_CMD_NUM)
               ? (io_head_pack[gj_io*16 +: 16] == 16'h0)
               : ({1'b0, cmd_io_tail_v[gj_io*16 +: 16]} + 1'b1 == {1'b0, io_head_pack[gj_io*16 +: 16]});
    assign io_empty_v[gj_io] = (cmd_io_tail_v[gj_io*16 +: 16] == io_head_pack[gj_io*16 +: 16]);
  end
endgenerate

integer tj_io;
always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cmd_io_tail_v <= 128'h0;
  else if(sq_deal_bresp_wrvalid)
    for (tj_io = 0; tj_io < 8; tj_io = tj_io + 1)
      cmd_io_tail_v[tj_io*16 +: 16] <= next_cmd_io_tail_v[tj_io*17 +: 16];
end

assign {cmd_io7_tail, cmd_io6_tail, cmd_io5_tail, cmd_io4_tail,
        cmd_io3_tail, cmd_io2_tail, cmd_io1_tail, cmd_io0_tail} = cmd_io_tail_v;
assign {io_cmd_buf7_full, io_cmd_buf6_full, io_cmd_buf5_full, io_cmd_buf4_full,
        io_cmd_buf3_full, io_cmd_buf2_full, io_cmd_buf1_full, io_cmd_buf0_full} = io_full_v;
assign {io_cmd_buf7_empty, io_cmd_buf6_empty, io_cmd_buf5_empty, io_cmd_buf4_empty,
        io_cmd_buf3_empty, io_cmd_buf2_empty, io_cmd_buf1_empty, io_cmd_buf0_empty} = io_empty_v;


genvar gj_wc;
generate
  for (gj_wc = 0; gj_wc < 8; gj_wc = gj_wc + 1) begin : g_wc_dp_tail

    assign next_cmd_wc_tail_v[gj_wc*17 +: 17] =
             (sq_deal_bresp_wr_ret_id != (20'h11 + gj_wc)) ? {1'b0, cmd_wc_tail_v[gj_wc*16 +: 16]} :
             ({1'b0, cmd_wc_tail_v[gj_wc*16 +: 16]} + 1'b1 == WC_BUF_CMD_NUM) ? 17'h0 :
             ({1'b0, cmd_wc_tail_v[gj_wc*16 +: 16]} + 1'b1);
    assign wc_full_v[gj_wc] = !cpu_core_en[gj_wc] ? 1'b1 :
             ({1'b0, cmd_wc_tail_v[gj_wc*16 +: 16]} + 1'b1 == WC_BUF_CMD_NUM)
               ? (wc_head_pack[gj_wc*16 +: 16] == 16'h0)
               : ({1'b0, cmd_wc_tail_v[gj_wc*16 +: 16]} + 1'b1 == {1'b0, wc_head_pack[gj_wc*16 +: 16]});
    assign wc_empty_v[gj_wc] = (cmd_wc_tail_v[gj_wc*16 +: 16] == wc_head_pack[gj_wc*16 +: 16]);
  end
endgenerate

integer tj_wc;
always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cmd_wc_tail_v <= 128'h0;
  else if(sq_deal_bresp_wrvalid)
    for (tj_wc = 0; tj_wc < 8; tj_wc = tj_wc + 1)
      cmd_wc_tail_v[tj_wc*16 +: 16] <= next_cmd_wc_tail_v[tj_wc*17 +: 16];
end

assign {cmd_wc7_tail, cmd_wc6_tail, cmd_wc5_tail, cmd_wc4_tail,
        cmd_wc3_tail, cmd_wc2_tail, cmd_wc1_tail, cmd_wc0_tail} = cmd_wc_tail_v;
assign {wc_cmd_buf7_full, wc_cmd_buf6_full, wc_cmd_buf5_full, wc_cmd_buf4_full,
        wc_cmd_buf3_full, wc_cmd_buf2_full, wc_cmd_buf1_full, wc_cmd_buf0_full} = wc_full_v;
assign {wc_cmd_buf7_empty, wc_cmd_buf6_empty, wc_cmd_buf5_empty, wc_cmd_buf4_empty,
        wc_cmd_buf3_empty, wc_cmd_buf2_empty, wc_cmd_buf1_empty, wc_cmd_buf0_empty} = wc_empty_v;


genvar gj_hwrq;
generate
  for (gj_hwrq = 0; gj_hwrq < 8; gj_hwrq = gj_hwrq + 1) begin : g_hwrq_dp_tail

    assign next_cmd_hwrq_tail_v[gj_hwrq*17 +: 17] =
             (sq_deal_bresp_wr_ret_id != (20'h21 + gj_hwrq)) ? {1'b0, cmd_hwrq_tail_v[gj_hwrq*16 +: 16]} :
             ({1'b0, cmd_hwrq_tail_v[gj_hwrq*16 +: 16]} + 1'b1 == HWRQ_BUF_CMD_NUM) ? 17'h0 :
             ({1'b0, cmd_hwrq_tail_v[gj_hwrq*16 +: 16]} + 1'b1);
    assign hwrq_full_v[gj_hwrq] = !cpu_core_en[gj_hwrq] ? 1'b1 :
             ({1'b0, cmd_hwrq_tail_v[gj_hwrq*16 +: 16]} + 1'b1 == HWRQ_BUF_CMD_NUM)
               ? (hwrq_head_pack[gj_hwrq*16 +: 16] == 16'h0)
               : ({1'b0, cmd_hwrq_tail_v[gj_hwrq*16 +: 16]} + 1'b1 == {1'b0, hwrq_head_pack[gj_hwrq*16 +: 16]});
    assign hwrq_empty_v[gj_hwrq] = (cmd_hwrq_tail_v[gj_hwrq*16 +: 16] == hwrq_head_pack[gj_hwrq*16 +: 16]);
  end
endgenerate

integer tj_hwrq;
always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cmd_hwrq_tail_v <= 128'h0;
  else if(sq_deal_bresp_wrvalid)
    for (tj_hwrq = 0; tj_hwrq < 8; tj_hwrq = tj_hwrq + 1)
      cmd_hwrq_tail_v[tj_hwrq*16 +: 16] <= next_cmd_hwrq_tail_v[tj_hwrq*17 +: 16];
end

assign {cmd_hwrq7_tail, cmd_hwrq6_tail, cmd_hwrq5_tail, cmd_hwrq4_tail,
        cmd_hwrq3_tail, cmd_hwrq2_tail, cmd_hwrq1_tail, cmd_hwrq0_tail} = cmd_hwrq_tail_v;
assign {hwrq_cmd_buf7_full, hwrq_cmd_buf6_full, hwrq_cmd_buf5_full, hwrq_cmd_buf4_full,
        hwrq_cmd_buf3_full, hwrq_cmd_buf2_full, hwrq_cmd_buf1_full, hwrq_cmd_buf0_full} = hwrq_full_v;
assign {hwrq_cmd_buf7_empty, hwrq_cmd_buf6_empty, hwrq_cmd_buf5_empty, hwrq_cmd_buf4_empty,
        hwrq_cmd_buf3_empty, hwrq_cmd_buf2_empty, hwrq_cmd_buf1_empty, hwrq_cmd_buf0_empty} = hwrq_empty_v;


genvar gj_rc;
generate
  for (gj_rc = 0; gj_rc < 8; gj_rc = gj_rc + 1) begin : g_rc_dp_tail

    assign next_cmd_rc_tail_v[gj_rc*17 +: 17] =
             (sq_deal_bresp_wr_ret_id != (20'h31 + gj_rc)) ? {1'b0, cmd_rc_tail_v[gj_rc*16 +: 16]} :
             ({1'b0, cmd_rc_tail_v[gj_rc*16 +: 16]} + 1'b1 == RC_BUF_CMD_NUM) ? 17'h0 :
             ({1'b0, cmd_rc_tail_v[gj_rc*16 +: 16]} + 1'b1);
    assign rc_full_v[gj_rc] = !cpu_core_en[gj_rc] ? 1'b1 :
             ({1'b0, cmd_rc_tail_v[gj_rc*16 +: 16]} + 1'b1 == RC_BUF_CMD_NUM)
               ? (rc_head_pack[gj_rc*16 +: 16] == 16'h0)
               : ({1'b0, cmd_rc_tail_v[gj_rc*16 +: 16]} + 1'b1 == {1'b0, rc_head_pack[gj_rc*16 +: 16]});
    assign rc_empty_v[gj_rc] = (cmd_rc_tail_v[gj_rc*16 +: 16] == rc_head_pack[gj_rc*16 +: 16]);
  end
endgenerate

integer tj_rc;
always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cmd_rc_tail_v <= 128'h0;
  else if(sq_deal_bresp_wrvalid)
    for (tj_rc = 0; tj_rc < 8; tj_rc = tj_rc + 1)
      cmd_rc_tail_v[tj_rc*16 +: 16] <= next_cmd_rc_tail_v[tj_rc*17 +: 16];
end

assign {cmd_rc7_tail, cmd_rc6_tail, cmd_rc5_tail, cmd_rc4_tail,
        cmd_rc3_tail, cmd_rc2_tail, cmd_rc1_tail, cmd_rc0_tail} = cmd_rc_tail_v;
assign {rc_cmd_buf7_full, rc_cmd_buf6_full, rc_cmd_buf5_full, rc_cmd_buf4_full,
        rc_cmd_buf3_full, rc_cmd_buf2_full, rc_cmd_buf1_full, rc_cmd_buf0_full} = rc_full_v;
assign {rc_cmd_buf7_empty, rc_cmd_buf6_empty, rc_cmd_buf5_empty, rc_cmd_buf4_empty,
        rc_cmd_buf3_empty, rc_cmd_buf2_empty, rc_cmd_buf1_empty, rc_cmd_buf0_empty} = rc_empty_v;

endmodule
