module nvmc_hwr_proc_path (
  clk,
  rst_n,

  hwr_cmd_val,
  hwr_cmd_ack,
  hwr_cmd,

  hwr_rc_val,
  hwr_rc_ack,
  hwr_rc_cmd,

  intv_hwr_inb_push,
  intv_hwr_inb_data,
  intv_hwr_inb_full,
  intv_hwr_outb_pop,
  intv_hwr_outb_data,
  intv_hwr_outb_empty,

  hwr_fuid_req,
  hwr_fuid_req_info,
  hwr_fuid_ack,
  hwr_fuid_ack_info,

  hwr_ldlink_wr_req,
  hwr_ldlink_wr_ack,
  hwr_ldlink_wr_addr,
  hwr_ldlink_wr_size,
  hwr_ldlink_wr_int_id,
  hwr_ldlink_wr_data,
  hwr_ldlink_bresp_wr_ret_id,
  hwr_ldlink_bresp_wrvalid,
  hwr_ldlink_bresp_wrbresp,

  rls_read_cq,
  seq_infer_en,
  seq_infer_thr,
  clear_io_depth,

  hwr_en,
  hwr_ldlink_base_addr,
  hwr_uid_req_en,
  hwr_itv_req_en,
  hwr_rply_cq,
  phy_sq_hostid_vec,


  hwr_crypto_hit,
  hwr_crypto_en,
  hwr_crypto_aes,
  hwr_crypto_sm4,
  hwr_crypto_key,
  hwr_crypto_mode,
  hwr_crypto_type
);



input           clk;
input           rst_n;

input           hwr_cmd_val;
output          hwr_cmd_ack;
input  [697:0]  hwr_cmd;

output          hwr_rc_val;
input           hwr_rc_ack;
output [640:0]  hwr_rc_cmd;

output          intv_hwr_inb_push;
output [107:0]  intv_hwr_inb_data;
input           intv_hwr_inb_full;
output          intv_hwr_outb_pop;
input  [47:0]   intv_hwr_outb_data;
input           intv_hwr_outb_empty;

output          hwr_fuid_req;
output [95:0]   hwr_fuid_req_info;
input           hwr_fuid_ack;
input  [10:0]   hwr_fuid_ack_info;

output          hwr_ldlink_wr_req;
input           hwr_ldlink_wr_ack;
output [63:0]   hwr_ldlink_wr_addr;
output [10-1:0] hwr_ldlink_wr_size;
output [20-1:0] hwr_ldlink_wr_int_id;
output [255:0]  hwr_ldlink_wr_data;
input  [20-1:0] hwr_ldlink_bresp_wr_ret_id;
input           hwr_ldlink_bresp_wrvalid;
input  [1:0]    hwr_ldlink_bresp_wrbresp;

input           rls_read_cq;
input           seq_infer_en;
input  [15:0]   seq_infer_thr;
input           clear_io_depth;

input           hwr_en;
input  [63:0]   hwr_ldlink_base_addr;
input           hwr_uid_req_en;
input           hwr_itv_req_en;
input           hwr_rply_cq;
input  [15:0]   phy_sq_hostid_vec[255:0];

input           hwr_crypto_hit;
input           hwr_crypto_en;
input           hwr_crypto_aes;
input           hwr_crypto_sm4;
input  [7:0]    hwr_crypto_key;
input  [1:0]    hwr_crypto_mode;
input  [1:0]    hwr_crypto_type;


wire          hwr_resv_buf_push;
wire [697:0]  hwr_resv_buf_data_in;
wire          hwr_resv_buf_flush;
wire          hwr_resv_buf_full;
reg           hwr_resv_buf_pop;
reg           next_hwr_resv_buf_pop;
wire [697:0]  hwr_resv_buf_data_out;
wire          hwr_resv_buf_empty;

reg           hwr_resv_buf_pop_intv_flag;
reg           hwr_resv_buf_pop_ldm_flag;

