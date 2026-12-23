module nvmc_dma_dp_push_join #(
  parameter UNIT_DW = 64,
  parameter DATA_UN = 16,
  parameter DST_KB  = 32'd4,
  parameter UNIT_AW = $clog2(DATA_UN),
  parameter DATAW   = UNIT_DW *DATA_UN,
  parameter DST_AW  = $clog2(DST_KB)+10-$clog2(DATAW/8)
) (
  input                      src_push,
  input        [UNIT_AW-1:0] src_uaddr,
  input        [UNIT_AW-1:0] src_usize,
  input        [DATAW-1:0]   src_data,
  input        [DATAW/8-1:0] src_parity,
  input                      dst_preset,
  input        [DST_AW-1:0]  dst_saddr,
  output logic               dst_push,
  output logic [DST_AW-1:0]  dst_waddr,
  output logic [DATAW-1:0]   dst_wdata,
  output logic [DATAW/8-1:0] dst_wparity,
  input                      clk,
  input                      rst_n
);
  localparam DBN      = DATAW/8;
  localparam UNIT_DBN = UNIT_DW/8;

  logic               bufln_vld;
  logic [DATAW-1:0]   addr_algn_data;
  logic [DATAW*2-1:0] data_bufln;
  logic [DATAW*2-1:0] data_bufln_nxt;
  `ifdef D_NVMC_DMA_VZ_PARITY
  logic [DBN-1:0]     addr_algn_parity;
  logic [DBN*2-1:0]   parity_bufln;
  logic [DBN*2-1:0]   parity_bufln_nxt;
  `endif
  logic [UNIT_AW:0]   bufln_ucnt;
  logic [UNIT_AW-1:0] sel_usize;
  logic               req_dst_preset;
  logic               lc_dst_preset;
  logic               flush_last;
  logic [DST_AW-1:0]  lc_waddr;


  wire  [31:0]        dst_shf;
  wire  [31:0]        bufln_shf;
  wire  [2*DATAW-1:0] bufln_msk;
  wire  [2*DATAW-1:0] bufln_lo;
  wire  [2*DATAW-1:0] bufln_ext;
  `ifdef D_NVMC_DMA_VZ_PARITY
  wire  [31:0]        bufln_pshf;
  wire  [2*DBN-1:0]   bufln_pmsk;
  wire  [2*DBN-1:0]   bufln_plo;
  wire  [2*DBN-1:0]   bufln_pext;
  `endif



  assign sel_usize     = ((~src_uaddr)>=src_usize)? src_usize: (~src_uaddr);
  assign bufln_vld     = bufln_ucnt[UNIT_AW];
  assign lc_dst_preset = (dst_preset |req_dst_preset) &~src_push;
  assign flush_last    = ~bufln_ucnt[UNIT_AW] &(|bufln_ucnt[UNIT_AW-1:0]) &lc_dst_preset;




  assign dst_shf        = {{(32-DST_AW){1'b0}},dst_saddr} * UNIT_DW;
  assign addr_algn_data = (dst_saddr >= DATA_UN[DST_AW-1:0])? src_data:
                                                                 src_data >> dst_shf;
  assign bufln_shf      = {{(32-UNIT_AW){1'b0}},bufln_ucnt[UNIT_AW-1:0]} * UNIT_DW;
  assign bufln_msk      = ~({(2*DATAW){1'b1}} << bufln_shf);
  assign bufln_lo       = bufln_vld? (data_bufln >> DATAW): data_bufln;
  assign bufln_ext      = {{DATAW{1'b0}},addr_algn_data};

  `ifdef D_NVMC_DMA_VZ_PARITY
  assign addr_algn_parity = (dst_saddr >= DATA_UN[DST_AW-1:0])? src_parity:
                                                                 src_parity >> ({{(32-DST_AW){1'b0}},dst_saddr}*UNIT_DBN);
  assign bufln_pshf     = {{(32-UNIT_AW){1'b0}},bufln_ucnt[UNIT_AW-1:0]} * UNIT_DBN;
  assign bufln_pmsk     = ~({(2*DBN){1'b1}} << bufln_pshf);
  assign bufln_plo      = bufln_vld? (parity_bufln >> DBN): parity_bufln;
  assign bufln_pext     = {{DBN{1'b0}},addr_algn_parity};
  `endif


  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      req_dst_preset <= 1'b0;
    else if(lc_dst_preset)
      req_dst_preset <= 1'b0;
    else if(dst_preset &src_push)
      req_dst_preset <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_waddr <= {DST_AW{1'b0}};
    else if(lc_dst_preset)
      lc_waddr <= dst_saddr;
    else if(bufln_vld)
      lc_waddr <= lc_waddr +1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bufln_ucnt <= {(UNIT_AW+1){1'b0}};
    else if(dst_preset)
      bufln_ucnt <= {(UNIT_AW+1){1'b0}};
    else if(bufln_vld &src_push)
      bufln_ucnt <= bufln_ucnt +({1'b0,sel_usize}+1'b1) -DATA_UN[UNIT_AW:0];
    else if(src_push)
      bufln_ucnt <= bufln_ucnt +({1'b0,sel_usize}+1'b1);
    else if(bufln_vld)
      bufln_ucnt <= (bufln_ucnt>DATA_UN[UNIT_AW:0])?
                        bufln_ucnt -DATA_UN[UNIT_AW:0]:{(UNIT_AW+1){1'b0}};
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      data_bufln <= {(2*DATAW){1'b0}};
    else
      data_bufln <= data_bufln_nxt;
  end

  `ifdef D_NVMC_DMA_VZ_PARITY
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      parity_bufln <= {(2*DBN){1'b0}};
    else
      parity_bufln <= parity_bufln_nxt;
  end
  `endif

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dst_push <= 1'b0;
    else
      dst_push <= bufln_vld |flush_last;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dst_waddr <= {DST_AW{1'b0}};
    else if(bufln_vld |flush_last)
      dst_waddr <= lc_waddr;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dst_wdata <= {DATAW{1'b0}};
    else if(bufln_vld |flush_last)
      dst_wdata <= data_bufln[DATAW-1:0];
  end

  `ifdef D_NVMC_DMA_VZ_PARITY
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dst_wparity <= {DBN{1'b0}};
    else if(bufln_vld |flush_last)
      dst_wparity <= parity_bufln[DBN-1:0];
  end
  `else
  assign dst_wparity = {DBN{1'b0}};
  `endif





  always_comb begin
    if(src_push)
      data_bufln_nxt = (bufln_ext << bufln_shf) | (bufln_lo & bufln_msk);
    else if(bufln_vld)
      data_bufln_nxt = data_bufln >> DATAW;
    else
      data_bufln_nxt = data_bufln;
  end

  `ifdef D_NVMC_DMA_VZ_PARITY
  always_comb begin
    if(src_push)
      parity_bufln_nxt = (bufln_pext << bufln_pshf) | (bufln_plo & bufln_pmsk);
    else if(bufln_vld)
      parity_bufln_nxt = parity_bufln >> DBN;
    else
      parity_bufln_nxt = parity_bufln;
  end
  `endif


endmodule
