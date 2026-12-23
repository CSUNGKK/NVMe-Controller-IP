`ifndef D_NVMC_DMA_DEF
`define D_NVMC_DMA_DEF




`define D_NVMC_DMA_DESC_FCH_IDW       11
`define D_NVMC_DMA_DATA_BUS_DW        512
`define D_NVMC_DMA_DESC_BUS_DW        256
`define D_NVMC_DMA_DESC_SRC_NUM_LOG2  3
`define D_NVMC_DMA_RBUF_SEG_NUM_LOG2  2
`define D_NVMC_DMA_WBUF_SEG_NUM_LOG2  1
`define D_NVMC_DMA_MAX_CTRL_NUM_LOG2  7
`define D_NVMC_DMA_MAX_SQ_NUM_LOG2    8



`define D_NVMC_DMA_CID_W        (`D_NVMC_DMA_DESC_FCH_IDW+2+`D_NVMC_DMA_DESC_SRC_NUM_LOG2)
`define D_NVMC_DMA_DESC_SRC_NUM (2**`D_NVMC_DMA_DESC_SRC_NUM_LOG2)


`define D_NVMC_DMA_TSEQ_CMNW (`D_NVMC_DMA_CID_W+4)

`define D_NVMC_DMA_DESC_RBUS_INTIDW     (`D_NVMC_DMA_CID_W)

`define D_NVMC_DMA_DESC_WBUS_INTIDW     2

`define D_NVMC_DMA_HOST_RBUS_INTIDW     (`D_NVMC_DMA_CID_W+3)

`define D_NVMC_DMA_HOST_WBUS_INTIDW     (`D_NVMC_DMA_CID_W+3)

`define D_NVMC_DMA_MSUB_RBUS_INTIDW     (`D_NVMC_DMA_CID_W+3)

`define D_NVMC_DMA_MSUB_WBUS_INTIDW     (`D_NVMC_DMA_CID_W+3)

`define D_NVMC_DMA_DESC_RBUS_USERW      1
`define D_NVMC_DMA_DESC_WBUS_USERW      1
`define D_NVMC_DMA_HOST_RBUS_USERW      10
`define D_NVMC_DMA_HOST_WBUS_USERW      10
`define D_NVMC_DMA_MSUB_RBUS_USERW      8
`define D_NVMC_DMA_MSUB_WBUS_USERW      8
`define D_NVMC_DMA_PRPSGL_BUS_USERW     10

`define D_NVMC_DMA_CRYP_CTRLW     14
`define D_NVMC_DMA_CRYP_CFG_IFOW  32
`define D_NVMC_DMA_PICHK_CFG_IFOW 216
`define D_NVMC_DMA_ERR_RPT1_IFOW  24
`define D_NVMC_DMA_ERR_RPT2_IFOW  (`D_NVMC_DMA_ERR_RPT1_IFOW+2)
`define D_NVMC_DMA_VCKERR_IFOW    1
`define D_NVMC_DMA_BUSERR_IFOW    0
`define D_NVMC_DMA_PIERR_IFOW     21
`define D_NVMC_DMA_HPTRERR_IFOW   25
`define D_NVMC_DMA_MPTRERR_IFOW   0
`define D_NVMC_DMA_CMPR_IFOW      3
`define D_NVMC_DMA_VCKERR_TSEQW   (`D_NVMC_DMA_VCKERR_IFOW+`D_NVMC_DMA_CID_W)
`define D_NVMC_DMA_BUSERR_TSEQW   (`D_NVMC_DMA_BUSERR_IFOW+`D_NVMC_DMA_CID_W)
`define D_NVMC_DMA_PIERR_TSEQW    (`D_NVMC_DMA_PIERR_IFOW+`D_NVMC_DMA_CID_W)
`define D_NVMC_DMA_HPTRERR_TSEQW  (`D_NVMC_DMA_HPTRERR_IFOW+`D_NVMC_DMA_CID_W)
`define D_NVMC_DMA_MPTRERR_TSEQW  (`D_NVMC_DMA_MPTRERR_IFOW+`D_NVMC_DMA_CID_W)
`define D_NVMC_DMA_ABDN_TSEQW     (`D_NVMC_DMA_CID_W)

