`timescale 1ns/1ps


`define DRBB_CFG_BASE_ADDR    {{(AXI_AWID-23){1'b0}}, 23'hC_0000}
`define ITV_CFG_BASE_ADDR    {{(AXI_AWID-23){1'b0}}, 23'hC_A000}
`define BFM_CFG_BASE_ADDR    {{(AXI_AWID-23){1'b0}}, 23'hC_F000}
`define DFT_CFG_BASE_ADDR    {{(AXI_AWID-23){1'b0}}, 23'hD_0000}


module nvmc_axi2sram
#(
parameter AXI_AWID      = 37,
parameter AXI_DWID      = 128,
parameter AXI_ID        = 12,
parameter AXI_LEN       = 8,
parameter AXI_SIZE      = 3,
parameter AXI_LOCK      = 1,
parameter APB_AWID      = 32,
parameter APB_DWID      = 32,
parameter SRAM_AWID     = 8,
parameter SRAM_DWID     = AXI_DWID,
parameter SRAM_WORD_CNT = 512
)
(

input                        ACLK,
input                        ARESETn,

input       [AXI_ID-1:0]     s_AWID,
input       [AXI_AWID-1:0]   s_AWADDR,
input       [AXI_LEN-1:0]    s_AWLEN,
input       [AXI_SIZE-1:0]   s_AWSIZE,
input       [1:0]            s_AWBURST,
input       [AXI_LOCK-1:0]   s_AWLOCK,
input       [3:0]            s_AWCACHE,
input       [2:0]            s_AWPROT,

input                        s_AWVALID,
output wire                  s_AWREADY,
input       [AXI_DWID-1:0]   s_WDATA,
input       [AXI_DWID/8-1:0] s_WSTRB,
input                        s_WLAST,
input                        s_WVALID,
output wire                  s_WREADY,

output wire [AXI_ID-1:0]     s_BID,
output wire [1:0]            s_BRESP,
output wire                  s_BVALID,
input                        s_BREADY,

input       [AXI_ID-1:0]     s_ARID,
input       [AXI_AWID-1:0]   s_ARADDR,
input       [AXI_LEN-1:0]    s_ARLEN,
input       [AXI_SIZE-1:0]   s_ARSIZE,
input       [1:0]            s_ARBURST,
input       [AXI_LOCK-1:0]   s_ARLOCK,
input       [3:0]            s_ARCACHE,
input       [2:0]            s_ARPROT,
input                        s_ARVALID,
output wire                  s_ARREADY,

output wire [AXI_ID-1:0]     s_RID,
output wire [AXI_DWID-1:0]   s_RDATA,
output wire [1:0]            s_RRESP,
output wire                  s_RLAST,
output wire                  s_RVALID,
input                        s_RREADY,



output wire [APB_AWID-1:0]   csr_cfg_addr,
output wire                  csr_cfg_wr_en,
output wire                  csr_cfg_rd_en,
output wire [APB_DWID/8-1:0] csr_cfg_be,
output wire [APB_DWID-1:0]   csr_cfg_wr_data,
input       [APB_DWID-1:0]   csr_cfg_rd_data,
input                        csr_cfg_busy,



output wire [AXI_AWID-1:0]   drbb_cfg_addr,
output wire                  drbb_cfg_wr_en,
output wire                  drbb_cfg_rd_en,
output wire [AXI_DWID/8-1:0] drbb_cfg_be,
output wire [AXI_DWID-1:0]   drbb_cfg_wr_data,
input       [AXI_DWID-1:0]   drbb_cfg_rd_data,
input                        drbb_cfg_busy,


output wire                  itv_cfg_en,
output wire                  itv_cfg_wr,
output wire [AXI_DWID/8-1:0] itv_cfg_be,
output wire [AXI_AWID-1:0]   itv_cfg_addr,
output wire [AXI_DWID-1:0]   itv_cfg_wdata,
input       [AXI_DWID-1:0]   itv_cfg_rdata,
input                        itv_cfg_busy,


output wire                  bfm_cfg_en,
output wire                  bfm_cfg_wr,
output wire [AXI_DWID/8-1:0] bfm_cfg_be,
output wire [AXI_AWID-1:0]   bfm_cfg_addr,
output wire [AXI_DWID-1:0]   bfm_cfg_wdata,
input       [AXI_DWID-1:0]   bfm_cfg_rdata,
input                        bfm_cfg_busy

);

wire [AXI_AWID-1:0]    USRAM_ADR;
wire                   R_USRAM_EN;
wire                   W_USRAM_EN;
wire [SRAM_DWID-1:0]   W_USRAM_WD;
wire [SRAM_DWID/8-1:0] W_USRAM_BE;
wire [SRAM_DWID-1:0]   R_USRAM_RD;
wire                   USRAM_BUSY;
wire                   USRAM_ACCPT;


wire [SRAM_DWID-1:0]   M0_USRAM0_RD;
wire                   M0_USRAM0_WR;
wire                   M0_USRAM0_EN;
wire                   M0_USRAM0_BUSY;

reg  [1:0]             USRAM_RDSEL;
wire [1:0]             USRAM_SEL_d;

wire [SRAM_DWID-1:0]   csr_RD;
wire [SRAM_DWID-1:0]   drbb_RD;
wire [SRAM_DWID-1:0]   itv_RD;
wire [SRAM_DWID-1:0]   bfm_RD;

wire                   csr_cfg_en;
wire                   drbb_cfg_en;

assign M0_USRAM0_EN = (R_USRAM_EN | W_USRAM_EN);
assign M0_USRAM0_WR = W_USRAM_EN;
assign M0_USRAM0_BUSY = (USRAM_SEL_d==2'b00) ? csr_cfg_busy :
                        (USRAM_SEL_d==2'b01) ? drbb_cfg_busy :
                        (USRAM_SEL_d==2'b10) ? itv_cfg_busy :
                        (USRAM_SEL_d==2'b11) ? bfm_cfg_busy : 1'b1;
assign M0_USRAM0_RD   = (USRAM_RDSEL==2'b00) ? csr_RD :
                        (USRAM_RDSEL==2'b01) ? drbb_RD :
                        (USRAM_RDSEL==2'b10) ? itv_RD :
                        (USRAM_RDSEL==2'b11) ? bfm_RD : 128'h0;

assign USRAM_SEL_d    = csr_cfg_en ? 2'b00 :
                        drbb_cfg_en ? 2'b01 :
                        itv_cfg_en ? 2'b10 :
                        bfm_cfg_en ? 2'b11 : 2'b00;

assign USRAM_BUSY  = M0_USRAM0_BUSY;
assign USRAM_ACCPT = !USRAM_BUSY;
assign R_USRAM_RD  = M0_USRAM0_RD;

always @(posedge ACLK or negedge ARESETn)
  if(~ARESETn)    begin
    USRAM_RDSEL    <= 2'b0;
  end
  else begin
    USRAM_RDSEL    <=  R_USRAM_EN ? USRAM_SEL_d  : USRAM_RDSEL;
  end



reg  [APB_AWID-1:0]    csr_cfg_addr_d;
reg  [AXI_AWID-1:0]    drbb_cfg_addr_d;
reg  [AXI_AWID-1:0]    itv_cfg_addr_d;
reg  [AXI_AWID-1:0]    bfm_cfg_addr_d;

always @(posedge ACLK or negedge ARESETn)
  if(~ARESETn)    begin
    csr_cfg_addr_d  <= {APB_AWID{1'b0}};
    drbb_cfg_addr_d  <= {AXI_AWID{1'b0}};
    itv_cfg_addr_d  <= {AXI_AWID{1'b0}};
    bfm_cfg_addr_d  <= {AXI_AWID{1'b0}};
  end
  else begin
    csr_cfg_addr_d  <= csr_cfg_addr;
    drbb_cfg_addr_d  <= drbb_cfg_addr;
    itv_cfg_addr_d  <= itv_cfg_addr;
    bfm_cfg_addr_d  <= bfm_cfg_addr;
  end


assign csr_cfg_en    = M0_USRAM0_EN & (USRAM_ADR < `DRBB_CFG_BASE_ADDR);
assign csr_cfg_wr_en = csr_cfg_en & M0_USRAM0_WR;
assign csr_cfg_rd_en = csr_cfg_en & !M0_USRAM0_WR;
assign csr_cfg_addr  = USRAM_ADR[APB_AWID-1:0];
assign csr_cfg_wr_data = (csr_cfg_addr[3:2] == 2'b00) ? W_USRAM_WD[31:0] :
                         (csr_cfg_addr[3:2] == 2'b01) ? W_USRAM_WD[63:32] :
                         (csr_cfg_addr[3:2] == 2'b10) ? W_USRAM_WD[95:64] : W_USRAM_WD[127:96];
assign csr_cfg_be    = (csr_cfg_addr[3:2] == 2'b00) ? W_USRAM_BE[3:0] :
                       (csr_cfg_addr[3:2] == 2'b01) ? W_USRAM_BE[7:4] :
                       (csr_cfg_addr[3:2] == 2'b10) ? W_USRAM_BE[11:8] : W_USRAM_BE[15:12];
assign csr_RD        = (csr_cfg_addr_d[3:2] == 2'b00) ? {96'h0,csr_cfg_rd_data} :
                       (csr_cfg_addr_d[3:2] == 2'b01) ? {64'h0,csr_cfg_rd_data,32'h0} :
                       (csr_cfg_addr_d[3:2] == 2'b10) ? {32'h0,csr_cfg_rd_data,64'h0} : {csr_cfg_rd_data,96'h0};


assign drbb_cfg_en      = M0_USRAM0_EN & (USRAM_ADR >= `DRBB_CFG_BASE_ADDR) & (USRAM_ADR < `ITV_CFG_BASE_ADDR);
assign drbb_cfg_wr_en   = drbb_cfg_en & M0_USRAM0_WR;
assign drbb_cfg_rd_en   = drbb_cfg_en & !M0_USRAM0_WR;
assign drbb_cfg_addr    = drbb_cfg_en ? USRAM_ADR[AXI_AWID-1:0] - `DRBB_CFG_BASE_ADDR : {AXI_AWID{1'b0}};
assign drbb_cfg_wr_data = W_USRAM_WD;

assign drbb_cfg_be      = W_USRAM_BE;

assign drbb_RD          = drbb_cfg_rd_data;



assign itv_cfg_en    = M0_USRAM0_EN & (USRAM_ADR >= `ITV_CFG_BASE_ADDR) & (USRAM_ADR < `BFM_CFG_BASE_ADDR);
assign itv_cfg_wr    = M0_USRAM0_WR;
assign itv_cfg_addr  = itv_cfg_en ? USRAM_ADR[AXI_AWID-1:0] - `ITV_CFG_BASE_ADDR : {AXI_AWID{1'b0}};
assign itv_cfg_wdata = W_USRAM_WD;
assign itv_cfg_be    = W_USRAM_BE;
assign itv_RD        = itv_cfg_rdata;


assign bfm_cfg_en    = M0_USRAM0_EN & (USRAM_ADR >= `BFM_CFG_BASE_ADDR) & (USRAM_ADR < `DFT_CFG_BASE_ADDR);
assign bfm_cfg_wr    = M0_USRAM0_WR;
assign bfm_cfg_addr  = bfm_cfg_en ? USRAM_ADR[AXI_AWID-1:0] - `BFM_CFG_BASE_ADDR : {AXI_AWID{1'b0}};
assign bfm_cfg_wdata = W_USRAM_WD;
assign bfm_cfg_be    = W_USRAM_BE;
assign bfm_RD        = bfm_cfg_rdata;






axi2sram_bridge #(
    .AXI_ID_W    (AXI_ID    ),
    .AXI_ADDR_W  (AXI_AWID  ),
    .AXI_LEN_W   (AXI_LEN   ),
    .AXI_DATA_W  (AXI_DWID  ),
    .AXI_USER_W  (1         ),
    .AXI_WUSER_W (1         ),
    .AXI_RUSER_W (1         )
  ) axi2sram_req_fe (
       .aclk    (ACLK       ),
       .aresetn (ARESETn    ),
       .gclken  (1'b1       ),
       .awready (s_AWREADY  ),
       .awid    (s_AWID     ),
       .awaddr  (s_AWADDR   ),
       .awlen   (s_AWLEN    ),
       .awsize  (s_AWSIZE   ),
       .awburst (s_AWBURST  ),
       .awlock  (s_AWLOCK   ),
       .awcache (s_AWCACHE  ),
       .awprot  (s_AWPROT   ),
       .awvalid (s_AWVALID  ),
       .awuser  (1'b0       ),
       .wid     (s_AWID     ),
       .wready  (s_WREADY   ),
       .wdata   (s_WDATA    ),
       .wstrb   (s_WSTRB    ),
       .wlast   (s_WLAST    ),
       .wvalid  (s_WVALID   ),
       .wuser   (1'b0       ),
       .bid     (s_BID      ),
       .bresp   (s_BRESP    ),
       .bvalid  (s_BVALID   ),
       .bready  (s_BREADY   ),
       .buser   (),
       .arready (s_ARREADY  ),
       .arid    (s_ARID     ),
       .araddr  (s_ARADDR   ),
       .arlen   (s_ARLEN    ),
       .arsize  (s_ARSIZE   ),
       .arburst (s_ARBURST  ),
       .arlock  (s_ARLOCK   ),
       .arcache (s_ARCACHE  ),
       .arprot  (s_ARPROT   ),
       .arvalid (s_ARVALID  ),
       .aruser  (1'b0       ),
       .rid     (s_RID      ),
       .rdata   (s_RDATA    ),
       .rresp   (s_RRESP    ),
       .rlast   (s_RLAST    ),
       .rvalid  (s_RVALID   ),
       .rready  (s_RREADY   ),
       .ruser   (),
       .maddr   (USRAM_ADR  ),
       .mread   (R_USRAM_EN ),
       .mwrite  (W_USRAM_EN ),
       .msize   (),
       .mburst  (),
       .mlen    (),
       .mlast   (),
       .mdata   (W_USRAM_WD ),
       .mwstrb  (W_USRAM_BE ),
       .masideband (),
       .mwsideband (),
       .saccept (USRAM_ACCPT),
       .svalid  (1'b0       ),
       .sresp   (2'b00      ),
       .sdata   (R_USRAM_RD ),
       .srsideband (1'b0    ),
       .mready  ());


endmodule
