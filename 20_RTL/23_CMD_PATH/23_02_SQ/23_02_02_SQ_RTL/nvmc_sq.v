`include "nvmc_sq_def.svh"

module nvmc_sq (
clk,
rst_n,

itv_cfg_en,
itv_cfg_wr,
itv_cfg_addr,
itv_cfg_wdata,
itv_cfg_be,
itv_cfg_rdata,
itv_cfg_busy,

bfm_cfg_en,
bfm_cfg_wr,
bfm_cfg_addr,
bfm_cfg_wdata,
bfm_cfg_be,
bfm_cfg_rdata,
bfm_cfg_busy,


sq_fetch_rd_req,
sq_fetch_rd_ack,
sq_fetch_rd_addr,
sq_fetch_rd_size,
sq_fetch_rd_reqid,
sq_fetch_rd_aruser,
sq_fetch_rd_data,
sq_fetch_rd_avail,
sq_fetch_rd_ready,
sq_fetch_rd_respid,
sq_fetch_rd_resp,
sq_fetch_err,

sq_deal_wr_req,
sq_deal_wr_ack,
sq_deal_wr_addr,
sq_deal_wr_size,
sq_deal_wr_int_id,
sq_deal_wr_data,
sq_deal_bresp_wr_ret_id,
sq_deal_bresp_wrvalid,
sq_deal_bresp_wrbresp,

sq_bufid_wr_req,
sq_bufid_wr_ack,
sq_bufid_wr_addr,
sq_bufid_wr_size,
sq_bufid_wr_int_id,
sq_bufid_wr_data,
sq_bufid_bresp_wr_ret_id,
sq_bufid_bresp_wrvalid,
sq_bufid_bresp_wrbresp,

hwr_ldlink_wr_req,
hwr_ldlink_wr_ack,
hwr_ldlink_wr_addr,
hwr_ldlink_wr_size,
hwr_ldlink_wr_int_id,
hwr_ldlink_wr_data,
hwr_ldlink_bresp_wr_ret_id,
hwr_ldlink_bresp_wrvalid,
hwr_ldlink_bresp_wrbresp,

bfm_mst_wr_req,
bfm_mst_wr_ack,
bfm_mst_wr_addr,
bfm_mst_wr_size,
bfm_mst_wr_data,
bfm_mst_wr_wuser,
bfm_mst_wr_int_id,
bfm_mst_wr_buser,

bfm_bresp_wr_ret_id,
bfm_bresp_wrvalid,
bfm_bresp_wrbresp,
bfm_bresp_wrready,

bfm_mst_rd_req,
bfm_mst_rd_ack,
bfm_mst_rd_addr,
bfm_mst_rd_size,
bfm_mst_rd_int_id,
bfm_mst_rd_aruser,

bfm_mst_rd_data,
bfm_mst_rd_data_valid,
bfm_mst_rd_resp,
bfm_mst_rd_ret_id,
bfm_mst_rd_req_valid,
bfm_mst_rd_ready,
bfm_mst_rd_eop,

dma_hww_descr_empty,
dma_hww_descr_pop,
dma_hww_descr_pop_data,
dma_hww_stat_full,
dma_hww_stat_push,
dma_hww_stat_cmd_id,
dma_hww_stat_push_data,
dma_hww_buf_req,
dma_hww_buf_req_id,
dma_hww_buf_ack,
dma_hww_buf_bid,
dma_hww_buf_grp,
dma_hww_buf_num,

hwr_fuid_req,
hwr_fuid_req_info,
hwr_fuid_ack,
hwr_fuid_ack_info,

nfc0_rls_en,
nfc0_rls_id,
nfc0_rls_grp,
nfc0_rls_ack,
nfc1_rls_en,
nfc1_rls_id,
nfc1_rls_grp,
nfc1_rls_ack,
nfc2_rls_en,
nfc2_rls_id,
nfc2_rls_grp,
nfc2_rls_ack,
nfc3_rls_en,
nfc3_rls_id,
nfc3_rls_grp,
nfc3_rls_ack,


stop_fetch_sq_en,
ctrl_mps_vec,
admin_sq_is_contiguous,
io_sq_is_contiguous,
admin_sq_base_addr ,
io_sq_base_addr ,
admin_port_id,
io_port_id,
admin_cq_id ,
io_cq_id ,
admin_sq_size ,
io_sq_size ,

admin_sq_enable,
io_sq_enable,
admin_sq_tail_ptr ,
io_sq_tail_ptr ,
admin_sq_head_ptr ,
io_sq_head_ptr ,
phy_sq_hostid_vec,

ns_lba_size,
ns_meta_true,
ns_meta_size,
ns_mtelba,
ns_pit,
ns_pif,
ns_pip,
ns_sts,
ns_lbstm,
ns_nsen,
ns_max_nlb,
ns_max_lba,

hwr_ldlink_base_addr,
hwr_uid_req_en,
hwr_itv_req_en,
hwr_rply_cq,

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

rls_read_cq,
seq_infer_en,
seq_infer_thr,
clear_io_depth,

hww_en,
hwr_en,
hww_bid_list_base_addr,
hww_bid_list_size,
hww_rply_cq,
hww_max_bid,
media_aes_secure_rst_n,
media_aes_cfg_we,
media_aes_cfg_idx,
media_aes_cfg_wdata,
media_aes_cfg_lock,
media_aes_cfg_ren,
media_aes_cfg_raddr,
media_aes_cfg_rdata,
media_aes_cfg_locked,
media_aes_cfg_parity_err,
media_aes_apb_paddr,
media_aes_apb_psel,
media_aes_apb_penable,
media_aes_apb_pwrite,
media_aes_apb_pwdata,
media_aes_apb_pprot,
media_aes_apb_pstrb,
media_aes_apb_prdata,
media_aes_apb_pready,
media_aes_apb_pslverr,
media_aes_cfg_parity_err_clr,
media_aes_cfg_range_err,
media_aes_cfg_fatal,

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
io_cmd_buf0_empty,
io_cmd_buf1_empty,
io_cmd_buf2_empty,
io_cmd_buf3_empty,
io_cmd_buf4_empty,
io_cmd_buf5_empty,
io_cmd_buf6_empty,
io_cmd_buf7_empty,
wc_cmd_buf0_full,
wc_cmd_buf1_full,
wc_cmd_buf2_full,
wc_cmd_buf3_full,
wc_cmd_buf4_full,
wc_cmd_buf5_full,
wc_cmd_buf6_full,
wc_cmd_buf7_full,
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
errcmd_proc_ready,
intr_bfm_bufc_rls_err,
intr_bfm_wmdram_rls_err,
intr_bfm_gcdram_rls_err,
intr_bfm_fw_mem_get_done,
intr_bfm_fw_mem_rls_done,
intr_intvr_irq,

slp_i,
dslp_i,
sd_i,
dft_scan_en_i,
dft_mbist_mode_i,
dft_scan_mode_i,
uhd2prf_rtsel_i,
uhd2prf_wtsel_i,
uhd2prf_mtsel_i,
rtsel_i,
wtsel_i

);

input            clk;
input            rst_n;

input            itv_cfg_en;
input            itv_cfg_wr;
input  [15:0]    itv_cfg_addr;
input  [127:0]   itv_cfg_wdata;
input  [15:0]    itv_cfg_be;
output [127:0]   itv_cfg_rdata;
output           itv_cfg_busy;

input            bfm_cfg_en;
input            bfm_cfg_wr;
input  [10:0]    bfm_cfg_addr;
input  [127:0]   bfm_cfg_wdata;
input  [15:0]    bfm_cfg_be;
output [127:0]   bfm_cfg_rdata;
output           bfm_cfg_busy;

output           sq_fetch_rd_req;
input            sq_fetch_rd_ack;
output [63:0]    sq_fetch_rd_addr;
output [10-1:0]  sq_fetch_rd_size;
output [20-1:0]  sq_fetch_rd_reqid;
output [10-1:0]  sq_fetch_rd_aruser;
input  [512-1:0] sq_fetch_rd_data;
input            sq_fetch_rd_avail;
output           sq_fetch_rd_ready;
input  [20-1:0]  sq_fetch_rd_respid;
input  [1:0]     sq_fetch_rd_resp;
output           sq_fetch_err;

output           sq_deal_wr_req;
input            sq_deal_wr_ack;
output [63:0]    sq_deal_wr_addr;
output [10-1:0]  sq_deal_wr_size;
output [20-1:0]  sq_deal_wr_int_id;
output [255:0]   sq_deal_wr_data;
input  [20-1:0]  sq_deal_bresp_wr_ret_id;
input            sq_deal_bresp_wrvalid;
input  [1:0]     sq_deal_bresp_wrbresp;

output           sq_bufid_wr_req;
input            sq_bufid_wr_ack;
output [63:0]    sq_bufid_wr_addr;
output [10-1:0]  sq_bufid_wr_size;
output [20-1:0]  sq_bufid_wr_int_id;
output [255:0]   sq_bufid_wr_data;
input  [20-1:0]  sq_bufid_bresp_wr_ret_id;
input            sq_bufid_bresp_wrvalid;
input  [1:0]     sq_bufid_bresp_wrbresp;

output           hwr_ldlink_wr_req;
input            hwr_ldlink_wr_ack;
output [63:0]    hwr_ldlink_wr_addr;
output [10-1:0]  hwr_ldlink_wr_size;
output [20-1:0]  hwr_ldlink_wr_int_id;
output [255:0]   hwr_ldlink_wr_data;
input  [20-1:0]  hwr_ldlink_bresp_wr_ret_id;
input            hwr_ldlink_bresp_wrvalid;
input  [1:0]     hwr_ldlink_bresp_wrbresp;

output           bfm_mst_wr_req;
input            bfm_mst_wr_ack;
output [64-1:0]  bfm_mst_wr_addr;
output [13-1:0]  bfm_mst_wr_size;
output [256-1:0] bfm_mst_wr_data;
output [7-1:0]   bfm_mst_wr_wuser;
output [20-1:0]  bfm_mst_wr_int_id;
input  [7-1:0]   bfm_mst_wr_buser;

input  [20-1:0]  bfm_bresp_wr_ret_id;
input            bfm_bresp_wrvalid;
input  [1:0]     bfm_bresp_wrbresp;
output           bfm_bresp_wrready;

output           bfm_mst_rd_req;
input            bfm_mst_rd_ack;
output [64-1:0]  bfm_mst_rd_addr;
output [13-1:0]  bfm_mst_rd_size;
output [20-1:0]  bfm_mst_rd_int_id;
output [7-1:0]   bfm_mst_rd_aruser;

input  [256-1:0] bfm_mst_rd_data;
input            bfm_mst_rd_data_valid;
input  [1:0]     bfm_mst_rd_resp;
input  [20-1:0]  bfm_mst_rd_ret_id;
input            bfm_mst_rd_req_valid;
output           bfm_mst_rd_ready;
input            bfm_mst_rd_eop;

output           dma_hww_descr_empty;
input            dma_hww_descr_pop;
output [767:0]   dma_hww_descr_pop_data;
output           dma_hww_stat_full;
input            dma_hww_stat_push;
input  [7:0]     dma_hww_stat_cmd_id;
input  [31:0]    dma_hww_stat_push_data;
input            dma_hww_buf_req;
input  [7:0]     dma_hww_buf_req_id;
output           dma_hww_buf_ack;
output [15:0]    dma_hww_buf_bid;
output [1:0]     dma_hww_buf_grp;
output [7:0]     dma_hww_buf_num;

output           hwr_fuid_req;
output [95:0]    hwr_fuid_req_info;
input            hwr_fuid_ack;
input  [10:0]    hwr_fuid_ack_info;

input            nfc0_rls_en;
input  [15:0]    nfc0_rls_id;
input  [1:0]     nfc0_rls_grp;
output           nfc0_rls_ack;
input            nfc1_rls_en;
input  [15:0]    nfc1_rls_id;
input  [1:0]     nfc1_rls_grp;
output           nfc1_rls_ack;
input            nfc2_rls_en;
input  [15:0]    nfc2_rls_id;
input  [1:0]     nfc2_rls_grp;
output           nfc2_rls_ack;
input            nfc3_rls_en;
input  [15:0]    nfc3_rls_id;
input  [1:0]     nfc3_rls_grp;
output           nfc3_rls_ack;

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
input  [15:0]    phy_sq_hostid_vec[255:0];

input  [2:0]     ns_lba_size[127:0];
input  [127:0]   ns_meta_true;
input  [2:0]     ns_meta_size[127:0];
input  [127:0]   ns_mtelba;
input  [1:0]     ns_pit[127:0];
input  [1:0]     ns_pif[127:0];
input  [127:0]   ns_pip;
input  [6:0]     ns_sts[127:0];
input  [63:0]    ns_lbstm[127:0];
input  [127:0]   ns_nsen;
input  [15:0]    ns_max_nlb[127:0];
input  [63:0]    ns_max_lba[127:0];

input  [63:0]    hwr_ldlink_base_addr;
input            hwr_uid_req_en;
input            hwr_itv_req_en;
input            hwr_rply_cq;

input            rls_read_cq;
input            seq_infer_en;
input  [15:0]    seq_infer_thr;
input            clear_io_depth;

input            hww_en;
input            hwr_en;
input  [63:0]    hww_bid_list_base_addr;
input  [15:0]    hww_bid_list_size;
input            hww_rply_cq;
input  [7:0]     hww_max_bid;


input            media_aes_secure_rst_n;
input            media_aes_cfg_we;
input  [4:0]     media_aes_cfg_idx;
input  [241:0]   media_aes_cfg_wdata;
input            media_aes_cfg_lock;
input            media_aes_cfg_ren;
input  [7:0]     media_aes_cfg_raddr;
output [31:0]    media_aes_cfg_rdata;
output           media_aes_cfg_locked;
output           media_aes_cfg_parity_err;
input  [11:0]    media_aes_apb_paddr;
input            media_aes_apb_psel;
input            media_aes_apb_penable;
input            media_aes_apb_pwrite;
input  [31:0]    media_aes_apb_pwdata;
input  [2:0]     media_aes_apb_pprot;
input  [3:0]     media_aes_apb_pstrb;
output [31:0]    media_aes_apb_prdata;
output           media_aes_apb_pready;
output           media_aes_apb_pslverr;
input            media_aes_cfg_parity_err_clr;
output           media_aes_cfg_range_err;
output           media_aes_cfg_fatal;

input  [7:0]     cpu_core_en;
input            auto_cmd_fetch_en;

input  [63:0]    io_cmd_buf_base_addr0;
input  [63:0]    io_cmd_buf_base_addr1;
input  [63:0]    io_cmd_buf_base_addr2;
input  [63:0]    io_cmd_buf_base_addr3;
input  [63:0]    io_cmd_buf_base_addr4;
input  [63:0]    io_cmd_buf_base_addr5;
input  [63:0]    io_cmd_buf_base_addr6;
input  [63:0]    io_cmd_buf_base_addr7;
input  [63:0]    wc_cmd_buf_base_addr0;
input  [63:0]    wc_cmd_buf_base_addr1;
input  [63:0]    wc_cmd_buf_base_addr2;
input  [63:0]    wc_cmd_buf_base_addr3;
input  [63:0]    wc_cmd_buf_base_addr4;
input  [63:0]    wc_cmd_buf_base_addr5;
input  [63:0]    wc_cmd_buf_base_addr6;
input  [63:0]    wc_cmd_buf_base_addr7;
input  [63:0]    cmd_admin_buf_base_addr;
input  [63:0]    hwrq_cmd_buf_base_addr0;
input  [63:0]    hwrq_cmd_buf_base_addr1;
input  [63:0]    hwrq_cmd_buf_base_addr2;
input  [63:0]    hwrq_cmd_buf_base_addr3;
input  [63:0]    hwrq_cmd_buf_base_addr4;
input  [63:0]    hwrq_cmd_buf_base_addr5;
input  [63:0]    hwrq_cmd_buf_base_addr6;
input  [63:0]    hwrq_cmd_buf_base_addr7;
input  [63:0]    rc_cmd_buf_base_addr0;
input  [63:0]    rc_cmd_buf_base_addr1;
input  [63:0]    rc_cmd_buf_base_addr2;
input  [63:0]    rc_cmd_buf_base_addr3;
input  [63:0]    rc_cmd_buf_base_addr4;
input  [63:0]    rc_cmd_buf_base_addr5;
input  [63:0]    rc_cmd_buf_base_addr6;
input  [63:0]    rc_cmd_buf_base_addr7;

input  [15:0]    cmd_io0_head;
input  [15:0]    cmd_io1_head;
input  [15:0]    cmd_io2_head;
input  [15:0]    cmd_io3_head;
input  [15:0]    cmd_io4_head;
input  [15:0]    cmd_io5_head;
input  [15:0]    cmd_io6_head;
input  [15:0]    cmd_io7_head;
input  [15:0]    cmd_wc0_head;
input  [15:0]    cmd_wc1_head;
input  [15:0]    cmd_wc2_head;
input  [15:0]    cmd_wc3_head;
input  [15:0]    cmd_wc4_head;
input  [15:0]    cmd_wc5_head;
input  [15:0]    cmd_wc6_head;
input  [15:0]    cmd_wc7_head;
input  [15:0]    cmd_admin_head;
input  [15:0]    cmd_hwrq0_head;
input  [15:0]    cmd_hwrq1_head;
input  [15:0]    cmd_hwrq2_head;
input  [15:0]    cmd_hwrq3_head;
input  [15:0]    cmd_hwrq4_head;
input  [15:0]    cmd_hwrq5_head;
input  [15:0]    cmd_hwrq6_head;
input  [15:0]    cmd_hwrq7_head;
input  [15:0]    cmd_rc0_head;
input  [15:0]    cmd_rc1_head;
input  [15:0]    cmd_rc2_head;
input  [15:0]    cmd_rc3_head;
input  [15:0]    cmd_rc4_head;
input  [15:0]    cmd_rc5_head;
input  [15:0]    cmd_rc6_head;
input  [15:0]    cmd_rc7_head;

output [15:0]    cmd_io0_tail;
output [15:0]    cmd_io1_tail;
output [15:0]    cmd_io2_tail;
output [15:0]    cmd_io3_tail;
output [15:0]    cmd_io4_tail;
output [15:0]    cmd_io5_tail;
output [15:0]    cmd_io6_tail;
output [15:0]    cmd_io7_tail;
output [15:0]    cmd_wc0_tail;
output [15:0]    cmd_wc1_tail;
output [15:0]    cmd_wc2_tail;
output [15:0]    cmd_wc3_tail;
output [15:0]    cmd_wc4_tail;
output [15:0]    cmd_wc5_tail;
output [15:0]    cmd_wc6_tail;
output [15:0]    cmd_wc7_tail;
output [15:0]    cmd_admin_tail;
output [15:0]    cmd_hwrq0_tail;
output [15:0]    cmd_hwrq1_tail;
output [15:0]    cmd_hwrq2_tail;
output [15:0]    cmd_hwrq3_tail;
output [15:0]    cmd_hwrq4_tail;
output [15:0]    cmd_hwrq5_tail;
output [15:0]    cmd_hwrq6_tail;
output [15:0]    cmd_hwrq7_tail;
output [15:0]    cmd_rc0_tail;
output [15:0]    cmd_rc1_tail;
output [15:0]    cmd_rc2_tail;
output [15:0]    cmd_rc3_tail;
output [15:0]    cmd_rc4_tail;
output [15:0]    cmd_rc5_tail;
output [15:0]    cmd_rc6_tail;
output [15:0]    cmd_rc7_tail;

output           cmd_admin_full;
output           cmd_admin_empty;

output           hwrq_cmd_buf0_full;
output           hwrq_cmd_buf1_full;
output           hwrq_cmd_buf2_full;
output           hwrq_cmd_buf3_full;
output           hwrq_cmd_buf4_full;
output           hwrq_cmd_buf5_full;
output           hwrq_cmd_buf6_full;
output           hwrq_cmd_buf7_full;
output           hwrq_cmd_buf0_empty;
output           hwrq_cmd_buf1_empty;
output           hwrq_cmd_buf2_empty;
output           hwrq_cmd_buf3_empty;
output           hwrq_cmd_buf4_empty;
output           hwrq_cmd_buf5_empty;
output           hwrq_cmd_buf6_empty;
output           hwrq_cmd_buf7_empty;
output           rc_cmd_buf0_full;
output           rc_cmd_buf1_full;
output           rc_cmd_buf2_full;
output           rc_cmd_buf3_full;
output           rc_cmd_buf4_full;
output           rc_cmd_buf5_full;
output           rc_cmd_buf6_full;
output           rc_cmd_buf7_full;
output           rc_cmd_buf0_empty;
output           rc_cmd_buf1_empty;
output           rc_cmd_buf2_empty;
output           rc_cmd_buf3_empty;
output           rc_cmd_buf4_empty;
output           rc_cmd_buf5_empty;
output           rc_cmd_buf6_empty;
output           rc_cmd_buf7_empty;
output           io_cmd_buf0_full;
output           io_cmd_buf1_full;
output           io_cmd_buf2_full;
output           io_cmd_buf3_full;
output           io_cmd_buf4_full;
output           io_cmd_buf5_full;
output           io_cmd_buf6_full;
output           io_cmd_buf7_full;
output           io_cmd_buf0_empty;
output           io_cmd_buf1_empty;
output           io_cmd_buf2_empty;
output           io_cmd_buf3_empty;
output           io_cmd_buf4_empty;
output           io_cmd_buf5_empty;
output           io_cmd_buf6_empty;
output           io_cmd_buf7_empty;
output           wc_cmd_buf0_full;
output           wc_cmd_buf1_full;
output           wc_cmd_buf2_full;
output           wc_cmd_buf3_full;
output           wc_cmd_buf4_full;
output           wc_cmd_buf5_full;
output           wc_cmd_buf6_full;
output           wc_cmd_buf7_full;
output           wc_cmd_buf0_empty;
output           wc_cmd_buf1_empty;
output           wc_cmd_buf2_empty;
output           wc_cmd_buf3_empty;
output           wc_cmd_buf4_empty;
output           wc_cmd_buf5_empty;
output           wc_cmd_buf6_empty;
output           wc_cmd_buf7_empty;

input  [15:0]    cmdio_buf_cmd_num;
input  [15:0]    cmdwc_buf_cmd_num;
input  [15:0]    cmdadm_buf_cmd_num;
input  [15:0]    cmdhwrq_buf_cmd_num;
input  [15:0]    cmdrc_buf_cmd_num;

output           cmd_resp_intr;
input            errcmd_proc_ready;
output           intr_bfm_bufc_rls_err;
output           intr_bfm_wmdram_rls_err;
output           intr_bfm_gcdram_rls_err;
output           intr_bfm_fw_mem_get_done;
output           intr_bfm_fw_mem_rls_done;
output           intr_intvr_irq;

input            slp_i;
input            dslp_i;
input            sd_i;
input            dft_scan_en_i;
input            dft_mbist_mode_i;
input            dft_scan_mode_i;
input  [2:0]     uhd2prf_rtsel_i;
input  [2:0]     uhd2prf_wtsel_i;
input  [1:0]     uhd2prf_mtsel_i;
input  [1:0]     rtsel_i;
input  [1:0]     wtsel_i;


wire          sq_fetch_cmd_val;
wire          sq_fetch_cmd_ack;
wire [572:0]  sq_fetch_cmd;

wire          fwrq_cmd_val;
wire          fwrq_cmd_ack;
wire [640:0]  fwrq_cmd;

wire          hwrq_cmd_val;
wire          hwrq_cmd_ack;
wire [255:0]  hwrq_cmd;

wire          hwr_rc_val;
wire          hwr_rc_ack;
wire [640:0]  hwr_rc_cmd;

wire          sq_rd_req;
assign sq_fetch_rd_req = sq_rd_req;
wire   sq_rd_ack         = sq_fetch_rd_ack;
wire [63:0]   sq_rd_addr;
assign sq_fetch_rd_addr = sq_rd_addr;
wire [10-1:0] sq_rd_size;
assign sq_fetch_rd_size = sq_rd_size;
wire [20-1:0] sq_rd_reqid;
assign sq_fetch_rd_reqid = sq_rd_reqid;
wire [10-1:0] sq_rd_aruser;
assign sq_fetch_rd_aruser = sq_rd_aruser;
wire   [512-1:0] sq_rd_data        = sq_fetch_rd_data;
wire   sq_rd_avail       = sq_fetch_rd_avail;
wire          sq_rd_ready;
assign sq_fetch_rd_ready = sq_rd_ready;
wire   [20-1:0] sq_rd_respid      = sq_fetch_rd_respid;
wire   [1:0] sq_rd_resp        = sq_fetch_rd_resp;



nvmc_sq_fetch nvmc_sq_fetch (
    .clk   (clk  ),
    .rst_n (rst_n),

    .sq_rd_req    (sq_rd_req   ),
    .sq_rd_ack    (sq_rd_ack   ),
    .sq_rd_addr   (sq_rd_addr  ),
    .sq_rd_size   (sq_rd_size  ),
    .sq_rd_reqid  (sq_rd_reqid ),
    .sq_rd_aruser (sq_rd_aruser),
    .sq_rd_data   (sq_rd_data  ),
    .sq_rd_avail  (sq_rd_avail ),
    .sq_rd_ready  (sq_rd_ready ),
    .sq_rd_respid (sq_rd_respid),
    .sq_rd_resp   (sq_rd_resp  ),
    .sq_fetch_err (sq_fetch_err),

    .sq_fetch_cmd_val (sq_fetch_cmd_val),
    .sq_fetch_cmd_ack (sq_fetch_cmd_ack),
    .sq_fetch_cmd     (sq_fetch_cmd    ),

    .ctrl0_cmb_en          (ctrl0_cmb_en         ),
    .ctrl0_cmb_start_addr  (ctrl0_cmb_start_addr ),
    .ctrl0_cmb_end_addr    (ctrl0_cmb_end_addr   ),
    .ctrl64_cmb_en         (ctrl64_cmb_en        ),
    .ctrl64_cmb_start_addr (ctrl64_cmb_start_addr),
    .ctrl64_cmb_end_addr   (ctrl64_cmb_end_addr  ),
    .ctrl0_pmr_en          (ctrl0_pmr_en         ),
    .ctrl0_pmr_start_addr  (ctrl0_pmr_start_addr ),
    .ctrl0_pmr_end_addr    (ctrl0_pmr_end_addr   ),
    .ctrl64_pmr_en         (ctrl64_pmr_en        ),
    .ctrl64_pmr_start_addr (ctrl64_pmr_start_addr),
    .ctrl64_pmr_end_addr   (ctrl64_pmr_end_addr  ),

    .ctrln_sq_map (ctrln_sq_map),
    .ctrln_ams    (ctrln_ams   ),

    .sq_pri_urgent            (sq_pri_urgent           ),
    .sq_pri_high              (sq_pri_high             ),
    .sq_pri_medium            (sq_pri_medium           ),
    .sq_pri_low               (sq_pri_low              ),
    .ctrln_wrr_hi_wt          (ctrln_wrr_hi_wt         ),
    .ctrln_wrr_med_wt         (ctrln_wrr_med_wt        ),
    .ctrln_wrr_low_wt         (ctrln_wrr_low_wt        ),
    .ctrln_wrr_ab             (ctrln_wrr_ab            ),
    .ctrln_wrr_ctrl_burst_max (ctrln_wrr_ctrl_burst_max),

    .stop_fetch_sq_en       (stop_fetch_sq_en      ),
    .ctrl_mps_vec           (ctrl_mps_vec          ),
    .admin_sq_is_contiguous (admin_sq_is_contiguous),
    .io_sq_is_contiguous    (io_sq_is_contiguous   ),
    .admin_sq_base_addr     (admin_sq_base_addr    ),
    .io_sq_base_addr        (io_sq_base_addr       ),
    .admin_port_id          (admin_port_id         ),
    .io_port_id             (io_port_id            ),
    .admin_cq_id            (admin_cq_id           ),
    .io_cq_id               (io_cq_id              ),
    .admin_sq_size          (admin_sq_size         ),
    .io_sq_size             (io_sq_size            ),
    .admin_sq_enable        (admin_sq_enable       ),
    .io_sq_enable           (io_sq_enable          ),
    .admin_sq_tail_ptr      (admin_sq_tail_ptr     ),
    .io_sq_tail_ptr         (io_sq_tail_ptr        ),
    .admin_sq_head_ptr      (admin_sq_head_ptr     ),
    .io_sq_head_ptr         (io_sq_head_ptr        )
);




nvmc_sq_cmd_handler nvmc_sq_cmd_handler (
    .clk   (clk  ),
    .rst_n (rst_n),

    .itv_cfg_en    (itv_cfg_en   ),
    .itv_cfg_wr    (itv_cfg_wr   ),
    .itv_cfg_addr  (itv_cfg_addr ),
    .itv_cfg_wdata (itv_cfg_wdata),
    .itv_cfg_be    (itv_cfg_be   ),
    .itv_cfg_rdata (itv_cfg_rdata),
    .itv_cfg_busy  (itv_cfg_busy ),

    .bfm_cfg_en    (bfm_cfg_en   ),
    .bfm_cfg_wr    (bfm_cfg_wr   ),
    .bfm_cfg_addr  (bfm_cfg_addr ),
    .bfm_cfg_wdata (bfm_cfg_wdata),
    .bfm_cfg_be    (bfm_cfg_be   ),
    .bfm_cfg_rdata (bfm_cfg_rdata),
    .bfm_cfg_busy  (bfm_cfg_busy ),

    .sq_bufid_wr_req        (sq_bufid_wr_req       ),
    .sq_bufid_wr_ack        (sq_bufid_wr_ack       ),
    .sq_bufid_wr_addr       (sq_bufid_wr_addr      ),
    .sq_bufid_wr_size       (sq_bufid_wr_size      ),
    .sq_bufid_wr_int_id      (sq_bufid_wr_int_id     ),
    .sq_bufid_wr_data       (sq_bufid_wr_data      ),
    .sq_bufid_bresp_wr_ret_id (sq_bufid_bresp_wr_ret_id),
    .sq_bufid_bresp_wrvalid (sq_bufid_bresp_wrvalid),
    .sq_bufid_bresp_wrbresp (sq_bufid_bresp_wrbresp),

    .hwr_ldlink_wr_req        (hwr_ldlink_wr_req       ),
    .hwr_ldlink_wr_ack        (hwr_ldlink_wr_ack       ),
    .hwr_ldlink_wr_addr       (hwr_ldlink_wr_addr      ),
    .hwr_ldlink_wr_size       (hwr_ldlink_wr_size      ),
    .hwr_ldlink_wr_int_id      (hwr_ldlink_wr_int_id     ),
    .hwr_ldlink_wr_data       (hwr_ldlink_wr_data      ),
    .hwr_ldlink_bresp_wr_ret_id (hwr_ldlink_bresp_wr_ret_id),
    .hwr_ldlink_bresp_wrvalid (hwr_ldlink_bresp_wrvalid),
    .hwr_ldlink_bresp_wrbresp (hwr_ldlink_bresp_wrbresp),

    .bfm_mst_wr_req   (bfm_mst_wr_req  ),
    .bfm_mst_wr_ack   (bfm_mst_wr_ack  ),
    .bfm_mst_wr_addr  (bfm_mst_wr_addr ),
    .bfm_mst_wr_size  (bfm_mst_wr_size ),
    .bfm_mst_wr_data  (bfm_mst_wr_data ),
    .bfm_mst_wr_wuser (bfm_mst_wr_wuser),
    .bfm_mst_wr_int_id (bfm_mst_wr_int_id),
    .bfm_mst_wr_buser (bfm_mst_wr_buser),

    .bfm_bresp_wr_ret_id (bfm_bresp_wr_ret_id),
    .bfm_bresp_wrvalid (bfm_bresp_wrvalid),
    .bfm_bresp_wrbresp (bfm_bresp_wrbresp),
    .bfm_bresp_wrready (bfm_bresp_wrready),

    .bfm_mst_rd_req    (bfm_mst_rd_req   ),
    .bfm_mst_rd_ack    (bfm_mst_rd_ack   ),
    .bfm_mst_rd_addr   (bfm_mst_rd_addr  ),
    .bfm_mst_rd_size   (bfm_mst_rd_size  ),
    .bfm_mst_rd_int_id  (bfm_mst_rd_int_id ),
    .bfm_mst_rd_aruser (bfm_mst_rd_aruser),

    .bfm_mst_rd_data       (bfm_mst_rd_data      ),
    .bfm_mst_rd_data_valid (bfm_mst_rd_data_valid),
    .bfm_mst_rd_resp       (bfm_mst_rd_resp      ),
    .bfm_mst_rd_ret_id      (bfm_mst_rd_ret_id     ),
    .bfm_mst_rd_req_valid  (bfm_mst_rd_req_valid ),
    .bfm_mst_rd_ready      (bfm_mst_rd_ready     ),
    .bfm_mst_rd_eop        (bfm_mst_rd_eop       ),


    .sq_fetch_cmd_val (sq_fetch_cmd_val),
    .sq_fetch_cmd_ack (sq_fetch_cmd_ack),
    .sq_fetch_cmd     (sq_fetch_cmd    ),

    .fwrq_cmd_val (fwrq_cmd_val),
    .fwrq_cmd_ack (fwrq_cmd_ack),
    .fwrq_cmd     (fwrq_cmd    ),

    .hwrq_cmd_val (hwrq_cmd_val),
    .hwrq_cmd_ack (hwrq_cmd_ack),
    .hwrq_cmd     (hwrq_cmd    ),

    .hwr_rc_val (hwr_rc_val),
    .hwr_rc_ack (hwr_rc_ack),
    .hwr_rc_cmd (hwr_rc_cmd),

    .dma_hww_descr_empty    (dma_hww_descr_empty   ),
    .dma_hww_descr_pop      (dma_hww_descr_pop     ),
    .dma_hww_descr_pop_data (dma_hww_descr_pop_data),
    .dma_hww_stat_full      (dma_hww_stat_full     ),
    .dma_hww_stat_push      (dma_hww_stat_push     ),
    .dma_hww_stat_cmd_id    (dma_hww_stat_cmd_id   ),
    .dma_hww_stat_push_data (dma_hww_stat_push_data),
    .dma_hww_buf_req        (dma_hww_buf_req       ),
    .dma_hww_buf_req_id     (dma_hww_buf_req_id    ),
    .dma_hww_buf_ack        (dma_hww_buf_ack       ),
    .dma_hww_buf_bid        (dma_hww_buf_bid       ),
    .dma_hww_buf_grp        (dma_hww_buf_grp       ),
    .dma_hww_buf_num        (dma_hww_buf_num       ),

    .hwr_fuid_req      (hwr_fuid_req     ),
    .hwr_fuid_req_info (hwr_fuid_req_info),
    .hwr_fuid_ack      (hwr_fuid_ack     ),
    .hwr_fuid_ack_info (hwr_fuid_ack_info),

    .nfc0_rls_en  (nfc0_rls_en ),
    .nfc0_rls_id  (nfc0_rls_id ),
    .nfc0_rls_grp (nfc0_rls_grp),
    .nfc0_rls_ack (nfc0_rls_ack),
    .nfc1_rls_en  (nfc1_rls_en ),
    .nfc1_rls_id  (nfc1_rls_id ),
    .nfc1_rls_grp (nfc1_rls_grp),
    .nfc1_rls_ack (nfc1_rls_ack),
    .nfc2_rls_en  (nfc2_rls_en ),
    .nfc2_rls_id  (nfc2_rls_id ),
    .nfc2_rls_grp (nfc2_rls_grp),
    .nfc2_rls_ack (nfc2_rls_ack),
    .nfc3_rls_en  (nfc3_rls_en ),
    .nfc3_rls_id  (nfc3_rls_id ),
    .nfc3_rls_grp (nfc3_rls_grp),
    .nfc3_rls_ack (nfc3_rls_ack),

    .intr_bfm_bufc_rls_err    (intr_bfm_bufc_rls_err   ),
    .intr_bfm_wmdram_rls_err  (intr_bfm_wmdram_rls_err ),
    .intr_bfm_gcdram_rls_err  (intr_bfm_gcdram_rls_err ),
    .intr_bfm_fw_mem_get_done (intr_bfm_fw_mem_get_done),
    .intr_bfm_fw_mem_rls_done (intr_bfm_fw_mem_rls_done),
    .intr_intvr_irq           (intr_intvr_irq          ),

    .rls_read_cq    (rls_read_cq   ),
    .seq_infer_en   (seq_infer_en  ),
    .seq_infer_thr  (seq_infer_thr ),
    .clear_io_depth (clear_io_depth),

    .hww_en                 (hww_en                ),
    .hwr_en                 (hwr_en                ),
    .hww_bid_list_base_addr (hww_bid_list_base_addr),
    .hww_bid_list_size      (hww_bid_list_size     ),
    .hww_rply_cq            (hww_rply_cq           ),
    .phy_sq_hostid_vec      (phy_sq_hostid_vec     ),
    .ctrl_mps_vec           (ctrl_mps_vec          ),
    .hww_max_bid            (hww_max_bid           ),

    .media_aes_secure_rst_n      (media_aes_secure_rst_n     ),
    .media_aes_cfg_we             (media_aes_cfg_we            ),
    .media_aes_cfg_idx            (media_aes_cfg_idx           ),
    .media_aes_cfg_wdata          (media_aes_cfg_wdata         ),
    .media_aes_cfg_lock           (media_aes_cfg_lock          ),
    .media_aes_cfg_ren            (media_aes_cfg_ren           ),
    .media_aes_cfg_raddr          (media_aes_cfg_raddr         ),
    .media_aes_cfg_rdata          (media_aes_cfg_rdata         ),
    .media_aes_cfg_locked         (media_aes_cfg_locked        ),
    .media_aes_cfg_parity_err     (media_aes_cfg_parity_err    ),
    .media_aes_apb_paddr          (media_aes_apb_paddr         ),
    .media_aes_apb_psel           (media_aes_apb_psel          ),
    .media_aes_apb_penable        (media_aes_apb_penable       ),
    .media_aes_apb_pwrite         (media_aes_apb_pwrite        ),
    .media_aes_apb_pwdata         (media_aes_apb_pwdata        ),
    .media_aes_apb_pprot          (media_aes_apb_pprot         ),
    .media_aes_apb_pstrb          (media_aes_apb_pstrb         ),
    .media_aes_apb_prdata         (media_aes_apb_prdata        ),
    .media_aes_apb_pready         (media_aes_apb_pready        ),
    .media_aes_apb_pslverr        (media_aes_apb_pslverr       ),
    .media_aes_cfg_parity_err_clr (media_aes_cfg_parity_err_clr),
    .media_aes_cfg_range_err      (media_aes_cfg_range_err     ),
    .media_aes_cfg_fatal          (media_aes_cfg_fatal         ),

    .ns_lba_size  (ns_lba_size ),
    .ns_meta_true (ns_meta_true),
    .ns_meta_size (ns_meta_size),
    .ns_mtelba    (ns_mtelba   ),
    .ns_pit       (ns_pit      ),
    .ns_pif       (ns_pif      ),
    .ns_pip       (ns_pip      ),
    .ns_sts       (ns_sts      ),
    .ns_lbstm     (ns_lbstm    ),
    .ns_nsen      (ns_nsen     ),
    .ns_max_nlb   (ns_max_nlb  ),
    .ns_max_lba   (ns_max_lba  ),

    .hwr_ldlink_base_addr (hwr_ldlink_base_addr),
    .hwr_uid_req_en       (hwr_uid_req_en      ),
    .hwr_itv_req_en       (hwr_itv_req_en      ),
    .hwr_rply_cq          (hwr_rply_cq         ),

    .slp_i            (slp_i           ),
    .dslp_i           (dslp_i          ),
    .sd_i             (sd_i            ),
    .dft_scan_en_i    (dft_scan_en_i   ),
    .dft_mbist_mode_i (dft_mbist_mode_i),
    .dft_scan_mode_i  (dft_scan_mode_i ),
    .uhd2prf_rtsel_i  (uhd2prf_rtsel_i ),
    .uhd2prf_wtsel_i  (uhd2prf_wtsel_i ),
    .uhd2prf_mtsel_i  (uhd2prf_mtsel_i ),
    .rtsel_i          (rtsel_i         ),
    .wtsel_i          (wtsel_i         )

);




nvmc_sq_cmd_deal nvmc_sq_cmd_deal (
    .clk   (clk  ),
    .rst_n (rst_n),

    .fwrq_cmd     (fwrq_cmd    ),
    .fwrq_cmd_val (fwrq_cmd_val),
    .fwrq_cmd_ack (fwrq_cmd_ack),

    .hwrq_cmd     (hwrq_cmd    ),
    .hwrq_cmd_val (hwrq_cmd_val),
    .hwrq_cmd_ack (hwrq_cmd_ack),

    .hwr_rc_val (hwr_rc_val),
    .hwr_rc_ack (hwr_rc_ack),
    .hwr_rc_cmd (hwr_rc_cmd),

    .sq_deal_wr_req        (sq_deal_wr_req       ),
    .sq_deal_wr_ack        (sq_deal_wr_ack       ),
    .sq_deal_wr_addr       (sq_deal_wr_addr      ),
    .sq_deal_wr_size       (sq_deal_wr_size      ),
    .sq_deal_wr_int_id      (sq_deal_wr_int_id     ),
    .sq_deal_wr_data       (sq_deal_wr_data      ),
    .sq_deal_bresp_wr_ret_id (sq_deal_bresp_wr_ret_id),
    .sq_deal_bresp_wrvalid (sq_deal_bresp_wrvalid),
    .sq_deal_bresp_wrbresp (sq_deal_bresp_wrbresp),

    .cpu_core_en       (cpu_core_en      ),
    .auto_cmd_fetch_en (auto_cmd_fetch_en),

    .io_cmd_buf_base_addr0   (io_cmd_buf_base_addr0  ),
    .io_cmd_buf_base_addr1   (io_cmd_buf_base_addr1  ),
    .io_cmd_buf_base_addr2   (io_cmd_buf_base_addr2  ),
    .io_cmd_buf_base_addr3   (io_cmd_buf_base_addr3  ),
    .io_cmd_buf_base_addr4   (io_cmd_buf_base_addr4  ),
    .io_cmd_buf_base_addr5   (io_cmd_buf_base_addr5  ),
    .io_cmd_buf_base_addr6   (io_cmd_buf_base_addr6  ),
    .io_cmd_buf_base_addr7   (io_cmd_buf_base_addr7  ),
    .wc_cmd_buf_base_addr0   (wc_cmd_buf_base_addr0  ),
    .wc_cmd_buf_base_addr1   (wc_cmd_buf_base_addr1  ),
    .wc_cmd_buf_base_addr2   (wc_cmd_buf_base_addr2  ),
    .wc_cmd_buf_base_addr3   (wc_cmd_buf_base_addr3  ),
    .wc_cmd_buf_base_addr4   (wc_cmd_buf_base_addr4  ),
    .wc_cmd_buf_base_addr5   (wc_cmd_buf_base_addr5  ),
    .wc_cmd_buf_base_addr6   (wc_cmd_buf_base_addr6  ),
    .wc_cmd_buf_base_addr7   (wc_cmd_buf_base_addr7  ),
    .cmd_admin_buf_base_addr (cmd_admin_buf_base_addr),
    .hwrq_cmd_buf_base_addr0 (hwrq_cmd_buf_base_addr0),
    .hwrq_cmd_buf_base_addr1 (hwrq_cmd_buf_base_addr1),
    .hwrq_cmd_buf_base_addr2 (hwrq_cmd_buf_base_addr2),
    .hwrq_cmd_buf_base_addr3 (hwrq_cmd_buf_base_addr3),
    .hwrq_cmd_buf_base_addr4 (hwrq_cmd_buf_base_addr4),
    .hwrq_cmd_buf_base_addr5 (hwrq_cmd_buf_base_addr5),
    .hwrq_cmd_buf_base_addr6 (hwrq_cmd_buf_base_addr6),
    .hwrq_cmd_buf_base_addr7 (hwrq_cmd_buf_base_addr7),
    .rc_cmd_buf_base_addr0   (rc_cmd_buf_base_addr0  ),
    .rc_cmd_buf_base_addr1   (rc_cmd_buf_base_addr1  ),
    .rc_cmd_buf_base_addr2   (rc_cmd_buf_base_addr2  ),
    .rc_cmd_buf_base_addr3   (rc_cmd_buf_base_addr3  ),
    .rc_cmd_buf_base_addr4   (rc_cmd_buf_base_addr4  ),
    .rc_cmd_buf_base_addr5   (rc_cmd_buf_base_addr5  ),
    .rc_cmd_buf_base_addr6   (rc_cmd_buf_base_addr6  ),
    .rc_cmd_buf_base_addr7   (rc_cmd_buf_base_addr7  ),

    .cmd_io0_head   (cmd_io0_head  ),
    .cmd_io1_head   (cmd_io1_head  ),
    .cmd_io2_head   (cmd_io2_head  ),
    .cmd_io3_head   (cmd_io3_head  ),
    .cmd_io4_head   (cmd_io4_head  ),
    .cmd_io5_head   (cmd_io5_head  ),
    .cmd_io6_head   (cmd_io6_head  ),
    .cmd_io7_head   (cmd_io7_head  ),
    .cmd_wc0_head   (cmd_wc0_head  ),
    .cmd_wc1_head   (cmd_wc1_head  ),
    .cmd_wc2_head   (cmd_wc2_head  ),
    .cmd_wc3_head   (cmd_wc3_head  ),
    .cmd_wc4_head   (cmd_wc4_head  ),
    .cmd_wc5_head   (cmd_wc5_head  ),
    .cmd_wc6_head   (cmd_wc6_head  ),
    .cmd_wc7_head   (cmd_wc7_head  ),
    .cmd_admin_head (cmd_admin_head),
    .cmd_hwrq0_head (cmd_hwrq0_head),
    .cmd_hwrq1_head (cmd_hwrq1_head),
    .cmd_hwrq2_head (cmd_hwrq2_head),
    .cmd_hwrq3_head (cmd_hwrq3_head),
    .cmd_hwrq4_head (cmd_hwrq4_head),
    .cmd_hwrq5_head (cmd_hwrq5_head),
    .cmd_hwrq6_head (cmd_hwrq6_head),
    .cmd_hwrq7_head (cmd_hwrq7_head),
    .cmd_rc0_head   (cmd_rc0_head  ),
    .cmd_rc1_head   (cmd_rc1_head  ),
    .cmd_rc2_head   (cmd_rc2_head  ),
    .cmd_rc3_head   (cmd_rc3_head  ),
    .cmd_rc4_head   (cmd_rc4_head  ),
    .cmd_rc5_head   (cmd_rc5_head  ),
    .cmd_rc6_head   (cmd_rc6_head  ),
    .cmd_rc7_head   (cmd_rc7_head  ),

    .cmd_io0_tail   (cmd_io0_tail  ),
    .cmd_io1_tail   (cmd_io1_tail  ),
    .cmd_io2_tail   (cmd_io2_tail  ),
    .cmd_io3_tail   (cmd_io3_tail  ),
    .cmd_io4_tail   (cmd_io4_tail  ),
    .cmd_io5_tail   (cmd_io5_tail  ),
    .cmd_io6_tail   (cmd_io6_tail  ),
    .cmd_io7_tail   (cmd_io7_tail  ),
    .cmd_wc0_tail   (cmd_wc0_tail  ),
    .cmd_wc1_tail   (cmd_wc1_tail  ),
    .cmd_wc2_tail   (cmd_wc2_tail  ),
    .cmd_wc3_tail   (cmd_wc3_tail  ),
    .cmd_wc4_tail   (cmd_wc4_tail  ),
    .cmd_wc5_tail   (cmd_wc5_tail  ),
    .cmd_wc6_tail   (cmd_wc6_tail  ),
    .cmd_wc7_tail   (cmd_wc7_tail  ),
    .cmd_admin_tail (cmd_admin_tail),
    .cmd_hwrq0_tail (cmd_hwrq0_tail),
    .cmd_hwrq1_tail (cmd_hwrq1_tail),
    .cmd_hwrq2_tail (cmd_hwrq2_tail),
    .cmd_hwrq3_tail (cmd_hwrq3_tail),
    .cmd_hwrq4_tail (cmd_hwrq4_tail),
    .cmd_hwrq5_tail (cmd_hwrq5_tail),
    .cmd_hwrq6_tail (cmd_hwrq6_tail),
    .cmd_hwrq7_tail (cmd_hwrq7_tail),
    .cmd_rc0_tail   (cmd_rc0_tail  ),
    .cmd_rc1_tail   (cmd_rc1_tail  ),
    .cmd_rc2_tail   (cmd_rc2_tail  ),
    .cmd_rc3_tail   (cmd_rc3_tail  ),
    .cmd_rc4_tail   (cmd_rc4_tail  ),
    .cmd_rc5_tail   (cmd_rc5_tail  ),
    .cmd_rc6_tail   (cmd_rc6_tail  ),
    .cmd_rc7_tail   (cmd_rc7_tail  ),

    .cmd_admin_full  (cmd_admin_full ),
    .cmd_admin_empty (cmd_admin_empty),

    .hwrq_cmd_buf0_full  (hwrq_cmd_buf0_full ),
    .hwrq_cmd_buf1_full  (hwrq_cmd_buf1_full ),
    .hwrq_cmd_buf2_full  (hwrq_cmd_buf2_full ),
    .hwrq_cmd_buf3_full  (hwrq_cmd_buf3_full ),
    .hwrq_cmd_buf4_full  (hwrq_cmd_buf4_full ),
    .hwrq_cmd_buf5_full  (hwrq_cmd_buf5_full ),
    .hwrq_cmd_buf6_full  (hwrq_cmd_buf6_full ),
    .hwrq_cmd_buf7_full  (hwrq_cmd_buf7_full ),
    .hwrq_cmd_buf0_empty (hwrq_cmd_buf0_empty),
    .hwrq_cmd_buf1_empty (hwrq_cmd_buf1_empty),
    .hwrq_cmd_buf2_empty (hwrq_cmd_buf2_empty),
    .hwrq_cmd_buf3_empty (hwrq_cmd_buf3_empty),
    .hwrq_cmd_buf4_empty (hwrq_cmd_buf4_empty),
    .hwrq_cmd_buf5_empty (hwrq_cmd_buf5_empty),
    .hwrq_cmd_buf6_empty (hwrq_cmd_buf6_empty),
    .hwrq_cmd_buf7_empty (hwrq_cmd_buf7_empty),
    .rc_cmd_buf0_full    (rc_cmd_buf0_full   ),
    .rc_cmd_buf1_full    (rc_cmd_buf1_full   ),
    .rc_cmd_buf2_full    (rc_cmd_buf2_full   ),
    .rc_cmd_buf3_full    (rc_cmd_buf3_full   ),
    .rc_cmd_buf4_full    (rc_cmd_buf4_full   ),
    .rc_cmd_buf5_full    (rc_cmd_buf5_full   ),
    .rc_cmd_buf6_full    (rc_cmd_buf6_full   ),
    .rc_cmd_buf7_full    (rc_cmd_buf7_full   ),
    .rc_cmd_buf0_empty   (rc_cmd_buf0_empty  ),
    .rc_cmd_buf1_empty   (rc_cmd_buf1_empty  ),
    .rc_cmd_buf2_empty   (rc_cmd_buf2_empty  ),
    .rc_cmd_buf3_empty   (rc_cmd_buf3_empty  ),
    .rc_cmd_buf4_empty   (rc_cmd_buf4_empty  ),
    .rc_cmd_buf5_empty   (rc_cmd_buf5_empty  ),
    .rc_cmd_buf6_empty   (rc_cmd_buf6_empty  ),
    .rc_cmd_buf7_empty   (rc_cmd_buf7_empty  ),

    .io_cmd_buf0_full  (io_cmd_buf0_full ),
    .io_cmd_buf1_full  (io_cmd_buf1_full ),
    .io_cmd_buf2_full  (io_cmd_buf2_full ),
    .io_cmd_buf3_full  (io_cmd_buf3_full ),
    .io_cmd_buf4_full  (io_cmd_buf4_full ),
    .io_cmd_buf5_full  (io_cmd_buf5_full ),
    .io_cmd_buf6_full  (io_cmd_buf6_full ),
    .io_cmd_buf7_full  (io_cmd_buf7_full ),
    .io_cmd_buf0_empty (io_cmd_buf0_empty),
    .io_cmd_buf1_empty (io_cmd_buf1_empty),
    .io_cmd_buf2_empty (io_cmd_buf2_empty),
    .io_cmd_buf3_empty (io_cmd_buf3_empty),
    .io_cmd_buf4_empty (io_cmd_buf4_empty),
    .io_cmd_buf5_empty (io_cmd_buf5_empty),
    .io_cmd_buf6_empty (io_cmd_buf6_empty),
    .io_cmd_buf7_empty (io_cmd_buf7_empty),

    .wc_cmd_buf0_full  (wc_cmd_buf0_full ),
    .wc_cmd_buf1_full  (wc_cmd_buf1_full ),
    .wc_cmd_buf2_full  (wc_cmd_buf2_full ),
    .wc_cmd_buf3_full  (wc_cmd_buf3_full ),
    .wc_cmd_buf4_full  (wc_cmd_buf4_full ),
    .wc_cmd_buf5_full  (wc_cmd_buf5_full ),
    .wc_cmd_buf6_full  (wc_cmd_buf6_full ),
    .wc_cmd_buf7_full  (wc_cmd_buf7_full ),
    .wc_cmd_buf0_empty (wc_cmd_buf0_empty),
    .wc_cmd_buf1_empty (wc_cmd_buf1_empty),
    .wc_cmd_buf2_empty (wc_cmd_buf2_empty),
    .wc_cmd_buf3_empty (wc_cmd_buf3_empty),
    .wc_cmd_buf4_empty (wc_cmd_buf4_empty),
    .wc_cmd_buf5_empty (wc_cmd_buf5_empty),
    .wc_cmd_buf6_empty (wc_cmd_buf6_empty),
    .wc_cmd_buf7_empty (wc_cmd_buf7_empty),

    .cmdio_buf_cmd_num   (cmdio_buf_cmd_num  ),
    .cmdwc_buf_cmd_num   (cmdwc_buf_cmd_num  ),
    .cmdadm_buf_cmd_num  (cmdadm_buf_cmd_num ),
    .cmdhwrq_buf_cmd_num (cmdhwrq_buf_cmd_num),
    .cmdrc_buf_cmd_num   (cmdrc_buf_cmd_num  ),

    .cmd_resp_intr     (cmd_resp_intr    ),
    .errcmd_proc_ready (errcmd_proc_ready)
);



endmodule