`define D_NVMC_DMA_START_TSEQW    (`D_NVMC_DMA_CID_W+28)
`define D_NVMC_DMA_DPTR_TSEQW     (`D_NVMC_DMA_TSEQ_CMNW+70)
`define D_NVMC_DMA_SECU_TSEQW     (`D_NVMC_DMA_TSEQ_CMNW+64)
`define D_NVMC_DMA_RETN_TSEQW     (`D_NVMC_DMA_TSEQ_CMNW+64)

`define D_NVMC_DMA_ADDR_TSEQW     (`D_NVMC_DMA_TSEQ_CMNW+80)
`define D_NVMC_DMA_CRYP_TSEQW     (`D_NVMC_DMA_TSEQ_CMNW+17+`D_NVMC_DMA_CRYP_CTRLW)
`define D_NVMC_DMA_RBUF_TSEQW     (`D_NVMC_DMA_TSEQ_CMNW+57)
`define D_NVMC_DMA_WBUF_TSEQW     (`D_NVMC_DMA_TSEQ_CMNW+14)
`define D_NVMC_DMA_DONE_TSEQW     (`D_NVMC_DMA_CID_W+1)
`define D_NVMC_DMA_CMPR_TSEQW     (`D_NVMC_DMA_CID_W+`D_NVMC_DMA_CMPR_IFOW)
`define D_NVMC_DMA_CMPL_TSEQW     (`D_NVMC_DMA_CID_W+14+`D_NVMC_DMA_ERR_RPT1_IFOW)
`define D_NVMC_DMA_WDUP_TSEQW     (`D_NVMC_DMA_TSEQ_CMNW+2)
`define D_NVMC_DMA_CLR_TSEQW      (`D_NVMC_DMA_CID_W+4+2)

`define D_NVMC_DMA_ADDR_TNUM    0
`define D_NVMC_DMA_HDPTR_TNUM   4
`define D_NVMC_DMA_MDPTR_TNUM   2
`define D_NVMC_DMA_RBUF_TNUM    1
`define D_NVMC_DMA_SECU_TNUM    7
`define D_NVMC_DMA_RETN_TNUM    2

`define D_NVMC_DMA_COMNT_HEAD   4'b1000
`define D_NVMC_DMA_COMNT_CLR    4'b1001
`define D_NVMC_DMA_COMNT_WDUP   4'b1010
`define D_NVMC_DMA_DPTRT_DATAL  4'b0001
`define D_NVMC_DMA_DPTRT_DATAH  4'b0010
`define D_NVMC_DMA_DPTRT_META   4'b0011
`define D_NVMC_DMA_ADDRT_BODY   4'b0001
`define D_NVMC_DMA_SECUT_SLBA   4'b0001
`define D_NVMC_DMA_SECUT_E2EC   4'b0010
`define D_NVMC_DMA_SECUT_LBSTM  4'b0011
`define D_NVMC_DMA_SECUT_LBT    4'b0100
`define D_NVMC_DMA_SECUT_ELBT   4'b0101
`define D_NVMC_DMA_SECUT_ELBAT  4'b0110
`define D_NVMC_DMA_RETNT_BODY   4'b0001

`define D_NVMC_DMA_LOCCQ_IFOW 85
`define D_NVMC_DMA_CMNCQ_IFOW (20*8)

`define D_NVMC_DMA_CSR_WR_CTRL(x)   (12'h0+12'h20*x+12'h00)
`define D_NVMC_DMA_CSR_WR_STAT(x)   (12'h0+12'h20*x+12'h04)
`define D_NVMC_DMA_CSR_WR_ADDR_L(x) (12'h0+12'h20*x+12'h08)
`define D_NVMC_DMA_CSR_WR_ADDR_H(x) (12'h0+12'h20*x+12'h0c)
`define D_NVMC_DMA_CSR_RD_CTRL(x)   (12'h0+12'h20*x+12'h10)
`define D_NVMC_DMA_CSR_RD_STAT(x)   (12'h0+12'h20*x+12'h14)
`define D_NVMC_DMA_CSR_RD_ADDR_L(x) (12'h0+12'h20*x+12'h18)
`define D_NVMC_DMA_CSR_RD_ADDR_H(x) (12'h0+12'h20*x+12'h1c)
`define D_NVMC_DMA_CSR_BGRP0_BASE_L 12'h100
`define D_NVMC_DMA_CSR_BGRP0_BASE_H 12'h104
`define D_NVMC_DMA_CSR_BGRP1_BASE_L 12'h108
`define D_NVMC_DMA_CSR_BGRP1_BASE_H 12'h10c
`define D_NVMC_DMA_CSR_BGRP2_BASE_L 12'h110
`define D_NVMC_DMA_CSR_BGRP2_BASE_H 12'h114
`define D_NVMC_DMA_CSR_BGRP3_BASE_L 12'h118
`define D_NVMC_DMA_CSR_BGRP3_BASE_H 12'h11c
`define D_NVMC_DMA_CSR_MAX_BST_SIZE 12'h110



`ifdef D_NVMC_DMA_VZ_PARITY
`define D_NVMC_DMA_DATA_PARI_DW   (`D_NVMC_DMA_DATA_BUS_DW+(`D_NVMC_DMA_DATA_BUS_DW/8))
`else
`define D_NVMC_DMA_DATA_PARI_DW   (`D_NVMC_DMA_DATA_BUS_DW)
`endif
`define D_NVMC_DMA_DBN                (`D_NVMC_DMA_DATA_BUS_DW/8)
`define D_NVMC_DMA_RBUF_SEG_NUM       (2**`D_NVMC_DMA_RBUF_SEG_NUM_LOG2)
`define D_NVMC_DMA_WBUF_SEG_NUM       (2**`D_NVMC_DMA_WBUF_SEG_NUM_LOG2)
`define D_NVMC_DMA_BUF_SEG_DDEP_LOG2  ($clog2(4096/`D_NVMC_DMA_DBN))
`define D_NVMC_DMA_BUF_SEG_MDEP_LOG2  ($clog2(64/`D_NVMC_DMA_DBN))



`endif

`ifdef NVMC_DMA_DEF_STRUCT
`ifndef D_NVMC_DMA_CID_W
`define D_NVMC_DMA_CID_W 16
`endif


typedef struct packed {
  logic [15:0]                                                               lbatm;
  logic [15:0]                                                               lbat;
} dma_descr_dw23_t;

typedef struct packed {
  logic [15:0]                                                               copy_elbt_2;
  logic [15:0]                                                               lbt_2;
} dma_descr_dw22_t;

typedef struct packed {
  logic [31:0]                                                               copy_elbt_1;
} dma_descr_dw21_t;

typedef struct packed {
  logic [31:0]                                                               copy_elbt_0;
} dma_descr_dw20_t;

typedef struct packed {
  logic [31:0]                                                               lbt_1;
} dma_descr_dw19_t;

typedef struct packed {
  logic [31:0]                                                               lbt_0;
} dma_descr_dw18_t;

typedef struct packed {
  logic [31:0]                                                               lbstm_1;
} dma_descr_dw17_t;

typedef struct packed {
  logic [31:0]                                                               lbstm_0;
} dma_descr_dw16_t;

typedef struct packed {
  logic [31:0]                                                               h_mptr_1;
} dma_descr_dw15_t;

typedef struct packed {
  logic [31:0]                                                               h_mptr_0;
} dma_descr_dw14_t;

typedef struct packed {
  logic [15:0]                                                               copy_elbat;
  logic                                                                      stc;
  logic [6:0]                                                                sts;
  logic                                                                      copyw_pract;
  logic                                                                      mis_slba_ilbrt;
  logic [1:0]                                                                rsv4_2;
  logic [3:0]                                                                prinfo;
} dma_descr_dw13_t;

typedef struct packed {
  logic [31:0]                                                               trans_size;
} dma_descr_dw12_t;

typedef struct packed {
  logic [31:0]                                                               slba_1;
} dma_descr_dw11_t;

typedef struct packed {
  logic [31:0]                                                               slba_0;
} dma_descr_dw10_t;

typedef struct packed {
  logic [1:0]                                                                m_dptr_type;
  logic [1:0]                                                                m_cryp_type;
  logic [1:0]                                                                m_cryp_mode;
  logic [1:0]                                                                rsv24_2;
  logic [7:0]                                                                hww_idx;
  logic [7:0]                                                                m_cryp_key;
  logic                                                                      m_cryp_sm4;
  logic                                                                      m_cryp_aes;
  logic [1:0]                                                                m_buf_grp;
  logic                                                                      rsv3_1;
  logic [2:0]                                                                m_sect_ofst;
} dma_descr_dw9_t ;

typedef struct packed {
  logic [15:0]                                                               m_sect_num;
  logic [15:0]                                                               m_buf_id;
} dma_descr_dw8_t ;

typedef struct packed {
  logic [31:0]                                                               h_dptr_3;
} dma_descr_dw7_t ;

typedef struct packed {
  logic [31:0]                                                               h_dptr_2;
} dma_descr_dw6_t ;

typedef struct packed {
  logic [31:0]                                                               h_dptr_1;
} dma_descr_dw5_t ;

typedef struct packed {
  logic [31:0]                                                               h_dptr_0;
} dma_descr_dw4_t ;

typedef struct packed {
  logic [7:0]                                                                phy_cqid;
  logic [7:0]                                                                phy_sqid;
  logic [15:0]                                                               logi_sqid;
} dma_descr_dw3_t ;

typedef struct packed {
  logic [15:0]                                                               nvme_cid;
  logic [1:0]                                                                e2e_prot_fmt;
  logic [1:0]                                                                e2e_prot_type;
  logic                                                                      e2e_prot_loc;
  logic [10:0]                                                               nxt_descr_idx;
} dma_descr_dw2_t ;

typedef struct packed {
  logic [15:0]                                                               copy_elbatm;
  logic [6:0]                                                                rsv9_7;
  logic                                                                      ccsq_chk_off;
  logic [6:0]                                                                rsv1_7;
  logic                                                                      done;
} dma_descr_dw1_t ;

typedef struct packed {
  logic                                                                      rsv31_1;
  logic [6:0]                                                                ctrl_id;
  logic                                                                      copyw_pi_en;
  logic                                                                      pi_en;
  logic                                                                      mptr_sgl_true;
  logic                                                                      mptr_true;
  logic                                                                      rsv19_1;
  logic [2:0]                                                                md_size;
  logic                                                                      md_true;
  logic                                                                      sgl_true;
  logic                                                                      h_dptr_true;
  logic                                                                      trans_size_ctrl;
  logic [2:0]                                                                lbas_log2;
  logic                                                                      port_id;
  logic                                                                      gen_err_cmpl;
  logic                                                                      from_cmb;
  logic [1:0]                                                                mode;
  logic                                                                      gen_succ_cmpl;
  logic                                                                      eoc;
  logic                                                                      nxt_idx_true;
  logic                                                                      vld;
} dma_descr_dw0_t;

typedef struct packed {
  dma_descr_dw23_t  dw23;
  dma_descr_dw22_t  dw22;
  dma_descr_dw21_t  dw21;
  dma_descr_dw20_t  dw20;
  dma_descr_dw19_t  dw19;
  dma_descr_dw18_t  dw18;
  dma_descr_dw17_t  dw17;
  dma_descr_dw16_t  dw16;
  dma_descr_dw15_t  dw15;
  dma_descr_dw14_t  dw14;
  dma_descr_dw13_t  dw13;
  dma_descr_dw12_t  dw12;
  dma_descr_dw11_t  dw11;
  dma_descr_dw10_t  dw10;
  dma_descr_dw9_t   dw9;
  dma_descr_dw8_t   dw8;
  dma_descr_dw7_t   dw7;
  dma_descr_dw6_t   dw6;
  dma_descr_dw5_t   dw5;
  dma_descr_dw4_t   dw4;
  dma_descr_dw3_t   dw3;
  dma_descr_dw2_t   dw2;
  dma_descr_dw1_t   dw1;
  dma_descr_dw0_t   dw0;
} dma_descr_t;

typedef struct packed {
  logic [25:0]                                                               status;
  logic [4:0]                                                                rsv1_5;
  logic                                                                      done;
} dma_descr_retn_dw1_t ;

typedef struct packed {
  logic                                                                      rsv_a1;
  logic                                                                      opr_rdma;
  logic                                                                      port_id;
  logic [6:0]                                                                ctrl_id;
  logic [15:0]                                                               phy_cqid;
  logic [15:0]                                                               phy_sqid;
  logic [2:0]                                                                sct;
  logic [7:0]                                                                sc;
  logic [15:0]                                                               nvme_cid;
  logic [15:0]                                                               logi_sqid;
} loccq_info_t;

typedef struct packed {
  logic                                                                      port_id;
  logic [6:0]                                                                ctrl_id;
  logic [2:0]                                                                rsv_b3;
  logic                                                                      opr_rdma;
  logic                                                                      del_iocq_cmd_cmpl;
  logic                                                                      del_iosq_cmd_cmpl;
  logic                                                                      async_req_cmd_cmpl;
  logic                                                                      abort_cmd_cmpl;
  logic [15:0]                                                               phy_cqid;
  logic [15:0]                                                               phy_sqid;
  logic                                                                      is_adm_cmd;
  logic [3:0]                                                                rsv_a4;
  logic [2:0]                                                                sct;
  logic [7:0]                                                                sc;
  logic [15:0]                                                               nvme_cid;
  logic [15:0]                                                               logi_sqid;
  logic [31:0]                                                               nvme_cq_dw1;
  logic [31:0]                                                               nvme_cq_dw0;
} cmncq_info_t;

typedef struct packed {
  logic                                                                      cq_back;
  logic                                                                      cqid_disab;
  logic                                                                      sqid_disab;
} cmncq_rls_stat_t;

typedef struct packed {
  logic [16:0]                                                               rsv_a17;
  logic                                                                      hw_tw_expn;
  logic [2:0]                                                                t1_mem_id;
  logic                                                                      is_dec;
  logic                                                                      algo_sel;
  logic                                                                      key_expn;
  logic [1:0]                                                                cryp_mode;
  logic [1:0]                                                                cryp_type;
  logic [3:0]                                                                key_sel;
} cryp_cfg_info_t;

typedef struct packed {
  logic                                                                      mis_slba_ilbrt;
  logic [15:0]                                                               lba_ofst;
  logic [63:0]                                                               lbstm;
  logic [6:0]                                                                sts;
  logic [79:0]                                                               lbt;
  logic [15:0]                                                               lbatm;
  logic [15:0]                                                               lbat;
  logic                                                                      stc;
  logic                                                                      grdchk;
  logic                                                                      atchk;
  logic                                                                      rtchk;
  logic [2:0]                                                                md_size_pichk;
  logic                                                                      lba_size_pichk;
  logic                                                                      pract;
  logic [1:0]                                                                e2e_prot_type;
  logic [1:0]                                                                e2e_prot_fmt;
  logic                                                                      e2e_prot_loc;
  logic                                                                      is_nvmrd_n;
  logic                                                                      pi_en;
} pichk_cfg_info_t;




typedef struct packed {
  logic                                                                      fch_type;
  logic [`D_NVMC_DMA_DESC_SRC_NUM_LOG2-1:0]                                  fch_src;
  logic                                                                      fch_hwb;
  logic [`D_NVMC_DMA_DESC_FCH_IDW-1:0]                                       fch_snum;
} dmacid_t;

typedef struct packed {
  logic [`D_NVMC_DMA_DESC_RBUS_INTIDW-(`D_NVMC_DMA_DESC_SRC_NUM_LOG2+2)-1:0] rsv;
  logic                                                                      last_req;
  logic [`D_NVMC_DMA_DESC_SRC_NUM_LOG2-1:0]                                  fch_src;
  logic                                                                      is_nvmrd;
} descr_rbus_intid_t;

typedef struct packed {
  logic                                                                      last_lba;
  logic                                                                      lba_end;
  logic                                                                      dblk_end;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} data_wbus_intid_t;





typedef struct packed {
  logic                                                                      vld_chk_err;
  logic                                                                      ccsq_chk_off;
  logic                                                                      is_adm_cmd;
  logic [6:0]                                                                ctrl_id;
  logic [15:0]                                                               phy_sqid;
  logic [1:0]                                                                opr_mode;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} start_tseq_head_t;

typedef struct packed {
  logic                                                                      rsv_c1;
  logic [6:0]                                                                ctrl_id;
  logic                                                                      vrf_intchk_en;
  logic                                                                      vrf_xhost_ban;
  logic                                                                      mptr_sgl_true;
  logic                                                                      mptr_true;
  logic                                                                      sgl_true;
  logic                                                                      dptr_true;
  logic                                                                      rsv_b1;
  logic [2:0]                                                                md_size;
  logic                                                                      rsv_a1;
  logic [2:0]                                                                lbas_log2;
  logic                                                                      size_type;
  logic                                                                      md_true;
  logic                                                                      port_id;
  logic                                                                      from_cmb;
  logic [3:0]                                                                mps;
  logic [7:0]                                                                sgls_rdc;
  logic [31:0]                                                               num;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} dptr_tseq_head_t;

typedef struct packed {
  logic [5:0]                                                                rsv_a6;
  logic [63:0]                                                               ptr;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} dptr_tseq_datal_t;

typedef struct packed {
  logic [5:0]                                                                rsv_a6;
  logic [63:0]                                                               ptr;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} dptr_tseq_datah_t;

typedef struct packed {
  logic [5:0]                                                                rsv_a6;
  logic [63:0]                                                               ptr;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} dptr_tseq_meta_t;




typedef struct packed {
  logic [40:0]                                                               rsv_a41;
  logic                                                                      is_cmpr;
  logic                                                                      is_copy;
  logic                                                                      pract_ms_chg;
  logic                                                                      mis_slba_ilbrt;
  logic                                                                      pi_loc;
  logic [1:0]                                                                pi_fmt;
  logic [1:0]                                                                pi_type;
  logic                                                                      cryp_sm4;
  logic                                                                      cryp_aes;
  logic [1:0]                                                                cryp_type;
  logic [1:0]                                                                cryp_mode;
  logic [7:0]                                                                cryp_key;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} secu_tseq_head_t;

typedef struct packed {
  logic [63:0]                                                               slba;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} secu_tseq_slba_t;

typedef struct packed {
  logic [15:0]                                                               rsv_a16;
  logic [15:0]                                                               copy_elbatm;
  dma_descr_dw13_t  pi_dw13       ;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} secu_tseq_e2ec_t;

typedef struct packed {
  dma_descr_dw17_t  pi_dw17 ;
  dma_descr_dw16_t  pi_dw16 ;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} secu_tseq_lbstm_t;

typedef struct packed {
  dma_descr_dw19_t  pi_dw19 ;
  dma_descr_dw18_t  pi_dw18 ;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} secu_tseq_lbt_t;

typedef struct packed {
  dma_descr_dw21_t  pi_dw21 ;
  dma_descr_dw20_t  pi_dw20 ;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} secu_tseq_elbt_t;

typedef struct packed {
  dma_descr_dw23_t  pi_dw23 ;
  dma_descr_dw22_t  pi_dw22 ;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} secu_tseq_elbat_t;




typedef struct packed {
  logic                                                                      port_id;
  logic [6:0]                                                                ctrl_id;
  logic                                                                      rsv_a1;
  logic [1:0]                                                                opr_mode;
  logic                                                                      is_nvmrd;
  logic                                                                      hww_en;
  logic                                                                      descr_retn_en;
  logic                                                                      gen_err_cmpl;
  logic                                                                      gen_succ_cmpl;
  logic [7:0]                                                                phy_cqid;
  logic [7:0]                                                                phy_sqid;
  logic [15:0]                                                               logi_sqid;
  logic [15:0]                                                               nvme_cid;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} retn_tseq_head_t;

typedef struct packed {
  logic [15:0]                                                               fch_idx;
  logic [47:0]                                                               descr_addr;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} retn_tseq_body_t;





typedef struct packed {
  logic                                                                      rsv;
} vckerr_info_t;



typedef struct packed {
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} buserr_tseq_t;


typedef struct packed {
  logic                                                                      invld_pi_err;
  logic                                                                      st_tag_err;
  logic                                                                      ref_tag_err;
  logic                                                                      app_tag_err;
  logic                                                                      guard_err;
  logic [15:0]                                                               lba_ofst;
} pierr_info_t;

typedef struct packed {
  pierr_info_t  info  ;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} pierr_tseq_t;


typedef struct packed {
  logic                                                                      cmb_rds_err;
  logic                                                                      cmb_wds_err;
  logic                                                                      cmb_cdpmls_err;
  logic                                                                      cmb_cdpcils_err;
  logic                                                                      cmb_cdmmms_err;
  logic                                                                      mptr_mba_err;
  logic                                                                      mptr_sgl_data_len_overflow;
  logic                                                                      mptr_sgl_data_len_insuff_err;
  logic                                                                      mptr_sgl_seg_descr_locat_err;
  logic                                                                      mptr_sgl_last_seg_desc_err;
  logic                                                                      mptr_sgl_granul_err;
  logic                                                                      mptr_sgl_len_overlap_err;
  logic                                                                      mptr_sgl_seg_descr_len_err;
  logic                                                                      mptr_sgl_seg_descr_addr_err;
  logic                                                                      mptr_sgl_descr_type_invld;
  logic                                                                      dptr_sgl_data_len_overflow;
  logic                                                                      dptr_sgl_data_len_insuff_err;
  logic                                                                      dptr_sgl_seg_descr_locat_err;
  logic                                                                      dptr_sgl_last_seg_desc_err;
  logic                                                                      dptr_sgl_granul_err;
  logic                                                                      dptr_sgl_len_overlap_err;
  logic                                                                      dptr_sgl_seg_descr_len_err;
  logic                                                                      dptr_sgl_seg_descr_addr_err;
  logic                                                                      dptr_sgl_descr_type_invld;
  logic                                                                      prp_ofst_err;
} hptrerr_info_t;

typedef struct packed {
  vckerr_info_t info  ;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} vckerr_tseq_t;

typedef struct packed {
  hptrerr_info_t  info  ;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} hptrerr_tseq_t;




typedef struct packed {
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} mptrerr_tseq_t;


typedef struct packed {
  logic                                                                      vld_chk_err;
  logic                                                                      cmb_err;
  logic                                                                      invld_pi_err;
  logic                                                                      st_tag_err;
  logic                                                                      ref_tag_err;
  logic                                                                      app_tag_err;
  logic                                                                      guard_err;
  logic                                                                      prp_ofst_err;
  logic                                                                      mtsgl_seg_locat_err;
  logic                                                                      mtsgl_seg_granul_err;
  logic                                                                      mtsgl_dblk_len_err;
  logic                                                                      mtsgl_dblk_granul_err;
  logic                                                                      mtsgl_type_err;
  logic                                                                      sgl_seg_locat_err;
  logic                                                                      sgl_seg_granul_err;
  logic                                                                      sgl_dblk_len_err;
  logic                                                                      sgl_dblk_granul_err;
  logic                                                                      sgl_type_err;
  logic                                                                      msub_wbus_err;
  logic                                                                      msub_rbus_err;
  logic                                                                      host_wbus_err;
  logic                                                                      host_rbus_err;
  logic                                                                      cmd_cmpr_fail;
  logic                                                                      discrd_for_reset;
} err_rpt1_info_t;

typedef struct packed {
  err_rpt1_info_t rpt1_info;
  logic                                                                      descr_wbus_err;
  logic                                                                      descr_rbus_err;
} err_rpt2_info_t;





typedef struct packed {
  logic [44:0]                                                               rsv_a45;
  logic [6:0]                                                                ctrl_id;
  logic                                                                      port_id;
  logic                                                                      last_lba;
  logic                                                                      md_dix;
  logic                                                                      md_true;
  logic [1:0]                                                                blk_type;
  logic [2:0]                                                                md_size;
  logic [2:0]                                                                lbas_log2;
  logic [15:0]                                                               lba_ofst;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} addr_tseq_head_t;

typedef struct packed {
  logic [1:0]                                                                axcmb;
  logic                                                                      lba_end;
  logic [12:0]                                                               size;
  logic [63:0]                                                               addr;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} addr_tseq_body_t;


typedef struct packed {
  logic                                                                      cryp_sm4;
  logic                                                                      cryp_aes;
  logic [1:0]                                                                cryp_type;
  logic [1:0]                                                                cryp_mode;
  logic [7:0]                                                                cryp_key;
} cryp_ctrl_t;

typedef struct packed {
  cryp_ctrl_t   ctrl    ;
  logic                                                                      last_lba;
  logic [15:0]                                                               lba_ofst;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} cryp_tseq_head_t;




typedef struct packed {
  logic [8:0]                                                                meta_ofst;
  logic                                                                      meta_last;
  logic [1:0]                                                                meta_seg;
  logic                                                                      meta_vld;
  logic [12:0]                                                               udata_size;
  logic [1:0]                                                                udata_seg;
  logic                                                                      udata_vld;
  logic                                                                      is_copy;
  logic                                                                      is_cmpr;
  logic                                                                      md_dix;
  logic                                                                      md_true;
  logic                                                                      is_obit;
  logic [2:0]                                                                md_size;
  logic                                                                      last_lba;
  logic [2:0]                                                                lbas_log2;
  logic [15:0]                                                               lba_ofst;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} rbuf_tseq_head_t;




typedef struct packed {
  logic                                                                      is_copy;
  logic                                                                      is_cmpr;
  logic                                                                      rsv_a1;
  logic [2:0]                                                                umdata_seg;
  logic                                                                      md_true;
  logic [2:0]                                                                md_size;
  logic                                                                      last_lba;
  logic [2:0]                                                                lbas_log2;
  logic [3:0]                                                                seqt;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} wbuf_tseq_head_t;




typedef struct packed {
  logic                                                                      failed;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} done_tseq_head_t;


typedef struct packed {
  logic                                                                      failed;
  logic                                                                      bsrc1_done;
  logic                                                                      bsrc0_done;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} cmpr_tseq_head_t;




typedef struct packed {
  err_rpt1_info_t err_info  ;
  logic [1:0]                                                                opr_mode;
  logic                                                                      is_nvmrd;
  logic [2:0]                                                                sct;
  logic [7:0]                                                                sc;
  logic [`D_NVMC_DMA_CID_W-1:0]                                              dmacid;
} cmpl_tseq_head_t;

typedef struct packed {
  logic [1:0]                                                                opr_mode;
  logic [3:0]                                                                seqt;
  dmacid_t    dmacid;
} wdup_tseq_head_t;

typedef struct packed {
  logic                                                                      is_cmpr;
  logic                                                                      is_copy;
  logic [3:0]                                                                seqt;
  dmacid_t    dmacid;
} clr_tseq_head_t;



`endif
