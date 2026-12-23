module nvmc_write_aligner #(
  parameter DATAW     = 512,
  parameter SDBDW     = 4,
  parameter JOB_DEPTH = 4
)(
  input                              job_push,
  output logic                       job_full,
  input        [12:0]                job_byte_num,
  input        [$clog2(DATAW/8)-1:0] job_addr,
  input        [SDBDW-1:0]           job_sideband,
  input                              job_last,
  input                              job_flush,
  output logic                       job_empty,
  output logic                       job_idle,
  input                              algn_din_empty,
  output logic                       algn_din_pop,
  input                              algn_din_vld,
  input        [DATAW-1:0]           algn_din_data,
  input        [DATAW/8-1:0]         algn_din_parity,
  output logic                       ualgn_dout_vld,
  input                              ualgn_dout_rdy,
  output logic [DATAW-1:0]           ualgn_dout_data,
  output logic [DATAW/8-1:0]         ualgn_dout_parity,
  output logic [SDBDW-1:0]           ualgn_dout_sideband,
  output logic                       ualgn_dout_last,
  output logic [12:0]                ualgn_dout_job_size,
  output logic                       ualgn_dout_job_last,

  input                              clk,
  input                              rst_n
);
  localparam DBN       = DATAW/8;
  localparam ADDRW     = $clog2(DATAW/8);
  localparam IARR_DEP  = 3+3;
  localparam JOB_IFOW  = SDBDW+ADDRW+1+13;
  typedef struct packed {
    logic [SDBDW-1:0] sideband;
    logic             last;
    logic [ADDRW-1:0] addr;
    logic [12:0]      byte_num;
  } job_info_t;

  logic                job_fifo_push;
  job_info_t  job_fifo_din  ;
  logic                job_fifo_pop;
  job_info_t  job_fifo_dout ;
  logic                dreq_job_set_imme;
  logic                dreq_job_set0;
  logic                dreq_job_set1;
  logic                dreq_job_vld;
  job_info_t  dreq_job_info     ;
  logic                dreq_i2o_wait;
  logic                dreq_i2o_clear;
  logic                dreq_job_clear;
  logic [ADDRW-1:0]    dreq_i2o_local_remn;

  logic [13:0]         dreq_local_remn;
  logic [13:0]         dreq_new_remn;
  logic                dreq_new_pop;
  logic                dreq_new_last_pop;
  logic [1:0]          dreq_new_otsd_cnt;

  genvar                dai;
  logic [DATAW-1:0]    din_data_arr[IARR_DEP-1:0];
  logic                din_vld_last;
  logic [2:0]          din_arr_cnt;
  logic [2:0]          din_arr_wr_ptr;
  logic [IARR_DEP-1:0] din_arr_vlds;
  logic                din_arr_actv;
  logic [2:0]          din_new_cnt;
  logic                din_arr_busy;
  logic                din_arr_pop;

  logic [DATAW-1:0]    actv_data_new;
  logic [DATAW-1:0]    actv_data_old;
  logic [DATAW-1:0]    catnt_data_new;
  logic [DATAW-1:0]    catnt_data_old;
  logic [DATAW-1:0]    shftd_ualgn_data;

  logic                dopre_jlst_clear;
  job_info_t        dopre_job_info      ;
  logic [ADDRW+2:0]    dopre_src_bytes;
  logic [ADDRW+2:0]    dopre_src_bytes_ax;
  logic [ADDRW+2:0]    dopre_src_bytes_nxt;
  logic [ADDRW-1:0]    ualgn_dout_old_remn;
  logic [ADDRW-1:0]    ualgn_dout_saddr;
  logic                ualgn_dout_dst_req;
  logic                ualgn_dout_src_aval;
  logic                ualgn_dout_drv;
  logic                ualgn_dout_fst_n;
  logic                ualgn_dout_al_last;
  logic                ualgn_dout_tail;
  logic                ualgn_dout_load;
  logic                ualgn_dout_done;
  logic [ADDRW:0]      ualgn_dout_cyc_size;
  logic [ADDRW:0]      ualgn_dout_actv_size;
  logic                ualgn_dout_prepare;
  logic                ualgn_dout_busy;
  logic [12:0]         ualgn_dout_remn;
  logic [13:0]         ualgn_dout_remn_nxt;
  logic                ualgn_dout_old_imat;
  `ifdef D_NVMC_WR_ALGN_VZ_PARITY
  logic [DBN-1:0]      din_parity_arr[IARR_DEP-1:0];
  logic [DBN-1:0]      actv_parity_new;
  logic [DBN-1:0]      actv_parity_old;
  logic [DBN-1:0]      catnt_parity_new;
  logic [DBN-1:0]      catnt_parity_old;
  logic [DBN-1:0]      shftd_ualgn_parity;
  `endif





  assign dreq_job_set_imme = job_push &job_idle;
  assign job_fifo_push     = job_push &~job_idle;
  assign job_fifo_din      = {job_sideband, job_last, job_addr, job_byte_num};
  assign job_fifo_pop      = ~dreq_job_vld &~job_empty &~dreq_i2o_wait;
  assign dreq_job_set0     = dreq_job_set_imme &(|job_byte_num);
  assign dreq_job_set1     = job_fifo_pop &(|job_fifo_dout.byte_num);
  assign job_idle          = ~dreq_job_vld &job_empty &~dreq_i2o_wait;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dreq_job_info <= {JOB_IFOW{1'b0}};
    else if(dreq_job_set_imme)
      dreq_job_info <= {job_sideband, job_last, job_addr, job_byte_num};
    else if(job_fifo_pop)
      dreq_job_info <= job_fifo_dout;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dreq_job_vld <= 1'b0;
    else if(dreq_job_set0 |dreq_job_set1)
      dreq_job_vld <= 1'b1;
    else if(din_vld_last)
      dreq_job_vld <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dreq_i2o_wait <= 1'h0;
    else if(dreq_job_set_imme |job_fifo_pop)
      dreq_i2o_wait <= 1'b1;
    else if(ualgn_dout_prepare)
      dreq_i2o_wait <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dreq_i2o_local_remn <= {ADDRW{1'b0}};
    else if(dreq_job_set0 |dreq_job_set1)
      dreq_i2o_local_remn <= dreq_local_remn[ADDRW-1:0];
    else if(ualgn_dout_prepare)
      dreq_i2o_local_remn <= {ADDRW{1'b0}};
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dreq_i2o_clear <= 1'b0;
    else
      dreq_i2o_clear <= dreq_job_clear;
  end






  assign dreq_job_clear = (dreq_job_set_imme &~(|job_byte_num)) |
                          (job_fifo_pop &~(|job_fifo_dout.byte_num));
  assign dreq_new_pop      = |dreq_new_remn[12:0];
  assign algn_din_pop      = dreq_new_pop &~algn_din_empty &(~din_arr_busy);
  assign dreq_new_last_pop = (dreq_new_remn[12:0] <=DBN[12:0]) &algn_din_pop;
  assign din_vld_last = dreq_job_vld &(
                              ((dreq_new_otsd_cnt==2'h1) &algn_din_vld)
                            | ((~|dreq_new_otsd_cnt))
                          ) &~dreq_new_pop;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dreq_new_remn <= 14'h0;
    else if(dreq_job_set0)
      if(job_byte_num >dreq_local_remn[12:0])
        dreq_new_remn <= ({1'b0,job_byte_num} -{1'b0,dreq_local_remn[12:0]});
      else
        dreq_new_remn <= 14'h0;
    else if(dreq_job_set1)
      if(job_fifo_dout.byte_num >dreq_local_remn[12:0])
        dreq_new_remn <= ({1'b0,job_fifo_dout.byte_num} -{1'b0,dreq_local_remn[12:0]});
      else
        dreq_new_remn <= 14'h0;
    else if(algn_din_pop)
      if(DBN[12:0] >= dreq_new_remn[12:0])
        dreq_new_remn <= 14'h0;
      else
        dreq_new_remn <= ({1'b0,dreq_new_remn[12:0]} -{1'b0,DBN[12:0]});
    else
      dreq_new_remn <= dreq_new_remn;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dreq_local_remn <= 14'h0;
    else if(dreq_job_clear)
      dreq_local_remn <= 14'h0;
    else if(din_vld_last)
      if(dreq_job_info.last)
        dreq_local_remn <= 14'h0;
      else
        dreq_local_remn <= ({1'b0,dreq_local_remn[12:0]} -{1'b0,dreq_job_info.byte_num});
    else if(algn_din_pop)
      dreq_local_remn <= {1'b0,dreq_local_remn[12:0]} +{1'b0,DBN[12:0]};
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dreq_new_otsd_cnt <= 2'h0;
    else if(algn_din_pop &algn_din_vld)
      dreq_new_otsd_cnt <= dreq_new_otsd_cnt;
    else if(algn_din_pop)
      dreq_new_otsd_cnt <= dreq_new_otsd_cnt +1'b1;
    else if(algn_din_vld)
      dreq_new_otsd_cnt <= dreq_new_otsd_cnt -1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      din_new_cnt <= 3'h0;
    else if(algn_din_pop &din_arr_pop)
      din_new_cnt <= din_new_cnt;
    else if(algn_din_pop)
      din_new_cnt <= din_new_cnt +1'b1;
    else if(din_arr_pop)
      din_new_cnt <= din_new_cnt -1'b1;
  end






  assign din_arr_wr_ptr = (din_arr_pop)? (din_arr_cnt-1'b1): din_arr_cnt;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      din_arr_cnt <= 3'h0;
    else if(algn_din_vld &(din_arr_pop))
      din_arr_cnt <= din_arr_cnt;
    else if(algn_din_vld)
      din_arr_cnt <= din_arr_cnt +1'b1;
    else if(din_arr_pop)
      din_arr_cnt <= din_arr_cnt -1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      din_arr_busy <= 1'b0;
    else if(~algn_din_pop &(din_arr_pop))
      din_arr_busy <= 1'b0;
    else if((din_new_cnt==IARR_DEP[2:0]-1'b1)
            &(algn_din_pop &~(din_arr_pop)))
      din_arr_busy <= 1'b1;
  end

generate for(dai=0; dai<(IARR_DEP-1); dai++) begin: FOREACH_ARR_ENTRY
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      din_arr_vlds[dai] <= 1'b0;
    else if(algn_din_vld &(din_arr_wr_ptr==dai[2:0]))
      din_arr_vlds[dai] <= 1'b1;
    else if(din_arr_pop &~din_arr_vlds[dai+1])
      din_arr_vlds[dai] <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      din_data_arr[dai] <= {DATAW{1'b0}};
    else if(algn_din_vld &(din_arr_wr_ptr==dai[2:0]))
      din_data_arr[dai] <= algn_din_data;
    else if(din_arr_pop)
      din_data_arr[dai] <= din_arr_vlds[dai+1]? din_data_arr[dai+1]: {DATAW{1'b0}};
  end

  `ifdef D_NVMC_WR_ALGN_VZ_PARITY
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      din_parity_arr[dai] <= {DBN{1'b0}};
    else if(algn_din_vld &(din_arr_wr_ptr==dai[2:0]))
      din_parity_arr[dai] <= algn_din_parity;
    else if(din_arr_pop)
      din_parity_arr[dai] <= din_arr_vlds[dai+1]? din_parity_arr[dai+1]: {DBN{1'b0}};
  end
  `endif

end
endgenerate

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      din_arr_vlds[IARR_DEP-1] <= 1'b0;
    else if(algn_din_vld &(din_arr_wr_ptr==(IARR_DEP[2:0]-1'b1)) )
      din_arr_vlds[IARR_DEP-1] <= 1'b1;
    else if(din_arr_pop)
      din_arr_vlds[IARR_DEP-1] <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      din_data_arr[IARR_DEP-1] <= {DATAW{1'b0}};
    else if(algn_din_vld &(din_arr_wr_ptr==(IARR_DEP[2:0]-1'b1)) )
      din_data_arr[IARR_DEP-1] <= algn_din_data;
    else if(din_arr_pop)
      din_data_arr[IARR_DEP-1] <= {DATAW{1'b0}};
  end

  `ifdef D_NVMC_WR_ALGN_VZ_PARITY
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      din_parity_arr[IARR_DEP-1] <= {DBN{1'b0}};
    else if(algn_din_vld &(din_arr_wr_ptr==(IARR_DEP[2:0]-1'b1)) )
      din_parity_arr[IARR_DEP-1] <= algn_din_parity;
    else if(din_arr_pop)
      din_parity_arr[IARR_DEP-1] <= {DBN{1'b0}};
  end
  `endif






  assign din_arr_actv       = din_arr_vlds[0];
  assign actv_data_new      = din_data_arr[0];
  assign din_arr_pop        = (ualgn_dout_dst_req &ualgn_dout_busy &ualgn_dout_old_imat) &din_arr_actv;
  assign ualgn_dout_tail    = ({{(13-3-ADDRW){1'b0}},dopre_src_bytes} >=ualgn_dout_remn) &ualgn_dout_busy;
  assign dopre_jlst_clear   = ualgn_dout_prepare &dreq_i2o_clear;
  assign dopre_src_bytes_ax = ({1'b0,dopre_src_bytes[ADDRW+1:0]} +{2'b0,DBN[ADDRW:0]});
  `ifdef D_NVMC_WR_ALGN_VZ_PARITY
  assign actv_parity_new = din_parity_arr[0];
  `endif

  always_comb begin
    if(ualgn_dout_drv) begin
      if(dopre_job_info.last &ualgn_dout_al_last)
        dopre_src_bytes_nxt = {(ADDRW+3){1'b0}};
      else if(din_arr_pop)
        dopre_src_bytes_nxt = ({1'b0,dopre_src_bytes_ax[ADDRW+1:0]}
                            -{2'b0,ualgn_dout_actv_size});
      else
        dopre_src_bytes_nxt = ({1'b0,dopre_src_bytes[ADDRW+1:0]}
                            -{2'b0,ualgn_dout_actv_size});
    end else if(din_arr_pop) begin
      dopre_src_bytes_nxt = dopre_src_bytes_ax;
    end else
      dopre_src_bytes_nxt = dopre_src_bytes;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dopre_src_bytes <= {(ADDRW+3){1'b0}};
    else if(dopre_jlst_clear)
      dopre_src_bytes <= {(ADDRW+3){1'b0}};
    else
      dopre_src_bytes <= dopre_src_bytes_nxt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      actv_data_old <= {DATAW{1'b0}};
    else if(din_arr_pop)
      actv_data_old <= actv_data_new;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      catnt_data_old <= {DATAW{1'b0}};
    else if(ualgn_dout_done)
      catnt_data_old <= {DATAW{1'b0}};
    else if(ualgn_dout_drv)
      catnt_data_old <= catnt_data_new;
  end

  `ifdef D_NVMC_WR_ALGN_VZ_PARITY
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      actv_parity_old <= {DBN{1'b0}};
    else if(din_arr_pop)
      actv_parity_old <= actv_parity_new;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      catnt_parity_old <= {DBN{1'b0}};
    else if(ualgn_dout_done)
      catnt_parity_old <= {DBN{1'b0}};
    else if(ualgn_dout_drv)
      catnt_parity_old <= catnt_parity_new;
  end
  `endif






  assign ualgn_dout_src_aval = (din_arr_actv |ualgn_dout_tail);
  assign ualgn_dout_dst_req  = ualgn_dout_busy &(~ualgn_dout_vld |(ualgn_dout_load &~ualgn_dout_last));
  assign ualgn_dout_drv      = ualgn_dout_dst_req &ualgn_dout_src_aval;
  assign ualgn_dout_load     = ualgn_dout_vld &ualgn_dout_rdy;
  assign ualgn_dout_cyc_size  = (~ualgn_dout_fst_n &|ualgn_dout_saddr)?
                                    {1'b0,(~ualgn_dout_saddr)} +1'b1:
                                    DBN[ADDRW:0];
  assign ualgn_dout_actv_size = ualgn_dout_al_last? ualgn_dout_remn[ADDRW:0]: ualgn_dout_cyc_size;
  assign ualgn_dout_al_last   = (ualgn_dout_remn <={{(13-1-ADDRW){1'b0}},ualgn_dout_cyc_size});
  assign ualgn_dout_done      = ualgn_dout_last &ualgn_dout_load;
  assign ualgn_dout_busy      = |ualgn_dout_remn;
  assign ualgn_dout_prepare   = ~ualgn_dout_busy &dreq_i2o_wait;
  assign ualgn_dout_saddr     = dopre_job_info.addr;
  assign ualgn_dout_old_imat  = (ualgn_dout_remn>{{(13-3-ADDRW){1'b0}},dopre_src_bytes});

  always_comb begin
    if(ualgn_dout_al_last)
      ualgn_dout_remn_nxt = 14'h0;
    else
      ualgn_dout_remn_nxt = ({1'b0,ualgn_dout_remn}
                              -{1'b0,{(13-1-ADDRW){1'b0}},ualgn_dout_cyc_size});
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ualgn_dout_old_remn <= {ADDRW{1'b0}};
    else if(ualgn_dout_prepare)
      ualgn_dout_old_remn <= dreq_i2o_clear? {ADDRW{1'b0}}:
                              dreq_i2o_local_remn;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dopre_job_info <= {JOB_IFOW{1'b0}};
    else if(ualgn_dout_prepare &~dreq_i2o_clear)
      dopre_job_info <= dreq_job_info;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ualgn_dout_remn <= 13'h0;
    else if(ualgn_dout_prepare)
      ualgn_dout_remn <= dreq_job_info.byte_num;
    else if(ualgn_dout_drv)
      ualgn_dout_remn <= ualgn_dout_remn_nxt[12:0];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ualgn_dout_fst_n <= 1'b0;
    else if(ualgn_dout_prepare)
      ualgn_dout_fst_n <= 1'b0;
    else if(~ualgn_dout_fst_n &ualgn_dout_drv)
      ualgn_dout_fst_n <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ualgn_dout_vld <= 1'b0;
    else if(ualgn_dout_drv)
      ualgn_dout_vld <= 1'b1;
    else if(ualgn_dout_vld &ualgn_dout_rdy)
      ualgn_dout_vld <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ualgn_dout_last <= 1'b0;
    else if(ualgn_dout_done)
      ualgn_dout_last <= 1'b0;
    else if(ualgn_dout_al_last &ualgn_dout_drv)
      ualgn_dout_last <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ualgn_dout_data <= {DATAW{1'b0}};
    else if(ualgn_dout_drv)
      ualgn_dout_data <= shftd_ualgn_data;
  end

  `ifdef D_NVMC_WR_ALGN_VZ_PARITY
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ualgn_dout_parity <= {DBN{1'b0}};
    else if(ualgn_dout_drv)
      ualgn_dout_parity <= shftd_ualgn_parity;
  end
  `else
   assign ualgn_dout_parity = {DBN{1'b0}};
  `endif

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ualgn_dout_sideband <= {SDBDW{1'b0}};
    else if(ualgn_dout_drv)
      ualgn_dout_sideband <= dopre_job_info.sideband;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ualgn_dout_job_size <= 13'h0;
    else if(ualgn_dout_drv)
      ualgn_dout_job_size <= dopre_job_info.byte_num;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ualgn_dout_job_last <= 1'b0;
    else if(ualgn_dout_drv)
      ualgn_dout_job_last <= dopre_job_info.last;
  end








  logic [ADDRW+3:0]    ualgn_catnt_sh;
  logic [ADDRW+3:0]    ualgn_shftd_sh;

  assign ualgn_catnt_sh = {ualgn_dout_old_remn, 3'b000};
  assign ualgn_shftd_sh = {ualgn_dout_saddr,    3'b000};

  assign catnt_data_new   = (actv_data_new  <<ualgn_catnt_sh) | (actv_data_old  >>(DATAW-ualgn_catnt_sh));
  assign shftd_ualgn_data = (catnt_data_new <<ualgn_shftd_sh) | (catnt_data_old >>(DATAW-ualgn_shftd_sh));

  `ifdef D_NVMC_WR_ALGN_VZ_PARITY
  assign catnt_parity_new   = (actv_parity_new  <<ualgn_dout_old_remn) | (actv_parity_old  >>(DBN-ualgn_dout_old_remn));
  assign shftd_ualgn_parity = (catnt_parity_new <<ualgn_dout_saddr   ) | (catnt_parity_old >>(DBN-ualgn_dout_saddr   ));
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
  .full     (job_full     ),
  .avail    ()
);



endmodule
