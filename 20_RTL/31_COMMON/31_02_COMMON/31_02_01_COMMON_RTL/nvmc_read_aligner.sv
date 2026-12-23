module nvmc_read_aligner #(
  parameter DATAW     = 512,
  parameter SDBDW     = 4,
  parameter JOB_DEPTH = 4,
  parameter JLST_DEP  = (JOB_DEPTH/2)
)(
  input                              job_push,
  output logic                       job_full,
  input        [12:0]                job_byte_num,
  input        [$clog2(DATAW/8)-1:0] job_addr,
  input                              job_last,
  input        [SDBDW-1:0]           job_sideband,
  input                              job_flush,
  output logic                       job_empty,
  output logic                       job_idle,
  output logic                       job_obusy,
  input                              ualgn_din_vld,
  input        [DATAW-1:0]           ualgn_din_data,
  input        [DATAW/8-1:0]         ualgn_din_parity,
  output logic                       algn_dout_vld,
  output logic [DATAW-1:0]           algn_dout_data,
  output logic [DATAW/8-1:0]         algn_dout_parity,
  output logic [SDBDW-1:0]           algn_dout_sideband,
  output logic                       algn_dout_last,
  output logic [19:0]                algn_last_byte_num,

  input                              clk,
  input                              rst_n
);
  localparam DBN        = DATAW/8;
  `ifdef D_NVMC_RD_ALGN_VZ_PARITY
  localparam DATA_EW    = (DATAW+DBN);
  `else
  localparam DATA_EW    = DATAW;
  `endif
  localparam ADDRW      = $clog2(DATAW/8);
  localparam JLST_DEP_W = $clog2(JLST_DEP);
  localparam JOB_IFOW   = SDBDW+1+ADDRW+13;
  typedef struct packed {
    logic [SDBDW-1:0] sideband;
    logic             last;
    logic [ADDRW-1:0] addr;
    logic [12:0]      byte_num;
  } job_info_t;

  logic                  cur_job_set_immed;
  logic                  cur_job_set0;
  logic                  cur_job_set1;
  logic                  cur_job_vld;
  job_info_t  cur_job_info  ;
  logic                  job_fifo_push;
  job_info_t  job_fifo_din  ;
  logic                  job_fifo_pop;
  job_info_t  job_fifo_dout ;
  logic                  job_fifo_full;
  logic                  cur_jlst_clr_wait;
  logic                  cur_jlst_clr_en;
  logic [JLST_DEP_W-1:0] jlst_otsd_cnt;
  logic [JLST_DEP_W:0]   jlst_otsd_cnt_ax;
  logic                  jlst_congest_set;
  logic                  jlst_congest_lch;

  logic [13:0]           job_src_end_addr;
  logic [12:0]           job_src_din_remn;
  logic [13:0]           job_src_din_remn_nxt;
  logic [ADDRW:0]        job_src_din_upr_size;
  logic [ADDRW:0]        job_src_din_size;
  logic                  job_src_din_fst_n;
  logic                  job_src_din_al_last;
  logic                  job_src_din_done;

  logic                  congest_full;
  logic                  congest_empty;
  logic                  congest_push;
  logic                  congest_pop;
  logic                  congest_pop_d;
  logic [DATA_EW-1:0]    congest_din;
  logic [DATA_EW-1:0]    congest_dout;
  logic                  congest_flush;
  logic [DATAW-1:0]      congest_o_data;
  logic [JLST_DEP_W-1:0] congest_avail;
  logic [JLST_DEP_W:0]   congest_stbl_avail;

  logic                  ahigh_din_vld;
  logic [ADDRW:0]        ahigh_din_size;
  logic [DATAW-1:0]      ahigh_din_data;
  logic [ADDRW:0]        alow_din_size;
  job_info_t          alow_job_info         ;
  logic                  alow_din_vld;
  logic [DATAW-1:0]      alow_din_data;
  logic                  alow_din_last;
  logic                  fade_job_last_raise;
  logic                  fade_job_last;

  logic                  addr_algn_vld;
  logic [DATAW-1:0]      addr_algn_data;
  logic [DATAW-1:0]      addr_algn_data_r;
  logic [ADDRW+1:0]      addr_algn_size_aval;
  logic [ADDRW:0]        addr_algn_size_actv;
  logic [DATAW*2-1:0]    data_bufln;
  logic [ADDRW:0]        bufln_byte_cnt;
  logic [ADDRW+1:0]      bufln_byte_cnt_ax;
  logic [ADDRW+1:0]      bufln_byte_cnt_mx;
  logic [ADDRW+1:0]      bufln_byte_cnt_nxt;
  logic [ADDRW:0]        bufln_byte_aval;
  logic [ADDRW:0]        bufln_inherit_size;
  logic                  bufln_vld;
  logic                  bufln_exclusive;

  logic [DATAW-1:0]      algn_dout_data_nxt;
  logic                  algn_dout_last_nxt;
  logic [20:0]           algn_last_byte_num_eb;

  logic                  jlst_dout_ongo;
  logic [13:0]           jlst_i2o_bytes_sum;

  `ifdef D_NVMC_RD_ALGN_VZ_PARITY
  logic [DBN-1:0]        congest_o_parity;
  logic [DBN-1:0]        ahigh_din_parity;
  logic [DBN-1:0]        alow_din_parity;
  logic [DBN-1:0]        addr_algn_parity;
  logic [DBN-1:0]        addr_algn_parity_r;
  logic [DBN*2-1:0]      parity_bufln;
  logic [DBN-1:0]        algn_dout_parity_nxt;
  `else
  `endif




  assign cur_job_set_immed = (job_empty &job_push &~(cur_job_vld |cur_jlst_clr_wait));
  assign job_fifo_push     = job_push &(cur_job_vld |(~job_empty));
  assign job_fifo_din      = {job_sideband, job_last, job_addr, job_byte_num};
  assign job_fifo_pop      = ~(cur_job_vld |cur_jlst_clr_wait) &~job_empty;
  assign cur_job_set0      = cur_job_set_immed &(|job_byte_num);
  assign cur_job_set1      = job_fifo_pop &(|job_fifo_dout.byte_num);
  assign job_full          = job_fifo_full |(&jlst_otsd_cnt) |jlst_congest_lch;
  assign job_idle          = ~cur_job_vld &job_empty;
  assign jlst_otsd_cnt_ax  = {1'b0,jlst_otsd_cnt} +{{(JLST_DEP_W-1){1'b0}},2'h2};
  assign jlst_congest_set  = (jlst_otsd_cnt_ax>=congest_stbl_avail) &~congest_stbl_avail[JLST_DEP_W];

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_job_info <= {JOB_IFOW{1'b0}};
    else if(cur_job_set_immed)
      cur_job_info <= {job_sideband, job_last, job_addr, job_byte_num};
    else if(job_fifo_pop)
      cur_job_info <= job_fifo_dout;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_job_vld <= 1'b0;
    else if(cur_job_set0 |cur_job_set1)
      cur_job_vld <= 1'b1;
    else if(job_src_din_done)
      cur_job_vld <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      jlst_otsd_cnt <= {JLST_DEP_W{1'b0}};
    else if((algn_dout_vld &algn_dout_last) |cur_jlst_clr_en)
      if(job_push &job_last)
        jlst_otsd_cnt <= jlst_otsd_cnt;
      else
        jlst_otsd_cnt <= jlst_otsd_cnt -1'b1;
    else if(job_push &job_last)
        jlst_otsd_cnt <= jlst_otsd_cnt +1'b1;
    else
        jlst_otsd_cnt <= jlst_otsd_cnt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      jlst_congest_lch <= 1'b0;
    else if(~jlst_congest_lch &jlst_congest_set)
      jlst_congest_lch <= 1'b1;
    else if(jlst_congest_lch
            &(congest_stbl_avail[JLST_DEP_W] &(~|congest_stbl_avail[JLST_DEP_W-1:0])))
      jlst_congest_lch <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_jlst_clr_wait <= 1'b0;
    else if( (cur_job_set_immed &~(|job_byte_num)) |
             (job_fifo_pop &~(|job_fifo_dout.byte_num)) )
      cur_jlst_clr_wait <= 1'b1;
    else if(cur_jlst_clr_en)
      cur_jlst_clr_wait <= 1'b0;
  end
  assign cur_jlst_clr_en = cur_jlst_clr_wait &~(bufln_vld |algn_dout_vld);




  assign job_src_end_addr    = {1'b0,cur_job_info.byte_num} +{1'b0,{(13-ADDRW){1'b0}},cur_job_info.addr};
  assign job_src_din_al_last = (job_src_din_remn <={{(13-1-ADDRW){1'b0}},job_src_din_upr_size});
  assign job_src_din_done    = job_src_din_al_last &ahigh_din_vld;

  always_comb begin
    if(~job_src_din_fst_n &|cur_job_info.addr)
      job_src_din_upr_size = {1'b0,(~cur_job_info.addr)}+1'b1;
    else
      job_src_din_upr_size = DBN[ADDRW:0];
  end

  always_comb begin
    if(job_src_din_al_last &|job_src_end_addr[ADDRW-1:0])
      if(~job_src_din_fst_n)
        job_src_din_size = ({1'b0,job_src_end_addr[ADDRW-1:0]} -{1'b0,cur_job_info.addr});
      else
        job_src_din_size = {1'b0,job_src_end_addr[ADDRW-1:0]};
    else
      job_src_din_size = job_src_din_upr_size;
  end

  always_comb begin
    if(job_src_din_al_last)
      job_src_din_remn_nxt = 14'h0;
    else
      job_src_din_remn_nxt = ({1'b0,job_src_din_remn} -{1'b0,{(13-1-ADDRW){1'b0}},job_src_din_upr_size});
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      job_src_din_remn <= 13'h0;
    else if(job_flush |cur_jlst_clr_en)
      job_src_din_remn <= 13'h0;
    else if(cur_job_set_immed)
      job_src_din_remn <= job_byte_num;
    else if(job_fifo_pop)
      job_src_din_remn <= job_fifo_dout.byte_num;
    else if(ahigh_din_vld)
      job_src_din_remn <= job_src_din_remn_nxt[12:0];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      job_src_din_fst_n <= 1'b0;
    else if(cur_job_set0 |cur_job_set1)
      job_src_din_fst_n <= 1'b0;
    else if(ahigh_din_vld)
      job_src_din_fst_n <= 1'b1;
  end


  assign congest_push           = (~cur_job_vld |bufln_exclusive |(~congest_empty)) &ualgn_din_vld;
  assign congest_din[DATAW-1:0] = ualgn_din_data;
  assign congest_pop            = ~(bufln_exclusive |congest_empty) &cur_job_vld;
  assign congest_o_data         = congest_dout[DATAW-1:0];
  assign congest_flush          = job_flush |cur_jlst_clr_en;

  assign ahigh_din_vld          = (~bufln_exclusive) &(ualgn_din_vld  |(~congest_empty)) &cur_job_vld;
  assign ahigh_din_size         = {(ADDRW+1){ahigh_din_vld}} &job_src_din_size;
  assign ahigh_din_data         = congest_empty? ualgn_din_data: congest_o_data;
  assign addr_algn_vld          = alow_din_vld;
  assign addr_algn_size_aval    = {1'b0,ahigh_din_size} +{1'b0,alow_din_size[ADDRW:0]};
  assign addr_algn_size_actv  = (|addr_algn_size_aval[ADDRW+1:ADDRW])?
                                  DBN[ADDRW:0]: {1'b0,addr_algn_size_aval[ADDRW-1:0]};
  `ifdef D_NVMC_RD_ALGN_VZ_PARITY
  assign congest_din[DATAW+:DBN] = ualgn_din_parity;
  assign congest_o_parity        = congest_dout[DATAW+:DBN];
  assign ahigh_din_parity        = congest_empty? ualgn_din_parity: congest_o_parity;
  `endif

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      alow_din_size <= {(ADDRW+1){1'b0}};
    else if(~addr_algn_vld &ahigh_din_vld)
      alow_din_size <= job_src_din_size;
    else if(job_src_din_done)
      alow_din_size <= (|addr_algn_size_aval[ADDRW+1:ADDRW])?
                    {addr_algn_size_aval[ADDRW+1],addr_algn_size_aval[ADDRW-1:0]}:
                    {(ADDRW+1){1'b0}};
    else if(alow_din_last)
      alow_din_size <= {(ADDRW+1){1'b0}};
    else
      alow_din_size <= alow_din_size;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      alow_job_info <= {JOB_IFOW{1'b0}};
    else if(~alow_din_vld &ahigh_din_vld)
      alow_job_info <= cur_job_info;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      alow_din_vld <= 1'b0;
    else
      alow_din_vld <= cur_job_vld &ahigh_din_vld;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      alow_din_data <= {DATAW{1'b0}};
    else if(cur_job_vld &ahigh_din_vld)
      alow_din_data <= ahigh_din_data;
  end

  `ifdef D_NVMC_RD_ALGN_VZ_PARITY
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      alow_din_parity <= {DBN{1'b0}};
    else if(cur_job_vld &ahigh_din_vld)
      alow_din_parity <= ahigh_din_parity;
  end
  `endif

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      alow_din_last <= 1'b0;
    else
      alow_din_last <= (cur_job_vld &ahigh_din_vld) &job_src_din_al_last;
  end

  assign fade_job_last_raise = alow_din_last &alow_job_info.last;
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      fade_job_last <= 1'b0;
    else if(algn_dout_last_nxt)
      fade_job_last <= 1'b0;
    else if(fade_job_last_raise)
      fade_job_last <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bufln_exclusive <= 1'b0;
    else
      bufln_exclusive <= fade_job_last_raise;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      congest_stbl_avail <= {1'b1,{JLST_DEP_W{1'b0}}};
    else if(algn_dout_vld &algn_dout_last)
      congest_stbl_avail <= congest_empty? {1'b1,{JLST_DEP_W{1'b0}}}:
                            {1'b0,congest_avail};
    else if(congest_pop_d &congest_empty &~congest_push)
      congest_stbl_avail <= {1'b1,{JLST_DEP_W{1'b0}}};
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      congest_pop_d <= 1'b0;
    else
      congest_pop_d <= congest_pop;
  end




  assign bufln_byte_aval = (bufln_byte_cnt>DBN[ADDRW:0])? DBN[ADDRW:0]: bufln_byte_cnt;
  assign bufln_byte_cnt_ax  = {1'b0,bufln_byte_cnt}
                              +{1'b0,({(ADDRW+1){addr_algn_vld}} &addr_algn_size_actv)};
  assign bufln_byte_cnt_mx  = {1'b0,bufln_byte_cnt}
                              -{1'b0,({(ADDRW+1){bufln_vld}} &bufln_byte_aval)};
  assign bufln_byte_cnt_nxt = {1'b0,bufln_byte_cnt_ax[ADDRW:0]}
                              -{1'b0,({(ADDRW+1){bufln_vld}} &bufln_byte_aval)};

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bufln_byte_cnt <= {(ADDRW+1){1'b0}};
    else if(job_flush |cur_jlst_clr_en)
      bufln_byte_cnt <= {(ADDRW+1){1'b0}};
    else
      bufln_byte_cnt <= bufln_byte_cnt_nxt[ADDRW:0];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bufln_inherit_size <= {(ADDRW+1){1'b0}};
    else if(addr_algn_vld &(~bufln_vld))
      bufln_inherit_size <= bufln_byte_cnt;
    else
      bufln_inherit_size <= bufln_inherit_size;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      job_obusy <= 1'b0;
    else if(job_flush |cur_jlst_clr_en)
      job_obusy <= 1'b0;
    else if(algn_dout_last_nxt &bufln_vld)
      job_obusy <= 1'b0;
    else if(addr_algn_vld)
      job_obusy <= 1'b1;
  end




  assign bufln_vld    = (bufln_byte_cnt >=DBN[ADDRW:0])
                        | ((bufln_byte_cnt < DBN[ADDRW:0]) & (|bufln_byte_cnt)
                          &(fade_job_last));
  assign algn_dout_last_nxt = (~|bufln_byte_cnt_mx) &(~|alow_din_size)
                                &( fade_job_last |fade_job_last_raise );

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      addr_algn_data_r <= {DATAW{1'b0}};
    else if(addr_algn_vld)
      addr_algn_data_r <= addr_algn_data;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      algn_dout_data <= {DATAW{1'b0}};
    else if(bufln_vld)
      algn_dout_data <= algn_dout_data_nxt;
  end

  `ifdef D_NVMC_RD_ALGN_VZ_PARITY
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      addr_algn_parity_r <= {DBN{1'b0}};
    else if(addr_algn_vld)
      addr_algn_parity_r <= addr_algn_parity;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      algn_dout_parity <= {DBN{1'b0}};
    else if(bufln_vld)
      algn_dout_parity <= algn_dout_parity_nxt;
  end
  `else
   assign algn_dout_parity = {DBN{1'b0}};
  `endif

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      algn_dout_vld <= 1'b0;
    else
      algn_dout_vld <= bufln_vld;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      algn_dout_last <= 1'b0;
    else
      algn_dout_last <= algn_dout_last_nxt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      algn_dout_sideband <= {SDBDW{1'b0}};
    else if((~algn_dout_vld &bufln_vld) ||algn_dout_last)
      algn_dout_sideband <= alow_job_info.sideband;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      jlst_dout_ongo <= 1'b0;
    else if(~jlst_dout_ongo &bufln_vld)
      jlst_dout_ongo <= 1'b1;
    else if((algn_dout_vld &algn_dout_last) |cur_jlst_clr_en)
      jlst_dout_ongo <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      jlst_i2o_bytes_sum <= 14'h0;
    else if(cur_jlst_clr_en)
      jlst_i2o_bytes_sum <= 14'h0;
    else if(algn_dout_vld &~bufln_vld)
      if(alow_din_vld &~ahigh_din_vld)
        jlst_i2o_bytes_sum <= {1'b0,alow_job_info.byte_num};
      else
        jlst_i2o_bytes_sum <= 14'h0;
    else if(alow_din_vld &~ahigh_din_vld)
      jlst_i2o_bytes_sum <= {1'b0,jlst_i2o_bytes_sum[12:0]} +{1'b0,alow_job_info.byte_num};
    else
      jlst_i2o_bytes_sum <= jlst_i2o_bytes_sum;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      algn_last_byte_num_eb <= 21'h0;
    else if(~jlst_dout_ongo &bufln_vld)
      algn_last_byte_num_eb <= 21'h0;
    else if(algn_dout_vld &~bufln_vld)
      algn_last_byte_num_eb <= {1'b0,algn_last_byte_num_eb[19:0]}
                                +{ 1'b0,{(20-13){1'b0}}, jlst_i2o_bytes_sum[12:0]};
  end
  assign algn_last_byte_num = algn_last_byte_num_eb[19:0];















  wire [ADDRW+3-1:0]     algn_off_sh;
  wire [ADDRW+3-1:0]     inh_sh;
  wire [ADDRW+3-1:0]     cnt_sh;
  wire [DATAW*2-1:0]     algn_word_sh;
  wire [DATAW*2-1:0]     algn_word_csh;
  wire [DATAW*2-1:0]     algn_word_carry;
  wire [DATAW*2-1:0]     algn_word_keep;
  wire [DATAW*2-1:0]     inh_keep_msk;
  wire [DATAW*2-1:0]     cnt_keep_msk;
  wire [DATAW*2-1:0]     cnt_out_msk;
  wire [DATAW-1:0]       algn_word_lo;
  wire [DATAW-1:0]       algn_word_hi;
  logic [DATAW*2-1:0]    bufln_inh_nxt;
  logic [DATAW*2-1:0]    bufln_cnt_nxt;
  `ifdef D_NVMC_RD_ALGN_VZ_PARITY
  wire [DBN*2-1:0]       parity_word_sh;
  wire [DBN*2-1:0]       parity_word_carry;
  wire [DBN*2-1:0]       parity_word_keep;
  wire [DBN*2-1:0]       inh_bit_msk;
  wire [DBN*2-1:0]       cnt_bit_msk;
  wire [DBN*2-1:0]       cnt_out_bit_msk;
  wire [DBN-1:0]         parity_word_lo;
  wire [DBN-1:0]         parity_word_hi;
  logic [DBN*2-1:0]      parity_inh_nxt;
  logic [DBN*2-1:0]      parity_cnt_nxt;
  `endif

  assign algn_off_sh = {cur_job_info.addr, 3'b000};
  assign inh_sh      = {bufln_inherit_size[ADDRW-1:0], 3'b000};
  assign cnt_sh      = {bufln_byte_cnt[ADDRW-1:0], 3'b000};
  assign inh_keep_msk = {(DATAW*2){1'b1}} >> (DATAW*2 - inh_sh);
  assign cnt_keep_msk = {(DATAW*2){1'b1}} >> (DATAW*2 - cnt_sh);
  assign cnt_out_msk  = bufln_byte_cnt[ADDRW]? {(DATAW*2){1'b1}} : cnt_keep_msk;

  assign algn_word_lo = alow_din_data >> algn_off_sh;
  assign algn_word_hi = ahigh_din_data << (DATAW - algn_off_sh);

  assign algn_word_carry = (data_bufln >> DATAW) &inh_keep_msk;
  assign algn_word_keep  = data_bufln &cnt_keep_msk;
  assign algn_word_sh    = {{DATAW{1'b0}}, addr_algn_data} << inh_sh;
  assign algn_word_csh   = {{DATAW{1'b0}}, addr_algn_data} << cnt_sh;

  assign bufln_inh_nxt = bufln_inherit_size[ADDRW]? {(DATAW*2){1'b0}}
                                                  : (algn_word_sh | algn_word_carry);
  assign bufln_cnt_nxt = bufln_byte_cnt[ADDRW]? {(DATAW*2){1'b0}}
                                              : (algn_word_csh | algn_word_keep);

  always_comb begin
    if(~alow_din_vld)
      addr_algn_data = addr_algn_data_r;
    else
      addr_algn_data = algn_word_lo | algn_word_hi;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      data_bufln <= {(DATAW*2){1'b0}};
    else if(addr_algn_vld &bufln_vld)
      data_bufln <= bufln_inh_nxt;
    else if(addr_algn_vld)
      data_bufln <= bufln_cnt_nxt;
    else if(bufln_vld)
      data_bufln <= {DATAW{1'b0}} | (data_bufln >> DATAW);
    else
      data_bufln <= data_bufln;
  end

  always_comb begin
    algn_dout_data_nxt = data_bufln[DATAW-1:0] &cnt_out_msk[DATAW-1:0];
  end

  `ifdef D_NVMC_RD_ALGN_VZ_PARITY
  assign inh_bit_msk = {(DBN*2){1'b1}} >> (DBN*2 - bufln_inherit_size[ADDRW-1:0]);
  assign cnt_bit_msk = {(DBN*2){1'b1}} >> (DBN*2 - bufln_byte_cnt[ADDRW-1:0]);
  assign cnt_out_bit_msk = bufln_byte_cnt[ADDRW]? {(DBN*2){1'b1}} : cnt_bit_msk;

  assign parity_word_lo = alow_din_parity >> cur_job_info.addr;
  assign parity_word_hi = ahigh_din_parity << (DBN - cur_job_info.addr);

  assign parity_word_carry = (parity_bufln >> DBN) &inh_bit_msk;
  assign parity_word_keep  = parity_bufln &cnt_bit_msk;
  assign parity_word_sh    = {{DBN{1'b0}}, addr_algn_parity} << bufln_inherit_size[ADDRW-1:0];

  assign parity_inh_nxt = bufln_inherit_size[ADDRW]? {(DBN*2){1'b0}}
                                                   : (parity_word_sh | parity_word_carry);
  assign parity_cnt_nxt = bufln_byte_cnt[ADDRW]? {(DBN*2){1'b0}}
                                               : ({{DBN{1'b0}}, addr_algn_parity} << bufln_byte_cnt[ADDRW-1:0])
                                                 | parity_word_keep;

  always_comb begin
    if(~alow_din_vld)
      addr_algn_parity = addr_algn_parity_r;
    else
      addr_algn_parity = parity_word_lo | parity_word_hi;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      parity_bufln <= {(DBN*2){1'b0}};
    else if(addr_algn_vld &bufln_vld)
      parity_bufln <= parity_inh_nxt;
    else if(addr_algn_vld)
      parity_bufln <= parity_cnt_nxt;
    else if(bufln_vld)
      parity_bufln <= {DBN{1'b0}} | (parity_bufln >> DBN);
    else
      parity_bufln <= parity_bufln;
  end

  always_comb begin
    algn_dout_parity_nxt = parity_bufln[DBN-1:0] &cnt_out_bit_msk[DBN-1:0];
  end
  `endif





nvmc_sync_fifo #(
  .WIDTH (JOB_IFOW ),
  .DEPTH (JOB_DEPTH)
) job_fifo (
  .clk      (clk          ),
  .rst_n    (rst_n        ),
  .push     (job_fifo_push),
  .pop      (job_fifo_pop ),
  .flush    (job_flush    ),
  .data_in  (job_fifo_din ),
  .data_out (job_fifo_dout),
  .empty    (job_empty    ),
  .full     (job_fifo_full),
  .avail    ()
);

nvmc_sync_fifo #(
  .WIDTH (DATA_EW ),
  .DEPTH (JLST_DEP)
) congest_data_fifo (
  .clk      (clk          ),
  .rst_n    (rst_n        ),
  .push     (congest_push ),
  .pop      (congest_pop  ),
  .flush    (congest_flush),
  .data_in  (congest_din  ),
  .data_out (congest_dout ),
  .empty    (congest_empty),
  .full     (congest_full ),
  .avail    (congest_avail)
);




endmodule
