`define D_NVMC_DMA_LOOKUP_IN_2CYC

module nvmc_dma_cfg_lookup #(
  parameter CTRL_NUM   = 128,
  parameter CMB_IFOW   = 7,
  parameter PMR_IFOW   = 3,
  parameter CTRL_NUM_W = $clog2(CTRL_NUM)
)(
  input                         lkup0_req,
  input        [CTRL_NUM_W-1:0] lkup0_addr,
  output logic                  lkup0_ack,
  input                         lkup1_req,
  input        [CTRL_NUM_W-1:0] lkup1_addr,
  output logic                  lkup1_ack,
  output logic [3:0]            lkupx_mps,
  output logic [7:0]            lkupx_sgls8b,
  output logic [51:0]           lkupx_cmbsa,
  output logic [51:0]           lkupx_cmbea,
  output logic [CMB_IFOW-1:0]   lkupx_cmbifo,
  output logic [51:0]           lkupx_pmrsa,
  output logic [51:0]           lkupx_pmrea,
  output logic [PMR_IFOW-1:0]   lkupx_pmrifo,

  input        [3:0]            ctrlx_scfg_mps[CTRL_NUM-1:0],
  input        [7:0]            ctrlx_scfg_sgls8b[CTRL_NUM-1:0],
  input        [51:0]           ctrlx_scfg_cmbsa[CTRL_NUM-1:0],
  input        [51:0]           ctrlx_scfg_cmbea[CTRL_NUM-1:0],
  input        [CMB_IFOW-1:0]   ctrlx_scfg_cmbifo[CTRL_NUM-1:0],
  input        [51:0]           ctrlx_scfg_pmrsa[CTRL_NUM-1:0],
  input        [51:0]           ctrlx_scfg_pmrea[CTRL_NUM-1:0],
  input        [PMR_IFOW-1:0]   ctrlx_scfg_pmrifo[CTRL_NUM-1:0],

  input                         clk,
  input                         rst_n
);




  localparam SCFG_N = CTRL_NUM/16;
  localparam SCFG_W = 4+8+52+52+CMB_IFOW+52+52+PMR_IFOW;

  localparam PMRIFO_LSB = 0;
  localparam PMREA_LSB  = PMRIFO_LSB+PMR_IFOW;
  localparam PMRSA_LSB  = PMREA_LSB+52;
  localparam CMBIFO_LSB = PMRSA_LSB+52;
  localparam CMBEA_LSB  = CMBIFO_LSB+CMB_IFOW;
  localparam CMBBA_LSB  = CMBEA_LSB+52;
  localparam SGLS8B_LSB = CMBBA_LSB+52;
  localparam MPS_LSB    = SGLS8B_LSB+8;

  logic                  sel_lkupx_req;
  logic                  sel_lkupx_idx;
  logic [CTRL_NUM_W-1:0] sel_lkupx_addr;
  logic [CTRL_NUM_W-1:0] sel_lkupx_addr_d;
  logic [CTRL_NUM_W-5:0] sel_lkupx_bank;
  logic                  lc_lkup0_phs0;
  logic                  lc_lkup1_phs0;
  logic                  sel_lkupx_phs0;
  logic [SCFG_W-1:0]     scfg_va[SCFG_N-1:0];
  logic [SCFG_W-1:0]     scfg_rd;
  `ifdef D_NVMC_DMA_LOOKUP_IN_2CYC
  logic [SCFG_W-1:0]     scfg_rd_d;
  `endif
  integer                bi;


  assign sel_lkupx_req  = lkup0_req |lkup1_req;
  assign sel_lkupx_idx  = ~lkup0_req;
  assign sel_lkupx_addr = lkup0_req? lkup0_addr: lkup1_addr;
  assign sel_lkupx_phs0 = lc_lkup0_phs0 |lc_lkup1_phs0;
  assign sel_lkupx_bank = sel_lkupx_addr_d[CTRL_NUM_W-1:4];

`ifdef D_NVMC_DMA_LOOKUP_IN_2CYC
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_lkup0_phs0 <= 1'b0;
    else if(lkup0_ack |lkup0_req)
      lc_lkup0_phs0 <= lkup0_ack? 1'b0: 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_lkup1_phs0 <= 1'b0;
    else if(  (lkup1_ack |lkup0_req)
            ||(lkup1_req &sel_lkupx_idx) )
      lc_lkup1_phs0 <= (lkup1_ack |lkup0_req)? 1'b0: 1'b1;
  end
