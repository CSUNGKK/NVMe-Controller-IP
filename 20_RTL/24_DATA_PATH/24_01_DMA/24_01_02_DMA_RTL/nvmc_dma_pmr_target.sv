module nvmc_dma_pmr_target (
  input  logic        dblk_vld,
  input  logic [63:0] dblk_addr,
  input  logic [31:0] dblk_size,
  input  logic [1:0]  dblk_axcmb,
  input  logic        mblk_vld,
  input  logic [63:0] mblk_addr,
  input  logic [31:0] mblk_size,
  input  logic [1:0]  mblk_axcmb,
  input  logic        pmr_en,
  input  logic [63:0] pmr_sadr,
  input  logic [63:0] pmr_eadr,
  output logic        pmr_target
);




  wire [64:0] dblk_end;
  wire [64:0] mblk_end;
  wire [64:0] pmr_end;
  wire        dblk_in;
  wire        mblk_in;
  wire        dblk_hit;
  wire        mblk_hit;

  assign dblk_end = {1'b0, dblk_addr} + {33'b0, dblk_size};
  assign mblk_end = {1'b0, mblk_addr} + {33'b0, mblk_size};
  assign pmr_end  = {1'b0, pmr_eadr} + 65'd1;

  assign dblk_in = (dblk_size != 32'd0) && (dblk_addr >= pmr_sadr) && (dblk_end <= pmr_end);
  assign mblk_in = (mblk_size != 32'd0) && (mblk_addr >= pmr_sadr) && (mblk_end <= pmr_end);

  assign dblk_hit = dblk_vld & (dblk_axcmb[1] | dblk_in);
  assign mblk_hit = mblk_vld & (mblk_axcmb[1] | mblk_in);

  assign pmr_target = pmr_en & (dblk_hit | mblk_hit);

endmodule
