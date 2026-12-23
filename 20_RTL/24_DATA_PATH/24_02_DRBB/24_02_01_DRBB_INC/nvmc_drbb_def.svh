`ifndef D_NVMC_DRBB_DEF
`define D_NVMC_DRBB_DEF


`define CTRL_NUM_LOG2         7
`define REG_BASE_ADDR         20'h8000
`define LKBASE_ADDR_L         (`REG_BASE_ADDR+'h00)
`define LKBASE_ADDR_H         (`REG_BASE_ADDR+'h04)
`define WBSTS_CTRL            (`REG_BASE_ADDR+'h08)
`define CMD_WR_BUS_ERR        (`REG_BASE_ADDR+'h0c)
`define CMD_RD_BUS_ERR        (`REG_BASE_ADDR+'h10)
`define CMD_RD_BUS_ERR_ADDR_L (`REG_BASE_ADDR+'h14)
`define CMD_RD_BUS_ERR_ADDR_H (`REG_BASE_ADDR+'h18)

`define UIDSTS_CORE0        (`REG_BASE_ADDR+'h20)
`define UIDSTS_CORE1        (`REG_BASE_ADDR+'h24)
`define UIDSTS_CLR_CORE0    (`REG_BASE_ADDR+'h28)
`define UIDSTS_CLR_CORE1    (`REG_BASE_ADDR+'h2c)

`define UIDSTS_BADDR        (`REG_BASE_ADDR+'h30)
`define UIDSTS_NUM0         (`UIDSTS_BADDR+0*'h10)
`define UIDSTS_NUM1         (`UIDSTS_BADDR+1*'h10)
`define UIDSTS_NUM2         (`UIDSTS_BADDR+2*'h10)
`define UIDSTS_NUM3         (`UIDSTS_BADDR+3*'h10)
`define UIDSTS_NUM4         (`UIDSTS_BADDR+4*'h10)
`define UIDSTS_NUM5         (`UIDSTS_BADDR+5*'h10)
`define UIDSTS_NUM6         (`UIDSTS_BADDR+6*'h10)
`define UIDSTS_NUM7         (`UIDSTS_BADDR+7*'h10)
`define UIDSTS_NUM8         (`UIDSTS_BADDR+8*'h10)
`define UIDSTS_NUM9         (`UIDSTS_BADDR+9*'h10)
`define UIDSTS_NUM10        (`UIDSTS_BADDR+10*'h10)
`define UIDSTS_NUM11        (`UIDSTS_BADDR+11*'h10)
`define UIDSTS_NUM12        (`UIDSTS_BADDR+12*'h10)
`define UIDSTS_NUM13        (`UIDSTS_BADDR+13*'h10)
`define UIDSTS_NUM14        (`UIDSTS_BADDR+14*'h10)
`define UIDSTS_NUM15        (`UIDSTS_BADDR+15*'h10)