reg           hwr_inter_buf_push;
reg           next_hwr_inter_buf_push;
wire [2:0]    hwr_inter_buf_aval_seg_num;
reg           hwr_inter_buf_seg_consumed;
wire [2:0]    hwr_inter_buf_push_seg;
reg  [697:0]  hwr_inter_buf_data_in;
reg  [697:0]  next_hwr_inter_buf_data_in;
reg           hwr_inter_buf_pop;
wire          hwr_inter_buf_full;
wire          hwr_inter_buf_empty;
reg  [2:0]    hwr_inter_buf_pop_seg;
wire [697:0]  hwr_inter_buf_data_out;

reg           current_intv_inb_state;
reg           next_intv_inb_state;

reg  [2:0]    next_interbuf_id;
reg  [2:0]    current_interbuf_id;

reg           intv_hwr_inb_push;
reg           next_intv_hwr_inb_push;
reg  [107:0]  intv_hwr_inb_data;
reg  [107:0]  next_intv_hwr_inb_data;
reg           intv_hwr_outb_pop;

wire [2:0]    intv_inb_opcode;
wire [39:0]   intv_inb_opid;
wire [15:0]   intv_inb_len;
wire [47:0]   intv_inb_start;
wire          intv_inb_mnum;

wire          cur_lbaf_dsize;
wire [15:0]   cur_cmd_nlba;
wire [15:0]   cur_cmd_nlba_shft;
wire [16:0]   cur_cmd_nlbax4;

reg  [2:0]    current_ldm_state;
reg  [2:0]    next_ldm_state;
reg  [697:0]  cur_ldm_cmd;
reg  [697:0]  next_cur_ldm_cmd;
reg  [10:0]   cur_ldm_cmd_uid;
reg  [10:0]   next_cur_ldm_cmd_uid;
reg           cur_ldm_cmd_oct;
wire          next_ldm_cmd_oct;

reg           hwr_fuid_req;
reg           next_hwr_fuid_req;
reg  [95:0]   hwr_fuid_req_info;
reg  [95:0]   next_hwr_fuid_req_info;

wire [64:0]   cur_hwr_ldmlink_addr0;
wire [64:0]   cur_hwr_ldmlink_addr1;

reg           hwr_ldlink_wr_req;
reg           next_hwr_ldlink_wr_req;
reg  [63:0]   hwr_ldlink_wr_addr;
reg  [63:0]   next_hwr_ldlink_wr_addr;
reg  [10-1:0] hwr_ldlink_wr_size;
reg  [10-1:0] next_hwr_ldlink_wr_size;
reg  [20-1:0] hwr_ldlink_wr_int_id;
reg  [20-1:0] next_hwr_ldlink_wr_int_id;
reg  [255:0]  hwr_ldlink_wr_data;
reg  [255:0]  next_hwr_ldlink_wr_data;

reg           hwr_rc_buf_push;
reg  [640:0]  hwr_rc_buf_data_in;
wire          hwr_rc_buf_full;
wire          hwr_rc_buf_flush;
reg           hwr_rc_buf_pop;
wire          next_hwr_rc_buf_pop;
wire [640:0]  hwr_rc_buf_data_out;
wire          hwr_rc_buf_empty;

wire [15:0]   fuid_hnlba;
wire          fuid_cfg_valid;
wire          fuid_upd_cq;
wire          fuid_port_id;
wire [6:0]    fuid_ctrl_id;
wire [23:0]   tmp_phys_sqid;
wire [15:0]   fuid_phys_sqid;
wire [15:0]   fuid_phys_cqid;
wire [15:0]   fuid_cmd_id;
wire [15:0]   cur_host_sqid;
wire [15:0]   fuid_host_sqid;
wire [95:0]   fuid_req_info;

