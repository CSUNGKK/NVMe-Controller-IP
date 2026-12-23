`include "nvmc_dma_def.svh"

module nvmc_dma_dp_rd_if #(
  parameter ADDR_TSEQ_DEP = 16,
  parameter ADDR_TSEQW    = `D_NVMC_DMA_ADDR_TSEQW,
  parameter OBUF_TSEQW    = `D_NVMC_DMA_RBUF_TSEQW,
  parameter BUSERR_TSEQW  = `D_NVMC_DMA_BUSERR_TSEQW,
  parameter ABDN_TSEQW    = `D_NVMC_DMA_ABDN_TSEQW,
  parameter WDUP_TSEQW    = `D_NVMC_DMA_WDUP_TSEQW,
  parameter INTIDW        = `D_NVMC_DMA_HOST_RBUS_INTIDW,
  parameter USERW         = `D_NVMC_DMA_HOST_RBUS_USERW,
  parameter DATAW         = `D_NVMC_DMA_DATA_BUS_DW,
  parameter SEG_NUM_LOG2  = `D_NVMC_DMA_RBUF_SEG_NUM_LOG2,
  parameter SEG_DDEP_LOG2 = `D_NVMC_DMA_BUF_SEG_DDEP_LOG2,
  parameter RD_HOST_MODE  = 1
)(
  output logic [63:0]             amst_rd_addr,
  output logic [12:0]             amst_rd_size,
  output logic [INTIDW-1:0]       amst_rd_intid,
  output logic [USERW-1:0]        amst_rd_aruser,
  output logic                    amst_rd_req,
  input                           amst_rd_ack,
  input        [DATAW-1:0]        amst_rd_data,
  input        [(DATAW/8)-1:0]    amst_rd_parity,
  input        [1:0]              amst_rd_resp,
  input        [INTIDW-1:0]       amst_rd_retid,
  input                           amst_rd_avail,
  output logic                    amst_rd_cnsum,
  input        [SEG_NUM_LOG2-1:0] seg_aval_idx,
  input        [SEG_NUM_LOG2:0]   seg_aval_cnt,
  input                           seg_aval_ok,
  output logic                    seg_aval_cnsm,
  output logic [SEG_NUM_LOG2-1:0] push_seg,
  output logic [SEG_DDEP_LOG2:0]  push_ptr,
  output logic [DATAW-1:0]        push_data,
  output logic [DATAW/8-1:0]      push_parity,
  output logic                    push_en,
  output logic                    addr_tseq_full,
  input        [ADDR_TSEQW-1:0]   addr_tseq_din,
  input                           addr_tseq_push,
  input                           obuf_tseq_full,
  output logic [OBUF_TSEQW-1:0]   obuf_tseq_din,
  output logic                    obuf_tseq_push,
  output logic                    obuf_tseq_expect,
  input                           buserr_tseq_full,
  output logic [BUSERR_TSEQW-1:0] buserr_tseq_din,
  output logic                    buserr_tseq_push,
  output logic                    abdn_tseq_full,
  input        [ABDN_TSEQW-1:0]   abdn_tseq_din,
  input                           abdn_tseq_push,
  input                           flow_tseq_suspd,
  input        [2:0]              scfg_max_burst_size,
  input                           clk,
  input                           rst_n
);
  localparam       CID_W          = `D_NVMC_DMA_CID_W;

  localparam       DATA_BN        = (DATAW/8);
  localparam       ADDR_LSB       = $clog2(DATAW/8);
  localparam       MAX_BUS_OTSD   = 4;
  `define NVMC_DMA_DEF_STRUCT
`include "nvmc_dma_def.svh"
`undef NVMC_DMA_DEF_STRUCT
  localparam       OTSEQ_SEL_ACTV = 2'h0;
  localparam       OTSEQ_SEL_OBIT = 2'h1;
  localparam       OTSEQ_SEL_ABOR = 2'h2;
  localparam       OTSEQ_SEL_WDUP = 2'h3;


  localparam       QLB_IFOW       = SEG_NUM_LOG2+CID_W+27;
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

  localparam       ALGNR_SDBDW    = 5;
  typedef struct packed {
    logic                    port_id;
    logic                    rw_pmr;
    logic                    rw_cmb;
    logic [1:0]              blk_type;
  } algnr_sdbd_t;
  localparam [1:0] BLK_TYPE_META  = 2'b10;

  localparam       BST_IFOW       = ALGNR_SDBDW+1+ADDR_LSB+13;
  typedef struct packed {
    algnr_sdbd_t          sideband  ;
    logic                    is_last;
    logic [ADDR_LSB-1:0]     addr;
    logic [12:0]             byte_num;
  } bst_req_t;

  localparam       DIXMT_IFOW     = SEG_NUM_LOG2+13;
  typedef struct packed {
    logic [SEG_NUM_LOG2-1:0] seg_idx;
    logic [12:0]             byte_num;
  } dixmt_info_t;

  enum logic [2:0] {
    S_REQ_IDLE        ,
    S_REQ_BUF_RSV     ,
    S_REQ_BST_PREPARE ,
    S_REQ_BST_IBND    ,
    S_REQ_BST_OBND_REQ,
    S_REQ_BST_OBND_ACK,
    S_REQ_BST_DONE

  } req_cur_state, req_nxt_state;
  logic [CID_W-1:0]        cur_ongo_dmacid;

  buserr_tseq_t   buserr_tseq_din_s;
  logic [2:0]              lc_max_burst_size;

  logic                    expr_addr_tseq_inatv;
  logic                    expr_addr_tseq_isclr;
  logic                    expr_addr_tseq_iswdup;
  logic [ADDR_TSEQW-1:0]   expr_addr_tseq_data;
  logic                    expr_addr_tseq_vld;
  logic                    expr_addr_tseq_rdy;
  logic                    actv_addr_tseq_vld;
  logic                    expr_addr_tseq_rdy_nxt;
  addr_tseq_head_t        expr_addr_tseq_head   ;
  addr_tseq_body_t        expr_addr_tseq_body   ;
  logic                    addr_ldr_alive;

  addr_tseq_head_t        req_addr_head     ;
  addr_tseq_head_t        req_addr_head_nxt ;
  logic                    req_space_ok;
  logic                    req_space_ok_nxt;
  logic                    req_is_qlb_end;
  logic                    req_is_qlb_end_nxt;
  logic [1:0]              req_blk_type;
  logic [1:0]              req_blk_type_nxt;
  logic [2:0]              req_addr_axsel;
  logic [2:0]              req_addr_axsel_nxt;
  logic                    req_dixmt_permit;

  logic                    inatv_flow_ongo;
  logic                    inatv_flow_set;
  logic                    inatv_flow_fade;
  logic [CID_W-1:0]        inatv_flow_dmacid;
  logic                    req_addr_obit;
  logic                    req_addr_obit_nxt;

  logic [63:0]             ibnd_start_addr;
  logic [63:0]             ibnd_start_addr_nxt;
  logic [16:0]             ibnd_total_size;
  logic [16:0]             ibnd_total_size_nxt;
  logic                    ibnd_vld;
  logic                    ibnd_vld_nxt;
  logic                    ibnd_rdy;
  logic [3:0]              obnd_rslt_vld;
  logic                    obnd_rslt_done;
  logic                    obnd_rslt_rdy;
  logic                    obnd_rslt_rdy_nxt;
  logic [12:0]             obnd_first_burst_size;
  logic [9:0]              obnd_mid_burst_len;
  logic [12:0]             obnd_last_burst_size;
  logic [63:0]             obnd_mid_burst_addr;
  logic [63:0]             obnd_last_burst_addr;
  logic [63:0]             obnd_total_end_addr;
  logic [3:0]              bst_stage;
  logic [3:0]              bst_stage_nxt;
  logic                    bst_stage_is_blk_end;
  logic [12:0]             bst_stage_burst_size;
  logic [63:0]             bst_stage_burst_addr;
  logic [9:0]              bst_stage_burst_num;
  logic [9:0]              bst_stage_burst_cnt;
  logic [10:0]             bst_stage_burst_cnt_nxt;
  logic [64:0]             bst_mid_burst_addr;
  logic [12:0]             bst_max_burst_size_r;
  logic                    bst_1st_rapid_fsble;
  logic [5:0]              bst_1st_cros_bndry;
  logic                    bst_1st_gt_bndry;
  logic                    bst_1st_rapid_go;
  logic                    bst_1st_rapid_go_nxt;

  logic                    qlb_info_push;
  logic                    qlb_info_push_nxt;
  qlb_info_t    qlb_info_din      ;
  qlb_info_t    qlb_info_din_nxt  ;
  logic                    qlb_info_full;
  logic                    qlb_info_pop;
  logic                    qlb_info_pop_d;
  logic                    qlb_info_cmpl_pop;
  logic                    qlb_info_obit_pop;
  logic                    qlb_info_pop_cngs;
  logic                    qlb_info_empty;
  logic                    qlb_info_empty_d;
  qlb_info_t    qlb_info_dout     ;
  logic [7:0]              qlb_info_meta_size;
  logic                    qlb_info_dixmt_obit;

  logic                    bst_req_push;
  logic                    bst_req_push_nxt;
  bst_req_t     bst_req_din     ;
  bst_req_t     bst_req_din_nxt ;
  logic                    bst_req_full;

  logic                    amst_rd_req_nxt;
  logic [63:0]             amst_rd_addr_nxt;
  logic [12:0]             amst_rd_size_nxt;
  logic [9:0]              bus_rd_aruser;
  logic [9:0]              bus_rd_aruser_nxt;
  logic [2:0]              bus_rd_axsel;
  logic [2:0]              bus_rd_axsel_nxt;
  logic                    bus_rd_dvld_nxt;
  logic                    bus_rd_dvld;
  logic [DATAW-1:0]        bus_rd_data;
  logic [DATA_BN-1:0]      bus_rd_parity;
  logic [1:0]              bus_rd_resp;
  logic [3:0]              bus_otsd_cnt;
  logic                    bus_otsd_full;
  logic                    bus_otsd_empty;

  logic                    job_push;
  logic                    job_full;
  logic [12:0]             job_byte_num;
  logic [ADDR_LSB-1:0]     job_addr;
  logic                    job_last;
  logic                    job_flush;
  logic                    job_empty;
  algnr_sdbd_t          job_sideband    ;
  logic                    job_idle;
  logic                    job_obusy;

  logic                    seg_aval_cnsm_nxt;
  logic                    buserr_occurred;
  logic                    ualgn_din_vld;
  logic [DATAW-1:0]        ualgn_din_data;
  logic [DATA_BN-1:0]      ualgn_din_parity;
  logic                    algn_dout_vld;
  logic [DATAW-1:0]        algn_dout_data;
  logic [DATA_BN-1:0]      algn_dout_parity;
  algnr_sdbd_t              algn_dout_sideband;
  logic                    algn_dout_last;
  logic [19:0]             algn_last_byte_num;
  logic                    dopre_info_set;
  logic [SEG_NUM_LOG2-1:0] dopre_info_seg_idx;
  logic [CID_W-1:0]        dopre_info_dmacid;

  rbuf_tseq_head_t    obuf_tseq_actv_head0  ;
  rbuf_tseq_head_t    obuf_tseq_actv_head1  ;
  rbuf_tseq_head_t    obuf_tseq_head_nxt    ;
  logic                    obuf_tseq_actv_raise;
  logic                    obuf_tseq_actv_raise_d;
  logic                    obuf_tseq_actv_req;
  logic                    obuf_tseq_any_req;
  logic                    obuf_tseq_push_nxt;
  logic [1:0]              obuf_tseq_src_sel_nxt;
  logic [1:0]              obuf_tseq_src_sel;
  logic                    obuf_tseq_abor_raise;
  logic                    obuf_tseq_abor_req;
  logic                    obuf_tseq_abor_done;
  logic [CID_W-1:0]        obuf_tseq_abor_cid;
  logic                    obuf_tseq_obit_raise;
  logic                    obuf_tseq_obit_req;
  logic                    obuf_tseq_obit_wait;
  rbuf_tseq_head_t    obuf_tseq_obit_head   ;
  logic                    obuf_tseq_wdup_wait;
  logic                    obuf_tseq_wdup_set;
  logic                    obuf_tseq_wdup_raise;
  logic                    obuf_tseq_wdup_req;
  wdup_tseq_head_t    obuf_tseq_wdup_part   ;





  always_ff @(posedge clk or negedge rst_n) begin: FSM_CUR_BLK
    if(!rst_n) begin
      req_cur_state       <= S_REQ_IDLE;
      expr_addr_tseq_rdy  <= 1'b0;
      req_addr_head       <= {ADDR_TSEQW{1'b0}};
      req_space_ok        <= 1'b0;
      req_blk_type        <= 2'h0;
      req_addr_axsel      <= 3'h0;
      req_is_qlb_end      <= 1'b0;
      req_addr_obit       <= 1'b0;
      seg_aval_cnsm       <= 1'b0;
      amst_rd_req         <= 1'b0;
      amst_rd_addr        <= 64'h0;
      amst_rd_size        <= 13'h0;
      bus_rd_aruser       <= 10'h0;
      bus_rd_axsel        <= 3'h0;
      qlb_info_push       <= 1'b0;
      qlb_info_din        <= {QLB_IFOW{1'b0}};
      ibnd_start_addr     <= 64'h0;
      ibnd_total_size     <= 17'h0;
      ibnd_vld            <= 1'b0;
      obnd_rslt_rdy       <= 1'b0;
      bst_stage           <= 4'h0;
      bst_stage_burst_cnt <= 10'h0;
      bst_req_push        <= 1'b0;
      bst_req_din         <= {BST_IFOW{1'b0}};
    end else begin
      req_cur_state       <= req_nxt_state;
      expr_addr_tseq_rdy  <= expr_addr_tseq_rdy_nxt;
      req_addr_head       <= req_addr_head_nxt;
      req_space_ok        <= req_space_ok_nxt;
      req_blk_type        <= req_blk_type_nxt;
      req_addr_axsel      <= req_addr_axsel_nxt;
      req_is_qlb_end      <= req_is_qlb_end_nxt;
      req_addr_obit       <= req_addr_obit_nxt;
      seg_aval_cnsm       <= seg_aval_cnsm_nxt;
      amst_rd_req         <= amst_rd_req_nxt;
      amst_rd_addr        <= amst_rd_addr_nxt;
      amst_rd_size        <= amst_rd_size_nxt;
      bus_rd_aruser       <= bus_rd_aruser_nxt;
      bus_rd_axsel        <= bus_rd_axsel_nxt;
      qlb_info_push       <= qlb_info_push_nxt;
      qlb_info_din        <= qlb_info_din_nxt;
      ibnd_start_addr     <= ibnd_start_addr_nxt;
      ibnd_total_size     <= ibnd_total_size_nxt;
      ibnd_vld            <= ibnd_vld_nxt;
      obnd_rslt_rdy       <= obnd_rslt_rdy_nxt;
      bst_stage           <= bst_stage_nxt;
      bst_stage_burst_cnt <= bst_stage_burst_cnt_nxt[9:0];
      bst_req_push        <= bst_req_push_nxt;
      bst_req_din         <= bst_req_din_nxt;
    end
  end

  always_comb begin: FSM_NXT_BLK
    req_nxt_state           = req_cur_state;
    expr_addr_tseq_rdy_nxt  = 1'b0;
    req_addr_head_nxt       = req_addr_head;
    req_space_ok_nxt        = req_space_ok;
    req_blk_type_nxt        = req_blk_type;
    req_addr_axsel_nxt      = req_addr_axsel;
    req_is_qlb_end_nxt      = req_is_qlb_end;
    req_addr_obit_nxt       = 1'b0;
    seg_aval_cnsm_nxt       = 1'b0;
    amst_rd_req_nxt         = amst_rd_req;
    amst_rd_addr_nxt        = amst_rd_addr;
    amst_rd_size_nxt        = amst_rd_size;
    bus_rd_aruser_nxt       = bus_rd_aruser;
    bus_rd_axsel_nxt        = bus_rd_axsel;
    qlb_info_push_nxt       = 1'b0;
    qlb_info_din_nxt        = qlb_info_din;
    ibnd_start_addr_nxt     = ibnd_start_addr;
    ibnd_total_size_nxt     = ibnd_total_size;
    ibnd_vld_nxt            = 1'b0;
    obnd_rslt_rdy_nxt       = obnd_rslt_rdy;
    bst_stage_nxt           = bst_stage;
    bst_stage_burst_cnt_nxt = {1'b0,bst_stage_burst_cnt};
    bst_req_push_nxt        = 1'b0;
    bst_req_din_nxt         = bst_req_din;
    case(req_cur_state)
      S_REQ_IDLE: begin
        if(actv_addr_tseq_vld &~inatv_flow_ongo
            &~obuf_tseq_abor_req &~obuf_tseq_obit_wait) begin
          if(expr_addr_tseq_head.seqt==`D_NVMC_DMA_COMNT_HEAD) begin
            req_nxt_state = S_REQ_BUF_RSV;
            req_addr_head_nxt   = expr_addr_tseq_head;
            req_blk_type_nxt    = expr_addr_tseq_head.blk_type;
            req_space_ok_nxt    = 1'b0;
            req_is_qlb_end_nxt  = 1'b0;
            expr_addr_tseq_rdy_nxt = ~expr_addr_tseq_rdy;
          end else begin
            expr_addr_tseq_rdy_nxt = 1'b1;
          end
        end else if(expr_addr_tseq_vld &~expr_addr_tseq_rdy) begin
          if(expr_addr_tseq_iswdup)
            expr_addr_tseq_rdy_nxt = ~obuf_tseq_wdup_req &~obuf_tseq_wdup_wait;
          else if(inatv_flow_ongo)
            expr_addr_tseq_rdy_nxt = (expr_addr_tseq_head.dmacid==inatv_flow_dmacid);
          else
            expr_addr_tseq_rdy_nxt = (expr_addr_tseq_inatv |expr_addr_tseq_isclr)
                                      &~obuf_tseq_abor_req;
        end else begin
          expr_addr_tseq_rdy_nxt = 1'b0;
        end
      end
      S_REQ_BUF_RSV: begin
        if(seg_aval_ok &~qlb_info_full &(~obuf_tseq_actv_req)
            &(   (req_blk_type!=BLK_TYPE_META)
                |((req_blk_type==BLK_TYPE_META) &req_dixmt_permit) )
          ) begin
          req_nxt_state = S_REQ_BST_PREPARE;
          seg_aval_cnsm_nxt = 1'b1;
          qlb_info_push_nxt = 1'b1;
          qlb_info_din_nxt.seg_idx  = seg_aval_idx;
          qlb_info_din_nxt.dmacid   = req_addr_head.dmacid;
          qlb_info_din_nxt.last_lba = req_addr_head.last_lba;
          qlb_info_din_nxt.blk_type = req_addr_head.blk_type;
          qlb_info_din_nxt.md_true  = req_addr_head.md_true;
          qlb_info_din_nxt.md_size  = req_addr_head.md_size;
          qlb_info_din_nxt.md_dix   = req_addr_head.md_dix;
          qlb_info_din_nxt.lbas_log2= req_addr_head.lbas_log2;
          qlb_info_din_nxt.lba_ofst = req_addr_head.lba_ofst;
        end
      end
      S_REQ_BST_PREPARE: begin
        if(expr_addr_tseq_vld &(~expr_addr_tseq_inatv)
            &(~expr_addr_tseq_rdy)) begin
          if (~req_space_ok
                &(expr_addr_tseq_body.seqt==`D_NVMC_DMA_ADDRT_BODY) ) begin
            req_nxt_state = S_REQ_BST_IBND;
            expr_addr_tseq_rdy_nxt = 1'b1;
            req_space_ok_nxt = 1'b1;
            req_is_qlb_end_nxt = expr_addr_tseq_body.lba_end;
            ibnd_total_size_nxt = {4'h0, expr_addr_tseq_body.size};
            req_addr_axsel_nxt = {req_addr_head.port_id,
                                  expr_addr_tseq_body.axcmb[1],
                                  expr_addr_tseq_body.axcmb[0]};
            ibnd_start_addr_nxt = expr_addr_tseq_body.addr;
            ibnd_vld_nxt = 1'b1;
          end else if(expr_addr_tseq_isclr &~bst_req_full) begin
            req_nxt_state = S_REQ_IDLE;
            expr_addr_tseq_rdy_nxt = 1'b1;
            bst_req_push_nxt = 1'b1;
            bst_req_din_nxt.sideband.blk_type = req_blk_type;
            bst_req_din_nxt.sideband.port_id  = req_addr_head.port_id;
            bst_req_din_nxt.sideband.rw_pmr   = bus_rd_axsel[1];
            bst_req_din_nxt.sideband.rw_cmb   = bus_rd_axsel[0];
            bst_req_din_nxt.is_last  = 1'b1;
            bst_req_din_nxt.addr     = {ADDR_LSB{1'b0}};
            bst_req_din_nxt.byte_num = 13'h0;
            req_addr_obit_nxt = 1'b1;
          end else if(expr_addr_tseq_iswdup) begin
            expr_addr_tseq_rdy_nxt = ~obuf_tseq_wdup_req &~obuf_tseq_wdup_wait;
          end
        end else begin
          expr_addr_tseq_rdy_nxt = 1'b0;
        end
        obnd_rslt_rdy_nxt = 1'b0;
      end
      S_REQ_BST_IBND: begin
        ibnd_vld_nxt = 1'b1;
        if(ibnd_vld&ibnd_rdy) begin
          req_nxt_state = S_REQ_BST_OBND_REQ;
          bst_stage_nxt = 4'b0001;
          ibnd_vld_nxt  = 1'b0;
        end
      end
      S_REQ_BST_OBND_REQ: begin
        amst_rd_size_nxt = bst_stage_burst_size;
        amst_rd_addr_nxt = bst_stage_burst_addr;
        bus_rd_aruser_nxt = {req_addr_head.port_id,
                              req_addr_axsel[1],
                              req_addr_axsel[0],
                              req_addr_head.ctrl_id};
        if( obnd_rslt_vld[0] &
            ( (amst_rd_req&amst_rd_ack)
              |(~|bst_stage_burst_size)
              |((~|bst_stage_burst_num)&bst_stage[1])
            )
          ) begin
          req_nxt_state = S_REQ_BST_OBND_ACK;
          bst_stage_burst_cnt_nxt = {1'b0,bst_stage_burst_cnt} +{1'b0,9'h0,amst_rd_req};
          amst_rd_req_nxt = 1'b0;
          bus_rd_axsel_nxt = req_addr_axsel;
        end else if( (|bus_otsd_cnt) &(|(req_addr_axsel ^bus_rd_axsel)) ) begin
          amst_rd_req_nxt = 1'b0;
          bus_rd_axsel_nxt = bus_rd_axsel;
        end else begin
          amst_rd_req_nxt = obnd_rslt_vld[0] &~bus_otsd_full &~bst_req_full;
          bus_rd_axsel_nxt = bus_rd_axsel;
        end
      end
      S_REQ_BST_OBND_ACK: begin
        if(~bst_req_full &obnd_rslt_done) begin
          bst_req_push_nxt = (|bst_stage_burst_size) &(|bst_stage_burst_num);
          bst_req_din_nxt.byte_num  = bst_stage_burst_size;
          bst_req_din_nxt.addr      = bst_stage_burst_addr[ADDR_LSB-1:0];
          bst_req_din_nxt.sideband.blk_type = req_blk_type;
          bst_req_din_nxt.sideband.port_id  = req_addr_head.port_id;
          bst_req_din_nxt.sideband.rw_pmr   = bus_rd_axsel[1];
          bst_req_din_nxt.sideband.rw_cmb   = bus_rd_axsel[0];

          if(bst_stage[2]) begin
            req_nxt_state = S_REQ_BST_DONE;
            bst_stage_burst_cnt_nxt = 11'h0;
            bst_req_din_nxt.is_last = req_is_qlb_end;
            req_space_ok_nxt = 1'b0;
            ibnd_start_addr_nxt = obnd_total_end_addr;
            obnd_rslt_rdy_nxt = 1'b1;
            bst_stage_nxt = 4'b0000;
          end else begin
            if( bst_stage_burst_cnt == bst_stage_burst_num ) begin
              bst_stage_burst_cnt_nxt = 11'h0;
              if(bst_stage_is_blk_end) begin
                req_nxt_state = S_REQ_BST_DONE;
                bst_req_din_nxt.is_last = req_is_qlb_end &bst_stage_is_blk_end;
                req_space_ok_nxt = 1'b0;
                obnd_rslt_rdy_nxt = 1'b1;
                bst_stage_nxt = 4'b0000;
              end else begin
                req_nxt_state = S_REQ_BST_OBND_REQ;
                bst_stage_nxt = (bst_stage<<1);
                bst_req_din_nxt.is_last = 1'b0;
              end
            end else begin
              req_nxt_state = S_REQ_BST_OBND_REQ;
              bst_stage_nxt = bst_stage;
              bst_req_din_nxt.is_last = 1'b0;
            end
          end
        end
      end
      S_REQ_BST_DONE: begin
        obnd_rslt_rdy_nxt = 1'b0;
        if(req_is_qlb_end) begin
          req_nxt_state = S_REQ_IDLE;
        end else if(expr_addr_tseq_vld) begin
          if(expr_addr_tseq_head.seqt==`D_NVMC_DMA_COMNT_HEAD)
            req_nxt_state = S_REQ_IDLE;
          else
            req_nxt_state = S_REQ_BST_PREPARE;
        end else
          req_nxt_state = req_cur_state;
      end
      default: req_nxt_state = S_REQ_IDLE;
    endcase
  end


  assign actv_addr_tseq_vld  = expr_addr_tseq_vld
                                &~(expr_addr_tseq_inatv
                                    |expr_addr_tseq_isclr |expr_addr_tseq_iswdup);
  assign expr_addr_tseq_head = expr_addr_tseq_data;
  assign expr_addr_tseq_body = expr_addr_tseq_data;
  assign cur_ongo_dmacid     = req_addr_head.dmacid;
  assign bst_stage_burst_size =   ({13{bst_stage[0]}} &obnd_first_burst_size)
                                | ({13{bst_stage[1]}} &bst_max_burst_size_r )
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

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bst_mid_burst_addr <= 65'h0;
    else if(~obnd_rslt_vld[2] &obnd_rslt_vld[1])
      bst_mid_burst_addr <= {1'b0,obnd_mid_burst_addr};
    else if(bst_stage[1] &(amst_rd_req&amst_rd_ack))
      bst_mid_burst_addr <= {1'b0,bst_mid_burst_addr[63:0]}
                              +{1'b0,51'h0,bst_max_burst_size_r};
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_max_burst_size <= 3'h0;
    else if(expr_addr_tseq_vld &expr_addr_tseq_rdy &~expr_addr_tseq_inatv
            &(expr_addr_tseq_head.seqt==`D_NVMC_DMA_COMNT_HEAD))
      lc_max_burst_size <= scfg_max_burst_size;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bst_max_burst_size_r <= 13'h0;
    else if(expr_addr_tseq_vld &expr_addr_tseq_rdy &~expr_addr_tseq_inatv
            &(expr_addr_tseq_head.seqt==`D_NVMC_DMA_COMNT_HEAD))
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

  assign bst_1st_cros_bndry[0] = |(expr_addr_tseq_body.addr[6:0] |expr_addr_tseq_body.size[6:0]);
  assign bst_1st_cros_bndry[1] = (expr_addr_tseq_body.addr[7]   |expr_addr_tseq_body.size[7]  );
  assign bst_1st_cros_bndry[2] = (expr_addr_tseq_body.addr[8]   |expr_addr_tseq_body.size[8]  );
  assign bst_1st_cros_bndry[3] = (expr_addr_tseq_body.addr[9]   |expr_addr_tseq_body.size[9]  );
  assign bst_1st_cros_bndry[4] = (expr_addr_tseq_body.addr[10]  |expr_addr_tseq_body.size[10] );
  assign bst_1st_cros_bndry[5] = (expr_addr_tseq_body.addr[11]  |expr_addr_tseq_body.size[11] );
  assign bst_1st_gt_bndry      = (expr_addr_tseq_body.size >bst_max_burst_size_r);

  always_comb begin
    case(lc_max_burst_size)
      3'h0:   bst_1st_rapid_fsble = ~ bst_1st_cros_bndry[0]  ;
      3'h1:   bst_1st_rapid_fsble = ~|bst_1st_cros_bndry[1:0];
      3'h2:   bst_1st_rapid_fsble = ~|bst_1st_cros_bndry[2:0];
      3'h3:   bst_1st_rapid_fsble = ~|bst_1st_cros_bndry[3:0];
      3'h4:   bst_1st_rapid_fsble = ~|bst_1st_cros_bndry[4:0];
      3'h5:   bst_1st_rapid_fsble = ~|bst_1st_cros_bndry[5:0];
      default:bst_1st_rapid_fsble = 1'b0;
    endcase
  end

  assign amst_rd_intid  = {{(INTIDW-2){1'b0}}, 1'b0, ~RD_HOST_MODE[0]};
  assign amst_rd_aruser = bus_rd_aruser[USERW-1:0];
  assign bst_req_full   = job_full;
  assign job_byte_num   = bst_req_din.byte_num;
  assign job_addr       = bst_req_din.addr;
  assign job_last       = bst_req_din.is_last;
  assign job_sideband   = bst_req_din.sideband;
  assign job_flush      = obuf_tseq_obit_raise;
  assign job_push       = bst_req_push;


  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      qlb_info_empty_d <= 1'b1;
    else
      qlb_info_empty_d <= qlb_info_empty;
  end

  assign bus_otsd_full  = (bus_otsd_cnt >= MAX_BUS_OTSD[3:0]);
  assign bus_otsd_empty = ~|bus_otsd_cnt;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bus_otsd_cnt <= 4'h0;
    else if(amst_rd_req &amst_rd_ack)
      if(~bus_rd_dvld &bus_rd_dvld_nxt)
        bus_otsd_cnt <= bus_otsd_cnt;
      else
        bus_otsd_cnt <= bus_otsd_cnt +1'b1;
    else if(~bus_rd_dvld &bus_rd_dvld_nxt)
      bus_otsd_cnt <= bus_otsd_cnt -1'b1;
  end




  assign inatv_flow_set   = (expr_addr_tseq_vld &expr_addr_tseq_rdy_nxt
                              &(expr_addr_tseq_inatv |expr_addr_tseq_isclr )
                              &~inatv_flow_ongo &~obuf_tseq_abor_req);
  assign inatv_flow_fade  = (  qlb_info_empty &(~obuf_tseq_actv_req)
                              &inatv_flow_ongo &expr_addr_tseq_vld &~expr_addr_tseq_iswdup
                              &(|(expr_addr_tseq_head.dmacid^inatv_flow_dmacid)) );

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
    else if(inatv_flow_set)
      inatv_flow_dmacid <= expr_addr_tseq_head.dmacid;
  end








  assign bus_rd_dvld_nxt   = (~qlb_info_empty) &amst_rd_avail &(amst_rd_retid==amst_rd_intid);
  assign ualgn_din_vld     = bus_rd_dvld;
  assign ualgn_din_data    = bus_rd_data;
  assign ualgn_din_parity  = bus_rd_parity;
  assign qlb_info_cmpl_pop = algn_dout_vld &algn_dout_last;
  assign qlb_info_obit_pop = obuf_tseq_obit_raise &obuf_tseq_obit_wait;
  assign qlb_info_pop      = qlb_info_cmpl_pop |qlb_info_obit_pop |qlb_info_pop_cngs;
  assign amst_rd_cnsum     = 1'b1;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bus_rd_dvld <= 1'b0;
    else
      bus_rd_dvld <= bus_rd_dvld_nxt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bus_rd_data <= {DATAW{1'b0}};
    else if(~qlb_info_empty)
      bus_rd_data <= amst_rd_data;
  end

  `ifdef D_NVMC_DMA_VZ_PARITY
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bus_rd_parity <= {DATA_BN{1'b0}};
    else if(~qlb_info_empty)
      bus_rd_parity <= amst_rd_parity;
  end
  `else
    assign bus_rd_parity = {DATA_BN{1'b0}};
  `endif

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bus_rd_resp <= 2'h0;
    else if(~qlb_info_empty)
      bus_rd_resp <= amst_rd_resp;
  end


  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      qlb_info_pop_cngs <= 1'b0;
    else if((qlb_info_cmpl_pop |qlb_info_pop_cngs) &qlb_info_obit_pop)
      qlb_info_pop_cngs <= 1'b1;
    else if(~(qlb_info_cmpl_pop |qlb_info_obit_pop))
      qlb_info_pop_cngs <= 1'b0;
  end




  assign push_en        = algn_dout_vld;
  assign push_data      = algn_dout_data;
  assign push_parity    = algn_dout_parity;
  assign push_seg       = dopre_info_seg_idx;
  assign dopre_info_set = (qlb_info_empty_d |qlb_info_pop_d) &~qlb_info_empty;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dopre_info_seg_idx <= {SEG_NUM_LOG2{1'b0}};
    else if(dopre_info_set)
      dopre_info_seg_idx <= qlb_info_dout.seg_idx;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dopre_info_dmacid <= {CID_W{1'b0}};
    else if(dopre_info_set)
      dopre_info_dmacid <= qlb_info_dout.dmacid;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      push_ptr <= {(SEG_DDEP_LOG2+1){1'b0}};
    else if(dopre_info_set)
      push_ptr <= {(SEG_DDEP_LOG2+1){1'b0}};
    else if(algn_dout_vld)
      push_ptr <= push_ptr +1'b1;
  end




  assign buserr_tseq_push = buserr_occurred &~buserr_tseq_full;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      buserr_occurred <= 1'b0;
    else if(buserr_tseq_push)
      buserr_occurred <= 1'b0;
    else if(bus_rd_dvld &(bus_rd_resp!=2'h0))
      buserr_occurred <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      buserr_tseq_din_s <= {BUSERR_TSEQW{1'b0}};
    end else if(bus_rd_dvld &(|bus_rd_resp)) begin
      buserr_tseq_din_s.dmacid <= dopre_info_dmacid;
    end
  end
  assign buserr_tseq_din = buserr_tseq_din_s;








  always_comb begin
    case(qlb_info_dout.md_size)
      3'h0:   qlb_info_meta_size = 8'd   8;
      3'h1:   qlb_info_meta_size = 8'd  16;
      3'h2:   qlb_info_meta_size = 8'd  32;
      3'h3:   qlb_info_meta_size = 8'd  64;
      3'h4:   qlb_info_meta_size = 8'd 128;
      default:qlb_info_meta_size = 8'd   8;
    endcase
  end

  assign obuf_tseq_actv_raise  = qlb_info_cmpl_pop
                                &(algn_dout_sideband.blk_type != BLK_TYPE_META);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_actv_raise_d <= 1'b0;
    else
      obuf_tseq_actv_raise_d <= obuf_tseq_actv_raise;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      qlb_info_pop_d <= 1'b0;
    else
      qlb_info_pop_d <= qlb_info_pop;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_actv_req <= 1'b0;
    else if(obuf_tseq_actv_raise)
      obuf_tseq_actv_req <= 1'b1;
    else if(obuf_tseq_push &(obuf_tseq_src_sel==OTSEQ_SEL_ACTV) &obuf_tseq_actv_req)
      obuf_tseq_actv_req <= 1'b0;
  end

  assign obuf_tseq_head_nxt.udata_size = 13'h0;
  assign obuf_tseq_head_nxt.udata_seg  = {{(2-SEG_NUM_LOG2){1'b0}},qlb_info_dout.seg_idx};
  assign obuf_tseq_head_nxt.udata_vld  = (algn_dout_sideband.blk_type!=BLK_TYPE_META);
  assign obuf_tseq_head_nxt.is_cmpr    = 1'b0;
  assign obuf_tseq_head_nxt.is_copy    = 1'b0;
  assign obuf_tseq_head_nxt.md_dix     = qlb_info_dout.md_dix;
  assign obuf_tseq_head_nxt.md_true    = qlb_info_dout.md_true;
  assign obuf_tseq_head_nxt.md_size    = qlb_info_dout.md_size;
  assign obuf_tseq_head_nxt.last_lba   = qlb_info_dout.last_lba;
  assign obuf_tseq_head_nxt.lbas_log2  = qlb_info_dout.lbas_log2;
  assign obuf_tseq_head_nxt.lba_ofst   = qlb_info_dout.lba_ofst;
  assign obuf_tseq_head_nxt.seqt       = `D_NVMC_DMA_COMNT_HEAD;
  assign obuf_tseq_head_nxt.dmacid     = qlb_info_dout.dmacid;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_actv_head0 <= {OBUF_TSEQW{1'b0}};
    else if(obuf_tseq_actv_raise)
      obuf_tseq_actv_head0 <= obuf_tseq_head_nxt;
    else if(obuf_tseq_actv_raise_d)
      obuf_tseq_actv_head0.udata_size <= algn_last_byte_num[12:0];
  end

  always_comb begin
    obuf_tseq_actv_head1 = obuf_tseq_actv_head0;
    if(obuf_tseq_actv_raise_d)
      obuf_tseq_actv_head1.udata_size = algn_last_byte_num[12:0];
    else
      obuf_tseq_actv_head1.udata_size =obuf_tseq_actv_head0.udata_size;
  end

  assign obuf_tseq_abor_raise = ( qlb_info_empty &inatv_flow_ongo
                                &~obuf_tseq_abor_req &~obuf_tseq_abor_done);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_abor_req <= 1'b0;
    else if(obuf_tseq_abor_raise)
      obuf_tseq_abor_req <= 1'b1;
    else if(obuf_tseq_push &(obuf_tseq_src_sel==OTSEQ_SEL_ABOR))
      obuf_tseq_abor_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_abor_cid <= {CID_W{1'b0}};
    else if(obuf_tseq_abor_raise)
      obuf_tseq_abor_cid <= inatv_flow_dmacid;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_abor_done <= 1'b0;
    else if(inatv_flow_set |obuf_tseq_abor_raise)
      obuf_tseq_abor_done <= 1'b0;
    else if(obuf_tseq_push &(obuf_tseq_src_sel==OTSEQ_SEL_ABOR))
      obuf_tseq_abor_done <= 1'b1;
  end

  assign qlb_info_dixmt_obit = (qlb_info_cmpl_pop &inatv_flow_ongo
                                  &(qlb_info_dout.dmacid==inatv_flow_dmacid)
                                  &(algn_dout_sideband.blk_type == BLK_TYPE_META));
  assign obuf_tseq_obit_raise = job_idle &~job_obusy

                                  &(obuf_tseq_obit_wait |qlb_info_dixmt_obit);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_obit_wait <= 1'b0;
    else if(req_addr_obit)
      obuf_tseq_obit_wait <= 1'b1;
    else if(obuf_tseq_obit_raise)
      obuf_tseq_obit_wait <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_obit_req <= 1'b0;
    else if(obuf_tseq_obit_raise)
      obuf_tseq_obit_req <= 1'b1;
    else if(obuf_tseq_push &(obuf_tseq_src_sel==OTSEQ_SEL_OBIT))
      obuf_tseq_obit_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_obit_head <= {OBUF_TSEQW{1'b0}};
    else if(obuf_tseq_obit_raise)
      obuf_tseq_obit_head <= obuf_tseq_head_nxt;
  end

  assign obuf_tseq_wdup_set   = (expr_addr_tseq_vld &expr_addr_tseq_rdy
                                &expr_addr_tseq_iswdup);
  assign obuf_tseq_wdup_raise = ~obuf_tseq_wdup_req &obuf_tseq_wdup_wait
                                &job_idle &~job_obusy;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_wdup_wait <= 1'b0;
    else if(obuf_tseq_wdup_set)
      obuf_tseq_wdup_wait <= 1'b1;
    else if(obuf_tseq_wdup_raise)
      obuf_tseq_wdup_wait <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_wdup_req <= 1'b0;
    else if(obuf_tseq_wdup_raise)
      obuf_tseq_wdup_req <= 1'b1;
    else if(obuf_tseq_push &(obuf_tseq_src_sel==OTSEQ_SEL_WDUP))
      obuf_tseq_wdup_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_wdup_part <= {WDUP_TSEQW{1'b0}};
    else if(obuf_tseq_wdup_set)
      obuf_tseq_wdup_part <= expr_addr_tseq_data[WDUP_TSEQW-1:0];
  end


  assign obuf_tseq_any_req =    obuf_tseq_actv_req
                              | obuf_tseq_obit_req
                              | obuf_tseq_abor_req
                              | obuf_tseq_wdup_req ;
  assign obuf_tseq_push_nxt = ~obuf_tseq_full &~obuf_tseq_push &obuf_tseq_any_req;
  assign obuf_tseq_src_sel_nxt =  obuf_tseq_actv_req? OTSEQ_SEL_ACTV:
                                  obuf_tseq_obit_req? OTSEQ_SEL_OBIT:
                                  obuf_tseq_abor_req? OTSEQ_SEL_ABOR:
                                  obuf_tseq_wdup_req? OTSEQ_SEL_WDUP:
                                    obuf_tseq_src_sel;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_push <= 1'b0;
    else
      obuf_tseq_push <= obuf_tseq_push_nxt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_din <= {OBUF_TSEQW{1'b0}};
    else if(obuf_tseq_push_nxt) begin
      case(obuf_tseq_src_sel_nxt)
        OTSEQ_SEL_ACTV: obuf_tseq_din <= obuf_tseq_actv_head1;
        OTSEQ_SEL_OBIT: obuf_tseq_din <= obuf_tseq_obit_head;
        OTSEQ_SEL_ABOR: obuf_tseq_din <= {{(OBUF_TSEQW-CID_W-4){1'b0}},
                                          `D_NVMC_DMA_COMNT_CLR,
                                          obuf_tseq_abor_cid};
        OTSEQ_SEL_WDUP: obuf_tseq_din <= {{(OBUF_TSEQW-WDUP_TSEQW){1'b0}},
                                          obuf_tseq_wdup_part};
        default: obuf_tseq_din <= {OBUF_TSEQW{1'b0}};
      endcase
    end else
      obuf_tseq_din <= obuf_tseq_din;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_src_sel <= 2'h0;
    else
      obuf_tseq_src_sel <= obuf_tseq_src_sel_nxt;
  end


  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_expect <= 1'b0;
    else if(expr_addr_tseq_vld)
      obuf_tseq_expect <= 1'b1;
    else if(obuf_tseq_expect &~addr_ldr_alive &qlb_info_empty
            &~obuf_tseq_full &(~obuf_tseq_any_req))
      obuf_tseq_expect <= 1'b0;
  end





generate if(RD_HOST_MODE[0]) begin: WHEN_RD_HOST

  logic                    dixmt_info_pred_set;
  logic                    dixmt_info_pred_vld;
  logic [SEG_NUM_LOG2-1:0] dixmt_info_pred_bseg;
  logic                    dixmt_info_cmpl_pop;
  logic                    dixmt_info_actv_set;
  logic                    dixmt_info_actv_vld;
  dixmt_info_t  dixmt_info_actv_obj     ;
  logic                    dixmt_info_actv_fade0;
  logic                    dixmt_info_actv_fade1;
  logic [11:0]             dixmt_cur_mdata_ofst;
  logic [12:0]             dixmt_nxt_mdata_ofst;
  logic                    dixmt_remn_al_empty;
  logic                    dixmt_mdata_cnsm;
  logic                    dixmt_info_obit_wait;

  assign req_dixmt_permit = ~(dixmt_info_actv_vld |dixmt_info_pred_vld);


  assign dixmt_info_pred_set = bst_req_push &bst_req_din.is_last
                                &(bst_req_din.sideband.blk_type==BLK_TYPE_META)
                                &(|bst_req_din.byte_num);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_info_pred_vld <= 1'b0;
    else if(dixmt_info_pred_set)
      dixmt_info_pred_vld <= 1'b1;
    else if(dixmt_info_actv_set)
      dixmt_info_pred_vld <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_info_pred_bseg <= {SEG_NUM_LOG2{1'b0}};
    else if(dixmt_info_pred_set)
      dixmt_info_pred_bseg <= qlb_info_din.seg_idx;
  end



  assign dixmt_info_cmpl_pop = qlb_info_cmpl_pop
                                &(algn_dout_sideband.blk_type==BLK_TYPE_META);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_info_actv_set <= 1'b0;
    else
      dixmt_info_actv_set <= dixmt_info_cmpl_pop;
  end

  assign dixmt_info_actv_fade0 = (dixmt_mdata_cnsm &dixmt_remn_al_empty);
  assign dixmt_info_actv_fade1 = (dixmt_info_actv_vld &dixmt_info_obit_wait);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_info_actv_vld <= 1'b0;
    else if(dixmt_info_actv_set)
      dixmt_info_actv_vld <= 1'b1;
    else if( dixmt_info_actv_fade0 |dixmt_info_actv_fade1 )
      dixmt_info_actv_vld <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      dixmt_info_actv_obj <= {DIXMT_IFOW{1'b0}};
    end else if(dixmt_info_cmpl_pop |dixmt_info_actv_set) begin
      dixmt_info_actv_obj.seg_idx  <= dixmt_info_actv_set? dixmt_info_actv_obj.seg_idx: qlb_info_dout.seg_idx[SEG_NUM_LOG2-1:0];
      dixmt_info_actv_obj.byte_num <= dixmt_info_actv_set? algn_last_byte_num[12:0]: dixmt_info_actv_obj.byte_num;
    end
  end



  assign dixmt_nxt_mdata_ofst = {1'b0,dixmt_cur_mdata_ofst}
                                  +{1'b0,4'h0,qlb_info_meta_size};
  assign dixmt_remn_al_empty = (dixmt_nxt_mdata_ofst == dixmt_info_actv_obj.byte_num);
  assign dixmt_mdata_cnsm =  dixmt_info_actv_vld &qlb_info_cmpl_pop
                              &qlb_info_dout.md_true &qlb_info_dout.md_dix
                              &(qlb_info_dout.blk_type!=BLK_TYPE_META);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_cur_mdata_ofst <= 12'h0;
    else if(dixmt_info_actv_fade0 |dixmt_info_actv_fade1)
      dixmt_cur_mdata_ofst <= 12'h0;
    else if(dixmt_mdata_cnsm)
      dixmt_cur_mdata_ofst <= dixmt_nxt_mdata_ofst[11:0];
  end

  assign obuf_tseq_head_nxt.is_obit   = (obuf_tseq_obit_wait &(qlb_info_dout.dmacid==req_addr_head.dmacid))
                                          |qlb_info_dixmt_obit;
  assign obuf_tseq_head_nxt.meta_vld  = qlb_info_dout.md_dix
                                          &(dixmt_info_pred_vld |dixmt_info_actv_vld);
  assign obuf_tseq_head_nxt.meta_seg  = qlb_info_dout.md_dix?
                        ( dixmt_info_actv_vld?
                            {{(2-SEG_NUM_LOG2){1'b0}}, dixmt_info_actv_obj.seg_idx}:
                            {{(2-SEG_NUM_LOG2){1'b0}}, dixmt_info_pred_bseg} ) :
                        {{(2-SEG_NUM_LOG2){1'b0}}, qlb_info_dout.seg_idx};
  assign obuf_tseq_head_nxt.meta_last = qlb_info_dout.md_dix
                                          &dixmt_info_actv_vld &dixmt_remn_al_empty;
  assign obuf_tseq_head_nxt.meta_ofst = qlb_info_dout.md_dix? dixmt_cur_mdata_ofst[11:3]: 9'h0;



  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dixmt_info_obit_wait <= 1'b0;
    else if(dixmt_info_actv_fade1)
      dixmt_info_obit_wait <= 1'b0;
    else if(inatv_flow_fade &(dixmt_info_pred_vld |dixmt_info_actv_vld))
      dixmt_info_obit_wait <= 1'b1;
  end


end else begin: WHEN_RD_MSUB
  assign req_dixmt_permit             = 1'b0;
  assign obuf_tseq_head_nxt.is_obit   = obuf_tseq_obit_wait;
  assign obuf_tseq_head_nxt.meta_vld  = 1'b0;
  assign obuf_tseq_head_nxt.meta_seg  = {{(2-SEG_NUM_LOG2){1'b0}},qlb_info_dout.seg_idx};
  assign obuf_tseq_head_nxt.meta_last = 1'b0;
  assign obuf_tseq_head_nxt.meta_ofst = 9'h0;
end
endgenerate




nvmc_dma_cmn_tseq_loader #(
  .PAYLD_DEPTH (ADDR_TSEQ_DEP         ),
  .PAYLD_TSEQW (ADDR_TSEQW            ),
  .ABDN_TSEQW  (ABDN_TSEQW            ),
  .TYPE_SIZE   (4                     ),
  .TYPE_HEAD   (`D_NVMC_DMA_COMNT_HEAD),
  .TYPE_WDUP   (`D_NVMC_DMA_COMNT_WDUP),
  .CID_W       (CID_W                 )
) addr_tseq_loader (
  .abdn_tseq_full   (abdn_tseq_full       ),
  .abdn_tseq_din    (abdn_tseq_din        ),
  .abdn_tseq_push   (abdn_tseq_push       ),
  .abdn_flush_en    (1'b0                 ),
  .payld_tseq_full  (addr_tseq_full       ),
  .payld_tseq_din   (addr_tseq_din        ),
  .payld_tseq_push  (addr_tseq_push       ),
  .expr_tseq_inatv  (expr_addr_tseq_inatv ),
  .expr_tseq_isclr  (expr_addr_tseq_isclr ),
  .expr_tseq_iswdup (expr_addr_tseq_iswdup),
  .expr_tseq_vld    (expr_addr_tseq_vld   ),
  .expr_tseq_rdy    (expr_addr_tseq_rdy   ),
  .expr_tseq_data   (expr_addr_tseq_data  ),
  .payld_suspend    (flow_tseq_suspd      ),
  .payld_alive      (addr_ldr_alive       ),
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
  .scfg_max_burst_size   (lc_max_burst_size    ),
  .clk                   (clk                  ),
  .rst_n                 (rst_n                )
);

nvmc_sync_fifo #(
  .WIDTH (QLB_IFOW),
  .DEPTH (4       )
) qlb_info_fifo (
  .clk      (clk           ),
  .rst_n    (rst_n         ),
  .push     (qlb_info_push ),
  .pop      (qlb_info_pop  ),
  .flush    (1'b0          ),
  .data_in  (qlb_info_din  ),
  .data_out (qlb_info_dout ),
  .empty    (qlb_info_empty),
  .full     (qlb_info_full ),
  .avail    ()
);





nvmc_read_aligner #(
  .DATAW     (DATAW      ),
  .SDBDW     (ALGNR_SDBDW),
  .JOB_DEPTH (16         )
) read_aligner (
  .job_push           (job_push          ),
  .job_full           (job_full          ),
  .job_byte_num       (job_byte_num      ),
  .job_addr           (job_addr          ),
  .job_last           (job_last          ),
  .job_sideband       (job_sideband      ),
  .job_flush          (job_flush         ),
  .job_empty          (job_empty         ),
  .job_idle           (job_idle          ),
  .job_obusy          (job_obusy         ),
  .ualgn_din_vld      (ualgn_din_vld     ),
  .ualgn_din_data     (ualgn_din_data    ),
  .ualgn_din_parity   (ualgn_din_parity  ),
  .algn_dout_vld      (algn_dout_vld     ),
  .algn_dout_data     (algn_dout_data    ),
  .algn_dout_parity   (algn_dout_parity  ),
  .algn_dout_sideband (algn_dout_sideband),
  .algn_dout_last     (algn_dout_last    ),
  .algn_last_byte_num (algn_last_byte_num),
  .clk                (clk               ),
  .rst_n              (rst_n             )
);




endmodule
