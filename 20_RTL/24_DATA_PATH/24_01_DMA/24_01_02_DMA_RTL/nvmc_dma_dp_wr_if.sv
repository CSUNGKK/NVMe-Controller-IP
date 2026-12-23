`include "nvmc_dma_def.svh"

module nvmc_dma_dp_wr_if #(
  parameter ADDR_TSEQ_DEP = 16,
  parameter ADDR_TSEQW    = `D_NVMC_DMA_ADDR_TSEQW,
  parameter IBUF_TSEQ_DEP = 8,
  parameter IBUF_TSEQW    = `D_NVMC_DMA_WBUF_TSEQW,
  parameter DONE_TSEQW    = `D_NVMC_DMA_DONE_TSEQW,
  parameter BUSERR_TSEQW  = `D_NVMC_DMA_BUSERR_TSEQW,
  parameter ABDN_TSEQW    = `D_NVMC_DMA_ABDN_TSEQW,
  parameter CID_W         = `D_NVMC_DMA_CID_W,
  parameter INTIDW        = `D_NVMC_DMA_HOST_WBUS_INTIDW,
  parameter USERW         = `D_NVMC_DMA_HOST_WBUS_USERW,
  parameter DATAW         = `D_NVMC_DMA_DATA_BUS_DW,
  parameter SEG_NUM_LOG2  = `D_NVMC_DMA_WBUF_SEG_NUM_LOG2,
  parameter SEG_DDEP_LOG2 = `D_NVMC_DMA_BUF_SEG_DDEP_LOG2,
  parameter WR_HOST_MODE  = 1
)(
  output logic [63:0]              amst_wr_addr,
  output logic [12:0]              amst_wr_size,
  output logic [INTIDW-1:0]        amst_wr_intid,
  output logic [USERW-1:0]         amst_wr_wuser,
  output logic [DATAW-1:0]         amst_wr_data,
  output logic [DATAW/8-1:0]       amst_wr_parity,
  output logic                     amst_wr_req,
  input                            amst_wr_ack,
  input        [INTIDW-1:0]        amst_wr_bretid,
  input        [1:0]               amst_wr_bresp,
  input                            amst_wr_bvalid,
  output logic                     amst_wr_bready,
  output logic                     pop_arb_req,
  input                            pop_arb_ack,
  output logic [SEG_NUM_LOG2-1:0]  pop_seg,
  output logic [SEG_DDEP_LOG2:0]   pop_ptr,
  output logic                     pop_en,
  input        [DATAW-1:0]         pop_data,
  input        [DATAW/8-1:0]       pop_parity,
  input        [1:0]               pop_eccsts,
  input                            pop_dvld,
  output logic                     pop_ord_sel,
  input                            pop_ord_empty,
  output logic [SEG_NUM_LOG2-1:0]  seg_rls_idx,
  output logic                     seg_rls_en,
  output logic                     addr_tseq_full,
  input        [ADDR_TSEQW-1:0]    addr_tseq_din,
  input  logic                     addr_tseq_push,
  output logic                     ibuf_tseq_full,
  input        [IBUF_TSEQW-1:0]    ibuf_tseq_din,
  input                            ibuf_tseq_push,
  input                            done_tseq_full,
  output logic [DONE_TSEQW-1:0]    done_tseq_din,
  output logic                     done_tseq_push,
  input                            buserr_tseq_full,
  output logic [BUSERR_TSEQW-1:0]  buserr_tseq_din,
  output logic                     buserr_tseq_push,
  input                            bfecc_tseq_full,
  output logic [CID_W-1:0]         bfecc_tseq_din,
  output logic                     bfecc_tseq_push,
  input                            xmecc_tseq_full,
  output logic [CID_W-1:0]         xmecc_tseq_din,
  output logic                     xmecc_tseq_push,
  output logic                     abdn_tseq_full,
  input        [ABDN_TSEQW-1:0]    abdn_tseq_din,
  input                            abdn_tseq_push,
  output logic [SEG_DDEP_LOG2-1:0] dixmt_sram_waddr,
  output logic [DATAW-1:0]         dixmt_sram_wdata,
  output logic [DATAW/8-1:0]       dixmt_sram_wparity,
  output logic                     dixmt_sram_we,
  output logic [SEG_DDEP_LOG2-1:0] dixmt_sram_raddr,
  output logic                     dixmt_sram_re,
  input        [DATAW-1:0]         dixmt_sram_rdata,
  input        [DATAW/8-1:0]       dixmt_sram_rparity,
  input        [1:0]               dixmt_sram_ecc_error,
  input                            flow_tseq_suspd,
  input        [2:0]               scfg_max_burst_size,
  input                            clk,
  input                            rst_n
);

  localparam       DATA_BN           = (DATAW/8);
  localparam       ADDR_LSB          = $clog2(DATA_BN);
  localparam       MAX_BUS_OTSD_LOG2 = 3;
  `define NVMC_DMA_DEF_STRUCT
`include "nvmc_dma_def.svh"
`undef NVMC_DMA_DEF_STRUCT


  localparam       QLB_IFOW          = SEG_NUM_LOG2+CID_W+27;
  typedef struct packed {
    logic [SEG_NUM_LOG2-1:0] seg_idx;
    logic [CID_W-1:0]        dmacid;
    logic                    last_lba;
    logic [1:0]              blk_type;
    logic                    md_true;
    logic [2:0]              md_size;
    logic                    md_dix;
    logic [2:0]              lbas_log2;
    logic [15:0]             lba_ofst;
  } qlb_info_t;

  localparam       ALGNR_SDBDW       = 12+INTIDW+64;
  typedef struct packed {
    logic                    port_id;
    logic [6:0]              ctrl_id;
    logic                    rw_pmr;
    logic                    rw_cmb;
    logic [1:0]              blk_type;
    data_wbus_intid_t   bus_intid ;
    logic [63:0]             bus_addr;
  } algnr_sdbd_t;
  localparam [1:0] BLK_TYPE_META     = 2'b10;

  localparam       BST_IFOW          = ALGNR_SDBDW+2+ADDR_LSB+13;
  typedef struct packed {
    algnr_sdbd_t          sideband  ;
    logic                    is_last;
    logic                    fst_lba;
    logic [ADDR_LSB-1:0]     addr;
    logic [12:0]             byte_num;
  } bst_req_t;


  enum logic [2:0] {
    S_REQ_IDLE        ,
    S_REQ_SPACE_CFG   ,
    S_REQ_BST_SPLIT   ,
    S_REQ_IBUF_CFG    ,
    S_REQ_BST_JOBS    ,
    S_REQ_BST_TRANS   ,
    S_REQ_BST_DONE
  } req_cur_state, req_nxt_state;
  logic [CID_W-1:0]             cur_ongo_dmacid;

  data_wbus_intid_t amst_wr_bretid_s;
  done_tseq_head_t  done_tseq_din_s;
  buserr_tseq_t     buserr_tseq_din_s;

  logic                         expr_ibuf_tseq_inatv;
  logic                         expr_ibuf_tseq_isclr;
  logic                         expr_ibuf_tseq_iswdup;
  logic [IBUF_TSEQW-1:0]        expr_ibuf_tseq_data;
  logic                         expr_ibuf_tseq_vld;
  logic                         expr_ibuf_tseq_rdy;
  logic                         actv_ibuf_tseq_vld;
  logic                         expr_ibuf_tseq_rdy_nxt;
  wbuf_tseq_head_t          expr_ibuf_tseq_head   ;
  logic                         expr_ibuf_tseq_wdup_hit;
  logic                         expr_addr_tseq_isclr;
  logic                         expr_addr_tseq_iswdup;
  logic [ADDR_TSEQW-1:0]        expr_addr_tseq_data;
  logic                         expr_addr_tseq_vld;
  logic                         expr_addr_tseq_rdy;
  logic                         actv_addr_tseq_rdy;
  logic                         inatv_addr_tseq_rdy;
  logic                         actv_addr_tseq_vld;
  logic                         actv_addr_tseq_rdy_nxt;
  addr_tseq_head_t          expr_addr_tseq_head   ;
  addr_tseq_body_t          expr_addr_tseq_body   ;

  logic                         pop_seg_dtct;
  logic                         pop_arb_req_nxt;
  logic                         pop_ord_cnfm;
  logic                         pop_ord_cnfm_nxt;
  logic                         pop_ord_sel_nxt;
  logic [SEG_NUM_LOG2-1:0]      pop_seg_nxt;
  logic                         pop_ecc_failed;
  logic                         seg_rls_en_nxt;

  addr_tseq_head_t  req_addr_head     ;
  addr_tseq_head_t  req_addr_head_nxt ;
  logic                         req_head_ok;
  logic                         req_head_ok_nxt;
  logic                         req_space_ok;
  logic                         req_space_ok_nxt;
  logic                         req_is_qlb_end;
  logic                         req_is_qlb_end_nxt;
  logic [1:0]                   req_blk_type;
  logic [1:0]                   req_blk_type_nxt;
  logic [1:0]                   req_addr_axcmb;
  logic [1:0]                   req_addr_axcmb_nxt;
  logic                         req_mtdata_blk;
  logic                         req_mtdata_blk_nxt;
  logic                         req_cmd_epilog;
  logic                         req_cmd_epilog_nxt;
  logic [CID_W-1:0]             req_ibuf_dmacid;

  logic                         inatv_flow_ongo;
  logic                         inatv_flow_set;
  logic                         inatv_flow_set0;
  logic                         inatv_flow_set1;
  logic                         inatv_flow_fade;
  logic                         inatv_flow_fade_nxt;
  logic [CID_W-1:0]             inatv_flow_dmacid;
  logic                         inatv_ibuf_mismch;
  logic                         inatv_addr_mismch;
  logic                         inatv_addr_clring;
  logic                         req_addr_obit;
  logic                         req_addr_obit_nxt;

  logic [63:0]                  ibnd_start_addr;
  logic [63:0]                  ibnd_start_addr_nxt;
  logic [16:0]                  ibnd_total_size;
  logic [16:0]                  ibnd_total_size_nxt;
  logic                         ibnd_vld;
  logic                         ibnd_vld_nxt;
  logic                         ibnd_rdy;
  logic [3:0]                   obnd_rslt_vld;
  logic                         obnd_rslt_done;
  logic                         obnd_rslt_rdy;
  logic                         obnd_rslt_rdy_nxt;
  logic [12:0]                  obnd_first_burst_size;
  logic [9:0]                   obnd_mid_burst_len;
  logic [12:0]                  obnd_last_burst_size;
  logic [63:0]                  obnd_mid_burst_addr;
  logic [63:0]                  obnd_last_burst_addr;
  logic [63:0]                  obnd_total_end_addr;
  logic [3:0]                   bst_stage;
  logic [3:0]                   bst_stage_nxt;
  logic                         bst_stage_is_blk_end;
  logic [12:0]                  bst_stage_burst_size;
  logic [63:0]                  bst_stage_burst_addr;
  logic [9:0]                   bst_stage_burst_num;
  logic [9:0]                   bst_stage_burst_cnt;
  logic [10:0]                  bst_stage_burst_cnt_nxt;
  logic [10:0]                  bst_stage_burst_cnt_a1;
  logic [64:0]                  bst_mid_burst_addr;
  logic [12:0]                  bst_max_burst_size_r;
  logic                         bst_qlb_bsrc_free;

  logic                         bst_req_push;
  logic                         bst_req_push_nxt;
  logic                         bst_req_pop;
  logic                         bst_req_full;
  logic                         bst_req_empty;
  bst_req_t     bst_req_din     ;
  bst_req_t     bst_req_din_nxt ;
  bst_req_t     bst_req_dout    ;
  logic                         bst_req_cngs_vld;
  bst_req_t     bst_req_cngs_din;
  logic                         bst_req_full_fnl;
  logic                         bst_req_push_fnl;
  bst_req_t     bst_req_din_fnl ;

  logic                         job_push;
  logic                         job_full;
  logic [12:0]                  job_byte_num;
  logic [ADDR_LSB-1:0]          job_addr;
  algnr_sdbd_t          job_sideband    ;
  logic                         job_last;
  logic                         job_flush;
  logic                         job_empty;
  logic                         job_idle;

  logic                         algn_din_empty;
  logic                         algn_din_pop;
  logic                         algn_din_vld;
  logic [DATAW-1:0]             algn_din_data;
  logic [DATA_BN-1:0]           algn_din_parity;
  logic                         ualgn_dout_vld;
  logic                         ualgn_dout_rdy;
  logic [DATAW-1:0]             ualgn_dout_data;
  logic [DATA_BN-1:0]           ualgn_dout_parity;
  algnr_sdbd_t          ualgn_dout_sideband ;
  logic                         ualgn_dout_last;
  logic [12:0]                  ualgn_dout_job_size;

  logic                         bus_otsd_full;
  logic                         bus_otsd_empty;
  logic                         bus_otsd_push;
  logic                         bus_otsd_pop;
  logic [MAX_BUS_OTSD_LOG2-1:0] bus_otsd_cnt;
  logic [9:0]                   bus_wr_wuser;

  logic                         buserr_tseq_push_req;
  logic                         bus_done_tseq_push;
  logic                         bus_done_tseq_push_nxt;
  logic                         wdup_done_tseq_req;
  logic [CID_W-1:0]             wdup_done_tseq_dmacid;




  always_ff @(posedge clk or negedge rst_n) begin: FSM_CUR_BLK
    if(!rst_n) begin
      req_cur_state       <= S_REQ_IDLE;
      expr_ibuf_tseq_rdy  <= 1'b0;
      actv_addr_tseq_rdy  <= 1'b0;
      pop_arb_req         <= 1'b0;
      pop_ord_sel         <= 1'b0;
      pop_ord_cnfm        <= 1'b0;
      pop_seg             <= {SEG_NUM_LOG2{1'b0}};
      seg_rls_en          <= 1'b0;
      req_head_ok         <= 1'b0;
      req_addr_head       <= {ADDR_TSEQW{1'b0}};
      req_space_ok        <= 1'b0;
      req_blk_type        <= 2'h0;
      req_addr_axcmb      <= 2'h0;
      req_is_qlb_end      <= 1'b0;
      req_addr_obit       <= 1'b0;
      req_mtdata_blk      <= 1'b0;
      req_cmd_epilog      <= 1'b0;
      ibnd_start_addr     <= 64'h0;
      ibnd_total_size     <= 17'h0;
      ibnd_vld            <= 1'b0;
      obnd_rslt_rdy       <= 1'b0;
      bst_stage           <= 4'h0;
      bst_stage_burst_cnt <= 10'h0;
      bst_req_push        <= 1'b0;
      bst_req_din         <= {BST_IFOW{1'b0}};
      inatv_flow_fade     <= 1'b0;
    end else begin
      req_cur_state       <= req_nxt_state;
      expr_ibuf_tseq_rdy  <= expr_ibuf_tseq_rdy_nxt;
      actv_addr_tseq_rdy  <= actv_addr_tseq_rdy_nxt;
      pop_arb_req         <= pop_arb_req_nxt;
      pop_ord_sel         <= pop_ord_sel_nxt;
      pop_ord_cnfm        <= pop_ord_cnfm_nxt;
      pop_seg             <= pop_seg_nxt;
      seg_rls_en          <= seg_rls_en_nxt;
      req_head_ok         <= req_head_ok_nxt;
      req_addr_head       <= req_addr_head_nxt;
      req_space_ok        <= req_space_ok_nxt;
      req_blk_type        <= req_blk_type_nxt;
      req_addr_axcmb      <= req_addr_axcmb_nxt;
      req_is_qlb_end      <= req_is_qlb_end_nxt;
      req_addr_obit       <= req_addr_obit_nxt;
      req_mtdata_blk      <= req_mtdata_blk_nxt;
      req_cmd_epilog      <= req_cmd_epilog_nxt;
      ibnd_start_addr     <= ibnd_start_addr_nxt;
      ibnd_total_size     <= ibnd_total_size_nxt;
      ibnd_vld            <= ibnd_vld_nxt;
      obnd_rslt_rdy       <= obnd_rslt_rdy_nxt;
      bst_stage           <= bst_stage_nxt;
      bst_stage_burst_cnt <= bst_stage_burst_cnt_nxt[9:0];
      bst_req_push        <= bst_req_push_nxt;
      bst_req_din         <= bst_req_din_nxt;
      inatv_flow_fade     <= inatv_flow_fade_nxt;
    end
  end

  always_comb begin: FSM_NXT_BLK
    req_nxt_state           = req_cur_state;
    actv_addr_tseq_rdy_nxt  = 1'b0;
    expr_ibuf_tseq_rdy_nxt  = 1'b0;
    pop_arb_req_nxt         = pop_arb_req;
    pop_ord_sel_nxt         = 1'b0;
    pop_ord_cnfm_nxt        = pop_ord_cnfm;
    pop_seg_nxt             = pop_seg;
    seg_rls_en_nxt          = 1'b0;
    req_head_ok_nxt         = req_head_ok;
    req_addr_head_nxt       = req_addr_head;
    req_space_ok_nxt        = req_space_ok;
    req_blk_type_nxt        = req_blk_type;
    req_addr_axcmb_nxt      = req_addr_axcmb;
    req_is_qlb_end_nxt      = req_is_qlb_end;
    req_addr_obit_nxt       = req_addr_obit;
    req_mtdata_blk_nxt      = req_mtdata_blk;
    req_cmd_epilog_nxt      = req_cmd_epilog;
    ibnd_start_addr_nxt     = ibnd_start_addr;
    ibnd_total_size_nxt     = ibnd_total_size;
    ibnd_vld_nxt            = 1'b0;
    obnd_rslt_rdy_nxt       = obnd_rslt_rdy;
    bst_stage_nxt           = bst_stage;
    bst_stage_burst_cnt_nxt = {1'b0,bst_stage_burst_cnt};
    bst_req_push_nxt        = 1'b0;
    bst_req_din_nxt         = bst_req_din;
    inatv_flow_fade_nxt     = 1'b0;
    case(req_cur_state)
      S_REQ_IDLE: begin
        if(inatv_flow_ongo &~inatv_flow_fade) begin
          req_nxt_state = S_REQ_IBUF_CFG;
        end else if(expr_addr_tseq_vld &~inatv_addr_clring) begin
          req_nxt_state = S_REQ_SPACE_CFG;
        end
        req_head_ok_nxt = 1'b0;
        req_space_ok_nxt = 1'b0;
        if(expr_ibuf_tseq_vld &expr_ibuf_tseq_iswdup) begin
          expr_ibuf_tseq_rdy_nxt = ~(expr_ibuf_tseq_rdy |wdup_done_tseq_req);
        end
      end
      S_REQ_SPACE_CFG: begin
        if(expr_addr_tseq_vld &(~expr_addr_tseq_rdy)) begin
          if(~req_head_ok &(expr_addr_tseq_head.seqt==`D_NVMC_DMA_COMNT_HEAD)) begin
            actv_addr_tseq_rdy_nxt = 1'b1;
            req_head_ok_nxt = 1'b1;
            req_addr_head_nxt = expr_addr_tseq_head;
            req_blk_type_nxt  = expr_addr_tseq_head.blk_type;
            req_mtdata_blk_nxt  = (expr_addr_tseq_head.blk_type==BLK_TYPE_META);
            req_cmd_epilog_nxt  = (expr_addr_tseq_head.blk_type!=BLK_TYPE_META)?
                                      expr_addr_tseq_head.last_lba: req_cmd_epilog;
          end else if(req_head_ok
              &(expr_addr_tseq_body.seqt==`D_NVMC_DMA_ADDRT_BODY)) begin
            req_nxt_state = S_REQ_BST_SPLIT;
            actv_addr_tseq_rdy_nxt = 1'b1;
            req_space_ok_nxt = 1'b1;
            ibnd_total_size_nxt = {4'h0,expr_addr_tseq_body.size};
            req_is_qlb_end_nxt  = expr_addr_tseq_body.lba_end;
            req_addr_axcmb_nxt = expr_addr_tseq_body.axcmb;
            ibnd_start_addr_nxt = expr_addr_tseq_body.addr;
            ibnd_vld_nxt = 1'b1;
          end else if(expr_addr_tseq_isclr) begin
            req_nxt_state = bst_req_full? req_cur_state: S_REQ_BST_JOBS;
            actv_addr_tseq_rdy_nxt = ~bst_req_full;
            pop_arb_req_nxt = 1'b0;
            req_addr_obit_nxt = 1'b1;
          end else begin
            actv_addr_tseq_rdy_nxt = 1'b1;
          end
        end else begin
          actv_addr_tseq_rdy_nxt = 1'b0;
        end
      end
      S_REQ_BST_SPLIT: begin
        ibnd_vld_nxt = ~(ibnd_rdy |obnd_rslt_vld[0]);
        if(obnd_rslt_vld[1]) begin
          obnd_rslt_rdy_nxt = 1'b1;
          if(pop_seg_dtct) begin
            req_nxt_state = S_REQ_BST_JOBS;
            bst_stage_nxt = 4'b0001;
          end else begin
            req_nxt_state = S_REQ_IBUF_CFG;
            bst_stage_nxt = 4'b0000;
          end
        end else begin
          req_nxt_state = req_cur_state;
          obnd_rslt_rdy_nxt = 1'b0;
        end
      end
      S_REQ_IBUF_CFG: begin
        pop_arb_req_nxt = 1'b0;
        obnd_rslt_rdy_nxt = 1'b0;
        if(req_mtdata_blk &~inatv_flow_ongo) begin
          req_nxt_state = S_REQ_BST_JOBS;
          bst_stage_nxt = 4'b0001;
        end else if(expr_ibuf_tseq_vld &~expr_ibuf_tseq_iswdup) begin
          if((~inatv_flow_ongo |inatv_flow_fade) &~expr_ibuf_tseq_rdy) begin
            expr_ibuf_tseq_rdy_nxt = 1'b1;
            if(expr_ibuf_tseq_isclr) begin
              req_nxt_state = S_REQ_IDLE;
              pop_seg_nxt = pop_seg;
              seg_rls_en_nxt = 1'b0;
              inatv_flow_fade_nxt = 1'b1;
            end else if(expr_ibuf_tseq_inatv) begin
              req_nxt_state = S_REQ_IBUF_CFG;
              pop_seg_nxt = expr_ibuf_tseq_head.umdata_seg[SEG_NUM_LOG2-1:0];
              seg_rls_en_nxt = 1'b1;
              inatv_flow_fade_nxt = 1'b0;
            end else begin
              req_nxt_state = S_REQ_BST_JOBS;
              pop_arb_req_nxt = 1'b1;
              pop_ord_cnfm_nxt = 1'b0;
              pop_seg_nxt = expr_ibuf_tseq_head.umdata_seg[SEG_NUM_LOG2-1:0];
              seg_rls_en_nxt = 1'b0;
              bst_stage_nxt = 4'b0001;
            end
          end else if(inatv_flow_ongo &~inatv_flow_fade) begin
            if(inatv_ibuf_mismch) begin
              req_nxt_state = S_REQ_IDLE;
              expr_ibuf_tseq_rdy_nxt = 1'b0;
              seg_rls_en_nxt = 1'b0;
              inatv_flow_fade_nxt = 1'b1;
            end else if(~expr_ibuf_tseq_rdy) begin
              req_nxt_state = expr_ibuf_tseq_isclr? S_REQ_IDLE: req_cur_state;
              expr_ibuf_tseq_rdy_nxt = 1'b1;
              pop_seg_nxt = expr_ibuf_tseq_head.umdata_seg[SEG_NUM_LOG2-1:0];
              seg_rls_en_nxt = ~expr_ibuf_tseq_isclr;
              inatv_flow_fade_nxt = expr_ibuf_tseq_isclr;
            end else begin
              expr_ibuf_tseq_rdy_nxt = 1'b0;
              seg_rls_en_nxt = pop_seg_dtct;
              inatv_flow_fade_nxt = 1'b0;
            end
          end
        end else begin
          expr_ibuf_tseq_rdy_nxt = (expr_ibuf_tseq_vld &~expr_ibuf_tseq_rdy)
                                  &~(expr_ibuf_tseq_iswdup &wdup_done_tseq_req);
          seg_rls_en_nxt = inatv_flow_ongo &pop_seg_dtct;
        end
      end
      S_REQ_BST_JOBS: begin
        req_addr_obit_nxt = req_addr_obit;
        obnd_rslt_rdy_nxt = 1'b0;
        if(req_addr_obit) begin
          bst_req_din_nxt.byte_num  = 13'h0;
          bst_req_din_nxt.addr      = {ADDR_LSB{1'b0}};
          bst_req_din_nxt.fst_lba   = 1'b0;
          bst_req_din_nxt.sideband  = {ALGNR_SDBDW{1'b0}};
        end else begin
          bst_req_din_nxt.byte_num  = bst_stage_burst_size;
          bst_req_din_nxt.addr      = bst_stage_burst_addr[ADDR_LSB-1:0];
          bst_req_din_nxt.fst_lba   = ~(|req_addr_head.lba_ofst);
          bst_req_din_nxt.sideband.bus_addr   = bst_stage_burst_addr;
          bst_req_din_nxt.sideband.blk_type   = req_blk_type;
          bst_req_din_nxt.sideband.bus_intid.last_lba =
                            (~req_addr_head.md_dix &req_addr_head.last_lba)
                          ||(req_cmd_epilog &req_mtdata_blk);
          bst_req_din_nxt.sideband.bus_intid.lba_end = req_is_qlb_end;
          bst_req_din_nxt.sideband.bus_intid.dblk_end = bst_stage_is_blk_end
                          &(bst_stage_burst_cnt_a1=={1'b0,bst_stage_burst_num});
          bst_req_din_nxt.sideband.bus_intid.dmacid = req_addr_head.dmacid;
          bst_req_din_nxt.sideband.port_id    = req_addr_head.port_id;
          bst_req_din_nxt.sideband.ctrl_id    = req_addr_head.ctrl_id;
          bst_req_din_nxt.sideband.rw_pmr     = req_addr_axcmb[1];
          bst_req_din_nxt.sideband.rw_cmb     = req_addr_axcmb[0];
        end

        if(req_addr_obit) begin
          req_nxt_state = S_REQ_BST_TRANS;
          bst_req_push_nxt = 1'b1;
        end else if(pop_arb_ack &~bst_req_push
            &(  ~bst_req_full
              | ~(|bst_stage_burst_size)
              |(~(|bst_stage_burst_num) &bst_stage[1]) )) begin
          if(bst_stage[2]) begin
            req_nxt_state = S_REQ_BST_TRANS;
            bst_stage_burst_cnt_nxt = 11'h0;
            bst_req_din_nxt.is_last = req_is_qlb_end;
            req_space_ok_nxt = 1'b0;
            ibnd_start_addr_nxt = obnd_total_end_addr;
            bst_stage_nxt = 4'b0000;
          end else begin
            req_nxt_state = S_REQ_BST_JOBS;
            if((bst_stage_burst_cnt_a1=={1'b0,bst_stage_burst_num})
                ||(~|bst_stage_burst_num)) begin
              bst_stage_burst_cnt_nxt = 11'h0;
              bst_stage_nxt = (bst_stage<<1);
              bst_req_din_nxt.is_last = req_is_qlb_end &bst_stage_is_blk_end;
            end else begin
              if(bst_stage[1])
                bst_stage_burst_cnt_nxt = {1'b0,bst_stage_burst_cnt}
                                          +{1'b0,9'h0,(|bst_stage_burst_num)};
              else
                bst_stage_burst_cnt_nxt = {1'b0,bst_stage_burst_cnt}
                                          +{1'b0,9'h0,(|bst_stage_burst_size)};
              bst_stage_nxt = bst_stage;
              bst_req_din_nxt.is_last = 1'b0;
            end
          end
          pop_ord_sel_nxt = bst_stage[0] &~req_mtdata_blk &~pop_ord_cnfm;
          pop_ord_cnfm_nxt = bst_stage[0] &~req_mtdata_blk;
          bst_req_push_nxt = (|bst_stage_burst_size) &(|bst_stage_burst_num);
          pop_arb_req_nxt = pop_arb_req;
        end else begin
          req_nxt_state = req_cur_state;
          bst_req_push_nxt = 1'b0;
          pop_arb_req_nxt = 1'b1;
        end
      end
      S_REQ_BST_TRANS: begin
        if(bst_qlb_bsrc_free) begin
          req_nxt_state = S_REQ_BST_DONE;
        end else begin
          req_nxt_state = S_REQ_BST_TRANS;
        end
        req_addr_obit_nxt = req_addr_obit;
      end
      S_REQ_BST_DONE: begin
        if(req_addr_obit) begin
          req_nxt_state = S_REQ_IDLE;
          seg_rls_en_nxt = pop_seg_dtct;
          req_addr_obit_nxt = 1'b0;
        end else begin
          if(req_is_qlb_end) begin
            req_nxt_state = S_REQ_IDLE;
            seg_rls_en_nxt = ~req_mtdata_blk;
            pop_arb_req_nxt = 1'b0;
            pop_ord_cnfm_nxt = 1'b0;
          end else begin
            req_nxt_state = S_REQ_SPACE_CFG;
            pop_arb_req_nxt = pop_arb_req;
            pop_ord_cnfm_nxt = pop_ord_cnfm;
          end
        end
      end
      default: req_nxt_state = S_REQ_IDLE;
    endcase
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      req_ibuf_dmacid <= {CID_W{1'b0}};
    else if(expr_ibuf_tseq_vld &expr_ibuf_tseq_rdy_nxt)
      req_ibuf_dmacid <= expr_ibuf_tseq_head.dmacid;
  end






  assign actv_ibuf_tseq_vld  = ~expr_ibuf_tseq_inatv &expr_ibuf_tseq_vld;
  assign actv_addr_tseq_vld  = expr_addr_tseq_vld;
  assign expr_ibuf_tseq_head = expr_ibuf_tseq_data;
  assign expr_addr_tseq_rdy  = (actv_addr_tseq_rdy |inatv_addr_tseq_rdy);
  assign expr_addr_tseq_head = expr_addr_tseq_data;
  assign expr_addr_tseq_body = expr_addr_tseq_data;
  assign cur_ongo_dmacid     = req_addr_head.dmacid;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      pop_seg_dtct <= 1'b0;
    else if(seg_rls_en_nxt)
      pop_seg_dtct <= 1'b0;
    else if(expr_ibuf_tseq_vld &expr_ibuf_tseq_rdy_nxt
            &~(expr_ibuf_tseq_isclr |expr_ibuf_tseq_iswdup))
      pop_seg_dtct <= 1'b1;
  end

  assign inatv_flow_set = (inatv_flow_set0 |inatv_flow_set1);
  assign inatv_flow_set0  = (expr_ibuf_tseq_vld &expr_ibuf_tseq_rdy_nxt
                              &(expr_ibuf_tseq_inatv |expr_ibuf_tseq_isclr)
                              &(~expr_ibuf_tseq_iswdup)
                              &(~inatv_flow_ongo |inatv_flow_fade_nxt) );
  assign inatv_flow_set1  = (expr_addr_tseq_vld &actv_addr_tseq_rdy_nxt &expr_addr_tseq_isclr)
                              &(~inatv_flow_ongo |inatv_flow_fade);
  assign inatv_ibuf_mismch  = (|(expr_ibuf_tseq_head[CID_W-1:0]^inatv_flow_dmacid))
                                &(~expr_ibuf_tseq_iswdup);
  assign inatv_addr_mismch  = (|(expr_addr_tseq_data[CID_W-1:0]^inatv_flow_dmacid))
                                &(~expr_addr_tseq_iswdup);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      inatv_flow_ongo <= 1'b0;
    else if(inatv_flow_set)
      inatv_flow_ongo <= 1'b1;
    else if(inatv_flow_fade)
      inatv_flow_ongo <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      inatv_flow_dmacid <= {CID_W{1'b0}};
    else if(inatv_flow_set0)
      inatv_flow_dmacid <= expr_ibuf_tseq_head.dmacid;
    else if(inatv_flow_set1)
      inatv_flow_dmacid <= expr_addr_tseq_head.dmacid;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      inatv_addr_clring <= 1'b0;
    else if(inatv_flow_set0)
      inatv_addr_clring <= 1'b1;
    else if(expr_addr_tseq_vld
            &(inatv_addr_mismch
              |(expr_addr_tseq_isclr &expr_addr_tseq_rdy)))
      inatv_addr_clring <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      inatv_addr_tseq_rdy <= 1'b0;
    else
      inatv_addr_tseq_rdy <= (~inatv_addr_tseq_rdy &inatv_addr_clring
                              &expr_addr_tseq_vld &~inatv_addr_mismch);
  end






  assign bst_stage_burst_size =   ({13{bst_stage[0]}} &obnd_first_burst_size)
                                | ({13{bst_stage[1]}} &bst_max_burst_size_r  )
                                | ({13{bst_stage[2]}} &obnd_last_burst_size );
  assign bst_stage_burst_addr =   ({64{bst_stage[0]}} &ibnd_start_addr      )
                                | ({64{bst_stage[1]}} &bst_mid_burst_addr[63:0])
                                | ({64{bst_stage[2]}} &obnd_last_burst_addr );
  assign bst_stage_burst_num  =   ({10{bst_stage[0]}} &{9'h0,(|obnd_first_burst_size)})
                                | ({10{bst_stage[1]}} &obnd_mid_burst_len )
                                | ({10{bst_stage[2]}} &{9'h0,(|obnd_last_burst_size)});
  assign bst_stage_is_blk_end = (bst_stage[2]
                | ( bst_stage[0] &(~|obnd_mid_burst_len) &(~|obnd_last_burst_size) )
                | ( bst_stage[1] &(~|obnd_last_burst_size) ));
  assign bst_stage_burst_cnt_a1 = ({1'b0,bst_stage_burst_cnt}+1'b1);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bst_mid_burst_addr <= 65'h0;
    else if(~obnd_rslt_vld[2] &obnd_rslt_vld[1])
      bst_mid_burst_addr <= {1'b0,obnd_mid_burst_addr};
    else if(bst_stage[1] &(~bst_req_full &bst_req_push_nxt))
      bst_mid_burst_addr <= {1'b0,bst_mid_burst_addr[63:0]} +{1'b0,51'h0,bst_max_burst_size_r};
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bst_max_burst_size_r <= 13'h0;
    else if(ibnd_vld &ibnd_rdy)
      case(scfg_max_burst_size)
        3'h0:   bst_max_burst_size_r <= 13'd128;
        3'h1:   bst_max_burst_size_r <= 13'd256;
        3'h2:   bst_max_burst_size_r <= 13'd512;
        3'h3:   bst_max_burst_size_r <= 13'd1024;
        3'h4:   bst_max_burst_size_r <= 13'd2048;
        3'h5:   bst_max_burst_size_r <= 13'd4096;
        default:bst_max_burst_size_r <= 13'd128;
      endcase
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bst_req_cngs_vld <= 1'b0;
    else if(bst_req_cngs_vld &(~bst_req_full_fnl))
      bst_req_cngs_vld <= 1'b0;
    else if(bst_req_full_fnl &bst_req_push)
      bst_req_cngs_vld <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bst_req_cngs_din <= {BST_IFOW{1'b0}};
    else if(bst_req_full_fnl &bst_req_push)
      bst_req_cngs_din <= bst_req_din;
  end

  assign bst_req_full     = bst_req_full_fnl |bst_req_cngs_vld;
  assign bst_req_push_fnl = (~bst_req_full_fnl) &(bst_req_push |bst_req_cngs_vld);
  assign bst_req_din_fnl  = bst_req_cngs_vld? bst_req_cngs_din: bst_req_din;
  assign job_byte_num     = bst_req_dout.byte_num;
  assign job_addr         = bst_req_dout.addr;
  assign job_last         = bst_req_dout.is_last;
  assign job_sideband     = bst_req_dout.sideband;
  assign job_flush        = ~req_addr_obit &req_addr_obit_nxt;
  assign bst_req_pop      = job_push;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      job_push <= 1'b0;
    else if(~bst_req_empty &~job_full &~job_push
            &~bus_otsd_full
            &~wdup_done_tseq_req)
      job_push <= 1'b1;
    else
      job_push <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      pop_ecc_failed <= 1'b0;
    else if(pop_arb_req &~pop_arb_ack)
      pop_ecc_failed <= 1'b0;
    else if(pop_dvld &pop_eccsts[1])
      pop_ecc_failed <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bfecc_tseq_push <= 1'b0;
    else if(req_cur_state==S_REQ_BST_TRANS)
      bfecc_tseq_push <= ~pop_ecc_failed &(pop_dvld &pop_eccsts[1]);
  end

  assign bfecc_tseq_din = req_ibuf_dmacid;






  assign pop_ptr        = {(SEG_DDEP_LOG2+1){1'b0}};
  assign amst_wr_req    = ualgn_dout_vld &(~bus_otsd_full);
  assign ualgn_dout_rdy = amst_wr_ack &(~bus_otsd_full);
  assign amst_wr_addr   = ualgn_dout_sideband.bus_addr;
  assign amst_wr_size   = ualgn_dout_job_size;
  assign amst_wr_intid  = ualgn_dout_sideband.bus_intid;
  assign bus_wr_wuser   = { ualgn_dout_sideband.port_id,
                            ualgn_dout_sideband.rw_pmr,
                            ualgn_dout_sideband.rw_cmb,
                            ualgn_dout_sideband.ctrl_id};
  assign amst_wr_wuser  = bus_wr_wuser[USERW-1:0];
  assign amst_wr_data   = ualgn_dout_data;
  assign amst_wr_parity = ualgn_dout_parity;

  assign bus_otsd_push  = ualgn_dout_vld &ualgn_dout_rdy &ualgn_dout_last;
  assign bus_otsd_pop   = ~bus_otsd_empty &amst_wr_bvalid;
  assign bus_otsd_full  = &bus_otsd_cnt;
  assign bus_otsd_empty = ~|bus_otsd_cnt;
  assign amst_wr_bready = ~bus_otsd_empty;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bus_otsd_cnt <= {MAX_BUS_OTSD_LOG2{1'b0}};
    else if(bus_otsd_push)
      if(bus_otsd_pop)
        bus_otsd_cnt <= bus_otsd_cnt;
      else
        bus_otsd_cnt <= bus_otsd_cnt +1'b1;
    else if(bus_otsd_pop)
        bus_otsd_cnt <= bus_otsd_cnt -1'b1;
    else
      bus_otsd_cnt <= bus_otsd_cnt;
  end

  assign seg_rls_idx = pop_seg;



  assign amst_wr_bretid_s = amst_wr_bretid;
  assign bus_done_tseq_push_nxt = bus_otsd_pop
                        &amst_wr_bretid_s.last_lba
                        &amst_wr_bretid_s.lba_end
                        &amst_wr_bretid_s.dblk_end;
  assign expr_ibuf_tseq_wdup_hit = expr_ibuf_tseq_vld &expr_ibuf_tseq_rdy
                                    &expr_ibuf_tseq_iswdup;
  assign buserr_tseq_push = ~buserr_tseq_full &buserr_tseq_push_req;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      wdup_done_tseq_req <= 1'b0;
    else if(done_tseq_push &~bus_done_tseq_push)
      wdup_done_tseq_req <= 1'b0;
    else if(expr_ibuf_tseq_wdup_hit)
      wdup_done_tseq_req <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      wdup_done_tseq_dmacid <= {CID_W{1'b0}};
    else if(expr_ibuf_tseq_wdup_hit)
      wdup_done_tseq_dmacid <= expr_ibuf_tseq_head.dmacid;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      buserr_tseq_push_req <= 1'b0;
    else if(bus_otsd_pop &( |amst_wr_bresp))
      buserr_tseq_push_req <= 1'b1;
    else if(buserr_tseq_push)
      buserr_tseq_push_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      buserr_tseq_din_s <= {BUSERR_TSEQW{1'b0}};
    else if(bus_otsd_pop &( |amst_wr_bresp)) begin
      buserr_tseq_din_s.dmacid <= amst_wr_bretid_s.dmacid;
    end
  end
  assign buserr_tseq_din = buserr_tseq_din_s;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bus_done_tseq_push <= 1'b0;
    else
      bus_done_tseq_push <= bus_done_tseq_push_nxt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      done_tseq_push <= 1'b0;
    else
      done_tseq_push <=   bus_done_tseq_push_nxt
                        | (wdup_done_tseq_req &~done_tseq_push &bus_otsd_empty);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      done_tseq_din_s <= {DONE_TSEQW{1'b0}};
    end else if(bus_done_tseq_push_nxt) begin
      done_tseq_din_s.failed <= ( |amst_wr_bresp);
      done_tseq_din_s.dmacid <= amst_wr_bretid_s.dmacid;
    end else if(wdup_done_tseq_req) begin
      done_tseq_din_s.failed <= 1'b1;
      done_tseq_din_s.dmacid <= wdup_done_tseq_dmacid;
    end else begin
      done_tseq_din_s <= done_tseq_din_s;
    end
  end

  assign done_tseq_din = done_tseq_din_s;



generate if(WR_HOST_MODE[0]) begin: WHEN_WR_HOST

  logic [2:0]                   qlb_dixmt_stage;
  logic                         qlb_dixmt_pop;
  logic                         qlb_dixmt_vld;

  logic [8-1:0]                 qlb_mdata_byte_num_s1;
  logic                         dixmt_src_push;
  logic [ADDR_LSB-3-1:0]        dixmt_src_usize;
  logic [DATAW-1:0]             dixmt_src_data;
  logic [DATA_BN-1:0]           dixmt_src_parity;
  logic                         dixmt_dst_preset_nxt;
  logic                         dixmt_dst_preset;
  logic                         dixmt_dst_preset_d;
  logic [SEG_DDEP_LOG2-1:0]     dixmt_dst_saddr;
  logic [DATAW-1:0]             dixmt_dst_wdata;
  logic [SEG_DDEP_LOG2-1:0]     dixmt_sram_raddr_max;
  logic                         dixmt_sram_rdvld;
  logic                         dixmt_sram_empty;
  logic                         dixmt_bufed_clr;
  logic                         dixmt_pop_ecc_failed;

  logic [12:0]                  qlb_udata_byte_num;
  logic [8-1:0]                 qlb_mdata_byte_num;
  logic [SEG_DDEP_LOG2:0]       qlb_udata_pop_max;
  logic [SEG_DDEP_LOG2:0]       qlb_buf_pop_cnt;
  logic [SEG_DDEP_LOG2+1:0]     qlb_buf_pop_cnt_a1;
  logic [8-ADDR_LSB:0]          qlb_mdata_pop_max;
  logic [8-ADDR_LSB-1:0]        qlb_mdata_pop_cnt;
  logic [8-ADDR_LSB:0]          qlb_mdata_pop_cnt_a1;
  logic [8-ADDR_LSB-1:0]        qlb_mdata_vld_cnt;
  logic [8-ADDR_LSB:0]          qlb_mdata_vld_cnt_a1;


  assign algn_din_empty = pop_ord_empty |(qlb_dixmt_stage[1] &dixmt_sram_empty);
  assign algn_din_vld   = (pop_dvld &(~|qlb_dixmt_stage[2:1])) |dixmt_sram_rdvld;
  assign algn_din_data  = req_mtdata_blk? dixmt_sram_rdata: pop_data;
  `ifdef D_NVMC_DMA_VZ_PARITY
  assign algn_din_parity = req_mtdata_blk? dixmt_sram_rparity: pop_parity;
  `else
  assign algn_din_parity = {DATA_BN{1'b0}};
  `endif
  assign pop_en = ~req_mtdata_blk &(algn_din_pop |qlb_dixmt_pop);
  assign bst_qlb_bsrc_free   = (bst_req_empty &~bst_req_push_fnl)
                                &(job_idle &~job_push)
                                &(~|qlb_dixmt_stage);

  assign dixmt_sram_re = req_mtdata_blk &algn_din_pop;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_sram_raddr <= {SEG_DDEP_LOG2{1'b0}};
    else if(dixmt_dst_preset_nxt)
      dixmt_sram_raddr <= {SEG_DDEP_LOG2{1'b0}};
    else if(dixmt_sram_re)
      dixmt_sram_raddr <= dixmt_sram_raddr +1'b1;
  end


  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      qlb_udata_byte_num <= 13'h0;
    else if(req_head_ok_nxt &~req_head_ok)
      case(expr_addr_tseq_head.lbas_log2)
        3'd0: qlb_udata_byte_num <= 13'd 512;
        3'd1: qlb_udata_byte_num <= 13'd1024;
        3'd2: qlb_udata_byte_num <= 13'd2048;
        3'd3: qlb_udata_byte_num <= 13'd4096;
        default:
              qlb_udata_byte_num <= 13'd 512;
      endcase
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      qlb_mdata_byte_num <= 8'h0;
    else if(req_head_ok_nxt &~req_head_ok)
      case(expr_addr_tseq_head.md_size)
        3'd0: qlb_mdata_byte_num <= 8'd  8;
        3'd1: qlb_mdata_byte_num <= 8'd 16;
        3'd2: qlb_mdata_byte_num <= 8'd 32;
        3'd3: qlb_mdata_byte_num <= 8'd 64;
        3'd4: qlb_mdata_byte_num <= 8'd128;
        default:
              qlb_mdata_byte_num <= 8'd  8;
      endcase
  end


  assign qlb_udata_pop_max = qlb_udata_byte_num[ADDR_LSB+:(SEG_DDEP_LOG2+1)];
  assign qlb_mdata_pop_max    = {1'b0,qlb_mdata_byte_num[7:ADDR_LSB]}
                                  +{1'b0,{(7-ADDR_LSB){1'b0}},
                                    (|qlb_mdata_byte_num[ADDR_LSB-1:0])};
  assign qlb_dixmt_pop        = qlb_dixmt_stage[1] &~pop_ord_empty;
  assign qlb_dixmt_vld        = (|qlb_dixmt_stage[2:1]) &pop_dvld;
  assign qlb_buf_pop_cnt_a1   = {1'b0,qlb_buf_pop_cnt} +1'b1;
  assign qlb_mdata_pop_cnt_a1 = {1'b0,qlb_mdata_pop_cnt} +1'b1;
  assign qlb_mdata_vld_cnt_a1 = {1'b0,qlb_mdata_vld_cnt} +1'b1;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      qlb_buf_pop_cnt <= {(SEG_DDEP_LOG2+1){1'b0}};
    else if(req_head_ok_nxt &~req_head_ok)
      qlb_buf_pop_cnt <= {(SEG_DDEP_LOG2+1){1'b0}};
    else if(pop_en)
      qlb_buf_pop_cnt <= qlb_buf_pop_cnt +1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      qlb_mdata_pop_cnt <= {(8-ADDR_LSB){1'b0}};
    else if(req_head_ok_nxt &~req_head_ok)
      qlb_mdata_pop_cnt <= {(8-ADDR_LSB){1'b0}};
    else if(qlb_dixmt_pop)
      qlb_mdata_pop_cnt <= qlb_mdata_pop_cnt +1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      qlb_mdata_vld_cnt <= {(8-ADDR_LSB){1'b0}};
    else if(req_head_ok_nxt &~req_head_ok)
      qlb_mdata_vld_cnt <= {(8-ADDR_LSB){1'b0}};
    else if(qlb_dixmt_vld)
      qlb_mdata_vld_cnt <= qlb_mdata_vld_cnt +1'b1;
  end




  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      qlb_dixmt_stage <= 3'h0;
    else if((qlb_buf_pop_cnt_a1=={1'b0,qlb_udata_pop_max}) &pop_en
              &req_addr_head.md_true &req_addr_head.md_dix)
      qlb_dixmt_stage <= 3'h1;
    else if(qlb_dixmt_stage[0] &job_idle)
      qlb_dixmt_stage <= 3'h2;
    else if((qlb_mdata_pop_cnt_a1==qlb_mdata_pop_max) &qlb_dixmt_pop)
      qlb_dixmt_stage <= 3'h4;
    else if((qlb_mdata_vld_cnt_a1==qlb_mdata_pop_max) &qlb_dixmt_vld)
      qlb_dixmt_stage <= 3'h0;
  end

  assign qlb_mdata_byte_num_s1 = qlb_mdata_byte_num -1'b1;
  assign dixmt_src_push        = qlb_dixmt_vld;
  assign dixmt_src_usize       = qlb_mdata_byte_num_s1[ADDR_LSB-1:3];
  assign dixmt_src_data        = pop_data;
  assign dixmt_src_parity      = pop_parity;


  assign dixmt_bufed_clr  = (expr_ibuf_tseq_vld &expr_ibuf_tseq_rdy)
                              &expr_ibuf_tseq_isclr
                              &(expr_ibuf_tseq_head.dmacid==req_ibuf_dmacid);
  assign dixmt_dst_preset_nxt = req_mtdata_blk_nxt &~req_mtdata_blk
                                |dixmt_bufed_clr;
  assign xmecc_tseq_din = req_ibuf_dmacid;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_dst_preset <= 1'b0;
    else
      dixmt_dst_preset <= dixmt_dst_preset_nxt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_dst_preset_d <= 1'b0;
    else if(req_mtdata_blk)
      dixmt_dst_preset_d <= dixmt_dst_preset;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_sram_raddr_max <= {SEG_DDEP_LOG2{1'b0}};
    else if(dixmt_dst_preset_d)
      dixmt_sram_raddr_max <= dixmt_sram_waddr;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_sram_rdvld <= 1'b0;
    else
      dixmt_sram_rdvld <= dixmt_sram_re;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_sram_empty <= 1'b0;
    else if(dixmt_sram_empty &dixmt_src_push)
      dixmt_sram_empty <= 1'b0;
    else if((dixmt_sram_raddr==dixmt_sram_raddr_max) &dixmt_sram_re)
      dixmt_sram_empty <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_pop_ecc_failed <= 1'b0;
    else if(dixmt_dst_preset)
      dixmt_pop_ecc_failed <= 1'b0;
    else if(dixmt_sram_rdvld &dixmt_sram_ecc_error[1])
      dixmt_pop_ecc_failed <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      xmecc_tseq_push <= 1'b0;
    else if(req_mtdata_blk)
      xmecc_tseq_push <= ~dixmt_pop_ecc_failed
                          &(dixmt_sram_rdvld &dixmt_sram_ecc_error[1]);
  end


  nvmc_dma_dp_push_join #(
    .UNIT_DW (64      ),
    .DATA_UN (DATAW/64),
    .DST_KB  (4       )
  ) dixmt_writer (
    .src_push (dixmt_src_push),
    .src_uaddr  ({(ADDR_LSB-3){1'b0}}  ),
    .src_usize   (dixmt_src_usize      ),
    .src_data    (dixmt_src_data       ),
    .src_parity  (dixmt_src_parity     ),
    .dst_preset  (dixmt_dst_preset     ),
    .dst_saddr   ({SEG_DDEP_LOG2{1'b0}}),
    .dst_push    (dixmt_sram_we        ),
    .dst_waddr   (dixmt_sram_waddr     ),
    .dst_wdata   (dixmt_sram_wdata     ),
    .dst_wparity (dixmt_sram_wparity   ),
    .clk         (clk                  ),
    .rst_n       (rst_n                )
  );

end else begin: WHEN_WR_MSUB
  assign algn_din_empty    = pop_ord_empty;
  assign algn_din_vld      = pop_dvld;
  assign algn_din_data     = pop_data;
  assign algn_din_parity   = pop_parity;
  assign pop_en            = algn_din_pop;
  assign bst_qlb_bsrc_free = bst_req_empty &job_idle;
  assign dixmt_sram_re     = 1'b0;
  assign dixmt_sram_raddr  = {SEG_DDEP_LOG2{1'b0}};
  assign xmecc_tseq_din    = {CID_W{1'b0}};
  assign xmecc_tseq_push   = 1'b0;
end
endgenerate



nvmc_dma_cmn_tseq_loader #(
  .PAYLD_DEPTH (IBUF_TSEQ_DEP         ),
  .PAYLD_TSEQW (IBUF_TSEQW            ),
  .ABDN_TSEQW  (ABDN_TSEQW            ),
  .TYPE_SIZE   (4                     ),
  .TYPE_HEAD   (`D_NVMC_DMA_COMNT_HEAD),
  .TYPE_WDUP   (`D_NVMC_DMA_COMNT_WDUP),
  .CID_W       (CID_W                 )
) ibuf_tseq_loader (
  .abdn_tseq_full   (abdn_tseq_full       ),
  .abdn_tseq_din    (abdn_tseq_din        ),
  .abdn_tseq_push   (abdn_tseq_push       ),
  .abdn_flush_en    (1'b0                 ),
  .payld_tseq_full  (ibuf_tseq_full       ),
  .payld_tseq_din   (ibuf_tseq_din        ),
  .payld_tseq_push  (ibuf_tseq_push       ),
  .expr_tseq_inatv  (expr_ibuf_tseq_inatv ),
  .expr_tseq_isclr  (expr_ibuf_tseq_isclr ),
  .expr_tseq_iswdup (expr_ibuf_tseq_iswdup),
  .expr_tseq_data   (expr_ibuf_tseq_data  ),
  .expr_tseq_vld    (expr_ibuf_tseq_vld   ),
  .expr_tseq_rdy    (expr_ibuf_tseq_rdy   ),
  .payld_suspend    (flow_tseq_suspd      ),
  .payld_alive      (),
  .chker_alive      (),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_dma_cmn_tseq_loader #(
  .PAYLD_DEPTH (ADDR_TSEQ_DEP         ),
  .PAYLD_TSEQW (ADDR_TSEQW            ),
  .ABDN_TSEQW  (1                     ),
  .NO_CHKER    (1                     ),
  .TYPE_SIZE   (4                     ),
  .TYPE_HEAD   (`D_NVMC_DMA_COMNT_HEAD),
  .TYPE_WDUP   (`D_NVMC_DMA_COMNT_WDUP),
  .CID_W       (CID_W                 )
) addr_tseq_loader (
  .abdn_tseq_full   (),
  .abdn_tseq_din    (1'b0                 ),
  .abdn_tseq_push   (1'b0                 ),
  .abdn_flush_en    (1'b0                 ),
  .payld_tseq_full  (addr_tseq_full       ),
  .payld_tseq_din   (addr_tseq_din        ),
  .payld_tseq_push  (addr_tseq_push       ),
  .expr_tseq_inatv  (),
  .expr_tseq_isclr  (expr_addr_tseq_isclr ),
  .expr_tseq_iswdup (expr_addr_tseq_iswdup),
  .expr_tseq_data   (expr_addr_tseq_data  ),
  .expr_tseq_vld    (expr_addr_tseq_vld   ),
  .expr_tseq_rdy    (expr_addr_tseq_rdy   ),
  .payld_suspend    (1'b0                 ),
  .payld_alive      (),
  .chker_alive      (),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);


nvmc_burst_cutter #(
  .DATAW (DATAW)
) burst_cutter (
  .ibnd_vld              (ibnd_vld             ),
  .ibnd_rdy              (ibnd_rdy             ),
  .ibnd_start_addr       (ibnd_start_addr      ),
  .ibnd_total_size       (ibnd_total_size      ),
  .obnd_rslt_vld         (obnd_rslt_vld        ),
  .obnd_rslt_done        (obnd_rslt_done       ),
  .obnd_rslt_rdy         (obnd_rslt_rdy        ),
  .obnd_first_burst_size (obnd_first_burst_size),
  .obnd_mid_burst_len    (obnd_mid_burst_len   ),
  .obnd_last_burst_size  (obnd_last_burst_size ),
  .obnd_tail_single_size (),
  .obnd_mid_burst_addr   (obnd_mid_burst_addr  ),
  .obnd_last_burst_addr  (obnd_last_burst_addr ),
  .obnd_tail_single_addr (),
  .obnd_total_end_addr   (obnd_total_end_addr  ),
  .scfg_max_burst_size   (scfg_max_burst_size  ),
  .clk                   (clk                  ),
  .rst_n                 (rst_n                )
);


nvmc_sync_fifo #(
  .WIDTH (BST_IFOW),
  .DEPTH (16      )
) bst_req_fifo (
  .clk      (clk             ),
  .rst_n    (rst_n           ),
  .push     (bst_req_push_fnl),
  .pop      (bst_req_pop     ),
  .flush    (1'b0            ),
  .data_in  (bst_req_din_fnl ),
  .data_out (bst_req_dout    ),
  .empty    (bst_req_empty   ),
  .full     (bst_req_full_fnl),
  .avail    ()
);


nvmc_write_aligner #(
  .DATAW     (DATAW      ),
  .SDBDW     (ALGNR_SDBDW),
  .JOB_DEPTH (16         )
) write_aligner (
  .job_push            (job_push           ),
  .job_full            (job_full           ),
  .job_byte_num        (job_byte_num       ),
  .job_addr            (job_addr           ),
  .job_sideband        (job_sideband       ),
  .job_last            (job_last           ),
  .job_flush           (job_flush          ),
  .job_empty           (job_empty          ),
  .job_idle            (job_idle           ),
  .algn_din_empty      (algn_din_empty     ),
  .algn_din_pop        (algn_din_pop       ),
  .algn_din_vld        (algn_din_vld       ),
  .algn_din_data       (algn_din_data      ),
  .algn_din_parity     (algn_din_parity    ),
  .ualgn_dout_vld      (ualgn_dout_vld     ),
  .ualgn_dout_rdy      (ualgn_dout_rdy     ),
  .ualgn_dout_data     (ualgn_dout_data    ),
  .ualgn_dout_parity   (ualgn_dout_parity  ),
  .ualgn_dout_sideband (ualgn_dout_sideband),
  .ualgn_dout_last     (ualgn_dout_last    ),
  .ualgn_dout_job_size (ualgn_dout_job_size),
  .ualgn_dout_job_last (),
  .clk                 (clk                ),
  .rst_n               (rst_n              )
);




endmodule
