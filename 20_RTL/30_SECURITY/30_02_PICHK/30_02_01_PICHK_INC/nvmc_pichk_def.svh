`ifndef D_NVMC_PI_DEFINE
`define D_NVMC_PI_DEFINE


typedef struct packed {
  bit [0:0]  invalid_pi_err_fww;
  bit [15:0] lba_ofs;
  bit [63:0] lbstm;
  bit [6:0]  sts;
  bit [79:0] lbst_lbrt;
  bit [15:0] app_tag_mask;
  bit [15:0] app_tag;
  bit [0:0]  stg_tag_chk;
  bit [0:0]  guard_chk;
  bit [0:0]  app_tag_chk;
  bit [0:0]  ref_tag_chk;
  bit [2:0]  meta_size;
  bit [0:0]  lba_size;
  bit [0:0]  pract;
  bit [1:0]  e2e_prot_type;
  bit [1:0]  e2e_prot_format;
  bit [0:0]  e2e_prot_loc;
  bit [0:0]  e2e_write;
  bit [0:0]  pi_en;
} pi_info_s;


`endif