`else
  assign lc_lkup0_phs0 = (~lkup0_ack) &(lkup0_req);
  assign lc_lkup1_phs0 = (~lkup1_ack) &(lkup1_req &sel_lkupx_idx);
`endif

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      sel_lkupx_addr_d <= {CTRL_NUM_W{1'b0}};
    else if(sel_lkupx_req)
      sel_lkupx_addr_d <= sel_lkupx_addr;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lkup0_ack <= 1'b0;
    else
      lkup0_ack <= lc_lkup0_phs0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lkup1_ack <= 1'b0;
    else
      lkup1_ack <= lc_lkup1_phs0 &sel_lkupx_idx;
  end




  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      for(bi=0; bi<SCFG_N; bi=bi+1)
        scfg_va[bi] <= {SCFG_W{1'b0}};
    end else if(sel_lkupx_req) begin
      for(bi=0; bi<SCFG_N; bi=bi+1)
        scfg_va[bi] <= {ctrlx_scfg_mps   [{bi[CTRL_NUM_W-5:0],sel_lkupx_addr[3:0]}],
                        ctrlx_scfg_sgls8b[{bi[CTRL_NUM_W-5:0],sel_lkupx_addr[3:0]}],
                        ctrlx_scfg_cmbsa [{bi[CTRL_NUM_W-5:0],sel_lkupx_addr[3:0]}],
                        ctrlx_scfg_cmbea [{bi[CTRL_NUM_W-5:0],sel_lkupx_addr[3:0]}],
                        ctrlx_scfg_cmbifo[{bi[CTRL_NUM_W-5:0],sel_lkupx_addr[3:0]}],
                        ctrlx_scfg_pmrsa [{bi[CTRL_NUM_W-5:0],sel_lkupx_addr[3:0]}],
                        ctrlx_scfg_pmrea [{bi[CTRL_NUM_W-5:0],sel_lkupx_addr[3:0]}],
                        ctrlx_scfg_pmrifo[{bi[CTRL_NUM_W-5:0],sel_lkupx_addr[3:0]}]};
    end
  end



  assign scfg_rd = scfg_va[sel_lkupx_bank];

  `ifdef D_NVMC_DMA_LOOKUP_IN_2CYC
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      scfg_rd_d <= {SCFG_W{1'b0}};
    else if(sel_lkupx_phs0)
      scfg_rd_d <= scfg_rd;
  end

  assign lkupx_mps    = scfg_rd_d[MPS_LSB    +:4];
  assign lkupx_sgls8b = scfg_rd_d[SGLS8B_LSB +:8];
  assign lkupx_cmbsa  = scfg_rd_d[CMBBA_LSB  +:52];
  assign lkupx_cmbea  = scfg_rd_d[CMBEA_LSB  +:52];
  assign lkupx_cmbifo = scfg_rd_d[CMBIFO_LSB +:CMB_IFOW];
  assign lkupx_pmrsa  = scfg_rd_d[PMRSA_LSB  +:52];
  assign lkupx_pmrea  = scfg_rd_d[PMREA_LSB  +:52];
  assign lkupx_pmrifo = scfg_rd_d[PMRIFO_LSB +:PMR_IFOW];
  `else
  assign lkupx_mps    = scfg_rd[MPS_LSB    +:4];
  assign lkupx_sgls8b = scfg_rd[SGLS8B_LSB +:8];
  assign lkupx_cmbsa  = scfg_rd[CMBBA_LSB  +:52];
  assign lkupx_cmbea  = scfg_rd[CMBEA_LSB  +:52];
  assign lkupx_cmbifo = scfg_rd[CMBIFO_LSB +:CMB_IFOW];
  assign lkupx_pmrsa  = scfg_rd[PMRSA_LSB  +:52];
  assign lkupx_pmrea  = scfg_rd[PMREA_LSB  +:52];
  assign lkupx_pmrifo = scfg_rd[PMRIFO_LSB +:PMR_IFOW];
  `endif


endmodule