wire [511:0]  cur_hwr_ldmlink_fmt;
wire          ldlink_lba_size;
wire [2:0]    ldlink_meta_size;
wire          ldlink_meta_ptr_true;
wire [6:0]    ldlink_ctrl_id;
wire          ldlink_port_id;
wire [1:0]    ldlink_psdt;
wire [15:0]   ldlink_lbat;
wire [15:0]   ldlink_lbatm;
wire [79:0]   ldlink_lbst_lbrt;
wire          ldlink_stc;
wire [63:0]   ldlink_lbstm;
wire [6:0]    ldlink_sts;
wire [3:0]    ldlink_prinfo;
wire          ldlink_e2e_prot_loc;
wire [1:0]    ldlink_e2e_prot_type;
wire [1:0]    ldlink_e2e_prot_fmt;
wire          ldlink_inv_pi_prechk;
wire [1:0]    ldlink_dec_mode;
wire [1:0]    ldlink_dec_type;
wire [3:0]    ldlink_key_id;
wire          ldlink_sm4_hwc_en;
wire          ldlink_aes_hwc_en;
wire [63:0]   ldlink_slba;
wire [127:0]  ldlink_dptr;
wire [63:0]   ldlink_mptr;

wire [640:0]  cur_rc_fmt;
wire          cur_rc_itv_req_en;
wire          cur_rc_uid_req_en;
wire [7:0]    cur_rc_io_depth;
wire          cur_rc_seq_tag;
wire          cur_rc_oct;
wire          cur_rc_from_cmb;
wire [15:0]   cur_rc_prp_num;
wire [15:0]   cur_rc_prp_ofs;

reg           hwr_rc_val;
wire          next_hwr_rc_val;
reg  [640:0]  hwr_rc_cmd;
wire [640:0]  next_hwr_rc_cmd;


assign hwr_cmd_ack = !hwr_resv_buf_full;

assign hwr_resv_buf_push    = hwr_cmd_val & hwr_cmd_ack;
assign hwr_resv_buf_data_in = hwr_cmd;
assign hwr_resv_buf_flush   = 1'b0;



nvmc_flop_based_queue_flush #(698, 4, 2) hwr_resv_buf (
    .clk      (clk                  ),
    .rst_n    (rst_n                ),
    .push     (hwr_resv_buf_push    ),
    .pop      (hwr_resv_buf_pop     ),
    .empty    (hwr_resv_buf_empty   ),
    .flush    (hwr_resv_buf_flush   ),
    .full     (hwr_resv_buf_full    ),
    .data_in  (hwr_resv_buf_data_in ),
    .data_out (hwr_resv_buf_data_out)
);