`define WBSTS_BADDR         (`REG_BASE_ADDR+'h130)
`define WBSTS_TAIL_HEAD_0   (`WBSTS_BADDR+0*'h4)
`define WBSTS_TAIL_HEAD_1   (`WBSTS_BADDR+1*'h4)
`define WBSTS_TAIL_HEAD_2   (`WBSTS_BADDR+2*'h4)
`define WBSTS_TAIL_HEAD_3   (`WBSTS_BADDR+3*'h4)
`define WBSTS_TAIL_HEAD_4   (`WBSTS_BADDR+4*'h4)
`define WBSTS_TAIL_HEAD_5   (`WBSTS_BADDR+5*'h4)
`define WBSTS_TAIL_HEAD_6   (`WBSTS_BADDR+6*'h4)
`define WBSTS_TAIL_HEAD_7   (`WBSTS_BADDR+7*'h4)
`define WBSTS_ADDR_L_0      (`WBSTS_BADDR+'h20+0*'h8)
`define WBSTS_ADDR_H_0      (`WBSTS_BADDR+'h24+0*'h8)
`define WBSTS_ADDR_L_1      (`WBSTS_BADDR+'h20+1*'h8)
`define WBSTS_ADDR_H_1      (`WBSTS_BADDR+'h24+1*'h8)
`define WBSTS_ADDR_L_2      (`WBSTS_BADDR+'h20+2*'h8)
`define WBSTS_ADDR_H_2      (`WBSTS_BADDR+'h24+2*'h8)
`define WBSTS_ADDR_L_3      (`WBSTS_BADDR+'h20+3*'h8)
`define WBSTS_ADDR_H_3      (`WBSTS_BADDR+'h24+3*'h8)
`define WBSTS_ADDR_L_4      (`WBSTS_BADDR+'h20+4*'h8)
`define WBSTS_ADDR_H_4      (`WBSTS_BADDR+'h24+4*'h8)
`define WBSTS_ADDR_L_5      (`WBSTS_BADDR+'h20+5*'h8)
`define WBSTS_ADDR_H_5      (`WBSTS_BADDR+'h24+5*'h8)
`define WBSTS_ADDR_L_6      (`WBSTS_BADDR+'h20+6*'h8)
`define WBSTS_ADDR_H_6      (`WBSTS_BADDR+'h24+6*'h8)
`define WBSTS_ADDR_L_7      (`WBSTS_BADDR+'h20+7*'h8)
`define WBSTS_ADDR_H_7      (`WBSTS_BADDR+'h24+7*'h8)
`define DRBB_MGR             (`REG_BASE_ADDR+'h190)

`define BUF0_SEG_NUM_LOG2   1
`define BUF1_SEG_NUM_LOG2   1
`define CHN_REQID_MAX       20

`endif

`ifdef NVMC_DRBB_DEF_STRUCT
typedef struct packed {
  logic [00:00]                          rtry_lst;
  logic [21:00]                          link_info;
  logic [07:00]                          req_nlb;
  logic [01:00]                          chn_id;
} drbb_be_req_info_s;

typedef struct packed {
  logic [00:00]                          rtry_lst;
  logic [21:00]                          link_info;
  logic [07:00]                          req_nlb;
} drbb_be_req_info_s0;

typedef struct packed {
  logic [01:00]                          be_err_sts;
  logic [02:00]                          din_nlb;
  logic [01:00]                          din_chid;
  logic [`BUF0_SEG_NUM_LOG2-1:0]         seg_num;
} buf0_seg_rsv_queue_s;

typedef struct packed {
  logic [`BUF1_SEG_NUM_LOG2-1:00]        seg_num;
  logic [$clog2(`CHN_REQID_MAX)-1:00]    req_id;
  logic [00:00]                          req_id_err;
  logic [00:00]                          strip_mode;
  logic [03:00]                          dpkg_nlb;
  logic [06:00]                          ctrl_id;
  logic [00:00]                          port_id;
  logic [00:00]                          md_ptr_true;
  logic [00:00]                          md_tr_mode;
  logic [00:00]                          lba_tr_mode;
  logic [02:00]                          md_size;
  logic [00:00]                          lba_size;
  logic [10:00]                          uid;
  logic [03:00]                          chid;
} buf1_seg_rsv_queue_s;

