module nvmc_dma_dp_push_pick #(
  parameter UNIT_DW = 64,
  parameter DATA_UN = 16,
  parameter SDBDW   = 1,
  parameter UNIT_AW = $clog2(DATA_UN),
  parameter DATAW   = UNIT_DW *DATA_UN
) (
  input                      src_aval,
  output logic               src_cnsm,
  input        [UNIT_AW-1:0] src_uaddr,
  input        [UNIT_AW-1:0] src_usize,
  input        [DATAW-1:0]   src_data,
  input        [DATAW/8-1:0] src_parity,
  input        [SDBDW-1:0]   src_sdbd,
  output logic               dst_aval,
  input                      dst_cnsm,
  output logic [DATAW-1:0]   dst_data,
  output logic [DATAW/8-1:0] dst_parity,
  output logic [SDBDW-1:0]   dst_sdbd,

  input                      glb_en,
  input                      clk,
  input                      rst_n
);
  localparam DBN      = (DATAW/8);
  localparam UNIT_DBN = (UNIT_DW/8);

  logic               src_aval_2nd;
  logic               src_aval_pos;
  logic               src_aval_neg;
  logic [UNIT_AW-1:0] src_uaddr_d;
  logic [DATAW-1:0]   src_data_d;
  logic [SDBDW-1:0]   src_sdbd_d;
  logic               src_fst_enough;
  logic               lc_dst_drv;
  logic               lc_dst_need;
  wire  [DATAW-1:0]   imme_algnd_data;
  wire  [DATAW-1:0]   algnd_data;
  wire  [31:0]        uaddr_d_ext;
  `ifdef D_NVMC_DMA_VZ_PARITY
  logic [DBN-1:0]     src_parity_d;
  wire  [DBN-1:0]     imme_algnd_parity;
  wire  [DBN-1:0]     algnd_parity;
  `endif



  assign uaddr_d_ext    = {{(32-UNIT_AW){1'b0}},src_uaddr_d};
  assign src_aval_pos   = ~src_aval_2nd &src_aval;
  assign src_aval_neg   = src_aval_2nd &~src_aval;
  assign src_fst_enough = ((~src_uaddr) >= src_usize);
  assign src_cnsm       = lc_dst_need;





  assign imme_algnd_data = src_data >> (src_uaddr*UNIT_DW);



  assign algnd_data      = (src_data_d >> (src_uaddr_d*UNIT_DW))
                         | (src_data  << ((DATA_UN-uaddr_d_ext)*UNIT_DW));

  `ifdef D_NVMC_DMA_VZ_PARITY
  assign imme_algnd_parity = src_parity >> (src_uaddr*UNIT_DBN);
  assign algnd_parity      = (src_parity_d >> (src_uaddr_d*UNIT_DBN))
                           | (src_parity  << ((DATA_UN-uaddr_d_ext)*UNIT_DBN));
  `endif



  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_aval_2nd <= 1'b0;
    else if(glb_en)
      src_aval_2nd <= src_aval &~src_fst_enough;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      src_uaddr_d <= {UNIT_AW{1'b0}};
      src_data_d  <= {DATAW{1'b0}};
      `ifdef D_NVMC_DMA_VZ_PARITY
      src_parity_d <= {DBN{1'b0}};
      `endif
      src_sdbd_d  <= {SDBDW{1'b0}};
    end else if(src_aval_neg) begin
      src_uaddr_d <= {UNIT_AW{1'b0}};
      src_data_d  <= {DATAW{1'b0}};
      `ifdef D_NVMC_DMA_VZ_PARITY
      src_parity_d <= {DBN{1'b0}};
      `endif
      src_sdbd_d  <= {SDBDW{1'b0}};
    end else if(glb_en &src_aval) begin

      if(src_aval_pos)
        src_uaddr_d <= src_uaddr;
      src_data_d  <= src_data;
      `ifdef D_NVMC_DMA_VZ_PARITY
      src_parity_d <= src_parity;
      `endif
      src_sdbd_d  <= src_sdbd;
    end
  end



  assign lc_dst_drv  = (src_aval &src_fst_enough) |src_aval_2nd;
  assign lc_dst_need = glb_en &(~dst_aval |(dst_aval &dst_cnsm));

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dst_aval <= 1'b0;
    else if(lc_dst_drv)
      dst_aval <= 1'b1;
    else if(dst_aval &dst_cnsm)
      dst_aval <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      dst_data <= {DATAW{1'b0}};
      dst_sdbd <= {SDBDW{1'b0}};
      `ifdef D_NVMC_DMA_VZ_PARITY
      dst_parity <= {DBN{1'b0}};
      `endif
    end else if(lc_dst_need) begin
      if(src_aval &src_fst_enough) begin
        dst_data <= imme_algnd_data;
        dst_sdbd <= src_sdbd;
        `ifdef D_NVMC_DMA_VZ_PARITY
        dst_parity <= imme_algnd_parity;
        `endif
      end else if(src_aval_2nd) begin
        dst_data <= algnd_data;
        dst_sdbd <= src_sdbd_d;
        `ifdef D_NVMC_DMA_VZ_PARITY
        dst_parity <= algnd_parity;
        `endif
      end
    end
  end

  `ifndef D_NVMC_DMA_VZ_PARITY
  assign dst_parity = {DBN{1'b0}};
  `endif


endmodule
