`include "nvmc_drbb_def.svh"
module nvmc_drbb_ch4_data_rcv #(
  parameter NFC_DWID                  = 256,
  parameter NVMC_DWID                 = 512,
  parameter BUF0_SEG_NUM_LOG2         = 1,
  parameter BUF0_DATA_DEP_LOG2        = 1,
  parameter BUF0_SEG_RSV_QUEUE_DEPLOG = 1
)(
  input        [NFC_DWID-1:0]                  drbb_be_din,
  input        [1:0]                           drbb_be_din_chid,
  input        [2:0]                           drbb_be_din_nlb,
  input        [1:0]                           drbb_be_ecc_sts,
  input                                        drbb_be_din_vld,
  output logic                                 drbb_be_din_rdy,
  input                                        drbb_be_din_fst,
  input                                        drbb_be_din_lst,

  output logic                                 buf0_seg_aval_cnsm,
  input                                        buf0_seg_aval_ok,
  input        [BUF0_SEG_NUM_LOG2-1:0]         buf0_seg_aval_idx,
  input        [BUF0_SEG_NUM_LOG2:0]           buf0_seg_aval_cnt,
  output logic                                 buf0_push_en,
  output logic [BUF0_SEG_NUM_LOG2-1:0]         buf0_push_seg,
  output logic [BUF0_DATA_DEP_LOG2:0]          buf0_push_ptr,
  output logic [NVMC_DWID-1:0]                 buf0_push_data,
  output logic                                 buf0_push_ord_sel,

  input                                        buf0_seg_rsv_queue_full,
  output logic                                 buf0_seg_rsv_queue_push,
  output logic [BUF0_SEG_NUM_LOG2+7-1:0]       buf0_seg_rsv_queue_din,
  input        [BUF0_SEG_RSV_QUEUE_DEPLOG-1:0] buf0_seg_rsv_queue_avail,

  input                                        clk,
  input                                        rst_n
);

`define NVMC_DRBB_DEF_STRUCT
`include "nvmc_drbb_def.svh"
`undef NVMC_DRBB_DEF_STRUCT
localparam DATA_JOIN_CNT2 = 2;
localparam DATA_JOIN_CNT1 = 1;

logic [NFC_DWID-1:0] drbb_be_din_d1;
logic [NFC_DWID-1:0] drbb_be_din_d2;
logic [1:0]          drbb_be_din_chid_d;
logic [2:0]          drbb_be_din_nlb_d;
logic                drbb_be_din_vld_d1;
logic                drbb_be_din_lst_d1;
logic [1:0]          drbb_be_ecc_sts_d;
logic [1:0]          data_join_cnt;
buf0_seg_rsv_queue_s      buf0_seg_rsv_queue_din_st;
logic                drbb_be_dpkg_fst_hold;


