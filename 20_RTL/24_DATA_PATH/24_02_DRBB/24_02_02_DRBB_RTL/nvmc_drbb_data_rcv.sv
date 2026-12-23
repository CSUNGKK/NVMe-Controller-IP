`include "nvmc_drbb_def.svh"
module nvmc_drbb_data_rcv #(
  parameter NFC_DWID                  = 256,
  parameter NVMC_DWID                 = 512,
  parameter BUF0_SEG_NUM_LOG2         = 1,
  parameter BUF0_DATA_DEP_LOG2        = $clog2(4096/(NVMC_DWID/8)),
  parameter BUF0_SEG_RSV_QUEUE_DEPLOG = 1
)(
  input        [NFC_DWID-1:0]                  drbb_be0_din,
  input        [1:0]                           drbb_be0_din_chid,
  input        [2:0]                           drbb_be0_din_nlb,
  input        [1:0]                           drbb_be0_ecc_sts,
  input                                        drbb_be0_din_vld,
  output logic                                 drbb_be0_din_rdy,
  input                                        drbb_be0_din_fst,
  input                                        drbb_be0_din_lst,
  input        [1:0]                           drbb_be1_din_chid,
  input        [2:0]                           drbb_be1_din_nlb,
  input        [1:0]                           drbb_be1_ecc_sts,
  input        [NFC_DWID-1:0]                  drbb_be1_din,
  input                                        drbb_be1_din_vld,
  output logic                                 drbb_be1_din_rdy,
  input                                        drbb_be1_din_fst,
  input                                        drbb_be1_din_lst,
  input        [1:0]                           drbb_be2_din_chid,
  input        [2:0]                           drbb_be2_din_nlb,
  input        [1:0]                           drbb_be2_ecc_sts,
  input        [NFC_DWID-1:0]                  drbb_be2_din,
  input                                        drbb_be2_din_vld,
  output logic                                 drbb_be2_din_rdy,
  input                                        drbb_be2_din_fst,
  input                                        drbb_be2_din_lst,
  input        [1:0]                           drbb_be3_din_chid,
  input        [2:0]                           drbb_be3_din_nlb,
  input        [1:0]                           drbb_be3_ecc_sts,
  input        [NFC_DWID-1:0]                  drbb_be3_din,
  input                                        drbb_be3_din_vld,
  output logic                                 drbb_be3_din_rdy,
  input                                        drbb_be3_din_fst,
  input                                        drbb_be3_din_lst,

  input                                        buf00_seg_aval_ok,
  input        [BUF0_SEG_NUM_LOG2-1:0]         buf00_seg_aval_idx,
  output logic                                 buf00_seg_aval_cnsm,
  input        [BUF0_SEG_NUM_LOG2:0]           buf00_seg_aval_cnt,
  output logic                                 buf00_push_en,
  output logic [BUF0_SEG_NUM_LOG2-1:0]         buf00_push_seg,
  output logic [BUF0_DATA_DEP_LOG2:0]          buf00_push_ptr,
  output logic [NVMC_DWID-1:0]                 buf00_push_data,
  output logic                                 buf00_push_ord_sel,
  output logic                                 buf01_seg_aval_cnsm,
  input                                        buf01_seg_aval_ok,
  input        [BUF0_SEG_NUM_LOG2-1:0]         buf01_seg_aval_idx,
  input        [BUF0_SEG_NUM_LOG2:0]           buf01_seg_aval_cnt,
  output logic                                 buf01_push_en,
  output logic [BUF0_SEG_NUM_LOG2-1:0]         buf01_push_seg,
  output logic [BUF0_DATA_DEP_LOG2:0]          buf01_push_ptr,
  output logic [NVMC_DWID-1:0]                 buf01_push_data,
  output logic                                 buf01_push_ord_sel,
  input                                        buf02_seg_aval_ok,
  input        [BUF0_SEG_NUM_LOG2-1:0]         buf02_seg_aval_idx,
  output logic                                 buf02_seg_aval_cnsm,
  input        [BUF0_SEG_NUM_LOG2:0]           buf02_seg_aval_cnt,
  output logic                                 buf02_push_en,
  output logic [BUF0_SEG_NUM_LOG2-1:0]         buf02_push_seg,
  output logic [BUF0_DATA_DEP_LOG2:0]          buf02_push_ptr,
  output logic [NVMC_DWID-1:0]                 buf02_push_data,
  output logic                                 buf02_push_ord_sel,
  input                                        buf03_seg_aval_ok,
  input        [BUF0_SEG_NUM_LOG2-1:0]         buf03_seg_aval_idx,
  output logic                                 buf03_seg_aval_cnsm,
  input        [BUF0_SEG_NUM_LOG2:0]           buf03_seg_aval_cnt,
  output logic                                 buf03_push_en,
  output logic [BUF0_SEG_NUM_LOG2-1:0]         buf03_push_seg,
  output logic [BUF0_DATA_DEP_LOG2:0]          buf03_push_ptr,
  output logic [NVMC_DWID-1:0]                 buf03_push_data,
  output logic                                 buf03_push_ord_sel,
  input                                        buf00_seg_rsv_queue_full,
  output logic                                 buf00_seg_rsv_queue_push,
  output logic [BUF0_SEG_NUM_LOG2+7-1:0]       buf00_seg_rsv_queue_din,
  input        [BUF0_SEG_RSV_QUEUE_DEPLOG-1:0] buf00_seg_rsv_queue_avail,
  input                                        buf01_seg_rsv_queue_full,
  output logic                                 buf01_seg_rsv_queue_push,
  output logic [BUF0_SEG_NUM_LOG2+7-1:0]       buf01_seg_rsv_queue_din,
  input        [BUF0_SEG_RSV_QUEUE_DEPLOG-1:0] buf01_seg_rsv_queue_avail,
  input                                        buf02_seg_rsv_queue_full,
  output logic                                 buf02_seg_rsv_queue_push,
  output logic [BUF0_SEG_NUM_LOG2+7-1:0]       buf02_seg_rsv_queue_din,
  input        [BUF0_SEG_RSV_QUEUE_DEPLOG-1:0] buf02_seg_rsv_queue_avail,
  input                                        buf03_seg_rsv_queue_full,
  output logic                                 buf03_seg_rsv_queue_push,
  output logic [BUF0_SEG_NUM_LOG2+7-1:0]       buf03_seg_rsv_queue_din,
  input        [BUF0_SEG_RSV_QUEUE_DEPLOG-1:0] buf03_seg_rsv_queue_avail,
  input                                        clk,
  input                                        rst_n
);




wire [4*NFC_DWID-1:0]         be_din;
wire [4*2-1:0]                be_chid;
wire [4*3-1:0]                be_nlb;
wire [4*2-1:0]                be_ecc_sts;
wire [4-1:0]                  be_vld;
wire [4-1:0]                  be_fst;
wire [4-1:0]                  be_lst;
wire [4-1:0]                  be_aval_ok;
wire [4*BUF0_SEG_NUM_LOG2-1:0] be_aval_idx;
wire [4*(BUF0_SEG_NUM_LOG2+1)-1:0] be_aval_cnt;
wire [4-1:0]                  be_rsv_full;
wire [4*BUF0_SEG_RSV_QUEUE_DEPLOG-1:0] be_rsv_avail;
wire [4-1:0]                  be_rdy;
wire [4-1:0]                  be_aval_cnsm;
wire [4-1:0]                  be_push_en;
wire [4*BUF0_SEG_NUM_LOG2-1:0] be_push_seg;
wire [4*(BUF0_DATA_DEP_LOG2+1)-1:0] be_push_ptr;
wire [4*NVMC_DWID-1:0]        be_push_data;
wire [4-1:0]                  be_push_ord_sel;
wire [4-1:0]                  be_rsv_push;
wire [4*(BUF0_SEG_NUM_LOG2+7)-1:0] be_rsv_din;

assign be_din       = {drbb_be3_din, drbb_be2_din, drbb_be1_din, drbb_be0_din};
assign be_chid      = {drbb_be3_din_chid, drbb_be2_din_chid, drbb_be1_din_chid, drbb_be0_din_chid};
assign be_nlb       = {drbb_be3_din_nlb, drbb_be2_din_nlb, drbb_be1_din_nlb, drbb_be0_din_nlb};
assign be_ecc_sts   = {drbb_be3_ecc_sts, drbb_be2_ecc_sts, drbb_be1_ecc_sts, drbb_be0_ecc_sts};
assign be_vld       = {drbb_be3_din_vld, drbb_be2_din_vld, drbb_be1_din_vld, drbb_be0_din_vld};
assign be_fst       = {drbb_be3_din_fst, drbb_be2_din_fst, drbb_be1_din_fst, drbb_be0_din_fst};
assign be_lst       = {drbb_be3_din_lst, drbb_be2_din_lst, drbb_be1_din_lst, drbb_be0_din_lst};
assign be_aval_ok   = {buf03_seg_aval_ok, buf02_seg_aval_ok, buf01_seg_aval_ok, buf00_seg_aval_ok};
assign be_aval_idx  = {buf03_seg_aval_idx, buf02_seg_aval_idx, buf01_seg_aval_idx, buf00_seg_aval_idx};
assign be_aval_cnt  = {buf03_seg_aval_cnt, buf02_seg_aval_cnt, buf01_seg_aval_cnt, buf00_seg_aval_cnt};
assign be_rsv_full  = {buf03_seg_rsv_queue_full, buf02_seg_rsv_queue_full, buf01_seg_rsv_queue_full, buf00_seg_rsv_queue_full};
assign be_rsv_avail = {buf03_seg_rsv_queue_avail, buf02_seg_rsv_queue_avail, buf01_seg_rsv_queue_avail, buf00_seg_rsv_queue_avail};

assign {drbb_be3_din_rdy, drbb_be2_din_rdy, drbb_be1_din_rdy, drbb_be0_din_rdy} = be_rdy;
assign {buf03_seg_aval_cnsm, buf02_seg_aval_cnsm, buf01_seg_aval_cnsm, buf00_seg_aval_cnsm} = be_aval_cnsm;
assign {buf03_push_en, buf02_push_en, buf01_push_en, buf00_push_en} = be_push_en;
assign {buf03_push_seg, buf02_push_seg, buf01_push_seg, buf00_push_seg} = be_push_seg;
assign {buf03_push_ptr, buf02_push_ptr, buf01_push_ptr, buf00_push_ptr} = be_push_ptr;
assign {buf03_push_data, buf02_push_data, buf01_push_data, buf00_push_data} = be_push_data;
assign {buf03_push_ord_sel, buf02_push_ord_sel, buf01_push_ord_sel, buf00_push_ord_sel} = be_push_ord_sel;
assign {buf03_seg_rsv_queue_push, buf02_seg_rsv_queue_push, buf01_seg_rsv_queue_push, buf00_seg_rsv_queue_push} = be_rsv_push;
assign {buf03_seg_rsv_queue_din, buf02_seg_rsv_queue_din, buf01_seg_rsv_queue_din, buf00_seg_rsv_queue_din} = be_rsv_din;


genvar gi;
generate
  for (gi = 0; gi < 4; gi = gi + 1) begin : g_be
    wire                                  rdy;
    wire                                  aval_cnsm;
    wire                                  push_en;
    wire [BUF0_SEG_NUM_LOG2-1:0]          push_seg;
    wire [BUF0_DATA_DEP_LOG2:0]           push_ptr;
    wire [NVMC_DWID-1:0]                  push_data;
    wire                                  push_ord_sel;
    wire                                  rsv_push;
    wire [BUF0_SEG_NUM_LOG2+7-1:0]        rsv_din;

    nvmc_drbb_ch4_data_rcv #(
      .NFC_DWID                  (NFC_DWID                 ),
      .NVMC_DWID                 (NVMC_DWID                ),
      .BUF0_SEG_NUM_LOG2         (BUF0_SEG_NUM_LOG2        ),
      .BUF0_DATA_DEP_LOG2        (BUF0_DATA_DEP_LOG2       ),
      .BUF0_SEG_RSV_QUEUE_DEPLOG (BUF0_SEG_RSV_QUEUE_DEPLOG)
    ) u_be_data_rcv (
      .drbb_be_din              (be_din     [gi*NFC_DWID                        +: NFC_DWID                   ]),
      .drbb_be_din_chid         (be_chid    [gi*2                               +: 2                          ]),
      .drbb_be_din_nlb          (be_nlb     [gi*3                               +: 3                          ]),
      .drbb_be_ecc_sts          (be_ecc_sts [gi*2                               +: 2                          ]),
      .drbb_be_din_vld          (be_vld[gi]                                                                    ),
      .drbb_be_din_rdy          (rdy                                                                           ),
      .drbb_be_din_fst          (be_fst[gi]                                                                    ),
      .drbb_be_din_lst          (be_lst[gi]                                                                    ),
      .buf0_seg_aval_cnsm       (aval_cnsm                                                                      ),
      .buf0_seg_aval_ok         (be_aval_ok[gi]                                                                 ),
      .buf0_seg_aval_idx        (be_aval_idx[gi*BUF0_SEG_NUM_LOG2                +: BUF0_SEG_NUM_LOG2          ]),
      .buf0_seg_aval_cnt        (be_aval_cnt[gi*(BUF0_SEG_NUM_LOG2+1)             +: BUF0_SEG_NUM_LOG2+1        ]),
      .buf0_push_en             (push_en                                                                        ),
      .buf0_push_seg            (push_seg                                                                       ),
      .buf0_push_ptr            (push_ptr                                                                       ),
      .buf0_push_data           (push_data                                                                      ),
      .buf0_push_ord_sel        (push_ord_sel                                                                   ),
      .buf0_seg_rsv_queue_full  (be_rsv_full[gi]                                                                ),
      .buf0_seg_rsv_queue_push  (rsv_push                                                                       ),
      .buf0_seg_rsv_queue_din   (rsv_din                                                                        ),
      .buf0_seg_rsv_queue_avail (be_rsv_avail[gi*BUF0_SEG_RSV_QUEUE_DEPLOG         +: BUF0_SEG_RSV_QUEUE_DEPLOG  ]),
      .clk                      (clk                                                                            ),
      .rst_n                    (rst_n                                                                          )
    );

    assign be_rdy[gi] = rdy;
    assign be_aval_cnsm[gi] = aval_cnsm;
    assign be_push_en[gi] = push_en;
    assign be_push_seg[gi*BUF0_SEG_NUM_LOG2 +: BUF0_SEG_NUM_LOG2] = push_seg;
    assign be_push_ptr[gi*(BUF0_DATA_DEP_LOG2+1) +: BUF0_DATA_DEP_LOG2+1] = push_ptr;
    assign be_push_data[gi*NVMC_DWID +: NVMC_DWID] = push_data;
    assign be_push_ord_sel[gi] = push_ord_sel;
    assign be_rsv_push[gi] = rsv_push;
    assign be_rsv_din[gi*(BUF0_SEG_NUM_LOG2+7) +: BUF0_SEG_NUM_LOG2+7] = rsv_din;
  end
endgenerate

endmodule