nvmc_sq_cmd_buffer #(
  .width          (698),
  .depth          (8  ),
  .depth_log      (3  ),
  .depth_addr     (16 ),
  .depth_addr_log (4  )
) hwr_inter_buf (
        .clk          (clk                       ),
        .rst_n        (rst_n                     ),
        .push         (hwr_inter_buf_push        ),
        .push_eop     (1'b1                      ),
        .push_err     (1'b0                      ),
        .push_seg     (hwr_inter_buf_push_seg    ),
        .seg_consumed (hwr_inter_buf_seg_consumed),
        .aval_seg_num (hwr_inter_buf_aval_seg_num),
        .aval_seg     (),
        .pop          (hwr_inter_buf_pop         ),
        .pop_eop      (hwr_inter_buf_pop         ),
        .pop_seg      (hwr_inter_buf_pop_seg     ),
        .empty        (hwr_inter_buf_empty       ),
        .full         (hwr_inter_buf_full        ),
        .data_in      (hwr_inter_buf_data_in     ),
        .data_out     (hwr_inter_buf_data_out    )
);


assign hwr_inter_buf_push_seg = current_interbuf_id;

assign cur_lbaf_dsize    = hwr_resv_buf_data_out[575:573]==3'b11;
assign cur_cmd_nlba      = hwr_resv_buf_data_out[399:384];
assign cur_cmd_nlba_shft = {3'b0, cur_cmd_nlba[15:3]};



assign cur_cmd_nlbax4    = {1'b0, cur_cmd_nlba_shft[15:0]};

assign intv_inb_opcode = 3'b001;
assign intv_inb_opid   = {37'b0, next_interbuf_id};
assign intv_inb_len    = cur_lbaf_dsize ? cur_cmd_nlba : cur_cmd_nlbax4[15:0];
assign intv_inb_start  = {hwr_resv_buf_data_out[39:32], hwr_resv_buf_data_out[359:320]};
assign intv_inb_mnum   = 1'b0;

assign next_hwr_resv_buf_pop = hwr_resv_buf_pop_intv_flag | hwr_resv_buf_pop_ldm_flag;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    current_interbuf_id   <= 3'b0;
  end
  else if(next_hwr_resv_buf_pop) begin
    current_interbuf_id   <= next_interbuf_id;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    hwr_inter_buf_data_in <= 698'h0;
  end
  else if(next_intv_hwr_inb_push) begin
    hwr_inter_buf_data_in <= next_hwr_inter_buf_data_in;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    intv_hwr_inb_data <= 108'h0;
  end
  else if(next_intv_hwr_inb_push) begin
    intv_hwr_inb_data <= next_intv_hwr_inb_data;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    hwr_resv_buf_pop       <= 1'b0;
    hwr_inter_buf_push     <= 1'b0;
    intv_hwr_inb_push      <= 1'b0;
    current_intv_inb_state <= 1'b0;
  end
  else begin
    hwr_resv_buf_pop       <= next_hwr_resv_buf_pop;
    hwr_inter_buf_push     <= next_hwr_inter_buf_push;
    intv_hwr_inb_push      <= next_intv_hwr_inb_push;
    current_intv_inb_state <= next_intv_inb_state;
  end
end

always @(*) begin
  hwr_resv_buf_pop_intv_flag = 1'b0;
  next_interbuf_id           = current_interbuf_id;
  hwr_inter_buf_seg_consumed = 1'b0;
  next_hwr_inter_buf_push    = 1'b0;
  next_hwr_inter_buf_data_in = hwr_inter_buf_data_in;
  next_intv_hwr_inb_push     = 1'b0;
  next_intv_hwr_inb_data     = 108'h0;

  case(current_intv_inb_state)
  `HWR_INTV_INB_IDLE : begin

                       if(hwr_en & hwr_itv_req_en & !hwr_resv_buf_empty & !hwr_inter_buf_full & !intv_hwr_inb_full) begin

                         hwr_resv_buf_pop_intv_flag = 1'b1;

                         next_interbuf_id           = hwr_inter_buf_aval_seg_num;
                         hwr_inter_buf_seg_consumed = 1'b1;
                         next_hwr_inter_buf_push    = 1'b1;
                         next_hwr_inter_buf_data_in = hwr_resv_buf_data_out;

                         next_intv_hwr_inb_push     = 1'b1;
                         next_intv_hwr_inb_data     = {intv_inb_mnum, intv_inb_start, intv_inb_len, intv_inb_opid, intv_inb_opcode};
                         next_intv_inb_state        = `HWR_INTV_INB_PUSH;
                       end
                       else
                         next_intv_inb_state        = `HWR_INTV_INB_IDLE;
                       end
  `HWR_INTV_INB_PUSH : begin
                         next_intv_inb_state        = `HWR_INTV_INB_IDLE;
                       end
  default            : begin
                         next_intv_inb_state        = `HWR_INTV_INB_IDLE;
                       end
  endcase
end






assign cur_host_sqid = phy_sq_hostid_vec[tmp_phys_sqid[7:0]];

assign fuid_hnlba     = cur_ldm_cmd[399:384];
assign fuid_cfg_valid = 1'b1;
assign fuid_upd_cq    = hwr_rply_cq;
assign fuid_port_id   = cur_ldm_cmd[568];
assign fuid_ctrl_id   = cur_ldm_cmd[558:552];
assign tmp_phys_sqid  = cur_ldm_cmd[535:512] - 24'd128;
assign fuid_phys_sqid = tmp_phys_sqid[15:0];
assign fuid_phys_cqid = {8'b0, cur_ldm_cmd[543:536]};
assign fuid_cmd_id    = cur_ldm_cmd[31:16];
assign fuid_host_sqid = cur_host_sqid;

assign fuid_req_info  = {fuid_hnlba, 5'b0, fuid_cfg_valid, fuid_upd_cq,
                         fuid_port_id, 1'b0, fuid_ctrl_id, fuid_phys_sqid,
                         fuid_phys_cqid, fuid_cmd_id, fuid_host_sqid};


assign cur_hwr_ldmlink_addr0 = {1'b0, hwr_ldlink_base_addr} + {48'h0, next_cur_ldm_cmd_uid[10:0], 6'b0};
assign cur_hwr_ldmlink_addr1 = {1'b0, cur_hwr_ldmlink_addr0[63:0]} + 65'h20;


assign ldlink_lba_size = cur_ldm_cmd[575:573] == 3'b0;
assign ldlink_meta_size     = !cur_ldm_cmd[576] ? 3'b0:
                              cur_ldm_cmd[579:577]==3'b0 ? 3'b1 :
                              cur_ldm_cmd[579:577]==3'b1 ? 3'b10 :
                              cur_ldm_cmd[579:577]==3'b11 ? 3'b11 : 3'b1;
assign ldlink_meta_ptr_true = cur_ldm_cmd[580];
assign ldlink_ctrl_id       = cur_ldm_cmd[558:552];
assign ldlink_port_id       = cur_ldm_cmd[568];
assign ldlink_psdt          = cur_ldm_cmd[15:14];
assign ldlink_lbat          = cur_ldm_cmd[495:480];
assign ldlink_lbatm         = cur_ldm_cmd[511:496];
assign ldlink_lbst_lbrt     = {cur_ldm_cmd[111:64], cur_ldm_cmd[479:448]};
assign ldlink_stc           = cur_ldm_cmd[408];
assign ldlink_lbstm         = cur_ldm_cmd[656:593];
assign ldlink_sts           = cur_ldm_cmd[592:586];
assign ldlink_prinfo        = cur_ldm_cmd[413:410];
assign ldlink_e2e_prot_loc  = cur_ldm_cmd[585];
assign ldlink_e2e_prot_type = cur_ldm_cmd[582:581];
assign ldlink_e2e_prot_fmt  = cur_ldm_cmd[584:583];
assign ldlink_inv_pi_prechk = 1'b0;
assign ldlink_dec_mode      = hwr_crypto_mode;
assign ldlink_dec_type      = hwr_crypto_type;
assign ldlink_key_id        = hwr_crypto_key[3:0];
assign ldlink_sm4_hwc_en    = hwr_crypto_hit & hwr_crypto_en & hwr_crypto_sm4;
assign ldlink_aes_hwc_en    = hwr_crypto_hit & hwr_crypto_en & hwr_crypto_aes;
assign ldlink_slba          = cur_ldm_cmd[383:320];
assign ldlink_dptr          = cur_ldm_cmd[319:192];
assign ldlink_mptr          = cur_ldm_cmd[191:128];

assign cur_hwr_ldmlink_fmt = {ldlink_mptr, ldlink_dptr, ldlink_slba,
                              5'h0, ldlink_aes_hwc_en, ldlink_sm4_hwc_en, ldlink_key_id, ldlink_dec_type, ldlink_dec_mode, ldlink_inv_pi_prechk,
                              ldlink_e2e_prot_fmt, ldlink_e2e_prot_type, ldlink_e2e_prot_loc, ldlink_prinfo, ldlink_sts,
                              ldlink_lbstm,
                              15'h0, ldlink_stc, ldlink_lbst_lbrt,
                              ldlink_lbatm, ldlink_lbat,
                              17'h0, ldlink_psdt, ldlink_port_id, ldlink_ctrl_id, ldlink_meta_ptr_true, ldlink_meta_size, ldlink_lba_size};

reg  [64:0]   last_elba;
wire [64:0]   cur_elba;
wire          cur_is_seq;
reg  [15:0]   cur_seq_num;
wire [15:0]   next_seq_num;
reg           cur_seq_keep;
wire          next_seq_keep;
reg  [15:0]   cur_outstd_num;
wire [16:0]   next_outstd_num;

assign cur_elba = {1'b0, cur_ldm_cmd[383:320]} + {49'b0, cur_ldm_cmd[399:384]};

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    last_elba <= {65{1'b1}};
  else if(hwr_rc_buf_push)
    last_elba <= cur_elba;
end

assign cur_is_seq = {1'b0, cur_ldm_cmd[383:320]} == {1'b0, last_elba[63:0]} + 65'b1;
assign next_seq_num = hwr_rc_buf_push & cur_is_seq & cur_seq_num!=16'hFFFF ? cur_seq_num + 1'b1 :
                      hwr_rc_buf_push & cur_is_seq & cur_seq_num==16'hFFFF ? 16'h0 :
                      hwr_rc_buf_push & !cur_is_seq ? 16'h0 : cur_seq_num;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_seq_num <= 16'h0;
  else
    cur_seq_num <= next_seq_num;
end

assign next_seq_keep = (hwr_rc_buf_push & cur_is_seq & cur_seq_num==16'hFFFF) | !(cur_seq_keep & hwr_rc_buf_push & !cur_is_seq);

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_seq_keep <= 1'b0;
  else if((hwr_rc_buf_push & cur_is_seq & cur_seq_num==16'hFFFF) | (cur_seq_keep & hwr_rc_buf_push & !cur_is_seq))
    cur_seq_keep <= next_seq_keep;
end


assign next_outstd_num = (!seq_infer_en | clear_io_depth) ? 17'h0 :
                         hwr_rc_buf_push & rls_read_cq ? {1'b0, cur_outstd_num} :
                         rls_read_cq ? {1'b0, cur_outstd_num} - 17'h1 :
                         hwr_rc_buf_push ? {1'b0, cur_outstd_num} + 17'h1 : {1'b0, cur_outstd_num};

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_outstd_num <= 16'h0;
  else
    cur_outstd_num <= next_outstd_num[15:0];
end

assign cur_rc_itv_req_en = hwr_en & hwr_itv_req_en;
assign cur_rc_uid_req_en = hwr_en & hwr_uid_req_en;
assign cur_rc_io_depth   = cur_outstd_num < 16'hFF ? cur_outstd_num[7:0] : 8'hFF;
assign cur_rc_seq_tag    = seq_infer_en & (cur_seq_keep | cur_seq_num >= seq_infer_thr);
assign cur_rc_oct        = cur_ldm_cmd_oct;
assign cur_rc_from_cmb   = cur_ldm_cmd[569];
assign cur_rc_prp_num    = cur_ldm_cmd[688:673];
assign cur_rc_prp_ofs    = cur_ldm_cmd[672:657];

assign cur_rc_fmt = {1'b0,
                     1'b0, ldlink_ctrl_id, cur_rc_from_cmb, 3'b0, 1'b0, ldlink_port_id, 9'h0, cur_ldm_cmd[697:689],
                     cur_rc_prp_num, cur_rc_prp_ofs,
                     9'h0, cur_rc_io_depth, cur_rc_seq_tag, cur_rc_itv_req_en, cur_rc_oct, cur_rc_uid_req_en, cur_ldm_cmd_uid,
                     fuid_phys_sqid, fuid_phys_cqid,
                     cur_ldm_cmd[511:0]};

assign next_ldm_cmd_oct = hwr_itv_req_en ? intv_hwr_outb_data[7:0] == 8'b0 : 1'b0;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_ldm_cmd_oct <= 1'b0;
  else if(intv_hwr_outb_pop)
    cur_ldm_cmd_oct <= next_ldm_cmd_oct;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_ldm_cmd <= 698'h0;
  else if(current_ldm_state == `HWR_LDM_POPCMD)
    cur_ldm_cmd <= next_cur_ldm_cmd;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n)
    cur_ldm_cmd_uid <= 11'h0;
  else if(hwr_fuid_req & hwr_fuid_ack)
    cur_ldm_cmd_uid <= next_cur_ldm_cmd_uid;
end


always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    hwr_ldlink_wr_addr  <= 64'h0;
    hwr_ldlink_wr_size  <= 10'h0;
    hwr_ldlink_wr_int_id <= 20'h0;
    hwr_ldlink_wr_data  <= 256'h0;
  end
  else if(next_hwr_ldlink_wr_req) begin
    hwr_ldlink_wr_addr  <= next_hwr_ldlink_wr_addr ;
    hwr_ldlink_wr_size  <= next_hwr_ldlink_wr_size ;
    hwr_ldlink_wr_int_id <= next_hwr_ldlink_wr_int_id;
    hwr_ldlink_wr_data  <= next_hwr_ldlink_wr_data ;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    hwr_fuid_req_info <= 96'h0;
  end
  else if(next_hwr_fuid_req) begin
    hwr_fuid_req_info <= next_hwr_fuid_req_info;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    current_ldm_state <= 3'b0;
    hwr_fuid_req      <= 1'b0;
    hwr_ldlink_wr_req <= 1'b0;
  end
  else begin
    current_ldm_state <= next_ldm_state;
    hwr_fuid_req      <= next_hwr_fuid_req;
    hwr_ldlink_wr_req <= next_hwr_ldlink_wr_req;
  end
end


always @(*) begin
  hwr_resv_buf_pop_ldm_flag = 1'b0;
  intv_hwr_outb_pop         = 1'b0;
  hwr_inter_buf_pop_seg     = 3'b0;
  hwr_inter_buf_pop         = 1'b0;
  next_cur_ldm_cmd          = cur_ldm_cmd;
  next_hwr_fuid_req         = 1'b0;
  next_hwr_fuid_req_info    = hwr_fuid_req_info;
  next_cur_ldm_cmd_uid      = cur_ldm_cmd_uid;
  next_hwr_ldlink_wr_req    = 1'b0;
  next_hwr_ldlink_wr_addr   = hwr_ldlink_wr_addr;
  next_hwr_ldlink_wr_size   = hwr_ldlink_wr_size;
  next_hwr_ldlink_wr_int_id  = hwr_ldlink_wr_int_id;
  next_hwr_ldlink_wr_data   = hwr_ldlink_wr_data;
  hwr_rc_buf_push           = 1'b0;
  hwr_rc_buf_data_in        = 641'h0;

  case(current_ldm_state)
  `HWR_LDM_IDLE   : begin
                    if(hwr_en & hwr_itv_req_en & !intv_hwr_outb_empty & !hwr_inter_buf_empty) begin
                      intv_hwr_outb_pop     = 1'b1;
                      hwr_inter_buf_pop_seg = intv_hwr_outb_data[10:8];
                      hwr_inter_buf_pop     = 1'b1;
                      next_ldm_state        = `HWR_LDM_POPCMD;
                    end
                    else if((!hwr_en | !hwr_itv_req_en) & !hwr_resv_buf_empty) begin

                      hwr_resv_buf_pop_ldm_flag = 1'b1;
                      next_ldm_state        = `HWR_LDM_POPCMD;
                    end
                    else
                      next_ldm_state        = `HWR_LDM_IDLE;
                    end
  `HWR_LDM_POPCMD : begin
                      next_cur_ldm_cmd      = (hwr_en & hwr_itv_req_en) ? hwr_inter_buf_data_out : hwr_resv_buf_data_out;
                      if(hwr_en & hwr_uid_req_en)
                        next_ldm_state        = `HWR_LDM_REQUID;
                      else
                        next_ldm_state        = `HWR_LDM_PUSH;
                    end
  `HWR_LDM_REQUID : begin

                      next_hwr_fuid_req        = 1'b1;
                      next_hwr_fuid_req_info   = fuid_req_info;
                      next_ldm_state           = `HWR_LDM_UID;
                    end
  `HWR_LDM_UID    : begin
                      if(hwr_fuid_req & hwr_fuid_ack) begin
                        next_cur_ldm_cmd_uid     = hwr_fuid_ack_info;

                        next_hwr_ldlink_wr_req   = 1'b1;
                        next_hwr_ldlink_wr_addr  = cur_hwr_ldmlink_addr0[63:0];
                        next_hwr_ldlink_wr_size  = 10'h40;
                        next_hwr_ldlink_wr_int_id = {8'h0, 1'b0, next_cur_ldm_cmd_uid};
                        next_hwr_ldlink_wr_data  = cur_hwr_ldmlink_fmt[255:0];
                        next_ldm_state           = `HWR_LDM_LINK0;
                      end
                      else begin
                        next_hwr_fuid_req        = 1'b1;
                        next_ldm_state           = `HWR_LDM_UID;
                      end
                    end


  `HWR_LDM_LINK0,
  `HWR_LDM_LINK1  : begin
                      if(hwr_ldlink_wr_req & hwr_ldlink_wr_ack & (current_ldm_state == `HWR_LDM_LINK0)) begin
                        next_hwr_ldlink_wr_req    = 1'b1;
                        next_hwr_ldlink_wr_addr   = cur_hwr_ldmlink_addr1[63:0];
                        next_hwr_ldlink_wr_int_id = {8'h0, 1'b1, cur_ldm_cmd_uid};
                        next_hwr_ldlink_wr_data   = cur_hwr_ldmlink_fmt[511:256];
                        next_ldm_state            = `HWR_LDM_LINK1;
                      end
                      else if(hwr_ldlink_wr_req & hwr_ldlink_wr_ack & !hwr_rc_buf_full) begin
                        hwr_rc_buf_push           = 1'b1;
                        hwr_rc_buf_data_in        = cur_rc_fmt;
                        next_ldm_state            = `HWR_LDM_IDLE;
                      end
                      else if(hwr_ldlink_wr_req & hwr_ldlink_wr_ack) begin
                        next_ldm_state            = `HWR_LDM_PUSH;
                      end
                      else begin
                        next_hwr_ldlink_wr_req    = 1'b1;
                        next_ldm_state            = current_ldm_state;
                      end
                    end
  `HWR_LDM_PUSH   : begin
                      if(!hwr_rc_buf_full) begin
                        hwr_rc_buf_push        = 1'b1;
                        hwr_rc_buf_data_in     = cur_rc_fmt;
                        next_ldm_state           = `HWR_LDM_IDLE;
                      end
                      else
                        next_ldm_state           = `HWR_LDM_PUSH;
                    end
  default         : next_ldm_state           = `HWR_LDM_IDLE;
  endcase
end


assign hwr_rc_buf_flush = 1'b0;

nvmc_flop_based_queue_flush #(641, 4, 2) hwr_rc_buf (
    .clk      (clk                ),
    .rst_n    (rst_n              ),
    .push     (hwr_rc_buf_push    ),
    .pop      (hwr_rc_buf_pop     ),
    .empty    (hwr_rc_buf_empty   ),
    .flush    (hwr_rc_buf_flush   ),
    .full     (hwr_rc_buf_full    ),
    .data_in  (hwr_rc_buf_data_in ),
    .data_out (hwr_rc_buf_data_out)
);



assign next_hwr_rc_buf_pop = !hwr_rc_buf_pop & !hwr_rc_buf_empty & !(hwr_rc_val & !hwr_rc_ack);

assign next_hwr_rc_val = (hwr_rc_val & !hwr_rc_ack) ? 1'b1 : next_hwr_rc_buf_pop;
assign next_hwr_rc_cmd = (hwr_rc_val & !hwr_rc_ack) ? hwr_rc_cmd : hwr_rc_buf_data_out;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    hwr_rc_buf_pop <= 1'b0;
    hwr_rc_val     <= 1'b0;
  end
  else begin
    hwr_rc_buf_pop <= next_hwr_rc_buf_pop;
    hwr_rc_val     <= next_hwr_rc_val;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    hwr_rc_cmd     <= 641'h0;
  end
  else if(next_hwr_rc_val) begin
    hwr_rc_cmd     <= next_hwr_rc_cmd;
  end
end


endmodule