always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    drbb_be_din_rdy <= 1'b0;
  end else if(buf0_seg_rsv_queue_full ||
              (~buf0_seg_rsv_queue_full &&(buf0_seg_rsv_queue_avail==1'b1)
               &&buf0_seg_rsv_queue_push))begin
    drbb_be_din_rdy <= 1'b0;
  end else begin
    drbb_be_din_rdy <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    drbb_be_din_vld_d1 <= 1'b0;
  end else begin
    drbb_be_din_vld_d1 <= drbb_be_din_vld;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    drbb_be_din_d1 <= {NFC_DWID{1'b0}};


  end else if(drbb_be_din_vld) begin
    drbb_be_din_d1 <= drbb_be_din;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    drbb_be_din_d2 <= {NFC_DWID{1'b0}};
  end else if(drbb_be_din_vld_d1) begin
    drbb_be_din_d2 <= drbb_be_din_d1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    drbb_be_din_nlb_d <= 3'h0;


  end else if(drbb_be_din_vld) begin
    drbb_be_din_nlb_d  <= drbb_be_din_nlb;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    drbb_be_din_chid_d <= 2'h0;
  end else if(drbb_be_din_vld) begin
    drbb_be_din_chid_d <= drbb_be_din_chid;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    drbb_be_din_lst_d1 <= 1'b0;
  end else begin
    drbb_be_din_lst_d1 <= drbb_be_din_lst;
  end
end



always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    drbb_be_ecc_sts_d <= 2'b0;
  end else if(drbb_be_din_vld &drbb_be_din_rdy) begin
    drbb_be_ecc_sts_d <= drbb_be_ecc_sts;
  end
end


always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    data_join_cnt <= 2'b0;
  end else if(drbb_be_din_vld_d1 &&drbb_be_din_lst_d1) begin
    data_join_cnt <= 2'b0;
  end else if(drbb_be_din_vld &&drbb_be_din_rdy) begin
    if(data_join_cnt==DATA_JOIN_CNT2) begin
      data_join_cnt <= 2'b1;
    end else begin
      data_join_cnt <= data_join_cnt+1'b1;
    end
  end
end


assign buf0_push_ord_sel = 1'b0;
assign buf0_push_data    = drbb_be_din_vld_d1?
                           ((drbb_be_din_lst_d1 &&(data_join_cnt==DATA_JOIN_CNT1[1:0]))?
                            {{NFC_DWID{1'b0}}, drbb_be_din_d1} :
                            (data_join_cnt==DATA_JOIN_CNT2[1:0])?
                            {drbb_be_din_d1, drbb_be_din_d2}: {NVMC_DWID{1'b0}}):
                           {NVMC_DWID{1'b0}};
assign buf0_seg_rsv_queue_push              = drbb_be_din_vld_d1 &&drbb_be_din_lst_d1 &&~buf0_seg_rsv_queue_full;
assign buf0_seg_rsv_queue_din               = buf0_seg_rsv_queue_din_st;
assign buf0_seg_rsv_queue_din_st.seg_num    = buf0_push_seg;
assign buf0_seg_rsv_queue_din_st.din_nlb    = drbb_be_din_nlb_d;
assign buf0_seg_rsv_queue_din_st.din_chid   = drbb_be_din_chid_d;
assign buf0_seg_rsv_queue_din_st.be_err_sts = drbb_be_ecc_sts_d;

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_seg_aval_cnsm <= 1'b0;
  end else if(((drbb_be_din_vld &&drbb_be_din_fst)||drbb_be_dpkg_fst_hold)
                && buf0_seg_aval_ok) begin
    buf0_seg_aval_cnsm <= 1'b1;
  end else begin
    buf0_seg_aval_cnsm <= 1'b0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    drbb_be_dpkg_fst_hold <= 1'b0;
  end else if(drbb_be_din_vld &&drbb_be_din_fst
              &&~buf0_seg_aval_ok &&~drbb_be_din_rdy) begin
    drbb_be_dpkg_fst_hold <= 1'b1;
  end else if(drbb_be_dpkg_fst_hold &&buf0_seg_aval_ok) begin
    drbb_be_dpkg_fst_hold <= 1'b0;
  end
end


always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_push_ptr <= {(BUF0_DATA_DEP_LOG2+1){1'b0}};
  end else if(drbb_be_din_vld &&drbb_be_din_fst) begin
    buf0_push_ptr <= {(BUF0_DATA_DEP_LOG2+1){1'b0}};
  end else if(buf0_push_en) begin
    buf0_push_ptr <= buf0_push_ptr+1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_push_en <= 1'b0;
  end else if(drbb_be_din_vld &drbb_be_din_rdy) begin
    if(data_join_cnt==DATA_JOIN_CNT1[1:0]) begin
      buf0_push_en <= 1'b1;
    end else if(data_join_cnt==DATA_JOIN_CNT2[1:0]) begin
      buf0_push_en <= drbb_be_din_lst;
    end else begin
      buf0_push_en <= 1'b0;
    end
  end else begin
    buf0_push_en <= 1'b0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_push_seg <= {BUF0_SEG_NUM_LOG2{1'b0}};
  end else if(buf0_seg_aval_cnsm&buf0_seg_aval_ok) begin
    buf0_push_seg <= buf0_seg_aval_idx;
  end
end


endmodule
