`include "nvmc_dma_def.svh"

module nvmc_dma_addr_align #(
  parameter DPTR_SRAM_AW = 7,
  parameter MPTR_SRAM_AW = 3,
  parameter INTIDW       = `D_NVMC_DMA_HOST_RBUS_INTIDW,
  parameter USERW        = `D_NVMC_DMA_PRPSGL_BUS_USERW,
  parameter DATAW        = `D_NVMC_DMA_DATA_BUS_DW
)(
  output logic [63:0]             amst_rd_addr,
  output logic [12:0]             amst_rd_size,
  output logic [INTIDW-1:0]       amst_rd_intid,
  output logic [USERW-1:0]        amst_rd_aruser,
  output logic                    amst_rd_req,
  input                           amst_rd_ack,
  input        [USERW-1:0]        amst_rd_ruser,
  input        [DATAW-1:0]        amst_rd_data,
  input        [(DATAW/8)-1:0]    amst_rd_parity,
  input        [1:0]              amst_rd_resp,
  input        [INTIDW-1:0]       amst_rd_retid,
  input                           amst_rd_eop,
  input                           amst_rd_avail,
  output logic                    amst_rd_cnsum,

  input                           cmd_dptr_true,
  input        [1:0]              cmd_dptr_type,
  input        [127:0]            cmd_dptr_value,
  input        [31:0]             cmd_dptr_size,
  input                           cmd_mptr_true,
  input        [63:0]             cmd_mptr_value,
  input        [31:0]             cmd_mptr_size,
  input                           cmd_wr_host,
  input                           cmd_from_cmb,
  input                           cmd_port_id,
  input        [6:0]              cmd_ctrl_id,
  input                           cmd_valid,
  output logic                    cmd_ready,
  input                           cmd_discard,
  output logic                    cmd_rslt_done,
  output logic [63:0]             rslt_dblk_addr,
  output logic [31:0]             rslt_dblk_size,
  output logic                    rslt_dblk_last,
  output logic [1:0]              rslt_dblk_axcmb,
  output logic                    rslt_dblk_vld,
  input                           rslt_dblk_rdy,
  output logic [63:0]             rslt_mblk_addr,
  output logic [31:0]             rslt_mblk_size,
  output logic                    rslt_mblk_last,
  output logic [1:0]              rslt_mblk_axcmb,
  output logic                    rslt_mblk_vld,
  input                           rslt_mblk_rdy,
  output logic [28:0]             rslt_err_info,
  output logic                    rslt_err_vld,
  input                           rslt_err_rdy,

  output logic                    dptr_sram_we,
  output logic [DPTR_SRAM_AW-1:0] dptr_sram_waddr,
  output logic [(DATAW/8)-1:0]    dptr_sram_wbe,
  output logic [DATAW-1:0]        dptr_sram_wdata,
  output logic                    dptr_sram_re,
  output logic [DPTR_SRAM_AW-1:0] dptr_sram_raddr,
  input        [DATAW-1:0]        dptr_sram_rdata,
  input        [1:0]              dptr_sram_ecc_error,
  output logic                    mptr_sram_we,
  output logic [MPTR_SRAM_AW-1:0] mptr_sram_waddr,
  output logic [(DATAW/8)-1:0]    mptr_sram_wbe,
  output logic [DATAW-1:0]        mptr_sram_wdata,
  output logic                    mptr_sram_re,
  output logic [MPTR_SRAM_AW-1:0] mptr_sram_raddr,
  input        [DATAW-1:0]        mptr_sram_rdata,
  input        [1:0]              mptr_sram_ecc_error,

  input        [3:0]              scfg_prop_mps,
  input        [63:0]             scfg_cmb_start_addr,
  input        [63:0]             scfg_cmb_end_addr,
  input        [6:0]              scfg_cmb_info,
  input        [63:0]             scfg_pmr_start_addr,
  input        [63:0]             scfg_pmr_end_addr,
  input        [2:0]              scfg_pmr_info,
  input        [31:0]             scfg_idntf_sgls,
  input                           clk,
  input                           rst_n
);

  logic         amst_rd_dvld_c;
  logic [19:0]  amst_rd_intid_c;
  logic [19:0]  amst_rd_retid_c;
  logic [6:0]   mptr_sram_raddr_c;
  logic [6:0]   mptr_sram_waddr_c;
  genvar ci;
  logic [3:0]   ctrl_mps;
  logic [63:0]  ctrl_cmb_start_addr;
  logic [63:0]  ctrl_cmb_end_addr;
  logic [6:0]   ctrl_cmb_inf;
  logic [63:0]  ctrl_pmr_start_addr;
  logic [63:0]  ctrl_pmr_end_addr;
  logic [2:0]   ctrl_pmr_inf;
  logic [31:0]  ctrl_nvme_sgls;
  logic         port_id;
  logic [6:0]   ctrl_id;
  logic [1:0]   mode;
  logic         cmd_write;
  logic         cmd_lct;
  logic [127:0] dptr;
  logic [31:0]  dptr_total_size;
  logic         mptr_enable;
  logic [63:0]  mptr;
  logic [31:0]  mptr_total_size;
  logic         cfg_valid;
  logic         cfg_ack;
  logic         fetch_done_out;
  logic [63:0]  address;
  logic [31:0]  size;
  logic [1:0]   address_type;
  logic         last;
  logic         space_valid;
  logic         space_ready;
  logic [63:0]  meta_address;
  logic [31:0]  meta_size;
  logic [1:0]   meta_address_type;
  logic         meta_last;
  logic         meta_space_valid;
  logic         meta_space_ready;
  logic         error_occur;
  logic [28:0]  error_inf;
  logic         error_ack;

  logic         dptr_contig_acpt;
  logic         dptr_contig_raise;
  logic         dptr_contig_vld;
  logic [63:0]  dptr_contig_addr;
  logic [31:0]  dptr_contig_size;
  logic         dptr_contig_done;





  assign ctrl_mps            = scfg_prop_mps;
  assign ctrl_cmb_start_addr = scfg_cmb_start_addr;
  assign ctrl_cmb_end_addr   = scfg_cmb_end_addr;
  assign ctrl_cmb_inf        = scfg_cmb_info;
  assign ctrl_pmr_start_addr = scfg_pmr_start_addr;
  assign ctrl_pmr_end_addr   = scfg_pmr_end_addr;
  assign ctrl_pmr_inf        = scfg_pmr_info;
  assign ctrl_nvme_sgls      = scfg_idntf_sgls;
  assign port_id             = cmd_port_id;
  wire                    c1_cmd_s_ready;
  wire                    c1_cmd_m_valid;
  wire [63:0]             c1_cmd_m_addr;
  wire [31:0]             c1_cmd_m_size;
  wire [1:0]              c1_cmd_m_axcmb;
  wire                    c1_cmd_m_last;
  wire [7:0]              c1_cmd_status;
  wire                    c1_cmd_busy;
  reg                     c1_done_pending;

  assign ctrl_id             = cmd_ctrl_id;
  assign mode                = cmd_dptr_type;
  assign cmd_write           = ~cmd_wr_host;
  assign cmd_lct             = cmd_from_cmb;
  assign dptr                = cmd_dptr_value;
  assign dptr_total_size     = cmd_dptr_size;
  assign mptr_enable         = cmd_mptr_true;
  assign mptr                = cmd_mptr_value;
  assign mptr_total_size     = cmd_mptr_size;
  assign cfg_valid           = cmd_valid &cmd_dptr_true;
  assign space_ready         = dptr_contig_vld ? rslt_dblk_rdy : c1_cmd_s_ready;
  assign meta_space_ready    = rslt_mblk_rdy;
  assign error_ack           = rslt_err_rdy;

  assign cmd_ready           = dptr_contig_acpt |cfg_ack;
  assign rslt_dblk_addr      = dptr_contig_vld? dptr_contig_addr: c1_cmd_m_addr;
  assign rslt_dblk_size      = dptr_contig_vld? dptr_contig_size: c1_cmd_m_size;
  assign rslt_dblk_axcmb     = dptr_contig_vld? 2'b0: c1_cmd_m_axcmb;
  assign rslt_dblk_last      = dptr_contig_vld ? 1'b1 : c1_cmd_m_last;
  assign rslt_dblk_vld       = dptr_contig_vld |c1_cmd_m_valid;
  assign rslt_mblk_addr      = meta_address;
  assign rslt_mblk_size      = meta_size;
  assign rslt_mblk_axcmb     = dptr_contig_vld? 2'b0: meta_address_type;
  assign rslt_mblk_last      = meta_last;
  assign rslt_mblk_vld       = meta_space_valid;
  assign rslt_err_info       = error_inf;
  assign rslt_err_vld        = error_occur;
  assign cmd_rslt_done       = dptr_contig_done |
                               (c1_done_pending && !c1_cmd_busy);


  assign amst_rd_intid       = {cmd_wr_host,{(INTIDW-2-1){1'b0}},amst_rd_intid_c[1:0]};
  assign amst_rd_retid_c     = {{(20-2){1'b0}},amst_rd_retid[1:0]};
  assign amst_rd_dvld_c      = (~(amst_rd_retid[INTIDW-1]^cmd_wr_host)) &amst_rd_avail;
  assign amst_rd_cnsum       = 1'b1;
  assign mptr_sram_waddr     = mptr_sram_waddr_c[MPTR_SRAM_AW-1:0];
  assign mptr_sram_raddr     = mptr_sram_raddr_c[MPTR_SRAM_AW-1:0];

  assign dptr_contig_raise   = (cmd_ready &cmd_valid &(~cmd_dptr_true));
  assign dptr_contig_done    = (dptr_contig_vld &rslt_dblk_rdy);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dptr_contig_acpt <= 1'b0;
    else
      dptr_contig_acpt <= (cmd_valid &(~cmd_dptr_true));
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dptr_contig_vld <= 1'b0;
    else if(dptr_contig_raise)
      dptr_contig_vld <= 1'b1;
    else if(rslt_dblk_rdy)
      dptr_contig_vld <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dptr_contig_addr <= 64'h0;
    else if(dptr_contig_raise)
      dptr_contig_addr <= cmd_dptr_value[63:0];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dptr_contig_size <= 32'h0;
    else if(dptr_contig_raise)
      dptr_contig_size <= cmd_dptr_size;
  end








nvmc_c1_dma_cmd_adapter #(
  .ADDR_W (64),
  .LEN_W  (32),
  .TAG_W  (8),
  .PAGE_W (12)
) u_c1_dma_cmd_adapter (
  .clk       (clk),
  .rst_n     (rst_n),
  .s_valid   (space_valid && !dptr_contig_vld),
  .s_ready   (c1_cmd_s_ready),
  .s_addr    (address),
  .s_len     (size),
  .s_axcmb   (address_type),
  .s_last    (last),
  .m_valid   (c1_cmd_m_valid),
  .m_ready   (rslt_dblk_rdy && !dptr_contig_vld),
  .m_addr    (c1_cmd_m_addr),
  .m_len     (c1_cmd_m_size),
  .m_axcmb   (c1_cmd_m_axcmb),
  .m_last    (c1_cmd_m_last),
  .status_o  (c1_cmd_status)
);

always_ff @(posedge clk or negedge rst_n) begin
  if (!rst_n)
    c1_done_pending <= 1'b0;
  else if (fetch_done_out)
    c1_done_pending <= 1'b1;
  else if (!c1_cmd_busy)
    c1_done_pending <= 1'b0;
end

nvmc_prp_sgl_fetch nvmc_prp_sgl_fetch (
  .clk                 (clk                ),
  .rst_n               (rst_n              ),
  .ctrl_mps            (ctrl_mps           ),
  .ctrl_cmb_start_addr (ctrl_cmb_start_addr),
  .ctrl_cmb_end_addr   (ctrl_cmb_end_addr  ),
  .ctrl_cmb_inf        (ctrl_cmb_inf       ),
  .ctrl_pmr_start_addr (ctrl_pmr_start_addr),
  .ctrl_pmr_end_addr   (ctrl_pmr_end_addr  ),
  .ctrl_pmr_inf        (ctrl_pmr_inf       ),
  .ctrl_nvme_sgls      (ctrl_nvme_sgls     ),
  .port_id             (port_id            ),
  .ctrl_id             (ctrl_id            ),
  .mode                (mode               ),
  .cmd_write           (cmd_write          ),
  .cmd_lct             (cmd_lct            ),
  .dptr                (dptr               ),
  .dptr_total_size     (dptr_total_size    ),
  .mptr_enable         (mptr_enable        ),
  .mptr                (mptr               ),
  .mptr_total_size     (mptr_total_size    ),
  .cfg_valid           (cfg_valid          ),
  .cfg_ack             (cfg_ack            ),
  .fetch_done_out      (fetch_done_out     ),
  .fetch_stop          (cmd_discard        ),
  .address             (address            ),
  .size                (size               ),
  .address_type        (address_type       ),
  .last                (last               ),
  .space_valid         (space_valid        ),
  .space_ready         (space_ready        ),
  .meta_address        (meta_address       ),
  .meta_size           (meta_size          ),
  .meta_address_type   (meta_address_type  ),
  .meta_last           (meta_last          ),
  .meta_space_valid    (meta_space_valid   ),
  .meta_space_ready    (meta_space_ready   ),
  .error_occur         (error_occur        ),
  .error_inf           (error_inf          ),
  .error_ack           (error_ack          ),
  .amst_rd_req         (amst_rd_req        ),
  .amst_rd_addr        (amst_rd_addr       ),
  .amst_rd_size        (amst_rd_size       ),
  .amst_rd_int_id       (amst_rd_intid_c    ),
  .amst_rd_aruser      (amst_rd_aruser     ),
  .amst_rd_ack         (amst_rd_ack        ),
  .amst_rd_ruser       (amst_rd_ruser      ),
  .amst_rd_data        (amst_rd_data       ),
  .amst_rd_dval        (amst_rd_dvld_c     ),
  .amst_rd_resp        (amst_rd_resp       ),
  .amst_rd_ret_id       (amst_rd_retid_c    ),
  .amst_rd_eop         (amst_rd_eop        ),
  .dptr_sram_wr_en     (dptr_sram_we       ),
  .dptr_sram_wr_addr   (dptr_sram_waddr    ),
  .dptr_sram_wr_be     (dptr_sram_wbe      ),
  .dptr_sram_wr_data   (dptr_sram_wdata    ),
  .dptr_sram_rd_en     (dptr_sram_re       ),
  .dptr_sram_rd_addr   (dptr_sram_raddr    ),
  .dptr_sram_rd_data   (dptr_sram_rdata    ),
  .mptr_sram_wr_en     (mptr_sram_we       ),
  .mptr_sram_wr_addr   (mptr_sram_waddr_c  ),
  .mptr_sram_wr_be     (mptr_sram_wbe      ),
  .mptr_sram_wr_data   (mptr_sram_wdata    ),
  .mptr_sram_rd_en     (mptr_sram_re       ),
  .mptr_sram_rd_addr   (mptr_sram_raddr_c  ),
  .mptr_sram_rd_data   (mptr_sram_rdata    )
);

endmodule
