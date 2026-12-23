`include "nvmc_sq_def.svh"

module nvmc_sq_fetch (

clk,
rst_n,

sq_rd_req,
sq_rd_ack,
sq_rd_addr,
sq_rd_size,
sq_rd_reqid,
sq_rd_aruser,
sq_rd_data,
sq_rd_avail,
sq_rd_ready,
sq_rd_respid,
sq_rd_resp,
sq_fetch_err,

sq_fetch_cmd_val,
sq_fetch_cmd_ack,
sq_fetch_cmd,


ctrl0_cmb_en,
ctrl0_cmb_start_addr,
ctrl0_cmb_end_addr,
ctrl64_cmb_en,
ctrl64_cmb_start_addr,
ctrl64_cmb_end_addr,
ctrl0_pmr_en,
ctrl0_pmr_start_addr,
ctrl0_pmr_end_addr,
ctrl64_pmr_en,
ctrl64_pmr_start_addr,
ctrl64_pmr_end_addr,

ctrln_sq_map,
ctrln_ams,

sq_pri_urgent,
sq_pri_high,
sq_pri_medium,
sq_pri_low,
ctrln_wrr_hi_wt,
ctrln_wrr_med_wt,
ctrln_wrr_low_wt,
ctrln_wrr_ab,
ctrln_wrr_ctrl_burst_max,

stop_fetch_sq_en,
ctrl_mps_vec,
admin_sq_is_contiguous,
io_sq_is_contiguous,
admin_sq_base_addr,
io_sq_base_addr,
admin_port_id,
io_port_id,
admin_cq_id,
io_cq_id,
admin_sq_size,
io_sq_size,
admin_sq_enable,
io_sq_enable,
admin_sq_tail_ptr,
io_sq_tail_ptr,
admin_sq_head_ptr,
io_sq_head_ptr

);
input            clk;
input            rst_n;

output           sq_rd_req;
input            sq_rd_ack;
output [63:0]    sq_rd_addr;
output [10-1:0]  sq_rd_size;
output [20-1:0]  sq_rd_reqid;
output [10-1:0]  sq_rd_aruser;
input  [512-1:0] sq_rd_data;
input            sq_rd_avail;
output           sq_rd_ready;
input  [20-1:0]  sq_rd_respid;
input  [1:0]     sq_rd_resp;

output           sq_fetch_err;

output           sq_fetch_cmd_val;
input            sq_fetch_cmd_ack;
output [572:0]   sq_fetch_cmd;

input            ctrl0_cmb_en;
input  [63:0]    ctrl0_cmb_start_addr;
input  [63:0]    ctrl0_cmb_end_addr;
input            ctrl64_cmb_en;
input  [63:0]    ctrl64_cmb_start_addr;
input  [63:0]    ctrl64_cmb_end_addr;
input            ctrl0_pmr_en;
input  [63:0]    ctrl0_pmr_start_addr;
input  [63:0]    ctrl0_pmr_end_addr;
input            ctrl64_pmr_en;
input  [63:0]    ctrl64_pmr_start_addr;
input  [63:0]    ctrl64_pmr_end_addr;

input  [255:0]   ctrln_sq_map[127:0];
input  [2:0]     ctrln_ams[127:0];


input  [255:0]   sq_pri_urgent;
input  [255:0]   sq_pri_high;
input  [255:0]   sq_pri_medium;
input  [255:0]   sq_pri_low;
input  [7:0]     ctrln_wrr_hi_wt[127:0];
input  [7:0]     ctrln_wrr_med_wt[127:0];
input  [7:0]     ctrln_wrr_low_wt[127:0];
input  [2:0]     ctrln_wrr_ab[127:0];
input  [7:0]     ctrln_wrr_ctrl_burst_max;

input            stop_fetch_sq_en;
input  [3:0]     ctrl_mps_vec[127:0];
input  [127:0]   admin_sq_is_contiguous;
input  [255:0]   io_sq_is_contiguous;
input  [63:0]    admin_sq_base_addr[127:0];
input  [63:0]    io_sq_base_addr[255:0];
input  [127:0]   admin_port_id;
input  [255:0]   io_port_id;
input  [15:0]    admin_cq_id[127:0];
input  [15:0]    io_cq_id[255:0];
input  [15:0]    admin_sq_size[127:0];
input  [15:0]    io_sq_size[255:0];

input  [127:0]   admin_sq_enable;
input  [255:0]   io_sq_enable;
input  [15:0]    admin_sq_tail_ptr[127:0];
input  [15:0]    io_sq_tail_ptr[255:0];
output [15:0]    admin_sq_head_ptr[127:0];
output [15:0]    io_sq_head_ptr[255:0];






reg  [3:0]   current_fetch_state;
reg  [3:0]   next_fetch_state;

wire         sq_pool_exist_cmd;
wire         inv_sq_tail_ptr;

wire [255:0] ctrl0_admin_no_empty;

wire [127:0] ctrln_have_cmd;
reg  [127:0] ctrln_arb_req;
wire [127:0] next_ctrln_arb_req;
wire         ctrln_arb_gnt;
wire [6:0]   ctrln_arb_sel;
wire         ctrln_sel_done;
reg          ctrln_arb_gnt_d1;

reg          ctrln_admin_have_cmd;
reg          ctrln_urgent_have_cmd;
reg          ctrln_pri_have_cmd;

reg          grp0_admin_have_cmd;
reg          grp1_admin_have_cmd;
reg          grp2_admin_have_cmd;
reg          grp3_admin_have_cmd;
reg          grp4_admin_have_cmd;
reg          grp5_admin_have_cmd;
reg          grp6_admin_have_cmd;
reg          grp7_admin_have_cmd;

reg  [256:0] sel_sq_stat;
reg  [256:0] grp0_sq_stat;
reg  [256:0] grp1_sq_stat;
reg  [256:0] grp2_sq_stat;
reg  [256:0] grp3_sq_stat;
reg  [256:0] grp4_sq_stat;
reg  [256:0] grp5_sq_stat;
reg  [256:0] grp6_sq_stat;
reg  [256:0] grp7_sq_stat;
reg  [256:0] grp8_sq_stat;
reg  [256:0] grp9_sq_stat;
reg  [256:0] grp10_sq_stat;
reg  [256:0] grp11_sq_stat;
reg  [256:0] grp12_sq_stat;
reg  [256:0] grp13_sq_stat;
reg  [256:0] grp14_sq_stat;
reg  [256:0] grp15_sq_stat;

wire [256:0] ctrl0_sq_stat;
wire [256:0] ctrl1_sq_stat;
wire [256:0] ctrl2_sq_stat;
wire [256:0] ctrl3_sq_stat;
wire [256:0] ctrl4_sq_stat;
wire [256:0] ctrl5_sq_stat;
wire [256:0] ctrl6_sq_stat;
wire [256:0] ctrl7_sq_stat;
wire [256:0] ctrl8_sq_stat;
wire [256:0] ctrl9_sq_stat;
wire [256:0] ctrl10_sq_stat;
wire [256:0] ctrl11_sq_stat;
wire [256:0] ctrl12_sq_stat;
wire [256:0] ctrl13_sq_stat;
wire [256:0] ctrl14_sq_stat;
wire [256:0] ctrl15_sq_stat;
wire [256:0] ctrl16_sq_stat;
wire [256:0] ctrl17_sq_stat;
wire [256:0] ctrl18_sq_stat;
wire [256:0] ctrl19_sq_stat;
wire [256:0] ctrl20_sq_stat;
wire [256:0] ctrl21_sq_stat;
wire [256:0] ctrl22_sq_stat;
wire [256:0] ctrl23_sq_stat;
wire [256:0] ctrl24_sq_stat;
wire [256:0] ctrl25_sq_stat;
wire [256:0] ctrl26_sq_stat;
wire [256:0] ctrl27_sq_stat;
wire [256:0] ctrl28_sq_stat;
wire [256:0] ctrl29_sq_stat;
wire [256:0] ctrl30_sq_stat;
wire [256:0] ctrl31_sq_stat;
wire [256:0] ctrl32_sq_stat;
wire [256:0] ctrl33_sq_stat;
wire [256:0] ctrl34_sq_stat;
wire [256:0] ctrl35_sq_stat;
wire [256:0] ctrl36_sq_stat;
wire [256:0] ctrl37_sq_stat;
wire [256:0] ctrl38_sq_stat;
wire [256:0] ctrl39_sq_stat;
wire [256:0] ctrl40_sq_stat;
wire [256:0] ctrl41_sq_stat;
wire [256:0] ctrl42_sq_stat;
wire [256:0] ctrl43_sq_stat;
wire [256:0] ctrl44_sq_stat;
wire [256:0] ctrl45_sq_stat;
wire [256:0] ctrl46_sq_stat;
wire [256:0] ctrl47_sq_stat;
wire [256:0] ctrl48_sq_stat;
wire [256:0] ctrl49_sq_stat;
wire [256:0] ctrl50_sq_stat;
wire [256:0] ctrl51_sq_stat;
wire [256:0] ctrl52_sq_stat;
wire [256:0] ctrl53_sq_stat;
wire [256:0] ctrl54_sq_stat;
wire [256:0] ctrl55_sq_stat;
wire [256:0] ctrl56_sq_stat;
wire [256:0] ctrl57_sq_stat;
wire [256:0] ctrl58_sq_stat;
wire [256:0] ctrl59_sq_stat;
wire [256:0] ctrl60_sq_stat;
wire [256:0] ctrl61_sq_stat;
wire [256:0] ctrl62_sq_stat;
wire [256:0] ctrl63_sq_stat;
wire [256:0] ctrl64_sq_stat;
wire [256:0] ctrl65_sq_stat;
wire [256:0] ctrl66_sq_stat;
wire [256:0] ctrl67_sq_stat;
wire [256:0] ctrl68_sq_stat;
wire [256:0] ctrl69_sq_stat;
wire [256:0] ctrl70_sq_stat;
wire [256:0] ctrl71_sq_stat;
wire [256:0] ctrl72_sq_stat;
wire [256:0] ctrl73_sq_stat;
wire [256:0] ctrl74_sq_stat;
wire [256:0] ctrl75_sq_stat;
wire [256:0] ctrl76_sq_stat;
wire [256:0] ctrl77_sq_stat;
wire [256:0] ctrl78_sq_stat;
wire [256:0] ctrl79_sq_stat;
wire [256:0] ctrl80_sq_stat;
wire [256:0] ctrl81_sq_stat;
wire [256:0] ctrl82_sq_stat;
wire [256:0] ctrl83_sq_stat;
wire [256:0] ctrl84_sq_stat;
wire [256:0] ctrl85_sq_stat;
wire [256:0] ctrl86_sq_stat;
wire [256:0] ctrl87_sq_stat;
wire [256:0] ctrl88_sq_stat;
wire [256:0] ctrl89_sq_stat;
wire [256:0] ctrl90_sq_stat;
wire [256:0] ctrl91_sq_stat;
wire [256:0] ctrl92_sq_stat;
wire [256:0] ctrl93_sq_stat;
wire [256:0] ctrl94_sq_stat;
wire [256:0] ctrl95_sq_stat;
wire [256:0] ctrl96_sq_stat;
wire [256:0] ctrl97_sq_stat;
wire [256:0] ctrl98_sq_stat;
wire [256:0] ctrl99_sq_stat;
wire [256:0] ctrl100_sq_stat;
wire [256:0] ctrl101_sq_stat;
wire [256:0] ctrl102_sq_stat;
wire [256:0] ctrl103_sq_stat;
wire [256:0] ctrl104_sq_stat;
wire [256:0] ctrl105_sq_stat;
wire [256:0] ctrl106_sq_stat;
wire [256:0] ctrl107_sq_stat;
wire [256:0] ctrl108_sq_stat;
wire [256:0] ctrl109_sq_stat;
wire [256:0] ctrl110_sq_stat;
wire [256:0] ctrl111_sq_stat;
wire [256:0] ctrl112_sq_stat;
wire [256:0] ctrl113_sq_stat;
wire [256:0] ctrl114_sq_stat;
wire [256:0] ctrl115_sq_stat;
wire [256:0] ctrl116_sq_stat;
wire [256:0] ctrl117_sq_stat;
wire [256:0] ctrl118_sq_stat;
wire [256:0] ctrl119_sq_stat;
wire [256:0] ctrl120_sq_stat;
wire [256:0] ctrl121_sq_stat;
wire [256:0] ctrl122_sq_stat;
wire [256:0] ctrl123_sq_stat;
wire [256:0] ctrl124_sq_stat;
wire [256:0] ctrl125_sq_stat;
wire [256:0] ctrl126_sq_stat;
wire [256:0] ctrl127_sq_stat;


reg  [256:0] sq_arb_req;
wire [256:0] next_sq_arb_req;
wire         sq_arb_gnt;
wire [8:0]   sq_arb_sel;

reg          sq_sel_start;
reg          sq_sel_start_d1;

reg  [15:0]  current_ctrl_id;
reg  [15:0]  next_ctrl_id;
reg  [15:0]  sel_ctrl_id;
reg  [23:0]  next_sq_id;
reg  [23:0]  current_sq_id;
reg  [23:0]  sel_rr_sq_id;
reg  [23:0]  grp0_rr_sq_id;
wire [23:0]  ctrl0_nxt_rr_sq_id;

reg  [23:0]  resp_sq_id;
reg  [16:0]  next_resp_abs_sq_size;
reg  [16:0]  resp_abs_sq_size;

reg  [15:0]  sel_wrr_sq_id;
reg  [2:0]   sel_ctrl_ams;
reg  [2:0]   grp0_ctrl_ams;
reg  [2:0]   grp1_ctrl_ams;
reg  [2:0]   grp2_ctrl_ams;
reg  [2:0]   grp3_ctrl_ams;
reg  [2:0]   grp4_ctrl_ams;
reg  [2:0]   grp5_ctrl_ams;
reg  [2:0]   grp6_ctrl_ams;
reg  [2:0]   grp7_ctrl_ams;


reg  [7:0]   sel_hi_wt;
reg  [7:0]   sel_med_wt;
reg  [7:0]   sel_low_wt;
reg  [2:0]   sel_ab;
reg  [7:0]   sel_ctrl_burst_max;
wire         sq_wrr_gnt;
wire [8:0]   sq_wrr_sel;
wire [1:0]   sq_wrr_class;
wire [7:0]   sq_wrr_rem_wt;


reg  [7:0]   burst_cnt;
reg  [1:0]   sel_burst_class;
reg  [7:0]   sel_rem_wt;
wire [7:0]   burst_cap;




wire [7:0]   sel_ab_cnt = (sel_ab == 3'b111) ? 8'hFF : (8'd1 << sel_ab);





wire [7:0]   per_sq_cap = (sel_burst_class==2'd0) ? sel_ab_cnt :
                          (sel_ab_cnt < sel_rem_wt)  ? sel_ab_cnt : sel_rem_wt;

wire [7:0]   sel_ctrl_burst_max_g = (sel_ctrl_burst_max == 8'd0) ? 8'hFF : sel_ctrl_burst_max;
wire [7:0]   wrr_burst_cap = (sel_ctrl_burst_max_g < per_sq_cap) ? sel_ctrl_burst_max_g : per_sq_cap;

wire [7:0]   rr_burst_cap  = (sel_ctrl_burst_max_g < sel_ab_cnt) ? sel_ctrl_burst_max_g : sel_ab_cnt;
assign burst_cap = (sel_ctrl_ams==3'h1) ? wrr_burst_cap : rr_burst_cap;

reg          sel_sq_is_contiguous;
reg          grp0_sq_is_contiguous;
reg          grp1_sq_is_contiguous;
reg          grp2_sq_is_contiguous;
reg          grp3_sq_is_contiguous;
reg          grp4_sq_is_contiguous;
reg          grp5_sq_is_contiguous;
reg          grp6_sq_is_contiguous;
reg          grp7_sq_is_contiguous;
reg          grp8_sq_is_contiguous;
reg          grp9_sq_is_contiguous;
reg          grp10_sq_is_contiguous;
reg          grp11_sq_is_contiguous;
reg          grp12_sq_is_contiguous;
reg          grp13_sq_is_contiguous;
reg          grp14_sq_is_contiguous;
reg          grp15_sq_is_contiguous;
reg          grp16_sq_is_contiguous;
reg          grp17_sq_is_contiguous;
reg          grp18_sq_is_contiguous;
reg          grp19_sq_is_contiguous;
reg          grp20_sq_is_contiguous;
reg          grp21_sq_is_contiguous;
reg          grp22_sq_is_contiguous;
reg          grp23_sq_is_contiguous;



reg  [63:0]  sel_sq_base_addr;
reg  [63:0]  grp0_sq_base_addr;
reg  [63:0]  grp1_sq_base_addr;
reg  [63:0]  grp2_sq_base_addr;
reg  [63:0]  grp3_sq_base_addr;
reg  [63:0]  grp4_sq_base_addr;
reg  [63:0]  grp5_sq_base_addr;
reg  [63:0]  grp6_sq_base_addr;
reg  [63:0]  grp7_sq_base_addr;
reg  [63:0]  grp8_sq_base_addr;
reg  [63:0]  grp9_sq_base_addr;
reg  [63:0]  grp10_sq_base_addr;
reg  [63:0]  grp11_sq_base_addr;
reg  [63:0]  grp12_sq_base_addr;
reg  [63:0]  grp13_sq_base_addr;
reg  [63:0]  grp14_sq_base_addr;
reg  [63:0]  grp15_sq_base_addr;
reg  [63:0]  grp16_sq_base_addr;
reg  [63:0]  grp17_sq_base_addr;
reg  [63:0]  grp18_sq_base_addr;
reg  [63:0]  grp19_sq_base_addr;
reg  [63:0]  grp20_sq_base_addr;
reg  [63:0]  grp21_sq_base_addr;
reg  [63:0]  grp22_sq_base_addr;
reg  [63:0]  grp23_sq_base_addr;


reg  [15:0]  sel_sq_head_ptr;
reg  [15:0]  grp0_sq_head_ptr;
reg  [15:0]  grp1_sq_head_ptr;
reg  [15:0]  grp2_sq_head_ptr;
reg  [15:0]  grp3_sq_head_ptr;
reg  [15:0]  grp4_sq_head_ptr;
reg  [15:0]  grp5_sq_head_ptr;
reg  [15:0]  grp6_sq_head_ptr;
reg  [15:0]  grp7_sq_head_ptr;
reg  [15:0]  grp8_sq_head_ptr;
reg  [15:0]  grp9_sq_head_ptr;
reg  [15:0]  grp10_sq_head_ptr;
reg  [15:0]  grp11_sq_head_ptr;
reg  [15:0]  grp12_sq_head_ptr;
reg  [15:0]  grp13_sq_head_ptr;
reg  [15:0]  grp14_sq_head_ptr;
reg  [15:0]  grp15_sq_head_ptr;
reg  [15:0]  grp16_sq_head_ptr;
reg  [15:0]  grp17_sq_head_ptr;
reg  [15:0]  grp18_sq_head_ptr;
reg  [15:0]  grp19_sq_head_ptr;
reg  [15:0]  grp20_sq_head_ptr;
reg  [15:0]  grp21_sq_head_ptr;
reg  [15:0]  grp22_sq_head_ptr;
reg  [15:0]  grp23_sq_head_ptr;


reg          sel_port_id;
reg          grp0_port_id;
reg          grp1_port_id;
reg          grp2_port_id;
reg          grp3_port_id;
reg          grp4_port_id;
reg          grp5_port_id;
reg          grp6_port_id;
reg          grp7_port_id;
reg          grp8_port_id;
reg          grp9_port_id;
reg          grp10_port_id;
reg          grp11_port_id;
reg          grp12_port_id;
reg          grp13_port_id;
reg          grp14_port_id;
reg          grp15_port_id;
reg          grp16_port_id;
reg          grp17_port_id;
reg          grp18_port_id;
reg          grp19_port_id;
reg          grp20_port_id;
reg          grp21_port_id;
reg          grp22_port_id;
reg          grp23_port_id;


reg  [15:0]  sel_cq_id;
reg  [15:0]  grp0_cq_id;
reg  [15:0]  grp1_cq_id;
reg  [15:0]  grp2_cq_id;
reg  [15:0]  grp3_cq_id;
reg  [15:0]  grp4_cq_id;
reg  [15:0]  grp5_cq_id;
reg  [15:0]  grp6_cq_id;
reg  [15:0]  grp7_cq_id;
reg  [15:0]  grp8_cq_id;
reg  [15:0]  grp9_cq_id;
reg  [15:0]  grp10_cq_id;
reg  [15:0]  grp11_cq_id;
reg  [15:0]  grp12_cq_id;
reg  [15:0]  grp13_cq_id;
reg  [15:0]  grp14_cq_id;
reg  [15:0]  grp15_cq_id;
reg  [15:0]  grp16_cq_id;
reg  [15:0]  grp17_cq_id;
reg  [15:0]  grp18_cq_id;
reg  [15:0]  grp19_cq_id;
reg  [15:0]  grp20_cq_id;
reg  [15:0]  grp21_cq_id;
reg  [15:0]  grp22_cq_id;
reg  [15:0]  grp23_cq_id;


reg  [16:0]  admin_current_stride[127:0];
wire [16:0]  next_admin_current_stride[127:0];
reg  [16:0]  io_current_stride[255:0];
wire [16:0]  next_io_current_stride[255:0];
reg  [16:0]  sel_current_stride;
reg  [16:0]  grp0_current_stride;
reg  [16:0]  grp1_current_stride;
reg  [16:0]  grp2_current_stride;
reg  [16:0]  grp3_current_stride;
reg  [16:0]  grp4_current_stride;
reg  [16:0]  grp5_current_stride;
reg  [16:0]  grp6_current_stride;
reg  [16:0]  grp7_current_stride;
reg  [16:0]  grp8_current_stride;
reg  [16:0]  grp9_current_stride;
reg  [16:0]  grp10_current_stride;
reg  [16:0]  grp11_current_stride;
reg  [16:0]  grp12_current_stride;
reg  [16:0]  grp13_current_stride;
reg  [16:0]  grp14_current_stride;
reg  [16:0]  grp15_current_stride;
reg  [16:0]  grp16_current_stride;
reg  [16:0]  grp17_current_stride;
reg  [16:0]  grp18_current_stride;
reg  [16:0]  grp19_current_stride;
reg  [16:0]  grp20_current_stride;
reg  [16:0]  grp21_current_stride;
reg  [16:0]  grp22_current_stride;
reg  [16:0]  grp23_current_stride;


reg  [15:0]  sel_sq_size;
reg  [15:0]  grp0_sq_size;
reg  [15:0]  grp1_sq_size;
reg  [15:0]  grp2_sq_size;
reg  [15:0]  grp3_sq_size;
reg  [15:0]  grp4_sq_size;
reg  [15:0]  grp5_sq_size;
reg  [15:0]  grp6_sq_size;
reg  [15:0]  grp7_sq_size;
reg  [15:0]  grp8_sq_size;
reg  [15:0]  grp9_sq_size;
reg  [15:0]  grp10_sq_size;
reg  [15:0]  grp11_sq_size;
reg  [15:0]  grp12_sq_size;
reg  [15:0]  grp13_sq_size;
reg  [15:0]  grp14_sq_size;
reg  [15:0]  grp15_sq_size;
reg  [15:0]  grp16_sq_size;
reg  [15:0]  grp17_sq_size;
reg  [15:0]  grp18_sq_size;
reg  [15:0]  grp19_sq_size;
reg  [15:0]  grp20_sq_size;
reg  [15:0]  grp21_sq_size;
reg  [15:0]  grp22_sq_size;
reg  [15:0]  grp23_sq_size;


reg  [27:0]  sel_mps_size;
reg  [3:0]   sel_max_mps;
reg  [3:0]   grp0_max_mps;
reg  [3:0]   grp1_max_mps;
reg  [3:0]   grp2_max_mps;
reg  [3:0]   grp3_max_mps;
reg  [3:0]   grp4_max_mps;
reg  [3:0]   grp5_max_mps;
reg  [3:0]   grp6_max_mps;
reg  [3:0]   grp7_max_mps;
reg  [16:0]  sel_max_mps_strides;

reg  [22:0]  admin_current_prp_ptr_number[127:0];
wire [22:0]  next_admin_current_prp_ptr_number[127:0];
reg  [22:0]  io_current_prp_ptr_number[255:0];
wire [22:0]  next_io_current_prp_ptr_number[255:0];
reg  [22:0]  sel_current_prp_ptr_number;
reg  [22:0]  grp0_current_prp_ptr_number;
reg  [22:0]  grp1_current_prp_ptr_number;
reg  [22:0]  grp2_current_prp_ptr_number;
reg  [22:0]  grp3_current_prp_ptr_number;
reg  [22:0]  grp4_current_prp_ptr_number;
reg  [22:0]  grp5_current_prp_ptr_number;
reg  [22:0]  grp6_current_prp_ptr_number;
reg  [22:0]  grp7_current_prp_ptr_number;
reg  [22:0]  grp8_current_prp_ptr_number;
reg  [22:0]  grp9_current_prp_ptr_number;
reg  [22:0]  grp10_current_prp_ptr_number;
reg  [22:0]  grp11_current_prp_ptr_number;
reg  [22:0]  grp12_current_prp_ptr_number;
reg  [22:0]  grp13_current_prp_ptr_number;
reg  [22:0]  grp14_current_prp_ptr_number;
reg  [22:0]  grp15_current_prp_ptr_number;
reg  [22:0]  grp16_current_prp_ptr_number;
reg  [22:0]  grp17_current_prp_ptr_number;
reg  [22:0]  grp18_current_prp_ptr_number;
reg  [22:0]  grp19_current_prp_ptr_number;
reg  [22:0]  grp20_current_prp_ptr_number;
reg  [22:0]  grp21_current_prp_ptr_number;
reg  [22:0]  grp22_current_prp_ptr_number;
reg  [22:0]  grp23_current_prp_ptr_number;
reg  [22:0]  grp24_current_prp_ptr_number;
reg  [22:0]  grp25_current_prp_ptr_number;
reg  [22:0]  grp26_current_prp_ptr_number;
reg  [22:0]  grp27_current_prp_ptr_number;
reg  [22:0]  grp28_current_prp_ptr_number;
reg  [22:0]  grp29_current_prp_ptr_number;
reg  [22:0]  grp30_current_prp_ptr_number;
reg  [22:0]  grp31_current_prp_ptr_number;

reg  [16:0]  admin_current_fetch_cnt[127:0];
wire [16:0]  next_admin_current_fetch_cnt[127:0];
reg  [16:0]  io_current_fetch_cnt[255:0];
wire [16:0]  next_io_current_fetch_cnt[255:0];
reg  [16:0]  sel_current_fetch_cnt;
reg  [16:0]  grp0_current_fetch_cnt;
reg  [16:0]  grp1_current_fetch_cnt;
reg  [16:0]  grp2_current_fetch_cnt;
reg  [16:0]  grp3_current_fetch_cnt;
reg  [16:0]  grp4_current_fetch_cnt;
reg  [16:0]  grp5_current_fetch_cnt;
reg  [16:0]  grp6_current_fetch_cnt;
reg  [16:0]  grp7_current_fetch_cnt;
reg  [16:0]  grp8_current_fetch_cnt;
reg  [16:0]  grp9_current_fetch_cnt;
reg  [16:0]  grp10_current_fetch_cnt;
reg  [16:0]  grp11_current_fetch_cnt;
reg  [16:0]  grp12_current_fetch_cnt;
reg  [16:0]  grp13_current_fetch_cnt;
reg  [16:0]  grp14_current_fetch_cnt;
reg  [16:0]  grp15_current_fetch_cnt;
reg  [16:0]  grp16_current_fetch_cnt;
reg  [16:0]  grp17_current_fetch_cnt;
reg  [16:0]  grp18_current_fetch_cnt;
reg  [16:0]  grp19_current_fetch_cnt;
reg  [16:0]  grp20_current_fetch_cnt;
reg  [16:0]  grp21_current_fetch_cnt;
reg  [16:0]  grp22_current_fetch_cnt;
reg  [16:0]  grp23_current_fetch_cnt;


reg  [63:0]  admin_prp_sq_base_addr[127:0];
wire [63:0]  next_admin_prp_sq_base_addr[127:0];
reg  [63:0]  io_prp_sq_base_addr[255:0];
wire [63:0]  next_io_prp_sq_base_addr[255:0];
reg  [63:0]  sel_prp_sq_base_addr;
reg  [63:0]  grp0_prp_sq_base_addr;
reg  [63:0]  grp1_prp_sq_base_addr;
reg  [63:0]  grp2_prp_sq_base_addr;
reg  [63:0]  grp3_prp_sq_base_addr;
reg  [63:0]  grp4_prp_sq_base_addr;
reg  [63:0]  grp5_prp_sq_base_addr;
reg  [63:0]  grp6_prp_sq_base_addr;
reg  [63:0]  grp7_prp_sq_base_addr;
reg  [63:0]  grp8_prp_sq_base_addr;
reg  [63:0]  grp9_prp_sq_base_addr;
reg  [63:0]  grp10_prp_sq_base_addr;
reg  [63:0]  grp11_prp_sq_base_addr;
reg  [63:0]  grp12_prp_sq_base_addr;
reg  [63:0]  grp13_prp_sq_base_addr;
reg  [63:0]  grp14_prp_sq_base_addr;
reg  [63:0]  grp15_prp_sq_base_addr;
reg  [63:0]  grp16_prp_sq_base_addr;
reg  [63:0]  grp17_prp_sq_base_addr;
reg  [63:0]  grp18_prp_sq_base_addr;
reg  [63:0]  grp19_prp_sq_base_addr;
reg  [63:0]  grp20_prp_sq_base_addr;
reg  [63:0]  grp21_prp_sq_base_addr;
reg  [63:0]  grp22_prp_sq_base_addr;
reg  [63:0]  grp23_prp_sq_base_addr;
reg  [63:0]  grp24_prp_sq_base_addr;
reg  [63:0]  grp25_prp_sq_base_addr;
reg  [63:0]  grp26_prp_sq_base_addr;
reg  [63:0]  grp27_prp_sq_base_addr;
reg  [63:0]  grp28_prp_sq_base_addr;
reg  [63:0]  grp29_prp_sq_base_addr;
reg  [63:0]  grp30_prp_sq_base_addr;
reg  [63:0]  grp31_prp_sq_base_addr;


reg          next_sq_rd_req;
reg          sq_rd_req;
wire [5:0]   next_sq_resv_push;
reg  [5:0]   sq_resv_push;
reg  [64:0]  next_sq_rd_addr;
reg  [63:0]  sq_rd_addr;
reg  [9:0]   next_sq_rd_size;
reg  [9:0]   sq_rd_size;
reg  [19:0]  next_sq_rd_reqid;
reg  [19:0]  sq_rd_reqid;
reg  [9:0]   next_sq_rd_aruser;
reg  [9:0]   sq_rd_aruser;
wire [1:0]   sq_rd_resp;
wire [511:0] sq_rd_data;
reg  [511:0] sq_rd_data_d;
reg  [1:0]   sq_rd_resp_d;
wire         sq_rd_avail;
reg          sq_rd_ready;
reg          next_sq_rd_ready;
wire [19:0]  sq_rd_respid;


reg  [17:0]  next_stride;
reg  [16:0]  current_stride;
reg  [22:0]  next_prp_ptr_number;
reg  [22:0]  current_prp_ptr_number;
wire [255:0] io_sq_no_empty;
wire [127:0] admin_sq_no_empty;
reg          incr_req_sq_head_ptr;



wire [7:0] sel_sq_io_idx = current_sq_id[7:0] - 8'd128;
wire sel_sq_not_empty = (current_sq_id < 24'd128) ? admin_sq_no_empty[current_sq_id[6:0]]
                                                  : io_sq_no_empty[sel_sq_io_idx];
wire sel_sq_valid_id = (current_sq_id < 24'd384);
wire [15:0] sel_sq_tail_ptr = (current_sq_id < 24'd128) ? admin_sq_tail_ptr[current_sq_id[6:0]]
                                                         : io_sq_tail_ptr[sel_sq_io_idx];
wire sel_sq_enable = (current_sq_id < 24'd128) ? admin_sq_enable[current_sq_id[6:0]]
                                               : io_sq_enable[sel_sq_io_idx];



wire [15:0] sel_sq_size_chk = (current_sq_id < 24'd128) ? admin_sq_size[current_sq_id[6:0]]
                                                         : io_sq_size[sel_sq_io_idx];
wire [16:0] sel_abs_sq_size_chk = {1'b0, sel_sq_size_chk} + 1'b1;
reg          incr_resp_sq_head_ptr;
reg  [15:0]  req_sq_head_ptr_admin[127:0];
wire [15:0]  next_req_sq_head_ptr_admin[127:0];
reg  [15:0]  req_sq_head_ptr_io[255:0];
wire [15:0]  next_req_sq_head_ptr_io[255:0];
reg  [15:0]  admin_sq_head_ptr[127:0];
wire [15:0]  next_admin_sq_head_ptr[127:0];
reg  [15:0]  io_sq_head_ptr[255:0];
wire [15:0]  next_io_sq_head_ptr[255:0];

wire [16:0]  sel_abs_sq_size;
reg  [16:0]  next_fetch_cnt;
reg  [16:0]  current_fetch_cnt;
reg          update_stride;

reg          next_resp_state;
reg          current_resp_state;

wire [2:0]   resv_queue_pos;
wire [7:0]   resv_queue_sts;

reg          err_rd_sq;
reg          err_rd_sq_sticky;
reg          err_inv_sq_tail;

reg          next_sq_cmd_buf_push;
reg          sq_cmd_buf_push;
reg  [5:0]   next_sq_cmd_buf_push_seg;
reg  [5:0]   sq_cmd_buf_push_seg;
reg          sq_cmd_buf_seg_consumed;
wire [5:0]   sq_cmd_buf_aval_seg_num;
wire [6:0]   sq_cmd_buf_aval_seg;
reg          sq_cmd_buf_pop;
reg  [5:0]   sq_cmd_buf_pop_seg;
wire         sq_cmd_buf_full;
wire [73:0]  next_sq_cmd_buf_data_in;
reg  [73:0]  sq_cmd_buf_data_in;
wire [73:0]  sq_cmd_buf_data_out;

reg  [73:0]  next_prepare_sq_cmd_buf_data;
reg  [73:0]  prepare_sq_cmd_buf_data;

reg          next_sq_fetch_cmd_val;
reg          sq_fetch_cmd_val;
wire         sq_fetch_cmd_ack;
wire [572:0] sq_fetch_cmd;

wire         sel_inv_sq_tail_ptr;
wire         sel_stop_fetch_sq_en;


assign ctrln_have_cmd[0]   = (| (ctrln_sq_map[0] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[0] & admin_sq_enable[0]);
assign ctrln_have_cmd[1]   = (| (ctrln_sq_map[1] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[1] & admin_sq_enable[1]);
assign ctrln_have_cmd[2]   = (| (ctrln_sq_map[2] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[2] & admin_sq_enable[2]);
assign ctrln_have_cmd[3]   = (| (ctrln_sq_map[3] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[3] & admin_sq_enable[3]);
assign ctrln_have_cmd[4]   = (| (ctrln_sq_map[4] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[4] & admin_sq_enable[4]);
assign ctrln_have_cmd[5]   = (| (ctrln_sq_map[5] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[5] & admin_sq_enable[5]);
assign ctrln_have_cmd[6]   = (| (ctrln_sq_map[6] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[6] & admin_sq_enable[6]);
assign ctrln_have_cmd[7]   = (| (ctrln_sq_map[7] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[7] & admin_sq_enable[7]);
assign ctrln_have_cmd[8]   = (| (ctrln_sq_map[8] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[8] & admin_sq_enable[8]);
assign ctrln_have_cmd[9]   = (| (ctrln_sq_map[9] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[9] & admin_sq_enable[9]);
assign ctrln_have_cmd[10]  = (| (ctrln_sq_map[10] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[10] & admin_sq_enable[10]);
assign ctrln_have_cmd[11]  = (| (ctrln_sq_map[11] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[11] & admin_sq_enable[11]);
assign ctrln_have_cmd[12]  = (| (ctrln_sq_map[12] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[12] & admin_sq_enable[12]);
assign ctrln_have_cmd[13]  = (| (ctrln_sq_map[13] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[13] & admin_sq_enable[13]);
assign ctrln_have_cmd[14]  = (| (ctrln_sq_map[14] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[14] & admin_sq_enable[14]);
assign ctrln_have_cmd[15]  = (| (ctrln_sq_map[15] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[15] & admin_sq_enable[15]);
assign ctrln_have_cmd[16]  = (| (ctrln_sq_map[16] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[16] & admin_sq_enable[16]);
assign ctrln_have_cmd[17]  = (| (ctrln_sq_map[17] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[17] & admin_sq_enable[17]);
assign ctrln_have_cmd[18]  = (| (ctrln_sq_map[18] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[18] & admin_sq_enable[18]);
assign ctrln_have_cmd[19]  = (| (ctrln_sq_map[19] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[19] & admin_sq_enable[19]);
assign ctrln_have_cmd[20]  = (| (ctrln_sq_map[20] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[20] & admin_sq_enable[20]);
assign ctrln_have_cmd[21]  = (| (ctrln_sq_map[21] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[21] & admin_sq_enable[21]);
assign ctrln_have_cmd[22]  = (| (ctrln_sq_map[22] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[22] & admin_sq_enable[22]);
assign ctrln_have_cmd[23]  = (| (ctrln_sq_map[23] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[23] & admin_sq_enable[23]);
assign ctrln_have_cmd[24]  = (| (ctrln_sq_map[24] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[24] & admin_sq_enable[24]);
assign ctrln_have_cmd[25]  = (| (ctrln_sq_map[25] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[25] & admin_sq_enable[25]);
assign ctrln_have_cmd[26]  = (| (ctrln_sq_map[26] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[26] & admin_sq_enable[26]);
assign ctrln_have_cmd[27]  = (| (ctrln_sq_map[27] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[27] & admin_sq_enable[27]);
assign ctrln_have_cmd[28]  = (| (ctrln_sq_map[28] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[28] & admin_sq_enable[28]);
assign ctrln_have_cmd[29]  = (| (ctrln_sq_map[29] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[29] & admin_sq_enable[29]);
assign ctrln_have_cmd[30]  = (| (ctrln_sq_map[30] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[30] & admin_sq_enable[30]);
assign ctrln_have_cmd[31]  = (| (ctrln_sq_map[31] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[31] & admin_sq_enable[31]);
assign ctrln_have_cmd[32]  = (| (ctrln_sq_map[32] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[32] & admin_sq_enable[32]);
assign ctrln_have_cmd[33]  = (| (ctrln_sq_map[33] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[33] & admin_sq_enable[33]);
assign ctrln_have_cmd[34]  = (| (ctrln_sq_map[34] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[34] & admin_sq_enable[34]);
assign ctrln_have_cmd[35]  = (| (ctrln_sq_map[35] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[35] & admin_sq_enable[35]);
assign ctrln_have_cmd[36]  = (| (ctrln_sq_map[36] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[36] & admin_sq_enable[36]);
assign ctrln_have_cmd[37]  = (| (ctrln_sq_map[37] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[37] & admin_sq_enable[37]);
assign ctrln_have_cmd[38]  = (| (ctrln_sq_map[38] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[38] & admin_sq_enable[38]);
assign ctrln_have_cmd[39]  = (| (ctrln_sq_map[39] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[39] & admin_sq_enable[39]);
assign ctrln_have_cmd[40]  = (| (ctrln_sq_map[40] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[40] & admin_sq_enable[40]);
assign ctrln_have_cmd[41]  = (| (ctrln_sq_map[41] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[41] & admin_sq_enable[41]);
assign ctrln_have_cmd[42]  = (| (ctrln_sq_map[42] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[42] & admin_sq_enable[42]);
assign ctrln_have_cmd[43]  = (| (ctrln_sq_map[43] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[43] & admin_sq_enable[43]);
assign ctrln_have_cmd[44]  = (| (ctrln_sq_map[44] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[44] & admin_sq_enable[44]);
assign ctrln_have_cmd[45]  = (| (ctrln_sq_map[45] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[45] & admin_sq_enable[45]);
assign ctrln_have_cmd[46]  = (| (ctrln_sq_map[46] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[46] & admin_sq_enable[46]);
assign ctrln_have_cmd[47]  = (| (ctrln_sq_map[47] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[47] & admin_sq_enable[47]);
assign ctrln_have_cmd[48]  = (| (ctrln_sq_map[48] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[48] & admin_sq_enable[48]);
assign ctrln_have_cmd[49]  = (| (ctrln_sq_map[49] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[49] & admin_sq_enable[49]);
assign ctrln_have_cmd[50]  = (| (ctrln_sq_map[50] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[50] & admin_sq_enable[50]);
assign ctrln_have_cmd[51]  = (| (ctrln_sq_map[51] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[51] & admin_sq_enable[51]);
assign ctrln_have_cmd[52]  = (| (ctrln_sq_map[52] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[52] & admin_sq_enable[52]);
assign ctrln_have_cmd[53]  = (| (ctrln_sq_map[53] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[53] & admin_sq_enable[53]);
assign ctrln_have_cmd[54]  = (| (ctrln_sq_map[54] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[54] & admin_sq_enable[54]);
assign ctrln_have_cmd[55]  = (| (ctrln_sq_map[55] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[55] & admin_sq_enable[55]);
assign ctrln_have_cmd[56]  = (| (ctrln_sq_map[56] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[56] & admin_sq_enable[56]);
assign ctrln_have_cmd[57]  = (| (ctrln_sq_map[57] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[57] & admin_sq_enable[57]);
assign ctrln_have_cmd[58]  = (| (ctrln_sq_map[58] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[58] & admin_sq_enable[58]);
assign ctrln_have_cmd[59]  = (| (ctrln_sq_map[59] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[59] & admin_sq_enable[59]);
assign ctrln_have_cmd[60]  = (| (ctrln_sq_map[60] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[60] & admin_sq_enable[60]);
assign ctrln_have_cmd[61]  = (| (ctrln_sq_map[61] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[61] & admin_sq_enable[61]);
assign ctrln_have_cmd[62]  = (| (ctrln_sq_map[62] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[62] & admin_sq_enable[62]);
assign ctrln_have_cmd[63]  = (| (ctrln_sq_map[63] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[63] & admin_sq_enable[63]);
assign ctrln_have_cmd[64]  = (| (ctrln_sq_map[64] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[64] & admin_sq_enable[64]);
assign ctrln_have_cmd[65]  = (| (ctrln_sq_map[65] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[65] & admin_sq_enable[65]);
assign ctrln_have_cmd[66]  = (| (ctrln_sq_map[66] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[66] & admin_sq_enable[66]);
assign ctrln_have_cmd[67]  = (| (ctrln_sq_map[67] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[67] & admin_sq_enable[67]);
assign ctrln_have_cmd[68]  = (| (ctrln_sq_map[68] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[68] & admin_sq_enable[68]);
assign ctrln_have_cmd[69]  = (| (ctrln_sq_map[69] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[69] & admin_sq_enable[69]);
assign ctrln_have_cmd[70]  = (| (ctrln_sq_map[70] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[70] & admin_sq_enable[70]);
assign ctrln_have_cmd[71]  = (| (ctrln_sq_map[71] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[71] & admin_sq_enable[71]);
assign ctrln_have_cmd[72]  = (| (ctrln_sq_map[72] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[72] & admin_sq_enable[72]);
assign ctrln_have_cmd[73]  = (| (ctrln_sq_map[73] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[73] & admin_sq_enable[73]);
assign ctrln_have_cmd[74]  = (| (ctrln_sq_map[74] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[74] & admin_sq_enable[74]);
assign ctrln_have_cmd[75]  = (| (ctrln_sq_map[75] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[75] & admin_sq_enable[75]);
assign ctrln_have_cmd[76]  = (| (ctrln_sq_map[76] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[76] & admin_sq_enable[76]);
assign ctrln_have_cmd[77]  = (| (ctrln_sq_map[77] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[77] & admin_sq_enable[77]);
assign ctrln_have_cmd[78]  = (| (ctrln_sq_map[78] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[78] & admin_sq_enable[78]);
assign ctrln_have_cmd[79]  = (| (ctrln_sq_map[79] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[79] & admin_sq_enable[79]);
assign ctrln_have_cmd[80]  = (| (ctrln_sq_map[80] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[80] & admin_sq_enable[80]);
assign ctrln_have_cmd[81]  = (| (ctrln_sq_map[81] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[81] & admin_sq_enable[81]);
assign ctrln_have_cmd[82]  = (| (ctrln_sq_map[82] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[82] & admin_sq_enable[82]);
assign ctrln_have_cmd[83]  = (| (ctrln_sq_map[83] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[83] & admin_sq_enable[83]);
assign ctrln_have_cmd[84]  = (| (ctrln_sq_map[84] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[84] & admin_sq_enable[84]);
assign ctrln_have_cmd[85]  = (| (ctrln_sq_map[85] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[85] & admin_sq_enable[85]);
assign ctrln_have_cmd[86]  = (| (ctrln_sq_map[86] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[86] & admin_sq_enable[86]);
assign ctrln_have_cmd[87]  = (| (ctrln_sq_map[87] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[87] & admin_sq_enable[87]);
assign ctrln_have_cmd[88]  = (| (ctrln_sq_map[88] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[88] & admin_sq_enable[88]);
assign ctrln_have_cmd[89]  = (| (ctrln_sq_map[89] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[89] & admin_sq_enable[89]);
assign ctrln_have_cmd[90]  = (| (ctrln_sq_map[90] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[90] & admin_sq_enable[90]);
assign ctrln_have_cmd[91]  = (| (ctrln_sq_map[91] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[91] & admin_sq_enable[91]);
assign ctrln_have_cmd[92]  = (| (ctrln_sq_map[92] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[92] & admin_sq_enable[92]);
assign ctrln_have_cmd[93]  = (| (ctrln_sq_map[93] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[93] & admin_sq_enable[93]);
assign ctrln_have_cmd[94]  = (| (ctrln_sq_map[94] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[94] & admin_sq_enable[94]);
assign ctrln_have_cmd[95]  = (| (ctrln_sq_map[95] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[95] & admin_sq_enable[95]);
assign ctrln_have_cmd[96]  = (| (ctrln_sq_map[96] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[96] & admin_sq_enable[96]);
assign ctrln_have_cmd[97]  = (| (ctrln_sq_map[97] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[97] & admin_sq_enable[97]);
assign ctrln_have_cmd[98]  = (| (ctrln_sq_map[98] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[98] & admin_sq_enable[98]);
assign ctrln_have_cmd[99]  = (| (ctrln_sq_map[99] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[99] & admin_sq_enable[99]);
assign ctrln_have_cmd[100] = (| (ctrln_sq_map[100] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[100] & admin_sq_enable[100]);
assign ctrln_have_cmd[101] = (| (ctrln_sq_map[101] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[101] & admin_sq_enable[101]);
assign ctrln_have_cmd[102] = (| (ctrln_sq_map[102] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[102] & admin_sq_enable[102]);
assign ctrln_have_cmd[103] = (| (ctrln_sq_map[103] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[103] & admin_sq_enable[103]);
assign ctrln_have_cmd[104] = (| (ctrln_sq_map[104] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[104] & admin_sq_enable[104]);
assign ctrln_have_cmd[105] = (| (ctrln_sq_map[105] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[105] & admin_sq_enable[105]);
assign ctrln_have_cmd[106] = (| (ctrln_sq_map[106] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[106] & admin_sq_enable[106]);
assign ctrln_have_cmd[107] = (| (ctrln_sq_map[107] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[107] & admin_sq_enable[107]);
assign ctrln_have_cmd[108] = (| (ctrln_sq_map[108] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[108] & admin_sq_enable[108]);
assign ctrln_have_cmd[109] = (| (ctrln_sq_map[109] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[109] & admin_sq_enable[109]);
assign ctrln_have_cmd[110] = (| (ctrln_sq_map[110] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[110] & admin_sq_enable[110]);
assign ctrln_have_cmd[111] = (| (ctrln_sq_map[111] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[111] & admin_sq_enable[111]);
assign ctrln_have_cmd[112] = (| (ctrln_sq_map[112] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[112] & admin_sq_enable[112]);
assign ctrln_have_cmd[113] = (| (ctrln_sq_map[113] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[113] & admin_sq_enable[113]);
assign ctrln_have_cmd[114] = (| (ctrln_sq_map[114] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[114] & admin_sq_enable[114]);
assign ctrln_have_cmd[115] = (| (ctrln_sq_map[115] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[115] & admin_sq_enable[115]);
assign ctrln_have_cmd[116] = (| (ctrln_sq_map[116] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[116] & admin_sq_enable[116]);
assign ctrln_have_cmd[117] = (| (ctrln_sq_map[117] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[117] & admin_sq_enable[117]);
assign ctrln_have_cmd[118] = (| (ctrln_sq_map[118] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[118] & admin_sq_enable[118]);
assign ctrln_have_cmd[119] = (| (ctrln_sq_map[119] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[119] & admin_sq_enable[119]);
assign ctrln_have_cmd[120] = (| (ctrln_sq_map[120] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[120] & admin_sq_enable[120]);
assign ctrln_have_cmd[121] = (| (ctrln_sq_map[121] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[121] & admin_sq_enable[121]);
assign ctrln_have_cmd[122] = (| (ctrln_sq_map[122] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[122] & admin_sq_enable[122]);
assign ctrln_have_cmd[123] = (| (ctrln_sq_map[123] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[123] & admin_sq_enable[123]);
assign ctrln_have_cmd[124] = (| (ctrln_sq_map[124] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[124] & admin_sq_enable[124]);
assign ctrln_have_cmd[125] = (| (ctrln_sq_map[125] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[125] & admin_sq_enable[125]);
assign ctrln_have_cmd[126] = (| (ctrln_sq_map[126] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[126] & admin_sq_enable[126]);
assign ctrln_have_cmd[127] = (| (ctrln_sq_map[127] & io_sq_no_empty & io_sq_enable)) | (admin_sq_no_empty[127] & admin_sq_enable[127]);


genvar i;
generate
  for(i = 0; i < 128; i = i + 1) begin : ctrln_req
    assign next_ctrln_arb_req[i] = !(ctrln_arb_req[i] & ctrln_arb_gnt) & (ctrln_have_cmd[i] & (current_fetch_state==`SQ_FETCH_IDLE));

    always @(posedge clk or negedge rst_n) begin
      if(~rst_n)
        ctrln_arb_req[i] <= 1'b0;
      else if((ctrln_arb_req[i] & ctrln_arb_gnt) | (ctrln_have_cmd[i] & (current_fetch_state==`SQ_FETCH_IDLE)))
        ctrln_arb_req[i] <= next_ctrln_arb_req[i];
      else
        ctrln_arb_req[i] <= ctrln_arb_req[i];
    end

  end
endgenerate

wire nvmc_arb_req_0_0 = ctrln_arb_req[0];
wire nvmc_arb_req_1_0 = ctrln_arb_req[1];
wire nvmc_arb_req_2_0 = ctrln_arb_req[2];
wire nvmc_arb_req_3_0 = ctrln_arb_req[3];
wire nvmc_arb_req_4_0 = ctrln_arb_req[4];
wire nvmc_arb_req_5_0 = ctrln_arb_req[5];
wire nvmc_arb_req_6_0 = ctrln_arb_req[6];
wire nvmc_arb_req_7_0 = ctrln_arb_req[7];
wire nvmc_arb_req_8_0 = ctrln_arb_req[8];
wire nvmc_arb_req_9_0 = ctrln_arb_req[9];
wire nvmc_arb_req_10_0 = ctrln_arb_req[10];
wire nvmc_arb_req_11_0 = ctrln_arb_req[11];
wire nvmc_arb_req_12_0 = ctrln_arb_req[12];
wire nvmc_arb_req_13_0 = ctrln_arb_req[13];
wire nvmc_arb_req_14_0 = ctrln_arb_req[14];
wire nvmc_arb_req_15_0 = ctrln_arb_req[15];
wire nvmc_arb_req_16_0 = ctrln_arb_req[16];
wire nvmc_arb_req_17_0 = ctrln_arb_req[17];
wire nvmc_arb_req_18_0 = ctrln_arb_req[18];
wire nvmc_arb_req_19_0 = ctrln_arb_req[19];
wire nvmc_arb_req_20_0 = ctrln_arb_req[20];
wire nvmc_arb_req_21_0 = ctrln_arb_req[21];
wire nvmc_arb_req_22_0 = ctrln_arb_req[22];
wire nvmc_arb_req_23_0 = ctrln_arb_req[23];
wire nvmc_arb_req_24_0 = ctrln_arb_req[24];
wire nvmc_arb_req_25_0 = ctrln_arb_req[25];
wire nvmc_arb_req_26_0 = ctrln_arb_req[26];
wire nvmc_arb_req_27_0 = ctrln_arb_req[27];
wire nvmc_arb_req_28_0 = ctrln_arb_req[28];
wire nvmc_arb_req_29_0 = ctrln_arb_req[29];
wire nvmc_arb_req_30_0 = ctrln_arb_req[30];
wire nvmc_arb_req_31_0 = ctrln_arb_req[31];
wire nvmc_arb_req_32_0 = ctrln_arb_req[32];
wire nvmc_arb_req_33_0 = ctrln_arb_req[33];
wire nvmc_arb_req_34_0 = ctrln_arb_req[34];
wire nvmc_arb_req_35_0 = ctrln_arb_req[35];
wire nvmc_arb_req_36_0 = ctrln_arb_req[36];
wire nvmc_arb_req_37_0 = ctrln_arb_req[37];
wire nvmc_arb_req_38_0 = ctrln_arb_req[38];
wire nvmc_arb_req_39_0 = ctrln_arb_req[39];
wire nvmc_arb_req_40_0 = ctrln_arb_req[40];
wire nvmc_arb_req_41_0 = ctrln_arb_req[41];
wire nvmc_arb_req_42_0 = ctrln_arb_req[42];
wire nvmc_arb_req_43_0 = ctrln_arb_req[43];
wire nvmc_arb_req_44_0 = ctrln_arb_req[44];
wire nvmc_arb_req_45_0 = ctrln_arb_req[45];
wire nvmc_arb_req_46_0 = ctrln_arb_req[46];
wire nvmc_arb_req_47_0 = ctrln_arb_req[47];
wire nvmc_arb_req_48_0 = ctrln_arb_req[48];
wire nvmc_arb_req_49_0 = ctrln_arb_req[49];
wire nvmc_arb_req_50_0 = ctrln_arb_req[50];
wire nvmc_arb_req_51_0 = ctrln_arb_req[51];
wire nvmc_arb_req_52_0 = ctrln_arb_req[52];
wire nvmc_arb_req_53_0 = ctrln_arb_req[53];
wire nvmc_arb_req_54_0 = ctrln_arb_req[54];
wire nvmc_arb_req_55_0 = ctrln_arb_req[55];
wire nvmc_arb_req_56_0 = ctrln_arb_req[56];
wire nvmc_arb_req_57_0 = ctrln_arb_req[57];
wire nvmc_arb_req_58_0 = ctrln_arb_req[58];
wire nvmc_arb_req_59_0 = ctrln_arb_req[59];
wire nvmc_arb_req_60_0 = ctrln_arb_req[60];
wire nvmc_arb_req_61_0 = ctrln_arb_req[61];
wire nvmc_arb_req_62_0 = ctrln_arb_req[62];
wire nvmc_arb_req_63_0 = ctrln_arb_req[63];
wire nvmc_arb_req_64_0 = ctrln_arb_req[64];
wire nvmc_arb_req_65_0 = ctrln_arb_req[65];
wire nvmc_arb_req_66_0 = ctrln_arb_req[66];
wire nvmc_arb_req_67_0 = ctrln_arb_req[67];
wire nvmc_arb_req_68_0 = ctrln_arb_req[68];
wire nvmc_arb_req_69_0 = ctrln_arb_req[69];
wire nvmc_arb_req_70_0 = ctrln_arb_req[70];
wire nvmc_arb_req_71_0 = ctrln_arb_req[71];
wire nvmc_arb_req_72_0 = ctrln_arb_req[72];
wire nvmc_arb_req_73_0 = ctrln_arb_req[73];
wire nvmc_arb_req_74_0 = ctrln_arb_req[74];
wire nvmc_arb_req_75_0 = ctrln_arb_req[75];
wire nvmc_arb_req_76_0 = ctrln_arb_req[76];
wire nvmc_arb_req_77_0 = ctrln_arb_req[77];
wire nvmc_arb_req_78_0 = ctrln_arb_req[78];
wire nvmc_arb_req_79_0 = ctrln_arb_req[79];
wire nvmc_arb_req_80_0 = ctrln_arb_req[80];
wire nvmc_arb_req_81_0 = ctrln_arb_req[81];
wire nvmc_arb_req_82_0 = ctrln_arb_req[82];
wire nvmc_arb_req_83_0 = ctrln_arb_req[83];
wire nvmc_arb_req_84_0 = ctrln_arb_req[84];
wire nvmc_arb_req_85_0 = ctrln_arb_req[85];
wire nvmc_arb_req_86_0 = ctrln_arb_req[86];
wire nvmc_arb_req_87_0 = ctrln_arb_req[87];
wire nvmc_arb_req_88_0 = ctrln_arb_req[88];
wire nvmc_arb_req_89_0 = ctrln_arb_req[89];
wire nvmc_arb_req_90_0 = ctrln_arb_req[90];
wire nvmc_arb_req_91_0 = ctrln_arb_req[91];
wire nvmc_arb_req_92_0 = ctrln_arb_req[92];
wire nvmc_arb_req_93_0 = ctrln_arb_req[93];
wire nvmc_arb_req_94_0 = ctrln_arb_req[94];
wire nvmc_arb_req_95_0 = ctrln_arb_req[95];
wire nvmc_arb_req_96_0 = ctrln_arb_req[96];
wire nvmc_arb_req_97_0 = ctrln_arb_req[97];
wire nvmc_arb_req_98_0 = ctrln_arb_req[98];
wire nvmc_arb_req_99_0 = ctrln_arb_req[99];
wire nvmc_arb_req_100_0 = ctrln_arb_req[100];
wire nvmc_arb_req_101_0 = ctrln_arb_req[101];
wire nvmc_arb_req_102_0 = ctrln_arb_req[102];
wire nvmc_arb_req_103_0 = ctrln_arb_req[103];
wire nvmc_arb_req_104_0 = ctrln_arb_req[104];
wire nvmc_arb_req_105_0 = ctrln_arb_req[105];
wire nvmc_arb_req_106_0 = ctrln_arb_req[106];
wire nvmc_arb_req_107_0 = ctrln_arb_req[107];
wire nvmc_arb_req_108_0 = ctrln_arb_req[108];
wire nvmc_arb_req_109_0 = ctrln_arb_req[109];
wire nvmc_arb_req_110_0 = ctrln_arb_req[110];
wire nvmc_arb_req_111_0 = ctrln_arb_req[111];
wire nvmc_arb_req_112_0 = ctrln_arb_req[112];
wire nvmc_arb_req_113_0 = ctrln_arb_req[113];
wire nvmc_arb_req_114_0 = ctrln_arb_req[114];
wire nvmc_arb_req_115_0 = ctrln_arb_req[115];
wire nvmc_arb_req_116_0 = ctrln_arb_req[116];
wire nvmc_arb_req_117_0 = ctrln_arb_req[117];
wire nvmc_arb_req_118_0 = ctrln_arb_req[118];
wire nvmc_arb_req_119_0 = ctrln_arb_req[119];
wire nvmc_arb_req_120_0 = ctrln_arb_req[120];
wire nvmc_arb_req_121_0 = ctrln_arb_req[121];
wire nvmc_arb_req_122_0 = ctrln_arb_req[122];
wire nvmc_arb_req_123_0 = ctrln_arb_req[123];
wire nvmc_arb_req_124_0 = ctrln_arb_req[124];
wire nvmc_arb_req_125_0 = ctrln_arb_req[125];
wire nvmc_arb_req_126_0 = ctrln_arb_req[126];
wire nvmc_arb_req_127_0 = ctrln_arb_req[127];
wire         nvmc_arb_gnt_1;
assign ctrln_arb_gnt = nvmc_arb_gnt_1;
wire [6:0]   nvmc_arb_sel_1;
assign ctrln_arb_sel = nvmc_arb_sel_1;

nvmc_rr_arbiter128 ctrln_rr_arb(
    .clk              (clk               ),
    .rst_n            (rst_n             ),
    .nvmc_arb_gnt     (nvmc_arb_gnt_1    ),
    .nvmc_arb_sel     (nvmc_arb_sel_1    ),
    .nvmc_arb_req_0   (nvmc_arb_req_0_0  ),
    .nvmc_arb_req_1   (nvmc_arb_req_1_0  ),
    .nvmc_arb_req_2   (nvmc_arb_req_2_0  ),
    .nvmc_arb_req_3   (nvmc_arb_req_3_0  ),
    .nvmc_arb_req_4   (nvmc_arb_req_4_0  ),
    .nvmc_arb_req_5   (nvmc_arb_req_5_0  ),
    .nvmc_arb_req_6   (nvmc_arb_req_6_0  ),
    .nvmc_arb_req_7   (nvmc_arb_req_7_0  ),
    .nvmc_arb_req_8   (nvmc_arb_req_8_0  ),
    .nvmc_arb_req_9   (nvmc_arb_req_9_0  ),
    .nvmc_arb_req_10  (nvmc_arb_req_10_0 ),
    .nvmc_arb_req_11  (nvmc_arb_req_11_0 ),
    .nvmc_arb_req_12  (nvmc_arb_req_12_0 ),
    .nvmc_arb_req_13  (nvmc_arb_req_13_0 ),
    .nvmc_arb_req_14  (nvmc_arb_req_14_0 ),
    .nvmc_arb_req_15  (nvmc_arb_req_15_0 ),
    .nvmc_arb_req_16  (nvmc_arb_req_16_0 ),
    .nvmc_arb_req_17  (nvmc_arb_req_17_0 ),
    .nvmc_arb_req_18  (nvmc_arb_req_18_0 ),
    .nvmc_arb_req_19  (nvmc_arb_req_19_0 ),
    .nvmc_arb_req_20  (nvmc_arb_req_20_0 ),
    .nvmc_arb_req_21  (nvmc_arb_req_21_0 ),
    .nvmc_arb_req_22  (nvmc_arb_req_22_0 ),
    .nvmc_arb_req_23  (nvmc_arb_req_23_0 ),
    .nvmc_arb_req_24  (nvmc_arb_req_24_0 ),
    .nvmc_arb_req_25  (nvmc_arb_req_25_0 ),
    .nvmc_arb_req_26  (nvmc_arb_req_26_0 ),
    .nvmc_arb_req_27  (nvmc_arb_req_27_0 ),
    .nvmc_arb_req_28  (nvmc_arb_req_28_0 ),
    .nvmc_arb_req_29  (nvmc_arb_req_29_0 ),
    .nvmc_arb_req_30  (nvmc_arb_req_30_0 ),
    .nvmc_arb_req_31  (nvmc_arb_req_31_0 ),
    .nvmc_arb_req_32  (nvmc_arb_req_32_0 ),
    .nvmc_arb_req_33  (nvmc_arb_req_33_0 ),
    .nvmc_arb_req_34  (nvmc_arb_req_34_0 ),
    .nvmc_arb_req_35  (nvmc_arb_req_35_0 ),
    .nvmc_arb_req_36  (nvmc_arb_req_36_0 ),
    .nvmc_arb_req_37  (nvmc_arb_req_37_0 ),
    .nvmc_arb_req_38  (nvmc_arb_req_38_0 ),
    .nvmc_arb_req_39  (nvmc_arb_req_39_0 ),
    .nvmc_arb_req_40  (nvmc_arb_req_40_0 ),
    .nvmc_arb_req_41  (nvmc_arb_req_41_0 ),
    .nvmc_arb_req_42  (nvmc_arb_req_42_0 ),
    .nvmc_arb_req_43  (nvmc_arb_req_43_0 ),
    .nvmc_arb_req_44  (nvmc_arb_req_44_0 ),
    .nvmc_arb_req_45  (nvmc_arb_req_45_0 ),
    .nvmc_arb_req_46  (nvmc_arb_req_46_0 ),
    .nvmc_arb_req_47  (nvmc_arb_req_47_0 ),
    .nvmc_arb_req_48  (nvmc_arb_req_48_0 ),
    .nvmc_arb_req_49  (nvmc_arb_req_49_0 ),
    .nvmc_arb_req_50  (nvmc_arb_req_50_0 ),
    .nvmc_arb_req_51  (nvmc_arb_req_51_0 ),
    .nvmc_arb_req_52  (nvmc_arb_req_52_0 ),
    .nvmc_arb_req_53  (nvmc_arb_req_53_0 ),
    .nvmc_arb_req_54  (nvmc_arb_req_54_0 ),
    .nvmc_arb_req_55  (nvmc_arb_req_55_0 ),
    .nvmc_arb_req_56  (nvmc_arb_req_56_0 ),
    .nvmc_arb_req_57  (nvmc_arb_req_57_0 ),
    .nvmc_arb_req_58  (nvmc_arb_req_58_0 ),
    .nvmc_arb_req_59  (nvmc_arb_req_59_0 ),
    .nvmc_arb_req_60  (nvmc_arb_req_60_0 ),
    .nvmc_arb_req_61  (nvmc_arb_req_61_0 ),
    .nvmc_arb_req_62  (nvmc_arb_req_62_0 ),
    .nvmc_arb_req_63  (nvmc_arb_req_63_0 ),
    .nvmc_arb_req_64  (nvmc_arb_req_64_0 ),
    .nvmc_arb_req_65  (nvmc_arb_req_65_0 ),
    .nvmc_arb_req_66  (nvmc_arb_req_66_0 ),
    .nvmc_arb_req_67  (nvmc_arb_req_67_0 ),
    .nvmc_arb_req_68  (nvmc_arb_req_68_0 ),
    .nvmc_arb_req_69  (nvmc_arb_req_69_0 ),
    .nvmc_arb_req_70  (nvmc_arb_req_70_0 ),
    .nvmc_arb_req_71  (nvmc_arb_req_71_0 ),
    .nvmc_arb_req_72  (nvmc_arb_req_72_0 ),
    .nvmc_arb_req_73  (nvmc_arb_req_73_0 ),
    .nvmc_arb_req_74  (nvmc_arb_req_74_0 ),
    .nvmc_arb_req_75  (nvmc_arb_req_75_0 ),
    .nvmc_arb_req_76  (nvmc_arb_req_76_0 ),
    .nvmc_arb_req_77  (nvmc_arb_req_77_0 ),
    .nvmc_arb_req_78  (nvmc_arb_req_78_0 ),
    .nvmc_arb_req_79  (nvmc_arb_req_79_0 ),
    .nvmc_arb_req_80  (nvmc_arb_req_80_0 ),
    .nvmc_arb_req_81  (nvmc_arb_req_81_0 ),
    .nvmc_arb_req_82  (nvmc_arb_req_82_0 ),
    .nvmc_arb_req_83  (nvmc_arb_req_83_0 ),
    .nvmc_arb_req_84  (nvmc_arb_req_84_0 ),
    .nvmc_arb_req_85  (nvmc_arb_req_85_0 ),
    .nvmc_arb_req_86  (nvmc_arb_req_86_0 ),
    .nvmc_arb_req_87  (nvmc_arb_req_87_0 ),
    .nvmc_arb_req_88  (nvmc_arb_req_88_0 ),
    .nvmc_arb_req_89  (nvmc_arb_req_89_0 ),
    .nvmc_arb_req_90  (nvmc_arb_req_90_0 ),
    .nvmc_arb_req_91  (nvmc_arb_req_91_0 ),
    .nvmc_arb_req_92  (nvmc_arb_req_92_0 ),
    .nvmc_arb_req_93  (nvmc_arb_req_93_0 ),
    .nvmc_arb_req_94  (nvmc_arb_req_94_0 ),
    .nvmc_arb_req_95  (nvmc_arb_req_95_0 ),
    .nvmc_arb_req_96  (nvmc_arb_req_96_0 ),
    .nvmc_arb_req_97  (nvmc_arb_req_97_0 ),
    .nvmc_arb_req_98  (nvmc_arb_req_98_0 ),
    .nvmc_arb_req_99  (nvmc_arb_req_99_0 ),
    .nvmc_arb_req_100 (nvmc_arb_req_100_0),
    .nvmc_arb_req_101 (nvmc_arb_req_101_0),
    .nvmc_arb_req_102 (nvmc_arb_req_102_0),
    .nvmc_arb_req_103 (nvmc_arb_req_103_0),
    .nvmc_arb_req_104 (nvmc_arb_req_104_0),
    .nvmc_arb_req_105 (nvmc_arb_req_105_0),
    .nvmc_arb_req_106 (nvmc_arb_req_106_0),
    .nvmc_arb_req_107 (nvmc_arb_req_107_0),
    .nvmc_arb_req_108 (nvmc_arb_req_108_0),
    .nvmc_arb_req_109 (nvmc_arb_req_109_0),
    .nvmc_arb_req_110 (nvmc_arb_req_110_0),
    .nvmc_arb_req_111 (nvmc_arb_req_111_0),
    .nvmc_arb_req_112 (nvmc_arb_req_112_0),
    .nvmc_arb_req_113 (nvmc_arb_req_113_0),
    .nvmc_arb_req_114 (nvmc_arb_req_114_0),
    .nvmc_arb_req_115 (nvmc_arb_req_115_0),
    .nvmc_arb_req_116 (nvmc_arb_req_116_0),
    .nvmc_arb_req_117 (nvmc_arb_req_117_0),
    .nvmc_arb_req_118 (nvmc_arb_req_118_0),
    .nvmc_arb_req_119 (nvmc_arb_req_119_0),
    .nvmc_arb_req_120 (nvmc_arb_req_120_0),
    .nvmc_arb_req_121 (nvmc_arb_req_121_0),
    .nvmc_arb_req_122 (nvmc_arb_req_122_0),
    .nvmc_arb_req_123 (nvmc_arb_req_123_0),
    .nvmc_arb_req_124 (nvmc_arb_req_124_0),
    .nvmc_arb_req_125 (nvmc_arb_req_125_0),
    .nvmc_arb_req_126 (nvmc_arb_req_126_0),
    .nvmc_arb_req_127 (nvmc_arb_req_127_0)
);

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    ctrln_arb_gnt_d1 <= 1'b0;
  end
  else if (current_fetch_state[3:1]==3'b001) begin
    ctrln_arb_gnt_d1 <= ctrln_arb_gnt;
  end
  else
    ctrln_arb_gnt_d1 <= 1'b0;
end



assign ctrl0_sq_stat   = {ctrln_sq_map[0] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[0] & admin_sq_enable[0]};
assign ctrl1_sq_stat   = {ctrln_sq_map[1] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[1] & admin_sq_enable[1]};
assign ctrl2_sq_stat   = {ctrln_sq_map[2] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[2] & admin_sq_enable[2]};
assign ctrl3_sq_stat   = {ctrln_sq_map[3] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[3] & admin_sq_enable[3]};
assign ctrl4_sq_stat   = {ctrln_sq_map[4] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[4] & admin_sq_enable[4]};
assign ctrl5_sq_stat   = {ctrln_sq_map[5] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[5] & admin_sq_enable[5]};
assign ctrl6_sq_stat   = {ctrln_sq_map[6] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[6] & admin_sq_enable[6]};
assign ctrl7_sq_stat   = {ctrln_sq_map[7] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[7] & admin_sq_enable[7]};
assign ctrl8_sq_stat   = {ctrln_sq_map[8] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[8] & admin_sq_enable[8]};
assign ctrl9_sq_stat   = {ctrln_sq_map[9] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[9] & admin_sq_enable[9]};
assign ctrl10_sq_stat  = {ctrln_sq_map[10] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[10] & admin_sq_enable[10]};
assign ctrl11_sq_stat  = {ctrln_sq_map[11] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[11] & admin_sq_enable[11]};
assign ctrl12_sq_stat  = {ctrln_sq_map[12] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[12] & admin_sq_enable[12]};
assign ctrl13_sq_stat  = {ctrln_sq_map[13] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[13] & admin_sq_enable[13]};
assign ctrl14_sq_stat  = {ctrln_sq_map[14] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[14] & admin_sq_enable[14]};
assign ctrl15_sq_stat  = {ctrln_sq_map[15] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[15] & admin_sq_enable[15]};
assign ctrl16_sq_stat  = {ctrln_sq_map[16] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[16] & admin_sq_enable[16]};
assign ctrl17_sq_stat  = {ctrln_sq_map[17] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[17] & admin_sq_enable[17]};
assign ctrl18_sq_stat  = {ctrln_sq_map[18] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[18] & admin_sq_enable[18]};
assign ctrl19_sq_stat  = {ctrln_sq_map[19] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[19] & admin_sq_enable[19]};
assign ctrl20_sq_stat  = {ctrln_sq_map[20] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[20] & admin_sq_enable[20]};
assign ctrl21_sq_stat  = {ctrln_sq_map[21] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[21] & admin_sq_enable[21]};
assign ctrl22_sq_stat  = {ctrln_sq_map[22] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[22] & admin_sq_enable[22]};
assign ctrl23_sq_stat  = {ctrln_sq_map[23] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[23] & admin_sq_enable[23]};
assign ctrl24_sq_stat  = {ctrln_sq_map[24] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[24] & admin_sq_enable[24]};
assign ctrl25_sq_stat  = {ctrln_sq_map[25] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[25] & admin_sq_enable[25]};
assign ctrl26_sq_stat  = {ctrln_sq_map[26] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[26] & admin_sq_enable[26]};
assign ctrl27_sq_stat  = {ctrln_sq_map[27] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[27] & admin_sq_enable[27]};
assign ctrl28_sq_stat  = {ctrln_sq_map[28] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[28] & admin_sq_enable[28]};
assign ctrl29_sq_stat  = {ctrln_sq_map[29] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[29] & admin_sq_enable[29]};
assign ctrl30_sq_stat  = {ctrln_sq_map[30] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[30] & admin_sq_enable[30]};
assign ctrl31_sq_stat  = {ctrln_sq_map[31] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[31] & admin_sq_enable[31]};
assign ctrl32_sq_stat  = {ctrln_sq_map[32] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[32] & admin_sq_enable[32]};
assign ctrl33_sq_stat  = {ctrln_sq_map[33] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[33] & admin_sq_enable[33]};
assign ctrl34_sq_stat  = {ctrln_sq_map[34] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[34] & admin_sq_enable[34]};
assign ctrl35_sq_stat  = {ctrln_sq_map[35] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[35] & admin_sq_enable[35]};
assign ctrl36_sq_stat  = {ctrln_sq_map[36] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[36] & admin_sq_enable[36]};
assign ctrl37_sq_stat  = {ctrln_sq_map[37] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[37] & admin_sq_enable[37]};
assign ctrl38_sq_stat  = {ctrln_sq_map[38] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[38] & admin_sq_enable[38]};
assign ctrl39_sq_stat  = {ctrln_sq_map[39] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[39] & admin_sq_enable[39]};
assign ctrl40_sq_stat  = {ctrln_sq_map[40] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[40] & admin_sq_enable[40]};
assign ctrl41_sq_stat  = {ctrln_sq_map[41] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[41] & admin_sq_enable[41]};
assign ctrl42_sq_stat  = {ctrln_sq_map[42] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[42] & admin_sq_enable[42]};
assign ctrl43_sq_stat  = {ctrln_sq_map[43] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[43] & admin_sq_enable[43]};
assign ctrl44_sq_stat  = {ctrln_sq_map[44] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[44] & admin_sq_enable[44]};
assign ctrl45_sq_stat  = {ctrln_sq_map[45] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[45] & admin_sq_enable[45]};
assign ctrl46_sq_stat  = {ctrln_sq_map[46] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[46] & admin_sq_enable[46]};
assign ctrl47_sq_stat  = {ctrln_sq_map[47] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[47] & admin_sq_enable[47]};
assign ctrl48_sq_stat  = {ctrln_sq_map[48] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[48] & admin_sq_enable[48]};
assign ctrl49_sq_stat  = {ctrln_sq_map[49] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[49] & admin_sq_enable[49]};
assign ctrl50_sq_stat  = {ctrln_sq_map[50] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[50] & admin_sq_enable[50]};
assign ctrl51_sq_stat  = {ctrln_sq_map[51] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[51] & admin_sq_enable[51]};
assign ctrl52_sq_stat  = {ctrln_sq_map[52] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[52] & admin_sq_enable[52]};
assign ctrl53_sq_stat  = {ctrln_sq_map[53] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[53] & admin_sq_enable[53]};
assign ctrl54_sq_stat  = {ctrln_sq_map[54] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[54] & admin_sq_enable[54]};
assign ctrl55_sq_stat  = {ctrln_sq_map[55] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[55] & admin_sq_enable[55]};
assign ctrl56_sq_stat  = {ctrln_sq_map[56] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[56] & admin_sq_enable[56]};
assign ctrl57_sq_stat  = {ctrln_sq_map[57] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[57] & admin_sq_enable[57]};
assign ctrl58_sq_stat  = {ctrln_sq_map[58] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[58] & admin_sq_enable[58]};
assign ctrl59_sq_stat  = {ctrln_sq_map[59] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[59] & admin_sq_enable[59]};
assign ctrl60_sq_stat  = {ctrln_sq_map[60] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[60] & admin_sq_enable[60]};
assign ctrl61_sq_stat  = {ctrln_sq_map[61] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[61] & admin_sq_enable[61]};
assign ctrl62_sq_stat  = {ctrln_sq_map[62] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[62] & admin_sq_enable[62]};
assign ctrl63_sq_stat  = {ctrln_sq_map[63] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[63] & admin_sq_enable[63]};
assign ctrl64_sq_stat  = {ctrln_sq_map[64] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[64] & admin_sq_enable[64]};
assign ctrl65_sq_stat  = {ctrln_sq_map[65] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[65] & admin_sq_enable[65]};
assign ctrl66_sq_stat  = {ctrln_sq_map[66] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[66] & admin_sq_enable[66]};
assign ctrl67_sq_stat  = {ctrln_sq_map[67] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[67] & admin_sq_enable[67]};
assign ctrl68_sq_stat  = {ctrln_sq_map[68] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[68] & admin_sq_enable[68]};
assign ctrl69_sq_stat  = {ctrln_sq_map[69] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[69] & admin_sq_enable[69]};
assign ctrl70_sq_stat  = {ctrln_sq_map[70] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[70] & admin_sq_enable[70]};
assign ctrl71_sq_stat  = {ctrln_sq_map[71] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[71] & admin_sq_enable[71]};
assign ctrl72_sq_stat  = {ctrln_sq_map[72] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[72] & admin_sq_enable[72]};
assign ctrl73_sq_stat  = {ctrln_sq_map[73] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[73] & admin_sq_enable[73]};
assign ctrl74_sq_stat  = {ctrln_sq_map[74] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[74] & admin_sq_enable[74]};
assign ctrl75_sq_stat  = {ctrln_sq_map[75] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[75] & admin_sq_enable[75]};
assign ctrl76_sq_stat  = {ctrln_sq_map[76] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[76] & admin_sq_enable[76]};
assign ctrl77_sq_stat  = {ctrln_sq_map[77] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[77] & admin_sq_enable[77]};
assign ctrl78_sq_stat  = {ctrln_sq_map[78] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[78] & admin_sq_enable[78]};
assign ctrl79_sq_stat  = {ctrln_sq_map[79] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[79] & admin_sq_enable[79]};
assign ctrl80_sq_stat  = {ctrln_sq_map[80] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[80] & admin_sq_enable[80]};
assign ctrl81_sq_stat  = {ctrln_sq_map[81] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[81] & admin_sq_enable[81]};
assign ctrl82_sq_stat  = {ctrln_sq_map[82] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[82] & admin_sq_enable[82]};
assign ctrl83_sq_stat  = {ctrln_sq_map[83] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[83] & admin_sq_enable[83]};
assign ctrl84_sq_stat  = {ctrln_sq_map[84] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[84] & admin_sq_enable[84]};
assign ctrl85_sq_stat  = {ctrln_sq_map[85] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[85] & admin_sq_enable[85]};
assign ctrl86_sq_stat  = {ctrln_sq_map[86] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[86] & admin_sq_enable[86]};
assign ctrl87_sq_stat  = {ctrln_sq_map[87] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[87] & admin_sq_enable[87]};
assign ctrl88_sq_stat  = {ctrln_sq_map[88] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[88] & admin_sq_enable[88]};
assign ctrl89_sq_stat  = {ctrln_sq_map[89] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[89] & admin_sq_enable[89]};
assign ctrl90_sq_stat  = {ctrln_sq_map[90] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[90] & admin_sq_enable[90]};
assign ctrl91_sq_stat  = {ctrln_sq_map[91] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[91] & admin_sq_enable[91]};
assign ctrl92_sq_stat  = {ctrln_sq_map[92] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[92] & admin_sq_enable[92]};
assign ctrl93_sq_stat  = {ctrln_sq_map[93] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[93] & admin_sq_enable[93]};
assign ctrl94_sq_stat  = {ctrln_sq_map[94] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[94] & admin_sq_enable[94]};
assign ctrl95_sq_stat  = {ctrln_sq_map[95] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[95] & admin_sq_enable[95]};
assign ctrl96_sq_stat  = {ctrln_sq_map[96] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[96] & admin_sq_enable[96]};
assign ctrl97_sq_stat  = {ctrln_sq_map[97] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[97] & admin_sq_enable[97]};
assign ctrl98_sq_stat  = {ctrln_sq_map[98] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[98] & admin_sq_enable[98]};
assign ctrl99_sq_stat  = {ctrln_sq_map[99] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[99] & admin_sq_enable[99]};
assign ctrl100_sq_stat  = {ctrln_sq_map[100] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[100] & admin_sq_enable[100]};
assign ctrl101_sq_stat  = {ctrln_sq_map[101] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[101] & admin_sq_enable[101]};
assign ctrl102_sq_stat  = {ctrln_sq_map[102] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[102] & admin_sq_enable[102]};
assign ctrl103_sq_stat  = {ctrln_sq_map[103] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[103] & admin_sq_enable[103]};
assign ctrl104_sq_stat  = {ctrln_sq_map[104] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[104] & admin_sq_enable[104]};
assign ctrl105_sq_stat  = {ctrln_sq_map[105] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[105] & admin_sq_enable[105]};
assign ctrl106_sq_stat  = {ctrln_sq_map[106] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[106] & admin_sq_enable[106]};
assign ctrl107_sq_stat  = {ctrln_sq_map[107] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[107] & admin_sq_enable[107]};
assign ctrl108_sq_stat  = {ctrln_sq_map[108] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[108] & admin_sq_enable[108]};
assign ctrl109_sq_stat  = {ctrln_sq_map[109] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[109] & admin_sq_enable[109]};
assign ctrl110_sq_stat  = {ctrln_sq_map[110] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[110] & admin_sq_enable[110]};
assign ctrl111_sq_stat  = {ctrln_sq_map[111] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[111] & admin_sq_enable[111]};
assign ctrl112_sq_stat  = {ctrln_sq_map[112] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[112] & admin_sq_enable[112]};
assign ctrl113_sq_stat  = {ctrln_sq_map[113] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[113] & admin_sq_enable[113]};
assign ctrl114_sq_stat  = {ctrln_sq_map[114] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[114] & admin_sq_enable[114]};
assign ctrl115_sq_stat  = {ctrln_sq_map[115] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[115] & admin_sq_enable[115]};
assign ctrl116_sq_stat  = {ctrln_sq_map[116] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[116] & admin_sq_enable[116]};
assign ctrl117_sq_stat  = {ctrln_sq_map[117] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[117] & admin_sq_enable[117]};
assign ctrl118_sq_stat  = {ctrln_sq_map[118] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[118] & admin_sq_enable[118]};
assign ctrl119_sq_stat  = {ctrln_sq_map[119] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[119] & admin_sq_enable[119]};
assign ctrl120_sq_stat  = {ctrln_sq_map[120] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[120] & admin_sq_enable[120]};
assign ctrl121_sq_stat  = {ctrln_sq_map[121] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[121] & admin_sq_enable[121]};
assign ctrl122_sq_stat  = {ctrln_sq_map[122] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[122] & admin_sq_enable[122]};
assign ctrl123_sq_stat  = {ctrln_sq_map[123] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[123] & admin_sq_enable[123]};
assign ctrl124_sq_stat  = {ctrln_sq_map[124] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[124] & admin_sq_enable[124]};
assign ctrl125_sq_stat  = {ctrln_sq_map[125] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[125] & admin_sq_enable[125]};
assign ctrl126_sq_stat  = {ctrln_sq_map[126] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[126] & admin_sq_enable[126]};
assign ctrl127_sq_stat  = {ctrln_sq_map[127] & io_sq_no_empty & io_sq_enable, admin_sq_no_empty[127] & admin_sq_enable[127]};




always @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp0_ctrl_ams        <= 3'b0;
    grp0_sq_stat         <= 257'h0;
    grp0_admin_have_cmd  <= 1'b0;
    grp0_max_mps         <= 4'h0;
  end
  else if(ctrln_arb_gnt) begin
    case (ctrln_arb_sel[3:0])
      4'h0 : begin
               grp0_ctrl_ams        <= ctrln_ams[0];
               grp0_sq_stat         <= ctrl0_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[0];
               grp0_max_mps         <= ctrl_mps_vec[0];
             end
      4'h1 : begin
               grp0_ctrl_ams        <= ctrln_ams[1];
               grp0_sq_stat         <= ctrl1_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[1];
               grp0_max_mps         <= ctrl_mps_vec[1];
             end
      4'h2 : begin
               grp0_ctrl_ams        <= ctrln_ams[2];
               grp0_sq_stat         <= ctrl2_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[2];
               grp0_max_mps         <= ctrl_mps_vec[2];
             end
      4'h3 : begin
               grp0_ctrl_ams        <= ctrln_ams[3];
               grp0_sq_stat         <= ctrl3_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[3];
               grp0_max_mps         <= ctrl_mps_vec[3];
             end
      4'h4 : begin
               grp0_ctrl_ams        <= ctrln_ams[4];
               grp0_sq_stat         <= ctrl4_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[4];
               grp0_max_mps         <= ctrl_mps_vec[4];
             end
      4'h5 : begin
               grp0_ctrl_ams        <= ctrln_ams[5];
               grp0_sq_stat         <= ctrl5_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[5];
               grp0_max_mps         <= ctrl_mps_vec[5];
             end
      4'h6 : begin
               grp0_ctrl_ams        <= ctrln_ams[6];
               grp0_sq_stat         <= ctrl6_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[6];
               grp0_max_mps         <= ctrl_mps_vec[6];
             end
      4'h7 : begin
               grp0_ctrl_ams        <= ctrln_ams[7];
               grp0_sq_stat         <= ctrl7_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[7];
               grp0_max_mps         <= ctrl_mps_vec[7];
             end
      4'h8 : begin
               grp0_ctrl_ams        <= ctrln_ams[8];
               grp0_sq_stat         <= ctrl8_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[8];
               grp0_max_mps         <= ctrl_mps_vec[8];
             end
      4'h9 : begin
               grp0_ctrl_ams        <= ctrln_ams[9];
               grp0_sq_stat         <= ctrl9_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[9];
               grp0_max_mps         <= ctrl_mps_vec[9];
             end
      4'hA : begin
               grp0_ctrl_ams        <= ctrln_ams[10];
               grp0_sq_stat         <= ctrl10_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[10];
               grp0_max_mps         <= ctrl_mps_vec[10];
             end
      4'hB : begin
               grp0_ctrl_ams        <= ctrln_ams[11];
               grp0_sq_stat         <= ctrl11_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[11];
               grp0_max_mps         <= ctrl_mps_vec[11];
             end
      4'hC : begin
               grp0_ctrl_ams        <= ctrln_ams[12];
               grp0_sq_stat         <= ctrl12_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[12];
               grp0_max_mps         <= ctrl_mps_vec[12];
             end
      4'hD : begin
               grp0_ctrl_ams        <= ctrln_ams[13];
               grp0_sq_stat         <= ctrl13_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[13];
               grp0_max_mps         <= ctrl_mps_vec[13];
             end
      4'hE : begin
               grp0_ctrl_ams        <= ctrln_ams[14];
               grp0_sq_stat         <= ctrl14_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[14];
               grp0_max_mps         <= ctrl_mps_vec[14];
             end
      4'hF : begin
               grp0_ctrl_ams        <= ctrln_ams[15];
               grp0_sq_stat         <= ctrl15_sq_stat;
               grp0_admin_have_cmd  <= admin_sq_no_empty[15];
               grp0_max_mps         <= ctrl_mps_vec[15];
             end
      default : begin
                grp0_ctrl_ams        <= ctrln_ams[0];
                grp0_sq_stat         <= ctrl0_sq_stat;
                grp0_admin_have_cmd  <= admin_sq_no_empty[0];
                grp0_max_mps         <= ctrl_mps_vec[0];
                end
    endcase
  end
  else begin
    grp0_ctrl_ams        <= grp0_ctrl_ams      ;
    grp0_sq_stat         <= grp0_sq_stat       ;
    grp0_admin_have_cmd  <= grp0_admin_have_cmd;
    grp0_max_mps         <= grp0_max_mps       ;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp1_ctrl_ams        <= 3'b0;
    grp1_sq_stat         <= 257'h0;
    grp1_admin_have_cmd  <= 1'b0;
    grp1_max_mps         <= 4'h0;
  end
  else if(ctrln_arb_gnt) begin
    case (ctrln_arb_sel[3:0])
      4'h0 : begin
               grp1_ctrl_ams        <= ctrln_ams[16];
               grp1_sq_stat         <= ctrl16_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[16];
               grp1_max_mps         <= ctrl_mps_vec[16];
             end
      4'h1 : begin
               grp1_ctrl_ams        <= ctrln_ams[17];
               grp1_sq_stat         <= ctrl17_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[17];
               grp1_max_mps         <= ctrl_mps_vec[17];
             end
      4'h2 : begin
               grp1_ctrl_ams        <= ctrln_ams[18];
               grp1_sq_stat         <= ctrl18_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[18];
               grp1_max_mps         <= ctrl_mps_vec[18];
             end
      4'h3 : begin
               grp1_ctrl_ams        <= ctrln_ams[19];
               grp1_sq_stat         <= ctrl19_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[19];
               grp1_max_mps         <= ctrl_mps_vec[19];
             end
      4'h4 : begin
               grp1_ctrl_ams        <= ctrln_ams[20];
               grp1_sq_stat         <= ctrl20_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[20];
               grp1_max_mps         <= ctrl_mps_vec[20];
             end
      4'h5 : begin
               grp1_ctrl_ams        <= ctrln_ams[21];
               grp1_sq_stat         <= ctrl21_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[21];
               grp1_max_mps         <= ctrl_mps_vec[21];
             end
      4'h6 : begin
               grp1_ctrl_ams        <= ctrln_ams[22];
               grp1_sq_stat         <= ctrl22_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[22];
               grp1_max_mps         <= ctrl_mps_vec[22];
             end
      4'h7 : begin
               grp1_ctrl_ams        <= ctrln_ams[23];
               grp1_sq_stat         <= ctrl23_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[23];
               grp1_max_mps         <= ctrl_mps_vec[23];
             end
      4'h8 : begin
               grp1_ctrl_ams        <= ctrln_ams[24];
               grp1_sq_stat         <= ctrl24_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[24];
               grp1_max_mps         <= ctrl_mps_vec[24];
             end
      4'h9 : begin
               grp1_ctrl_ams        <= ctrln_ams[25];
               grp1_sq_stat         <= ctrl25_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[25];
               grp1_max_mps         <= ctrl_mps_vec[25];
             end
      4'hA : begin
               grp1_ctrl_ams        <= ctrln_ams[26];
               grp1_sq_stat         <= ctrl26_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[26];
               grp1_max_mps         <= ctrl_mps_vec[26];
             end
      4'hB : begin
               grp1_ctrl_ams        <= ctrln_ams[27];
               grp1_sq_stat         <= ctrl27_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[27];
               grp1_max_mps         <= ctrl_mps_vec[27];
             end
      4'hC : begin
               grp1_ctrl_ams        <= ctrln_ams[28];
               grp1_sq_stat         <= ctrl28_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[28];
               grp1_max_mps         <= ctrl_mps_vec[28];
             end
      4'hD : begin
               grp1_ctrl_ams        <= ctrln_ams[29];
               grp1_sq_stat         <= ctrl29_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[29];
               grp1_max_mps         <= ctrl_mps_vec[29];
             end
      4'hE : begin
               grp1_ctrl_ams        <= ctrln_ams[30];
               grp1_sq_stat         <= ctrl30_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[30];
               grp1_max_mps         <= ctrl_mps_vec[30];
             end
      4'hF : begin
               grp1_ctrl_ams        <= ctrln_ams[31];
               grp1_sq_stat         <= ctrl31_sq_stat;
               grp1_admin_have_cmd  <= admin_sq_no_empty[31];
               grp1_max_mps         <= ctrl_mps_vec[31];
             end
      default : begin
                grp1_ctrl_ams        <= ctrln_ams[16];
                grp1_sq_stat         <= ctrl16_sq_stat;
                grp1_admin_have_cmd  <= admin_sq_no_empty[16];
                grp1_max_mps         <= ctrl_mps_vec[16];
                end
    endcase
  end
  else begin
    grp1_ctrl_ams        <= grp1_ctrl_ams      ;
    grp1_sq_stat         <= grp1_sq_stat       ;
    grp1_admin_have_cmd  <= grp1_admin_have_cmd;
    grp1_max_mps         <= grp1_max_mps       ;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp2_ctrl_ams        <= 3'b0;
    grp2_sq_stat         <= 257'h0;
    grp2_admin_have_cmd  <= 1'b0;
    grp2_max_mps         <= 4'h0;
  end
  else if(ctrln_arb_gnt) begin
    case (ctrln_arb_sel[3:0])
      4'h0 : begin
               grp2_ctrl_ams        <= ctrln_ams[32];
               grp2_sq_stat         <= ctrl32_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[32];
               grp2_max_mps         <= ctrl_mps_vec[32];
             end
      4'h1 : begin
               grp2_ctrl_ams        <= ctrln_ams[33];
               grp2_sq_stat         <= ctrl33_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[33];
               grp2_max_mps         <= ctrl_mps_vec[33];
             end
      4'h2 : begin
               grp2_ctrl_ams        <= ctrln_ams[34];
               grp2_sq_stat         <= ctrl34_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[34];
               grp2_max_mps         <= ctrl_mps_vec[34];
             end
      4'h3 : begin
               grp2_ctrl_ams        <= ctrln_ams[35];
               grp2_sq_stat         <= ctrl35_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[35];
               grp2_max_mps         <= ctrl_mps_vec[35];
             end
      4'h4 : begin
               grp2_ctrl_ams        <= ctrln_ams[36];
               grp2_sq_stat         <= ctrl36_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[36];
               grp2_max_mps         <= ctrl_mps_vec[36];
             end
      4'h5 : begin
               grp2_ctrl_ams        <= ctrln_ams[37];
               grp2_sq_stat         <= ctrl37_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[37];
               grp2_max_mps         <= ctrl_mps_vec[37];
             end
      4'h6 : begin
               grp2_ctrl_ams        <= ctrln_ams[38];
               grp2_sq_stat         <= ctrl38_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[38];
               grp2_max_mps         <= ctrl_mps_vec[38];
             end
      4'h7 : begin
               grp2_ctrl_ams        <= ctrln_ams[39];
               grp2_sq_stat         <= ctrl39_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[39];
               grp2_max_mps         <= ctrl_mps_vec[39];
             end
      4'h8 : begin
               grp2_ctrl_ams        <= ctrln_ams[40];
               grp2_sq_stat         <= ctrl40_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[40];
               grp2_max_mps         <= ctrl_mps_vec[40];
             end
      4'h9 : begin
               grp2_ctrl_ams        <= ctrln_ams[41];
               grp2_sq_stat         <= ctrl41_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[41];
               grp2_max_mps         <= ctrl_mps_vec[41];
             end
      4'hA : begin
               grp2_ctrl_ams        <= ctrln_ams[42];
               grp2_sq_stat         <= ctrl42_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[42];
               grp2_max_mps         <= ctrl_mps_vec[42];
             end
      4'hB : begin
               grp2_ctrl_ams        <= ctrln_ams[43];
               grp2_sq_stat         <= ctrl43_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[43];
               grp2_max_mps         <= ctrl_mps_vec[43];
             end
      4'hC : begin
               grp2_ctrl_ams        <= ctrln_ams[44];
               grp2_sq_stat         <= ctrl44_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[44];
               grp2_max_mps         <= ctrl_mps_vec[44];
             end
      4'hD : begin
               grp2_ctrl_ams        <= ctrln_ams[45];
               grp2_sq_stat         <= ctrl45_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[45];
               grp2_max_mps         <= ctrl_mps_vec[45];
             end
      4'hE : begin
               grp2_ctrl_ams        <= ctrln_ams[46];
               grp2_sq_stat         <= ctrl46_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[46];
               grp2_max_mps         <= ctrl_mps_vec[46];
             end
      4'hF : begin
               grp2_ctrl_ams        <= ctrln_ams[47];
               grp2_sq_stat         <= ctrl47_sq_stat;
               grp2_admin_have_cmd  <= admin_sq_no_empty[47];
               grp2_max_mps         <= ctrl_mps_vec[47];
             end
      default : begin
                grp2_ctrl_ams        <= ctrln_ams[32];
                grp2_sq_stat         <= ctrl32_sq_stat;
                grp2_admin_have_cmd  <= admin_sq_no_empty[32];
                grp2_max_mps         <= ctrl_mps_vec[32];
                end
    endcase
  end
  else begin
    grp2_ctrl_ams        <= grp2_ctrl_ams      ;
    grp2_sq_stat         <= grp2_sq_stat       ;
    grp2_admin_have_cmd  <= grp2_admin_have_cmd;
    grp2_max_mps         <= grp2_max_mps       ;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp3_ctrl_ams        <= 3'b0;
    grp3_sq_stat         <= 257'h0;
    grp3_admin_have_cmd  <= 1'b0;
    grp3_max_mps         <= 4'h0;
  end
  else if(ctrln_arb_gnt) begin
    case (ctrln_arb_sel[3:0])
      4'h0 : begin
               grp3_ctrl_ams        <= ctrln_ams[48];
               grp3_sq_stat         <= ctrl48_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[48];
               grp3_max_mps         <= ctrl_mps_vec[48];
             end
      4'h1 : begin
               grp3_ctrl_ams        <= ctrln_ams[49];
               grp3_sq_stat         <= ctrl49_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[49];
               grp3_max_mps         <= ctrl_mps_vec[49];
             end
      4'h2 : begin
               grp3_ctrl_ams        <= ctrln_ams[50];
               grp3_sq_stat         <= ctrl50_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[50];
               grp3_max_mps         <= ctrl_mps_vec[50];
             end
      4'h3 : begin
               grp3_ctrl_ams        <= ctrln_ams[51];
               grp3_sq_stat         <= ctrl51_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[51];
               grp3_max_mps         <= ctrl_mps_vec[51];
             end
      4'h4 : begin
               grp3_ctrl_ams        <= ctrln_ams[52];
               grp3_sq_stat         <= ctrl52_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[52];
               grp3_max_mps         <= ctrl_mps_vec[52];
             end
      4'h5 : begin
               grp3_ctrl_ams        <= ctrln_ams[53];
               grp3_sq_stat         <= ctrl53_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[53];
               grp3_max_mps         <= ctrl_mps_vec[53];
             end
      4'h6 : begin
               grp3_ctrl_ams        <= ctrln_ams[54];
               grp3_sq_stat         <= ctrl54_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[54];
               grp3_max_mps         <= ctrl_mps_vec[54];
             end
      4'h7 : begin
               grp3_ctrl_ams        <= ctrln_ams[55];
               grp3_sq_stat         <= ctrl55_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[55];
               grp3_max_mps         <= ctrl_mps_vec[55];
             end
      4'h8 : begin
               grp3_ctrl_ams        <= ctrln_ams[56];
               grp3_sq_stat         <= ctrl56_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[56];
               grp3_max_mps         <= ctrl_mps_vec[56];
             end
      4'h9 : begin
               grp3_ctrl_ams        <= ctrln_ams[57];
               grp3_sq_stat         <= ctrl57_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[57];
               grp3_max_mps         <= ctrl_mps_vec[57];
             end
      4'hA : begin
               grp3_ctrl_ams        <= ctrln_ams[58];
               grp3_sq_stat         <= ctrl58_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[58];
               grp3_max_mps         <= ctrl_mps_vec[58];
             end
      4'hB : begin
               grp3_ctrl_ams        <= ctrln_ams[59];
               grp3_sq_stat         <= ctrl59_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[59];
               grp3_max_mps         <= ctrl_mps_vec[59];
             end
      4'hC : begin
               grp3_ctrl_ams        <= ctrln_ams[60];
               grp3_sq_stat         <= ctrl60_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[60];
               grp3_max_mps         <= ctrl_mps_vec[60];
             end
      4'hD : begin
               grp3_ctrl_ams        <= ctrln_ams[61];
               grp3_sq_stat         <= ctrl61_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[61];
               grp3_max_mps         <= ctrl_mps_vec[61];
             end
      4'hE : begin
               grp3_ctrl_ams        <= ctrln_ams[62];
               grp3_sq_stat         <= ctrl62_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[62];
               grp3_max_mps         <= ctrl_mps_vec[62];
             end
      4'hF : begin
               grp3_ctrl_ams        <= ctrln_ams[63];
               grp3_sq_stat         <= ctrl63_sq_stat;
               grp3_admin_have_cmd  <= admin_sq_no_empty[63];
               grp3_max_mps         <= ctrl_mps_vec[63];
             end
      default : begin
                grp3_ctrl_ams        <= ctrln_ams[48];
                grp3_sq_stat         <= ctrl48_sq_stat;
                grp3_admin_have_cmd  <= admin_sq_no_empty[48];
                grp3_max_mps         <= ctrl_mps_vec[48];
                end
    endcase
  end
  else begin
    grp3_ctrl_ams        <= grp3_ctrl_ams      ;
    grp3_sq_stat         <= grp3_sq_stat       ;
    grp3_admin_have_cmd  <= grp3_admin_have_cmd;
    grp3_max_mps         <= grp3_max_mps       ;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp4_ctrl_ams        <= 3'b0;
    grp4_sq_stat         <= 257'h0;
    grp4_admin_have_cmd  <= 1'b0;
    grp4_max_mps         <= 4'h0;
  end
  else if(ctrln_arb_gnt) begin
    case (ctrln_arb_sel[3:0])
      4'h0 : begin
               grp4_ctrl_ams        <= ctrln_ams[64];
               grp4_sq_stat         <= ctrl64_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[64];
               grp4_max_mps         <= ctrl_mps_vec[64];
             end
      4'h1 : begin
               grp4_ctrl_ams        <= ctrln_ams[65];
               grp4_sq_stat         <= ctrl65_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[65];
               grp4_max_mps         <= ctrl_mps_vec[65];
             end
      4'h2 : begin
               grp4_ctrl_ams        <= ctrln_ams[66];
               grp4_sq_stat         <= ctrl66_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[66];
               grp4_max_mps         <= ctrl_mps_vec[66];
             end
      4'h3 : begin
               grp4_ctrl_ams        <= ctrln_ams[67];
               grp4_sq_stat         <= ctrl67_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[67];
               grp4_max_mps         <= ctrl_mps_vec[67];
             end
      4'h4 : begin
               grp4_ctrl_ams        <= ctrln_ams[68];
               grp4_sq_stat         <= ctrl68_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[68];
               grp4_max_mps         <= ctrl_mps_vec[68];
             end
      4'h5 : begin
               grp4_ctrl_ams        <= ctrln_ams[69];
               grp4_sq_stat         <= ctrl69_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[69];
               grp4_max_mps         <= ctrl_mps_vec[69];
             end
      4'h6 : begin
               grp4_ctrl_ams        <= ctrln_ams[70];
               grp4_sq_stat         <= ctrl70_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[70];
               grp4_max_mps         <= ctrl_mps_vec[70];
             end
      4'h7 : begin
               grp4_ctrl_ams        <= ctrln_ams[71];
               grp4_sq_stat         <= ctrl71_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[71];
               grp4_max_mps         <= ctrl_mps_vec[71];
             end
      4'h8 : begin
               grp4_ctrl_ams        <= ctrln_ams[72];
               grp4_sq_stat         <= ctrl72_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[72];
               grp4_max_mps         <= ctrl_mps_vec[72];
             end
      4'h9 : begin
               grp4_ctrl_ams        <= ctrln_ams[73];
               grp4_sq_stat         <= ctrl73_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[73];
               grp4_max_mps         <= ctrl_mps_vec[73];
             end
      4'hA : begin
               grp4_ctrl_ams        <= ctrln_ams[74];
               grp4_sq_stat         <= ctrl74_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[74];
               grp4_max_mps         <= ctrl_mps_vec[74];
             end
      4'hB : begin
               grp4_ctrl_ams        <= ctrln_ams[75];
               grp4_sq_stat         <= ctrl75_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[75];
               grp4_max_mps         <= ctrl_mps_vec[75];
             end
      4'hC : begin
               grp4_ctrl_ams        <= ctrln_ams[76];
               grp4_sq_stat         <= ctrl76_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[76];
               grp4_max_mps         <= ctrl_mps_vec[76];
             end
      4'hD : begin
               grp4_ctrl_ams        <= ctrln_ams[77];
               grp4_sq_stat         <= ctrl77_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[77];
               grp4_max_mps         <= ctrl_mps_vec[77];
             end
      4'hE : begin
               grp4_ctrl_ams        <= ctrln_ams[78];
               grp4_sq_stat         <= ctrl78_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[78];
               grp4_max_mps         <= ctrl_mps_vec[78];
             end
      4'hF : begin
               grp4_ctrl_ams        <= ctrln_ams[79];
               grp4_sq_stat         <= ctrl79_sq_stat;
               grp4_admin_have_cmd  <= admin_sq_no_empty[79];
               grp4_max_mps         <= ctrl_mps_vec[79];
             end
      default : begin
                grp4_ctrl_ams        <= ctrln_ams[64];
                grp4_sq_stat         <= ctrl64_sq_stat;
                grp4_admin_have_cmd  <= admin_sq_no_empty[64];
                grp4_max_mps         <= ctrl_mps_vec[64];
                end
    endcase
  end
  else begin
    grp4_ctrl_ams        <= grp4_ctrl_ams      ;
    grp4_sq_stat         <= grp4_sq_stat       ;
    grp4_admin_have_cmd  <= grp4_admin_have_cmd;
    grp4_max_mps         <= grp4_max_mps       ;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp5_ctrl_ams        <= 3'b0;
    grp5_sq_stat         <= 257'h0;
    grp5_admin_have_cmd  <= 1'b0;
    grp5_max_mps         <= 4'h0;
  end
  else if(ctrln_arb_gnt) begin
    case (ctrln_arb_sel[3:0])
      4'h0 : begin
               grp5_ctrl_ams        <= ctrln_ams[80];
               grp5_sq_stat         <= ctrl80_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[80];
               grp5_max_mps         <= ctrl_mps_vec[80];
             end
      4'h1 : begin
               grp5_ctrl_ams        <= ctrln_ams[81];
               grp5_sq_stat         <= ctrl81_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[81];
               grp5_max_mps         <= ctrl_mps_vec[81];
             end
      4'h2 : begin
               grp5_ctrl_ams        <= ctrln_ams[82];
               grp5_sq_stat         <= ctrl82_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[82];
               grp5_max_mps         <= ctrl_mps_vec[82];
             end
      4'h3 : begin
               grp5_ctrl_ams        <= ctrln_ams[83];
               grp5_sq_stat         <= ctrl83_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[83];
               grp5_max_mps         <= ctrl_mps_vec[83];
             end
      4'h4 : begin
               grp5_ctrl_ams        <= ctrln_ams[84];
               grp5_sq_stat         <= ctrl84_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[84];
               grp5_max_mps         <= ctrl_mps_vec[84];
             end
      4'h5 : begin
               grp5_ctrl_ams        <= ctrln_ams[85];
               grp5_sq_stat         <= ctrl85_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[85];
               grp5_max_mps         <= ctrl_mps_vec[85];
             end
      4'h6 : begin
               grp5_ctrl_ams        <= ctrln_ams[86];
               grp5_sq_stat         <= ctrl86_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[86];
               grp5_max_mps         <= ctrl_mps_vec[86];
             end
      4'h7 : begin
               grp5_ctrl_ams        <= ctrln_ams[87];
               grp5_sq_stat         <= ctrl87_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[87];
               grp5_max_mps         <= ctrl_mps_vec[87];
             end
      4'h8 : begin
               grp5_ctrl_ams        <= ctrln_ams[88];
               grp5_sq_stat         <= ctrl88_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[88];
               grp5_max_mps         <= ctrl_mps_vec[88];
             end
      4'h9 : begin
               grp5_ctrl_ams        <= ctrln_ams[89];
               grp5_sq_stat         <= ctrl89_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[89];
               grp5_max_mps         <= ctrl_mps_vec[89];
             end
      4'hA : begin
               grp5_ctrl_ams        <= ctrln_ams[90];
               grp5_sq_stat         <= ctrl90_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[90];
               grp5_max_mps         <= ctrl_mps_vec[90];
             end
      4'hB : begin
               grp5_ctrl_ams        <= ctrln_ams[91];
               grp5_sq_stat         <= ctrl91_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[91];
               grp5_max_mps         <= ctrl_mps_vec[91];
             end
      4'hC : begin
               grp5_ctrl_ams        <= ctrln_ams[92];
               grp5_sq_stat         <= ctrl92_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[92];
               grp5_max_mps         <= ctrl_mps_vec[92];
             end
      4'hD : begin
               grp5_ctrl_ams        <= ctrln_ams[93];
               grp5_sq_stat         <= ctrl93_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[93];
               grp5_max_mps         <= ctrl_mps_vec[93];
             end
      4'hE : begin
               grp5_ctrl_ams        <= ctrln_ams[94];
               grp5_sq_stat         <= ctrl94_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[94];
               grp5_max_mps         <= ctrl_mps_vec[94];
             end
      4'hF : begin
               grp5_ctrl_ams        <= ctrln_ams[95];
               grp5_sq_stat         <= ctrl95_sq_stat;
               grp5_admin_have_cmd  <= admin_sq_no_empty[95];
               grp5_max_mps         <= ctrl_mps_vec[95];
             end
      default : begin
                grp5_ctrl_ams        <= ctrln_ams[80];
                grp5_sq_stat         <= ctrl80_sq_stat;
                grp5_admin_have_cmd  <= admin_sq_no_empty[80];
                grp5_max_mps         <= ctrl_mps_vec[80];
                end
    endcase
  end
  else begin
    grp5_ctrl_ams        <= grp5_ctrl_ams      ;
    grp5_sq_stat         <= grp5_sq_stat       ;
    grp5_admin_have_cmd  <= grp5_admin_have_cmd;
    grp5_max_mps         <= grp5_max_mps       ;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp6_ctrl_ams        <= 3'b0;
    grp6_sq_stat         <= 257'h0;
    grp6_admin_have_cmd  <= 1'b0;
    grp6_max_mps         <= 4'h0;
  end
  else if(ctrln_arb_gnt) begin
    case (ctrln_arb_sel[3:0])
      4'h0 : begin
               grp6_ctrl_ams        <= ctrln_ams[96];
               grp6_sq_stat         <= ctrl96_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[96];
               grp6_max_mps         <= ctrl_mps_vec[96];
             end
      4'h1 : begin
               grp6_ctrl_ams        <= ctrln_ams[97];
               grp6_sq_stat         <= ctrl97_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[97];
               grp6_max_mps         <= ctrl_mps_vec[97];
             end
      4'h2 : begin
               grp6_ctrl_ams        <= ctrln_ams[98];
               grp6_sq_stat         <= ctrl98_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[98];
               grp6_max_mps         <= ctrl_mps_vec[98];
             end
      4'h3 : begin
               grp6_ctrl_ams        <= ctrln_ams[99];
               grp6_sq_stat         <= ctrl99_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[99];
               grp6_max_mps         <= ctrl_mps_vec[99];
             end
      4'h4 : begin
               grp6_ctrl_ams        <= ctrln_ams[100];
               grp6_sq_stat         <= ctrl100_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[100];
               grp6_max_mps         <= ctrl_mps_vec[100];
             end
      4'h5 : begin
               grp6_ctrl_ams        <= ctrln_ams[101];
               grp6_sq_stat         <= ctrl101_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[101];
               grp6_max_mps         <= ctrl_mps_vec[101];
             end
      4'h6 : begin
               grp6_ctrl_ams        <= ctrln_ams[102];
               grp6_sq_stat         <= ctrl102_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[102];
               grp6_max_mps         <= ctrl_mps_vec[102];
             end
      4'h7 : begin
               grp6_ctrl_ams        <= ctrln_ams[103];
               grp6_sq_stat         <= ctrl103_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[103];
               grp6_max_mps         <= ctrl_mps_vec[103];
             end
      4'h8 : begin
               grp6_ctrl_ams        <= ctrln_ams[104];
               grp6_sq_stat         <= ctrl104_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[104];
               grp6_max_mps         <= ctrl_mps_vec[104];
             end
      4'h9 : begin
               grp6_ctrl_ams        <= ctrln_ams[105];
               grp6_sq_stat         <= ctrl105_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[105];
               grp6_max_mps         <= ctrl_mps_vec[105];
             end
      4'hA : begin
               grp6_ctrl_ams        <= ctrln_ams[106];
               grp6_sq_stat         <= ctrl106_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[106];
               grp6_max_mps         <= ctrl_mps_vec[106];
             end
      4'hB : begin
               grp6_ctrl_ams        <= ctrln_ams[107];
               grp6_sq_stat         <= ctrl107_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[107];
               grp6_max_mps         <= ctrl_mps_vec[107];
             end
      4'hC : begin
               grp6_ctrl_ams        <= ctrln_ams[108];
               grp6_sq_stat         <= ctrl108_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[108];
               grp6_max_mps         <= ctrl_mps_vec[108];
             end
      4'hD : begin
               grp6_ctrl_ams        <= ctrln_ams[109];
               grp6_sq_stat         <= ctrl109_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[109];
               grp6_max_mps         <= ctrl_mps_vec[109];
             end
      4'hE : begin
               grp6_ctrl_ams        <= ctrln_ams[110];
               grp6_sq_stat         <= ctrl110_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[110];
               grp6_max_mps         <= ctrl_mps_vec[110];
             end
      4'hF : begin
               grp6_ctrl_ams        <= ctrln_ams[111];
               grp6_sq_stat         <= ctrl111_sq_stat;
               grp6_admin_have_cmd  <= admin_sq_no_empty[111];
               grp6_max_mps         <= ctrl_mps_vec[111];
             end
      default : begin
                grp6_ctrl_ams        <= ctrln_ams[96];
                grp6_sq_stat         <= ctrl96_sq_stat;
                grp6_admin_have_cmd  <= admin_sq_no_empty[96];
                grp6_max_mps         <= ctrl_mps_vec[96];
                end
    endcase
  end
  else begin
    grp6_ctrl_ams        <= grp6_ctrl_ams      ;
    grp6_sq_stat         <= grp6_sq_stat       ;
    grp6_admin_have_cmd  <= grp6_admin_have_cmd;
    grp6_max_mps         <= grp6_max_mps       ;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp7_ctrl_ams        <= 3'b0;
    grp7_sq_stat         <= 257'h0;
    grp7_admin_have_cmd  <= 1'b0;
    grp7_max_mps         <= 4'h0;
  end
  else if(ctrln_arb_gnt) begin
    case (ctrln_arb_sel[3:0])
      4'h0 : begin
               grp7_ctrl_ams        <= ctrln_ams[112];
               grp7_sq_stat         <= ctrl112_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[112];
               grp7_max_mps         <= ctrl_mps_vec[112];
             end
      4'h1 : begin
               grp7_ctrl_ams        <= ctrln_ams[113];
               grp7_sq_stat         <= ctrl113_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[113];
               grp7_max_mps         <= ctrl_mps_vec[113];
             end
      4'h2 : begin
               grp7_ctrl_ams        <= ctrln_ams[114];
               grp7_sq_stat         <= ctrl114_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[114];
               grp7_max_mps         <= ctrl_mps_vec[114];
             end
      4'h3 : begin
               grp7_ctrl_ams        <= ctrln_ams[115];
               grp7_sq_stat         <= ctrl115_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[115];
               grp7_max_mps         <= ctrl_mps_vec[115];
             end
      4'h4 : begin
               grp7_ctrl_ams        <= ctrln_ams[116];
               grp7_sq_stat         <= ctrl116_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[116];
               grp7_max_mps         <= ctrl_mps_vec[116];
             end
      4'h5 : begin
               grp7_ctrl_ams        <= ctrln_ams[117];
               grp7_sq_stat         <= ctrl117_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[117];
               grp7_max_mps         <= ctrl_mps_vec[117];
             end
      4'h6 : begin
               grp7_ctrl_ams        <= ctrln_ams[118];
               grp7_sq_stat         <= ctrl118_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[118];
               grp7_max_mps         <= ctrl_mps_vec[118];
             end
      4'h7 : begin
               grp7_ctrl_ams        <= ctrln_ams[119];
               grp7_sq_stat         <= ctrl119_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[119];
               grp7_max_mps         <= ctrl_mps_vec[119];
             end
      4'h8 : begin
               grp7_ctrl_ams        <= ctrln_ams[120];
               grp7_sq_stat         <= ctrl120_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[120];
               grp7_max_mps         <= ctrl_mps_vec[120];
             end
      4'h9 : begin
               grp7_ctrl_ams        <= ctrln_ams[121];
               grp7_sq_stat         <= ctrl121_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[121];
               grp7_max_mps         <= ctrl_mps_vec[121];
             end
      4'hA : begin
               grp7_ctrl_ams        <= ctrln_ams[122];
               grp7_sq_stat         <= ctrl122_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[122];
               grp7_max_mps         <= ctrl_mps_vec[122];
             end
      4'hB : begin
               grp7_ctrl_ams        <= ctrln_ams[123];
               grp7_sq_stat         <= ctrl123_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[123];
               grp7_max_mps         <= ctrl_mps_vec[123];
             end
      4'hC : begin
               grp7_ctrl_ams        <= ctrln_ams[124];
               grp7_sq_stat         <= ctrl124_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[124];
               grp7_max_mps         <= ctrl_mps_vec[124];
             end
      4'hD : begin
               grp7_ctrl_ams        <= ctrln_ams[125];
               grp7_sq_stat         <= ctrl125_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[125];
               grp7_max_mps         <= ctrl_mps_vec[125];
             end
      4'hE : begin
               grp7_ctrl_ams        <= ctrln_ams[126];
               grp7_sq_stat         <= ctrl126_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[126];
               grp7_max_mps         <= ctrl_mps_vec[126];
             end
      4'hF : begin
               grp7_ctrl_ams        <= ctrln_ams[127];
               grp7_sq_stat         <= ctrl127_sq_stat;
               grp7_admin_have_cmd  <= admin_sq_no_empty[127];
               grp7_max_mps         <= ctrl_mps_vec[127];
             end
      default : begin
                grp7_ctrl_ams        <= ctrln_ams[112];
                grp7_sq_stat         <= ctrl112_sq_stat;
                grp7_admin_have_cmd  <= admin_sq_no_empty[112];
                grp7_max_mps         <= ctrl_mps_vec[112];
                end
    endcase
  end
  else begin
    grp7_ctrl_ams        <= grp7_ctrl_ams      ;
    grp7_sq_stat         <= grp7_sq_stat       ;
    grp7_admin_have_cmd  <= grp7_admin_have_cmd;
    grp7_max_mps         <= grp7_max_mps       ;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sel_ctrl_ams         <= 3'b0;
    sel_sq_stat          <= 257'h0;
    ctrln_admin_have_cmd <= 1'b0;
    sel_max_mps          <= 4'h0;
  end
  else if(ctrln_arb_gnt_d1) begin
    case (ctrln_arb_sel[6:4])
      3'h0 : begin
               sel_ctrl_ams         <= grp0_ctrl_ams;
               sel_sq_stat          <= grp0_sq_stat;
               ctrln_admin_have_cmd <= grp0_admin_have_cmd;
               sel_max_mps          <= grp0_max_mps        ;
             end
      3'h1 : begin
               sel_ctrl_ams         <= grp1_ctrl_ams;
               sel_sq_stat          <= grp1_sq_stat;
               ctrln_admin_have_cmd <= grp1_admin_have_cmd;
               sel_max_mps          <= grp1_max_mps        ;
             end
      3'h2 : begin
               sel_ctrl_ams         <= grp2_ctrl_ams;
               sel_sq_stat          <= grp2_sq_stat;
               ctrln_admin_have_cmd <= grp2_admin_have_cmd;
               sel_max_mps          <= grp2_max_mps        ;
             end
      3'h3 : begin
               sel_ctrl_ams         <= grp3_ctrl_ams;
               sel_sq_stat          <= grp3_sq_stat;
               ctrln_admin_have_cmd <= grp3_admin_have_cmd;
               sel_max_mps          <= grp3_max_mps        ;
             end
      3'h4 : begin
               sel_ctrl_ams         <= grp4_ctrl_ams;
               sel_sq_stat          <= grp4_sq_stat;
               ctrln_admin_have_cmd <= grp4_admin_have_cmd;
               sel_max_mps          <= grp4_max_mps        ;
             end
      3'h5 : begin
               sel_ctrl_ams         <= grp5_ctrl_ams;
               sel_sq_stat          <= grp5_sq_stat;
               ctrln_admin_have_cmd <= grp5_admin_have_cmd;
               sel_max_mps          <= grp5_max_mps        ;
             end
      3'h6 : begin
               sel_ctrl_ams         <= grp6_ctrl_ams;
               sel_sq_stat          <= grp6_sq_stat;
               ctrln_admin_have_cmd <= grp6_admin_have_cmd;
               sel_max_mps          <= grp6_max_mps        ;
             end
      3'h7 : begin
               sel_ctrl_ams         <= grp7_ctrl_ams;
               sel_sq_stat          <= grp7_sq_stat;
               ctrln_admin_have_cmd <= grp7_admin_have_cmd;
               sel_max_mps          <= grp7_max_mps        ;
             end
      default : begin
                  sel_ctrl_ams         <= grp0_ctrl_ams;
                  sel_sq_stat          <= grp0_sq_stat;
                  ctrln_admin_have_cmd <= grp0_admin_have_cmd;
                  sel_max_mps          <= grp0_max_mps        ;
                end
    endcase
  end
  else begin
    sel_ctrl_ams         <= sel_ctrl_ams        ;
    sel_sq_stat          <= sel_sq_stat         ;
    ctrln_admin_have_cmd <= ctrln_admin_have_cmd;
    sel_max_mps          <= sel_max_mps        ;
  end
end






always @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sel_hi_wt  <= 8'h0;
    sel_med_wt <= 8'h0;
    sel_low_wt <= 8'h0;
    sel_ab     <= 3'b0;
    sel_ctrl_burst_max <= 8'h0;
  end
  else if(ctrln_arb_gnt) begin
    sel_hi_wt  <= ctrln_wrr_hi_wt [ctrln_arb_sel[6:0]];
    sel_med_wt <= ctrln_wrr_med_wt[ctrln_arb_sel[6:0]];
    sel_low_wt <= ctrln_wrr_low_wt[ctrln_arb_sel[6:0]];
    sel_ab     <= ctrln_wrr_ab     [ctrln_arb_sel[6:0]];
    sel_ctrl_burst_max <= ctrln_wrr_ctrl_burst_max;
  end
  else begin
    sel_hi_wt  <= sel_hi_wt;
    sel_med_wt <= sel_med_wt;
    sel_low_wt <= sel_low_wt;
    sel_ab     <= sel_ab;
    sel_ctrl_burst_max <= sel_ctrl_burst_max;
  end
end

wire wrr_arb_en = (current_fetch_state == `SQ_FETCH_PRI_SEL) & (sel_ctrl_ams == 3'h1);



wire wrr_cmd_done = (current_fetch_state == `SQ_FETCH_CMD_ACK) & sq_rd_ack & (sel_ctrl_ams == 3'h1);




nvmc_wrr_arbiter257 sq_wrr_arb (
    .clk                 (clk          ),
    .rst_n               (rst_n        ),
    .nvmc_wrr_arb_en     (wrr_arb_en   ),
    .nvmc_wrr_req        (sel_sq_stat  ),
    .nvmc_wrr_pri_urgent (sq_pri_urgent),
    .nvmc_wrr_pri_high   (sq_pri_high  ),
    .nvmc_wrr_pri_medium (sq_pri_medium),
    .nvmc_wrr_pri_low    (sq_pri_low   ),
    .nvmc_wrr_hi_wt      (sel_hi_wt    ),
    .nvmc_wrr_med_wt     (sel_med_wt   ),
    .nvmc_wrr_low_wt     (sel_low_wt   ),
    .nvmc_wrr_cmd_done   (wrr_cmd_done ),
    .nvmc_wrr_gnt        (sq_wrr_gnt   ),
    .nvmc_wrr_sel        (sq_wrr_sel   ),
    .nvmc_wrr_class      (sq_wrr_class ),
    .nvmc_wrr_rem_wt     (sq_wrr_rem_wt)
);


always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sq_sel_start_d1 <= 1'b0;
  end
  else if (sq_sel_start) begin
    sq_sel_start_d1 <= 1'b1;
  end
  else
    sq_sel_start_d1 <= 1'b0;
end


genvar j;
generate
  for(j = 0; j < 257; j = j + 1) begin : sqn_req
    assign next_sq_arb_req[j] = !(sq_arb_req[j] & sq_arb_gnt) & (current_fetch_state==`SQ_FETCH_PRI_SEL & sel_sq_stat[j]);

    always @(posedge clk or negedge rst_n) begin
      if(~rst_n)
        sq_arb_req[j] <= 1'b0;
      else if((sq_arb_req[j] & sq_arb_gnt) | (current_fetch_state==`SQ_FETCH_PRI_SEL & sel_sq_stat[j]))
        sq_arb_req[j] <= next_sq_arb_req[j];
      else
        sq_arb_req[j] <= sq_arb_req[j];
    end


  end
endgenerate

wire         nvmc_arb_gnt_0;
assign sq_arb_gnt = nvmc_arb_gnt_0;
wire [8:0]   nvmc_arb_sel_0;
assign sq_arb_sel = nvmc_arb_sel_0;
wire nvmc_arb_req_0_1 = sq_arb_req[0];
wire nvmc_arb_req_1_1 = sq_arb_req[1];
wire nvmc_arb_req_2_1 = sq_arb_req[2];
wire nvmc_arb_req_3_1 = sq_arb_req[3];
wire nvmc_arb_req_4_1 = sq_arb_req[4];
wire nvmc_arb_req_5_1 = sq_arb_req[5];
wire nvmc_arb_req_6_1 = sq_arb_req[6];
wire nvmc_arb_req_7_1 = sq_arb_req[7];
wire nvmc_arb_req_8_1 = sq_arb_req[8];
wire nvmc_arb_req_9_1 = sq_arb_req[9];
wire nvmc_arb_req_10_1 = sq_arb_req[10];
wire nvmc_arb_req_11_1 = sq_arb_req[11];
wire nvmc_arb_req_12_1 = sq_arb_req[12];
wire nvmc_arb_req_13_1 = sq_arb_req[13];
wire nvmc_arb_req_14_1 = sq_arb_req[14];
wire nvmc_arb_req_15_1 = sq_arb_req[15];
wire nvmc_arb_req_16_1 = sq_arb_req[16];
wire nvmc_arb_req_17_1 = sq_arb_req[17];
wire nvmc_arb_req_18_1 = sq_arb_req[18];
wire nvmc_arb_req_19_1 = sq_arb_req[19];
wire nvmc_arb_req_20_1 = sq_arb_req[20];
wire nvmc_arb_req_21_1 = sq_arb_req[21];
wire nvmc_arb_req_22_1 = sq_arb_req[22];
wire nvmc_arb_req_23_1 = sq_arb_req[23];
wire nvmc_arb_req_24_1 = sq_arb_req[24];
wire nvmc_arb_req_25_1 = sq_arb_req[25];
wire nvmc_arb_req_26_1 = sq_arb_req[26];
wire nvmc_arb_req_27_1 = sq_arb_req[27];
wire nvmc_arb_req_28_1 = sq_arb_req[28];
wire nvmc_arb_req_29_1 = sq_arb_req[29];
wire nvmc_arb_req_30_1 = sq_arb_req[30];
wire nvmc_arb_req_31_1 = sq_arb_req[31];
wire nvmc_arb_req_32_1 = sq_arb_req[32];
wire nvmc_arb_req_33_1 = sq_arb_req[33];
wire nvmc_arb_req_34_1 = sq_arb_req[34];
wire nvmc_arb_req_35_1 = sq_arb_req[35];
wire nvmc_arb_req_36_1 = sq_arb_req[36];
wire nvmc_arb_req_37_1 = sq_arb_req[37];
wire nvmc_arb_req_38_1 = sq_arb_req[38];
wire nvmc_arb_req_39_1 = sq_arb_req[39];
wire nvmc_arb_req_40_1 = sq_arb_req[40];
wire nvmc_arb_req_41_1 = sq_arb_req[41];
wire nvmc_arb_req_42_1 = sq_arb_req[42];
wire nvmc_arb_req_43_1 = sq_arb_req[43];
wire nvmc_arb_req_44_1 = sq_arb_req[44];
wire nvmc_arb_req_45_1 = sq_arb_req[45];
wire nvmc_arb_req_46_1 = sq_arb_req[46];
wire nvmc_arb_req_47_1 = sq_arb_req[47];
wire nvmc_arb_req_48_1 = sq_arb_req[48];
wire nvmc_arb_req_49_1 = sq_arb_req[49];
wire nvmc_arb_req_50_1 = sq_arb_req[50];
wire nvmc_arb_req_51_1 = sq_arb_req[51];
wire nvmc_arb_req_52_1 = sq_arb_req[52];
wire nvmc_arb_req_53_1 = sq_arb_req[53];
wire nvmc_arb_req_54_1 = sq_arb_req[54];
wire nvmc_arb_req_55_1 = sq_arb_req[55];
wire nvmc_arb_req_56_1 = sq_arb_req[56];
wire nvmc_arb_req_57_1 = sq_arb_req[57];
wire nvmc_arb_req_58_1 = sq_arb_req[58];
wire nvmc_arb_req_59_1 = sq_arb_req[59];
wire nvmc_arb_req_60_1 = sq_arb_req[60];
wire nvmc_arb_req_61_1 = sq_arb_req[61];
wire nvmc_arb_req_62_1 = sq_arb_req[62];
wire nvmc_arb_req_63_1 = sq_arb_req[63];
wire nvmc_arb_req_64_1 = sq_arb_req[64];
wire nvmc_arb_req_65_1 = sq_arb_req[65];
wire nvmc_arb_req_66_1 = sq_arb_req[66];
wire nvmc_arb_req_67_1 = sq_arb_req[67];
wire nvmc_arb_req_68_1 = sq_arb_req[68];
wire nvmc_arb_req_69_1 = sq_arb_req[69];
wire nvmc_arb_req_70_1 = sq_arb_req[70];
wire nvmc_arb_req_71_1 = sq_arb_req[71];
wire nvmc_arb_req_72_1 = sq_arb_req[72];
wire nvmc_arb_req_73_1 = sq_arb_req[73];
wire nvmc_arb_req_74_1 = sq_arb_req[74];
wire nvmc_arb_req_75_1 = sq_arb_req[75];
wire nvmc_arb_req_76_1 = sq_arb_req[76];
wire nvmc_arb_req_77_1 = sq_arb_req[77];
wire nvmc_arb_req_78_1 = sq_arb_req[78];
wire nvmc_arb_req_79_1 = sq_arb_req[79];
wire nvmc_arb_req_80_1 = sq_arb_req[80];
wire nvmc_arb_req_81_1 = sq_arb_req[81];
wire nvmc_arb_req_82_1 = sq_arb_req[82];
wire nvmc_arb_req_83_1 = sq_arb_req[83];
wire nvmc_arb_req_84_1 = sq_arb_req[84];
wire nvmc_arb_req_85_1 = sq_arb_req[85];
wire nvmc_arb_req_86_1 = sq_arb_req[86];
wire nvmc_arb_req_87_1 = sq_arb_req[87];
wire nvmc_arb_req_88_1 = sq_arb_req[88];
wire nvmc_arb_req_89_1 = sq_arb_req[89];
wire nvmc_arb_req_90_1 = sq_arb_req[90];
wire nvmc_arb_req_91_1 = sq_arb_req[91];
wire nvmc_arb_req_92_1 = sq_arb_req[92];
wire nvmc_arb_req_93_1 = sq_arb_req[93];
wire nvmc_arb_req_94_1 = sq_arb_req[94];
wire nvmc_arb_req_95_1 = sq_arb_req[95];
wire nvmc_arb_req_96_1 = sq_arb_req[96];
wire nvmc_arb_req_97_1 = sq_arb_req[97];
wire nvmc_arb_req_98_1 = sq_arb_req[98];
wire nvmc_arb_req_99_1 = sq_arb_req[99];
wire nvmc_arb_req_100_1 = sq_arb_req[100];
wire nvmc_arb_req_101_1 = sq_arb_req[101];
wire nvmc_arb_req_102_1 = sq_arb_req[102];
wire nvmc_arb_req_103_1 = sq_arb_req[103];
wire nvmc_arb_req_104_1 = sq_arb_req[104];
wire nvmc_arb_req_105_1 = sq_arb_req[105];
wire nvmc_arb_req_106_1 = sq_arb_req[106];
wire nvmc_arb_req_107_1 = sq_arb_req[107];
wire nvmc_arb_req_108_1 = sq_arb_req[108];
wire nvmc_arb_req_109_1 = sq_arb_req[109];
wire nvmc_arb_req_110_1 = sq_arb_req[110];
wire nvmc_arb_req_111_1 = sq_arb_req[111];
wire nvmc_arb_req_112_1 = sq_arb_req[112];
wire nvmc_arb_req_113_1 = sq_arb_req[113];
wire nvmc_arb_req_114_1 = sq_arb_req[114];
wire nvmc_arb_req_115_1 = sq_arb_req[115];
wire nvmc_arb_req_116_1 = sq_arb_req[116];
wire nvmc_arb_req_117_1 = sq_arb_req[117];
wire nvmc_arb_req_118_1 = sq_arb_req[118];
wire nvmc_arb_req_119_1 = sq_arb_req[119];
wire nvmc_arb_req_120_1 = sq_arb_req[120];
wire nvmc_arb_req_121_1 = sq_arb_req[121];
wire nvmc_arb_req_122_1 = sq_arb_req[122];
wire nvmc_arb_req_123_1 = sq_arb_req[123];
wire nvmc_arb_req_124_1 = sq_arb_req[124];
wire nvmc_arb_req_125_1 = sq_arb_req[125];
wire nvmc_arb_req_126_1 = sq_arb_req[126];
wire nvmc_arb_req_127_1 = sq_arb_req[127];
wire nvmc_arb_req_128_1 = sq_arb_req[128];
wire nvmc_arb_req_129_1 = sq_arb_req[129];
wire nvmc_arb_req_130_1 = sq_arb_req[130];
wire nvmc_arb_req_131_1 = sq_arb_req[131];
wire nvmc_arb_req_132_1 = sq_arb_req[132];
wire nvmc_arb_req_133_1 = sq_arb_req[133];
wire nvmc_arb_req_134_1 = sq_arb_req[134];
wire nvmc_arb_req_135_1 = sq_arb_req[135];
wire nvmc_arb_req_136_1 = sq_arb_req[136];
wire nvmc_arb_req_137_1 = sq_arb_req[137];
wire nvmc_arb_req_138_1 = sq_arb_req[138];
wire nvmc_arb_req_139_1 = sq_arb_req[139];
wire nvmc_arb_req_140_1 = sq_arb_req[140];
wire nvmc_arb_req_141_1 = sq_arb_req[141];
wire nvmc_arb_req_142_1 = sq_arb_req[142];
wire nvmc_arb_req_143_1 = sq_arb_req[143];
wire nvmc_arb_req_144_1 = sq_arb_req[144];
wire nvmc_arb_req_145_1 = sq_arb_req[145];
wire nvmc_arb_req_146_1 = sq_arb_req[146];
wire nvmc_arb_req_147_1 = sq_arb_req[147];
wire nvmc_arb_req_148_1 = sq_arb_req[148];
wire nvmc_arb_req_149_1 = sq_arb_req[149];
wire nvmc_arb_req_150_1 = sq_arb_req[150];
wire nvmc_arb_req_151_1 = sq_arb_req[151];
wire nvmc_arb_req_152_1 = sq_arb_req[152];
wire nvmc_arb_req_153_1 = sq_arb_req[153];
wire nvmc_arb_req_154_1 = sq_arb_req[154];
wire nvmc_arb_req_155_1 = sq_arb_req[155];
wire nvmc_arb_req_156_1 = sq_arb_req[156];
wire nvmc_arb_req_157_1 = sq_arb_req[157];
wire nvmc_arb_req_158_1 = sq_arb_req[158];
wire nvmc_arb_req_159_1 = sq_arb_req[159];
wire nvmc_arb_req_160_1 = sq_arb_req[160];
wire nvmc_arb_req_161_1 = sq_arb_req[161];
wire nvmc_arb_req_162_1 = sq_arb_req[162];
wire nvmc_arb_req_163_1 = sq_arb_req[163];
wire nvmc_arb_req_164_1 = sq_arb_req[164];
wire nvmc_arb_req_165_1 = sq_arb_req[165];
wire nvmc_arb_req_166_1 = sq_arb_req[166];
wire nvmc_arb_req_167_1 = sq_arb_req[167];
wire nvmc_arb_req_168_1 = sq_arb_req[168];
wire nvmc_arb_req_169_1 = sq_arb_req[169];
wire nvmc_arb_req_170_1 = sq_arb_req[170];
wire nvmc_arb_req_171_1 = sq_arb_req[171];
wire nvmc_arb_req_172_1 = sq_arb_req[172];
wire nvmc_arb_req_173_1 = sq_arb_req[173];
wire nvmc_arb_req_174_1 = sq_arb_req[174];
wire nvmc_arb_req_175_1 = sq_arb_req[175];
wire nvmc_arb_req_176_1 = sq_arb_req[176];
wire nvmc_arb_req_177_1 = sq_arb_req[177];
wire nvmc_arb_req_178_1 = sq_arb_req[178];
wire nvmc_arb_req_179_1 = sq_arb_req[179];
wire nvmc_arb_req_180_1 = sq_arb_req[180];
wire nvmc_arb_req_181_1 = sq_arb_req[181];
wire nvmc_arb_req_182_1 = sq_arb_req[182];
wire nvmc_arb_req_183_1 = sq_arb_req[183];
wire nvmc_arb_req_184_1 = sq_arb_req[184];
wire nvmc_arb_req_185_1 = sq_arb_req[185];
wire nvmc_arb_req_186_1 = sq_arb_req[186];
wire nvmc_arb_req_187_1 = sq_arb_req[187];
wire nvmc_arb_req_188_1 = sq_arb_req[188];
wire nvmc_arb_req_189_1 = sq_arb_req[189];
wire nvmc_arb_req_190_1 = sq_arb_req[190];
wire nvmc_arb_req_191_1 = sq_arb_req[191];
wire nvmc_arb_req_192_1 = sq_arb_req[192];
wire nvmc_arb_req_193_1 = sq_arb_req[193];
wire nvmc_arb_req_194_1 = sq_arb_req[194];
wire nvmc_arb_req_195_1 = sq_arb_req[195];
wire nvmc_arb_req_196_1 = sq_arb_req[196];
wire nvmc_arb_req_197_1 = sq_arb_req[197];
wire nvmc_arb_req_198_1 = sq_arb_req[198];
wire nvmc_arb_req_199_1 = sq_arb_req[199];
wire nvmc_arb_req_200_1 = sq_arb_req[200];
wire nvmc_arb_req_201_1 = sq_arb_req[201];
wire nvmc_arb_req_202_1 = sq_arb_req[202];
wire nvmc_arb_req_203_1 = sq_arb_req[203];
wire nvmc_arb_req_204_1 = sq_arb_req[204];
wire nvmc_arb_req_205_1 = sq_arb_req[205];
wire nvmc_arb_req_206_1 = sq_arb_req[206];
wire nvmc_arb_req_207_1 = sq_arb_req[207];
wire nvmc_arb_req_208_1 = sq_arb_req[208];
wire nvmc_arb_req_209_1 = sq_arb_req[209];
wire nvmc_arb_req_210_1 = sq_arb_req[210];
wire nvmc_arb_req_211_1 = sq_arb_req[211];
wire nvmc_arb_req_212_1 = sq_arb_req[212];
wire nvmc_arb_req_213_1 = sq_arb_req[213];
wire nvmc_arb_req_214_1 = sq_arb_req[214];
wire nvmc_arb_req_215_1 = sq_arb_req[215];
wire nvmc_arb_req_216_1 = sq_arb_req[216];
wire nvmc_arb_req_217_1 = sq_arb_req[217];
wire nvmc_arb_req_218_1 = sq_arb_req[218];
wire nvmc_arb_req_219_1 = sq_arb_req[219];
wire nvmc_arb_req_220_1 = sq_arb_req[220];
wire nvmc_arb_req_221_1 = sq_arb_req[221];
wire nvmc_arb_req_222_1 = sq_arb_req[222];
wire nvmc_arb_req_223_1 = sq_arb_req[223];
wire nvmc_arb_req_224_1 = sq_arb_req[224];
wire nvmc_arb_req_225_1 = sq_arb_req[225];
wire nvmc_arb_req_226_1 = sq_arb_req[226];
wire nvmc_arb_req_227_1 = sq_arb_req[227];
wire nvmc_arb_req_228_1 = sq_arb_req[228];
wire nvmc_arb_req_229_1 = sq_arb_req[229];
wire nvmc_arb_req_230_1 = sq_arb_req[230];
wire nvmc_arb_req_231_1 = sq_arb_req[231];
wire nvmc_arb_req_232_1 = sq_arb_req[232];
wire nvmc_arb_req_233_1 = sq_arb_req[233];
wire nvmc_arb_req_234_1 = sq_arb_req[234];
wire nvmc_arb_req_235_1 = sq_arb_req[235];
wire nvmc_arb_req_236_1 = sq_arb_req[236];
wire nvmc_arb_req_237_1 = sq_arb_req[237];
wire nvmc_arb_req_238_1 = sq_arb_req[238];
wire nvmc_arb_req_239_1 = sq_arb_req[239];
wire nvmc_arb_req_240_1 = sq_arb_req[240];
wire nvmc_arb_req_241_1 = sq_arb_req[241];
wire nvmc_arb_req_242_1 = sq_arb_req[242];
wire nvmc_arb_req_243_1 = sq_arb_req[243];
wire nvmc_arb_req_244_1 = sq_arb_req[244];
wire nvmc_arb_req_245_1 = sq_arb_req[245];
wire nvmc_arb_req_246_1 = sq_arb_req[246];
wire nvmc_arb_req_247_1 = sq_arb_req[247];
wire nvmc_arb_req_248_1 = sq_arb_req[248];
wire nvmc_arb_req_249_1 = sq_arb_req[249];
wire nvmc_arb_req_250_1 = sq_arb_req[250];
wire nvmc_arb_req_251_1 = sq_arb_req[251];
wire nvmc_arb_req_252_1 = sq_arb_req[252];
wire nvmc_arb_req_253_1 = sq_arb_req[253];
wire nvmc_arb_req_254_1 = sq_arb_req[254];
wire nvmc_arb_req_255_1 = sq_arb_req[255];
wire nvmc_arb_req_256_1 = sq_arb_req[256];

nvmc_rr_arbiter257 sq_rr_arb(
    .clk              (clk               ),
    .rst_n            (rst_n             ),
    .nvmc_arb_gnt     (nvmc_arb_gnt_0    ),
    .nvmc_arb_sel     (nvmc_arb_sel_0    ),
    .nvmc_arb_req_0   (nvmc_arb_req_0_1  ),
    .nvmc_arb_req_1   (nvmc_arb_req_1_1  ),
    .nvmc_arb_req_2   (nvmc_arb_req_2_1  ),
    .nvmc_arb_req_3   (nvmc_arb_req_3_1  ),
    .nvmc_arb_req_4   (nvmc_arb_req_4_1  ),
    .nvmc_arb_req_5   (nvmc_arb_req_5_1  ),
    .nvmc_arb_req_6   (nvmc_arb_req_6_1  ),
    .nvmc_arb_req_7   (nvmc_arb_req_7_1  ),
    .nvmc_arb_req_8   (nvmc_arb_req_8_1  ),
    .nvmc_arb_req_9   (nvmc_arb_req_9_1  ),
    .nvmc_arb_req_10  (nvmc_arb_req_10_1 ),
    .nvmc_arb_req_11  (nvmc_arb_req_11_1 ),
    .nvmc_arb_req_12  (nvmc_arb_req_12_1 ),
    .nvmc_arb_req_13  (nvmc_arb_req_13_1 ),
    .nvmc_arb_req_14  (nvmc_arb_req_14_1 ),
    .nvmc_arb_req_15  (nvmc_arb_req_15_1 ),
    .nvmc_arb_req_16  (nvmc_arb_req_16_1 ),
    .nvmc_arb_req_17  (nvmc_arb_req_17_1 ),
    .nvmc_arb_req_18  (nvmc_arb_req_18_1 ),
    .nvmc_arb_req_19  (nvmc_arb_req_19_1 ),
    .nvmc_arb_req_20  (nvmc_arb_req_20_1 ),
    .nvmc_arb_req_21  (nvmc_arb_req_21_1 ),
    .nvmc_arb_req_22  (nvmc_arb_req_22_1 ),
    .nvmc_arb_req_23  (nvmc_arb_req_23_1 ),
    .nvmc_arb_req_24  (nvmc_arb_req_24_1 ),
    .nvmc_arb_req_25  (nvmc_arb_req_25_1 ),
    .nvmc_arb_req_26  (nvmc_arb_req_26_1 ),
    .nvmc_arb_req_27  (nvmc_arb_req_27_1 ),
    .nvmc_arb_req_28  (nvmc_arb_req_28_1 ),
    .nvmc_arb_req_29  (nvmc_arb_req_29_1 ),
    .nvmc_arb_req_30  (nvmc_arb_req_30_1 ),
    .nvmc_arb_req_31  (nvmc_arb_req_31_1 ),
    .nvmc_arb_req_32  (nvmc_arb_req_32_1 ),
    .nvmc_arb_req_33  (nvmc_arb_req_33_1 ),
    .nvmc_arb_req_34  (nvmc_arb_req_34_1 ),
    .nvmc_arb_req_35  (nvmc_arb_req_35_1 ),
    .nvmc_arb_req_36  (nvmc_arb_req_36_1 ),
    .nvmc_arb_req_37  (nvmc_arb_req_37_1 ),
    .nvmc_arb_req_38  (nvmc_arb_req_38_1 ),
    .nvmc_arb_req_39  (nvmc_arb_req_39_1 ),
    .nvmc_arb_req_40  (nvmc_arb_req_40_1 ),
    .nvmc_arb_req_41  (nvmc_arb_req_41_1 ),
    .nvmc_arb_req_42  (nvmc_arb_req_42_1 ),
    .nvmc_arb_req_43  (nvmc_arb_req_43_1 ),
    .nvmc_arb_req_44  (nvmc_arb_req_44_1 ),
    .nvmc_arb_req_45  (nvmc_arb_req_45_1 ),
    .nvmc_arb_req_46  (nvmc_arb_req_46_1 ),
    .nvmc_arb_req_47  (nvmc_arb_req_47_1 ),
    .nvmc_arb_req_48  (nvmc_arb_req_48_1 ),
    .nvmc_arb_req_49  (nvmc_arb_req_49_1 ),
    .nvmc_arb_req_50  (nvmc_arb_req_50_1 ),
    .nvmc_arb_req_51  (nvmc_arb_req_51_1 ),
    .nvmc_arb_req_52  (nvmc_arb_req_52_1 ),
    .nvmc_arb_req_53  (nvmc_arb_req_53_1 ),
    .nvmc_arb_req_54  (nvmc_arb_req_54_1 ),
    .nvmc_arb_req_55  (nvmc_arb_req_55_1 ),
    .nvmc_arb_req_56  (nvmc_arb_req_56_1 ),
    .nvmc_arb_req_57  (nvmc_arb_req_57_1 ),
    .nvmc_arb_req_58  (nvmc_arb_req_58_1 ),
    .nvmc_arb_req_59  (nvmc_arb_req_59_1 ),
    .nvmc_arb_req_60  (nvmc_arb_req_60_1 ),
    .nvmc_arb_req_61  (nvmc_arb_req_61_1 ),
    .nvmc_arb_req_62  (nvmc_arb_req_62_1 ),
    .nvmc_arb_req_63  (nvmc_arb_req_63_1 ),
    .nvmc_arb_req_64  (nvmc_arb_req_64_1 ),
    .nvmc_arb_req_65  (nvmc_arb_req_65_1 ),
    .nvmc_arb_req_66  (nvmc_arb_req_66_1 ),
    .nvmc_arb_req_67  (nvmc_arb_req_67_1 ),
    .nvmc_arb_req_68  (nvmc_arb_req_68_1 ),
    .nvmc_arb_req_69  (nvmc_arb_req_69_1 ),
    .nvmc_arb_req_70  (nvmc_arb_req_70_1 ),
    .nvmc_arb_req_71  (nvmc_arb_req_71_1 ),
    .nvmc_arb_req_72  (nvmc_arb_req_72_1 ),
    .nvmc_arb_req_73  (nvmc_arb_req_73_1 ),
    .nvmc_arb_req_74  (nvmc_arb_req_74_1 ),
    .nvmc_arb_req_75  (nvmc_arb_req_75_1 ),
    .nvmc_arb_req_76  (nvmc_arb_req_76_1 ),
    .nvmc_arb_req_77  (nvmc_arb_req_77_1 ),
    .nvmc_arb_req_78  (nvmc_arb_req_78_1 ),
    .nvmc_arb_req_79  (nvmc_arb_req_79_1 ),
    .nvmc_arb_req_80  (nvmc_arb_req_80_1 ),
    .nvmc_arb_req_81  (nvmc_arb_req_81_1 ),
    .nvmc_arb_req_82  (nvmc_arb_req_82_1 ),
    .nvmc_arb_req_83  (nvmc_arb_req_83_1 ),
    .nvmc_arb_req_84  (nvmc_arb_req_84_1 ),
    .nvmc_arb_req_85  (nvmc_arb_req_85_1 ),
    .nvmc_arb_req_86  (nvmc_arb_req_86_1 ),
    .nvmc_arb_req_87  (nvmc_arb_req_87_1 ),
    .nvmc_arb_req_88  (nvmc_arb_req_88_1 ),
    .nvmc_arb_req_89  (nvmc_arb_req_89_1 ),
    .nvmc_arb_req_90  (nvmc_arb_req_90_1 ),
    .nvmc_arb_req_91  (nvmc_arb_req_91_1 ),
    .nvmc_arb_req_92  (nvmc_arb_req_92_1 ),
    .nvmc_arb_req_93  (nvmc_arb_req_93_1 ),
    .nvmc_arb_req_94  (nvmc_arb_req_94_1 ),
    .nvmc_arb_req_95  (nvmc_arb_req_95_1 ),
    .nvmc_arb_req_96  (nvmc_arb_req_96_1 ),
    .nvmc_arb_req_97  (nvmc_arb_req_97_1 ),
    .nvmc_arb_req_98  (nvmc_arb_req_98_1 ),
    .nvmc_arb_req_99  (nvmc_arb_req_99_1 ),
    .nvmc_arb_req_100 (nvmc_arb_req_100_1),
    .nvmc_arb_req_101 (nvmc_arb_req_101_1),
    .nvmc_arb_req_102 (nvmc_arb_req_102_1),
    .nvmc_arb_req_103 (nvmc_arb_req_103_1),
    .nvmc_arb_req_104 (nvmc_arb_req_104_1),
    .nvmc_arb_req_105 (nvmc_arb_req_105_1),
    .nvmc_arb_req_106 (nvmc_arb_req_106_1),
    .nvmc_arb_req_107 (nvmc_arb_req_107_1),
    .nvmc_arb_req_108 (nvmc_arb_req_108_1),
    .nvmc_arb_req_109 (nvmc_arb_req_109_1),
    .nvmc_arb_req_110 (nvmc_arb_req_110_1),
    .nvmc_arb_req_111 (nvmc_arb_req_111_1),
    .nvmc_arb_req_112 (nvmc_arb_req_112_1),
    .nvmc_arb_req_113 (nvmc_arb_req_113_1),
    .nvmc_arb_req_114 (nvmc_arb_req_114_1),
    .nvmc_arb_req_115 (nvmc_arb_req_115_1),
    .nvmc_arb_req_116 (nvmc_arb_req_116_1),
    .nvmc_arb_req_117 (nvmc_arb_req_117_1),
    .nvmc_arb_req_118 (nvmc_arb_req_118_1),
    .nvmc_arb_req_119 (nvmc_arb_req_119_1),
    .nvmc_arb_req_120 (nvmc_arb_req_120_1),
    .nvmc_arb_req_121 (nvmc_arb_req_121_1),
    .nvmc_arb_req_122 (nvmc_arb_req_122_1),
    .nvmc_arb_req_123 (nvmc_arb_req_123_1),
    .nvmc_arb_req_124 (nvmc_arb_req_124_1),
    .nvmc_arb_req_125 (nvmc_arb_req_125_1),
    .nvmc_arb_req_126 (nvmc_arb_req_126_1),
    .nvmc_arb_req_127 (nvmc_arb_req_127_1),
    .nvmc_arb_req_128 (nvmc_arb_req_128_1),
    .nvmc_arb_req_129 (nvmc_arb_req_129_1),
    .nvmc_arb_req_130 (nvmc_arb_req_130_1),
    .nvmc_arb_req_131 (nvmc_arb_req_131_1),
    .nvmc_arb_req_132 (nvmc_arb_req_132_1),
    .nvmc_arb_req_133 (nvmc_arb_req_133_1),
    .nvmc_arb_req_134 (nvmc_arb_req_134_1),
    .nvmc_arb_req_135 (nvmc_arb_req_135_1),
    .nvmc_arb_req_136 (nvmc_arb_req_136_1),
    .nvmc_arb_req_137 (nvmc_arb_req_137_1),
    .nvmc_arb_req_138 (nvmc_arb_req_138_1),
    .nvmc_arb_req_139 (nvmc_arb_req_139_1),
    .nvmc_arb_req_140 (nvmc_arb_req_140_1),
    .nvmc_arb_req_141 (nvmc_arb_req_141_1),
    .nvmc_arb_req_142 (nvmc_arb_req_142_1),
    .nvmc_arb_req_143 (nvmc_arb_req_143_1),
    .nvmc_arb_req_144 (nvmc_arb_req_144_1),
    .nvmc_arb_req_145 (nvmc_arb_req_145_1),
    .nvmc_arb_req_146 (nvmc_arb_req_146_1),
    .nvmc_arb_req_147 (nvmc_arb_req_147_1),
    .nvmc_arb_req_148 (nvmc_arb_req_148_1),
    .nvmc_arb_req_149 (nvmc_arb_req_149_1),
    .nvmc_arb_req_150 (nvmc_arb_req_150_1),
    .nvmc_arb_req_151 (nvmc_arb_req_151_1),
    .nvmc_arb_req_152 (nvmc_arb_req_152_1),
    .nvmc_arb_req_153 (nvmc_arb_req_153_1),
    .nvmc_arb_req_154 (nvmc_arb_req_154_1),
    .nvmc_arb_req_155 (nvmc_arb_req_155_1),
    .nvmc_arb_req_156 (nvmc_arb_req_156_1),
    .nvmc_arb_req_157 (nvmc_arb_req_157_1),
    .nvmc_arb_req_158 (nvmc_arb_req_158_1),
    .nvmc_arb_req_159 (nvmc_arb_req_159_1),
    .nvmc_arb_req_160 (nvmc_arb_req_160_1),
    .nvmc_arb_req_161 (nvmc_arb_req_161_1),
    .nvmc_arb_req_162 (nvmc_arb_req_162_1),
    .nvmc_arb_req_163 (nvmc_arb_req_163_1),
    .nvmc_arb_req_164 (nvmc_arb_req_164_1),
    .nvmc_arb_req_165 (nvmc_arb_req_165_1),
    .nvmc_arb_req_166 (nvmc_arb_req_166_1),
    .nvmc_arb_req_167 (nvmc_arb_req_167_1),
    .nvmc_arb_req_168 (nvmc_arb_req_168_1),
    .nvmc_arb_req_169 (nvmc_arb_req_169_1),
    .nvmc_arb_req_170 (nvmc_arb_req_170_1),
    .nvmc_arb_req_171 (nvmc_arb_req_171_1),
    .nvmc_arb_req_172 (nvmc_arb_req_172_1),
    .nvmc_arb_req_173 (nvmc_arb_req_173_1),
    .nvmc_arb_req_174 (nvmc_arb_req_174_1),
    .nvmc_arb_req_175 (nvmc_arb_req_175_1),
    .nvmc_arb_req_176 (nvmc_arb_req_176_1),
    .nvmc_arb_req_177 (nvmc_arb_req_177_1),
    .nvmc_arb_req_178 (nvmc_arb_req_178_1),
    .nvmc_arb_req_179 (nvmc_arb_req_179_1),
    .nvmc_arb_req_180 (nvmc_arb_req_180_1),
    .nvmc_arb_req_181 (nvmc_arb_req_181_1),
    .nvmc_arb_req_182 (nvmc_arb_req_182_1),
    .nvmc_arb_req_183 (nvmc_arb_req_183_1),
    .nvmc_arb_req_184 (nvmc_arb_req_184_1),
    .nvmc_arb_req_185 (nvmc_arb_req_185_1),
    .nvmc_arb_req_186 (nvmc_arb_req_186_1),
    .nvmc_arb_req_187 (nvmc_arb_req_187_1),
    .nvmc_arb_req_188 (nvmc_arb_req_188_1),
    .nvmc_arb_req_189 (nvmc_arb_req_189_1),
    .nvmc_arb_req_190 (nvmc_arb_req_190_1),
    .nvmc_arb_req_191 (nvmc_arb_req_191_1),
    .nvmc_arb_req_192 (nvmc_arb_req_192_1),
    .nvmc_arb_req_193 (nvmc_arb_req_193_1),
    .nvmc_arb_req_194 (nvmc_arb_req_194_1),
    .nvmc_arb_req_195 (nvmc_arb_req_195_1),
    .nvmc_arb_req_196 (nvmc_arb_req_196_1),
    .nvmc_arb_req_197 (nvmc_arb_req_197_1),
    .nvmc_arb_req_198 (nvmc_arb_req_198_1),
    .nvmc_arb_req_199 (nvmc_arb_req_199_1),
    .nvmc_arb_req_200 (nvmc_arb_req_200_1),
    .nvmc_arb_req_201 (nvmc_arb_req_201_1),
    .nvmc_arb_req_202 (nvmc_arb_req_202_1),
    .nvmc_arb_req_203 (nvmc_arb_req_203_1),
    .nvmc_arb_req_204 (nvmc_arb_req_204_1),
    .nvmc_arb_req_205 (nvmc_arb_req_205_1),
    .nvmc_arb_req_206 (nvmc_arb_req_206_1),
    .nvmc_arb_req_207 (nvmc_arb_req_207_1),
    .nvmc_arb_req_208 (nvmc_arb_req_208_1),
    .nvmc_arb_req_209 (nvmc_arb_req_209_1),
    .nvmc_arb_req_210 (nvmc_arb_req_210_1),
    .nvmc_arb_req_211 (nvmc_arb_req_211_1),
    .nvmc_arb_req_212 (nvmc_arb_req_212_1),
    .nvmc_arb_req_213 (nvmc_arb_req_213_1),
    .nvmc_arb_req_214 (nvmc_arb_req_214_1),
    .nvmc_arb_req_215 (nvmc_arb_req_215_1),
    .nvmc_arb_req_216 (nvmc_arb_req_216_1),
    .nvmc_arb_req_217 (nvmc_arb_req_217_1),
    .nvmc_arb_req_218 (nvmc_arb_req_218_1),
    .nvmc_arb_req_219 (nvmc_arb_req_219_1),
    .nvmc_arb_req_220 (nvmc_arb_req_220_1),
    .nvmc_arb_req_221 (nvmc_arb_req_221_1),
    .nvmc_arb_req_222 (nvmc_arb_req_222_1),
    .nvmc_arb_req_223 (nvmc_arb_req_223_1),
    .nvmc_arb_req_224 (nvmc_arb_req_224_1),
    .nvmc_arb_req_225 (nvmc_arb_req_225_1),
    .nvmc_arb_req_226 (nvmc_arb_req_226_1),
    .nvmc_arb_req_227 (nvmc_arb_req_227_1),
    .nvmc_arb_req_228 (nvmc_arb_req_228_1),
    .nvmc_arb_req_229 (nvmc_arb_req_229_1),
    .nvmc_arb_req_230 (nvmc_arb_req_230_1),
    .nvmc_arb_req_231 (nvmc_arb_req_231_1),
    .nvmc_arb_req_232 (nvmc_arb_req_232_1),
    .nvmc_arb_req_233 (nvmc_arb_req_233_1),
    .nvmc_arb_req_234 (nvmc_arb_req_234_1),
    .nvmc_arb_req_235 (nvmc_arb_req_235_1),
    .nvmc_arb_req_236 (nvmc_arb_req_236_1),
    .nvmc_arb_req_237 (nvmc_arb_req_237_1),
    .nvmc_arb_req_238 (nvmc_arb_req_238_1),
    .nvmc_arb_req_239 (nvmc_arb_req_239_1),
    .nvmc_arb_req_240 (nvmc_arb_req_240_1),
    .nvmc_arb_req_241 (nvmc_arb_req_241_1),
    .nvmc_arb_req_242 (nvmc_arb_req_242_1),
    .nvmc_arb_req_243 (nvmc_arb_req_243_1),
    .nvmc_arb_req_244 (nvmc_arb_req_244_1),
    .nvmc_arb_req_245 (nvmc_arb_req_245_1),
    .nvmc_arb_req_246 (nvmc_arb_req_246_1),
    .nvmc_arb_req_247 (nvmc_arb_req_247_1),
    .nvmc_arb_req_248 (nvmc_arb_req_248_1),
    .nvmc_arb_req_249 (nvmc_arb_req_249_1),
    .nvmc_arb_req_250 (nvmc_arb_req_250_1),
    .nvmc_arb_req_251 (nvmc_arb_req_251_1),
    .nvmc_arb_req_252 (nvmc_arb_req_252_1),
    .nvmc_arb_req_253 (nvmc_arb_req_253_1),
    .nvmc_arb_req_254 (nvmc_arb_req_254_1),
    .nvmc_arb_req_255 (nvmc_arb_req_255_1),
    .nvmc_arb_req_256 (nvmc_arb_req_256_1)
);



always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp0_sq_is_contiguous  <= 1'b0;
    grp0_sq_base_addr      <= 64'h0;
    grp0_sq_head_ptr       <= 16'h0;
    grp0_port_id           <= 1'b0;
    grp0_cq_id             <= 16'h0;
    grp0_current_stride    <= 17'h0;
    grp0_current_fetch_cnt <= 17'h0;
    grp0_sq_size           <= 16'h0;
    grp0_prp_sq_base_addr  <= 64'h0;
    grp0_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp0_sq_is_contiguous  <= admin_sq_is_contiguous[0];
               grp0_sq_base_addr      <= admin_sq_base_addr[0];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[0];
               grp0_port_id           <= admin_port_id[0];
               grp0_cq_id             <= admin_cq_id[0];
               grp0_current_stride    <= admin_current_stride[0];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[0];
               grp0_sq_size           <= admin_sq_size[0];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[0];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[0];
             end
      4'h1 : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[1];
               grp0_sq_base_addr      <= admin_sq_base_addr[1];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[1];
               grp0_port_id           <= admin_port_id[1];
               grp0_cq_id             <= admin_cq_id[1];
               grp0_current_stride    <= admin_current_stride[1];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[1];
               grp0_sq_size           <= admin_sq_size[1];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[1];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[1];
             end
      4'h2 : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[2];
               grp0_sq_base_addr      <= admin_sq_base_addr[2];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[2];
               grp0_port_id           <= admin_port_id[2];
               grp0_cq_id             <= admin_cq_id[2];
               grp0_current_stride    <= admin_current_stride[2];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[2];
               grp0_sq_size           <= admin_sq_size[2];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[2];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[2];
             end
      4'h3 : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[3];
               grp0_sq_base_addr      <= admin_sq_base_addr[3];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[3];
               grp0_port_id           <= admin_port_id[3];
               grp0_cq_id             <= admin_cq_id[3];
               grp0_current_stride    <= admin_current_stride[3];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[3];
               grp0_sq_size           <= admin_sq_size[3];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[3];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[3];
             end
      4'h4 : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[4];
               grp0_sq_base_addr      <= admin_sq_base_addr[4];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[4];
               grp0_port_id           <= admin_port_id[4];
               grp0_cq_id             <= admin_cq_id[4];
               grp0_current_stride    <= admin_current_stride[4];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[4];
               grp0_sq_size           <= admin_sq_size[4];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[4];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[4];
             end
      4'h5 : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[5];
               grp0_sq_base_addr      <= admin_sq_base_addr[5];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[5];
               grp0_port_id           <= admin_port_id[5];
               grp0_cq_id             <= admin_cq_id[5];
               grp0_current_stride    <= admin_current_stride[5];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[5];
               grp0_sq_size           <= admin_sq_size[5];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[5];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[5];
             end
      4'h6 : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[6];
               grp0_sq_base_addr      <= admin_sq_base_addr[6];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[6];
               grp0_port_id           <= admin_port_id[6];
               grp0_cq_id             <= admin_cq_id[6];
               grp0_current_stride    <= admin_current_stride[6];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[6];
               grp0_sq_size           <= admin_sq_size[6];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[6];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[6];
             end
      4'h7 : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[7];
               grp0_sq_base_addr      <= admin_sq_base_addr[7];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[7];
               grp0_port_id           <= admin_port_id[7];
               grp0_cq_id             <= admin_cq_id[7];
               grp0_current_stride    <= admin_current_stride[7];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[7];
               grp0_sq_size           <= admin_sq_size[7];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[7];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[7];
             end
      4'h8 : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[8];
               grp0_sq_base_addr      <= admin_sq_base_addr[8];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[8];
               grp0_port_id           <= admin_port_id[8];
               grp0_cq_id             <= admin_cq_id[8];
               grp0_current_stride    <= admin_current_stride[8];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[8];
               grp0_sq_size           <= admin_sq_size[8];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[8];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[8];
             end
      4'h9 : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[9];
               grp0_sq_base_addr      <= admin_sq_base_addr[9];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[9];
               grp0_port_id           <= admin_port_id[9];
               grp0_cq_id             <= admin_cq_id[9];
               grp0_current_stride    <= admin_current_stride[9];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[9];
               grp0_sq_size           <= admin_sq_size[9];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[9];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[9];
             end
      4'hA : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[10];
               grp0_sq_base_addr      <= admin_sq_base_addr[10];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[10];
               grp0_port_id           <= admin_port_id[10];
               grp0_cq_id             <= admin_cq_id[10];
               grp0_current_stride    <= admin_current_stride[10];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[10];
               grp0_sq_size           <= admin_sq_size[10];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[10];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[10];
             end
      4'hB : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[11];
               grp0_sq_base_addr      <= admin_sq_base_addr[11];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[11];
               grp0_port_id           <= admin_port_id[11];
               grp0_cq_id             <= admin_cq_id[11];
               grp0_current_stride    <= admin_current_stride[11];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[11];
               grp0_sq_size           <= admin_sq_size[11];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[11];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[11];
             end
      4'hC : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[12];
               grp0_sq_base_addr      <= admin_sq_base_addr[12];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[12];
               grp0_port_id           <= admin_port_id[12];
               grp0_cq_id             <= admin_cq_id[12];
               grp0_current_stride    <= admin_current_stride[12];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[12];
               grp0_sq_size           <= admin_sq_size[12];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[12];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[12];
             end
      4'hD : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[13];
               grp0_sq_base_addr      <= admin_sq_base_addr[13];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[13];
               grp0_port_id           <= admin_port_id[13];
               grp0_cq_id             <= admin_cq_id[13];
               grp0_current_stride    <= admin_current_stride[13];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[13];
               grp0_sq_size           <= admin_sq_size[13];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[13];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[13];
             end
      4'hE : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[14];
               grp0_sq_base_addr      <= admin_sq_base_addr[14];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[14];
               grp0_port_id           <= admin_port_id[14];
               grp0_cq_id             <= admin_cq_id[14];
               grp0_current_stride    <= admin_current_stride[14];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[14];
               grp0_sq_size           <= admin_sq_size[14];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[14];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[14];
             end
      4'hF : begin
               grp0_sq_is_contiguous <= admin_sq_is_contiguous[15];
               grp0_sq_base_addr      <= admin_sq_base_addr[15];
               grp0_sq_head_ptr       <= req_sq_head_ptr_admin[15];
               grp0_port_id           <= admin_port_id[15];
               grp0_cq_id             <= admin_cq_id[15];
               grp0_current_stride    <= admin_current_stride[15];
               grp0_current_fetch_cnt <= admin_current_fetch_cnt[15];
               grp0_sq_size           <= admin_sq_size[15];
               grp0_prp_sq_base_addr  <= admin_prp_sq_base_addr[15];
               grp0_current_prp_ptr_number <= admin_current_prp_ptr_number[15];
             end
    endcase
  end
  else begin
    grp0_sq_is_contiguous  <= grp0_sq_is_contiguous ;
    grp0_sq_base_addr      <= grp0_sq_base_addr     ;
    grp0_sq_head_ptr       <= grp0_sq_head_ptr      ;
    grp0_port_id           <= grp0_port_id          ;
    grp0_cq_id             <= grp0_cq_id            ;
    grp0_current_stride    <= grp0_current_stride   ;
    grp0_current_fetch_cnt <= grp0_current_fetch_cnt;
    grp0_sq_size           <= grp0_sq_size          ;
    grp0_prp_sq_base_addr  <= grp0_prp_sq_base_addr ;
    grp0_current_prp_ptr_number <= grp0_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp1_sq_is_contiguous  <= 1'b0;
    grp1_sq_base_addr      <= 64'h0;
    grp1_sq_head_ptr       <= 16'h0;
    grp1_port_id           <= 1'b0;
    grp1_cq_id             <= 16'h0;
    grp1_current_stride    <= 17'h0;
    grp1_current_fetch_cnt <= 17'h0;
    grp1_sq_size           <= 16'h0;
    grp1_prp_sq_base_addr  <= 64'h0;
    grp1_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp1_sq_is_contiguous  <= admin_sq_is_contiguous[16];
               grp1_sq_base_addr      <= admin_sq_base_addr[16];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[16];
               grp1_port_id           <= admin_port_id[16];
               grp1_cq_id             <= admin_cq_id[16];
               grp1_current_stride    <= admin_current_stride[16];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[16];
               grp1_sq_size           <= admin_sq_size[16];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[16];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[16];
             end
      4'h1 : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[17];
               grp1_sq_base_addr      <= admin_sq_base_addr[17];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[17];
               grp1_port_id           <= admin_port_id[17];
               grp1_cq_id             <= admin_cq_id[17];
               grp1_current_stride    <= admin_current_stride[17];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[17];
               grp1_sq_size           <= admin_sq_size[17];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[17];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[17];
             end
      4'h2 : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[18];
               grp1_sq_base_addr      <= admin_sq_base_addr[18];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[18];
               grp1_port_id           <= admin_port_id[18];
               grp1_cq_id             <= admin_cq_id[18];
               grp1_current_stride    <= admin_current_stride[18];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[18];
               grp1_sq_size           <= admin_sq_size[18];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[18];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[18];
             end
      4'h3 : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[19];
               grp1_sq_base_addr      <= admin_sq_base_addr[19];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[19];
               grp1_port_id           <= admin_port_id[19];
               grp1_cq_id             <= admin_cq_id[19];
               grp1_current_stride    <= admin_current_stride[19];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[19];
               grp1_sq_size           <= admin_sq_size[19];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[19];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[19];
             end
      4'h4 : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[20];
               grp1_sq_base_addr      <= admin_sq_base_addr[20];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[20];
               grp1_port_id           <= admin_port_id[20];
               grp1_cq_id             <= admin_cq_id[20];
               grp1_current_stride    <= admin_current_stride[20];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[20];
               grp1_sq_size           <= admin_sq_size[20];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[20];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[20];
             end
      4'h5 : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[21];
               grp1_sq_base_addr      <= admin_sq_base_addr[21];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[21];
               grp1_port_id           <= admin_port_id[21];
               grp1_cq_id             <= admin_cq_id[21];
               grp1_current_stride    <= admin_current_stride[21];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[21];
               grp1_sq_size           <= admin_sq_size[21];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[21];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[21];
             end
      4'h6 : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[22];
               grp1_sq_base_addr      <= admin_sq_base_addr[22];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[22];
               grp1_port_id           <= admin_port_id[22];
               grp1_cq_id             <= admin_cq_id[22];
               grp1_current_stride    <= admin_current_stride[22];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[22];
               grp1_sq_size           <= admin_sq_size[22];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[22];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[22];
             end
      4'h7 : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[23];
               grp1_sq_base_addr      <= admin_sq_base_addr[23];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[23];
               grp1_port_id           <= admin_port_id[23];
               grp1_cq_id             <= admin_cq_id[23];
               grp1_current_stride    <= admin_current_stride[23];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[23];
               grp1_sq_size           <= admin_sq_size[23];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[23];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[23];
             end
      4'h8 : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[24];
               grp1_sq_base_addr      <= admin_sq_base_addr[24];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[24];
               grp1_port_id           <= admin_port_id[24];
               grp1_cq_id             <= admin_cq_id[24];
               grp1_current_stride    <= admin_current_stride[24];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[24];
               grp1_sq_size           <= admin_sq_size[24];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[24];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[24];
             end
      4'h9 : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[25];
               grp1_sq_base_addr      <= admin_sq_base_addr[25];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[25];
               grp1_port_id           <= admin_port_id[25];
               grp1_cq_id             <= admin_cq_id[25];
               grp1_current_stride    <= admin_current_stride[25];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[25];
               grp1_sq_size           <= admin_sq_size[25];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[25];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[25];
             end
      4'hA : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[26];
               grp1_sq_base_addr      <= admin_sq_base_addr[26];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[26];
               grp1_port_id           <= admin_port_id[26];
               grp1_cq_id             <= admin_cq_id[26];
               grp1_current_stride    <= admin_current_stride[26];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[26];
               grp1_sq_size           <= admin_sq_size[26];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[26];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[26];
             end
      4'hB : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[27];
               grp1_sq_base_addr      <= admin_sq_base_addr[27];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[27];
               grp1_port_id           <= admin_port_id[27];
               grp1_cq_id             <= admin_cq_id[27];
               grp1_current_stride    <= admin_current_stride[27];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[27];
               grp1_sq_size           <= admin_sq_size[27];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[27];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[27];
             end
      4'hC : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[28];
               grp1_sq_base_addr      <= admin_sq_base_addr[28];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[28];
               grp1_port_id           <= admin_port_id[28];
               grp1_cq_id             <= admin_cq_id[28];
               grp1_current_stride    <= admin_current_stride[28];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[28];
               grp1_sq_size           <= admin_sq_size[28];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[28];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[28];
             end
      4'hD : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[29];
               grp1_sq_base_addr      <= admin_sq_base_addr[29];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[29];
               grp1_port_id           <= admin_port_id[29];
               grp1_cq_id             <= admin_cq_id[29];
               grp1_current_stride    <= admin_current_stride[29];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[29];
               grp1_sq_size           <= admin_sq_size[29];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[29];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[29];
             end
      4'hE : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[30];
               grp1_sq_base_addr      <= admin_sq_base_addr[30];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[30];
               grp1_port_id           <= admin_port_id[30];
               grp1_cq_id             <= admin_cq_id[30];
               grp1_current_stride    <= admin_current_stride[30];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[30];
               grp1_sq_size           <= admin_sq_size[30];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[30];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[30];
             end
      4'hF : begin
               grp1_sq_is_contiguous <= admin_sq_is_contiguous[31];
               grp1_sq_base_addr      <= admin_sq_base_addr[31];
               grp1_sq_head_ptr       <= req_sq_head_ptr_admin[31];
               grp1_port_id           <= admin_port_id[31];
               grp1_cq_id             <= admin_cq_id[31];
               grp1_current_stride    <= admin_current_stride[31];
               grp1_current_fetch_cnt <= admin_current_fetch_cnt[31];
               grp1_sq_size           <= admin_sq_size[31];
               grp1_prp_sq_base_addr  <= admin_prp_sq_base_addr[31];
               grp1_current_prp_ptr_number <= admin_current_prp_ptr_number[31];
             end
    endcase
  end
  else begin
    grp1_sq_is_contiguous  <= grp1_sq_is_contiguous ;
    grp1_sq_base_addr      <= grp1_sq_base_addr     ;
    grp1_sq_head_ptr       <= grp1_sq_head_ptr      ;
    grp1_port_id           <= grp1_port_id          ;
    grp1_cq_id             <= grp1_cq_id            ;
    grp1_current_stride    <= grp1_current_stride   ;
    grp1_current_fetch_cnt <= grp1_current_fetch_cnt;
    grp1_sq_size           <= grp1_sq_size          ;
    grp1_prp_sq_base_addr  <= grp1_prp_sq_base_addr ;
    grp1_current_prp_ptr_number <= grp1_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp2_sq_is_contiguous  <= 1'b0;
    grp2_sq_base_addr      <= 64'h0;
    grp2_sq_head_ptr       <= 16'h0;
    grp2_port_id           <= 1'b0;
    grp2_cq_id             <= 16'h0;
    grp2_current_stride    <= 17'h0;
    grp2_current_fetch_cnt <= 17'h0;
    grp2_sq_size           <= 16'h0;
    grp2_prp_sq_base_addr  <= 64'h0;
    grp2_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp2_sq_is_contiguous  <= admin_sq_is_contiguous[32];
               grp2_sq_base_addr      <= admin_sq_base_addr[32];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[32];
               grp2_port_id           <= admin_port_id[32];
               grp2_cq_id             <= admin_cq_id[32];
               grp2_current_stride    <= admin_current_stride[32];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[32];
               grp2_sq_size           <= admin_sq_size[32];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[32];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[32];
             end
      4'h1 : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[33];
               grp2_sq_base_addr      <= admin_sq_base_addr[33];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[33];
               grp2_port_id           <= admin_port_id[33];
               grp2_cq_id             <= admin_cq_id[33];
               grp2_current_stride    <= admin_current_stride[33];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[33];
               grp2_sq_size           <= admin_sq_size[33];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[33];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[33];
             end
      4'h2 : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[34];
               grp2_sq_base_addr      <= admin_sq_base_addr[34];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[34];
               grp2_port_id           <= admin_port_id[34];
               grp2_cq_id             <= admin_cq_id[34];
               grp2_current_stride    <= admin_current_stride[34];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[34];
               grp2_sq_size           <= admin_sq_size[34];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[34];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[34];
             end
      4'h3 : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[35];
               grp2_sq_base_addr      <= admin_sq_base_addr[35];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[35];
               grp2_port_id           <= admin_port_id[35];
               grp2_cq_id             <= admin_cq_id[35];
               grp2_current_stride    <= admin_current_stride[35];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[35];
               grp2_sq_size           <= admin_sq_size[35];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[35];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[35];
             end
      4'h4 : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[36];
               grp2_sq_base_addr      <= admin_sq_base_addr[36];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[36];
               grp2_port_id           <= admin_port_id[36];
               grp2_cq_id             <= admin_cq_id[36];
               grp2_current_stride    <= admin_current_stride[36];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[36];
               grp2_sq_size           <= admin_sq_size[36];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[36];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[36];
             end
      4'h5 : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[37];
               grp2_sq_base_addr      <= admin_sq_base_addr[37];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[37];
               grp2_port_id           <= admin_port_id[37];
               grp2_cq_id             <= admin_cq_id[37];
               grp2_current_stride    <= admin_current_stride[37];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[37];
               grp2_sq_size           <= admin_sq_size[37];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[37];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[37];
             end
      4'h6 : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[38];
               grp2_sq_base_addr      <= admin_sq_base_addr[38];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[38];
               grp2_port_id           <= admin_port_id[38];
               grp2_cq_id             <= admin_cq_id[38];
               grp2_current_stride    <= admin_current_stride[38];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[38];
               grp2_sq_size           <= admin_sq_size[38];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[38];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[38];
             end
      4'h7 : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[39];
               grp2_sq_base_addr      <= admin_sq_base_addr[39];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[39];
               grp2_port_id           <= admin_port_id[39];
               grp2_cq_id             <= admin_cq_id[39];
               grp2_current_stride    <= admin_current_stride[39];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[39];
               grp2_sq_size           <= admin_sq_size[39];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[39];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[39];
             end
      4'h8 : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[40];
               grp2_sq_base_addr      <= admin_sq_base_addr[40];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[40];
               grp2_port_id           <= admin_port_id[40];
               grp2_cq_id             <= admin_cq_id[40];
               grp2_current_stride    <= admin_current_stride[40];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[40];
               grp2_sq_size           <= admin_sq_size[40];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[40];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[40];
             end
      4'h9 : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[41];
               grp2_sq_base_addr      <= admin_sq_base_addr[41];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[41];
               grp2_port_id           <= admin_port_id[41];
               grp2_cq_id             <= admin_cq_id[41];
               grp2_current_stride    <= admin_current_stride[41];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[41];
               grp2_sq_size           <= admin_sq_size[41];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[41];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[41];
             end
      4'hA : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[42];
               grp2_sq_base_addr      <= admin_sq_base_addr[42];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[42];
               grp2_port_id           <= admin_port_id[42];
               grp2_cq_id             <= admin_cq_id[42];
               grp2_current_stride    <= admin_current_stride[42];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[42];
               grp2_sq_size           <= admin_sq_size[42];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[42];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[42];
             end
      4'hB : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[43];
               grp2_sq_base_addr      <= admin_sq_base_addr[43];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[43];
               grp2_port_id           <= admin_port_id[43];
               grp2_cq_id             <= admin_cq_id[43];
               grp2_current_stride    <= admin_current_stride[43];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[43];
               grp2_sq_size           <= admin_sq_size[43];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[43];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[43];
             end
      4'hC : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[44];
               grp2_sq_base_addr      <= admin_sq_base_addr[44];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[44];
               grp2_port_id           <= admin_port_id[44];
               grp2_cq_id             <= admin_cq_id[44];
               grp2_current_stride    <= admin_current_stride[44];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[44];
               grp2_sq_size           <= admin_sq_size[44];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[44];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[44];
             end
      4'hD : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[45];
               grp2_sq_base_addr      <= admin_sq_base_addr[45];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[45];
               grp2_port_id           <= admin_port_id[45];
               grp2_cq_id             <= admin_cq_id[45];
               grp2_current_stride    <= admin_current_stride[45];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[45];
               grp2_sq_size           <= admin_sq_size[45];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[45];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[45];
             end
      4'hE : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[46];
               grp2_sq_base_addr      <= admin_sq_base_addr[46];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[46];
               grp2_port_id           <= admin_port_id[46];
               grp2_cq_id             <= admin_cq_id[46];
               grp2_current_stride    <= admin_current_stride[46];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[46];
               grp2_sq_size           <= admin_sq_size[46];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[46];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[46];
             end
      4'hF : begin
               grp2_sq_is_contiguous <= admin_sq_is_contiguous[47];
               grp2_sq_base_addr      <= admin_sq_base_addr[47];
               grp2_sq_head_ptr       <= req_sq_head_ptr_admin[47];
               grp2_port_id           <= admin_port_id[47];
               grp2_cq_id             <= admin_cq_id[47];
               grp2_current_stride    <= admin_current_stride[47];
               grp2_current_fetch_cnt <= admin_current_fetch_cnt[47];
               grp2_sq_size           <= admin_sq_size[47];
               grp2_prp_sq_base_addr  <= admin_prp_sq_base_addr[47];
               grp2_current_prp_ptr_number <= admin_current_prp_ptr_number[47];
             end
    endcase
  end
  else begin
    grp2_sq_is_contiguous  <= grp2_sq_is_contiguous ;
    grp2_sq_base_addr      <= grp2_sq_base_addr     ;
    grp2_sq_head_ptr       <= grp2_sq_head_ptr      ;
    grp2_port_id           <= grp2_port_id          ;
    grp2_cq_id             <= grp2_cq_id            ;
    grp2_current_stride    <= grp2_current_stride   ;
    grp2_current_fetch_cnt <= grp2_current_fetch_cnt;
    grp2_sq_size           <= grp2_sq_size          ;
    grp2_prp_sq_base_addr  <= grp2_prp_sq_base_addr ;
    grp2_current_prp_ptr_number <= grp2_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp3_sq_is_contiguous  <= 1'b0;
    grp3_sq_base_addr      <= 64'h0;
    grp3_sq_head_ptr       <= 16'h0;
    grp3_port_id           <= 1'b0;
    grp3_cq_id             <= 16'h0;
    grp3_current_stride    <= 17'h0;
    grp3_current_fetch_cnt <= 17'h0;
    grp3_sq_size           <= 16'h0;
    grp3_prp_sq_base_addr  <= 64'h0;
    grp3_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp3_sq_is_contiguous  <= admin_sq_is_contiguous[48];
               grp3_sq_base_addr      <= admin_sq_base_addr[48];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[48];
               grp3_port_id           <= admin_port_id[48];
               grp3_cq_id             <= admin_cq_id[48];
               grp3_current_stride    <= admin_current_stride[48];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[48];
               grp3_sq_size           <= admin_sq_size[48];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[48];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[48];
             end
      4'h1 : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[49];
               grp3_sq_base_addr      <= admin_sq_base_addr[49];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[49];
               grp3_port_id           <= admin_port_id[49];
               grp3_cq_id             <= admin_cq_id[49];
               grp3_current_stride    <= admin_current_stride[49];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[49];
               grp3_sq_size           <= admin_sq_size[49];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[49];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[49];
             end
      4'h2 : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[50];
               grp3_sq_base_addr      <= admin_sq_base_addr[50];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[50];
               grp3_port_id           <= admin_port_id[50];
               grp3_cq_id             <= admin_cq_id[50];
               grp3_current_stride    <= admin_current_stride[50];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[50];
               grp3_sq_size           <= admin_sq_size[50];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[50];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[50];
             end
      4'h3 : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[51];
               grp3_sq_base_addr      <= admin_sq_base_addr[51];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[51];
               grp3_port_id           <= admin_port_id[51];
               grp3_cq_id             <= admin_cq_id[51];
               grp3_current_stride    <= admin_current_stride[51];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[51];
               grp3_sq_size           <= admin_sq_size[51];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[51];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[51];
             end
      4'h4 : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[52];
               grp3_sq_base_addr      <= admin_sq_base_addr[52];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[52];
               grp3_port_id           <= admin_port_id[52];
               grp3_cq_id             <= admin_cq_id[52];
               grp3_current_stride    <= admin_current_stride[52];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[52];
               grp3_sq_size           <= admin_sq_size[52];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[52];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[52];
             end
      4'h5 : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[53];
               grp3_sq_base_addr      <= admin_sq_base_addr[53];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[53];
               grp3_port_id           <= admin_port_id[53];
               grp3_cq_id             <= admin_cq_id[53];
               grp3_current_stride    <= admin_current_stride[53];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[53];
               grp3_sq_size           <= admin_sq_size[53];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[53];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[53];
             end
      4'h6 : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[54];
               grp3_sq_base_addr      <= admin_sq_base_addr[54];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[54];
               grp3_port_id           <= admin_port_id[54];
               grp3_cq_id             <= admin_cq_id[54];
               grp3_current_stride    <= admin_current_stride[54];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[54];
               grp3_sq_size           <= admin_sq_size[54];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[54];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[54];
             end
      4'h7 : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[55];
               grp3_sq_base_addr      <= admin_sq_base_addr[55];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[55];
               grp3_port_id           <= admin_port_id[55];
               grp3_cq_id             <= admin_cq_id[55];
               grp3_current_stride    <= admin_current_stride[55];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[55];
               grp3_sq_size           <= admin_sq_size[55];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[55];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[55];
             end
      4'h8 : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[56];
               grp3_sq_base_addr      <= admin_sq_base_addr[56];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[56];
               grp3_port_id           <= admin_port_id[56];
               grp3_cq_id             <= admin_cq_id[56];
               grp3_current_stride    <= admin_current_stride[56];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[56];
               grp3_sq_size           <= admin_sq_size[56];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[56];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[56];
             end
      4'h9 : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[57];
               grp3_sq_base_addr      <= admin_sq_base_addr[57];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[57];
               grp3_port_id           <= admin_port_id[57];
               grp3_cq_id             <= admin_cq_id[57];
               grp3_current_stride    <= admin_current_stride[57];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[57];
               grp3_sq_size           <= admin_sq_size[57];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[57];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[57];
             end
      4'hA : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[58];
               grp3_sq_base_addr      <= admin_sq_base_addr[58];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[58];
               grp3_port_id           <= admin_port_id[58];
               grp3_cq_id             <= admin_cq_id[58];
               grp3_current_stride    <= admin_current_stride[58];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[58];
               grp3_sq_size           <= admin_sq_size[58];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[58];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[58];
             end
      4'hB : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[59];
               grp3_sq_base_addr      <= admin_sq_base_addr[59];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[59];
               grp3_port_id           <= admin_port_id[59];
               grp3_cq_id             <= admin_cq_id[59];
               grp3_current_stride    <= admin_current_stride[59];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[59];
               grp3_sq_size           <= admin_sq_size[59];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[59];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[59];
             end
      4'hC : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[60];
               grp3_sq_base_addr      <= admin_sq_base_addr[60];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[60];
               grp3_port_id           <= admin_port_id[60];
               grp3_cq_id             <= admin_cq_id[60];
               grp3_current_stride    <= admin_current_stride[60];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[60];
               grp3_sq_size           <= admin_sq_size[60];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[60];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[60];
             end
      4'hD : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[61];
               grp3_sq_base_addr      <= admin_sq_base_addr[61];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[61];
               grp3_port_id           <= admin_port_id[61];
               grp3_cq_id             <= admin_cq_id[61];
               grp3_current_stride    <= admin_current_stride[61];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[61];
               grp3_sq_size           <= admin_sq_size[61];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[61];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[61];
             end
      4'hE : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[62];
               grp3_sq_base_addr      <= admin_sq_base_addr[62];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[62];
               grp3_port_id           <= admin_port_id[62];
               grp3_cq_id             <= admin_cq_id[62];
               grp3_current_stride    <= admin_current_stride[62];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[62];
               grp3_sq_size           <= admin_sq_size[62];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[62];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[62];
             end
      4'hF : begin
               grp3_sq_is_contiguous <= admin_sq_is_contiguous[63];
               grp3_sq_base_addr      <= admin_sq_base_addr[63];
               grp3_sq_head_ptr       <= req_sq_head_ptr_admin[63];
               grp3_port_id           <= admin_port_id[63];
               grp3_cq_id             <= admin_cq_id[63];
               grp3_current_stride    <= admin_current_stride[63];
               grp3_current_fetch_cnt <= admin_current_fetch_cnt[63];
               grp3_sq_size           <= admin_sq_size[63];
               grp3_prp_sq_base_addr  <= admin_prp_sq_base_addr[63];
               grp3_current_prp_ptr_number <= admin_current_prp_ptr_number[63];
             end
    endcase
  end
  else begin
    grp3_sq_is_contiguous  <= grp3_sq_is_contiguous ;
    grp3_sq_base_addr      <= grp3_sq_base_addr     ;
    grp3_sq_head_ptr       <= grp3_sq_head_ptr      ;
    grp3_port_id           <= grp3_port_id          ;
    grp3_cq_id             <= grp3_cq_id            ;
    grp3_current_stride    <= grp3_current_stride   ;
    grp3_current_fetch_cnt <= grp3_current_fetch_cnt;
    grp3_sq_size           <= grp3_sq_size          ;
    grp3_prp_sq_base_addr  <= grp3_prp_sq_base_addr ;
    grp3_current_prp_ptr_number <= grp3_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp4_sq_is_contiguous  <= 1'b0;
    grp4_sq_base_addr      <= 64'h0;
    grp4_sq_head_ptr       <= 16'h0;
    grp4_port_id           <= 1'b0;
    grp4_cq_id             <= 16'h0;
    grp4_current_stride    <= 17'h0;
    grp4_current_fetch_cnt <= 17'h0;
    grp4_sq_size           <= 16'h0;
    grp4_prp_sq_base_addr  <= 64'h0;
    grp4_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp4_sq_is_contiguous  <= admin_sq_is_contiguous[64];
               grp4_sq_base_addr      <= admin_sq_base_addr[64];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[64];
               grp4_port_id           <= admin_port_id[64];
               grp4_cq_id             <= admin_cq_id[64];
               grp4_current_stride    <= admin_current_stride[64];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[64];
               grp4_sq_size           <= admin_sq_size[64];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[64];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[64];
             end
      4'h1 : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[65];
               grp4_sq_base_addr      <= admin_sq_base_addr[65];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[65];
               grp4_port_id           <= admin_port_id[65];
               grp4_cq_id             <= admin_cq_id[65];
               grp4_current_stride    <= admin_current_stride[65];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[65];
               grp4_sq_size           <= admin_sq_size[65];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[65];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[65];
             end
      4'h2 : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[66];
               grp4_sq_base_addr      <= admin_sq_base_addr[66];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[66];
               grp4_port_id           <= admin_port_id[66];
               grp4_cq_id             <= admin_cq_id[66];
               grp4_current_stride    <= admin_current_stride[66];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[66];
               grp4_sq_size           <= admin_sq_size[66];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[66];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[66];
             end
      4'h3 : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[67];
               grp4_sq_base_addr      <= admin_sq_base_addr[67];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[67];
               grp4_port_id           <= admin_port_id[67];
               grp4_cq_id             <= admin_cq_id[67];
               grp4_current_stride    <= admin_current_stride[67];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[67];
               grp4_sq_size           <= admin_sq_size[67];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[67];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[67];
             end
      4'h4 : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[68];
               grp4_sq_base_addr      <= admin_sq_base_addr[68];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[68];
               grp4_port_id           <= admin_port_id[68];
               grp4_cq_id             <= admin_cq_id[68];
               grp4_current_stride    <= admin_current_stride[68];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[68];
               grp4_sq_size           <= admin_sq_size[68];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[68];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[68];
             end
      4'h5 : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[69];
               grp4_sq_base_addr      <= admin_sq_base_addr[69];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[69];
               grp4_port_id           <= admin_port_id[69];
               grp4_cq_id             <= admin_cq_id[69];
               grp4_current_stride    <= admin_current_stride[69];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[69];
               grp4_sq_size           <= admin_sq_size[69];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[69];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[69];
             end
      4'h6 : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[70];
               grp4_sq_base_addr      <= admin_sq_base_addr[70];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[70];
               grp4_port_id           <= admin_port_id[70];
               grp4_cq_id             <= admin_cq_id[70];
               grp4_current_stride    <= admin_current_stride[70];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[70];
               grp4_sq_size           <= admin_sq_size[70];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[70];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[70];
             end
      4'h7 : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[71];
               grp4_sq_base_addr      <= admin_sq_base_addr[71];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[71];
               grp4_port_id           <= admin_port_id[71];
               grp4_cq_id             <= admin_cq_id[71];
               grp4_current_stride    <= admin_current_stride[71];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[71];
               grp4_sq_size           <= admin_sq_size[71];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[71];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[71];
             end
      4'h8 : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[72];
               grp4_sq_base_addr      <= admin_sq_base_addr[72];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[72];
               grp4_port_id           <= admin_port_id[72];
               grp4_cq_id             <= admin_cq_id[72];
               grp4_current_stride    <= admin_current_stride[72];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[72];
               grp4_sq_size           <= admin_sq_size[72];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[72];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[72];
             end
      4'h9 : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[73];
               grp4_sq_base_addr      <= admin_sq_base_addr[73];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[73];
               grp4_port_id           <= admin_port_id[73];
               grp4_cq_id             <= admin_cq_id[73];
               grp4_current_stride    <= admin_current_stride[73];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[73];
               grp4_sq_size           <= admin_sq_size[73];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[73];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[73];
             end
      4'hA : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[74];
               grp4_sq_base_addr      <= admin_sq_base_addr[74];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[74];
               grp4_port_id           <= admin_port_id[74];
               grp4_cq_id             <= admin_cq_id[74];
               grp4_current_stride    <= admin_current_stride[74];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[74];
               grp4_sq_size           <= admin_sq_size[74];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[74];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[74];
             end
      4'hB : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[75];
               grp4_sq_base_addr      <= admin_sq_base_addr[75];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[75];
               grp4_port_id           <= admin_port_id[75];
               grp4_cq_id             <= admin_cq_id[75];
               grp4_current_stride    <= admin_current_stride[75];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[75];
               grp4_sq_size           <= admin_sq_size[75];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[75];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[75];
             end
      4'hC : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[76];
               grp4_sq_base_addr      <= admin_sq_base_addr[76];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[76];
               grp4_port_id           <= admin_port_id[76];
               grp4_cq_id             <= admin_cq_id[76];
               grp4_current_stride    <= admin_current_stride[76];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[76];
               grp4_sq_size           <= admin_sq_size[76];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[76];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[76];
             end
      4'hD : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[77];
               grp4_sq_base_addr      <= admin_sq_base_addr[77];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[77];
               grp4_port_id           <= admin_port_id[77];
               grp4_cq_id             <= admin_cq_id[77];
               grp4_current_stride    <= admin_current_stride[77];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[77];
               grp4_sq_size           <= admin_sq_size[77];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[77];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[77];
             end
      4'hE : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[78];
               grp4_sq_base_addr      <= admin_sq_base_addr[78];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[78];
               grp4_port_id           <= admin_port_id[78];
               grp4_cq_id             <= admin_cq_id[78];
               grp4_current_stride    <= admin_current_stride[78];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[78];
               grp4_sq_size           <= admin_sq_size[78];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[78];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[78];
             end
      4'hF : begin
               grp4_sq_is_contiguous <= admin_sq_is_contiguous[79];
               grp4_sq_base_addr      <= admin_sq_base_addr[79];
               grp4_sq_head_ptr       <= req_sq_head_ptr_admin[79];
               grp4_port_id           <= admin_port_id[79];
               grp4_cq_id             <= admin_cq_id[79];
               grp4_current_stride    <= admin_current_stride[79];
               grp4_current_fetch_cnt <= admin_current_fetch_cnt[79];
               grp4_sq_size           <= admin_sq_size[79];
               grp4_prp_sq_base_addr  <= admin_prp_sq_base_addr[79];
               grp4_current_prp_ptr_number <= admin_current_prp_ptr_number[79];
             end
    endcase
  end
  else begin
    grp4_sq_is_contiguous  <= grp4_sq_is_contiguous ;
    grp4_sq_base_addr      <= grp4_sq_base_addr     ;
    grp4_sq_head_ptr       <= grp4_sq_head_ptr      ;
    grp4_port_id           <= grp4_port_id          ;
    grp4_cq_id             <= grp4_cq_id            ;
    grp4_current_stride    <= grp4_current_stride   ;
    grp4_current_fetch_cnt <= grp4_current_fetch_cnt;
    grp4_sq_size           <= grp4_sq_size          ;
    grp4_prp_sq_base_addr  <= grp4_prp_sq_base_addr ;
    grp4_current_prp_ptr_number <= grp4_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp5_sq_is_contiguous  <= 1'b0;
    grp5_sq_base_addr      <= 64'h0;
    grp5_sq_head_ptr       <= 16'h0;
    grp5_port_id           <= 1'b0;
    grp5_cq_id             <= 16'h0;
    grp5_current_stride    <= 17'h0;
    grp5_current_fetch_cnt <= 17'h0;
    grp5_sq_size           <= 16'h0;
    grp5_prp_sq_base_addr  <= 64'h0;
    grp5_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp5_sq_is_contiguous  <= admin_sq_is_contiguous[80];
               grp5_sq_base_addr      <= admin_sq_base_addr[80];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[80];
               grp5_port_id           <= admin_port_id[80];
               grp5_cq_id             <= admin_cq_id[80];
               grp5_current_stride    <= admin_current_stride[80];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[80];
               grp5_sq_size           <= admin_sq_size[80];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[80];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[80];
             end
      4'h1 : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[81];
               grp5_sq_base_addr      <= admin_sq_base_addr[81];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[81];
               grp5_port_id           <= admin_port_id[81];
               grp5_cq_id             <= admin_cq_id[81];
               grp5_current_stride    <= admin_current_stride[81];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[81];
               grp5_sq_size           <= admin_sq_size[81];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[81];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[81];
             end
      4'h2 : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[82];
               grp5_sq_base_addr      <= admin_sq_base_addr[82];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[82];
               grp5_port_id           <= admin_port_id[82];
               grp5_cq_id             <= admin_cq_id[82];
               grp5_current_stride    <= admin_current_stride[82];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[82];
               grp5_sq_size           <= admin_sq_size[82];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[82];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[82];
             end
      4'h3 : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[83];
               grp5_sq_base_addr      <= admin_sq_base_addr[83];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[83];
               grp5_port_id           <= admin_port_id[83];
               grp5_cq_id             <= admin_cq_id[83];
               grp5_current_stride    <= admin_current_stride[83];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[83];
               grp5_sq_size           <= admin_sq_size[83];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[83];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[83];
             end
      4'h4 : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[84];
               grp5_sq_base_addr      <= admin_sq_base_addr[84];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[84];
               grp5_port_id           <= admin_port_id[84];
               grp5_cq_id             <= admin_cq_id[84];
               grp5_current_stride    <= admin_current_stride[84];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[84];
               grp5_sq_size           <= admin_sq_size[84];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[84];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[84];
             end
      4'h5 : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[85];
               grp5_sq_base_addr      <= admin_sq_base_addr[85];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[85];
               grp5_port_id           <= admin_port_id[85];
               grp5_cq_id             <= admin_cq_id[85];
               grp5_current_stride    <= admin_current_stride[85];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[85];
               grp5_sq_size           <= admin_sq_size[85];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[85];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[85];
             end
      4'h6 : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[86];
               grp5_sq_base_addr      <= admin_sq_base_addr[86];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[86];
               grp5_port_id           <= admin_port_id[86];
               grp5_cq_id             <= admin_cq_id[86];
               grp5_current_stride    <= admin_current_stride[86];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[86];
               grp5_sq_size           <= admin_sq_size[86];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[86];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[86];
             end
      4'h7 : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[87];
               grp5_sq_base_addr      <= admin_sq_base_addr[87];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[87];
               grp5_port_id           <= admin_port_id[87];
               grp5_cq_id             <= admin_cq_id[87];
               grp5_current_stride    <= admin_current_stride[87];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[87];
               grp5_sq_size           <= admin_sq_size[87];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[87];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[87];
             end
      4'h8 : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[88];
               grp5_sq_base_addr      <= admin_sq_base_addr[88];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[88];
               grp5_port_id           <= admin_port_id[88];
               grp5_cq_id             <= admin_cq_id[88];
               grp5_current_stride    <= admin_current_stride[88];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[88];
               grp5_sq_size           <= admin_sq_size[88];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[88];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[88];
             end
      4'h9 : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[89];
               grp5_sq_base_addr      <= admin_sq_base_addr[89];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[89];
               grp5_port_id           <= admin_port_id[89];
               grp5_cq_id             <= admin_cq_id[89];
               grp5_current_stride    <= admin_current_stride[89];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[89];
               grp5_sq_size           <= admin_sq_size[89];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[89];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[89];
             end
      4'hA : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[90];
               grp5_sq_base_addr      <= admin_sq_base_addr[90];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[90];
               grp5_port_id           <= admin_port_id[90];
               grp5_cq_id             <= admin_cq_id[90];
               grp5_current_stride    <= admin_current_stride[90];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[90];
               grp5_sq_size           <= admin_sq_size[90];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[90];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[90];
             end
      4'hB : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[91];
               grp5_sq_base_addr      <= admin_sq_base_addr[91];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[91];
               grp5_port_id           <= admin_port_id[91];
               grp5_cq_id             <= admin_cq_id[91];
               grp5_current_stride    <= admin_current_stride[91];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[91];
               grp5_sq_size           <= admin_sq_size[91];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[91];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[91];
             end
      4'hC : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[92];
               grp5_sq_base_addr      <= admin_sq_base_addr[92];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[92];
               grp5_port_id           <= admin_port_id[92];
               grp5_cq_id             <= admin_cq_id[92];
               grp5_current_stride    <= admin_current_stride[92];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[92];
               grp5_sq_size           <= admin_sq_size[92];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[92];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[92];
             end
      4'hD : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[93];
               grp5_sq_base_addr      <= admin_sq_base_addr[93];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[93];
               grp5_port_id           <= admin_port_id[93];
               grp5_cq_id             <= admin_cq_id[93];
               grp5_current_stride    <= admin_current_stride[93];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[93];
               grp5_sq_size           <= admin_sq_size[93];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[93];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[93];
             end
      4'hE : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[94];
               grp5_sq_base_addr      <= admin_sq_base_addr[94];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[94];
               grp5_port_id           <= admin_port_id[94];
               grp5_cq_id             <= admin_cq_id[94];
               grp5_current_stride    <= admin_current_stride[94];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[94];
               grp5_sq_size           <= admin_sq_size[94];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[94];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[94];
             end
      4'hF : begin
               grp5_sq_is_contiguous <= admin_sq_is_contiguous[95];
               grp5_sq_base_addr      <= admin_sq_base_addr[95];
               grp5_sq_head_ptr       <= req_sq_head_ptr_admin[95];
               grp5_port_id           <= admin_port_id[95];
               grp5_cq_id             <= admin_cq_id[95];
               grp5_current_stride    <= admin_current_stride[95];
               grp5_current_fetch_cnt <= admin_current_fetch_cnt[95];
               grp5_sq_size           <= admin_sq_size[95];
               grp5_prp_sq_base_addr  <= admin_prp_sq_base_addr[95];
               grp5_current_prp_ptr_number <= admin_current_prp_ptr_number[95];
             end
    endcase
  end
  else begin
    grp5_sq_is_contiguous  <= grp5_sq_is_contiguous ;
    grp5_sq_base_addr      <= grp5_sq_base_addr     ;
    grp5_sq_head_ptr       <= grp5_sq_head_ptr      ;
    grp5_port_id           <= grp5_port_id          ;
    grp5_cq_id             <= grp5_cq_id            ;
    grp5_current_stride    <= grp5_current_stride   ;
    grp5_current_fetch_cnt <= grp5_current_fetch_cnt;
    grp5_sq_size           <= grp5_sq_size          ;
    grp5_prp_sq_base_addr  <= grp5_prp_sq_base_addr ;
    grp5_current_prp_ptr_number <= grp5_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp6_sq_is_contiguous  <= 1'b0;
    grp6_sq_base_addr      <= 64'h0;
    grp6_sq_head_ptr       <= 16'h0;
    grp6_port_id           <= 1'b0;
    grp6_cq_id             <= 16'h0;
    grp6_current_stride    <= 17'h0;
    grp6_current_fetch_cnt <= 17'h0;
    grp6_sq_size           <= 16'h0;
    grp6_prp_sq_base_addr  <= 64'h0;
    grp6_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp6_sq_is_contiguous  <= admin_sq_is_contiguous[96];
               grp6_sq_base_addr      <= admin_sq_base_addr[96];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[96];
               grp6_port_id           <= admin_port_id[96];
               grp6_cq_id             <= admin_cq_id[96];
               grp6_current_stride    <= admin_current_stride[96];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[96];
               grp6_sq_size           <= admin_sq_size[96];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[96];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[96];
             end
      4'h1 : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[97];
               grp6_sq_base_addr      <= admin_sq_base_addr[97];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[97];
               grp6_port_id           <= admin_port_id[97];
               grp6_cq_id             <= admin_cq_id[97];
               grp6_current_stride    <= admin_current_stride[97];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[97];
               grp6_sq_size           <= admin_sq_size[97];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[97];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[97];
             end
      4'h2 : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[98];
               grp6_sq_base_addr      <= admin_sq_base_addr[98];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[98];
               grp6_port_id           <= admin_port_id[98];
               grp6_cq_id             <= admin_cq_id[98];
               grp6_current_stride    <= admin_current_stride[98];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[98];
               grp6_sq_size           <= admin_sq_size[98];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[98];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[98];
             end
      4'h3 : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[99];
               grp6_sq_base_addr      <= admin_sq_base_addr[99];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[99];
               grp6_port_id           <= admin_port_id[99];
               grp6_cq_id             <= admin_cq_id[99];
               grp6_current_stride    <= admin_current_stride[99];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[99];
               grp6_sq_size           <= admin_sq_size[99];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[99];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[99];
             end
      4'h4 : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[100];
               grp6_sq_base_addr      <= admin_sq_base_addr[100];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[100];
               grp6_port_id           <= admin_port_id[100];
               grp6_cq_id             <= admin_cq_id[100];
               grp6_current_stride    <= admin_current_stride[100];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[100];
               grp6_sq_size           <= admin_sq_size[100];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[100];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[100];
             end
      4'h5 : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[101];
               grp6_sq_base_addr      <= admin_sq_base_addr[101];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[101];
               grp6_port_id           <= admin_port_id[101];
               grp6_cq_id             <= admin_cq_id[101];
               grp6_current_stride    <= admin_current_stride[101];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[101];
               grp6_sq_size           <= admin_sq_size[101];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[101];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[101];
             end
      4'h6 : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[102];
               grp6_sq_base_addr      <= admin_sq_base_addr[102];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[102];
               grp6_port_id           <= admin_port_id[102];
               grp6_cq_id             <= admin_cq_id[102];
               grp6_current_stride    <= admin_current_stride[102];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[102];
               grp6_sq_size           <= admin_sq_size[102];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[102];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[102];
             end
      4'h7 : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[103];
               grp6_sq_base_addr      <= admin_sq_base_addr[103];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[103];
               grp6_port_id           <= admin_port_id[103];
               grp6_cq_id             <= admin_cq_id[103];
               grp6_current_stride    <= admin_current_stride[103];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[103];
               grp6_sq_size           <= admin_sq_size[103];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[103];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[103];
             end
      4'h8 : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[104];
               grp6_sq_base_addr      <= admin_sq_base_addr[104];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[104];
               grp6_port_id           <= admin_port_id[104];
               grp6_cq_id             <= admin_cq_id[104];
               grp6_current_stride    <= admin_current_stride[104];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[104];
               grp6_sq_size           <= admin_sq_size[104];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[104];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[104];
             end
      4'h9 : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[105];
               grp6_sq_base_addr      <= admin_sq_base_addr[105];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[105];
               grp6_port_id           <= admin_port_id[105];
               grp6_cq_id             <= admin_cq_id[105];
               grp6_current_stride    <= admin_current_stride[105];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[105];
               grp6_sq_size           <= admin_sq_size[105];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[105];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[105];
             end
      4'hA : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[106];
               grp6_sq_base_addr      <= admin_sq_base_addr[106];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[106];
               grp6_port_id           <= admin_port_id[106];
               grp6_cq_id             <= admin_cq_id[106];
               grp6_current_stride    <= admin_current_stride[106];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[106];
               grp6_sq_size           <= admin_sq_size[106];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[106];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[106];
             end
      4'hB : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[107];
               grp6_sq_base_addr      <= admin_sq_base_addr[107];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[107];
               grp6_port_id           <= admin_port_id[107];
               grp6_cq_id             <= admin_cq_id[107];
               grp6_current_stride    <= admin_current_stride[107];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[107];
               grp6_sq_size           <= admin_sq_size[107];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[107];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[107];
             end
      4'hC : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[108];
               grp6_sq_base_addr      <= admin_sq_base_addr[108];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[108];
               grp6_port_id           <= admin_port_id[108];
               grp6_cq_id             <= admin_cq_id[108];
               grp6_current_stride    <= admin_current_stride[108];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[108];
               grp6_sq_size           <= admin_sq_size[108];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[108];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[108];
             end
      4'hD : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[109];
               grp6_sq_base_addr      <= admin_sq_base_addr[109];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[109];
               grp6_port_id           <= admin_port_id[109];
               grp6_cq_id             <= admin_cq_id[109];
               grp6_current_stride    <= admin_current_stride[109];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[109];
               grp6_sq_size           <= admin_sq_size[109];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[109];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[109];
             end
      4'hE : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[110];
               grp6_sq_base_addr      <= admin_sq_base_addr[110];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[110];
               grp6_port_id           <= admin_port_id[110];
               grp6_cq_id             <= admin_cq_id[110];
               grp6_current_stride    <= admin_current_stride[110];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[110];
               grp6_sq_size           <= admin_sq_size[110];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[110];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[110];
             end
      4'hF : begin
               grp6_sq_is_contiguous <= admin_sq_is_contiguous[111];
               grp6_sq_base_addr      <= admin_sq_base_addr[111];
               grp6_sq_head_ptr       <= req_sq_head_ptr_admin[111];
               grp6_port_id           <= admin_port_id[111];
               grp6_cq_id             <= admin_cq_id[111];
               grp6_current_stride    <= admin_current_stride[111];
               grp6_current_fetch_cnt <= admin_current_fetch_cnt[111];
               grp6_sq_size           <= admin_sq_size[111];
               grp6_prp_sq_base_addr  <= admin_prp_sq_base_addr[111];
               grp6_current_prp_ptr_number <= admin_current_prp_ptr_number[111];
             end
    endcase
  end
  else begin
    grp6_sq_is_contiguous  <= grp6_sq_is_contiguous ;
    grp6_sq_base_addr      <= grp6_sq_base_addr     ;
    grp6_sq_head_ptr       <= grp6_sq_head_ptr      ;
    grp6_port_id           <= grp6_port_id          ;
    grp6_cq_id             <= grp6_cq_id            ;
    grp6_current_stride    <= grp6_current_stride   ;
    grp6_current_fetch_cnt <= grp6_current_fetch_cnt;
    grp6_sq_size           <= grp6_sq_size          ;
    grp6_prp_sq_base_addr  <= grp6_prp_sq_base_addr ;
    grp6_current_prp_ptr_number <= grp6_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp7_sq_is_contiguous  <= 1'b0;
    grp7_sq_base_addr      <= 64'h0;
    grp7_sq_head_ptr       <= 16'h0;
    grp7_port_id           <= 1'b0;
    grp7_cq_id             <= 16'h0;
    grp7_current_stride    <= 17'h0;
    grp7_current_fetch_cnt <= 17'h0;
    grp7_sq_size           <= 16'h0;
    grp7_prp_sq_base_addr  <= 64'h0;
    grp7_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp7_sq_is_contiguous  <= admin_sq_is_contiguous[112];
               grp7_sq_base_addr      <= admin_sq_base_addr[112];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[112];
               grp7_port_id           <= admin_port_id[112];
               grp7_cq_id             <= admin_cq_id[112];
               grp7_current_stride    <= admin_current_stride[112];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[112];
               grp7_sq_size           <= admin_sq_size[112];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[112];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[112];
             end
      4'h1 : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[113];
               grp7_sq_base_addr      <= admin_sq_base_addr[113];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[113];
               grp7_port_id           <= admin_port_id[113];
               grp7_cq_id             <= admin_cq_id[113];
               grp7_current_stride    <= admin_current_stride[113];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[113];
               grp7_sq_size           <= admin_sq_size[113];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[113];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[113];
             end
      4'h2 : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[114];
               grp7_sq_base_addr      <= admin_sq_base_addr[114];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[114];
               grp7_port_id           <= admin_port_id[114];
               grp7_cq_id             <= admin_cq_id[114];
               grp7_current_stride    <= admin_current_stride[114];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[114];
               grp7_sq_size           <= admin_sq_size[114];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[114];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[114];
             end
      4'h3 : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[115];
               grp7_sq_base_addr      <= admin_sq_base_addr[115];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[115];
               grp7_port_id           <= admin_port_id[115];
               grp7_cq_id             <= admin_cq_id[115];
               grp7_current_stride    <= admin_current_stride[115];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[115];
               grp7_sq_size           <= admin_sq_size[115];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[115];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[115];
             end
      4'h4 : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[116];
               grp7_sq_base_addr      <= admin_sq_base_addr[116];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[116];
               grp7_port_id           <= admin_port_id[116];
               grp7_cq_id             <= admin_cq_id[116];
               grp7_current_stride    <= admin_current_stride[116];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[116];
               grp7_sq_size           <= admin_sq_size[116];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[116];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[116];
             end
      4'h5 : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[117];
               grp7_sq_base_addr      <= admin_sq_base_addr[117];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[117];
               grp7_port_id           <= admin_port_id[117];
               grp7_cq_id             <= admin_cq_id[117];
               grp7_current_stride    <= admin_current_stride[117];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[117];
               grp7_sq_size           <= admin_sq_size[117];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[117];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[117];
             end
      4'h6 : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[118];
               grp7_sq_base_addr      <= admin_sq_base_addr[118];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[118];
               grp7_port_id           <= admin_port_id[118];
               grp7_cq_id             <= admin_cq_id[118];
               grp7_current_stride    <= admin_current_stride[118];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[118];
               grp7_sq_size           <= admin_sq_size[118];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[118];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[118];
             end
      4'h7 : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[119];
               grp7_sq_base_addr      <= admin_sq_base_addr[119];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[119];
               grp7_port_id           <= admin_port_id[119];
               grp7_cq_id             <= admin_cq_id[119];
               grp7_current_stride    <= admin_current_stride[119];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[119];
               grp7_sq_size           <= admin_sq_size[119];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[119];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[119];
             end
      4'h8 : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[120];
               grp7_sq_base_addr      <= admin_sq_base_addr[120];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[120];
               grp7_port_id           <= admin_port_id[120];
               grp7_cq_id             <= admin_cq_id[120];
               grp7_current_stride    <= admin_current_stride[120];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[120];
               grp7_sq_size           <= admin_sq_size[120];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[120];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[120];
             end
      4'h9 : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[121];
               grp7_sq_base_addr      <= admin_sq_base_addr[121];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[121];
               grp7_port_id           <= admin_port_id[121];
               grp7_cq_id             <= admin_cq_id[121];
               grp7_current_stride    <= admin_current_stride[121];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[121];
               grp7_sq_size           <= admin_sq_size[121];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[121];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[121];
             end
      4'hA : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[122];
               grp7_sq_base_addr      <= admin_sq_base_addr[122];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[122];
               grp7_port_id           <= admin_port_id[122];
               grp7_cq_id             <= admin_cq_id[122];
               grp7_current_stride    <= admin_current_stride[122];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[122];
               grp7_sq_size           <= admin_sq_size[122];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[122];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[122];
             end
      4'hB : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[123];
               grp7_sq_base_addr      <= admin_sq_base_addr[123];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[123];
               grp7_port_id           <= admin_port_id[123];
               grp7_cq_id             <= admin_cq_id[123];
               grp7_current_stride    <= admin_current_stride[123];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[123];
               grp7_sq_size           <= admin_sq_size[123];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[123];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[123];
             end
      4'hC : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[124];
               grp7_sq_base_addr      <= admin_sq_base_addr[124];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[124];
               grp7_port_id           <= admin_port_id[124];
               grp7_cq_id             <= admin_cq_id[124];
               grp7_current_stride    <= admin_current_stride[124];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[124];
               grp7_sq_size           <= admin_sq_size[124];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[124];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[124];
             end
      4'hD : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[125];
               grp7_sq_base_addr      <= admin_sq_base_addr[125];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[125];
               grp7_port_id           <= admin_port_id[125];
               grp7_cq_id             <= admin_cq_id[125];
               grp7_current_stride    <= admin_current_stride[125];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[125];
               grp7_sq_size           <= admin_sq_size[125];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[125];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[125];
             end
      4'hE : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[126];
               grp7_sq_base_addr      <= admin_sq_base_addr[126];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[126];
               grp7_port_id           <= admin_port_id[126];
               grp7_cq_id             <= admin_cq_id[126];
               grp7_current_stride    <= admin_current_stride[126];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[126];
               grp7_sq_size           <= admin_sq_size[126];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[126];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[126];
             end
      4'hF : begin
               grp7_sq_is_contiguous <= admin_sq_is_contiguous[127];
               grp7_sq_base_addr      <= admin_sq_base_addr[127];
               grp7_sq_head_ptr       <= req_sq_head_ptr_admin[127];
               grp7_port_id           <= admin_port_id[127];
               grp7_cq_id             <= admin_cq_id[127];
               grp7_current_stride    <= admin_current_stride[127];
               grp7_current_fetch_cnt <= admin_current_fetch_cnt[127];
               grp7_sq_size           <= admin_sq_size[127];
               grp7_prp_sq_base_addr  <= admin_prp_sq_base_addr[127];
               grp7_current_prp_ptr_number <= admin_current_prp_ptr_number[127];
             end
    endcase
  end
  else begin
    grp7_sq_is_contiguous  <= grp7_sq_is_contiguous ;
    grp7_sq_base_addr      <= grp7_sq_base_addr     ;
    grp7_sq_head_ptr       <= grp7_sq_head_ptr      ;
    grp7_port_id           <= grp7_port_id          ;
    grp7_cq_id             <= grp7_cq_id            ;
    grp7_current_stride    <= grp7_current_stride   ;
    grp7_current_fetch_cnt <= grp7_current_fetch_cnt;
    grp7_sq_size           <= grp7_sq_size          ;
    grp7_prp_sq_base_addr  <= grp7_prp_sq_base_addr ;
    grp7_current_prp_ptr_number <= grp7_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp8_sq_is_contiguous  <= 1'b0;
    grp8_sq_base_addr      <= 64'h0;
    grp8_sq_head_ptr       <= 16'h0;
    grp8_port_id           <= 1'b0;
    grp8_cq_id             <= 16'h0;
    grp8_current_stride    <= 17'h0;
    grp8_current_fetch_cnt <= 17'h0;
    grp8_sq_size           <= 16'h0;
    grp8_prp_sq_base_addr  <= 64'h0;
    grp8_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp8_sq_is_contiguous  <= io_sq_is_contiguous[0];
               grp8_sq_base_addr      <= io_sq_base_addr[0];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[0];
               grp8_port_id           <= io_port_id[0];
               grp8_cq_id             <= io_cq_id[0];
               grp8_current_stride    <= io_current_stride[0];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[0];
               grp8_sq_size           <= io_sq_size[0];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[0];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[0];
             end
      4'h1 : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[1];
               grp8_sq_base_addr      <= io_sq_base_addr[1];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[1];
               grp8_port_id           <= io_port_id[1];
               grp8_cq_id             <= io_cq_id[1];
               grp8_current_stride    <= io_current_stride[1];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[1];
               grp8_sq_size           <= io_sq_size[1];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[1];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[1];
             end
      4'h2 : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[2];
               grp8_sq_base_addr      <= io_sq_base_addr[2];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[2];
               grp8_port_id           <= io_port_id[2];
               grp8_cq_id             <= io_cq_id[2];
               grp8_current_stride    <= io_current_stride[2];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[2];
               grp8_sq_size           <= io_sq_size[2];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[2];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[2];
             end
      4'h3 : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[3];
               grp8_sq_base_addr      <= io_sq_base_addr[3];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[3];
               grp8_port_id           <= io_port_id[3];
               grp8_cq_id             <= io_cq_id[3];
               grp8_current_stride    <= io_current_stride[3];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[3];
               grp8_sq_size           <= io_sq_size[3];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[3];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[3];
             end
      4'h4 : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[4];
               grp8_sq_base_addr      <= io_sq_base_addr[4];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[4];
               grp8_port_id           <= io_port_id[4];
               grp8_cq_id             <= io_cq_id[4];
               grp8_current_stride    <= io_current_stride[4];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[4];
               grp8_sq_size           <= io_sq_size[4];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[4];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[4];
             end
      4'h5 : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[5];
               grp8_sq_base_addr      <= io_sq_base_addr[5];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[5];
               grp8_port_id           <= io_port_id[5];
               grp8_cq_id             <= io_cq_id[5];
               grp8_current_stride    <= io_current_stride[5];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[5];
               grp8_sq_size           <= io_sq_size[5];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[5];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[5];
             end
      4'h6 : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[6];
               grp8_sq_base_addr      <= io_sq_base_addr[6];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[6];
               grp8_port_id           <= io_port_id[6];
               grp8_cq_id             <= io_cq_id[6];
               grp8_current_stride    <= io_current_stride[6];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[6];
               grp8_sq_size           <= io_sq_size[6];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[6];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[6];
             end
      4'h7 : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[7];
               grp8_sq_base_addr      <= io_sq_base_addr[7];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[7];
               grp8_port_id           <= io_port_id[7];
               grp8_cq_id             <= io_cq_id[7];
               grp8_current_stride    <= io_current_stride[7];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[7];
               grp8_sq_size           <= io_sq_size[7];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[7];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[7];
             end
      4'h8 : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[8];
               grp8_sq_base_addr      <= io_sq_base_addr[8];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[8];
               grp8_port_id           <= io_port_id[8];
               grp8_cq_id             <= io_cq_id[8];
               grp8_current_stride    <= io_current_stride[8];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[8];
               grp8_sq_size           <= io_sq_size[8];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[8];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[8];
             end
      4'h9 : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[9];
               grp8_sq_base_addr      <= io_sq_base_addr[9];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[9];
               grp8_port_id           <= io_port_id[9];
               grp8_cq_id             <= io_cq_id[9];
               grp8_current_stride    <= io_current_stride[9];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[9];
               grp8_sq_size           <= io_sq_size[9];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[9];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[9];
             end
      4'hA : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[10];
               grp8_sq_base_addr      <= io_sq_base_addr[10];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[10];
               grp8_port_id           <= io_port_id[10];
               grp8_cq_id             <= io_cq_id[10];
               grp8_current_stride    <= io_current_stride[10];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[10];
               grp8_sq_size           <= io_sq_size[10];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[10];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[10];
             end
      4'hB : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[11];
               grp8_sq_base_addr      <= io_sq_base_addr[11];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[11];
               grp8_port_id           <= io_port_id[11];
               grp8_cq_id             <= io_cq_id[11];
               grp8_current_stride    <= io_current_stride[11];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[11];
               grp8_sq_size           <= io_sq_size[11];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[11];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[11];
             end
      4'hC : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[12];
               grp8_sq_base_addr      <= io_sq_base_addr[12];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[12];
               grp8_port_id           <= io_port_id[12];
               grp8_cq_id             <= io_cq_id[12];
               grp8_current_stride    <= io_current_stride[12];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[12];
               grp8_sq_size           <= io_sq_size[12];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[12];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[12];
             end
      4'hD : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[13];
               grp8_sq_base_addr      <= io_sq_base_addr[13];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[13];
               grp8_port_id           <= io_port_id[13];
               grp8_cq_id             <= io_cq_id[13];
               grp8_current_stride    <= io_current_stride[13];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[13];
               grp8_sq_size           <= io_sq_size[13];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[13];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[13];
             end
      4'hE : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[14];
               grp8_sq_base_addr      <= io_sq_base_addr[14];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[14];
               grp8_port_id           <= io_port_id[14];
               grp8_cq_id             <= io_cq_id[14];
               grp8_current_stride    <= io_current_stride[14];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[14];
               grp8_sq_size           <= io_sq_size[14];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[14];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[14];
             end
      4'hF : begin
               grp8_sq_is_contiguous <= io_sq_is_contiguous[15];
               grp8_sq_base_addr      <= io_sq_base_addr[15];
               grp8_sq_head_ptr       <= req_sq_head_ptr_io[15];
               grp8_port_id           <= io_port_id[15];
               grp8_cq_id             <= io_cq_id[15];
               grp8_current_stride    <= io_current_stride[15];
               grp8_current_fetch_cnt <= io_current_fetch_cnt[15];
               grp8_sq_size           <= io_sq_size[15];
               grp8_prp_sq_base_addr  <= io_prp_sq_base_addr[15];
               grp8_current_prp_ptr_number <= io_current_prp_ptr_number[15];
             end
    endcase
  end
  else begin
    grp8_sq_is_contiguous  <= grp8_sq_is_contiguous ;
    grp8_sq_base_addr      <= grp8_sq_base_addr     ;
    grp8_sq_head_ptr       <= grp8_sq_head_ptr      ;
    grp8_port_id           <= grp8_port_id          ;
    grp8_cq_id             <= grp8_cq_id            ;
    grp8_current_stride    <= grp8_current_stride   ;
    grp8_current_fetch_cnt <= grp8_current_fetch_cnt;
    grp8_sq_size           <= grp8_sq_size          ;
    grp8_prp_sq_base_addr  <= grp8_prp_sq_base_addr ;
    grp8_current_prp_ptr_number <= grp8_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp9_sq_is_contiguous  <= 1'b0;
    grp9_sq_base_addr      <= 64'h0;
    grp9_sq_head_ptr       <= 16'h0;
    grp9_port_id           <= 1'b0;
    grp9_cq_id             <= 16'h0;
    grp9_current_stride    <= 17'h0;
    grp9_current_fetch_cnt <= 17'h0;
    grp9_sq_size           <= 16'h0;
    grp9_prp_sq_base_addr  <= 64'h0;
    grp9_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp9_sq_is_contiguous  <= io_sq_is_contiguous[16];
               grp9_sq_base_addr      <= io_sq_base_addr[16];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[16];
               grp9_port_id           <= io_port_id[16];
               grp9_cq_id             <= io_cq_id[16];
               grp9_current_stride    <= io_current_stride[16];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[16];
               grp9_sq_size           <= io_sq_size[16];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[16];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[16];
             end
      4'h1 : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[17];
               grp9_sq_base_addr      <= io_sq_base_addr[17];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[17];
               grp9_port_id           <= io_port_id[17];
               grp9_cq_id             <= io_cq_id[17];
               grp9_current_stride    <= io_current_stride[17];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[17];
               grp9_sq_size           <= io_sq_size[17];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[17];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[17];
             end
      4'h2 : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[18];
               grp9_sq_base_addr      <= io_sq_base_addr[18];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[18];
               grp9_port_id           <= io_port_id[18];
               grp9_cq_id             <= io_cq_id[18];
               grp9_current_stride    <= io_current_stride[18];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[18];
               grp9_sq_size           <= io_sq_size[18];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[18];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[18];
             end
      4'h3 : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[19];
               grp9_sq_base_addr      <= io_sq_base_addr[19];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[19];
               grp9_port_id           <= io_port_id[19];
               grp9_cq_id             <= io_cq_id[19];
               grp9_current_stride    <= io_current_stride[19];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[19];
               grp9_sq_size           <= io_sq_size[19];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[19];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[19];
             end
      4'h4 : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[20];
               grp9_sq_base_addr      <= io_sq_base_addr[20];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[20];
               grp9_port_id           <= io_port_id[20];
               grp9_cq_id             <= io_cq_id[20];
               grp9_current_stride    <= io_current_stride[20];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[20];
               grp9_sq_size           <= io_sq_size[20];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[20];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[20];
             end
      4'h5 : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[21];
               grp9_sq_base_addr      <= io_sq_base_addr[21];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[21];
               grp9_port_id           <= io_port_id[21];
               grp9_cq_id             <= io_cq_id[21];
               grp9_current_stride    <= io_current_stride[21];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[21];
               grp9_sq_size           <= io_sq_size[21];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[21];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[21];
             end
      4'h6 : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[22];
               grp9_sq_base_addr      <= io_sq_base_addr[22];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[22];
               grp9_port_id           <= io_port_id[22];
               grp9_cq_id             <= io_cq_id[22];
               grp9_current_stride    <= io_current_stride[22];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[22];
               grp9_sq_size           <= io_sq_size[22];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[22];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[22];
             end
      4'h7 : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[23];
               grp9_sq_base_addr      <= io_sq_base_addr[23];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[23];
               grp9_port_id           <= io_port_id[23];
               grp9_cq_id             <= io_cq_id[23];
               grp9_current_stride    <= io_current_stride[23];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[23];
               grp9_sq_size           <= io_sq_size[23];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[23];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[23];
             end
      4'h8 : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[24];
               grp9_sq_base_addr      <= io_sq_base_addr[24];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[24];
               grp9_port_id           <= io_port_id[24];
               grp9_cq_id             <= io_cq_id[24];
               grp9_current_stride    <= io_current_stride[24];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[24];
               grp9_sq_size           <= io_sq_size[24];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[24];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[24];
             end
      4'h9 : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[25];
               grp9_sq_base_addr      <= io_sq_base_addr[25];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[25];
               grp9_port_id           <= io_port_id[25];
               grp9_cq_id             <= io_cq_id[25];
               grp9_current_stride    <= io_current_stride[25];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[25];
               grp9_sq_size           <= io_sq_size[25];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[25];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[25];
             end
      4'hA : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[26];
               grp9_sq_base_addr      <= io_sq_base_addr[26];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[26];
               grp9_port_id           <= io_port_id[26];
               grp9_cq_id             <= io_cq_id[26];
               grp9_current_stride    <= io_current_stride[26];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[26];
               grp9_sq_size           <= io_sq_size[26];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[26];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[26];
             end
      4'hB : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[27];
               grp9_sq_base_addr      <= io_sq_base_addr[27];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[27];
               grp9_port_id           <= io_port_id[27];
               grp9_cq_id             <= io_cq_id[27];
               grp9_current_stride    <= io_current_stride[27];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[27];
               grp9_sq_size           <= io_sq_size[27];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[27];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[27];
             end
      4'hC : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[28];
               grp9_sq_base_addr      <= io_sq_base_addr[28];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[28];
               grp9_port_id           <= io_port_id[28];
               grp9_cq_id             <= io_cq_id[28];
               grp9_current_stride    <= io_current_stride[28];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[28];
               grp9_sq_size           <= io_sq_size[28];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[28];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[28];
             end
      4'hD : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[29];
               grp9_sq_base_addr      <= io_sq_base_addr[29];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[29];
               grp9_port_id           <= io_port_id[29];
               grp9_cq_id             <= io_cq_id[29];
               grp9_current_stride    <= io_current_stride[29];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[29];
               grp9_sq_size           <= io_sq_size[29];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[29];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[29];
             end
      4'hE : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[30];
               grp9_sq_base_addr      <= io_sq_base_addr[30];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[30];
               grp9_port_id           <= io_port_id[30];
               grp9_cq_id             <= io_cq_id[30];
               grp9_current_stride    <= io_current_stride[30];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[30];
               grp9_sq_size           <= io_sq_size[30];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[30];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[30];
             end
      4'hF : begin
               grp9_sq_is_contiguous <= io_sq_is_contiguous[31];
               grp9_sq_base_addr      <= io_sq_base_addr[31];
               grp9_sq_head_ptr       <= req_sq_head_ptr_io[31];
               grp9_port_id           <= io_port_id[31];
               grp9_cq_id             <= io_cq_id[31];
               grp9_current_stride    <= io_current_stride[31];
               grp9_current_fetch_cnt <= io_current_fetch_cnt[31];
               grp9_sq_size           <= io_sq_size[31];
               grp9_prp_sq_base_addr  <= io_prp_sq_base_addr[31];
               grp9_current_prp_ptr_number <= io_current_prp_ptr_number[31];
             end
    endcase
  end
  else begin
    grp9_sq_is_contiguous  <= grp9_sq_is_contiguous ;
    grp9_sq_base_addr      <= grp9_sq_base_addr     ;
    grp9_sq_head_ptr       <= grp9_sq_head_ptr      ;
    grp9_port_id           <= grp9_port_id          ;
    grp9_cq_id             <= grp9_cq_id            ;
    grp9_current_stride    <= grp9_current_stride   ;
    grp9_current_fetch_cnt <= grp9_current_fetch_cnt;
    grp9_sq_size           <= grp9_sq_size          ;
    grp9_prp_sq_base_addr  <= grp9_prp_sq_base_addr ;
    grp9_current_prp_ptr_number <= grp9_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp10_sq_is_contiguous  <= 1'b0;
    grp10_sq_base_addr      <= 64'h0;
    grp10_sq_head_ptr       <= 16'h0;
    grp10_port_id           <= 1'b0;
    grp10_cq_id             <= 16'h0;
    grp10_current_stride    <= 17'h0;
    grp10_current_fetch_cnt <= 17'h0;
    grp10_sq_size           <= 16'h0;
    grp10_prp_sq_base_addr  <= 64'h0;
    grp10_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp10_sq_is_contiguous  <= io_sq_is_contiguous[32];
               grp10_sq_base_addr      <= io_sq_base_addr[32];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[32];
               grp10_port_id           <= io_port_id[32];
               grp10_cq_id             <= io_cq_id[32];
               grp10_current_stride    <= io_current_stride[32];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[32];
               grp10_sq_size           <= io_sq_size[32];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[32];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[32];
             end
      4'h1 : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[33];
               grp10_sq_base_addr      <= io_sq_base_addr[33];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[33];
               grp10_port_id           <= io_port_id[33];
               grp10_cq_id             <= io_cq_id[33];
               grp10_current_stride    <= io_current_stride[33];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[33];
               grp10_sq_size           <= io_sq_size[33];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[33];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[33];
             end
      4'h2 : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[34];
               grp10_sq_base_addr      <= io_sq_base_addr[34];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[34];
               grp10_port_id           <= io_port_id[34];
               grp10_cq_id             <= io_cq_id[34];
               grp10_current_stride    <= io_current_stride[34];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[34];
               grp10_sq_size           <= io_sq_size[34];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[34];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[34];
             end
      4'h3 : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[35];
               grp10_sq_base_addr      <= io_sq_base_addr[35];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[35];
               grp10_port_id           <= io_port_id[35];
               grp10_cq_id             <= io_cq_id[35];
               grp10_current_stride    <= io_current_stride[35];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[35];
               grp10_sq_size           <= io_sq_size[35];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[35];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[35];
             end
      4'h4 : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[36];
               grp10_sq_base_addr      <= io_sq_base_addr[36];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[36];
               grp10_port_id           <= io_port_id[36];
               grp10_cq_id             <= io_cq_id[36];
               grp10_current_stride    <= io_current_stride[36];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[36];
               grp10_sq_size           <= io_sq_size[36];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[36];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[36];
             end
      4'h5 : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[37];
               grp10_sq_base_addr      <= io_sq_base_addr[37];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[37];
               grp10_port_id           <= io_port_id[37];
               grp10_cq_id             <= io_cq_id[37];
               grp10_current_stride    <= io_current_stride[37];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[37];
               grp10_sq_size           <= io_sq_size[37];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[37];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[37];
             end
      4'h6 : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[38];
               grp10_sq_base_addr      <= io_sq_base_addr[38];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[38];
               grp10_port_id           <= io_port_id[38];
               grp10_cq_id             <= io_cq_id[38];
               grp10_current_stride    <= io_current_stride[38];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[38];
               grp10_sq_size           <= io_sq_size[38];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[38];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[38];
             end
      4'h7 : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[39];
               grp10_sq_base_addr      <= io_sq_base_addr[39];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[39];
               grp10_port_id           <= io_port_id[39];
               grp10_cq_id             <= io_cq_id[39];
               grp10_current_stride    <= io_current_stride[39];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[39];
               grp10_sq_size           <= io_sq_size[39];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[39];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[39];
             end
      4'h8 : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[40];
               grp10_sq_base_addr      <= io_sq_base_addr[40];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[40];
               grp10_port_id           <= io_port_id[40];
               grp10_cq_id             <= io_cq_id[40];
               grp10_current_stride    <= io_current_stride[40];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[40];
               grp10_sq_size           <= io_sq_size[40];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[40];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[40];
             end
      4'h9 : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[41];
               grp10_sq_base_addr      <= io_sq_base_addr[41];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[41];
               grp10_port_id           <= io_port_id[41];
               grp10_cq_id             <= io_cq_id[41];
               grp10_current_stride    <= io_current_stride[41];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[41];
               grp10_sq_size           <= io_sq_size[41];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[41];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[41];
             end
      4'hA : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[42];
               grp10_sq_base_addr      <= io_sq_base_addr[42];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[42];
               grp10_port_id           <= io_port_id[42];
               grp10_cq_id             <= io_cq_id[42];
               grp10_current_stride    <= io_current_stride[42];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[42];
               grp10_sq_size           <= io_sq_size[42];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[42];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[42];
             end
      4'hB : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[43];
               grp10_sq_base_addr      <= io_sq_base_addr[43];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[43];
               grp10_port_id           <= io_port_id[43];
               grp10_cq_id             <= io_cq_id[43];
               grp10_current_stride    <= io_current_stride[43];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[43];
               grp10_sq_size           <= io_sq_size[43];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[43];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[43];
             end
      4'hC : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[44];
               grp10_sq_base_addr      <= io_sq_base_addr[44];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[44];
               grp10_port_id           <= io_port_id[44];
               grp10_cq_id             <= io_cq_id[44];
               grp10_current_stride    <= io_current_stride[44];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[44];
               grp10_sq_size           <= io_sq_size[44];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[44];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[44];
             end
      4'hD : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[45];
               grp10_sq_base_addr      <= io_sq_base_addr[45];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[45];
               grp10_port_id           <= io_port_id[45];
               grp10_cq_id             <= io_cq_id[45];
               grp10_current_stride    <= io_current_stride[45];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[45];
               grp10_sq_size           <= io_sq_size[45];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[45];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[45];
             end
      4'hE : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[46];
               grp10_sq_base_addr      <= io_sq_base_addr[46];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[46];
               grp10_port_id           <= io_port_id[46];
               grp10_cq_id             <= io_cq_id[46];
               grp10_current_stride    <= io_current_stride[46];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[46];
               grp10_sq_size           <= io_sq_size[46];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[46];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[46];
             end
      4'hF : begin
               grp10_sq_is_contiguous <= io_sq_is_contiguous[47];
               grp10_sq_base_addr      <= io_sq_base_addr[47];
               grp10_sq_head_ptr       <= req_sq_head_ptr_io[47];
               grp10_port_id           <= io_port_id[47];
               grp10_cq_id             <= io_cq_id[47];
               grp10_current_stride    <= io_current_stride[47];
               grp10_current_fetch_cnt <= io_current_fetch_cnt[47];
               grp10_sq_size           <= io_sq_size[47];
               grp10_prp_sq_base_addr  <= io_prp_sq_base_addr[47];
               grp10_current_prp_ptr_number <= io_current_prp_ptr_number[47];
             end
    endcase
  end
  else begin
    grp10_sq_is_contiguous  <= grp10_sq_is_contiguous ;
    grp10_sq_base_addr      <= grp10_sq_base_addr     ;
    grp10_sq_head_ptr       <= grp10_sq_head_ptr      ;
    grp10_port_id           <= grp10_port_id          ;
    grp10_cq_id             <= grp10_cq_id            ;
    grp10_current_stride    <= grp10_current_stride   ;
    grp10_current_fetch_cnt <= grp10_current_fetch_cnt;
    grp10_sq_size           <= grp10_sq_size          ;
    grp10_prp_sq_base_addr  <= grp10_prp_sq_base_addr ;
    grp10_current_prp_ptr_number <= grp10_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp11_sq_is_contiguous  <= 1'b0;
    grp11_sq_base_addr      <= 64'h0;
    grp11_sq_head_ptr       <= 16'h0;
    grp11_port_id           <= 1'b0;
    grp11_cq_id             <= 16'h0;
    grp11_current_stride    <= 17'h0;
    grp11_current_fetch_cnt <= 17'h0;
    grp11_sq_size           <= 16'h0;
    grp11_prp_sq_base_addr  <= 64'h0;
    grp11_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp11_sq_is_contiguous  <= io_sq_is_contiguous[48];
               grp11_sq_base_addr      <= io_sq_base_addr[48];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[48];
               grp11_port_id           <= io_port_id[48];
               grp11_cq_id             <= io_cq_id[48];
               grp11_current_stride    <= io_current_stride[48];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[48];
               grp11_sq_size           <= io_sq_size[48];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[48];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[48];
             end
      4'h1 : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[49];
               grp11_sq_base_addr      <= io_sq_base_addr[49];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[49];
               grp11_port_id           <= io_port_id[49];
               grp11_cq_id             <= io_cq_id[49];
               grp11_current_stride    <= io_current_stride[49];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[49];
               grp11_sq_size           <= io_sq_size[49];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[49];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[49];
             end
      4'h2 : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[50];
               grp11_sq_base_addr      <= io_sq_base_addr[50];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[50];
               grp11_port_id           <= io_port_id[50];
               grp11_cq_id             <= io_cq_id[50];
               grp11_current_stride    <= io_current_stride[50];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[50];
               grp11_sq_size           <= io_sq_size[50];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[50];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[50];
             end
      4'h3 : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[51];
               grp11_sq_base_addr      <= io_sq_base_addr[51];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[51];
               grp11_port_id           <= io_port_id[51];
               grp11_cq_id             <= io_cq_id[51];
               grp11_current_stride    <= io_current_stride[51];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[51];
               grp11_sq_size           <= io_sq_size[51];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[51];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[51];
             end
      4'h4 : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[52];
               grp11_sq_base_addr      <= io_sq_base_addr[52];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[52];
               grp11_port_id           <= io_port_id[52];
               grp11_cq_id             <= io_cq_id[52];
               grp11_current_stride    <= io_current_stride[52];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[52];
               grp11_sq_size           <= io_sq_size[52];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[52];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[52];
             end
      4'h5 : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[53];
               grp11_sq_base_addr      <= io_sq_base_addr[53];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[53];
               grp11_port_id           <= io_port_id[53];
               grp11_cq_id             <= io_cq_id[53];
               grp11_current_stride    <= io_current_stride[53];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[53];
               grp11_sq_size           <= io_sq_size[53];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[53];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[53];
             end
      4'h6 : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[54];
               grp11_sq_base_addr      <= io_sq_base_addr[54];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[54];
               grp11_port_id           <= io_port_id[54];
               grp11_cq_id             <= io_cq_id[54];
               grp11_current_stride    <= io_current_stride[54];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[54];
               grp11_sq_size           <= io_sq_size[54];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[54];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[54];
             end
      4'h7 : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[55];
               grp11_sq_base_addr      <= io_sq_base_addr[55];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[55];
               grp11_port_id           <= io_port_id[55];
               grp11_cq_id             <= io_cq_id[55];
               grp11_current_stride    <= io_current_stride[55];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[55];
               grp11_sq_size           <= io_sq_size[55];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[55];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[55];
             end
      4'h8 : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[56];
               grp11_sq_base_addr      <= io_sq_base_addr[56];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[56];
               grp11_port_id           <= io_port_id[56];
               grp11_cq_id             <= io_cq_id[56];
               grp11_current_stride    <= io_current_stride[56];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[56];
               grp11_sq_size           <= io_sq_size[56];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[56];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[56];
             end
      4'h9 : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[57];
               grp11_sq_base_addr      <= io_sq_base_addr[57];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[57];
               grp11_port_id           <= io_port_id[57];
               grp11_cq_id             <= io_cq_id[57];
               grp11_current_stride    <= io_current_stride[57];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[57];
               grp11_sq_size           <= io_sq_size[57];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[57];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[57];
             end
      4'hA : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[58];
               grp11_sq_base_addr      <= io_sq_base_addr[58];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[58];
               grp11_port_id           <= io_port_id[58];
               grp11_cq_id             <= io_cq_id[58];
               grp11_current_stride    <= io_current_stride[58];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[58];
               grp11_sq_size           <= io_sq_size[58];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[58];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[58];
             end
      4'hB : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[59];
               grp11_sq_base_addr      <= io_sq_base_addr[59];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[59];
               grp11_port_id           <= io_port_id[59];
               grp11_cq_id             <= io_cq_id[59];
               grp11_current_stride    <= io_current_stride[59];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[59];
               grp11_sq_size           <= io_sq_size[59];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[59];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[59];
             end
      4'hC : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[60];
               grp11_sq_base_addr      <= io_sq_base_addr[60];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[60];
               grp11_port_id           <= io_port_id[60];
               grp11_cq_id             <= io_cq_id[60];
               grp11_current_stride    <= io_current_stride[60];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[60];
               grp11_sq_size           <= io_sq_size[60];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[60];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[60];
             end
      4'hD : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[61];
               grp11_sq_base_addr      <= io_sq_base_addr[61];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[61];
               grp11_port_id           <= io_port_id[61];
               grp11_cq_id             <= io_cq_id[61];
               grp11_current_stride    <= io_current_stride[61];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[61];
               grp11_sq_size           <= io_sq_size[61];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[61];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[61];
             end
      4'hE : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[62];
               grp11_sq_base_addr      <= io_sq_base_addr[62];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[62];
               grp11_port_id           <= io_port_id[62];
               grp11_cq_id             <= io_cq_id[62];
               grp11_current_stride    <= io_current_stride[62];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[62];
               grp11_sq_size           <= io_sq_size[62];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[62];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[62];
             end
      4'hF : begin
               grp11_sq_is_contiguous <= io_sq_is_contiguous[63];
               grp11_sq_base_addr      <= io_sq_base_addr[63];
               grp11_sq_head_ptr       <= req_sq_head_ptr_io[63];
               grp11_port_id           <= io_port_id[63];
               grp11_cq_id             <= io_cq_id[63];
               grp11_current_stride    <= io_current_stride[63];
               grp11_current_fetch_cnt <= io_current_fetch_cnt[63];
               grp11_sq_size           <= io_sq_size[63];
               grp11_prp_sq_base_addr  <= io_prp_sq_base_addr[63];
               grp11_current_prp_ptr_number <= io_current_prp_ptr_number[63];
             end
    endcase
  end
  else begin
    grp11_sq_is_contiguous  <= grp11_sq_is_contiguous ;
    grp11_sq_base_addr      <= grp11_sq_base_addr     ;
    grp11_sq_head_ptr       <= grp11_sq_head_ptr      ;
    grp11_port_id           <= grp11_port_id          ;
    grp11_cq_id             <= grp11_cq_id            ;
    grp11_current_stride    <= grp11_current_stride   ;
    grp11_current_fetch_cnt <= grp11_current_fetch_cnt;
    grp11_sq_size           <= grp11_sq_size          ;
    grp11_prp_sq_base_addr  <= grp11_prp_sq_base_addr ;
    grp11_current_prp_ptr_number <= grp11_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp12_sq_is_contiguous  <= 1'b0;
    grp12_sq_base_addr      <= 64'h0;
    grp12_sq_head_ptr       <= 16'h0;
    grp12_port_id           <= 1'b0;
    grp12_cq_id             <= 16'h0;
    grp12_current_stride    <= 17'h0;
    grp12_current_fetch_cnt <= 17'h0;
    grp12_sq_size           <= 16'h0;
    grp12_prp_sq_base_addr  <= 64'h0;
    grp12_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp12_sq_is_contiguous  <= io_sq_is_contiguous[64];
               grp12_sq_base_addr      <= io_sq_base_addr[64];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[64];
               grp12_port_id           <= io_port_id[64];
               grp12_cq_id             <= io_cq_id[64];
               grp12_current_stride    <= io_current_stride[64];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[64];
               grp12_sq_size           <= io_sq_size[64];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[64];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[64];
             end
      4'h1 : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[65];
               grp12_sq_base_addr      <= io_sq_base_addr[65];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[65];
               grp12_port_id           <= io_port_id[65];
               grp12_cq_id             <= io_cq_id[65];
               grp12_current_stride    <= io_current_stride[65];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[65];
               grp12_sq_size           <= io_sq_size[65];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[65];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[65];
             end
      4'h2 : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[66];
               grp12_sq_base_addr      <= io_sq_base_addr[66];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[66];
               grp12_port_id           <= io_port_id[66];
               grp12_cq_id             <= io_cq_id[66];
               grp12_current_stride    <= io_current_stride[66];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[66];
               grp12_sq_size           <= io_sq_size[66];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[66];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[66];
             end
      4'h3 : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[67];
               grp12_sq_base_addr      <= io_sq_base_addr[67];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[67];
               grp12_port_id           <= io_port_id[67];
               grp12_cq_id             <= io_cq_id[67];
               grp12_current_stride    <= io_current_stride[67];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[67];
               grp12_sq_size           <= io_sq_size[67];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[67];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[67];
             end
      4'h4 : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[68];
               grp12_sq_base_addr      <= io_sq_base_addr[68];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[68];
               grp12_port_id           <= io_port_id[68];
               grp12_cq_id             <= io_cq_id[68];
               grp12_current_stride    <= io_current_stride[68];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[68];
               grp12_sq_size           <= io_sq_size[68];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[68];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[68];
             end
      4'h5 : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[69];
               grp12_sq_base_addr      <= io_sq_base_addr[69];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[69];
               grp12_port_id           <= io_port_id[69];
               grp12_cq_id             <= io_cq_id[69];
               grp12_current_stride    <= io_current_stride[69];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[69];
               grp12_sq_size           <= io_sq_size[69];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[69];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[69];
             end
      4'h6 : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[70];
               grp12_sq_base_addr      <= io_sq_base_addr[70];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[70];
               grp12_port_id           <= io_port_id[70];
               grp12_cq_id             <= io_cq_id[70];
               grp12_current_stride    <= io_current_stride[70];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[70];
               grp12_sq_size           <= io_sq_size[70];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[70];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[70];
             end
      4'h7 : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[71];
               grp12_sq_base_addr      <= io_sq_base_addr[71];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[71];
               grp12_port_id           <= io_port_id[71];
               grp12_cq_id             <= io_cq_id[71];
               grp12_current_stride    <= io_current_stride[71];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[71];
               grp12_sq_size           <= io_sq_size[71];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[71];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[71];
             end
      4'h8 : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[72];
               grp12_sq_base_addr      <= io_sq_base_addr[72];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[72];
               grp12_port_id           <= io_port_id[72];
               grp12_cq_id             <= io_cq_id[72];
               grp12_current_stride    <= io_current_stride[72];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[72];
               grp12_sq_size           <= io_sq_size[72];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[72];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[72];
             end
      4'h9 : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[73];
               grp12_sq_base_addr      <= io_sq_base_addr[73];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[73];
               grp12_port_id           <= io_port_id[73];
               grp12_cq_id             <= io_cq_id[73];
               grp12_current_stride    <= io_current_stride[73];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[73];
               grp12_sq_size           <= io_sq_size[73];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[73];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[73];
             end
      4'hA : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[74];
               grp12_sq_base_addr      <= io_sq_base_addr[74];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[74];
               grp12_port_id           <= io_port_id[74];
               grp12_cq_id             <= io_cq_id[74];
               grp12_current_stride    <= io_current_stride[74];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[74];
               grp12_sq_size           <= io_sq_size[74];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[74];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[74];
             end
      4'hB : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[75];
               grp12_sq_base_addr      <= io_sq_base_addr[75];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[75];
               grp12_port_id           <= io_port_id[75];
               grp12_cq_id             <= io_cq_id[75];
               grp12_current_stride    <= io_current_stride[75];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[75];
               grp12_sq_size           <= io_sq_size[75];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[75];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[75];
             end
      4'hC : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[76];
               grp12_sq_base_addr      <= io_sq_base_addr[76];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[76];
               grp12_port_id           <= io_port_id[76];
               grp12_cq_id             <= io_cq_id[76];
               grp12_current_stride    <= io_current_stride[76];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[76];
               grp12_sq_size           <= io_sq_size[76];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[76];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[76];
             end
      4'hD : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[77];
               grp12_sq_base_addr      <= io_sq_base_addr[77];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[77];
               grp12_port_id           <= io_port_id[77];
               grp12_cq_id             <= io_cq_id[77];
               grp12_current_stride    <= io_current_stride[77];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[77];
               grp12_sq_size           <= io_sq_size[77];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[77];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[77];
             end
      4'hE : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[78];
               grp12_sq_base_addr      <= io_sq_base_addr[78];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[78];
               grp12_port_id           <= io_port_id[78];
               grp12_cq_id             <= io_cq_id[78];
               grp12_current_stride    <= io_current_stride[78];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[78];
               grp12_sq_size           <= io_sq_size[78];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[78];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[78];
             end
      4'hF : begin
               grp12_sq_is_contiguous <= io_sq_is_contiguous[79];
               grp12_sq_base_addr      <= io_sq_base_addr[79];
               grp12_sq_head_ptr       <= req_sq_head_ptr_io[79];
               grp12_port_id           <= io_port_id[79];
               grp12_cq_id             <= io_cq_id[79];
               grp12_current_stride    <= io_current_stride[79];
               grp12_current_fetch_cnt <= io_current_fetch_cnt[79];
               grp12_sq_size           <= io_sq_size[79];
               grp12_prp_sq_base_addr  <= io_prp_sq_base_addr[79];
               grp12_current_prp_ptr_number <= io_current_prp_ptr_number[79];
             end
    endcase
  end
  else begin
    grp12_sq_is_contiguous  <= grp12_sq_is_contiguous ;
    grp12_sq_base_addr      <= grp12_sq_base_addr     ;
    grp12_sq_head_ptr       <= grp12_sq_head_ptr      ;
    grp12_port_id           <= grp12_port_id          ;
    grp12_cq_id             <= grp12_cq_id            ;
    grp12_current_stride    <= grp12_current_stride   ;
    grp12_current_fetch_cnt <= grp12_current_fetch_cnt;
    grp12_sq_size           <= grp12_sq_size          ;
    grp12_prp_sq_base_addr  <= grp12_prp_sq_base_addr ;
    grp12_current_prp_ptr_number <= grp12_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp13_sq_is_contiguous  <= 1'b0;
    grp13_sq_base_addr      <= 64'h0;
    grp13_sq_head_ptr       <= 16'h0;
    grp13_port_id           <= 1'b0;
    grp13_cq_id             <= 16'h0;
    grp13_current_stride    <= 17'h0;
    grp13_current_fetch_cnt <= 17'h0;
    grp13_sq_size           <= 16'h0;
    grp13_prp_sq_base_addr  <= 64'h0;
    grp13_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp13_sq_is_contiguous  <= io_sq_is_contiguous[80];
               grp13_sq_base_addr      <= io_sq_base_addr[80];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[80];
               grp13_port_id           <= io_port_id[80];
               grp13_cq_id             <= io_cq_id[80];
               grp13_current_stride    <= io_current_stride[80];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[80];
               grp13_sq_size           <= io_sq_size[80];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[80];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[80];
             end
      4'h1 : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[81];
               grp13_sq_base_addr      <= io_sq_base_addr[81];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[81];
               grp13_port_id           <= io_port_id[81];
               grp13_cq_id             <= io_cq_id[81];
               grp13_current_stride    <= io_current_stride[81];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[81];
               grp13_sq_size           <= io_sq_size[81];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[81];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[81];
             end
      4'h2 : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[82];
               grp13_sq_base_addr      <= io_sq_base_addr[82];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[82];
               grp13_port_id           <= io_port_id[82];
               grp13_cq_id             <= io_cq_id[82];
               grp13_current_stride    <= io_current_stride[82];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[82];
               grp13_sq_size           <= io_sq_size[82];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[82];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[82];
             end
      4'h3 : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[83];
               grp13_sq_base_addr      <= io_sq_base_addr[83];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[83];
               grp13_port_id           <= io_port_id[83];
               grp13_cq_id             <= io_cq_id[83];
               grp13_current_stride    <= io_current_stride[83];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[83];
               grp13_sq_size           <= io_sq_size[83];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[83];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[83];
             end
      4'h4 : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[84];
               grp13_sq_base_addr      <= io_sq_base_addr[84];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[84];
               grp13_port_id           <= io_port_id[84];
               grp13_cq_id             <= io_cq_id[84];
               grp13_current_stride    <= io_current_stride[84];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[84];
               grp13_sq_size           <= io_sq_size[84];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[84];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[84];
             end
      4'h5 : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[85];
               grp13_sq_base_addr      <= io_sq_base_addr[85];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[85];
               grp13_port_id           <= io_port_id[85];
               grp13_cq_id             <= io_cq_id[85];
               grp13_current_stride    <= io_current_stride[85];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[85];
               grp13_sq_size           <= io_sq_size[85];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[85];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[85];
             end
      4'h6 : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[86];
               grp13_sq_base_addr      <= io_sq_base_addr[86];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[86];
               grp13_port_id           <= io_port_id[86];
               grp13_cq_id             <= io_cq_id[86];
               grp13_current_stride    <= io_current_stride[86];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[86];
               grp13_sq_size           <= io_sq_size[86];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[86];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[86];
             end
      4'h7 : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[87];
               grp13_sq_base_addr      <= io_sq_base_addr[87];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[87];
               grp13_port_id           <= io_port_id[87];
               grp13_cq_id             <= io_cq_id[87];
               grp13_current_stride    <= io_current_stride[87];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[87];
               grp13_sq_size           <= io_sq_size[87];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[87];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[87];
             end
      4'h8 : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[88];
               grp13_sq_base_addr      <= io_sq_base_addr[88];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[88];
               grp13_port_id           <= io_port_id[88];
               grp13_cq_id             <= io_cq_id[88];
               grp13_current_stride    <= io_current_stride[88];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[88];
               grp13_sq_size           <= io_sq_size[88];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[88];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[88];
             end
      4'h9 : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[89];
               grp13_sq_base_addr      <= io_sq_base_addr[89];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[89];
               grp13_port_id           <= io_port_id[89];
               grp13_cq_id             <= io_cq_id[89];
               grp13_current_stride    <= io_current_stride[89];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[89];
               grp13_sq_size           <= io_sq_size[89];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[89];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[89];
             end
      4'hA : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[90];
               grp13_sq_base_addr      <= io_sq_base_addr[90];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[90];
               grp13_port_id           <= io_port_id[90];
               grp13_cq_id             <= io_cq_id[90];
               grp13_current_stride    <= io_current_stride[90];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[90];
               grp13_sq_size           <= io_sq_size[90];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[90];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[90];
             end
      4'hB : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[91];
               grp13_sq_base_addr      <= io_sq_base_addr[91];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[91];
               grp13_port_id           <= io_port_id[91];
               grp13_cq_id             <= io_cq_id[91];
               grp13_current_stride    <= io_current_stride[91];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[91];
               grp13_sq_size           <= io_sq_size[91];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[91];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[91];
             end
      4'hC : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[92];
               grp13_sq_base_addr      <= io_sq_base_addr[92];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[92];
               grp13_port_id           <= io_port_id[92];
               grp13_cq_id             <= io_cq_id[92];
               grp13_current_stride    <= io_current_stride[92];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[92];
               grp13_sq_size           <= io_sq_size[92];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[92];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[92];
             end
      4'hD : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[93];
               grp13_sq_base_addr      <= io_sq_base_addr[93];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[93];
               grp13_port_id           <= io_port_id[93];
               grp13_cq_id             <= io_cq_id[93];
               grp13_current_stride    <= io_current_stride[93];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[93];
               grp13_sq_size           <= io_sq_size[93];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[93];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[93];
             end
      4'hE : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[94];
               grp13_sq_base_addr      <= io_sq_base_addr[94];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[94];
               grp13_port_id           <= io_port_id[94];
               grp13_cq_id             <= io_cq_id[94];
               grp13_current_stride    <= io_current_stride[94];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[94];
               grp13_sq_size           <= io_sq_size[94];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[94];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[94];
             end
      4'hF : begin
               grp13_sq_is_contiguous <= io_sq_is_contiguous[95];
               grp13_sq_base_addr      <= io_sq_base_addr[95];
               grp13_sq_head_ptr       <= req_sq_head_ptr_io[95];
               grp13_port_id           <= io_port_id[95];
               grp13_cq_id             <= io_cq_id[95];
               grp13_current_stride    <= io_current_stride[95];
               grp13_current_fetch_cnt <= io_current_fetch_cnt[95];
               grp13_sq_size           <= io_sq_size[95];
               grp13_prp_sq_base_addr  <= io_prp_sq_base_addr[95];
               grp13_current_prp_ptr_number <= io_current_prp_ptr_number[95];
             end
    endcase
  end
  else begin
    grp13_sq_is_contiguous  <= grp13_sq_is_contiguous ;
    grp13_sq_base_addr      <= grp13_sq_base_addr     ;
    grp13_sq_head_ptr       <= grp13_sq_head_ptr      ;
    grp13_port_id           <= grp13_port_id          ;
    grp13_cq_id             <= grp13_cq_id            ;
    grp13_current_stride    <= grp13_current_stride   ;
    grp13_current_fetch_cnt <= grp13_current_fetch_cnt;
    grp13_sq_size           <= grp13_sq_size          ;
    grp13_prp_sq_base_addr  <= grp13_prp_sq_base_addr ;
    grp13_current_prp_ptr_number <= grp13_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp14_sq_is_contiguous  <= 1'b0;
    grp14_sq_base_addr      <= 64'h0;
    grp14_sq_head_ptr       <= 16'h0;
    grp14_port_id           <= 1'b0;
    grp14_cq_id             <= 16'h0;
    grp14_current_stride    <= 17'h0;
    grp14_current_fetch_cnt <= 17'h0;
    grp14_sq_size           <= 16'h0;
    grp14_prp_sq_base_addr  <= 64'h0;
    grp14_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp14_sq_is_contiguous  <= io_sq_is_contiguous[96];
               grp14_sq_base_addr      <= io_sq_base_addr[96];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[96];
               grp14_port_id           <= io_port_id[96];
               grp14_cq_id             <= io_cq_id[96];
               grp14_current_stride    <= io_current_stride[96];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[96];
               grp14_sq_size           <= io_sq_size[96];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[96];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[96];
             end
      4'h1 : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[97];
               grp14_sq_base_addr      <= io_sq_base_addr[97];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[97];
               grp14_port_id           <= io_port_id[97];
               grp14_cq_id             <= io_cq_id[97];
               grp14_current_stride    <= io_current_stride[97];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[97];
               grp14_sq_size           <= io_sq_size[97];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[97];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[97];
             end
      4'h2 : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[98];
               grp14_sq_base_addr      <= io_sq_base_addr[98];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[98];
               grp14_port_id           <= io_port_id[98];
               grp14_cq_id             <= io_cq_id[98];
               grp14_current_stride    <= io_current_stride[98];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[98];
               grp14_sq_size           <= io_sq_size[98];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[98];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[98];
             end
      4'h3 : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[99];
               grp14_sq_base_addr      <= io_sq_base_addr[99];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[99];
               grp14_port_id           <= io_port_id[99];
               grp14_cq_id             <= io_cq_id[99];
               grp14_current_stride    <= io_current_stride[99];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[99];
               grp14_sq_size           <= io_sq_size[99];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[99];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[99];
             end
      4'h4 : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[100];
               grp14_sq_base_addr      <= io_sq_base_addr[100];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[100];
               grp14_port_id           <= io_port_id[100];
               grp14_cq_id             <= io_cq_id[100];
               grp14_current_stride    <= io_current_stride[100];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[100];
               grp14_sq_size           <= io_sq_size[100];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[100];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[100];
             end
      4'h5 : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[101];
               grp14_sq_base_addr      <= io_sq_base_addr[101];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[101];
               grp14_port_id           <= io_port_id[101];
               grp14_cq_id             <= io_cq_id[101];
               grp14_current_stride    <= io_current_stride[101];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[101];
               grp14_sq_size           <= io_sq_size[101];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[101];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[101];
             end
      4'h6 : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[102];
               grp14_sq_base_addr      <= io_sq_base_addr[102];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[102];
               grp14_port_id           <= io_port_id[102];
               grp14_cq_id             <= io_cq_id[102];
               grp14_current_stride    <= io_current_stride[102];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[102];
               grp14_sq_size           <= io_sq_size[102];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[102];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[102];
             end
      4'h7 : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[103];
               grp14_sq_base_addr      <= io_sq_base_addr[103];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[103];
               grp14_port_id           <= io_port_id[103];
               grp14_cq_id             <= io_cq_id[103];
               grp14_current_stride    <= io_current_stride[103];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[103];
               grp14_sq_size           <= io_sq_size[103];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[103];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[103];
             end
      4'h8 : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[104];
               grp14_sq_base_addr      <= io_sq_base_addr[104];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[104];
               grp14_port_id           <= io_port_id[104];
               grp14_cq_id             <= io_cq_id[104];
               grp14_current_stride    <= io_current_stride[104];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[104];
               grp14_sq_size           <= io_sq_size[104];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[104];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[104];
             end
      4'h9 : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[105];
               grp14_sq_base_addr      <= io_sq_base_addr[105];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[105];
               grp14_port_id           <= io_port_id[105];
               grp14_cq_id             <= io_cq_id[105];
               grp14_current_stride    <= io_current_stride[105];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[105];
               grp14_sq_size           <= io_sq_size[105];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[105];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[105];
             end
      4'hA : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[106];
               grp14_sq_base_addr      <= io_sq_base_addr[106];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[106];
               grp14_port_id           <= io_port_id[106];
               grp14_cq_id             <= io_cq_id[106];
               grp14_current_stride    <= io_current_stride[106];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[106];
               grp14_sq_size           <= io_sq_size[106];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[106];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[106];
             end
      4'hB : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[107];
               grp14_sq_base_addr      <= io_sq_base_addr[107];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[107];
               grp14_port_id           <= io_port_id[107];
               grp14_cq_id             <= io_cq_id[107];
               grp14_current_stride    <= io_current_stride[107];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[107];
               grp14_sq_size           <= io_sq_size[107];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[107];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[107];
             end
      4'hC : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[108];
               grp14_sq_base_addr      <= io_sq_base_addr[108];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[108];
               grp14_port_id           <= io_port_id[108];
               grp14_cq_id             <= io_cq_id[108];
               grp14_current_stride    <= io_current_stride[108];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[108];
               grp14_sq_size           <= io_sq_size[108];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[108];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[108];
             end
      4'hD : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[109];
               grp14_sq_base_addr      <= io_sq_base_addr[109];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[109];
               grp14_port_id           <= io_port_id[109];
               grp14_cq_id             <= io_cq_id[109];
               grp14_current_stride    <= io_current_stride[109];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[109];
               grp14_sq_size           <= io_sq_size[109];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[109];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[109];
             end
      4'hE : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[110];
               grp14_sq_base_addr      <= io_sq_base_addr[110];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[110];
               grp14_port_id           <= io_port_id[110];
               grp14_cq_id             <= io_cq_id[110];
               grp14_current_stride    <= io_current_stride[110];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[110];
               grp14_sq_size           <= io_sq_size[110];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[110];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[110];
             end
      4'hF : begin
               grp14_sq_is_contiguous <= io_sq_is_contiguous[111];
               grp14_sq_base_addr      <= io_sq_base_addr[111];
               grp14_sq_head_ptr       <= req_sq_head_ptr_io[111];
               grp14_port_id           <= io_port_id[111];
               grp14_cq_id             <= io_cq_id[111];
               grp14_current_stride    <= io_current_stride[111];
               grp14_current_fetch_cnt <= io_current_fetch_cnt[111];
               grp14_sq_size           <= io_sq_size[111];
               grp14_prp_sq_base_addr  <= io_prp_sq_base_addr[111];
               grp14_current_prp_ptr_number <= io_current_prp_ptr_number[111];
             end
    endcase
  end
  else begin
    grp14_sq_is_contiguous  <= grp14_sq_is_contiguous ;
    grp14_sq_base_addr      <= grp14_sq_base_addr     ;
    grp14_sq_head_ptr       <= grp14_sq_head_ptr      ;
    grp14_port_id           <= grp14_port_id          ;
    grp14_cq_id             <= grp14_cq_id            ;
    grp14_current_stride    <= grp14_current_stride   ;
    grp14_current_fetch_cnt <= grp14_current_fetch_cnt;
    grp14_sq_size           <= grp14_sq_size          ;
    grp14_prp_sq_base_addr  <= grp14_prp_sq_base_addr ;
    grp14_current_prp_ptr_number <= grp14_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp15_sq_is_contiguous  <= 1'b0;
    grp15_sq_base_addr      <= 64'h0;
    grp15_sq_head_ptr       <= 16'h0;
    grp15_port_id           <= 1'b0;
    grp15_cq_id             <= 16'h0;
    grp15_current_stride    <= 17'h0;
    grp15_current_fetch_cnt <= 17'h0;
    grp15_sq_size           <= 16'h0;
    grp15_prp_sq_base_addr  <= 64'h0;
    grp15_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp15_sq_is_contiguous  <= io_sq_is_contiguous[112];
               grp15_sq_base_addr      <= io_sq_base_addr[112];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[112];
               grp15_port_id           <= io_port_id[112];
               grp15_cq_id             <= io_cq_id[112];
               grp15_current_stride    <= io_current_stride[112];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[112];
               grp15_sq_size           <= io_sq_size[112];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[112];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[112];
             end
      4'h1 : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[113];
               grp15_sq_base_addr      <= io_sq_base_addr[113];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[113];
               grp15_port_id           <= io_port_id[113];
               grp15_cq_id             <= io_cq_id[113];
               grp15_current_stride    <= io_current_stride[113];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[113];
               grp15_sq_size           <= io_sq_size[113];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[113];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[113];
             end
      4'h2 : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[114];
               grp15_sq_base_addr      <= io_sq_base_addr[114];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[114];
               grp15_port_id           <= io_port_id[114];
               grp15_cq_id             <= io_cq_id[114];
               grp15_current_stride    <= io_current_stride[114];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[114];
               grp15_sq_size           <= io_sq_size[114];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[114];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[114];
             end
      4'h3 : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[115];
               grp15_sq_base_addr      <= io_sq_base_addr[115];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[115];
               grp15_port_id           <= io_port_id[115];
               grp15_cq_id             <= io_cq_id[115];
               grp15_current_stride    <= io_current_stride[115];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[115];
               grp15_sq_size           <= io_sq_size[115];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[115];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[115];
             end
      4'h4 : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[116];
               grp15_sq_base_addr      <= io_sq_base_addr[116];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[116];
               grp15_port_id           <= io_port_id[116];
               grp15_cq_id             <= io_cq_id[116];
               grp15_current_stride    <= io_current_stride[116];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[116];
               grp15_sq_size           <= io_sq_size[116];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[116];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[116];
             end
      4'h5 : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[117];
               grp15_sq_base_addr      <= io_sq_base_addr[117];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[117];
               grp15_port_id           <= io_port_id[117];
               grp15_cq_id             <= io_cq_id[117];
               grp15_current_stride    <= io_current_stride[117];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[117];
               grp15_sq_size           <= io_sq_size[117];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[117];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[117];
             end
      4'h6 : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[118];
               grp15_sq_base_addr      <= io_sq_base_addr[118];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[118];
               grp15_port_id           <= io_port_id[118];
               grp15_cq_id             <= io_cq_id[118];
               grp15_current_stride    <= io_current_stride[118];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[118];
               grp15_sq_size           <= io_sq_size[118];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[118];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[118];
             end
      4'h7 : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[119];
               grp15_sq_base_addr      <= io_sq_base_addr[119];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[119];
               grp15_port_id           <= io_port_id[119];
               grp15_cq_id             <= io_cq_id[119];
               grp15_current_stride    <= io_current_stride[119];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[119];
               grp15_sq_size           <= io_sq_size[119];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[119];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[119];
             end
      4'h8 : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[120];
               grp15_sq_base_addr      <= io_sq_base_addr[120];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[120];
               grp15_port_id           <= io_port_id[120];
               grp15_cq_id             <= io_cq_id[120];
               grp15_current_stride    <= io_current_stride[120];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[120];
               grp15_sq_size           <= io_sq_size[120];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[120];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[120];
             end
      4'h9 : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[121];
               grp15_sq_base_addr      <= io_sq_base_addr[121];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[121];
               grp15_port_id           <= io_port_id[121];
               grp15_cq_id             <= io_cq_id[121];
               grp15_current_stride    <= io_current_stride[121];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[121];
               grp15_sq_size           <= io_sq_size[121];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[121];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[121];
             end
      4'hA : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[122];
               grp15_sq_base_addr      <= io_sq_base_addr[122];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[122];
               grp15_port_id           <= io_port_id[122];
               grp15_cq_id             <= io_cq_id[122];
               grp15_current_stride    <= io_current_stride[122];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[122];
               grp15_sq_size           <= io_sq_size[122];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[122];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[122];
             end
      4'hB : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[123];
               grp15_sq_base_addr      <= io_sq_base_addr[123];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[123];
               grp15_port_id           <= io_port_id[123];
               grp15_cq_id             <= io_cq_id[123];
               grp15_current_stride    <= io_current_stride[123];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[123];
               grp15_sq_size           <= io_sq_size[123];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[123];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[123];
             end
      4'hC : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[124];
               grp15_sq_base_addr      <= io_sq_base_addr[124];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[124];
               grp15_port_id           <= io_port_id[124];
               grp15_cq_id             <= io_cq_id[124];
               grp15_current_stride    <= io_current_stride[124];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[124];
               grp15_sq_size           <= io_sq_size[124];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[124];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[124];
             end
      4'hD : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[125];
               grp15_sq_base_addr      <= io_sq_base_addr[125];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[125];
               grp15_port_id           <= io_port_id[125];
               grp15_cq_id             <= io_cq_id[125];
               grp15_current_stride    <= io_current_stride[125];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[125];
               grp15_sq_size           <= io_sq_size[125];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[125];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[125];
             end
      4'hE : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[126];
               grp15_sq_base_addr      <= io_sq_base_addr[126];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[126];
               grp15_port_id           <= io_port_id[126];
               grp15_cq_id             <= io_cq_id[126];
               grp15_current_stride    <= io_current_stride[126];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[126];
               grp15_sq_size           <= io_sq_size[126];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[126];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[126];
             end
      4'hF : begin
               grp15_sq_is_contiguous <= io_sq_is_contiguous[127];
               grp15_sq_base_addr      <= io_sq_base_addr[127];
               grp15_sq_head_ptr       <= req_sq_head_ptr_io[127];
               grp15_port_id           <= io_port_id[127];
               grp15_cq_id             <= io_cq_id[127];
               grp15_current_stride    <= io_current_stride[127];
               grp15_current_fetch_cnt <= io_current_fetch_cnt[127];
               grp15_sq_size           <= io_sq_size[127];
               grp15_prp_sq_base_addr  <= io_prp_sq_base_addr[127];
               grp15_current_prp_ptr_number <= io_current_prp_ptr_number[127];
             end
    endcase
  end
  else begin
    grp15_sq_is_contiguous  <= grp15_sq_is_contiguous ;
    grp15_sq_base_addr      <= grp15_sq_base_addr     ;
    grp15_sq_head_ptr       <= grp15_sq_head_ptr      ;
    grp15_port_id           <= grp15_port_id          ;
    grp15_cq_id             <= grp15_cq_id            ;
    grp15_current_stride    <= grp15_current_stride   ;
    grp15_current_fetch_cnt <= grp15_current_fetch_cnt;
    grp15_sq_size           <= grp15_sq_size          ;
    grp15_prp_sq_base_addr  <= grp15_prp_sq_base_addr ;
    grp15_current_prp_ptr_number <= grp15_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp16_sq_is_contiguous  <= 1'b0;
    grp16_sq_base_addr      <= 64'h0;
    grp16_sq_head_ptr       <= 16'h0;
    grp16_port_id           <= 1'b0;
    grp16_cq_id             <= 16'h0;
    grp16_current_stride    <= 17'h0;
    grp16_current_fetch_cnt <= 17'h0;
    grp16_sq_size           <= 16'h0;
    grp16_prp_sq_base_addr  <= 64'h0;
    grp16_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp16_sq_is_contiguous  <= io_sq_is_contiguous[128];
               grp16_sq_base_addr      <= io_sq_base_addr[128];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[128];
               grp16_port_id           <= io_port_id[128];
               grp16_cq_id             <= io_cq_id[128];
               grp16_current_stride    <= io_current_stride[128];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[128];
               grp16_sq_size           <= io_sq_size[128];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[128];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[128];
             end
      4'h1 : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[129];
               grp16_sq_base_addr      <= io_sq_base_addr[129];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[129];
               grp16_port_id           <= io_port_id[129];
               grp16_cq_id             <= io_cq_id[129];
               grp16_current_stride    <= io_current_stride[129];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[129];
               grp16_sq_size           <= io_sq_size[129];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[129];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[129];
             end
      4'h2 : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[130];
               grp16_sq_base_addr      <= io_sq_base_addr[130];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[130];
               grp16_port_id           <= io_port_id[130];
               grp16_cq_id             <= io_cq_id[130];
               grp16_current_stride    <= io_current_stride[130];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[130];
               grp16_sq_size           <= io_sq_size[130];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[130];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[130];
             end
      4'h3 : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[131];
               grp16_sq_base_addr      <= io_sq_base_addr[131];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[131];
               grp16_port_id           <= io_port_id[131];
               grp16_cq_id             <= io_cq_id[131];
               grp16_current_stride    <= io_current_stride[131];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[131];
               grp16_sq_size           <= io_sq_size[131];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[131];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[131];
             end
      4'h4 : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[132];
               grp16_sq_base_addr      <= io_sq_base_addr[132];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[132];
               grp16_port_id           <= io_port_id[132];
               grp16_cq_id             <= io_cq_id[132];
               grp16_current_stride    <= io_current_stride[132];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[132];
               grp16_sq_size           <= io_sq_size[132];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[132];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[132];
             end
      4'h5 : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[133];
               grp16_sq_base_addr      <= io_sq_base_addr[133];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[133];
               grp16_port_id           <= io_port_id[133];
               grp16_cq_id             <= io_cq_id[133];
               grp16_current_stride    <= io_current_stride[133];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[133];
               grp16_sq_size           <= io_sq_size[133];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[133];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[133];
             end
      4'h6 : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[134];
               grp16_sq_base_addr      <= io_sq_base_addr[134];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[134];
               grp16_port_id           <= io_port_id[134];
               grp16_cq_id             <= io_cq_id[134];
               grp16_current_stride    <= io_current_stride[134];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[134];
               grp16_sq_size           <= io_sq_size[134];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[134];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[134];
             end
      4'h7 : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[135];
               grp16_sq_base_addr      <= io_sq_base_addr[135];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[135];
               grp16_port_id           <= io_port_id[135];
               grp16_cq_id             <= io_cq_id[135];
               grp16_current_stride    <= io_current_stride[135];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[135];
               grp16_sq_size           <= io_sq_size[135];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[135];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[135];
             end
      4'h8 : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[136];
               grp16_sq_base_addr      <= io_sq_base_addr[136];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[136];
               grp16_port_id           <= io_port_id[136];
               grp16_cq_id             <= io_cq_id[136];
               grp16_current_stride    <= io_current_stride[136];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[136];
               grp16_sq_size           <= io_sq_size[136];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[136];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[136];
             end
      4'h9 : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[137];
               grp16_sq_base_addr      <= io_sq_base_addr[137];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[137];
               grp16_port_id           <= io_port_id[137];
               grp16_cq_id             <= io_cq_id[137];
               grp16_current_stride    <= io_current_stride[137];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[137];
               grp16_sq_size           <= io_sq_size[137];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[137];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[137];
             end
      4'hA : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[138];
               grp16_sq_base_addr      <= io_sq_base_addr[138];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[138];
               grp16_port_id           <= io_port_id[138];
               grp16_cq_id             <= io_cq_id[138];
               grp16_current_stride    <= io_current_stride[138];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[138];
               grp16_sq_size           <= io_sq_size[138];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[138];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[138];
             end
      4'hB : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[139];
               grp16_sq_base_addr      <= io_sq_base_addr[139];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[139];
               grp16_port_id           <= io_port_id[139];
               grp16_cq_id             <= io_cq_id[139];
               grp16_current_stride    <= io_current_stride[139];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[139];
               grp16_sq_size           <= io_sq_size[139];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[139];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[139];
             end
      4'hC : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[140];
               grp16_sq_base_addr      <= io_sq_base_addr[140];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[140];
               grp16_port_id           <= io_port_id[140];
               grp16_cq_id             <= io_cq_id[140];
               grp16_current_stride    <= io_current_stride[140];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[140];
               grp16_sq_size           <= io_sq_size[140];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[140];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[140];
             end
      4'hD : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[141];
               grp16_sq_base_addr      <= io_sq_base_addr[141];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[141];
               grp16_port_id           <= io_port_id[141];
               grp16_cq_id             <= io_cq_id[141];
               grp16_current_stride    <= io_current_stride[141];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[141];
               grp16_sq_size           <= io_sq_size[141];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[141];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[141];
             end
      4'hE : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[142];
               grp16_sq_base_addr      <= io_sq_base_addr[142];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[142];
               grp16_port_id           <= io_port_id[142];
               grp16_cq_id             <= io_cq_id[142];
               grp16_current_stride    <= io_current_stride[142];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[142];
               grp16_sq_size           <= io_sq_size[142];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[142];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[142];
             end
      4'hF : begin
               grp16_sq_is_contiguous <= io_sq_is_contiguous[143];
               grp16_sq_base_addr      <= io_sq_base_addr[143];
               grp16_sq_head_ptr       <= req_sq_head_ptr_io[143];
               grp16_port_id           <= io_port_id[143];
               grp16_cq_id             <= io_cq_id[143];
               grp16_current_stride    <= io_current_stride[143];
               grp16_current_fetch_cnt <= io_current_fetch_cnt[143];
               grp16_sq_size           <= io_sq_size[143];
               grp16_prp_sq_base_addr  <= io_prp_sq_base_addr[143];
               grp16_current_prp_ptr_number <= io_current_prp_ptr_number[143];
             end
    endcase
  end
  else begin
    grp16_sq_is_contiguous  <= grp16_sq_is_contiguous ;
    grp16_sq_base_addr      <= grp16_sq_base_addr     ;
    grp16_sq_head_ptr       <= grp16_sq_head_ptr      ;
    grp16_port_id           <= grp16_port_id          ;
    grp16_cq_id             <= grp16_cq_id            ;
    grp16_current_stride    <= grp16_current_stride   ;
    grp16_current_fetch_cnt <= grp16_current_fetch_cnt;
    grp16_sq_size           <= grp16_sq_size          ;
    grp16_prp_sq_base_addr  <= grp16_prp_sq_base_addr ;
    grp16_current_prp_ptr_number <= grp16_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp17_sq_is_contiguous  <= 1'b0;
    grp17_sq_base_addr      <= 64'h0;
    grp17_sq_head_ptr       <= 16'h0;
    grp17_port_id           <= 1'b0;
    grp17_cq_id             <= 16'h0;
    grp17_current_stride    <= 17'h0;
    grp17_current_fetch_cnt <= 17'h0;
    grp17_sq_size           <= 16'h0;
    grp17_prp_sq_base_addr  <= 64'h0;
    grp17_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp17_sq_is_contiguous  <= io_sq_is_contiguous[144];
               grp17_sq_base_addr      <= io_sq_base_addr[144];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[144];
               grp17_port_id           <= io_port_id[144];
               grp17_cq_id             <= io_cq_id[144];
               grp17_current_stride    <= io_current_stride[144];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[144];
               grp17_sq_size           <= io_sq_size[144];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[144];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[144];
             end
      4'h1 : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[145];
               grp17_sq_base_addr      <= io_sq_base_addr[145];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[145];
               grp17_port_id           <= io_port_id[145];
               grp17_cq_id             <= io_cq_id[145];
               grp17_current_stride    <= io_current_stride[145];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[145];
               grp17_sq_size           <= io_sq_size[145];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[145];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[145];
             end
      4'h2 : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[146];
               grp17_sq_base_addr      <= io_sq_base_addr[146];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[146];
               grp17_port_id           <= io_port_id[146];
               grp17_cq_id             <= io_cq_id[146];
               grp17_current_stride    <= io_current_stride[146];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[146];
               grp17_sq_size           <= io_sq_size[146];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[146];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[146];
             end
      4'h3 : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[147];
               grp17_sq_base_addr      <= io_sq_base_addr[147];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[147];
               grp17_port_id           <= io_port_id[147];
               grp17_cq_id             <= io_cq_id[147];
               grp17_current_stride    <= io_current_stride[147];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[147];
               grp17_sq_size           <= io_sq_size[147];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[147];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[147];
             end
      4'h4 : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[148];
               grp17_sq_base_addr      <= io_sq_base_addr[148];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[148];
               grp17_port_id           <= io_port_id[148];
               grp17_cq_id             <= io_cq_id[148];
               grp17_current_stride    <= io_current_stride[148];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[148];
               grp17_sq_size           <= io_sq_size[148];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[148];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[148];
             end
      4'h5 : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[149];
               grp17_sq_base_addr      <= io_sq_base_addr[149];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[149];
               grp17_port_id           <= io_port_id[149];
               grp17_cq_id             <= io_cq_id[149];
               grp17_current_stride    <= io_current_stride[149];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[149];
               grp17_sq_size           <= io_sq_size[149];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[149];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[149];
             end
      4'h6 : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[150];
               grp17_sq_base_addr      <= io_sq_base_addr[150];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[150];
               grp17_port_id           <= io_port_id[150];
               grp17_cq_id             <= io_cq_id[150];
               grp17_current_stride    <= io_current_stride[150];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[150];
               grp17_sq_size           <= io_sq_size[150];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[150];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[150];
             end
      4'h7 : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[151];
               grp17_sq_base_addr      <= io_sq_base_addr[151];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[151];
               grp17_port_id           <= io_port_id[151];
               grp17_cq_id             <= io_cq_id[151];
               grp17_current_stride    <= io_current_stride[151];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[151];
               grp17_sq_size           <= io_sq_size[151];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[151];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[151];
             end
      4'h8 : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[152];
               grp17_sq_base_addr      <= io_sq_base_addr[152];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[152];
               grp17_port_id           <= io_port_id[152];
               grp17_cq_id             <= io_cq_id[152];
               grp17_current_stride    <= io_current_stride[152];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[152];
               grp17_sq_size           <= io_sq_size[152];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[152];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[152];
             end
      4'h9 : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[153];
               grp17_sq_base_addr      <= io_sq_base_addr[153];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[153];
               grp17_port_id           <= io_port_id[153];
               grp17_cq_id             <= io_cq_id[153];
               grp17_current_stride    <= io_current_stride[153];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[153];
               grp17_sq_size           <= io_sq_size[153];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[153];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[153];
             end
      4'hA : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[154];
               grp17_sq_base_addr      <= io_sq_base_addr[154];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[154];
               grp17_port_id           <= io_port_id[154];
               grp17_cq_id             <= io_cq_id[154];
               grp17_current_stride    <= io_current_stride[154];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[154];
               grp17_sq_size           <= io_sq_size[154];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[154];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[154];
             end
      4'hB : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[155];
               grp17_sq_base_addr      <= io_sq_base_addr[155];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[155];
               grp17_port_id           <= io_port_id[155];
               grp17_cq_id             <= io_cq_id[155];
               grp17_current_stride    <= io_current_stride[155];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[155];
               grp17_sq_size           <= io_sq_size[155];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[155];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[155];
             end
      4'hC : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[156];
               grp17_sq_base_addr      <= io_sq_base_addr[156];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[156];
               grp17_port_id           <= io_port_id[156];
               grp17_cq_id             <= io_cq_id[156];
               grp17_current_stride    <= io_current_stride[156];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[156];
               grp17_sq_size           <= io_sq_size[156];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[156];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[156];
             end
      4'hD : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[157];
               grp17_sq_base_addr      <= io_sq_base_addr[157];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[157];
               grp17_port_id           <= io_port_id[157];
               grp17_cq_id             <= io_cq_id[157];
               grp17_current_stride    <= io_current_stride[157];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[157];
               grp17_sq_size           <= io_sq_size[157];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[157];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[157];
             end
      4'hE : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[158];
               grp17_sq_base_addr      <= io_sq_base_addr[158];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[158];
               grp17_port_id           <= io_port_id[158];
               grp17_cq_id             <= io_cq_id[158];
               grp17_current_stride    <= io_current_stride[158];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[158];
               grp17_sq_size           <= io_sq_size[158];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[158];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[158];
             end
      4'hF : begin
               grp17_sq_is_contiguous <= io_sq_is_contiguous[159];
               grp17_sq_base_addr      <= io_sq_base_addr[159];
               grp17_sq_head_ptr       <= req_sq_head_ptr_io[159];
               grp17_port_id           <= io_port_id[159];
               grp17_cq_id             <= io_cq_id[159];
               grp17_current_stride    <= io_current_stride[159];
               grp17_current_fetch_cnt <= io_current_fetch_cnt[159];
               grp17_sq_size           <= io_sq_size[159];
               grp17_prp_sq_base_addr  <= io_prp_sq_base_addr[159];
               grp17_current_prp_ptr_number <= io_current_prp_ptr_number[159];
             end
    endcase
  end
  else begin
    grp17_sq_is_contiguous  <= grp17_sq_is_contiguous ;
    grp17_sq_base_addr      <= grp17_sq_base_addr     ;
    grp17_sq_head_ptr       <= grp17_sq_head_ptr      ;
    grp17_port_id           <= grp17_port_id          ;
    grp17_cq_id             <= grp17_cq_id            ;
    grp17_current_stride    <= grp17_current_stride   ;
    grp17_current_fetch_cnt <= grp17_current_fetch_cnt;
    grp17_sq_size           <= grp17_sq_size          ;
    grp17_prp_sq_base_addr  <= grp17_prp_sq_base_addr ;
    grp17_current_prp_ptr_number <= grp17_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp18_sq_is_contiguous  <= 1'b0;
    grp18_sq_base_addr      <= 64'h0;
    grp18_sq_head_ptr       <= 16'h0;
    grp18_port_id           <= 1'b0;
    grp18_cq_id             <= 16'h0;
    grp18_current_stride    <= 17'h0;
    grp18_current_fetch_cnt <= 17'h0;
    grp18_sq_size           <= 16'h0;
    grp18_prp_sq_base_addr  <= 64'h0;
    grp18_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp18_sq_is_contiguous  <= io_sq_is_contiguous[160];
               grp18_sq_base_addr      <= io_sq_base_addr[160];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[160];
               grp18_port_id           <= io_port_id[160];
               grp18_cq_id             <= io_cq_id[160];
               grp18_current_stride    <= io_current_stride[160];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[160];
               grp18_sq_size           <= io_sq_size[160];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[160];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[160];
             end
      4'h1 : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[161];
               grp18_sq_base_addr      <= io_sq_base_addr[161];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[161];
               grp18_port_id           <= io_port_id[161];
               grp18_cq_id             <= io_cq_id[161];
               grp18_current_stride    <= io_current_stride[161];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[161];
               grp18_sq_size           <= io_sq_size[161];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[161];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[161];
             end
      4'h2 : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[162];
               grp18_sq_base_addr      <= io_sq_base_addr[162];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[162];
               grp18_port_id           <= io_port_id[162];
               grp18_cq_id             <= io_cq_id[162];
               grp18_current_stride    <= io_current_stride[162];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[162];
               grp18_sq_size           <= io_sq_size[162];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[162];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[162];
             end
      4'h3 : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[163];
               grp18_sq_base_addr      <= io_sq_base_addr[163];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[163];
               grp18_port_id           <= io_port_id[163];
               grp18_cq_id             <= io_cq_id[163];
               grp18_current_stride    <= io_current_stride[163];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[163];
               grp18_sq_size           <= io_sq_size[163];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[163];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[163];
             end
      4'h4 : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[164];
               grp18_sq_base_addr      <= io_sq_base_addr[164];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[164];
               grp18_port_id           <= io_port_id[164];
               grp18_cq_id             <= io_cq_id[164];
               grp18_current_stride    <= io_current_stride[164];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[164];
               grp18_sq_size           <= io_sq_size[164];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[164];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[164];
             end
      4'h5 : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[165];
               grp18_sq_base_addr      <= io_sq_base_addr[165];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[165];
               grp18_port_id           <= io_port_id[165];
               grp18_cq_id             <= io_cq_id[165];
               grp18_current_stride    <= io_current_stride[165];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[165];
               grp18_sq_size           <= io_sq_size[165];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[165];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[165];
             end
      4'h6 : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[166];
               grp18_sq_base_addr      <= io_sq_base_addr[166];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[166];
               grp18_port_id           <= io_port_id[166];
               grp18_cq_id             <= io_cq_id[166];
               grp18_current_stride    <= io_current_stride[166];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[166];
               grp18_sq_size           <= io_sq_size[166];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[166];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[166];
             end
      4'h7 : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[167];
               grp18_sq_base_addr      <= io_sq_base_addr[167];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[167];
               grp18_port_id           <= io_port_id[167];
               grp18_cq_id             <= io_cq_id[167];
               grp18_current_stride    <= io_current_stride[167];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[167];
               grp18_sq_size           <= io_sq_size[167];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[167];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[167];
             end
      4'h8 : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[168];
               grp18_sq_base_addr      <= io_sq_base_addr[168];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[168];
               grp18_port_id           <= io_port_id[168];
               grp18_cq_id             <= io_cq_id[168];
               grp18_current_stride    <= io_current_stride[168];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[168];
               grp18_sq_size           <= io_sq_size[168];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[168];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[168];
             end
      4'h9 : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[169];
               grp18_sq_base_addr      <= io_sq_base_addr[169];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[169];
               grp18_port_id           <= io_port_id[169];
               grp18_cq_id             <= io_cq_id[169];
               grp18_current_stride    <= io_current_stride[169];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[169];
               grp18_sq_size           <= io_sq_size[169];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[169];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[169];
             end
      4'hA : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[170];
               grp18_sq_base_addr      <= io_sq_base_addr[170];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[170];
               grp18_port_id           <= io_port_id[170];
               grp18_cq_id             <= io_cq_id[170];
               grp18_current_stride    <= io_current_stride[170];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[170];
               grp18_sq_size           <= io_sq_size[170];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[170];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[170];
             end
      4'hB : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[171];
               grp18_sq_base_addr      <= io_sq_base_addr[171];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[171];
               grp18_port_id           <= io_port_id[171];
               grp18_cq_id             <= io_cq_id[171];
               grp18_current_stride    <= io_current_stride[171];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[171];
               grp18_sq_size           <= io_sq_size[171];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[171];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[171];
             end
      4'hC : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[172];
               grp18_sq_base_addr      <= io_sq_base_addr[172];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[172];
               grp18_port_id           <= io_port_id[172];
               grp18_cq_id             <= io_cq_id[172];
               grp18_current_stride    <= io_current_stride[172];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[172];
               grp18_sq_size           <= io_sq_size[172];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[172];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[172];
             end
      4'hD : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[173];
               grp18_sq_base_addr      <= io_sq_base_addr[173];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[173];
               grp18_port_id           <= io_port_id[173];
               grp18_cq_id             <= io_cq_id[173];
               grp18_current_stride    <= io_current_stride[173];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[173];
               grp18_sq_size           <= io_sq_size[173];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[173];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[173];
             end
      4'hE : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[174];
               grp18_sq_base_addr      <= io_sq_base_addr[174];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[174];
               grp18_port_id           <= io_port_id[174];
               grp18_cq_id             <= io_cq_id[174];
               grp18_current_stride    <= io_current_stride[174];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[174];
               grp18_sq_size           <= io_sq_size[174];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[174];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[174];
             end
      4'hF : begin
               grp18_sq_is_contiguous <= io_sq_is_contiguous[175];
               grp18_sq_base_addr      <= io_sq_base_addr[175];
               grp18_sq_head_ptr       <= req_sq_head_ptr_io[175];
               grp18_port_id           <= io_port_id[175];
               grp18_cq_id             <= io_cq_id[175];
               grp18_current_stride    <= io_current_stride[175];
               grp18_current_fetch_cnt <= io_current_fetch_cnt[175];
               grp18_sq_size           <= io_sq_size[175];
               grp18_prp_sq_base_addr  <= io_prp_sq_base_addr[175];
               grp18_current_prp_ptr_number <= io_current_prp_ptr_number[175];
             end
    endcase
  end
  else begin
    grp18_sq_is_contiguous  <= grp18_sq_is_contiguous ;
    grp18_sq_base_addr      <= grp18_sq_base_addr     ;
    grp18_sq_head_ptr       <= grp18_sq_head_ptr      ;
    grp18_port_id           <= grp18_port_id          ;
    grp18_cq_id             <= grp18_cq_id            ;
    grp18_current_stride    <= grp18_current_stride   ;
    grp18_current_fetch_cnt <= grp18_current_fetch_cnt;
    grp18_sq_size           <= grp18_sq_size          ;
    grp18_prp_sq_base_addr  <= grp18_prp_sq_base_addr ;
    grp18_current_prp_ptr_number <= grp18_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp19_sq_is_contiguous  <= 1'b0;
    grp19_sq_base_addr      <= 64'h0;
    grp19_sq_head_ptr       <= 16'h0;
    grp19_port_id           <= 1'b0;
    grp19_cq_id             <= 16'h0;
    grp19_current_stride    <= 17'h0;
    grp19_current_fetch_cnt <= 17'h0;
    grp19_sq_size           <= 16'h0;
    grp19_prp_sq_base_addr  <= 64'h0;
    grp19_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp19_sq_is_contiguous  <= io_sq_is_contiguous[176];
               grp19_sq_base_addr      <= io_sq_base_addr[176];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[176];
               grp19_port_id           <= io_port_id[176];
               grp19_cq_id             <= io_cq_id[176];
               grp19_current_stride    <= io_current_stride[176];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[176];
               grp19_sq_size           <= io_sq_size[176];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[176];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[176];
             end
      4'h1 : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[177];
               grp19_sq_base_addr      <= io_sq_base_addr[177];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[177];
               grp19_port_id           <= io_port_id[177];
               grp19_cq_id             <= io_cq_id[177];
               grp19_current_stride    <= io_current_stride[177];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[177];
               grp19_sq_size           <= io_sq_size[177];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[177];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[177];
             end
      4'h2 : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[178];
               grp19_sq_base_addr      <= io_sq_base_addr[178];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[178];
               grp19_port_id           <= io_port_id[178];
               grp19_cq_id             <= io_cq_id[178];
               grp19_current_stride    <= io_current_stride[178];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[178];
               grp19_sq_size           <= io_sq_size[178];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[178];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[178];
             end
      4'h3 : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[179];
               grp19_sq_base_addr      <= io_sq_base_addr[179];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[179];
               grp19_port_id           <= io_port_id[179];
               grp19_cq_id             <= io_cq_id[179];
               grp19_current_stride    <= io_current_stride[179];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[179];
               grp19_sq_size           <= io_sq_size[179];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[179];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[179];
             end
      4'h4 : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[180];
               grp19_sq_base_addr      <= io_sq_base_addr[180];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[180];
               grp19_port_id           <= io_port_id[180];
               grp19_cq_id             <= io_cq_id[180];
               grp19_current_stride    <= io_current_stride[180];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[180];
               grp19_sq_size           <= io_sq_size[180];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[180];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[180];
             end
      4'h5 : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[181];
               grp19_sq_base_addr      <= io_sq_base_addr[181];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[181];
               grp19_port_id           <= io_port_id[181];
               grp19_cq_id             <= io_cq_id[181];
               grp19_current_stride    <= io_current_stride[181];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[181];
               grp19_sq_size           <= io_sq_size[181];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[181];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[181];
             end
      4'h6 : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[182];
               grp19_sq_base_addr      <= io_sq_base_addr[182];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[182];
               grp19_port_id           <= io_port_id[182];
               grp19_cq_id             <= io_cq_id[182];
               grp19_current_stride    <= io_current_stride[182];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[182];
               grp19_sq_size           <= io_sq_size[182];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[182];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[182];
             end
      4'h7 : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[183];
               grp19_sq_base_addr      <= io_sq_base_addr[183];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[183];
               grp19_port_id           <= io_port_id[183];
               grp19_cq_id             <= io_cq_id[183];
               grp19_current_stride    <= io_current_stride[183];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[183];
               grp19_sq_size           <= io_sq_size[183];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[183];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[183];
             end
      4'h8 : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[184];
               grp19_sq_base_addr      <= io_sq_base_addr[184];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[184];
               grp19_port_id           <= io_port_id[184];
               grp19_cq_id             <= io_cq_id[184];
               grp19_current_stride    <= io_current_stride[184];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[184];
               grp19_sq_size           <= io_sq_size[184];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[184];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[184];
             end
      4'h9 : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[185];
               grp19_sq_base_addr      <= io_sq_base_addr[185];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[185];
               grp19_port_id           <= io_port_id[185];
               grp19_cq_id             <= io_cq_id[185];
               grp19_current_stride    <= io_current_stride[185];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[185];
               grp19_sq_size           <= io_sq_size[185];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[185];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[185];
             end
      4'hA : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[186];
               grp19_sq_base_addr      <= io_sq_base_addr[186];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[186];
               grp19_port_id           <= io_port_id[186];
               grp19_cq_id             <= io_cq_id[186];
               grp19_current_stride    <= io_current_stride[186];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[186];
               grp19_sq_size           <= io_sq_size[186];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[186];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[186];
             end
      4'hB : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[187];
               grp19_sq_base_addr      <= io_sq_base_addr[187];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[187];
               grp19_port_id           <= io_port_id[187];
               grp19_cq_id             <= io_cq_id[187];
               grp19_current_stride    <= io_current_stride[187];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[187];
               grp19_sq_size           <= io_sq_size[187];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[187];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[187];
             end
      4'hC : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[188];
               grp19_sq_base_addr      <= io_sq_base_addr[188];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[188];
               grp19_port_id           <= io_port_id[188];
               grp19_cq_id             <= io_cq_id[188];
               grp19_current_stride    <= io_current_stride[188];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[188];
               grp19_sq_size           <= io_sq_size[188];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[188];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[188];
             end
      4'hD : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[189];
               grp19_sq_base_addr      <= io_sq_base_addr[189];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[189];
               grp19_port_id           <= io_port_id[189];
               grp19_cq_id             <= io_cq_id[189];
               grp19_current_stride    <= io_current_stride[189];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[189];
               grp19_sq_size           <= io_sq_size[189];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[189];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[189];
             end
      4'hE : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[190];
               grp19_sq_base_addr      <= io_sq_base_addr[190];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[190];
               grp19_port_id           <= io_port_id[190];
               grp19_cq_id             <= io_cq_id[190];
               grp19_current_stride    <= io_current_stride[190];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[190];
               grp19_sq_size           <= io_sq_size[190];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[190];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[190];
             end
      4'hF : begin
               grp19_sq_is_contiguous <= io_sq_is_contiguous[191];
               grp19_sq_base_addr      <= io_sq_base_addr[191];
               grp19_sq_head_ptr       <= req_sq_head_ptr_io[191];
               grp19_port_id           <= io_port_id[191];
               grp19_cq_id             <= io_cq_id[191];
               grp19_current_stride    <= io_current_stride[191];
               grp19_current_fetch_cnt <= io_current_fetch_cnt[191];
               grp19_sq_size           <= io_sq_size[191];
               grp19_prp_sq_base_addr  <= io_prp_sq_base_addr[191];
               grp19_current_prp_ptr_number <= io_current_prp_ptr_number[191];
             end
    endcase
  end
  else begin
    grp19_sq_is_contiguous  <= grp19_sq_is_contiguous ;
    grp19_sq_base_addr      <= grp19_sq_base_addr     ;
    grp19_sq_head_ptr       <= grp19_sq_head_ptr      ;
    grp19_port_id           <= grp19_port_id          ;
    grp19_cq_id             <= grp19_cq_id            ;
    grp19_current_stride    <= grp19_current_stride   ;
    grp19_current_fetch_cnt <= grp19_current_fetch_cnt;
    grp19_sq_size           <= grp19_sq_size          ;
    grp19_prp_sq_base_addr  <= grp19_prp_sq_base_addr ;
    grp19_current_prp_ptr_number <= grp19_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp20_sq_is_contiguous  <= 1'b0;
    grp20_sq_base_addr      <= 64'h0;
    grp20_sq_head_ptr       <= 16'h0;
    grp20_port_id           <= 1'b0;
    grp20_cq_id             <= 16'h0;
    grp20_current_stride    <= 17'h0;
    grp20_current_fetch_cnt <= 17'h0;
    grp20_sq_size           <= 16'h0;
    grp20_prp_sq_base_addr  <= 64'h0;
    grp20_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp20_sq_is_contiguous  <= io_sq_is_contiguous[192];
               grp20_sq_base_addr      <= io_sq_base_addr[192];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[192];
               grp20_port_id           <= io_port_id[192];
               grp20_cq_id             <= io_cq_id[192];
               grp20_current_stride    <= io_current_stride[192];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[192];
               grp20_sq_size           <= io_sq_size[192];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[192];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[192];
             end
      4'h1 : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[193];
               grp20_sq_base_addr      <= io_sq_base_addr[193];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[193];
               grp20_port_id           <= io_port_id[193];
               grp20_cq_id             <= io_cq_id[193];
               grp20_current_stride    <= io_current_stride[193];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[193];
               grp20_sq_size           <= io_sq_size[193];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[193];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[193];
             end
      4'h2 : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[194];
               grp20_sq_base_addr      <= io_sq_base_addr[194];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[194];
               grp20_port_id           <= io_port_id[194];
               grp20_cq_id             <= io_cq_id[194];
               grp20_current_stride    <= io_current_stride[194];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[194];
               grp20_sq_size           <= io_sq_size[194];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[194];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[194];
             end
      4'h3 : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[195];
               grp20_sq_base_addr      <= io_sq_base_addr[195];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[195];
               grp20_port_id           <= io_port_id[195];
               grp20_cq_id             <= io_cq_id[195];
               grp20_current_stride    <= io_current_stride[195];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[195];
               grp20_sq_size           <= io_sq_size[195];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[195];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[195];
             end
      4'h4 : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[196];
               grp20_sq_base_addr      <= io_sq_base_addr[196];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[196];
               grp20_port_id           <= io_port_id[196];
               grp20_cq_id             <= io_cq_id[196];
               grp20_current_stride    <= io_current_stride[196];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[196];
               grp20_sq_size           <= io_sq_size[196];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[196];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[196];
             end
      4'h5 : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[197];
               grp20_sq_base_addr      <= io_sq_base_addr[197];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[197];
               grp20_port_id           <= io_port_id[197];
               grp20_cq_id             <= io_cq_id[197];
               grp20_current_stride    <= io_current_stride[197];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[197];
               grp20_sq_size           <= io_sq_size[197];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[197];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[197];
             end
      4'h6 : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[198];
               grp20_sq_base_addr      <= io_sq_base_addr[198];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[198];
               grp20_port_id           <= io_port_id[198];
               grp20_cq_id             <= io_cq_id[198];
               grp20_current_stride    <= io_current_stride[198];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[198];
               grp20_sq_size           <= io_sq_size[198];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[198];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[198];
             end
      4'h7 : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[199];
               grp20_sq_base_addr      <= io_sq_base_addr[199];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[199];
               grp20_port_id           <= io_port_id[199];
               grp20_cq_id             <= io_cq_id[199];
               grp20_current_stride    <= io_current_stride[199];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[199];
               grp20_sq_size           <= io_sq_size[199];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[199];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[199];
             end
      4'h8 : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[200];
               grp20_sq_base_addr      <= io_sq_base_addr[200];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[200];
               grp20_port_id           <= io_port_id[200];
               grp20_cq_id             <= io_cq_id[200];
               grp20_current_stride    <= io_current_stride[200];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[200];
               grp20_sq_size           <= io_sq_size[200];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[200];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[200];
             end
      4'h9 : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[201];
               grp20_sq_base_addr      <= io_sq_base_addr[201];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[201];
               grp20_port_id           <= io_port_id[201];
               grp20_cq_id             <= io_cq_id[201];
               grp20_current_stride    <= io_current_stride[201];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[201];
               grp20_sq_size           <= io_sq_size[201];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[201];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[201];
             end
      4'hA : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[202];
               grp20_sq_base_addr      <= io_sq_base_addr[202];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[202];
               grp20_port_id           <= io_port_id[202];
               grp20_cq_id             <= io_cq_id[202];
               grp20_current_stride    <= io_current_stride[202];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[202];
               grp20_sq_size           <= io_sq_size[202];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[202];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[202];
             end
      4'hB : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[203];
               grp20_sq_base_addr      <= io_sq_base_addr[203];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[203];
               grp20_port_id           <= io_port_id[203];
               grp20_cq_id             <= io_cq_id[203];
               grp20_current_stride    <= io_current_stride[203];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[203];
               grp20_sq_size           <= io_sq_size[203];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[203];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[203];
             end
      4'hC : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[204];
               grp20_sq_base_addr      <= io_sq_base_addr[204];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[204];
               grp20_port_id           <= io_port_id[204];
               grp20_cq_id             <= io_cq_id[204];
               grp20_current_stride    <= io_current_stride[204];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[204];
               grp20_sq_size           <= io_sq_size[204];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[204];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[204];
             end
      4'hD : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[205];
               grp20_sq_base_addr      <= io_sq_base_addr[205];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[205];
               grp20_port_id           <= io_port_id[205];
               grp20_cq_id             <= io_cq_id[205];
               grp20_current_stride    <= io_current_stride[205];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[205];
               grp20_sq_size           <= io_sq_size[205];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[205];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[205];
             end
      4'hE : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[206];
               grp20_sq_base_addr      <= io_sq_base_addr[206];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[206];
               grp20_port_id           <= io_port_id[206];
               grp20_cq_id             <= io_cq_id[206];
               grp20_current_stride    <= io_current_stride[206];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[206];
               grp20_sq_size           <= io_sq_size[206];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[206];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[206];
             end
      4'hF : begin
               grp20_sq_is_contiguous <= io_sq_is_contiguous[207];
               grp20_sq_base_addr      <= io_sq_base_addr[207];
               grp20_sq_head_ptr       <= req_sq_head_ptr_io[207];
               grp20_port_id           <= io_port_id[207];
               grp20_cq_id             <= io_cq_id[207];
               grp20_current_stride    <= io_current_stride[207];
               grp20_current_fetch_cnt <= io_current_fetch_cnt[207];
               grp20_sq_size           <= io_sq_size[207];
               grp20_prp_sq_base_addr  <= io_prp_sq_base_addr[207];
               grp20_current_prp_ptr_number <= io_current_prp_ptr_number[207];
             end
    endcase
  end
  else begin
    grp20_sq_is_contiguous  <= grp20_sq_is_contiguous ;
    grp20_sq_base_addr      <= grp20_sq_base_addr     ;
    grp20_sq_head_ptr       <= grp20_sq_head_ptr      ;
    grp20_port_id           <= grp20_port_id          ;
    grp20_cq_id             <= grp20_cq_id            ;
    grp20_current_stride    <= grp20_current_stride   ;
    grp20_current_fetch_cnt <= grp20_current_fetch_cnt;
    grp20_sq_size           <= grp20_sq_size          ;
    grp20_prp_sq_base_addr  <= grp20_prp_sq_base_addr ;
    grp20_current_prp_ptr_number <= grp20_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp21_sq_is_contiguous  <= 1'b0;
    grp21_sq_base_addr      <= 64'h0;
    grp21_sq_head_ptr       <= 16'h0;
    grp21_port_id           <= 1'b0;
    grp21_cq_id             <= 16'h0;
    grp21_current_stride    <= 17'h0;
    grp21_current_fetch_cnt <= 17'h0;
    grp21_sq_size           <= 16'h0;
    grp21_prp_sq_base_addr  <= 64'h0;
    grp21_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp21_sq_is_contiguous  <= io_sq_is_contiguous[208];
               grp21_sq_base_addr      <= io_sq_base_addr[208];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[208];
               grp21_port_id           <= io_port_id[208];
               grp21_cq_id             <= io_cq_id[208];
               grp21_current_stride    <= io_current_stride[208];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[208];
               grp21_sq_size           <= io_sq_size[208];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[208];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[208];
             end
      4'h1 : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[209];
               grp21_sq_base_addr      <= io_sq_base_addr[209];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[209];
               grp21_port_id           <= io_port_id[209];
               grp21_cq_id             <= io_cq_id[209];
               grp21_current_stride    <= io_current_stride[209];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[209];
               grp21_sq_size           <= io_sq_size[209];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[209];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[209];
             end
      4'h2 : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[210];
               grp21_sq_base_addr      <= io_sq_base_addr[210];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[210];
               grp21_port_id           <= io_port_id[210];
               grp21_cq_id             <= io_cq_id[210];
               grp21_current_stride    <= io_current_stride[210];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[210];
               grp21_sq_size           <= io_sq_size[210];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[210];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[210];
             end
      4'h3 : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[211];
               grp21_sq_base_addr      <= io_sq_base_addr[211];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[211];
               grp21_port_id           <= io_port_id[211];
               grp21_cq_id             <= io_cq_id[211];
               grp21_current_stride    <= io_current_stride[211];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[211];
               grp21_sq_size           <= io_sq_size[211];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[211];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[211];
             end
      4'h4 : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[212];
               grp21_sq_base_addr      <= io_sq_base_addr[212];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[212];
               grp21_port_id           <= io_port_id[212];
               grp21_cq_id             <= io_cq_id[212];
               grp21_current_stride    <= io_current_stride[212];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[212];
               grp21_sq_size           <= io_sq_size[212];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[212];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[212];
             end
      4'h5 : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[213];
               grp21_sq_base_addr      <= io_sq_base_addr[213];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[213];
               grp21_port_id           <= io_port_id[213];
               grp21_cq_id             <= io_cq_id[213];
               grp21_current_stride    <= io_current_stride[213];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[213];
               grp21_sq_size           <= io_sq_size[213];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[213];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[213];
             end
      4'h6 : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[214];
               grp21_sq_base_addr      <= io_sq_base_addr[214];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[214];
               grp21_port_id           <= io_port_id[214];
               grp21_cq_id             <= io_cq_id[214];
               grp21_current_stride    <= io_current_stride[214];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[214];
               grp21_sq_size           <= io_sq_size[214];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[214];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[214];
             end
      4'h7 : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[215];
               grp21_sq_base_addr      <= io_sq_base_addr[215];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[215];
               grp21_port_id           <= io_port_id[215];
               grp21_cq_id             <= io_cq_id[215];
               grp21_current_stride    <= io_current_stride[215];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[215];
               grp21_sq_size           <= io_sq_size[215];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[215];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[215];
             end
      4'h8 : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[216];
               grp21_sq_base_addr      <= io_sq_base_addr[216];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[216];
               grp21_port_id           <= io_port_id[216];
               grp21_cq_id             <= io_cq_id[216];
               grp21_current_stride    <= io_current_stride[216];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[216];
               grp21_sq_size           <= io_sq_size[216];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[216];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[216];
             end
      4'h9 : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[217];
               grp21_sq_base_addr      <= io_sq_base_addr[217];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[217];
               grp21_port_id           <= io_port_id[217];
               grp21_cq_id             <= io_cq_id[217];
               grp21_current_stride    <= io_current_stride[217];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[217];
               grp21_sq_size           <= io_sq_size[217];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[217];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[217];
             end
      4'hA : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[218];
               grp21_sq_base_addr      <= io_sq_base_addr[218];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[218];
               grp21_port_id           <= io_port_id[218];
               grp21_cq_id             <= io_cq_id[218];
               grp21_current_stride    <= io_current_stride[218];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[218];
               grp21_sq_size           <= io_sq_size[218];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[218];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[218];
             end
      4'hB : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[219];
               grp21_sq_base_addr      <= io_sq_base_addr[219];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[219];
               grp21_port_id           <= io_port_id[219];
               grp21_cq_id             <= io_cq_id[219];
               grp21_current_stride    <= io_current_stride[219];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[219];
               grp21_sq_size           <= io_sq_size[219];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[219];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[219];
             end
      4'hC : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[220];
               grp21_sq_base_addr      <= io_sq_base_addr[220];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[220];
               grp21_port_id           <= io_port_id[220];
               grp21_cq_id             <= io_cq_id[220];
               grp21_current_stride    <= io_current_stride[220];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[220];
               grp21_sq_size           <= io_sq_size[220];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[220];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[220];
             end
      4'hD : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[221];
               grp21_sq_base_addr      <= io_sq_base_addr[221];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[221];
               grp21_port_id           <= io_port_id[221];
               grp21_cq_id             <= io_cq_id[221];
               grp21_current_stride    <= io_current_stride[221];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[221];
               grp21_sq_size           <= io_sq_size[221];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[221];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[221];
             end
      4'hE : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[222];
               grp21_sq_base_addr      <= io_sq_base_addr[222];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[222];
               grp21_port_id           <= io_port_id[222];
               grp21_cq_id             <= io_cq_id[222];
               grp21_current_stride    <= io_current_stride[222];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[222];
               grp21_sq_size           <= io_sq_size[222];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[222];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[222];
             end
      4'hF : begin
               grp21_sq_is_contiguous <= io_sq_is_contiguous[223];
               grp21_sq_base_addr      <= io_sq_base_addr[223];
               grp21_sq_head_ptr       <= req_sq_head_ptr_io[223];
               grp21_port_id           <= io_port_id[223];
               grp21_cq_id             <= io_cq_id[223];
               grp21_current_stride    <= io_current_stride[223];
               grp21_current_fetch_cnt <= io_current_fetch_cnt[223];
               grp21_sq_size           <= io_sq_size[223];
               grp21_prp_sq_base_addr  <= io_prp_sq_base_addr[223];
               grp21_current_prp_ptr_number <= io_current_prp_ptr_number[223];
             end
    endcase
  end
  else begin
    grp21_sq_is_contiguous  <= grp21_sq_is_contiguous ;
    grp21_sq_base_addr      <= grp21_sq_base_addr     ;
    grp21_sq_head_ptr       <= grp21_sq_head_ptr      ;
    grp21_port_id           <= grp21_port_id          ;
    grp21_cq_id             <= grp21_cq_id            ;
    grp21_current_stride    <= grp21_current_stride   ;
    grp21_current_fetch_cnt <= grp21_current_fetch_cnt;
    grp21_sq_size           <= grp21_sq_size          ;
    grp21_prp_sq_base_addr  <= grp21_prp_sq_base_addr ;
    grp21_current_prp_ptr_number <= grp21_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp22_sq_is_contiguous  <= 1'b0;
    grp22_sq_base_addr      <= 64'h0;
    grp22_sq_head_ptr       <= 16'h0;
    grp22_port_id           <= 1'b0;
    grp22_cq_id             <= 16'h0;
    grp22_current_stride    <= 17'h0;
    grp22_current_fetch_cnt <= 17'h0;
    grp22_sq_size           <= 16'h0;
    grp22_prp_sq_base_addr  <= 64'h0;
    grp22_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp22_sq_is_contiguous  <= io_sq_is_contiguous[224];
               grp22_sq_base_addr      <= io_sq_base_addr[224];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[224];
               grp22_port_id           <= io_port_id[224];
               grp22_cq_id             <= io_cq_id[224];
               grp22_current_stride    <= io_current_stride[224];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[224];
               grp22_sq_size           <= io_sq_size[224];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[224];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[224];
             end
      4'h1 : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[225];
               grp22_sq_base_addr      <= io_sq_base_addr[225];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[225];
               grp22_port_id           <= io_port_id[225];
               grp22_cq_id             <= io_cq_id[225];
               grp22_current_stride    <= io_current_stride[225];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[225];
               grp22_sq_size           <= io_sq_size[225];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[225];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[225];
             end
      4'h2 : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[226];
               grp22_sq_base_addr      <= io_sq_base_addr[226];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[226];
               grp22_port_id           <= io_port_id[226];
               grp22_cq_id             <= io_cq_id[226];
               grp22_current_stride    <= io_current_stride[226];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[226];
               grp22_sq_size           <= io_sq_size[226];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[226];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[226];
             end
      4'h3 : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[227];
               grp22_sq_base_addr      <= io_sq_base_addr[227];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[227];
               grp22_port_id           <= io_port_id[227];
               grp22_cq_id             <= io_cq_id[227];
               grp22_current_stride    <= io_current_stride[227];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[227];
               grp22_sq_size           <= io_sq_size[227];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[227];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[227];
             end
      4'h4 : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[228];
               grp22_sq_base_addr      <= io_sq_base_addr[228];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[228];
               grp22_port_id           <= io_port_id[228];
               grp22_cq_id             <= io_cq_id[228];
               grp22_current_stride    <= io_current_stride[228];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[228];
               grp22_sq_size           <= io_sq_size[228];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[228];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[228];
             end
      4'h5 : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[229];
               grp22_sq_base_addr      <= io_sq_base_addr[229];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[229];
               grp22_port_id           <= io_port_id[229];
               grp22_cq_id             <= io_cq_id[229];
               grp22_current_stride    <= io_current_stride[229];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[229];
               grp22_sq_size           <= io_sq_size[229];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[229];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[229];
             end
      4'h6 : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[230];
               grp22_sq_base_addr      <= io_sq_base_addr[230];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[230];
               grp22_port_id           <= io_port_id[230];
               grp22_cq_id             <= io_cq_id[230];
               grp22_current_stride    <= io_current_stride[230];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[230];
               grp22_sq_size           <= io_sq_size[230];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[230];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[230];
             end
      4'h7 : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[231];
               grp22_sq_base_addr      <= io_sq_base_addr[231];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[231];
               grp22_port_id           <= io_port_id[231];
               grp22_cq_id             <= io_cq_id[231];
               grp22_current_stride    <= io_current_stride[231];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[231];
               grp22_sq_size           <= io_sq_size[231];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[231];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[231];
             end
      4'h8 : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[232];
               grp22_sq_base_addr      <= io_sq_base_addr[232];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[232];
               grp22_port_id           <= io_port_id[232];
               grp22_cq_id             <= io_cq_id[232];
               grp22_current_stride    <= io_current_stride[232];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[232];
               grp22_sq_size           <= io_sq_size[232];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[232];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[232];
             end
      4'h9 : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[233];
               grp22_sq_base_addr      <= io_sq_base_addr[233];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[233];
               grp22_port_id           <= io_port_id[233];
               grp22_cq_id             <= io_cq_id[233];
               grp22_current_stride    <= io_current_stride[233];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[233];
               grp22_sq_size           <= io_sq_size[233];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[233];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[233];
             end
      4'hA : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[234];
               grp22_sq_base_addr      <= io_sq_base_addr[234];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[234];
               grp22_port_id           <= io_port_id[234];
               grp22_cq_id             <= io_cq_id[234];
               grp22_current_stride    <= io_current_stride[234];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[234];
               grp22_sq_size           <= io_sq_size[234];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[234];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[234];
             end
      4'hB : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[235];
               grp22_sq_base_addr      <= io_sq_base_addr[235];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[235];
               grp22_port_id           <= io_port_id[235];
               grp22_cq_id             <= io_cq_id[235];
               grp22_current_stride    <= io_current_stride[235];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[235];
               grp22_sq_size           <= io_sq_size[235];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[235];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[235];
             end
      4'hC : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[236];
               grp22_sq_base_addr      <= io_sq_base_addr[236];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[236];
               grp22_port_id           <= io_port_id[236];
               grp22_cq_id             <= io_cq_id[236];
               grp22_current_stride    <= io_current_stride[236];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[236];
               grp22_sq_size           <= io_sq_size[236];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[236];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[236];
             end
      4'hD : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[237];
               grp22_sq_base_addr      <= io_sq_base_addr[237];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[237];
               grp22_port_id           <= io_port_id[237];
               grp22_cq_id             <= io_cq_id[237];
               grp22_current_stride    <= io_current_stride[237];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[237];
               grp22_sq_size           <= io_sq_size[237];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[237];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[237];
             end
      4'hE : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[238];
               grp22_sq_base_addr      <= io_sq_base_addr[238];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[238];
               grp22_port_id           <= io_port_id[238];
               grp22_cq_id             <= io_cq_id[238];
               grp22_current_stride    <= io_current_stride[238];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[238];
               grp22_sq_size           <= io_sq_size[238];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[238];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[238];
             end
      4'hF : begin
               grp22_sq_is_contiguous <= io_sq_is_contiguous[239];
               grp22_sq_base_addr      <= io_sq_base_addr[239];
               grp22_sq_head_ptr       <= req_sq_head_ptr_io[239];
               grp22_port_id           <= io_port_id[239];
               grp22_cq_id             <= io_cq_id[239];
               grp22_current_stride    <= io_current_stride[239];
               grp22_current_fetch_cnt <= io_current_fetch_cnt[239];
               grp22_sq_size           <= io_sq_size[239];
               grp22_prp_sq_base_addr  <= io_prp_sq_base_addr[239];
               grp22_current_prp_ptr_number <= io_current_prp_ptr_number[239];
             end
    endcase
  end
  else begin
    grp22_sq_is_contiguous  <= grp22_sq_is_contiguous ;
    grp22_sq_base_addr      <= grp22_sq_base_addr     ;
    grp22_sq_head_ptr       <= grp22_sq_head_ptr      ;
    grp22_port_id           <= grp22_port_id          ;
    grp22_cq_id             <= grp22_cq_id            ;
    grp22_current_stride    <= grp22_current_stride   ;
    grp22_current_fetch_cnt <= grp22_current_fetch_cnt;
    grp22_sq_size           <= grp22_sq_size          ;
    grp22_prp_sq_base_addr  <= grp22_prp_sq_base_addr ;
    grp22_current_prp_ptr_number <= grp22_current_prp_ptr_number;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    grp23_sq_is_contiguous  <= 1'b0;
    grp23_sq_base_addr      <= 64'h0;
    grp23_sq_head_ptr       <= 16'h0;
    grp23_port_id           <= 1'b0;
    grp23_cq_id             <= 16'h0;
    grp23_current_stride    <= 17'h0;
    grp23_current_fetch_cnt <= 17'h0;
    grp23_sq_size           <= 16'h0;
    grp23_prp_sq_base_addr  <= 64'h0;
    grp23_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start) begin
    case (next_sq_id[3:0])
      4'h0 : begin
               grp23_sq_is_contiguous  <= io_sq_is_contiguous[240];
               grp23_sq_base_addr      <= io_sq_base_addr[240];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[240];
               grp23_port_id           <= io_port_id[240];
               grp23_cq_id             <= io_cq_id[240];
               grp23_current_stride    <= io_current_stride[240];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[240];
               grp23_sq_size           <= io_sq_size[240];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[240];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[240];
             end
      4'h1 : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[241];
               grp23_sq_base_addr      <= io_sq_base_addr[241];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[241];
               grp23_port_id           <= io_port_id[241];
               grp23_cq_id             <= io_cq_id[241];
               grp23_current_stride    <= io_current_stride[241];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[241];
               grp23_sq_size           <= io_sq_size[241];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[241];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[241];
             end
      4'h2 : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[242];
               grp23_sq_base_addr      <= io_sq_base_addr[242];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[242];
               grp23_port_id           <= io_port_id[242];
               grp23_cq_id             <= io_cq_id[242];
               grp23_current_stride    <= io_current_stride[242];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[242];
               grp23_sq_size           <= io_sq_size[242];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[242];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[242];
             end
      4'h3 : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[243];
               grp23_sq_base_addr      <= io_sq_base_addr[243];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[243];
               grp23_port_id           <= io_port_id[243];
               grp23_cq_id             <= io_cq_id[243];
               grp23_current_stride    <= io_current_stride[243];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[243];
               grp23_sq_size           <= io_sq_size[243];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[243];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[243];
             end
      4'h4 : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[244];
               grp23_sq_base_addr      <= io_sq_base_addr[244];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[244];
               grp23_port_id           <= io_port_id[244];
               grp23_cq_id             <= io_cq_id[244];
               grp23_current_stride    <= io_current_stride[244];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[244];
               grp23_sq_size           <= io_sq_size[244];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[244];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[244];
             end
      4'h5 : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[245];
               grp23_sq_base_addr      <= io_sq_base_addr[245];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[245];
               grp23_port_id           <= io_port_id[245];
               grp23_cq_id             <= io_cq_id[245];
               grp23_current_stride    <= io_current_stride[245];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[245];
               grp23_sq_size           <= io_sq_size[245];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[245];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[245];
             end
      4'h6 : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[246];
               grp23_sq_base_addr      <= io_sq_base_addr[246];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[246];
               grp23_port_id           <= io_port_id[246];
               grp23_cq_id             <= io_cq_id[246];
               grp23_current_stride    <= io_current_stride[246];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[246];
               grp23_sq_size           <= io_sq_size[246];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[246];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[246];
             end
      4'h7 : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[247];
               grp23_sq_base_addr      <= io_sq_base_addr[247];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[247];
               grp23_port_id           <= io_port_id[247];
               grp23_cq_id             <= io_cq_id[247];
               grp23_current_stride    <= io_current_stride[247];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[247];
               grp23_sq_size           <= io_sq_size[247];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[247];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[247];
             end
      4'h8 : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[248];
               grp23_sq_base_addr      <= io_sq_base_addr[248];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[248];
               grp23_port_id           <= io_port_id[248];
               grp23_cq_id             <= io_cq_id[248];
               grp23_current_stride    <= io_current_stride[248];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[248];
               grp23_sq_size           <= io_sq_size[248];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[248];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[248];
             end
      4'h9 : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[249];
               grp23_sq_base_addr      <= io_sq_base_addr[249];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[249];
               grp23_port_id           <= io_port_id[249];
               grp23_cq_id             <= io_cq_id[249];
               grp23_current_stride    <= io_current_stride[249];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[249];
               grp23_sq_size           <= io_sq_size[249];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[249];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[249];
             end
      4'hA : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[250];
               grp23_sq_base_addr      <= io_sq_base_addr[250];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[250];
               grp23_port_id           <= io_port_id[250];
               grp23_cq_id             <= io_cq_id[250];
               grp23_current_stride    <= io_current_stride[250];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[250];
               grp23_sq_size           <= io_sq_size[250];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[250];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[250];
             end
      4'hB : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[251];
               grp23_sq_base_addr      <= io_sq_base_addr[251];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[251];
               grp23_port_id           <= io_port_id[251];
               grp23_cq_id             <= io_cq_id[251];
               grp23_current_stride    <= io_current_stride[251];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[251];
               grp23_sq_size           <= io_sq_size[251];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[251];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[251];
             end
      4'hC : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[252];
               grp23_sq_base_addr      <= io_sq_base_addr[252];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[252];
               grp23_port_id           <= io_port_id[252];
               grp23_cq_id             <= io_cq_id[252];
               grp23_current_stride    <= io_current_stride[252];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[252];
               grp23_sq_size           <= io_sq_size[252];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[252];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[252];
             end
      4'hD : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[253];
               grp23_sq_base_addr      <= io_sq_base_addr[253];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[253];
               grp23_port_id           <= io_port_id[253];
               grp23_cq_id             <= io_cq_id[253];
               grp23_current_stride    <= io_current_stride[253];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[253];
               grp23_sq_size           <= io_sq_size[253];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[253];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[253];
             end
      4'hE : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[254];
               grp23_sq_base_addr      <= io_sq_base_addr[254];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[254];
               grp23_port_id           <= io_port_id[254];
               grp23_cq_id             <= io_cq_id[254];
               grp23_current_stride    <= io_current_stride[254];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[254];
               grp23_sq_size           <= io_sq_size[254];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[254];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[254];
             end
      4'hF : begin
               grp23_sq_is_contiguous <= io_sq_is_contiguous[255];
               grp23_sq_base_addr      <= io_sq_base_addr[255];
               grp23_sq_head_ptr       <= req_sq_head_ptr_io[255];
               grp23_port_id           <= io_port_id[255];
               grp23_cq_id             <= io_cq_id[255];
               grp23_current_stride    <= io_current_stride[255];
               grp23_current_fetch_cnt <= io_current_fetch_cnt[255];
               grp23_sq_size           <= io_sq_size[255];
               grp23_prp_sq_base_addr  <= io_prp_sq_base_addr[255];
               grp23_current_prp_ptr_number <= io_current_prp_ptr_number[255];
             end
    endcase
  end
  else begin
    grp23_sq_is_contiguous  <= grp23_sq_is_contiguous ;
    grp23_sq_base_addr      <= grp23_sq_base_addr     ;
    grp23_sq_head_ptr       <= grp23_sq_head_ptr      ;
    grp23_port_id           <= grp23_port_id          ;
    grp23_cq_id             <= grp23_cq_id            ;
    grp23_current_stride    <= grp23_current_stride   ;
    grp23_current_fetch_cnt <= grp23_current_fetch_cnt;
    grp23_sq_size           <= grp23_sq_size          ;
    grp23_prp_sq_base_addr  <= grp23_prp_sq_base_addr ;
    grp23_current_prp_ptr_number <= grp23_current_prp_ptr_number;
  end
end


always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sel_sq_is_contiguous  <= 1'b1;
    sel_sq_base_addr      <= 64'h0;
    sel_sq_head_ptr       <= 16'h0;
    sel_port_id           <= 1'b0;
    sel_cq_id             <= 16'h0;
    sel_current_stride    <= 17'h0;
    sel_current_fetch_cnt <= 17'h0;
    sel_sq_size           <= 16'h0;
    sel_prp_sq_base_addr  <= 64'h0;
    sel_current_prp_ptr_number <= 23'h0;
  end
  else if(sq_sel_start_d1) begin
    case (current_sq_id[8:4])
      5'h0 : begin
               sel_sq_is_contiguous  <= grp0_sq_is_contiguous;
               sel_sq_base_addr      <= grp0_sq_base_addr;
               sel_sq_head_ptr       <= grp0_sq_head_ptr;
               sel_port_id           <= grp0_port_id;
               sel_cq_id             <= grp0_cq_id;
               sel_current_stride    <= grp0_current_stride;
               sel_current_fetch_cnt <= grp0_current_fetch_cnt;
               sel_sq_size           <= grp0_sq_size;
               sel_prp_sq_base_addr  <= grp0_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp0_current_prp_ptr_number;
             end
      5'h1 : begin
               sel_sq_is_contiguous  <= grp1_sq_is_contiguous;
               sel_sq_base_addr      <= grp1_sq_base_addr;
               sel_sq_head_ptr       <= grp1_sq_head_ptr;
               sel_port_id           <= grp1_port_id;
               sel_cq_id             <= grp1_cq_id;
               sel_current_stride    <= grp1_current_stride;
               sel_current_fetch_cnt <= grp1_current_fetch_cnt;
               sel_sq_size           <= grp1_sq_size;
               sel_prp_sq_base_addr  <= grp1_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp1_current_prp_ptr_number;
             end
      5'h2 : begin
               sel_sq_is_contiguous  <= grp2_sq_is_contiguous;
               sel_sq_base_addr      <= grp2_sq_base_addr;
               sel_sq_head_ptr       <= grp2_sq_head_ptr;
               sel_port_id           <= grp2_port_id;
               sel_cq_id             <= grp2_cq_id;
               sel_current_stride    <= grp2_current_stride;
               sel_current_fetch_cnt <= grp2_current_fetch_cnt;
               sel_sq_size           <= grp2_sq_size;
               sel_prp_sq_base_addr  <= grp2_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp2_current_prp_ptr_number;
             end
      5'h3 : begin
               sel_sq_is_contiguous  <= grp3_sq_is_contiguous;
               sel_sq_base_addr      <= grp3_sq_base_addr;
               sel_sq_head_ptr       <= grp3_sq_head_ptr;
               sel_port_id           <= grp3_port_id;
               sel_cq_id             <= grp3_cq_id;
               sel_current_stride    <= grp3_current_stride;
               sel_current_fetch_cnt <= grp3_current_fetch_cnt;
               sel_sq_size           <= grp3_sq_size;
               sel_prp_sq_base_addr  <= grp3_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp3_current_prp_ptr_number;
             end
      5'h4 : begin
               sel_sq_is_contiguous  <= grp4_sq_is_contiguous;
               sel_sq_base_addr      <= grp4_sq_base_addr;
               sel_sq_head_ptr       <= grp4_sq_head_ptr;
               sel_port_id           <= grp4_port_id;
               sel_cq_id             <= grp4_cq_id;
               sel_current_stride    <= grp4_current_stride;
               sel_current_fetch_cnt <= grp4_current_fetch_cnt;
               sel_sq_size           <= grp4_sq_size;
               sel_prp_sq_base_addr  <= grp4_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp4_current_prp_ptr_number;
             end
      5'h5 : begin
               sel_sq_is_contiguous  <= grp5_sq_is_contiguous;
               sel_sq_base_addr      <= grp5_sq_base_addr;
               sel_sq_head_ptr       <= grp5_sq_head_ptr;
               sel_port_id           <= grp5_port_id;
               sel_cq_id             <= grp5_cq_id;
               sel_current_stride    <= grp5_current_stride;
               sel_current_fetch_cnt <= grp5_current_fetch_cnt;
               sel_sq_size           <= grp5_sq_size;
               sel_prp_sq_base_addr  <= grp5_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp5_current_prp_ptr_number;
             end
      5'h6 : begin
               sel_sq_is_contiguous  <= grp6_sq_is_contiguous;
               sel_sq_base_addr      <= grp6_sq_base_addr;
               sel_sq_head_ptr       <= grp6_sq_head_ptr;
               sel_port_id           <= grp6_port_id;
               sel_cq_id             <= grp6_cq_id;
               sel_current_stride    <= grp6_current_stride;
               sel_current_fetch_cnt <= grp6_current_fetch_cnt;
               sel_sq_size           <= grp6_sq_size;
               sel_prp_sq_base_addr  <= grp6_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp6_current_prp_ptr_number;
             end
      5'h7 : begin
               sel_sq_is_contiguous  <= grp7_sq_is_contiguous;
               sel_sq_base_addr      <= grp7_sq_base_addr;
               sel_sq_head_ptr       <= grp7_sq_head_ptr;
               sel_port_id           <= grp7_port_id;
               sel_cq_id             <= grp7_cq_id;
               sel_current_stride    <= grp7_current_stride;
               sel_current_fetch_cnt <= grp7_current_fetch_cnt;
               sel_sq_size           <= grp7_sq_size;
               sel_prp_sq_base_addr  <= grp7_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp7_current_prp_ptr_number;
             end
      5'h8 : begin
               sel_sq_is_contiguous  <= grp8_sq_is_contiguous;
               sel_sq_base_addr      <= grp8_sq_base_addr;
               sel_sq_head_ptr       <= grp8_sq_head_ptr;
               sel_port_id           <= grp8_port_id;
               sel_cq_id             <= grp8_cq_id;
               sel_current_stride    <= grp8_current_stride;
               sel_current_fetch_cnt <= grp8_current_fetch_cnt;
               sel_sq_size           <= grp8_sq_size;
               sel_prp_sq_base_addr  <= grp8_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp8_current_prp_ptr_number;
             end
      5'h9 : begin
               sel_sq_is_contiguous  <= grp9_sq_is_contiguous;
               sel_sq_base_addr      <= grp9_sq_base_addr;
               sel_sq_head_ptr       <= grp9_sq_head_ptr;
               sel_port_id           <= grp9_port_id;
               sel_cq_id             <= grp9_cq_id;
               sel_current_stride    <= grp9_current_stride;
               sel_current_fetch_cnt <= grp9_current_fetch_cnt;
               sel_sq_size           <= grp9_sq_size;
               sel_prp_sq_base_addr  <= grp9_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp9_current_prp_ptr_number;
             end
      5'hA : begin
               sel_sq_is_contiguous  <= grp10_sq_is_contiguous;
               sel_sq_base_addr      <= grp10_sq_base_addr;
               sel_sq_head_ptr       <= grp10_sq_head_ptr;
               sel_port_id           <= grp10_port_id;
               sel_cq_id             <= grp10_cq_id;
               sel_current_stride    <= grp10_current_stride;
               sel_current_fetch_cnt <= grp10_current_fetch_cnt;
               sel_sq_size           <= grp10_sq_size;
               sel_prp_sq_base_addr  <= grp10_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp10_current_prp_ptr_number;
             end
      5'hB : begin
               sel_sq_is_contiguous  <= grp11_sq_is_contiguous;
               sel_sq_base_addr      <= grp11_sq_base_addr;
               sel_sq_head_ptr       <= grp11_sq_head_ptr;
               sel_port_id           <= grp11_port_id;
               sel_cq_id             <= grp11_cq_id;
               sel_current_stride    <= grp11_current_stride;
               sel_current_fetch_cnt <= grp11_current_fetch_cnt;
               sel_sq_size           <= grp11_sq_size;
               sel_prp_sq_base_addr  <= grp11_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp11_current_prp_ptr_number;
             end
      5'hC : begin
               sel_sq_is_contiguous  <= grp12_sq_is_contiguous;
               sel_sq_base_addr      <= grp12_sq_base_addr;
               sel_sq_head_ptr       <= grp12_sq_head_ptr;
               sel_port_id           <= grp12_port_id;
               sel_cq_id             <= grp12_cq_id;
               sel_current_stride    <= grp12_current_stride;
               sel_current_fetch_cnt <= grp12_current_fetch_cnt;
               sel_sq_size           <= grp12_sq_size;
               sel_prp_sq_base_addr  <= grp12_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp12_current_prp_ptr_number;
             end
      5'hD : begin
               sel_sq_is_contiguous  <= grp13_sq_is_contiguous;
               sel_sq_base_addr      <= grp13_sq_base_addr;
               sel_sq_head_ptr       <= grp13_sq_head_ptr;
               sel_port_id           <= grp13_port_id;
               sel_cq_id             <= grp13_cq_id;
               sel_current_stride    <= grp13_current_stride;
               sel_current_fetch_cnt <= grp13_current_fetch_cnt;
               sel_sq_size           <= grp13_sq_size;
               sel_prp_sq_base_addr  <= grp13_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp13_current_prp_ptr_number;
             end
      5'hE : begin
               sel_sq_is_contiguous  <= grp14_sq_is_contiguous;
               sel_sq_base_addr      <= grp14_sq_base_addr;
               sel_sq_head_ptr       <= grp14_sq_head_ptr;
               sel_port_id           <= grp14_port_id;
               sel_cq_id             <= grp14_cq_id;
               sel_current_stride    <= grp14_current_stride;
               sel_current_fetch_cnt <= grp14_current_fetch_cnt;
               sel_sq_size           <= grp14_sq_size;
               sel_prp_sq_base_addr  <= grp14_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp14_current_prp_ptr_number;
             end
      5'hF : begin
               sel_sq_is_contiguous  <= grp15_sq_is_contiguous;
               sel_sq_base_addr      <= grp15_sq_base_addr;
               sel_sq_head_ptr       <= grp15_sq_head_ptr;
               sel_port_id           <= grp15_port_id;
               sel_cq_id             <= grp15_cq_id;
               sel_current_stride    <= grp15_current_stride;
               sel_current_fetch_cnt <= grp15_current_fetch_cnt;
               sel_sq_size           <= grp15_sq_size;
               sel_prp_sq_base_addr  <= grp15_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp15_current_prp_ptr_number;
             end
      5'h10 : begin
               sel_sq_is_contiguous  <= grp16_sq_is_contiguous;
               sel_sq_base_addr      <= grp16_sq_base_addr;
               sel_sq_head_ptr       <= grp16_sq_head_ptr;
               sel_port_id           <= grp16_port_id;
               sel_cq_id             <= grp16_cq_id;
               sel_current_stride    <= grp16_current_stride;
               sel_current_fetch_cnt <= grp16_current_fetch_cnt;
               sel_sq_size           <= grp16_sq_size;
               sel_prp_sq_base_addr  <= grp16_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp16_current_prp_ptr_number;
             end
      5'h11 : begin
               sel_sq_is_contiguous  <= grp17_sq_is_contiguous;
               sel_sq_base_addr      <= grp17_sq_base_addr;
               sel_sq_head_ptr       <= grp17_sq_head_ptr;
               sel_port_id           <= grp17_port_id;
               sel_cq_id             <= grp17_cq_id;
               sel_current_stride    <= grp17_current_stride;
               sel_current_fetch_cnt <= grp17_current_fetch_cnt;
               sel_sq_size           <= grp17_sq_size;
               sel_prp_sq_base_addr  <= grp17_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp17_current_prp_ptr_number;
             end
      5'h12 : begin
               sel_sq_is_contiguous  <= grp18_sq_is_contiguous;
               sel_sq_base_addr      <= grp18_sq_base_addr;
               sel_sq_head_ptr       <= grp18_sq_head_ptr;
               sel_port_id           <= grp18_port_id;
               sel_cq_id             <= grp18_cq_id;
               sel_current_stride    <= grp18_current_stride;
               sel_current_fetch_cnt <= grp18_current_fetch_cnt;
               sel_sq_size           <= grp18_sq_size;
               sel_prp_sq_base_addr  <= grp18_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp18_current_prp_ptr_number;
             end
      5'h13 : begin
               sel_sq_is_contiguous  <= grp19_sq_is_contiguous;
               sel_sq_base_addr      <= grp19_sq_base_addr;
               sel_sq_head_ptr       <= grp19_sq_head_ptr;
               sel_port_id           <= grp19_port_id;
               sel_cq_id             <= grp19_cq_id;
               sel_current_stride    <= grp19_current_stride;
               sel_current_fetch_cnt <= grp19_current_fetch_cnt;
               sel_sq_size           <= grp19_sq_size;
               sel_prp_sq_base_addr  <= grp19_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp19_current_prp_ptr_number;
             end
      5'h14 : begin
               sel_sq_is_contiguous  <= grp20_sq_is_contiguous;
               sel_sq_base_addr      <= grp20_sq_base_addr;
               sel_sq_head_ptr       <= grp20_sq_head_ptr;
               sel_port_id           <= grp20_port_id;
               sel_cq_id             <= grp20_cq_id;
               sel_current_stride    <= grp20_current_stride;
               sel_current_fetch_cnt <= grp20_current_fetch_cnt;
               sel_sq_size           <= grp20_sq_size;
               sel_prp_sq_base_addr  <= grp20_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp20_current_prp_ptr_number;
             end
      5'h15 : begin
               sel_sq_is_contiguous  <= grp21_sq_is_contiguous;
               sel_sq_base_addr      <= grp21_sq_base_addr;
               sel_sq_head_ptr       <= grp21_sq_head_ptr;
               sel_port_id           <= grp21_port_id;
               sel_cq_id             <= grp21_cq_id;
               sel_current_stride    <= grp21_current_stride;
               sel_current_fetch_cnt <= grp21_current_fetch_cnt;
               sel_sq_size           <= grp21_sq_size;
               sel_prp_sq_base_addr  <= grp21_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp21_current_prp_ptr_number;
             end
      5'h16 : begin
               sel_sq_is_contiguous  <= grp22_sq_is_contiguous;
               sel_sq_base_addr      <= grp22_sq_base_addr;
               sel_sq_head_ptr       <= grp22_sq_head_ptr;
               sel_port_id           <= grp22_port_id;
               sel_cq_id             <= grp22_cq_id;
               sel_current_stride    <= grp22_current_stride;
               sel_current_fetch_cnt <= grp22_current_fetch_cnt;
               sel_sq_size           <= grp22_sq_size;
               sel_prp_sq_base_addr  <= grp22_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp22_current_prp_ptr_number;
             end
      5'h17 : begin
               sel_sq_is_contiguous  <= grp23_sq_is_contiguous;
               sel_sq_base_addr      <= grp23_sq_base_addr;
               sel_sq_head_ptr       <= grp23_sq_head_ptr;
               sel_port_id           <= grp23_port_id;
               sel_cq_id             <= grp23_cq_id;
               sel_current_stride    <= grp23_current_stride;
               sel_current_fetch_cnt <= grp23_current_fetch_cnt;
               sel_sq_size           <= grp23_sq_size;
               sel_prp_sq_base_addr  <= grp23_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp23_current_prp_ptr_number;
             end

      default : begin
               sel_sq_is_contiguous  <= grp0_sq_is_contiguous;
               sel_sq_base_addr      <= grp0_sq_base_addr;
               sel_sq_head_ptr       <= grp0_sq_head_ptr;
               sel_port_id           <= grp0_port_id;
               sel_cq_id             <= grp0_cq_id;
               sel_current_stride    <= grp0_current_stride;
               sel_current_fetch_cnt <= grp0_current_fetch_cnt;
               sel_sq_size           <= grp0_sq_size;
               sel_prp_sq_base_addr  <= grp0_prp_sq_base_addr;
               sel_current_prp_ptr_number <= grp0_current_prp_ptr_number;
                end
    endcase
  end
  else begin
    sel_sq_is_contiguous  <= sel_sq_is_contiguous ;
    sel_sq_base_addr      <= sel_sq_base_addr     ;
    sel_sq_head_ptr       <= sel_sq_head_ptr      ;
    sel_port_id           <= sel_port_id          ;
    sel_cq_id             <= sel_cq_id            ;
    sel_current_stride    <= sel_current_stride   ;
    sel_current_fetch_cnt <= sel_current_fetch_cnt;
    sel_sq_size           <= sel_sq_size          ;
    sel_prp_sq_base_addr  <= sel_prp_sq_base_addr;
    sel_current_prp_ptr_number <= sel_current_prp_ptr_number;
  end
end







genvar k0;
generate
  for(k0 = 0; k0 < 128; k0 = k0 + 1) begin : for_req_sq_head_ptr_admin
    assign next_req_sq_head_ptr_admin[k0] = !admin_sq_enable[k0] ? 16'h0 : {1'b0, req_sq_head_ptr_admin[k0]} + 1'b1 == sel_abs_sq_size ? 16'h0 : req_sq_head_ptr_admin[k0] + 1'b1;

    always@(posedge clk or negedge rst_n) begin
      if(~rst_n)
        req_sq_head_ptr_admin[k0] <= 16'h0;
      else if(!admin_sq_enable[k0] | (incr_req_sq_head_ptr & current_sq_id == k0[23:0]))
        req_sq_head_ptr_admin[k0] <= next_req_sq_head_ptr_admin[k0];
      else
        req_sq_head_ptr_admin[k0] <= req_sq_head_ptr_admin[k0];
    end

  end
endgenerate

genvar k1;
generate
  for(k1 = 0; k1 < 256; k1 = k1 + 1) begin: for_req_sq_bead_ptr_io
    assign next_req_sq_head_ptr_io[k1] = !io_sq_enable[k1] ? 16'h0 : {1'b0, req_sq_head_ptr_io[k1]} + 1'b1 == sel_abs_sq_size ? 16'h0 : req_sq_head_ptr_io[k1] + 1'b1;

    always@(posedge clk or negedge rst_n) begin
      if(~rst_n)
        req_sq_head_ptr_io[k1] <= 16'h0;
      else if(!io_sq_enable[k1] | (incr_req_sq_head_ptr & current_sq_id == (k1[23:0] + 8'd128)))
        req_sq_head_ptr_io[k1] <= next_req_sq_head_ptr_io[k1];
      else
        req_sq_head_ptr_io[k1] <= req_sq_head_ptr_io[k1];
    end

  end
endgenerate

genvar l0;
generate
  for(l0 = 0; l0 < 128; l0 = l0 + 1) begin : for_admin_sq_no_empty
    assign admin_sq_no_empty[l0] = req_sq_head_ptr_admin[l0] != admin_sq_tail_ptr[l0];
  end
endgenerate

genvar l1;
generate
  for(l1 = 0; l1 < 256; l1 = l1 + 1) begin : for_io_sq_no_empty
    assign io_sq_no_empty[l1] = req_sq_head_ptr_io[l1] != io_sq_tail_ptr[l1];
  end
endgenerate



genvar m0;
generate
  for(m0 = 0; m0 < 128; m0 = m0 + 1) begin : for_admin_sq_head_ptr
    assign next_admin_sq_head_ptr[m0] = !admin_sq_enable[m0] ? 16'h0 : {1'b0, admin_sq_head_ptr[m0]} + 1'b1 == resp_abs_sq_size ? 16'h0 : admin_sq_head_ptr[m0] + 1'b1;

    always@(posedge clk or negedge rst_n) begin
      if(~rst_n)
        admin_sq_head_ptr[m0] <= 16'h0;
      else if (!admin_sq_enable[m0] | (incr_resp_sq_head_ptr & resp_sq_id == m0[23:0]))
        admin_sq_head_ptr[m0] <= next_admin_sq_head_ptr[m0];
      else
        admin_sq_head_ptr[m0] <= admin_sq_head_ptr[m0];
    end

  end
endgenerate

genvar m1;
generate
  for(m1 = 0; m1 < 256; m1 = m1 + 1) begin : for_io_sq_head_ptr
    assign next_io_sq_head_ptr[m1] = !io_sq_enable[m1] ? 16'h0 : {1'b0, io_sq_head_ptr[m1]} + 1'b1 == resp_abs_sq_size ? 16'h0 : io_sq_head_ptr[m1] + 1'b1;

    always@(posedge clk or negedge rst_n) begin
      if(~rst_n)
        io_sq_head_ptr[m1] <= 16'h0;
      else if (!io_sq_enable[m1] | (incr_resp_sq_head_ptr & resp_sq_id == (m1[23:0] + 24'd128)))
        io_sq_head_ptr[m1] <= next_io_sq_head_ptr[m1];
      else
        io_sq_head_ptr[m1] <= io_sq_head_ptr[m1];
    end

  end
endgenerate


always @(*) begin
  if((current_fetch_state == `SQ_FETCH_PARSE_SQ) & (!sel_inv_sq_tail_ptr & !sel_stop_fetch_sq_en & !sel_sq_is_contiguous))
      if(sel_current_stride == 17'h0 && ({1'b0, sel_sq_size} >= sel_max_mps_strides || sel_current_prp_ptr_number == 0)) begin
        next_prp_ptr_number = sel_current_prp_ptr_number;
        next_stride = {1'b0, current_stride};
        next_fetch_cnt = current_fetch_cnt;
      end
      else begin
        if((((sel_current_stride == sel_max_mps_strides) && {1'b0,sel_sq_size} >= sel_max_mps_strides) || ((sel_current_stride == sel_abs_sq_size) && {1'b0,sel_sq_size} < sel_max_mps_strides)) || (sel_current_fetch_cnt == sel_abs_sq_size)) begin
          next_prp_ptr_number = (sel_current_fetch_cnt == sel_abs_sq_size) ? 23'h0 : sel_current_prp_ptr_number;
          next_stride = 18'h0;
          next_fetch_cnt = (sel_current_fetch_cnt == sel_abs_sq_size) ? 17'h0 : sel_current_fetch_cnt;
        end
        else begin
          next_prp_ptr_number = sel_current_prp_ptr_number;
          next_stride = {1'b0, sel_current_stride} + 1'b1;
          next_fetch_cnt = sel_current_fetch_cnt + 1'b1;
        end
      end
  else if((current_fetch_state == `SQ_FETCH_PRP_RESP) & (sq_rd_avail & sq_rd_ready & sq_rd_resp == 2'b00 & sq_rd_respid == 20'h40)) begin
    next_prp_ptr_number = sel_current_prp_ptr_number + 1'b1;
    next_stride      = 18'b1;
    next_fetch_cnt   = sel_current_fetch_cnt + 1'b1;
  end
  else begin
    next_prp_ptr_number = current_prp_ptr_number;
    next_stride = {1'b0, current_stride};
    next_fetch_cnt = current_fetch_cnt;
  end
end



genvar n0;
generate
  for(n0 = 0; n0 < 128; n0 = n0 + 1) begin : for_admin_stride_prp
    assign next_admin_current_stride[n0]         = {17{admin_sq_enable[n0]}} & next_stride[16:0];
    assign next_admin_current_prp_ptr_number[n0] = {23{admin_sq_enable[n0]}} & next_prp_ptr_number[22:0];
    assign next_admin_current_fetch_cnt[n0]      = {17{admin_sq_enable[n0]}} & next_fetch_cnt[16:0];

    always@(posedge clk or negedge rst_n) begin
      if(~rst_n) begin
        admin_current_stride[n0]         <= 17'h0;
        admin_current_prp_ptr_number[n0] <= 23'h0;
        admin_current_fetch_cnt[n0]      <= 17'h0;
      end
      else if((current_sq_id == n0[23:0]) & (((current_fetch_state == `SQ_FETCH_PARSE_SQ) & (!sel_inv_sq_tail_ptr & !sel_stop_fetch_sq_en & !sel_sq_is_contiguous)) | ((current_fetch_state == `SQ_FETCH_PRP_RESP) & (sq_rd_avail & sq_rd_ready & sq_rd_resp == 2'b00 & sq_rd_respid == 20'h40)))) begin
        admin_current_stride[n0]         <= next_admin_current_stride[n0]        ;
        admin_current_prp_ptr_number[n0] <= next_admin_current_prp_ptr_number[n0];
        admin_current_fetch_cnt[n0]      <= next_admin_current_fetch_cnt[n0]     ;
      end
      else begin
        admin_current_stride[n0]         <= admin_current_stride[n0]        ;
        admin_current_prp_ptr_number[n0] <= admin_current_prp_ptr_number[n0];
        admin_current_fetch_cnt[n0]      <= admin_current_fetch_cnt[n0]     ;
      end
    end



    assign next_admin_prp_sq_base_addr[n0] = {64{admin_sq_enable[n0]}} & next_sq_rd_addr[63:0];

    always@(posedge clk or negedge rst_n) begin
      if(~rst_n) begin
        admin_prp_sq_base_addr[n0]       <= 64'h0;
      end
      else if(!admin_sq_enable[n0] | (current_fetch_state==`SQ_FETCH_PRP_RESP & (sq_rd_avail & sq_rd_ready & sq_rd_resp == 2'b00 & sq_rd_respid == 20'h40) & current_sq_id == n0[23:0])) begin
        admin_prp_sq_base_addr[n0]       <= next_admin_prp_sq_base_addr[n0];
      end
      else begin
        admin_prp_sq_base_addr[n0]       <= admin_prp_sq_base_addr[n0];
      end
    end

  end
endgenerate

genvar n1;
generate
  for(n1 = 0; n1 < 256; n1 = n1 + 1) begin : for_io_stride_prp

    assign next_io_current_stride[n1]         = {17{io_sq_enable[n1]}} & next_stride[16:0];
    assign next_io_current_prp_ptr_number[n1] = {23{io_sq_enable[n1]}} & next_prp_ptr_number[22:0];
    assign next_io_current_fetch_cnt[n1]      = {17{io_sq_enable[n1]}} & next_fetch_cnt[16:0];

    always@(posedge clk or negedge rst_n) begin
      if(~rst_n) begin
        io_current_stride[n1]         <= 17'h0;
        io_current_prp_ptr_number[n1] <= 23'h0;
        io_current_fetch_cnt[n1]      <= 17'h0;
      end
      else if((current_sq_id == n1[23:0]+24'd128) & (((current_fetch_state == `SQ_FETCH_PARSE_SQ) & (!sel_inv_sq_tail_ptr & !sel_stop_fetch_sq_en & !sel_sq_is_contiguous)) | ((current_fetch_state == `SQ_FETCH_PRP_RESP) & (sq_rd_avail & sq_rd_ready & sq_rd_resp == 2'b00 & sq_rd_respid == 20'h40)))) begin
        io_current_stride[n1]         <= next_io_current_stride[n1]        ;
        io_current_prp_ptr_number[n1] <= next_io_current_prp_ptr_number[n1];
        io_current_fetch_cnt[n1]      <= next_io_current_fetch_cnt[n1]     ;
      end
      else begin
        io_current_stride[n1]         <= io_current_stride[n1]        ;
        io_current_prp_ptr_number[n1] <= io_current_prp_ptr_number[n1];
        io_current_fetch_cnt[n1]      <= io_current_fetch_cnt[n1]     ;
      end
    end



    assign next_io_prp_sq_base_addr[n1] = {64{io_sq_enable[n1]}} & next_sq_rd_addr[63:0];

    always@(posedge clk or negedge rst_n) begin
      if(~rst_n) begin
        io_prp_sq_base_addr[n1]       <= 64'h0;
      end
      else if(!io_sq_enable[n1] | (current_fetch_state==`SQ_FETCH_PRP_RESP & (sq_rd_avail & sq_rd_ready & sq_rd_resp == 2'b00 & sq_rd_respid == 20'h40) & current_sq_id == n1[23:0]+24'd128)) begin
        io_prp_sq_base_addr[n1]       <= next_io_prp_sq_base_addr[n1];
      end
      else begin
        io_prp_sq_base_addr[n1]       <= io_prp_sq_base_addr[n1];
      end
    end



  end
endgenerate

always@(*) begin
  case(sel_max_mps)
    4'b0000 : sel_mps_size = 28'b0000_0000_0000_0001_0000_0000_0000;
    4'b0001 : sel_mps_size = 28'b0000_0000_0000_0010_0000_0000_0000;
    4'b0010 : sel_mps_size = 28'b0000_0000_0000_0100_0000_0000_0000;
    4'b0011 : sel_mps_size = 28'b0000_0000_0000_1000_0000_0000_0000;
    4'b0100 : sel_mps_size = 28'b0000_0000_0001_0000_0000_0000_0000;
    4'b0101 : sel_mps_size = 28'b0000_0000_0010_0000_0000_0000_0000;
    4'b0110 : sel_mps_size = 28'b0000_0000_0100_0000_0000_0000_0000;
    4'b0111 : sel_mps_size = 28'b0000_0000_1000_0000_0000_0000_0000;
    4'b1000 : sel_mps_size = 28'b0000_0001_0000_0000_0000_0000_0000;
    4'b1001 : sel_mps_size = 28'b0000_0010_0000_0000_0000_0000_0000;
    4'b1010 : sel_mps_size = 28'b0000_0100_0000_0000_0000_0000_0000;
    4'b1011 : sel_mps_size = 28'b0000_1000_0000_0000_0000_0000_0000;
    4'b1100 : sel_mps_size = 28'b0001_0000_0000_0000_0000_0000_0000;
    4'b1101 : sel_mps_size = 28'b0010_0000_0000_0000_0000_0000_0000;
    4'b1110 : sel_mps_size = 28'b0100_0000_0000_0000_0000_0000_0000;
    default : sel_mps_size = 28'b1000_0000_0000_0000_0000_0000_0000;
  endcase
end

always @(*) begin
  if(sel_mps_size[27:22] != 6'h0)
    sel_max_mps_strides = 17'b1_0000_0000_0000_0000;
  else
    sel_max_mps_strides = {1'b0, sel_mps_size[21:6]};
end

assign sq_pool_exist_cmd = | ctrln_have_cmd;
assign sel_abs_sq_size   = {1'b0, sel_sq_size} + 1'b1;



always@(posedge clk or negedge rst_n) begin
  if(!rst_n)
    sel_ctrl_id <= 16'h0;
  else if(ctrln_arb_gnt & |ctrln_arb_req)
    sel_ctrl_id <= {9'h0, ctrln_arb_sel};
  else
    sel_ctrl_id <= sel_ctrl_id;
end


assign inv_sq_tail_ptr      = sel_sq_valid_id && sel_sq_enable &&
                              (sel_abs_sq_size_chk != 17'h1_0000) &&
                              ({1'b0, sel_sq_tail_ptr} >= sel_abs_sq_size_chk);
assign sel_inv_sq_tail_ptr  = inv_sq_tail_ptr;
assign sel_stop_fetch_sq_en = stop_fetch_sq_en | err_rd_sq_sticky | err_inv_sq_tail;
assign sq_fetch_err         = err_rd_sq_sticky | err_inv_sq_tail;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    err_rd_sq_sticky <= 1'b0;
    err_inv_sq_tail  <= 1'b0;
  end
  else begin
    if(err_rd_sq)
      err_rd_sq_sticky <= 1'b1;
    if(inv_sq_tail_ptr)
      err_inv_sq_tail  <= 1'b1;
  end
end

wire   push_0                    = sq_cmd_buf_push;
wire   push_eop_0                = sq_cmd_buf_push;
wire   [5:0] push_seg_0          = sq_cmd_buf_push_seg;
wire   seg_consumed_0            = sq_cmd_buf_seg_consumed;
wire [5:0]   aval_seg_num_0;
assign sq_cmd_buf_aval_seg_num = aval_seg_num_0;
wire [6:0]   aval_seg_0;
assign sq_cmd_buf_aval_seg = aval_seg_0;
wire   pop_0                     = sq_cmd_buf_pop;
wire   pop_eop_0                 = sq_cmd_buf_pop;
wire   [5:0] pop_seg_0           = sq_cmd_buf_pop_seg;
wire         full_0;
assign sq_cmd_buf_full = full_0;
wire   [73:0] data_in_0          = sq_cmd_buf_data_in;
wire [73:0]  data_out_0;
assign sq_cmd_buf_data_out = data_out_0;


nvmc_sq_cmd_buffer #(
  .width (74)
)sq_cmd_buffer (
        .clk          (clk           ),
        .rst_n        (rst_n         ),
        .push         (push_0        ),
        .push_eop     (push_eop_0    ),
        .push_err     (1'b0          ),
        .push_seg     (push_seg_0    ),
        .seg_consumed (seg_consumed_0),
        .aval_seg_num (aval_seg_num_0),
        .aval_seg     (aval_seg_0    ),
        .pop          (pop_0         ),
        .pop_eop      (pop_eop_0     ),
        .pop_seg      (pop_seg_0     ),
        .empty        (),
        .full         (full_0        ),
        .data_in      (data_in_0     ),
        .data_out     (data_out_0    )
        );

always@(posedge clk or negedge rst_n) begin
  if(~rst_n)
    prepare_sq_cmd_buf_data <= 74'h0;
  else if(current_fetch_state == `SQ_FETCH_PARSE_SQ | current_fetch_state == `SQ_FETCH_PRP_RESP)
    prepare_sq_cmd_buf_data <= next_prepare_sq_cmd_buf_data;
  else
    prepare_sq_cmd_buf_data <= prepare_sq_cmd_buf_data;
end

assign next_sq_cmd_buf_data_in = (current_fetch_state==`SQ_FETCH_CMD_REQ) ? prepare_sq_cmd_buf_data : sq_cmd_buf_data_in;

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    current_fetch_state <= `SQ_FETCH_IDLE;
    sq_rd_req           <= 1'b0;
    sq_cmd_buf_push     <= 1'h0;
  end
  else begin
    current_fetch_state <= next_fetch_state;
    sq_rd_req           <= next_sq_rd_req;
    sq_cmd_buf_push     <= next_sq_cmd_buf_push;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    current_ctrl_id     <= 16'h0;
  end
  else if(current_fetch_state==`SQ_FETCH_CTRL_RR) begin
    current_ctrl_id     <= next_ctrl_id;
  end
  else begin
    current_ctrl_id     <= current_ctrl_id;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    current_sq_id     <= 24'h0;
  end
  else if(current_fetch_state==`SQ_FETCH_PRI_SEL) begin
    current_sq_id     <= next_sq_id;
  end
  else begin
    current_sq_id     <= current_sq_id;
  end
end







always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    burst_cnt       <= 8'h0;
    sel_burst_class <= 2'h0;
    sel_rem_wt      <= 8'h0;
  end
  else if(current_fetch_state==`SQ_FETCH_PRI_SEL & ((sel_ctrl_ams==3'h1 & sq_wrr_gnt) | (sel_ctrl_ams==3'h0 & sq_arb_gnt))) begin
    burst_cnt       <= 8'h0;
    sel_burst_class <= (sel_ctrl_ams==3'h1) ? sq_wrr_class : sel_burst_class;
    sel_rem_wt      <= (sel_ctrl_ams==3'h1) ? sq_wrr_rem_wt  : sel_rem_wt;
  end
  else if(current_fetch_state==`SQ_FETCH_CMD_ACK & sq_rd_ack) begin
    burst_cnt       <= burst_cnt + 8'h1;
  end
  else begin
    burst_cnt       <= burst_cnt;
    sel_burst_class <= sel_burst_class;
    sel_rem_wt      <= sel_rem_wt;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sq_cmd_buf_push_seg <= 6'h0;
    sq_cmd_buf_data_in  <= 74'h0;
  end
  else if(next_sq_cmd_buf_push) begin
    sq_cmd_buf_push_seg <= next_sq_cmd_buf_push_seg;
    sq_cmd_buf_data_in  <= next_sq_cmd_buf_data_in;
  end
  else begin
    sq_cmd_buf_push_seg <= sq_cmd_buf_push_seg;
    sq_cmd_buf_data_in  <= sq_cmd_buf_data_in;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sq_rd_addr          <= 64'h0;
    sq_rd_size          <= 10'h0;
    sq_rd_reqid         <= 20'h0;
    sq_rd_aruser        <= 10'h0;
  end
  else if(current_fetch_state == `SQ_FETCH_PARSE_SQ | current_fetch_state == `SQ_FETCH_PRP_RESP) begin
    sq_rd_addr          <= next_sq_rd_addr[63:0];
    sq_rd_size          <= next_sq_rd_size;
    sq_rd_reqid         <= next_sq_rd_reqid;
    sq_rd_aruser        <= next_sq_rd_aruser;
  end
  else begin
    sq_rd_addr          <= sq_rd_addr;
    sq_rd_size          <= sq_rd_size;
    sq_rd_reqid         <= sq_rd_reqid;
    sq_rd_aruser        <= sq_rd_aruser;
  end
end

always@(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    current_prp_ptr_number <= 23'h0;
    current_stride         <= 17'h0;
    current_fetch_cnt      <= 17'h0;
  end
  else if(current_fetch_state == `SQ_FETCH_PARSE_SQ | current_fetch_state == `SQ_FETCH_PRP_RESP) begin
    current_prp_ptr_number <= next_prp_ptr_number;
    current_stride         <= next_stride[16:0];
    current_fetch_cnt      <= next_fetch_cnt;
  end
  else begin
    current_prp_ptr_number <= current_prp_ptr_number;
    current_stride         <= current_stride;
    current_fetch_cnt      <= current_fetch_cnt;
  end
end


wire         host_addr_is_cmb;
wire         ctrl0_host_addr_is_cmb;
wire         ctrl64_host_addr_is_cmb;
wire         host_addr_is_pmr;
wire         ctrl0_host_addr_is_pmr;
wire         ctrl64_host_addr_is_pmr;

assign ctrl0_host_addr_is_cmb  = (current_ctrl_id == 16'd0) & (next_sq_rd_addr[63:0] >= ctrl0_cmb_start_addr) & (next_sq_rd_addr[63:0] <= ctrl0_cmb_end_addr);
assign ctrl64_host_addr_is_cmb = (current_ctrl_id == 16'd64) & (next_sq_rd_addr[63:0] >= ctrl64_cmb_start_addr) & (next_sq_rd_addr[63:0] <= ctrl64_cmb_end_addr);
assign host_addr_is_cmb        = (ctrl0_cmb_en & ctrl0_host_addr_is_cmb) | (ctrl64_cmb_en & ctrl64_host_addr_is_cmb);

assign ctrl0_host_addr_is_pmr  = (current_ctrl_id == 16'd0) & (next_sq_rd_addr[63:0] >= ctrl0_pmr_start_addr) & (next_sq_rd_addr[63:0] <= ctrl0_pmr_end_addr);
assign ctrl64_host_addr_is_pmr = (current_ctrl_id == 16'd64) & (next_sq_rd_addr[63:0] >= ctrl64_pmr_start_addr) & (next_sq_rd_addr[63:0] <= ctrl64_pmr_end_addr);
assign host_addr_is_pmr        = (ctrl0_pmr_en & ctrl0_host_addr_is_pmr) | (ctrl64_pmr_en & ctrl64_host_addr_is_pmr);


always@(*) begin
  next_fetch_state    = current_fetch_state;
  next_ctrl_id        = current_ctrl_id;
  next_sq_id          = current_sq_id;
  next_sq_rd_req      = sq_rd_req;
  next_sq_cmd_buf_push= 1'b0;
  sq_cmd_buf_seg_consumed = 1'b0;
  next_sq_rd_addr     = {1'b0, sq_rd_addr};
  next_sq_rd_size     = sq_rd_size;
  next_sq_rd_reqid    = sq_rd_reqid;
  next_sq_rd_aruser   = sq_rd_aruser;
  incr_req_sq_head_ptr      = 1'b0;
  sq_sel_start        = 1'b0;
  next_prepare_sq_cmd_buf_data = 74'h0;
  next_sq_cmd_buf_push_seg     = sq_cmd_buf_push_seg;
  update_stride       = 1'b0;

  case(current_fetch_state)

  `SQ_FETCH_IDLE :     begin
                         if(sq_pool_exist_cmd & !sq_cmd_buf_full) begin
                           next_fetch_state  = `SQ_FETCH_CTRL_RR;
                         end
                         else begin
                           next_fetch_state = `SQ_FETCH_IDLE;
                         end
                       end
  `SQ_FETCH_CTRL_RR :  begin
                         if(ctrln_arb_gnt & |ctrln_arb_req) begin
                           next_fetch_state = `SQ_FETCH_CTRL_SEL;
                           next_ctrl_id = {9'h0, ctrln_arb_sel};
                         end
                         else next_fetch_state = `SQ_FETCH_CTRL_RR;
                       end
  `SQ_FETCH_CTRL_SEL : begin
                         next_fetch_state = `SQ_FETCH_PRI_SEL;
                       end
  `SQ_FETCH_PRI_SEL :  begin
                         if(sel_ctrl_ams==3'h0) begin
                           if(sq_arb_gnt) begin
                             next_sq_id = sq_arb_sel==9'h0 ? {8'h0, sel_ctrl_id} : {15'h0, sq_arb_sel}+24'd127;
                             sq_sel_start = 1'b1;
                             next_fetch_state = `SQ_FETCH_SQ_SEL;
                           end
                           else next_fetch_state = `SQ_FETCH_PRI_SEL;
                         end
                         else if(sel_ctrl_ams==3'h1) begin
                           if(sq_wrr_gnt) begin
                             next_sq_id = sq_wrr_sel==9'h0 ? {8'h0, sel_ctrl_id} : {15'h0, sq_wrr_sel}+24'd127;
                             sq_sel_start = 1'b1;
                             next_fetch_state = `SQ_FETCH_SQ_SEL;
                           end
                           else next_fetch_state = `SQ_FETCH_PRI_SEL;
                         end
                         else begin
                           next_fetch_state = `SQ_FETCH_PRI_SEL;
                         end
                       end
  `SQ_FETCH_SQ_SEL   : begin
                         next_fetch_state = `SQ_FETCH_PARSE_SQ;
                       end
  `SQ_FETCH_PARSE_SQ : begin
                         if(!sel_inv_sq_tail_ptr & !sel_stop_fetch_sq_en & sel_sq_is_contiguous) begin
                           next_fetch_state = `SQ_FETCH_CMD_REQ;
                           next_sq_rd_addr = {1'b0, sel_sq_base_addr} + {43'h0, sel_sq_head_ptr, 6'h0};
                           next_sq_rd_size = 10'h40;
                           next_sq_rd_reqid = {14'h0,sq_cmd_buf_aval_seg_num};
                           next_sq_rd_aruser = {sel_port_id, host_addr_is_pmr, host_addr_is_cmb, sel_ctrl_id[6:0]};
                           next_prepare_sq_cmd_buf_data = {sel_abs_sq_size, sel_port_id, current_ctrl_id, sel_cq_id, current_sq_id};
                           incr_req_sq_head_ptr = 1'b1;
                           sq_cmd_buf_seg_consumed = 1'b1;
                         end
                         else if(!sel_inv_sq_tail_ptr & !sel_stop_fetch_sq_en) begin
                           if(sel_current_stride == 0 && ({1'b0, sel_sq_size} >= sel_max_mps_strides || sel_current_prp_ptr_number == 0)) begin
                             next_fetch_state = `SQ_FETCH_PRP_REQ;
                             next_sq_rd_req  = 1'b1;
                             next_sq_rd_addr = {1'b0, sel_sq_base_addr} + {39'h0, sel_current_prp_ptr_number, 3'b0};
                             next_sq_rd_size = 10'h8;
                             next_sq_rd_reqid = {13'h0, 1'b1, 6'b0};
                             next_sq_rd_aruser = {sel_port_id, host_addr_is_pmr, host_addr_is_cmb, sel_ctrl_id[6:0]};

                             incr_req_sq_head_ptr = 1'b1;

                           end
                           else begin
                             next_fetch_state = `SQ_FETCH_CMD_REQ;
                             next_sq_rd_req   = 1'b0;
                             next_sq_rd_addr = {1'b0, sel_prp_sq_base_addr} + {42'h0,sel_current_stride,6'b000000};
                             next_sq_rd_size = 10'h40;
                             next_sq_rd_reqid = {14'h0, sq_cmd_buf_aval_seg_num};
                             next_sq_rd_aruser = {sel_port_id, host_addr_is_pmr, host_addr_is_cmb, sel_ctrl_id[6:0]};
                             next_prepare_sq_cmd_buf_data = {sel_abs_sq_size, sel_port_id, current_ctrl_id, sel_cq_id, current_sq_id};
                             incr_req_sq_head_ptr = 1'b1;

                             if((((sel_current_stride == sel_max_mps_strides) && {1'b0,sel_sq_size} >= sel_max_mps_strides) || ((sel_current_stride == sel_abs_sq_size) && {1'b0,sel_sq_size} < sel_max_mps_strides)) || (sel_current_fetch_cnt == sel_abs_sq_size)) begin
                               update_stride = 1'b1;
                               next_fetch_state = `SQ_FETCH_PARSE_SQ_WAIT;
                               sq_sel_start = 1'b1;

                               incr_req_sq_head_ptr = 1'b0;
                             end
                             else begin
                               update_stride = 1'b1;
                               sq_cmd_buf_seg_consumed = 1'b1;
                             end
                           end
                         end
                         else if (sel_inv_sq_tail_ptr | sel_stop_fetch_sq_en)
                           next_fetch_state = `SQ_FETCH_IDLE;
                         else
                           next_fetch_state = `SQ_FETCH_PARSE_SQ;
                       end
  `SQ_FETCH_PARSE_SQ_WAIT : begin
                              next_fetch_state = `SQ_FETCH_PARSE_SQ;
                            end
  `SQ_FETCH_CMD_REQ : begin
                        next_fetch_state = `SQ_FETCH_CMD_ACK;
                        next_sq_cmd_buf_push = 1'b1;
                        next_sq_cmd_buf_push_seg = sq_rd_reqid[5:0];
                        next_sq_rd_req = 1'b1;
                      end
  `SQ_FETCH_CMD_ACK : begin
                        if(sq_rd_ack) begin




                          if((({1'b0, burst_cnt} + 9'h1) < {1'b0, burst_cap}) & sel_sq_not_empty & !sq_cmd_buf_full) begin
                            next_fetch_state = `SQ_FETCH_SQ_SEL;
                          end
                          else begin
                            next_fetch_state = `SQ_FETCH_IDLE;
                          end
                          next_sq_rd_req = 1'b0;
                        end
                        else next_fetch_state = `SQ_FETCH_CMD_ACK;

                      end
  `SQ_FETCH_PRP_REQ : begin
                        if(sq_rd_ack) begin
                          next_fetch_state = `SQ_FETCH_PRP_RESP;
                          next_sq_rd_req = 1'b0;
                        end
                        else
                          next_fetch_state = `SQ_FETCH_PRP_REQ;
                      end
  `SQ_FETCH_PRP_RESP : begin
                         if(sq_rd_avail & sq_rd_ready & sq_rd_resp == 2'b00 & sq_rd_respid == 20'h40) begin
                           next_fetch_state = `SQ_FETCH_CMD_REQ;
                           next_sq_rd_addr  = (sq_rd_addr[5:3] == 3'b000) ? {1'b0, sq_rd_data[63:12],12'b0} :
                                              (sq_rd_addr[5:3] == 3'b001) ? {1'b0, sq_rd_data[127:76],12'b0} :
                                              (sq_rd_addr[5:3] == 3'b010) ? {1'b0, sq_rd_data[191:140],12'b0} :
                                              (sq_rd_addr[5:3] == 3'b011) ? {1'b0, sq_rd_data[255:204],12'b0} :
                                              (sq_rd_addr[5:3] == 3'b100) ? {1'b0, sq_rd_data[319:268],12'b0} :
                                              (sq_rd_addr[5:3] == 3'b101) ? {1'b0, sq_rd_data[383:332],12'b0} :
                                              (sq_rd_addr[5:3] == 3'b110) ? {1'b0, sq_rd_data[447:396],12'b0} :
                                              {1'b0, sq_rd_data[511:460],12'b0} ;
                           next_sq_rd_size  = 10'h40;
                           next_sq_rd_reqid = {14'h0, sq_cmd_buf_aval_seg_num};
                           next_sq_rd_aruser = {sel_port_id, host_addr_is_pmr, host_addr_is_cmb, sel_ctrl_id[6:0]};
                           next_prepare_sq_cmd_buf_data = {sel_abs_sq_size, sel_port_id, current_ctrl_id, sel_cq_id, current_sq_id};


                           update_stride = 1'b1;

                           sq_cmd_buf_seg_consumed = 1'b1;
                         end
                         else if (sq_rd_avail & sq_rd_ready & sq_rd_resp != 2'b00 & sq_rd_respid == 20'h40) begin
                           next_fetch_state = `SQ_FETCH_IDLE;
                         end
                         else
                           next_fetch_state = `SQ_FETCH_PRP_RESP;
                       end
  default            : next_fetch_state = `SQ_FETCH_IDLE;
  endcase
end

always @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sq_rd_data_d            <= 512'h0;
    sq_rd_resp_d            <= 2'h0;
  end
  else if(sq_rd_avail & sq_rd_ready) begin
    sq_rd_data_d            <= sq_rd_data;
    sq_rd_resp_d            <= sq_rd_resp;
  end
  else begin
    sq_rd_data_d            <= sq_rd_data_d;
    sq_rd_resp_d            <= sq_rd_resp_d;
  end
end

assign sq_fetch_cmd = {1'b0, sq_rd_resp_d[1:0], 1'b0, sq_cmd_buf_data_out[56:0], sq_rd_data_d[511:0]};

always @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    current_resp_state         <= 1'b0;
    sq_fetch_cmd_val           <= 1'b0;
    sq_rd_ready                <= 1'b1;
  end
  else begin
    current_resp_state         <= next_resp_state;
    sq_fetch_cmd_val           <= next_sq_fetch_cmd_val;
    sq_rd_ready                <= next_sq_rd_ready;
  end
end


always@(*) begin
  next_resp_state    = current_resp_state;
  incr_resp_sq_head_ptr = 1'b0;
  next_sq_fetch_cmd_val = sq_fetch_cmd_val;
  sq_cmd_buf_pop        = 1'b0;
  sq_cmd_buf_pop_seg    = 6'h0;
  resp_abs_sq_size      = 17'h0;
  err_rd_sq             = 1'b0;
  resp_sq_id            = 24'h0;
  next_sq_rd_ready      = 1'b1;

  case(current_resp_state)
  `SQ_RESP_IDLE : begin
                    if(sq_rd_avail & sq_rd_ready & sq_rd_respid[6] == 1'b0 & sq_rd_resp[1] == 1'b0)  begin
                      next_resp_state  = `SQ_RESP_DATA;
                      sq_cmd_buf_pop = 1'b1;
                      sq_cmd_buf_pop_seg = sq_rd_respid[5:0];
                      next_sq_fetch_cmd_val = 1'b1;
                      next_sq_rd_ready = 1'b0;
                    end
                    else if(sq_rd_avail & sq_rd_ready & sq_rd_respid[6] == 1'b0 & sq_rd_resp[1] == 1'b1) begin
                      next_resp_state = `SQ_RESP_IDLE;
                      sq_cmd_buf_pop = 1'b1;
                      sq_cmd_buf_pop_seg = sq_rd_respid[5:0];
                      err_rd_sq = 1'b1;
                    end
                    else
                      next_resp_state = `SQ_RESP_IDLE;
                  end
  `SQ_RESP_DATA : begin
                    if(sq_fetch_cmd_ack) begin
                      next_resp_state = `SQ_RESP_IDLE;
                      next_sq_fetch_cmd_val = 1'b0;
                      incr_resp_sq_head_ptr = 1'b1;
                      resp_abs_sq_size = sq_cmd_buf_data_out[73:57];
                      resp_sq_id = sq_fetch_cmd[535:512];
                    end
                    else begin
                      next_resp_state = `SQ_RESP_DATA;
                      next_sq_rd_ready = 1'b0;
                    end
                  end
  default       : next_resp_state = `SQ_RESP_IDLE;
  endcase
end





endmodule
