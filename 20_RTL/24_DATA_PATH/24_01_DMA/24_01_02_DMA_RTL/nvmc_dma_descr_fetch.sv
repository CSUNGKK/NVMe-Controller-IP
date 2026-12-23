module nvmc_dma_descr_fetch #(
  parameter INTIDW       = 16,
  parameter BUSERR_TSEQW = 16,
  parameter FSRC_W       = 3,
  parameter FSRC_NUM     = 8,
  parameter FID_W        = 11,
  parameter CID_W        = 16,
  parameter DATAW        = 256
)(
output reg [63:0]             amst_rd_addr,
output reg [6:0]              amst_rd_size,
output reg [INTIDW-1:0]       amst_rd_intid,
output                    amst_rd_aruser,
output reg                    amst_rd_req,
input                           amst_rd_ack,
input        [DATAW-1:0]        amst_rd_data,
input        [1:0]              amst_rd_resp,
input [INTIDW-1:0]       amst_rd_retid,
input                           amst_rd_avail,
output                    amst_rd_cnsum,
input                           hww_descr_empty,
input        [32*24-1:0]        hww_descr_din,
output reg                    hww_descr_pop,
output reg [63:0]             nvmwr_descr_addr,
output reg [FID_W-1:0]        nvmwr_descr_fch_idx,
output [CID_W-1:0]        nvmwr_descr_dmacid,
output reg [24*32-1:0]        nvmwr_descr_dws,
output reg                    nvmwr_descr_vckerr,
output reg                    nvmwr_descr_vld,
input                           nvmwr_descr_rdy,
output reg [63:0]             nvmrd_descr_addr,
output reg [FID_W-1:0]        nvmrd_descr_fch_idx,
output [CID_W-1:0]        nvmrd_descr_dmacid,
output reg [24*32-1:0]        nvmrd_descr_dws,
output reg                    nvmrd_descr_vckerr,
output reg                    nvmrd_descr_vld,
input                           nvmrd_descr_rdy,
input                           buserr_tseq_full,
output [BUSERR_TSEQW-1:0] buserr_tseq_din,
output reg                    buserr_tseq_push,
output reg [FID_W-1:0]        buserr_fch_idx,
input        [FSRC_W:0]         nvmwr_err_efsrc,
input                           nvmwr_err_ocurd,
input        [FSRC_W:0]         nvmrd_err_efsrc,
input                           nvmrd_err_ocurd,
input        [1:0]              csr_nvmwr_perfer,
input                           csr_nvmwr_hww_disab,
input                           csr_nvmwr_suspd_req,
output reg                    csr_nvmwr_suspd_ack,
input                           csr_nvmrd_suspd_req,
output reg                    csr_nvmrd_suspd_ack,
input        [FSRC_NUM-1:0]     csr_nvmwrx_fch_enab,
output reg [FSRC_NUM-1:0]     csr_nvmwrx_clr_enab,
output reg [FSRC_NUM-1:0]     csr_nvmwrx_slpng,
input        [FSRC_NUM-1:0]     csr_nvmwrx_wkup,
input        [FSRC_NUM-1:0]     csr_nvmwrx_addr_updt,
  input        [64*FSRC_NUM-1:0] csr_nvmwrx_baseaddr,
input        [FSRC_NUM-1:0]     csr_nvmrdx_fch_enab,
output reg [FSRC_NUM-1:0]     csr_nvmrdx_clr_enab,
output reg [FSRC_NUM-1:0]     csr_nvmrdx_slpng,
input        [FSRC_NUM-1:0]     csr_nvmrdx_wkup,
input        [FSRC_NUM-1:0]     csr_nvmrdx_addr_updt,
  input        [64*FSRC_NUM-1:0] csr_nvmrdx_baseaddr,
input                           csr_vld_chk_strict,
input                           clk,
input                           rst_n
);

  localparam df_NVMWR_TURN     = 1'b0;
  localparam df_NVMRD_TURN     = 1'b1;

  localparam [2:0] df_S_FETCH_IDLE = 3'd0;
  localparam [2:0] df_S_FETCH_ARB_TYPE = 3'd1;
  localparam [2:0] df_S_FETCH_ARB_SRC = 3'd2;
  localparam [2:0] df_S_FETCH_SPLIT_REQ = 3'd3;
  localparam [2:0] df_S_FETCH_REQ = 3'd4;
  reg  [2:0] df_fetch_cur_state, df_fetch_nxt_state;
  wire [INTIDW-1:0] df_amst_rd_retid_s;
  reg  [CID_W-1:0] df_buserr_tseq_dmacid;
  reg  [CID_W-1:0] df_nvmwr_descr_dmacid_s;
  reg  [CID_W-1:0] df_nvmrd_descr_dmacid_s;
  wire [767:0] df_hww_descr_din_s;
  wire [767:0] df_nvmwr_stdby_descr;
  wire [767:0] df_nvmrd_stdby_descr;
  reg  [767:0] df_nvmhww_stdby_descr;
  reg  [INTIDW-1:0] df_amst_rd_intid_nxt;
  genvar fsrc_i;
  reg [FSRC_NUM-1:0]       df_nvmwrx_fch_enab_loc;
  reg [FSRC_NUM-1:0]       df_nvmwrx_fch_req;
  wire [FSRC_NUM-1:0]       df_nvmwrx_fch_ack;
  reg [FID_W-1:0]          df_nvmwrx_fch_idx [FSRC_NUM-1:0];
  reg [FSRC_NUM-1:0]       df_nvmwrx_wkup_lch;
  wire [FSRC_NUM-1:0]       df_nvmwrx_wkup_com;
  reg [FSRC_NUM-1:0]       df_nvmwrx_rtn_parse_d;
  reg [FSRC_NUM-1:0]       df_nvmwrx_addr_updt_lch;
  wire [FSRC_NUM-1:0]       df_nvmwrx_addr_updt_ok;
  reg [63:0]               df_nvmwrx_fch_baseaddr [FSRC_NUM-1:0];
  reg [64:0]               df_nvmwrx_fch_curaddr [FSRC_NUM-1:0];
  wire df_nvmwr_fch_enab_loc;
  wire df_nvmwr_fch_req;
  wire [FSRC_W-1:0]         df_nvmwr_fch_src;
  wire df_nvmwr_fch_arb_done;
  wire [64:0]               df_nvmwr_fch_curaddr;
  reg df_nvmwr_fch_waiting;
  reg df_nvmwr_stdby_vld;
  wire df_nvmwr_stdby_descr_actv;
  reg [63:0]               df_nvmwr_stdby_addr;
  reg [FSRC_W-1:0]         df_nvmwr_stdby_fch_src;
  reg [FID_W-1:0]          df_nvmwr_stdby_fch_idx;
  wire [63:0]               df_nvmwr_stdby_new_ofst;
  reg [1:0]                df_nvmwr_rtn_data_cnt;
  wire df_nvmwr_rtn_done_nxt;
  reg df_nvmwr_rtn_done;
  wire df_nvmwr_rtn_parse;
  reg df_nvmwr_fch_buserr;
  wire df_nvmwr_fch_buserr_send;
  wire df_nvmwr_fwb_load;
  reg [FID_W-1:0]          df_nvmwr_fwb_snum;
  wire [31:0]               df_nvmwr_stdby_ldma_wr_dw8;
  wire [31:0]               df_nvmwr_stdby_ldma_wr_dw9;
  reg [3:0]                df_nvmwr_pps_lbas_bmp;
  reg [3:0]                df_nvmwr_pps_ms_bmp;
  reg [3:0]                df_nvmwr_pps_opr_mode_bmp;
  reg df_nvmwr_pps_ms_pis_equal;
  reg df_nvmwr_pps_lbdw_ualgn_lba;
  wire df_nvmwr_vck_trans_size;
  wire df_nvmwr_vck_lbdw_meta;
  wire df_nvmwr_vck_m_dptr_type;
  wire df_nvmwr_vck_m_sect_ofst;
  wire df_nvmwr_vck_m_dptr_type_m2;
  wire df_nvmwr_vck_m_sect_ofst_m2;
  wire df_nvmwr_vck_copy_eq_pi;
  wire df_nvmwr_vck_copy_ne_pi;
  wire df_nvmwr_vck_pi_but_type0;
  wire df_nvmwr_vck_md_size;
  wire df_nvmwr_vck_lbas_log2;
  wire df_nvmwr_vck_cmpr_pract;
  wire df_nvmwr_vck_ilgl_opr;
  reg df_nvmwr_vck_any_err;
  reg df_nvmhww_fch_busy;
  wire df_nvmhww_rtn_done_nxt;
  reg df_nvmhww_rtn_done;
  reg df_nvmhww_rtn_parse;
  reg df_nvmhww_stdby_vld;
  reg df_nvmwr_hww_enab_loc;
  reg df_nvmwr_src_sel;
  wire df_nvmwr_hwb_load;
  reg [3:0]                df_nvmhww_pps_lbas_bmp;
  reg [3:0]                df_nvmhww_pps_ms_bmp;
  reg df_nvmhww_pps_ms_pis_equal;
  reg df_nvmhww_pps_lbdw_ualgn_lba;
  wire df_nvmhww_vck_trans_size;
  wire df_nvmhww_vck_lbdw_meta;
  wire df_nvmhww_vck_m_dptr_type;
  wire df_nvmhww_vck_m_sect_ofst;
  wire df_nvmhww_vck_m_dptr_type_m2;
  wire df_nvmhww_vck_m_sect_ofst_m2;
  wire df_nvmhww_vck_copy_eq_pi;
  wire df_nvmhww_vck_copy_ne_pi;
  wire df_nvmhww_vck_pi_but_type0;
  wire df_nvmhww_vck_md_size;
  wire df_nvmhww_vck_lbas_log2;
  wire df_nvmhww_vck_cmpr_pract;
  wire df_nvmhww_vck_ilgl_opr;
  reg df_nvmhww_vck_any_err;
  reg [FSRC_NUM-1:0]       df_nvmrdx_fch_enab_loc;
  reg [FSRC_NUM-1:0]       df_nvmrdx_fch_req;
  wire [FSRC_NUM-1:0]       df_nvmrdx_fch_ack;
  reg [FID_W-1:0]          df_nvmrdx_fch_idx [FSRC_NUM-1:0];
  reg [FSRC_NUM-1:0]       df_nvmrdx_wkup_lch;
  wire [FSRC_NUM-1:0]       df_nvmrdx_wkup_com;
  reg [FSRC_NUM-1:0]       df_nvmrdx_rtn_parse_d;
  reg [FSRC_NUM-1:0]       df_nvmrdx_addr_updt_lch;
  wire [FSRC_NUM-1:0]       df_nvmrdx_addr_updt_ok;
  reg [63:0]               df_nvmrdx_fch_baseaddr [FSRC_NUM-1:0];
  reg [64:0]               df_nvmrdx_fch_curaddr [FSRC_NUM-1:0];
  wire df_nvmrd_fch_enab_loc;
  wire df_nvmrd_fch_req;
  wire [FSRC_W-1:0]         df_nvmrd_fch_src;
  wire df_nvmrd_fch_arb_done;
  wire [64:0]               df_nvmrd_fch_curaddr;
  reg df_nvmrd_fch_waiting;
  reg df_nvmrd_stdby_vld;
  wire df_nvmrd_stdby_descr_actv;
  reg [63:0]               df_nvmrd_stdby_addr;
  reg [FSRC_W-1:0]         df_nvmrd_stdby_fch_src;
  reg [FID_W-1:0]          df_nvmrd_stdby_fch_idx;
  wire [63:0]               df_nvmrd_stdby_new_ofst;
  reg [1:0]                df_nvmrd_rtn_data_cnt;
  wire df_nvmrd_rtn_done_nxt;
  reg df_nvmrd_rtn_done;
  wire df_nvmrd_rtn_parse;
  reg df_nvmrd_fch_buserr;
  wire df_nvmrd_fch_buserr_send;
  wire df_nvmrd_fwb_load;
  reg [FID_W-1:0]          df_nvmrd_fwb_snum;
  wire [31:0]               df_nvmrd_stdby_ldma_wr_dw8;
  wire [31:0]               df_nvmrd_stdby_ldma_wr_dw9;
  reg [3:0]                df_nvmrd_pps_lbas_bmp;
  reg [3:0]                df_nvmrd_pps_ms_bmp;
  reg [3:0]                df_nvmrd_pps_opr_mode_bmp;
  reg df_nvmrd_pps_ms_pis_equal;
  reg df_nvmrd_pps_lbdw_ualgn_lba;
  wire df_nvmrd_vck_trans_size;
  wire df_nvmrd_vck_lbdw_meta;
  wire df_nvmrd_vck_m_dptr_type;
  wire df_nvmrd_vck_m_sect_ofst;
  wire df_nvmrd_vck_m_dptr_type_m2;
  wire df_nvmrd_vck_m_sect_ofst_m2;
  wire df_nvmrd_vck_copy_eq_pi;
  wire df_nvmrd_vck_copy_ne_pi;
  wire df_nvmrd_vck_pi_but_type0;
  wire df_nvmrd_vck_md_size;
  wire df_nvmrd_vck_lbas_log2;
  wire df_nvmrd_vck_cmpr_pract;
  wire df_nvmrd_vck_ilgl_opr;
  reg df_nvmrd_vck_any_err;
  reg df_fch_rr_turn;
  reg df_fch_rr_turn_nxt;
  reg df_fch_hit_turn;
  reg df_fch_hit_turn_nxt;
  reg [FSRC_NUM-1:0]       df_fch_hit_src_bmp;
  reg [FSRC_NUM-1:0]       df_fch_hit_src_bmp_nxt;
  reg [FSRC_W-1:0]         df_rtn_hit_src;
  reg df_amst_rd_req_nxt;
  reg [64:0]               df_amst_rd_addr_nxt;
  reg [12:0]               df_amst_rd_size_nxt;
  wire [63:0]               df_bus_end_raddr;
  wire df_bus_4k_cross;
  reg df_bus_4k_crossed;
  reg df_bus_4k_crossed_nxt;
  reg df_bus_req_first_issue;
  reg df_bus_req_last_issue;
  wire df_buserr_send_sel;
  wire df_buserr_send_hit;






  always @(posedge clk or negedge rst_n) begin : df_fsm_cur_blk
    if (!rst_n) begin
      df_fetch_cur_state <= df_S_FETCH_IDLE;
      df_fch_rr_turn     <= 1'b0;
      df_fch_hit_turn    <= 1'b0;
      df_fch_hit_src_bmp <= {FSRC_NUM{1'b0}};
      amst_rd_req        <= 1'b0;
      amst_rd_addr       <= 64'h0;
      amst_rd_size       <= 7'h0;
      amst_rd_intid      <= {INTIDW{1'b0}};
      df_bus_4k_crossed  <= 1'b0;
    end else begin
      df_fetch_cur_state <= df_fetch_nxt_state;
      df_fch_rr_turn     <= df_fch_rr_turn_nxt;
      df_fch_hit_turn    <= df_fch_hit_turn_nxt;
      df_fch_hit_src_bmp <= df_fch_hit_src_bmp_nxt;
      amst_rd_req        <= df_amst_rd_req_nxt;
      amst_rd_addr       <= df_amst_rd_addr_nxt[63:0];
      amst_rd_size       <= df_amst_rd_size_nxt[6:0];
      amst_rd_intid      <= df_amst_rd_intid_nxt;
      df_bus_4k_crossed  <= df_bus_4k_crossed_nxt;
    end
  end

  always @* begin : df_fsm_nxt_blk
    df_bus_req_first_issue = 1'b0;
    df_bus_req_last_issue  = 1'b0;
    df_fetch_nxt_state     = df_fetch_cur_state;
    df_fch_rr_turn_nxt     = ~df_fch_hit_turn;
    df_fch_hit_turn_nxt    = df_fch_hit_turn;
    df_fch_hit_src_bmp_nxt = df_fch_hit_src_bmp;
    df_amst_rd_addr_nxt    = {1'b0, amst_rd_addr};
    df_amst_rd_req_nxt     = amst_rd_req;
    df_amst_rd_intid_nxt   = amst_rd_intid;
    df_amst_rd_size_nxt    = {6'h0, amst_rd_size};
    df_bus_4k_crossed_nxt  = df_bus_4k_crossed;
    case (df_fetch_cur_state)
      df_S_FETCH_IDLE: begin
        if ((~df_fch_rr_turn | ~df_nvmrd_fch_req) & df_nvmwr_fch_req) begin
          df_fetch_nxt_state  = df_S_FETCH_ARB_TYPE;
          df_fch_hit_turn_nxt = df_NVMWR_TURN;
        end else if ((~df_nvmwr_fch_req | df_fch_rr_turn) & df_nvmrd_fch_req) begin
          df_fetch_nxt_state  = df_S_FETCH_ARB_TYPE;
          df_fch_hit_turn_nxt = df_NVMRD_TURN;
        end
        df_bus_4k_crossed_nxt = 1'b0;
      end
      df_S_FETCH_ARB_TYPE: begin
        df_fetch_nxt_state = df_S_FETCH_ARB_SRC;
        df_amst_rd_intid_nxt[0] = df_fch_hit_turn;
        if (df_fch_hit_turn) begin
          df_fch_hit_src_bmp_nxt = df_nvmrdx_fch_ack;
          df_amst_rd_intid_nxt[FSRC_W:1] = df_nvmrd_fch_src;
          df_amst_rd_addr_nxt = df_nvmrd_fch_curaddr;
        end else begin
          df_fch_hit_src_bmp_nxt = df_nvmwrx_fch_ack;
          df_amst_rd_intid_nxt[FSRC_W:1] = df_nvmwr_fch_src;
          df_amst_rd_addr_nxt = df_nvmwr_fch_curaddr;
        end
      end
      df_S_FETCH_ARB_SRC: begin
        df_amst_rd_req_nxt = 1'b1;
        if (df_bus_4k_cross) begin
          df_fetch_nxt_state = df_S_FETCH_SPLIT_REQ;
          df_amst_rd_intid_nxt[FSRC_W+1] = 1'b0;
          df_amst_rd_size_nxt  = 13'h1000 - amst_rd_addr[12:0];
          df_bus_4k_crossed_nxt = 1'b1;
        end else begin
          df_fetch_nxt_state = df_S_FETCH_REQ;
          df_amst_rd_intid_nxt[FSRC_W+1] = 1'b1;
          df_amst_rd_size_nxt  = 13'd96;
          df_bus_4k_crossed_nxt = 1'b0;
        end
      end
      df_S_FETCH_SPLIT_REQ: begin
        if (amst_rd_ack) begin
          df_fetch_nxt_state = df_S_FETCH_REQ;
          df_bus_req_first_issue = 1'b1;
          df_amst_rd_addr_nxt = {1'b0, amst_rd_addr} + {1'b0, 57'h0, amst_rd_size};
          df_amst_rd_req_nxt = 1'b1;
          df_amst_rd_intid_nxt[FSRC_W+1] = 1'b1;
          df_amst_rd_size_nxt = 13'd96 - {6'h0, amst_rd_size};
        end
      end
      df_S_FETCH_REQ: begin
        if (amst_rd_ack) begin
          df_fetch_nxt_state = df_S_FETCH_IDLE;
          df_amst_rd_req_nxt = 1'b0;
          df_bus_req_first_issue = ~df_bus_4k_crossed;
          df_bus_req_last_issue  = 1'b1;
        end
      end
      default: df_fetch_nxt_state = df_fetch_cur_state;
    endcase
  end

  assign df_amst_rd_retid_s = amst_rd_retid;
  assign amst_rd_cnsum      = 1'b1;


generate
  for (fsrc_i = 0; fsrc_i < FSRC_NUM; fsrc_i = fsrc_i + 1) begin : df_src_lane
    assign df_nvmwrx_addr_updt_ok[fsrc_i] = (~df_nvmwrx_fch_enab_loc[fsrc_i]) &
          (df_nvmwrx_addr_updt_lch[fsrc_i] | csr_nvmwrx_addr_updt[fsrc_i]);
    assign df_nvmrdx_addr_updt_ok[fsrc_i] = (~df_nvmrdx_fch_enab_loc[fsrc_i]) &
          (df_nvmrdx_addr_updt_lch[fsrc_i] | csr_nvmrdx_addr_updt[fsrc_i]);
    assign df_nvmwrx_wkup_com[fsrc_i] = csr_nvmwrx_wkup[fsrc_i] | df_nvmwrx_wkup_lch[fsrc_i];
    assign df_nvmrdx_wkup_com[fsrc_i] = csr_nvmrdx_wkup[fsrc_i] | df_nvmrdx_wkup_lch[fsrc_i];

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        df_nvmwrx_fch_enab_loc[fsrc_i]    <= 1'b0;
        df_nvmwrx_addr_updt_lch[fsrc_i]   <= 1'b0;
        df_nvmwrx_fch_baseaddr[fsrc_i]    <= 64'h0;
        df_nvmwrx_fch_req[fsrc_i]         <= 1'b0;
        df_nvmwrx_fch_idx[fsrc_i]         <= {FID_W{1'b0}};
        df_nvmwrx_fch_curaddr[fsrc_i]     <= 65'h0;
        csr_nvmwrx_slpng[fsrc_i]          <= 1'b0;
        df_nvmwrx_rtn_parse_d[fsrc_i]     <= 1'b0;
        df_nvmwrx_wkup_lch[fsrc_i]        <= 1'b0;
        csr_nvmwrx_clr_enab[fsrc_i]       <= 1'b0;
        df_nvmrdx_fch_enab_loc[fsrc_i]    <= 1'b0;
        df_nvmrdx_addr_updt_lch[fsrc_i]   <= 1'b0;
        df_nvmrdx_fch_baseaddr[fsrc_i]    <= 64'h0;
        df_nvmrdx_fch_req[fsrc_i]         <= 1'b0;
        df_nvmrdx_fch_idx[fsrc_i]         <= {FID_W{1'b0}};
        df_nvmrdx_fch_curaddr[fsrc_i]     <= 65'h0;
        csr_nvmrdx_slpng[fsrc_i]          <= 1'b0;
        df_nvmrdx_rtn_parse_d[fsrc_i]     <= 1'b0;
        df_nvmrdx_wkup_lch[fsrc_i]        <= 1'b0;
        csr_nvmrdx_clr_enab[fsrc_i]       <= 1'b0;
      end else begin

        if (csr_nvmwrx_clr_enab[fsrc_i])
          df_nvmwrx_fch_enab_loc[fsrc_i] <= 1'b0;
        else if (df_fetch_nxt_state == df_S_FETCH_IDLE)
          df_nvmwrx_fch_enab_loc[fsrc_i] <= csr_nvmwrx_fch_enab[fsrc_i];

        if (df_nvmwrx_addr_updt_ok[fsrc_i] |
           (df_nvmwrx_fch_enab_loc[fsrc_i] & csr_nvmwrx_addr_updt[fsrc_i]))
          df_nvmwrx_addr_updt_lch[fsrc_i] <= ~df_nvmwrx_addr_updt_ok[fsrc_i];

        if (df_nvmwrx_addr_updt_ok[fsrc_i])
          df_nvmwrx_fch_baseaddr[fsrc_i] <=
              {csr_nvmwrx_baseaddr[fsrc_i*64+5 +: 59], 5'h0};

        if ((amst_rd_req & (df_fch_hit_turn == df_NVMWR_TURN)) |
           (df_nvmwrx_fch_enab_loc[fsrc_i] & ~df_nvmwr_stdby_vld))
          df_nvmwrx_fch_req[fsrc_i] <=
              (amst_rd_req & (df_fch_hit_turn == df_NVMWR_TURN)) ? 1'b0 :
              (~(df_nvmwr_fch_waiting | df_nvmwr_fch_buserr | csr_nvmwr_suspd_req) &
               (~csr_nvmwrx_slpng[fsrc_i] |
                (csr_nvmwrx_slpng[fsrc_i] & df_nvmwrx_wkup_com[fsrc_i])));

        if (df_nvmwrx_addr_updt_ok[fsrc_i])
          df_nvmwrx_fch_idx[fsrc_i] <= {FID_W{1'b0}};
        else if (df_nvmwr_rtn_parse & df_nvmwr_stdby_descr_actv &
                 (df_rtn_hit_src == fsrc_i[FSRC_W-1:0]))
          df_nvmwrx_fch_idx[fsrc_i] <= df_nvmwr_stdby_descr[1] ?
              df_nvmwr_stdby_descr[FID_W+63:64] :
              df_nvmwrx_fch_idx[fsrc_i] + 1'b1;

        if (df_nvmwrx_addr_updt_ok[fsrc_i])
          df_nvmwrx_fch_curaddr[fsrc_i] <=
              {1'b0, csr_nvmwrx_baseaddr[fsrc_i*64+5 +: 59], 5'h0};
        else if (df_nvmwr_rtn_parse & df_nvmwr_stdby_descr_actv &
                 (df_rtn_hit_src == fsrc_i[FSRC_W-1:0]))
          df_nvmwrx_fch_curaddr[fsrc_i] <= df_nvmwr_stdby_descr[1] ?
              ({1'b0, df_nvmwrx_fch_baseaddr[fsrc_i]} +
               {1'b0, df_nvmwr_stdby_new_ofst}) :
              ({1'b0, df_nvmwrx_fch_curaddr[fsrc_i][63:0]} + 7'd96);

        if ((df_nvmwr_rtn_parse & (df_rtn_hit_src == fsrc_i[FSRC_W-1:0])) |
            df_nvmwrx_wkup_com[fsrc_i])
          csr_nvmwrx_slpng[fsrc_i] <= df_nvmwrx_wkup_com[fsrc_i] ? 1'b0 :
              ((~df_nvmwr_stdby_descr_actv) | df_nvmwr_stdby_descr[2]);

        df_nvmwrx_rtn_parse_d[fsrc_i] <=
            df_nvmwr_rtn_parse & (df_rtn_hit_src == fsrc_i[FSRC_W-1:0]);

        if ((~csr_nvmwrx_slpng[fsrc_i] & csr_nvmwrx_wkup[fsrc_i]) |
            df_nvmwrx_rtn_parse_d[fsrc_i])
          df_nvmwrx_wkup_lch[fsrc_i] <=
              (~csr_nvmwrx_slpng[fsrc_i] & csr_nvmwrx_wkup[fsrc_i]);

        if ((df_nvmwrx_fch_enab_loc[fsrc_i] & (df_nvmwr_rtn_done | nvmwr_err_ocurd)) |
            (csr_nvmwrx_clr_enab[fsrc_i] & ~csr_nvmwrx_fch_enab[fsrc_i]))
          csr_nvmwrx_clr_enab[fsrc_i] <= (~csr_nvmwrx_fch_enab[fsrc_i]) ? 1'b0 :
              (df_nvmwrx_fch_enab_loc[fsrc_i] &
               ((df_nvmwr_rtn_done & df_nvmwr_fch_buserr) |
                (nvmwr_err_ocurd & (nvmwr_err_efsrc == {1'b0, fsrc_i[FSRC_W-1:0]}))));


        if (csr_nvmrdx_clr_enab[fsrc_i])
          df_nvmrdx_fch_enab_loc[fsrc_i] <= 1'b0;
        else if (df_fetch_nxt_state == df_S_FETCH_IDLE)
          df_nvmrdx_fch_enab_loc[fsrc_i] <= csr_nvmrdx_fch_enab[fsrc_i];

        if (df_nvmrdx_addr_updt_ok[fsrc_i] |
           (df_nvmrdx_fch_enab_loc[fsrc_i] & csr_nvmrdx_addr_updt[fsrc_i]))
          df_nvmrdx_addr_updt_lch[fsrc_i] <= ~df_nvmrdx_addr_updt_ok[fsrc_i];

        if (df_nvmrdx_addr_updt_ok[fsrc_i])
          df_nvmrdx_fch_baseaddr[fsrc_i] <=
              {csr_nvmrdx_baseaddr[fsrc_i*64+5 +: 59], 5'h0};

        if ((amst_rd_req & (df_fch_hit_turn == df_NVMRD_TURN)) |
           (df_nvmrdx_fch_enab_loc[fsrc_i] & ~df_nvmrd_stdby_vld))
          df_nvmrdx_fch_req[fsrc_i] <=
              (amst_rd_req & (df_fch_hit_turn == df_NVMRD_TURN)) ? 1'b0 :
              (~(df_nvmrd_fch_waiting | df_nvmrd_fch_buserr | csr_nvmrd_suspd_req) &
               (~csr_nvmrdx_slpng[fsrc_i] |
                (csr_nvmrdx_slpng[fsrc_i] & df_nvmrdx_wkup_com[fsrc_i])));

        if (df_nvmrdx_addr_updt_ok[fsrc_i])
          df_nvmrdx_fch_idx[fsrc_i] <= {FID_W{1'b0}};
        else if (df_nvmrd_rtn_parse & df_nvmrd_stdby_descr_actv &
                 (df_rtn_hit_src == fsrc_i[FSRC_W-1:0]))
          df_nvmrdx_fch_idx[fsrc_i] <= df_nvmrd_stdby_descr[1] ?
              df_nvmrd_stdby_descr[FID_W+63:64] :
              df_nvmrdx_fch_idx[fsrc_i] + 1'b1;

        if (df_nvmrdx_addr_updt_ok[fsrc_i])
          df_nvmrdx_fch_curaddr[fsrc_i] <=
              {1'b0, csr_nvmrdx_baseaddr[fsrc_i*64+5 +: 59], 5'h0};
        else if (df_nvmrd_rtn_parse & df_nvmrd_stdby_descr_actv &
                 (df_rtn_hit_src == fsrc_i[FSRC_W-1:0]))
          df_nvmrdx_fch_curaddr[fsrc_i] <= df_nvmrd_stdby_descr[1] ?
              ({1'b0, df_nvmrdx_fch_baseaddr[fsrc_i]} +
               {1'b0, df_nvmrd_stdby_new_ofst}) :
              ({1'b0, df_nvmrdx_fch_curaddr[fsrc_i][63:0]} + 7'd96);

        if ((df_nvmrd_rtn_parse & (df_rtn_hit_src == fsrc_i[FSRC_W-1:0])) |
            df_nvmrdx_wkup_com[fsrc_i])
          csr_nvmrdx_slpng[fsrc_i] <= df_nvmrdx_wkup_com[fsrc_i] ? 1'b0 :
              ((~df_nvmrd_stdby_descr_actv) | df_nvmrd_stdby_descr[2]);

        df_nvmrdx_rtn_parse_d[fsrc_i] <=
            df_nvmrd_rtn_parse & (df_rtn_hit_src == fsrc_i[FSRC_W-1:0]);

        if ((~csr_nvmrdx_slpng[fsrc_i] & csr_nvmrdx_wkup[fsrc_i]) |
            df_nvmrdx_rtn_parse_d[fsrc_i])
          df_nvmrdx_wkup_lch[fsrc_i] <=
              (~csr_nvmrdx_slpng[fsrc_i] & csr_nvmrdx_wkup[fsrc_i]);

        if ((df_nvmrdx_fch_enab_loc[fsrc_i] & (df_nvmrd_rtn_done | nvmrd_err_ocurd)) |
            (csr_nvmrdx_clr_enab[fsrc_i] & ~csr_nvmrdx_fch_enab[fsrc_i]))
          csr_nvmrdx_clr_enab[fsrc_i] <= (~csr_nvmrdx_fch_enab[fsrc_i]) ? 1'b0 :
              (df_nvmrdx_fch_enab_loc[fsrc_i] &
               ((df_nvmrd_rtn_done & df_nvmrd_fch_buserr) |
                (nvmrd_err_ocurd & (nvmrd_err_efsrc == {1'b0, fsrc_i[FSRC_W-1:0]}))));
      end
    end
  end
endgenerate


  assign df_nvmwr_fch_enab_loc = |df_nvmwrx_fch_enab_loc;
  assign df_nvmwr_fch_req      = |df_nvmwrx_fch_req;
  assign df_nvmwr_fch_arb_done = df_nvmwr_rtn_done;
  assign df_nvmwr_stdby_new_ofst =
      ({{(64-17){1'b0}}, df_nvmwr_stdby_descr[74:64], 6'h0} +
       {{(64-16){1'b0}}, df_nvmwr_stdby_descr[74:64], 5'h0});
  assign df_nvmwr_rtn_done_nxt = amst_rd_avail & (~df_amst_rd_retid_s[0]) &
                                 (df_nvmwr_rtn_data_cnt == 2'h2);
  assign df_nvmwr_stdby_descr_actv = ~df_nvmwr_stdby_descr[32] & df_nvmwr_stdby_descr[0];
  assign df_nvmwr_rtn_parse = df_nvmwr_rtn_done & (~df_nvmwr_fch_buserr);

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      csr_nvmwr_suspd_ack         <= 1'b0;
      df_nvmwr_fch_waiting        <= 1'b0;
      df_nvmwr_rtn_data_cnt       <= 2'h0;
      df_nvmwr_stdby_vld          <= 1'b0;
      df_nvmwr_stdby_addr         <= 64'h0;
      df_nvmwr_stdby_fch_src      <= {FSRC_W{1'b0}};
      df_nvmwr_stdby_fch_idx      <= {FID_W{1'b0}};
      df_nvmwr_rtn_done           <= 1'b0;
      df_nvmwr_pps_lbas_bmp       <= 4'h0;
      df_nvmwr_pps_ms_bmp         <= 4'h0;
      df_nvmwr_pps_opr_mode_bmp   <= 4'h0;
      df_nvmwr_pps_ms_pis_equal   <= 1'b0;
      df_nvmwr_pps_lbdw_ualgn_lba <= 1'b0;
      df_nvmwr_vck_any_err        <= 1'b0;
      df_nvmwr_fch_buserr         <= 1'b0;
    end else begin
      csr_nvmwr_suspd_ack <= csr_nvmwr_suspd_req;

      if ((df_fch_hit_turn == df_NVMWR_TURN) & df_bus_req_last_issue)
        df_nvmwr_fch_waiting <= 1'b1;
      else if (df_nvmwr_rtn_done)
        df_nvmwr_fch_waiting <= 1'b0;

      if ((df_fch_hit_turn == df_NVMWR_TURN) & df_bus_req_first_issue)
        df_nvmwr_rtn_data_cnt <= 2'h0;
      else if (amst_rd_avail & (~df_amst_rd_retid_s[0]) &
               (df_nvmwr_rtn_data_cnt != 2'h3))
        df_nvmwr_rtn_data_cnt <= df_nvmwr_rtn_data_cnt + 1'b1;

      if (df_nvmwr_rtn_parse & df_nvmwr_stdby_descr_actv)
        df_nvmwr_stdby_vld <= 1'b1;
      else if (df_nvmwr_fwb_load)
        df_nvmwr_stdby_vld <= 1'b0;

      if (df_nvmwr_rtn_done_nxt) begin
        df_nvmwr_stdby_addr    <= df_nvmwrx_fch_curaddr[df_rtn_hit_src][63:0];
        df_nvmwr_stdby_fch_src <= df_rtn_hit_src;
        df_nvmwr_stdby_fch_idx <= df_nvmwrx_fch_idx[df_rtn_hit_src];

        df_nvmwr_pps_lbas_bmp <= {
            (df_nvmwr_stdby_descr[11:9] == 3'h3),
            (df_nvmwr_stdby_descr[11:9] == 3'h2),
            (df_nvmwr_stdby_descr[11:9] == 3'h1),
            (df_nvmwr_stdby_descr[11:9] == 3'h0) };
        df_nvmwr_pps_ms_bmp <= {
            (df_nvmwr_stdby_descr[18:16] == 3'h3),
            (df_nvmwr_stdby_descr[18:16] == 3'h2),
            (df_nvmwr_stdby_descr[18:16] == 3'h1),
            (df_nvmwr_stdby_descr[18:16] == 3'h0) };
        df_nvmwr_pps_opr_mode_bmp <= {
            (df_nvmwr_stdby_descr[5:4] == 2'h3),
            (df_nvmwr_stdby_descr[5:4] == 2'h2),
            (df_nvmwr_stdby_descr[5:4] == 2'h1),
            (df_nvmwr_stdby_descr[5:4] == 2'h0) };
        df_nvmwr_pps_ms_pis_equal <=
            ((df_nvmwr_stdby_descr[18:16] == 3'h0) &
             ~(df_nvmwr_stdby_descr[79] ^ df_nvmwr_stdby_descr[78])) |
            ((df_nvmwr_stdby_descr[18:16] == 3'h1) &
             (df_nvmwr_stdby_descr[79] ^ df_nvmwr_stdby_descr[78]));
        df_nvmwr_pps_lbdw_ualgn_lba <=
            ((df_nvmwr_stdby_descr[11:9] == 3'h0) &
             ~(&df_nvmwr_stdby_descr[390:384])) |
            ((df_nvmwr_stdby_descr[11:9] == 3'h1) &
             ~(&df_nvmwr_stdby_descr[391:384])) |
            ((df_nvmwr_stdby_descr[11:9] == 3'h2) &
             ~(&df_nvmwr_stdby_descr[392:384])) |
            ((df_nvmwr_stdby_descr[11:9] == 3'h3) &
             ~(&df_nvmwr_stdby_descr[393:384]));
      end

      if (df_nvmwr_fch_waiting)
        df_nvmwr_rtn_done <= df_nvmwr_rtn_done_nxt;

      if (df_nvmwr_rtn_parse)
        df_nvmwr_vck_any_err <=
            df_nvmwr_vck_trans_size | df_nvmwr_vck_lbdw_meta |
            df_nvmwr_vck_m_dptr_type | df_nvmwr_vck_m_sect_ofst |
            df_nvmwr_vck_m_dptr_type_m2 | df_nvmwr_vck_m_sect_ofst_m2 |
            df_nvmwr_vck_copy_eq_pi | df_nvmwr_vck_copy_ne_pi |
            df_nvmwr_vck_pi_but_type0 | df_nvmwr_vck_md_size |
            df_nvmwr_vck_lbas_log2 | df_nvmwr_vck_cmpr_pract |
            df_nvmwr_vck_ilgl_opr;

      if (amst_rd_avail & (~df_amst_rd_retid_s[0]) & (amst_rd_resp != 2'h0))
        df_nvmwr_fch_buserr <= 1'b1;
      else if (df_nvmwr_fch_buserr_send)
        df_nvmwr_fch_buserr <= 1'b0;
    end
  end

  nvmc_dma_descr_stage u_df_wr_stage (
    .clk          (clk),
    .rst_n        (rst_n),
    .i_stage_hit  (amst_rd_avail & ~df_amst_rd_retid_s[0]),
    .i_stage_cnt  (df_nvmwr_rtn_data_cnt),
    .i_stage_data (amst_rd_data),
    .o_descr      (df_nvmwr_stdby_descr)
  );

  assign df_nvmwr_stdby_ldma_wr_dw9 = df_nvmwr_stdby_descr[191:160];
  assign df_nvmwr_stdby_ldma_wr_dw8 = df_nvmwr_stdby_descr[159:128];
  assign df_nvmwr_vck_trans_size = (|df_nvmwr_stdby_descr[415:410]) ||
      (~df_nvmwr_stdby_descr[12] & (|df_nvmwr_stdby_descr[409:400]));
  assign df_nvmwr_vck_lbdw_meta = df_nvmwr_stdby_descr[12] &
      df_nvmwr_pps_lbdw_ualgn_lba & df_nvmwr_stdby_descr[15];
  assign df_nvmwr_vck_m_dptr_type = (~df_nvmwr_stdby_descr[318]) &
      (|df_nvmwr_stdby_descr[258:256]);
  assign df_nvmwr_vck_m_sect_ofst = (df_nvmwr_stdby_descr[319:318] == 2'h1) & (
      (df_nvmwr_pps_lbas_bmp[3] & (|df_nvmwr_stdby_descr[290:288])) |
      (df_nvmwr_pps_lbas_bmp[2] & (|df_nvmwr_stdby_descr[290:289])) |
      (df_nvmwr_pps_lbas_bmp[1] & df_nvmwr_stdby_descr[290]));
  assign df_nvmwr_vck_m_dptr_type_m2 =
      (~df_nvmwr_stdby_ldma_wr_dw9[30]) &
      (|df_nvmwr_stdby_ldma_wr_dw8[2:0]) & df_nvmwr_pps_opr_mode_bmp[2];
  assign df_nvmwr_vck_m_sect_ofst_m2 =
      (df_nvmwr_stdby_ldma_wr_dw9[31:30] == 2'h1) &
      ((df_nvmwr_pps_lbas_bmp[3] & (|df_nvmwr_stdby_ldma_wr_dw9[2:0])) |
       (df_nvmwr_pps_lbas_bmp[2] & (|df_nvmwr_stdby_ldma_wr_dw9[2:1])) |
       (df_nvmwr_pps_lbas_bmp[1] & df_nvmwr_stdby_ldma_wr_dw9[2])) &
      df_nvmwr_pps_opr_mode_bmp[2];
  assign df_nvmwr_vck_copy_ne_pi = ~df_nvmwr_pps_ms_pis_equal &
      df_nvmwr_pps_opr_mode_bmp[2] &
      ((df_nvmwr_stdby_descr[22] ^ df_nvmwr_stdby_descr[23]) |
       (df_nvmwr_stdby_descr[22] & df_nvmwr_stdby_descr[23] &
        (df_nvmwr_stdby_descr[419] ^ df_nvmwr_stdby_descr[423])));
  assign df_nvmwr_vck_copy_eq_pi = df_nvmwr_pps_ms_pis_equal &
      df_nvmwr_pps_opr_mode_bmp[2] &
      ((df_nvmwr_stdby_descr[22] & ~df_nvmwr_stdby_descr[23] & ~df_nvmwr_stdby_descr[419]) |
       (df_nvmwr_stdby_descr[23] & ~df_nvmwr_stdby_descr[22] & ~df_nvmwr_stdby_descr[423]) |
       (df_nvmwr_stdby_descr[22] & df_nvmwr_stdby_descr[23] &
        (df_nvmwr_stdby_descr[419] ^ df_nvmwr_stdby_descr[423])));
  assign df_nvmwr_vck_pi_but_type0 = (df_nvmwr_stdby_descr[77:76] == 2'h0) &
      (df_nvmwr_stdby_descr[22] |
       (df_nvmwr_stdby_descr[23] & df_nvmwr_pps_opr_mode_bmp[2]));
  assign df_nvmwr_vck_md_size = csr_vld_chk_strict & df_nvmwr_stdby_descr[15] &
      (df_nvmwr_stdby_descr[18] | df_nvmwr_pps_ms_bmp[2] |
       (df_nvmwr_pps_lbas_bmp[0] & (|df_nvmwr_stdby_descr[18:16])));
  assign df_nvmwr_vck_lbas_log2 = df_nvmwr_stdby_descr[11] |
      (csr_vld_chk_strict & (^df_nvmwr_stdby_descr[10:9]));
  assign df_nvmwr_vck_cmpr_pract = df_nvmwr_pps_opr_mode_bmp[3] &
      df_nvmwr_stdby_descr[15] & (|df_nvmwr_stdby_descr[77:76]) &
      df_nvmwr_stdby_descr[419];
  assign df_nvmwr_vck_ilgl_opr = 1'b0;
  assign df_nvmwr_fch_buserr_send = buserr_tseq_push & ~df_buserr_tseq_dmacid[CID_W-1];


  assign df_hww_descr_din_s = hww_descr_din;
  assign df_nvmhww_rtn_done_nxt = hww_descr_pop;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      df_nvmwr_hww_enab_loc      <= 1'b0;
      hww_descr_pop              <= 1'b0;
      df_nvmhww_fch_busy         <= 1'b0;
      df_nvmhww_rtn_done         <= 1'b0;
      df_nvmhww_rtn_parse        <= 1'b0;
      df_nvmhww_pps_lbas_bmp     <= 4'h0;
      df_nvmhww_pps_ms_bmp       <= 4'h0;
      df_nvmhww_pps_ms_pis_equal <= 1'b0;
      df_nvmhww_pps_lbdw_ualgn_lba <= 1'b0;
      df_nvmhww_vck_any_err      <= 1'b0;
      df_nvmhww_stdby_descr      <= {24{32'h0}};
      df_nvmhww_stdby_vld        <= 1'b0;
    end else begin
      if ((df_fetch_cur_state == df_S_FETCH_IDLE) | df_nvmwr_hwb_load)
        df_nvmwr_hww_enab_loc <= ~csr_nvmwr_hww_disab;

      hww_descr_pop <= df_nvmwr_hww_enab_loc &
                       ~(hww_descr_empty | hww_descr_pop) &
                       (~df_nvmhww_fch_busy | df_nvmwr_hwb_load);

      if (hww_descr_pop | df_nvmwr_hwb_load)
        df_nvmhww_fch_busy <= hww_descr_pop;

      if (~hww_descr_empty | df_nvmhww_fch_busy)
        df_nvmhww_rtn_done <= hww_descr_pop;

      df_nvmhww_rtn_parse <= df_nvmhww_rtn_done;

      if (hww_descr_pop) begin
        df_nvmhww_stdby_descr <= hww_descr_din;
        df_nvmhww_pps_lbas_bmp <= {
            (df_hww_descr_din_s[11:9] == 3'h3),
            (df_hww_descr_din_s[11:9] == 3'h2),
            (df_hww_descr_din_s[11:9] == 3'h1),
            (df_hww_descr_din_s[11:9] == 3'h0) };
        df_nvmhww_pps_ms_bmp <= {
            (df_hww_descr_din_s[18:16] == 3'h3),
            (df_hww_descr_din_s[18:16] == 3'h2),
            (df_hww_descr_din_s[18:16] == 3'h1),
            (df_hww_descr_din_s[18:16] == 3'h0) };
      end

      if (df_nvmhww_rtn_done) begin
        df_nvmhww_pps_ms_pis_equal <=
            (df_nvmhww_pps_ms_bmp[0] &
             ~(df_nvmhww_stdby_descr[79] ^ df_nvmhww_stdby_descr[78])) |
            (df_nvmhww_pps_ms_bmp[1] &
             (df_nvmhww_stdby_descr[79] ^ df_nvmhww_stdby_descr[78]));
        df_nvmhww_pps_lbdw_ualgn_lba <=
            (df_nvmhww_pps_lbas_bmp[0] & ~(&df_nvmhww_stdby_descr[390:384])) |
            (df_nvmhww_pps_lbas_bmp[1] & ~(&df_nvmhww_stdby_descr[391:384])) |
            (df_nvmhww_pps_lbas_bmp[2] & ~(&df_nvmhww_stdby_descr[392:384])) |
            (df_nvmhww_pps_lbas_bmp[3] & ~(&df_nvmhww_stdby_descr[393:384]));
      end

      if (df_nvmhww_rtn_parse)
        df_nvmhww_vck_any_err <=
            df_nvmhww_vck_trans_size | df_nvmhww_vck_lbdw_meta |
            df_nvmhww_vck_m_dptr_type | df_nvmhww_vck_m_sect_ofst |
            df_nvmhww_vck_m_dptr_type_m2 | df_nvmhww_vck_m_sect_ofst_m2 |
            df_nvmhww_vck_copy_eq_pi | df_nvmhww_vck_copy_ne_pi |
            df_nvmhww_vck_pi_but_type0 | df_nvmhww_vck_md_size |
            df_nvmhww_vck_lbas_log2 | df_nvmhww_vck_cmpr_pract |
            df_nvmhww_vck_ilgl_opr;

      if (df_nvmhww_rtn_parse | df_nvmwr_hwb_load)
        df_nvmhww_stdby_vld <= df_nvmhww_rtn_parse;
    end
  end

  assign df_nvmhww_vck_trans_size = (|df_nvmhww_stdby_descr[415:410]) ||
      (~df_nvmhww_stdby_descr[12] & (|df_nvmhww_stdby_descr[409:400]));
  assign df_nvmhww_vck_lbdw_meta = df_nvmhww_stdby_descr[12] &
      df_nvmhww_pps_lbdw_ualgn_lba & df_nvmhww_stdby_descr[15];
  assign df_nvmhww_vck_m_dptr_type = (~df_nvmhww_stdby_descr[318]) &
      (|df_nvmhww_stdby_descr[258:256]);
  assign df_nvmhww_vck_m_sect_ofst = (df_nvmhww_stdby_descr[319:318] == 2'h1) & (
      (df_nvmhww_pps_lbas_bmp[3] & (|df_nvmhww_stdby_descr[290:288])) |
      (df_nvmhww_pps_lbas_bmp[2] & (|df_nvmhww_stdby_descr[290:289])) |
      (df_nvmhww_pps_lbas_bmp[1] & df_nvmhww_stdby_descr[290]));
  assign df_nvmhww_vck_m_dptr_type_m2 = 1'b0;
  assign df_nvmhww_vck_m_sect_ofst_m2 = 1'b0;
  assign df_nvmhww_vck_copy_ne_pi = 1'b0;
  assign df_nvmhww_vck_copy_eq_pi = 1'b0;
  assign df_nvmhww_vck_pi_but_type0 = (df_nvmhww_stdby_descr[77:76] == 2'h0) &
      df_nvmhww_stdby_descr[22];
  assign df_nvmhww_vck_md_size = csr_vld_chk_strict & df_nvmhww_stdby_descr[15] &
      (df_nvmhww_stdby_descr[18] | df_nvmhww_pps_ms_bmp[2] |
       (df_nvmhww_pps_lbas_bmp[0] & (|df_nvmhww_stdby_descr[18:16])));
  assign df_nvmhww_vck_lbas_log2 = df_nvmhww_stdby_descr[11] |
      (csr_vld_chk_strict & (^df_nvmhww_stdby_descr[10:9]));
  assign df_nvmhww_vck_cmpr_pract = 1'b0;
  assign df_nvmhww_vck_ilgl_opr = |df_nvmhww_stdby_descr[5:4];


  assign df_nvmwr_hwb_load = ~nvmwr_descr_vld & df_nvmwr_hww_enab_loc &
                             df_nvmhww_stdby_vld &
                             (~df_nvmwr_src_sel | ~df_nvmwr_stdby_vld);
  assign df_nvmwr_fwb_load = ~nvmwr_descr_vld & df_nvmwr_stdby_vld &
                             (df_nvmwr_src_sel | ~df_nvmhww_stdby_vld);
  assign nvmwr_descr_dmacid = df_nvmwr_descr_dmacid_s;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      df_nvmwr_src_sel        <= 1'b0;
      nvmwr_descr_vld         <= 1'b0;
      nvmwr_descr_addr        <= 64'h0;
      nvmwr_descr_fch_idx     <= {FID_W{1'b0}};
      df_nvmwr_fwb_snum       <= {FID_W{1'b0}};
      df_nvmwr_descr_dmacid_s <= {CID_W{1'b0}};
      nvmwr_descr_dws         <= {24{32'h0}};
      nvmwr_descr_vckerr      <= 1'b0;
    end else begin
      if (df_nvmwr_fwb_load | df_nvmwr_hwb_load)
        df_nvmwr_src_sel <= (^csr_nvmwr_perfer) ?
                            csr_nvmwr_perfer[1] : ~df_nvmwr_fwb_load;

      if (df_nvmwr_fwb_load | df_nvmwr_hwb_load)
        nvmwr_descr_vld <= 1'b1;
      else if (nvmwr_descr_rdy)
        nvmwr_descr_vld <= 1'b0;

      if (df_nvmwr_fwb_load)
        nvmwr_descr_addr <= df_nvmwr_stdby_addr;

      if (df_nvmwr_hwb_load)
        nvmwr_descr_fch_idx <= {{(FID_W-8){1'b0}}, df_nvmhww_stdby_descr[311:304]};
      else if (df_nvmwr_fwb_load)
        nvmwr_descr_fch_idx <= df_nvmwr_stdby_fch_idx;

      if (df_nvmwr_fwb_load)
        df_nvmwr_fwb_snum <= df_nvmwr_fwb_snum + 1'b1;

      if (df_nvmwr_hwb_load)
        df_nvmwr_descr_dmacid_s <= {1'b0, 3'h7, 1'b1,
            {{(FID_W-8){1'b0}}, df_nvmhww_stdby_descr[311:304]}};
      else if (df_nvmwr_fwb_load)
        df_nvmwr_descr_dmacid_s <= {1'b0, df_nvmwr_stdby_fch_src, 1'b0,
                                    df_nvmwr_fwb_snum};

      if (df_nvmwr_hwb_load)
        nvmwr_descr_dws <= df_nvmhww_stdby_descr;
      else if (df_nvmwr_fwb_load)
        nvmwr_descr_dws <= df_nvmwr_stdby_descr;

      if (df_nvmwr_hwb_load | df_nvmwr_fwb_load)
        nvmwr_descr_vckerr <= (df_nvmwr_fwb_load & df_nvmwr_vck_any_err) |
                              (df_nvmwr_hwb_load & df_nvmhww_vck_any_err);
    end
  end


  assign buserr_tseq_din = df_buserr_tseq_dmacid;
  assign df_bus_end_raddr = amst_rd_addr + 64'd96;
  assign df_bus_4k_cross = (amst_rd_addr[12] ^ df_bus_end_raddr[12]) &
                           (|df_bus_end_raddr[6:0]);
  assign df_buserr_send_hit = ~buserr_tseq_full &
      ((df_nvmwr_fch_buserr & ~df_nvmwr_fch_enab_loc) |
       (df_nvmrd_fch_buserr & ~df_nvmrd_fch_enab_loc));
  assign df_buserr_send_sel = ~(df_nvmwr_fch_buserr &
                                df_buserr_tseq_dmacid[CID_W-1]) &
                              df_nvmrd_fch_buserr;
  assign amst_rd_aruser = 1'b0;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      df_rtn_hit_src       <= {FSRC_W{1'b0}};
      buserr_tseq_push     <= 1'b0;
      df_buserr_tseq_dmacid <= {CID_W{1'b0}};
      buserr_fch_idx       <= {FID_W{1'b0}};
    end else begin
      if (amst_rd_avail & (((df_nvmwr_rtn_data_cnt == 2'h0) & ~df_amst_rd_retid_s[0]) |
                           ((df_nvmrd_rtn_data_cnt == 2'h0) & df_amst_rd_retid_s[0])))
        df_rtn_hit_src <= df_amst_rd_retid_s[FSRC_W:1];

      buserr_tseq_push <= ~buserr_tseq_full &
          ((df_nvmwr_fch_buserr & ~df_nvmwr_fch_enab_loc) |
           (df_nvmrd_fch_buserr & ~df_nvmrd_fch_enab_loc));

      if (df_buserr_send_hit) begin
        if (df_buserr_send_sel) begin
          df_buserr_tseq_dmacid <= {df_rtn_hit_src, 2'b01,
                                    df_nvmrdx_fch_idx[df_rtn_hit_src]};
          buserr_fch_idx <= df_nvmrdx_fch_idx[df_rtn_hit_src];
        end else begin
          df_buserr_tseq_dmacid <= {df_rtn_hit_src, 2'b00,
                                    df_nvmwrx_fch_idx[df_rtn_hit_src]};
          buserr_fch_idx <= df_nvmwrx_fch_idx[df_rtn_hit_src];
        end
      end
    end
  end


  assign df_nvmrd_fch_enab_loc = |df_nvmrdx_fch_enab_loc;
  assign df_nvmrd_fch_req      = |df_nvmrdx_fch_req;
  assign df_nvmrd_fch_arb_done = df_nvmrd_rtn_done;
  assign df_nvmrd_stdby_new_ofst =
      ({{(64-17){1'b0}}, df_nvmrd_stdby_descr[74:64], 6'h0} +
       {{(64-16){1'b0}}, df_nvmrd_stdby_descr[74:64], 5'h0});
  assign df_nvmrd_rtn_done_nxt = amst_rd_avail & df_amst_rd_retid_s[0] &
                                 (df_nvmrd_rtn_data_cnt == 2'h2);
  assign df_nvmrd_stdby_descr_actv = ~df_nvmrd_stdby_descr[32] & df_nvmrd_stdby_descr[0];
  assign df_nvmrd_rtn_parse = df_nvmrd_rtn_done & (~df_nvmrd_fch_buserr);

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      csr_nvmrd_suspd_ack         <= 1'b0;
      df_nvmrd_fch_waiting        <= 1'b0;
      df_nvmrd_rtn_data_cnt       <= 2'h0;
      df_nvmrd_stdby_vld          <= 1'b0;
      df_nvmrd_stdby_addr         <= 64'h0;
      df_nvmrd_stdby_fch_src      <= {FSRC_W{1'b0}};
      df_nvmrd_stdby_fch_idx      <= {FID_W{1'b0}};
      df_nvmrd_rtn_done           <= 1'b0;
      df_nvmrd_pps_lbas_bmp       <= 4'h0;
      df_nvmrd_pps_ms_bmp         <= 4'h0;
      df_nvmrd_pps_opr_mode_bmp   <= 4'h0;
      df_nvmrd_pps_ms_pis_equal   <= 1'b0;
      df_nvmrd_pps_lbdw_ualgn_lba <= 1'b0;
      df_nvmrd_vck_any_err        <= 1'b0;
      df_nvmrd_fch_buserr         <= 1'b0;
    end else begin
      csr_nvmrd_suspd_ack <= csr_nvmrd_suspd_req;

      if ((df_fch_hit_turn == df_NVMRD_TURN) & df_bus_req_last_issue)
        df_nvmrd_fch_waiting <= 1'b1;
      else if (df_nvmrd_rtn_done)
        df_nvmrd_fch_waiting <= 1'b0;

      if ((df_fch_hit_turn == df_NVMRD_TURN) & df_bus_req_first_issue)
        df_nvmrd_rtn_data_cnt <= 2'h0;
      else if (amst_rd_avail & df_amst_rd_retid_s[0] &
               (df_nvmrd_rtn_data_cnt != 2'h3))
        df_nvmrd_rtn_data_cnt <= df_nvmrd_rtn_data_cnt + 1'b1;

      if (df_nvmrd_rtn_parse & df_nvmrd_stdby_descr_actv)
        df_nvmrd_stdby_vld <= 1'b1;
      else if (df_nvmrd_fwb_load)
        df_nvmrd_stdby_vld <= 1'b0;

      if (df_nvmrd_rtn_done_nxt) begin
        df_nvmrd_stdby_addr    <= df_nvmrdx_fch_curaddr[df_rtn_hit_src][63:0];
        df_nvmrd_stdby_fch_src <= df_rtn_hit_src;
        df_nvmrd_stdby_fch_idx <= df_nvmrdx_fch_idx[df_rtn_hit_src];

        df_nvmrd_pps_lbas_bmp <= {
            (df_nvmrd_stdby_descr[11:9] == 3'h3),
            (df_nvmrd_stdby_descr[11:9] == 3'h2),
            (df_nvmrd_stdby_descr[11:9] == 3'h1),
            (df_nvmrd_stdby_descr[11:9] == 3'h0) };
        df_nvmrd_pps_ms_bmp <= {
            (df_nvmrd_stdby_descr[18:16] == 3'h3),
            (df_nvmrd_stdby_descr[18:16] == 3'h2),
            (df_nvmrd_stdby_descr[18:16] == 3'h1),
            (df_nvmrd_stdby_descr[18:16] == 3'h0) };
        df_nvmrd_pps_opr_mode_bmp <= {
            (df_nvmrd_stdby_descr[5:4] == 2'h3),
            (df_nvmrd_stdby_descr[5:4] == 2'h2),
            (df_nvmrd_stdby_descr[5:4] == 2'h1),
            (df_nvmrd_stdby_descr[5:4] == 2'h0) };
        df_nvmrd_pps_ms_pis_equal <=
            ((df_nvmrd_stdby_descr[18:16] == 3'h0) &
             ~(df_nvmrd_stdby_descr[79] ^ df_nvmrd_stdby_descr[78])) |
            ((df_nvmrd_stdby_descr[18:16] == 3'h1) &
             (df_nvmrd_stdby_descr[79] ^ df_nvmrd_stdby_descr[78]));
        df_nvmrd_pps_lbdw_ualgn_lba <=
            ((df_nvmrd_stdby_descr[11:9] == 3'h0) &
             ~(&df_nvmrd_stdby_descr[390:384])) |
            ((df_nvmrd_stdby_descr[11:9] == 3'h1) &
             ~(&df_nvmrd_stdby_descr[391:384])) |
            ((df_nvmrd_stdby_descr[11:9] == 3'h2) &
             ~(&df_nvmrd_stdby_descr[392:384])) |
            ((df_nvmrd_stdby_descr[11:9] == 3'h3) &
             ~(&df_nvmrd_stdby_descr[393:384]));
      end

      if (df_nvmrd_fch_waiting)
        df_nvmrd_rtn_done <= df_nvmrd_rtn_done_nxt;

      if (df_nvmrd_rtn_parse)
        df_nvmrd_vck_any_err <=
            df_nvmrd_vck_trans_size | df_nvmrd_vck_lbdw_meta |
            df_nvmrd_vck_m_dptr_type | df_nvmrd_vck_m_sect_ofst |
            df_nvmrd_vck_m_dptr_type_m2 | df_nvmrd_vck_m_sect_ofst_m2 |
            df_nvmrd_vck_copy_eq_pi | df_nvmrd_vck_copy_ne_pi |
            df_nvmrd_vck_pi_but_type0 | df_nvmrd_vck_md_size |
            df_nvmrd_vck_lbas_log2 | df_nvmrd_vck_cmpr_pract |
            df_nvmrd_vck_ilgl_opr;

      if (amst_rd_avail & df_amst_rd_retid_s[0] & (amst_rd_resp != 2'h0))
        df_nvmrd_fch_buserr <= 1'b1;
      else if (df_nvmrd_fch_buserr_send)
        df_nvmrd_fch_buserr <= 1'b0;
    end
  end

  nvmc_dma_descr_stage u_df_rd_stage (
    .clk          (clk),
    .rst_n        (rst_n),
    .i_stage_hit  (amst_rd_avail & df_amst_rd_retid_s[0]),
    .i_stage_cnt  (df_nvmrd_rtn_data_cnt),
    .i_stage_data (amst_rd_data),
    .o_descr      (df_nvmrd_stdby_descr)
  );

  assign df_nvmrd_stdby_ldma_wr_dw9 = df_nvmrd_stdby_descr[191:160];
  assign df_nvmrd_stdby_ldma_wr_dw8 = df_nvmrd_stdby_descr[159:128];
  assign df_nvmrd_vck_trans_size = (|df_nvmrd_stdby_descr[415:410]) ||
      (~df_nvmrd_stdby_descr[12] & (|df_nvmrd_stdby_descr[409:400]));
  assign df_nvmrd_vck_lbdw_meta = df_nvmrd_stdby_descr[12] &
      df_nvmrd_pps_lbdw_ualgn_lba & df_nvmrd_stdby_descr[15];
  assign df_nvmrd_vck_m_dptr_type = (~df_nvmrd_stdby_descr[318]) &
      (|df_nvmrd_stdby_descr[258:256]);
  assign df_nvmrd_vck_m_sect_ofst = (df_nvmrd_stdby_descr[319:318] == 2'h1) & (
      (df_nvmrd_pps_lbas_bmp[3] & (|df_nvmrd_stdby_descr[290:288])) |
      (df_nvmrd_pps_lbas_bmp[2] & (|df_nvmrd_stdby_descr[290:289])) |
      (df_nvmrd_pps_lbas_bmp[1] & df_nvmrd_stdby_descr[290]));
  assign df_nvmrd_vck_m_dptr_type_m2 =
      (~df_nvmrd_stdby_ldma_wr_dw9[30]) &
      (|df_nvmrd_stdby_ldma_wr_dw8[2:0]) & df_nvmrd_pps_opr_mode_bmp[2];
  assign df_nvmrd_vck_m_sect_ofst_m2 =
      (df_nvmrd_stdby_ldma_wr_dw9[31:30] == 2'h1) &
      ((df_nvmrd_pps_lbas_bmp[3] & (|df_nvmrd_stdby_ldma_wr_dw9[2:0])) |
       (df_nvmrd_pps_lbas_bmp[2] & (|df_nvmrd_stdby_ldma_wr_dw9[2:1])) |
       (df_nvmrd_pps_lbas_bmp[1] & df_nvmrd_stdby_ldma_wr_dw9[2])) &
      df_nvmrd_pps_opr_mode_bmp[2];
  assign df_nvmrd_vck_copy_ne_pi = ~df_nvmrd_pps_ms_pis_equal &
      df_nvmrd_pps_opr_mode_bmp[2] &
      ((df_nvmrd_stdby_descr[22] ^ df_nvmrd_stdby_descr[23]) |
       (df_nvmrd_stdby_descr[22] & df_nvmrd_stdby_descr[23] &
        (df_nvmrd_stdby_descr[419] ^ df_nvmrd_stdby_descr[423])));
  assign df_nvmrd_vck_copy_eq_pi = df_nvmrd_pps_ms_pis_equal &
      df_nvmrd_pps_opr_mode_bmp[2] &
      ((df_nvmrd_stdby_descr[22] & ~df_nvmrd_stdby_descr[23] & ~df_nvmrd_stdby_descr[419]) |
       (df_nvmrd_stdby_descr[23] & ~df_nvmrd_stdby_descr[22] & ~df_nvmrd_stdby_descr[423]) |
       (df_nvmrd_stdby_descr[22] & df_nvmrd_stdby_descr[23] &
        (df_nvmrd_stdby_descr[419] ^ df_nvmrd_stdby_descr[423])));
  assign df_nvmrd_vck_pi_but_type0 = (df_nvmrd_stdby_descr[77:76] == 2'h0) &
      (df_nvmrd_stdby_descr[22] |
       (df_nvmrd_stdby_descr[23] & df_nvmrd_pps_opr_mode_bmp[2]));
  assign df_nvmrd_vck_md_size = csr_vld_chk_strict & df_nvmrd_stdby_descr[15] &
      (df_nvmrd_stdby_descr[18] | df_nvmrd_pps_ms_bmp[2] |
       (df_nvmrd_pps_lbas_bmp[0] & (|df_nvmrd_stdby_descr[18:16])));
  assign df_nvmrd_vck_lbas_log2 = df_nvmrd_stdby_descr[11] |
      (csr_vld_chk_strict & (^df_nvmrd_stdby_descr[10:9]));
  assign df_nvmrd_vck_cmpr_pract = df_nvmrd_pps_opr_mode_bmp[3] &
      df_nvmrd_stdby_descr[15] & (|df_nvmrd_stdby_descr[77:76]) &
      df_nvmrd_stdby_descr[419];
  assign df_nvmrd_vck_ilgl_opr = 1'b0;
  assign df_nvmrd_fch_buserr_send = buserr_tseq_push & df_buserr_tseq_dmacid[CID_W-1];


  assign df_nvmrd_fwb_load = ~nvmrd_descr_vld & df_nvmrd_stdby_vld;
  assign nvmrd_descr_dmacid = df_nvmrd_descr_dmacid_s;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      nvmrd_descr_vld         <= 1'b0;
      nvmrd_descr_addr        <= 64'h0;
      nvmrd_descr_fch_idx     <= {FID_W{1'b0}};
      df_nvmrd_fwb_snum       <= {FID_W{1'b0}};
      df_nvmrd_descr_dmacid_s <= {CID_W{1'b0}};
      nvmrd_descr_dws         <= {24{32'h0}};
      nvmrd_descr_vckerr      <= 1'b0;
    end else begin
      if (df_nvmrd_fwb_load)
        nvmrd_descr_vld <= 1'b1;
      else if (nvmrd_descr_rdy)
        nvmrd_descr_vld <= 1'b0;

      if (df_nvmrd_fwb_load)
        nvmrd_descr_addr <= df_nvmrd_stdby_addr;

      if (df_nvmrd_fwb_load)
        nvmrd_descr_fch_idx <= df_nvmrd_stdby_fch_idx;

      if (df_nvmrd_fwb_load)
        df_nvmrd_fwb_snum <= df_nvmrd_fwb_snum + 1'b1;

      if (df_nvmrd_fwb_load)
        df_nvmrd_descr_dmacid_s <= {1'b1, df_nvmrd_stdby_fch_src, 1'b0,
                                    df_nvmrd_fwb_snum};

      if (df_nvmrd_fwb_load)
        nvmrd_descr_dws <= df_nvmrd_stdby_descr;

      if (df_nvmrd_fwb_load)
        nvmrd_descr_vckerr <= df_nvmrd_vck_any_err;
    end
  end


nvmc_dma_bus_wr_arb #(
  .ARB_NUM_LOG2 (FSRC_W),
  .SDBD_W       (65)
) u_df_wr_arbiter (
  .arb_req_vec  (df_nvmwrx_fch_req),
  .arb_ack_vec  (df_nvmwrx_fch_ack),
  .arb_sel_idx  (df_nvmwr_fch_src),
  .arb_sel_rls  (df_nvmwr_fch_arb_done),
  .sdbd_din_arr (df_nvmwrx_fch_curaddr),
  .sdbd_dout    (df_nvmwr_fch_curaddr),
  .clk          (clk),
  .rst_n        (rst_n)
);

nvmc_dma_bus_wr_arb #(
  .ARB_NUM_LOG2 (FSRC_W),
  .SDBD_W       (65)
) u_df_rd_arbiter (
  .arb_req_vec  (df_nvmrdx_fch_req),
  .arb_ack_vec  (df_nvmrdx_fch_ack),
  .arb_sel_idx  (df_nvmrd_fch_src),
  .arb_sel_rls  (df_nvmrd_fch_arb_done),
  .sdbd_din_arr (df_nvmrdx_fch_curaddr),
  .sdbd_dout    (df_nvmrd_fch_curaddr),
  .clk          (clk),
  .rst_n        (rst_n)
);

endmodule