typedef struct packed {
  logic [00:00]                          fst_lba;
  logic [00:00]                          rtry_lst;
  logic [08:00]                          req_nlb;
  logic [00:00]                          req_id_err;
  logic [00:00]                          uid_err;
  logic [03:00]                          dpkg_nlb;
  logic [10:00]                          uid;
  logic [$clog2(`CHN_REQID_MAX)-1:00]    req_id;
  logic [03:00]                          chid;
} buf1_rsv_keyid_queue_s;


typedef struct packed {
  logic [02:00]                          link_type;
  logic [00:00]                          rsv1;
  logic [01:00]                          dec_mode;
  logic [01:00]                          dec_type;
  logic [07:00]                          key_id;
  logic [00:00]                          sm4_sel;
  logic [01:00]                          rsv0;
  logic [11:00]                          lba_ofs;
  logic [00:00]                          pi_en;
} ctrl_link_dw0;

 typedef struct packed {
  logic [06:00]                          ctrl_id;
  logic [00:00]                          port_id;
  logic [00:00]                          rsv1;
  logic [02:00]                          md_size;
  logic [00:00]                          md_tr_mode;
  logic [00:00]                          lba_size;
  logic [00:00]                          lba_tr_mode;
  logic [00:00]                          md_ptr_true;
  logic [04:00]                          rsv0;
  logic [10:00]                          uid;
} ctrl_link_dw1;

typedef struct packed {
  logic [31:0]                           slba_l;
} ctrl_link_dw2;

typedef struct packed {
  logic [31:0]                           slba_h;
} ctrl_link_dw3;

typedef struct packed {
  logic [02:00]                          link_type;
  logic [23:00]                          rsv;
  logic [00:00]                          ivld_pi_err_pchk;
  logic [00:00]                          e2e_pt_loc;
  logic [01:00]                          e2e_pt_fmt;
  logic [00:00]                          pract;
} pi_link_f_dw0;

typedef struct packed {
  logic [31:0]                           lbstm_l;
} pi_link_f_dw1;

typedef struct packed {
  logic [31:0]                           lbstm_h;
} pi_link_f_dw2;

typedef struct packed {
  logic [31:0]                           rsv;
} pi_link_f_dw3;

typedef struct packed {
  logic [02:00]                          link_type;
  logic [01:00]                          e2e_pt_type;
  logic [00:00]                          stc;
  logic [00:00]                          grdchk;
  logic [00:00]                          atchk;
  logic [00:00]                          rtchk;
  logic [06:00]                          sts;
  logic [15:00]                          lbst_lbrt_l2;
} pi_link_s_dw0;

typedef struct packed {
  logic [31:00]                          lbst_lbrt_l0;
} pi_link_s_dw1;

typedef struct packed {
  logic [31:00]                          lbst_lbrt_l1;
} pi_link_s_dw2;

typedef struct packed {
  logic [15:00]                          app_tag_mask;
  logic [15:00]                          app_tag;
} pi_link_s_dw3;

typedef struct packed {
  logic [02:00]                          link_type;
  logic [28-1-$clog2(`CHN_REQID_MAX):00] rsv;
  logic [$clog2(`CHN_REQID_MAX)-1:00]    req_id;
  logic [00:00]                          is_last;
} data_link_dw0;

typedef struct packed {
  logic [31:00]                          trans_size;
} data_link_dw1;

typedef struct packed {
  logic [31:00]                          addr_l;
} data_link_dw2;

typedef struct packed {
  logic [31:00]                          addr_h;
} data_link_dw3;

typedef struct packed {
  ctrl_link_dw3 dw3;
  ctrl_link_dw2 dw2;
  ctrl_link_dw1 dw1;
  ctrl_link_dw0 dw0;
} ctrl_link_s;

typedef struct packed {
  pi_link_f_dw3 dw3;
  pi_link_f_dw2 dw2;
  pi_link_f_dw1 dw1;
  pi_link_f_dw0 dw0;
} pi_link_f_s;

typedef struct packed {
  pi_link_s_dw3 dw3;
  pi_link_s_dw2 dw2;
  pi_link_s_dw1 dw1;
  pi_link_s_dw0 dw0;
} pi_link_s_s;

typedef struct packed {
  data_link_dw3 dw3;
  data_link_dw2 dw2;
  data_link_dw1 dw1;
  data_link_dw0 dw0;
} data_link_s;

typedef struct packed {
  logic [16:00]                          rsv;
  logic [01:00]                          psdt;
  logic [00:00]                          port_id;
  logic [06:00]                          ctrl_id;
  logic [00:00]                          md_ptr_true;
  logic [02:00]                          md_size;
  logic [00:00]                          lba_size;
} hlink_dw0_s;

typedef struct packed {
  logic [15:00]                          lbatm;
  logic [15:00]                          lbat;
} hlink_dw1_s;

typedef struct packed {
  logic [31:00]                          lbst_lbrt_l0;
} hlink_dw2_s;

typedef struct packed {
  logic [31:00]                          lbst_lbrt_l1;
} hlink_dw3_s;

typedef struct packed {
  logic [14:00]                          rsv;
  logic [00:00]                          stc;
  logic [15:00]                          lbst_lbrt_l2;
} hlink_dw4_s;

typedef struct packed {
  logic [31:00]                          lbstm_l;
} hlink_dw5_s;

typedef struct packed {
  logic [31:00]                          lbstm_h;
} hlink_dw6_s;

typedef struct packed {
  logic [00:00]                          pract;
  logic [00:00]                          grdchk;
  logic [00:00]                          atchk;
  logic [00:00]                          rtchk;
} prinfo_s;

typedef struct packed {
  logic [05:00]                          rsv;
  logic [00:00]                          sm4_sel;
  logic [03:00]                          key_id;
  logic [01:00]                          dec_type;
  logic [01:00]                          dec_mode;
  logic [00:00]                          ivld_pi_err_pchk;
  logic [01:00]                          e2e_pt_fmt;
  logic [01:00]                          e2e_pt_type;
  logic [00:00]                          e2e_pt_loc;
  prinfo_s      prinfo;
  logic [06:00]                          sts;
} hlink_dw7_s;

typedef struct packed {
  logic [31:00]                          slba_l;
} hlink_dw8_s;

typedef struct packed {
  logic [31:00]                          slba_h;
} hlink_dw9_s;

typedef struct packed {
  logic [31:00]                          dptr_l0;
} hlink_dw10_s;

typedef struct packed {
  logic [31:00]                          dptr_l1;
} hlink_dw11_s;

typedef struct packed {
  logic [31:00]                          dptr_l2;
} hlink_dw12_s;

typedef struct packed {
  logic [31:00]                          dptr_l3;
} hlink_dw13_s;

typedef struct packed {
  logic [31:00]                          mptr_l;
} hlink_dw14_s;

typedef struct packed {
  logic [31:00]                          mptr_h;
} hlink_dw15_s;

typedef struct packed {
  hlink_dw15_s dw15;
  hlink_dw14_s dw14;
  hlink_dw13_s dw13;
  hlink_dw12_s dw12;
  hlink_dw11_s dw11;
  hlink_dw10_s dw10;
  hlink_dw9_s  dw9;
  hlink_dw8_s  dw8;
  hlink_dw7_s  dw7;
  hlink_dw6_s  dw6;
  hlink_dw5_s  dw5;
  hlink_dw4_s  dw4;
  hlink_dw3_s  dw3;
  hlink_dw2_s  dw2;
  hlink_dw1_s  dw1;
  hlink_dw0_s  dw0;
} hlink_s;

typedef struct packed {
  hlink_dw7_s  dw6;
  hlink_dw6_s  dw5;
  hlink_dw5_s  dw4;
  hlink_dw4_s  dw3;
  hlink_dw3_s  dw2;
  hlink_dw2_s  dw1;
  hlink_dw1_s  dw0;
} hlink_pi_s;


typedef struct packed {
  logic [00:00]                          b1_sram_err;
  logic [00:00]                          b0_sram_err;
  logic [00:00]                          ctrlen_err;
  logic [00:00]                          amst_h_err;
  logic [00:00]                          amst_cmb_err;
  logic [00:00]                          stg_chk_err;
  logic [00:00]                          ref_chk_err;
  logic [00:00]                          app_chk_err;
  logic [00:00]                          guard_chk_err;
  logic [00:00]                          invalid_pi_err;
  logic [00:00]                          be_sram_err;
  logic [00:00]                          dec_crc_err;
} uid_sts_s;

typedef struct packed {
  logic [00:00]                          sram_err;
  logic [00:00]                          ctrlen_err;
  logic [00:00]                          amst_h_err;
  logic [00:00]                          amst_cmb_err;
  logic [00:00]                          stg_chk_err;
  logic [00:00]                          ref_chk_err;
  logic [00:00]                          app_chk_err;
  logic [00:00]                          guard_chk_err;
  logic [00:00]                          invalid_pi_err;
  logic [00:00]                          be_sram_err;
  logic [00:00]                          dec_crc_err;
} uid_wbsts_l0_s;

typedef struct packed {
  uid_wbsts_l0_s uid_wbsts_l0;
  logic [00:00]                          hwcfg_vld;
} uid_wbsts_s;

typedef struct packed {
  logic [15:00]                          hnlb;
  logic [01:00]                          rsv2;
  logic [02:00]                          core_id;
  logic [00:00]                          cfg_vld;
  logic [00:00]                          upd_cq;
  logic [00:00]                          port_id;
  logic [00:00]                          rsv1;
  logic [06:00]                          ctrl_id;
  logic [15:00]                          phys_sqid;
  logic [15:00]                          phys_cqid;
  logic [15:00]                          cmd_id;
  logic [15:00]                          ctrl_sqid;
} uid_cfg_info_s;

typedef struct packed {
  uid_wbsts_s    uid_wbsts;
  uid_cfg_info_s uid_cfg_info;
} uid_info_s;

typedef struct packed {
  logic [10:00]                          uid;
  logic [02:00]                          core_id;
  uid_wbsts_l0_s wbsts;
} pend_fifo_s;

typedef struct packed {
  logic [02:00]                          cq_sts;
  logic [10:00]                          uid;
  logic [02:00]                          core_id;
  uid_wbsts_l0_s wbsts;
} wbsts_fifo_s;

typedef struct packed {
  logic [10:00]                          uid;
  uid_info_s uid_info;
} wbuid_fifo_s;

typedef struct packed {
  logic [00:00]                          port_id;
  logic [00:00]                          rsv;
  logic [06:00]                          ctrl_id;
  logic [15:00]                          phys_cqid;
  logic [15:00]                          phys_sqid;
  logic [15:00]                          cmd_id;
  logic [15:00]                          ctrl_sqid;
} wbcq_uidinfo_s;

typedef struct packed{
  logic [10:0]                           uid;
  logic [8:0]                            len;
}cq_req_info_s;

typedef struct packed {
  logic [00:00]                          updcq;
  logic [15:00]                          cfg_len;
  logic [10:00]                          uid;
} cfg_uid_prtinfo_s;

typedef struct packed {
  logic [00:00]                          port_id;
  logic [06:00]                          ctrl_id;
  logic [02:00]                          rsv;
  logic [00:00]                          is_read_cmd;
  logic [00:00]                          del_iocq_cmd_cmpl;
  logic [00:00]                          del_iosq_cmd_cmpl;
  logic [00:00]                          async_req_cmd_cmpl;
  logic [00:00]                          abort_cmd_cmpl;
  logic [15:00]                          phys_cqid;
  logic [15:00]                          phys_sqid;
  logic [00:00]                          is_admin_cmd;
  logic [00:00]                          cq_dw3_donot_try;
  logic [00:00]                          cq_dw3_more;
  logic [01:00]                          cq_dw3_crd;
  logic [02:00]                          cq_dw3_stc_type;
  logic [07:00]                          cq_dw3_stc;
  logic [15:00]                          cmd_id;
  logic [15:00]                          ctrl_sqid;
  logic [31:00]                          cq_dw1;
  logic [31:00]                          cq_dw0;
} drbb_cq_info_s;

typedef struct packed {
  logic [00:00]                          invalid_pi_err;
  logic [00:00]                          stg_chk_err;
  logic [00:00]                          ref_chk_err;
  logic [00:00]                          app_chk_err;
  logic [00:00]                          guard_chk_err;
} pichk_err_s;

typedef struct packed {
  pichk_err_s pichk_sts;
  logic [10:00]                          uid;
} pichk_err_fifo_s;


typedef struct packed {
  logic [0:0]                            ivld_pi_err_pchk;
  logic [15:0]                           lba_ofs;
  logic [63:0]                           lbstm;
  logic [6:0]                            sts;
  logic [79:0]                           lbst_lbrt;
  logic [15:0]                           app_tag_mask;
  logic [15:0]                           app_tag;
  logic [0:0]                            stc;
  logic [0:0]                            grdchk;
  logic [0:0]                            atchk;
  logic [0:0]                            rtchk;
  logic [2:0]                            md_size;
  logic [0:0]                            lba_size;
  logic [0:0]                            pract;
  logic [1:0]                            e2e_pt_type;
  logic [1:0]                            e2e_pt_fmt;
  logic [0:0]                            e2e_pt_loc;
  logic [0:0]                            e2e_wrt;
  logic [0:0]                            pi_en;
} pi_info_s;

`endif
