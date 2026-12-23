`timescale 1ns/1ps

module nvmc_drbb_feature_shell #(
parameter NFC_DWID              = 256,
  parameter NVMC_DWID             = 512,
  parameter AXIM_H_WR_AID         = 13,
  parameter AXIM_H_WR_AWID        = 64,
  parameter AXIM_H_WR_SIZE        = 13,
  parameter AXIM_H_WR_USER_DWID   = 10,
  parameter AXIM_CMD_RD_AID       = 14,
  parameter AXIM_CMD_RD_AWID      = 64,
  parameter AXIM_CMD_RD_SIZE      = 13,
  parameter AXIM_CMD_RD_DWID      = 256,
  parameter AXIM_CMD_WR_AID       = 14,
  parameter AXIM_CMD_WR_AWID      = 64,
  parameter AXIM_CMD_WR_SIZE      = 13,
  parameter AXIM_CMD_WR_DWID      = 256,
  parameter AXIM_CMD_WR_USER_DWID = 9,
  parameter AXIS_AWID             = 20,
  parameter AXIS_DWID             = 128,
  parameter NFC_INFO_DWID         = 33,
  parameter PI_INFO_DWID          = 216,
  parameter DECRY_INFO_DWID       = 32,
  parameter P0_QUEUE_DEPTH       = 16,
  parameter ENGINE_MODE         = 0,
  parameter P0_REQ_INFO_MODE    = 1
) (
    input wire drbb_be0_req,
    input wire [NFC_INFO_DWID-1:0] drbb_be0_req_info,
    output wire drbb_be0_ack,
    input wire [NFC_DWID-1:0] drbb_be0_din,
    input wire [1:0] drbb_be0_din_chid,
    input wire [2:0] drbb_be0_din_nlb,
    input wire [1:0] drbb_be0_ecc_sts,
    input wire drbb_be0_din_vld,
    output wire drbb_be0_din_rdy,
    input wire drbb_be0_din_fst,
    input wire drbb_be0_din_lst,
    input wire drbb_be1_req,
    input wire [NFC_INFO_DWID-1:0] drbb_be1_req_info,
    output wire drbb_be1_ack,
    input wire [1:0] drbb_be1_din_chid,
    input wire [2:0] drbb_be1_din_nlb,
    input wire [1:0] drbb_be1_ecc_sts,
    input wire [NFC_DWID-1:0] drbb_be1_din,
    input wire drbb_be1_din_vld,
    output wire drbb_be1_din_rdy,
    input wire drbb_be1_din_fst,
    input wire drbb_be1_din_lst,
    input wire drbb_be2_req,
    input wire [NFC_INFO_DWID-1:0] drbb_be2_req_info,
    output wire drbb_be2_ack,
    input wire [1:0] drbb_be2_din_chid,
    input wire [2:0] drbb_be2_din_nlb,
    input wire [1:0] drbb_be2_ecc_sts,
    input wire [NFC_DWID-1:0] drbb_be2_din,
    input wire drbb_be2_din_vld,
    output wire drbb_be2_din_rdy,
    input wire drbb_be2_din_fst,
    input wire drbb_be2_din_lst,
    input wire drbb_be3_req,
    input wire [NFC_INFO_DWID-1:0] drbb_be3_req_info,
    output wire drbb_be3_ack,
    input wire [1:0] drbb_be3_din_chid,
    input wire [2:0] drbb_be3_din_nlb,
    input wire [1:0] drbb_be3_ecc_sts,
    input wire [NFC_DWID-1:0] drbb_be3_din,
    input wire drbb_be3_din_vld,
    output wire drbb_be3_din_rdy,
    input wire drbb_be3_din_fst,
    input wire drbb_be3_din_lst,
    output wire amst_h_wr_req,
    input wire amst_h_wr_ack,
    output wire [AXIM_H_WR_AID-1:0] amst_h_wr_intid,
    output wire [AXIM_H_WR_AWID-1:0] amst_h_wr_addr,
    output wire [AXIM_H_WR_USER_DWID-1:0] amst_h_wr_user,
    output wire [AXIM_H_WR_SIZE-1:0] amst_h_wr_size,
    output wire [NVMC_DWID-1:0] amst_h_wr_data,
    input wire [1:0] amst_h_wr_bresp,
    input wire [AXIM_H_WR_AID-1:0] amst_h_wr_bretnid,
    input wire amst_h_wr_bvalid,
    output wire amst_h_wr_bready,
    output wire amst_cmd_rd_req,
    input wire amst_cmd_rd_ack,
    output wire [AXIM_CMD_RD_AID-1:0] amst_cmd_rd_intid,
    output wire [AXIM_CMD_RD_AWID-1:0] amst_cmd_rd_addr,
    output wire [AXIM_CMD_RD_SIZE-1:0] amst_cmd_rd_size,
    input wire [AXIM_CMD_RD_DWID-1:0] amst_cmd_rd_data,
    input wire amst_cmd_rd_valid,
    input wire [1:0] amst_cmd_rd_resp,
    input wire [AXIM_CMD_RD_AID-1:0] amst_cmd_rd_retnid,
    input wire amst_cmd_rd_eop,
    output wire amst_cmd_wr_req,
    input wire amst_cmd_wr_ack,
    output wire [AXIM_CMD_WR_AID-1:0] amst_cmd_wr_intid,
    output wire [AXIM_CMD_WR_AWID-1:0] amst_cmd_wr_addr,
    output wire [AXIM_CMD_WR_USER_DWID-1:0] amst_cmd_wr_user,
    output wire [AXIM_CMD_WR_SIZE-1:0] amst_cmd_wr_size,
    output wire [AXIM_CMD_WR_DWID-1:0] amst_cmd_wr_data,
    input wire [AXIM_CMD_WR_AID-1:0] amst_cmd_wr_bretnid,
    input wire [1:0] amst_cmd_wr_bresp,
    input wire amst_cmd_wr_bvalid,
    output wire amst_cmd_wr_bready,
    input wire [AXIS_AWID-1:0] drbb_cfg_addr,
    input wire drbb_cfg_wr_en,
    input wire drbb_cfg_rd_en,
    input wire [AXIS_DWID/8-1:0] drbb_cfg_be,
    input wire [AXIS_DWID-1:0] drbb_cfg_wr_data,
    output wire [AXIS_DWID-1:0] drbb_cfg_rd_data,
    output wire decry_arb_req,
    input wire decry_arb_ack,
    output wire decry_req,
    input wire decry_ack,
    output wire [DECRY_INFO_DWID-1:0] decry_req_info,
    output wire [NVMC_DWID-1:0] decry_din,
    output wire decry_din_vld,
    input wire decry_din_rdy,
    input wire [NVMC_DWID-1:0] decry_dout,
    input wire decry_dout_vld,
    output wire decry_dout_rdy,
    output wire [127:0] decry_xts_tw_data,
    output wire [2:0] decry_xts_tw_mem_id,
    output wire decry_xts_tw_algo,
    output wire [3:0] decry_xts_tw_key_id,
    output wire decry_xts_tw_push,
    output wire pi_req,
    input wire pi_ack,
    output wire [PI_INFO_DWID-1:0] pi_req_info,
    output wire [NVMC_DWID-1:0] pi_din,
    output wire pi_din_vld,
    input wire pi_din_rdy,
    input wire [NVMC_DWID-1:0] pi_dout,
    input wire pi_dout_vld,
    output wire pi_dout_rdy,
    input wire pi_dout_md_indr,
    input wire [4:0] pichk_sts_data,
    input wire pichk_sts_vld,
    output wire pichk_sts_rdy,
    input wire drbb_cq_full,
    output wire drbb_cq_push,
    output wire [160-1:0] drbb_cq_push_data,
    input wire drbb_cq_rls_vld,
    input wire [2:0] drbb_cq_rls_info,
    output wire drbb_cq_rls_rdy,
    input wire hwr_fuid_req,
    output wire hwr_fuid_ack,
    output wire [10:0] hwr_fuid_ack_info,
    input wire hwr_cfg_uid_en,
    input wire [10:0] hwr_cfg_uid_data,
    input wire [95:0] hwr_cfg_uid_info,
    input wire [2:0] csr_axi_h_burst_size,
    input wire ctrl0_cmb_en,
    input wire [63:0] ctrl0_cmb_start_addr,
    input wire [63:0] ctrl0_cmb_end_addr,
    input wire ctrl64_cmb_en,
    input wire [63:0] ctrl64_cmb_start_addr,
    input wire [63:0] ctrl64_cmb_end_addr,
    input wire ctrl0_pmr_en,
    input wire [63:0] ctrl0_pmr_start_addr,
    input wire [63:0] ctrl0_pmr_end_addr,
    input wire ctrl64_pmr_en,
    input wire [63:0] ctrl64_pmr_start_addr,
    input wire [63:0] ctrl64_pmr_end_addr,
    input wire [31:0] hlk_base_addr_h,
    input wire [31:0] hlk_base_addr_l,
    input wire [128-1:0] csr_ctrlx_en,
    output wire drbb_intr,
    input wire clk,
    input wire rst_n
);


    wire be0_req_g;
    wire [NFC_INFO_DWID-1:0] be0_req_info_g;
    wire [NFC_DWID-1:0] be0_din_g;
    wire [1:0] be0_din_chid_g;
    wire [2:0] be0_din_nlb_g;
    wire [1:0] be0_ecc_sts_g;
    wire be0_din_vld_g;
    wire be0_din_fst_g;
    wire be0_din_lst_g;
    wire be1_req_g;
    wire [NFC_INFO_DWID-1:0] be1_req_info_g;
    wire [NFC_DWID-1:0] be1_din_g;
    wire [1:0] be1_din_chid_g;
    wire [2:0] be1_din_nlb_g;
    wire [1:0] be1_ecc_sts_g;
    wire be1_din_vld_g;
    wire be1_din_fst_g;
    wire be1_din_lst_g;
    wire be2_req_g;
    wire [NFC_INFO_DWID-1:0] be2_req_info_g;
    wire [NFC_DWID-1:0] be2_din_g;
    wire [1:0] be2_din_chid_g;
    wire [2:0] be2_din_nlb_g;
    wire [1:0] be2_ecc_sts_g;
    wire be2_din_vld_g;
    wire be2_din_fst_g;
    wire be2_din_lst_g;
    wire be3_req_g;
    wire [NFC_INFO_DWID-1:0] be3_req_info_g;
    wire [NFC_DWID-1:0] be3_din_g;
    wire [1:0] be3_din_chid_g;
    wire [2:0] be3_din_nlb_g;
    wire [1:0] be3_ecc_sts_g;
    wire be3_din_vld_g;
    wire be3_din_fst_g;
    wire be3_din_lst_g;
    wire leg_be0_ack;
    wire leg_be0_din_rdy;
    wire leg_be1_ack;
    wire leg_be1_din_rdy;
    wire leg_be2_ack;
    wire leg_be2_din_rdy;
    wire leg_be3_ack;
    wire leg_be3_din_rdy;

    wire leg_amst_h_wr_req;
    wire leg_amst_h_wr_ack;
    wire [AXIM_H_WR_AID-1:0] leg_amst_h_wr_intid;
    wire [AXIM_H_WR_AWID-1:0] leg_amst_h_wr_addr;
    wire [AXIM_H_WR_USER_DWID-1:0] leg_amst_h_wr_user;
    wire [AXIM_H_WR_SIZE-1:0] leg_amst_h_wr_size;
    wire [NVMC_DWID-1:0] leg_amst_h_wr_data;
    wire [1:0] leg_amst_h_wr_bresp;
    wire [AXIM_H_WR_AID-1:0] leg_amst_h_wr_bretnid;
    wire leg_amst_h_wr_bvalid;
    wire leg_amst_h_wr_bready;
    wire p0_be0_ack;
    wire p0_be0_din_rdy;
    wire p0_be1_ack;
    wire p0_be1_din_rdy;
    wire p0_be2_ack;
    wire p0_be2_din_rdy;
    wire p0_be3_ack;
    wire p0_be3_din_rdy;
    wire p0_amst_h_wr_req;
    wire [AXIM_H_WR_AID-1:0] p0_amst_h_wr_intid;
    wire [AXIM_H_WR_AWID-1:0] p0_amst_h_wr_addr;
    wire [AXIM_H_WR_USER_DWID-1:0] p0_amst_h_wr_user;
    wire [AXIM_H_WR_SIZE-1:0] p0_amst_h_wr_size;
    wire [NVMC_DWID-1:0] p0_amst_h_wr_data;
    wire p0_amst_h_wr_bready;
    wire leg_drbb_intr;
    wire p0_intr_valid;
    wire [10:0] p0_intr_vector;
    wire p0_status_valid;
    wire [7:0] p0_status_code;
    wire [15:0] p0_error;
    wire p0_drbb_intr;
    wire [255:0] axis_be0_tdata;
    wire axis_be0_tvalid;
    wire axis_be0_tready;
    wire axis_be0_tlast;
    wire [40:0] axis_be0_tuser;
    wire [255:0] axis_be1_tdata;
    wire axis_be1_tvalid;
    wire axis_be1_tready;
    wire axis_be1_tlast;
    wire [40:0] axis_be1_tuser;
    wire [255:0] axis_be2_tdata;
    wire axis_be2_tvalid;
    wire axis_be2_tready;
    wire axis_be2_tlast;
    wire [40:0] axis_be2_tuser;
    wire [255:0] axis_be3_tdata;
    wire axis_be3_tvalid;
    wire axis_be3_tready;
    wire axis_be3_tlast;
    wire [40:0] axis_be3_tuser;
    wire [11:0] p0_axi_awid;
    wire [63:0] p0_axi_awaddr;
    wire [7:0] p0_axi_awlen;
    wire [2:0] p0_axi_awsize;
    wire [1:0] p0_axi_awburst;
    wire p0_axi_awlock;
    wire [3:0] p0_axi_awcache;
    wire [2:0] p0_axi_awprot;
    wire p0_axi_awvalid;
    wire p0_axi_awready;
    wire [127:0] p0_axi_wdata;
    wire [15:0] p0_axi_wstrb;
    wire p0_axi_wlast;
    wire p0_axi_wvalid;
    wire p0_axi_wready;
    wire [11:0] p0_axi_bid;
    wire [1:0] p0_axi_bresp;
    wire p0_axi_bvalid;
    wire p0_axi_bready;


    nvmc_drbb u_legacy (
        .drbb_be0_req (be0_req_g),
        .drbb_be0_req_info (be0_req_info_g),
        .drbb_be0_ack (leg_be0_ack),
        .drbb_be0_din (be0_din_g),
        .drbb_be0_din_chid (be0_din_chid_g),
        .drbb_be0_din_nlb (be0_din_nlb_g),
        .drbb_be0_ecc_sts (be0_ecc_sts_g),
        .drbb_be0_din_vld (be0_din_vld_g),
        .drbb_be0_din_rdy (leg_be0_din_rdy),
        .drbb_be0_din_fst (be0_din_fst_g),
        .drbb_be0_din_lst (be0_din_lst_g),
        .drbb_be1_req (be1_req_g),
        .drbb_be1_req_info (be1_req_info_g),
        .drbb_be1_ack (leg_be1_ack),
        .drbb_be1_din_chid (be1_din_chid_g),
        .drbb_be1_din_nlb (be1_din_nlb_g),
        .drbb_be1_ecc_sts (be1_ecc_sts_g),
        .drbb_be1_din (be1_din_g),
        .drbb_be1_din_vld (be1_din_vld_g),
        .drbb_be1_din_rdy (leg_be1_din_rdy),
        .drbb_be1_din_fst (be1_din_fst_g),
        .drbb_be1_din_lst (be1_din_lst_g),
        .drbb_be2_req (be2_req_g),
        .drbb_be2_req_info (be2_req_info_g),
        .drbb_be2_ack (leg_be2_ack),
        .drbb_be2_din_chid (be2_din_chid_g),
        .drbb_be2_din_nlb (be2_din_nlb_g),
        .drbb_be2_ecc_sts (be2_ecc_sts_g),
        .drbb_be2_din (be2_din_g),
        .drbb_be2_din_vld (be2_din_vld_g),
        .drbb_be2_din_rdy (leg_be2_din_rdy),
        .drbb_be2_din_fst (be2_din_fst_g),
        .drbb_be2_din_lst (be2_din_lst_g),
        .drbb_be3_req (be3_req_g),
        .drbb_be3_req_info (be3_req_info_g),
        .drbb_be3_ack (leg_be3_ack),
        .drbb_be3_din_chid (be3_din_chid_g),
        .drbb_be3_din_nlb (be3_din_nlb_g),
        .drbb_be3_ecc_sts (be3_ecc_sts_g),
        .drbb_be3_din (be3_din_g),
        .drbb_be3_din_vld (be3_din_vld_g),
        .drbb_be3_din_rdy (leg_be3_din_rdy),
        .drbb_be3_din_fst (be3_din_fst_g),
        .drbb_be3_din_lst (be3_din_lst_g),
        .amst_h_wr_req (leg_amst_h_wr_req),
        .amst_h_wr_ack (leg_amst_h_wr_ack),
        .amst_h_wr_intid (leg_amst_h_wr_intid),
        .amst_h_wr_addr (leg_amst_h_wr_addr),
        .amst_h_wr_user (leg_amst_h_wr_user),
        .amst_h_wr_size (leg_amst_h_wr_size),
        .amst_h_wr_data (leg_amst_h_wr_data),
        .amst_h_wr_bresp (leg_amst_h_wr_bresp),
        .amst_h_wr_bretnid (leg_amst_h_wr_bretnid),
        .amst_h_wr_bvalid (leg_amst_h_wr_bvalid),
        .amst_h_wr_bready (leg_amst_h_wr_bready),
        .amst_cmd_rd_req (amst_cmd_rd_req),
        .amst_cmd_rd_ack (amst_cmd_rd_ack),
        .amst_cmd_rd_intid (amst_cmd_rd_intid),
        .amst_cmd_rd_addr (amst_cmd_rd_addr),
        .amst_cmd_rd_size (amst_cmd_rd_size),
        .amst_cmd_rd_data (amst_cmd_rd_data),
        .amst_cmd_rd_valid (amst_cmd_rd_valid),
        .amst_cmd_rd_resp (amst_cmd_rd_resp),
        .amst_cmd_rd_retnid (amst_cmd_rd_retnid),
        .amst_cmd_rd_eop (amst_cmd_rd_eop),
        .amst_cmd_wr_req (amst_cmd_wr_req),
        .amst_cmd_wr_ack (amst_cmd_wr_ack),
        .amst_cmd_wr_intid (amst_cmd_wr_intid),
        .amst_cmd_wr_addr (amst_cmd_wr_addr),
        .amst_cmd_wr_user (amst_cmd_wr_user),
        .amst_cmd_wr_size (amst_cmd_wr_size),
        .amst_cmd_wr_data (amst_cmd_wr_data),
        .amst_cmd_wr_bretnid (amst_cmd_wr_bretnid),
        .amst_cmd_wr_bresp (amst_cmd_wr_bresp),
        .amst_cmd_wr_bvalid (amst_cmd_wr_bvalid),
        .amst_cmd_wr_bready (amst_cmd_wr_bready),
        .drbb_cfg_addr (drbb_cfg_addr),
        .drbb_cfg_wr_en (drbb_cfg_wr_en),
        .drbb_cfg_rd_en (drbb_cfg_rd_en),
        .drbb_cfg_be (drbb_cfg_be),
        .drbb_cfg_wr_data (drbb_cfg_wr_data),
        .drbb_cfg_rd_data (drbb_cfg_rd_data),
        .decry_arb_req (decry_arb_req),
        .decry_arb_ack (decry_arb_ack),
        .decry_req (decry_req),
        .decry_ack (decry_ack),
        .decry_req_info (decry_req_info),
        .decry_din (decry_din),
        .decry_din_vld (decry_din_vld),
        .decry_din_rdy (decry_din_rdy),
        .decry_dout (decry_dout),
        .decry_dout_vld (decry_dout_vld),
        .decry_dout_rdy (decry_dout_rdy),
        .decry_xts_tw_data (decry_xts_tw_data),
        .decry_xts_tw_mem_id (decry_xts_tw_mem_id),
        .decry_xts_tw_algo (decry_xts_tw_algo),
        .decry_xts_tw_key_id (decry_xts_tw_key_id),
        .decry_xts_tw_push (decry_xts_tw_push),
        .pi_req (pi_req),
        .pi_ack (pi_ack),
        .pi_req_info (pi_req_info),
        .pi_din (pi_din),
        .pi_din_vld (pi_din_vld),
        .pi_din_rdy (pi_din_rdy),
        .pi_dout (pi_dout),
        .pi_dout_vld (pi_dout_vld),
        .pi_dout_rdy (pi_dout_rdy),
        .pi_dout_md_indr (pi_dout_md_indr),
        .pichk_sts_data (pichk_sts_data),
        .pichk_sts_vld (pichk_sts_vld),
        .pichk_sts_rdy (pichk_sts_rdy),
        .drbb_cq_full (drbb_cq_full),
        .drbb_cq_push (drbb_cq_push),
        .drbb_cq_push_data (drbb_cq_push_data),
        .drbb_cq_rls_vld (drbb_cq_rls_vld),
        .drbb_cq_rls_info (drbb_cq_rls_info),
        .drbb_cq_rls_rdy (drbb_cq_rls_rdy),
        .hwr_fuid_req (hwr_fuid_req),
        .hwr_fuid_ack (hwr_fuid_ack),
        .hwr_fuid_ack_info (hwr_fuid_ack_info),
        .hwr_cfg_uid_en (hwr_cfg_uid_en),
        .hwr_cfg_uid_data (hwr_cfg_uid_data),
        .hwr_cfg_uid_info (hwr_cfg_uid_info),
        .csr_axi_h_burst_size (csr_axi_h_burst_size),
        .ctrl0_cmb_en (ctrl0_cmb_en),
        .ctrl0_cmb_start_addr (ctrl0_cmb_start_addr),
        .ctrl0_cmb_end_addr (ctrl0_cmb_end_addr),
        .ctrl64_cmb_en (ctrl64_cmb_en),
        .ctrl64_cmb_start_addr (ctrl64_cmb_start_addr),
        .ctrl64_cmb_end_addr (ctrl64_cmb_end_addr),
        .ctrl0_pmr_en (ctrl0_pmr_en),
        .ctrl0_pmr_start_addr (ctrl0_pmr_start_addr),
        .ctrl0_pmr_end_addr (ctrl0_pmr_end_addr),
        .ctrl64_pmr_en (ctrl64_pmr_en),
        .ctrl64_pmr_start_addr (ctrl64_pmr_start_addr),
        .ctrl64_pmr_end_addr (ctrl64_pmr_end_addr),
        .hlk_base_addr_h (hlk_base_addr_h),
        .hlk_base_addr_l (hlk_base_addr_l),
        .csr_ctrlx_en (csr_ctrlx_en),
        .drbb_intr (leg_drbb_intr),
        .clk (clk),
        .rst_n (rst_n)
    );


    assign be0_req_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be0_req : 1'b0;
    assign be0_req_info_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be0_req_info : {NFC_INFO_DWID{1'b0}};
    assign be0_din_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be0_din : {NFC_DWID{1'b0}};
    assign be0_din_chid_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be0_din_chid : {2{1'b0}};
    assign be0_din_nlb_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be0_din_nlb : {3{1'b0}};
    assign be0_ecc_sts_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be0_ecc_sts : {2{1'b0}};
    assign be0_din_vld_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be0_din_vld : 1'b0;
    assign be0_din_fst_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be0_din_fst : 1'b0;
    assign be0_din_lst_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be0_din_lst : 1'b0;
    assign be1_req_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be1_req : 1'b0;
    assign be1_req_info_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be1_req_info : {NFC_INFO_DWID{1'b0}};
    assign be1_din_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be1_din : {NFC_DWID{1'b0}};
    assign be1_din_chid_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be1_din_chid : {2{1'b0}};
    assign be1_din_nlb_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be1_din_nlb : {3{1'b0}};
    assign be1_ecc_sts_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be1_ecc_sts : {2{1'b0}};
    assign be1_din_vld_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be1_din_vld : 1'b0;
    assign be1_din_fst_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be1_din_fst : 1'b0;
    assign be1_din_lst_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be1_din_lst : 1'b0;
    assign be2_req_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be2_req : 1'b0;
    assign be2_req_info_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be2_req_info : {NFC_INFO_DWID{1'b0}};
    assign be2_din_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be2_din : {NFC_DWID{1'b0}};
    assign be2_din_chid_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be2_din_chid : {2{1'b0}};
    assign be2_din_nlb_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be2_din_nlb : {3{1'b0}};
    assign be2_ecc_sts_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be2_ecc_sts : {2{1'b0}};
    assign be2_din_vld_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be2_din_vld : 1'b0;
    assign be2_din_fst_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be2_din_fst : 1'b0;
    assign be2_din_lst_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be2_din_lst : 1'b0;
    assign be3_req_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be3_req : 1'b0;
    assign be3_req_info_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be3_req_info : {NFC_INFO_DWID{1'b0}};
    assign be3_din_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be3_din : {NFC_DWID{1'b0}};
    assign be3_din_chid_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be3_din_chid : {2{1'b0}};
    assign be3_din_nlb_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be3_din_nlb : {3{1'b0}};
    assign be3_ecc_sts_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be3_ecc_sts : {2{1'b0}};
    assign be3_din_vld_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be3_din_vld : 1'b0;
    assign be3_din_fst_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be3_din_fst : 1'b0;
    assign be3_din_lst_g = ((ENGINE_MODE == 0) || (ENGINE_MODE == 2)) ? drbb_be3_din_lst : 1'b0;



    assign drbb_be0_ack = (ENGINE_MODE == 1) ? p0_be0_ack : leg_be0_ack;
    assign drbb_be0_din_rdy = (ENGINE_MODE == 1) ? p0_be0_din_rdy : leg_be0_din_rdy;
    assign drbb_be1_ack = (ENGINE_MODE == 1) ? p0_be1_ack : leg_be1_ack;
    assign drbb_be1_din_rdy = (ENGINE_MODE == 1) ? p0_be1_din_rdy : leg_be1_din_rdy;
    assign drbb_be2_ack = (ENGINE_MODE == 1) ? p0_be2_ack : leg_be2_ack;
    assign drbb_be2_din_rdy = (ENGINE_MODE == 1) ? p0_be2_din_rdy : leg_be2_din_rdy;
    assign drbb_be3_ack = (ENGINE_MODE == 1) ? p0_be3_ack : leg_be3_ack;
    assign drbb_be3_din_rdy = (ENGINE_MODE == 1) ? p0_be3_din_rdy : leg_be3_din_rdy;




    reg  h_wr_p0_sel;
    wire h_wr_leg_gnt;
    wire h_wr_p0_gnt;

    assign h_wr_leg_gnt = (ENGINE_MODE != 1) || !h_wr_p0_sel;
    assign h_wr_p0_gnt  = (ENGINE_MODE == 1) && h_wr_p0_sel;




    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            h_wr_p0_sel <= 1'b0;
        end else if (ENGINE_MODE != 1) begin
            h_wr_p0_sel <= 1'b0;
        end else if (amst_h_wr_bvalid && amst_h_wr_bready) begin
            h_wr_p0_sel <= 1'b0;
        end else if (!h_wr_p0_sel && !leg_amst_h_wr_req && p0_amst_h_wr_req) begin
            h_wr_p0_sel <= 1'b1;
        end
    end

    assign amst_h_wr_req   = h_wr_p0_gnt ? p0_amst_h_wr_req   : leg_amst_h_wr_req;
    assign amst_h_wr_intid = h_wr_p0_gnt ? p0_amst_h_wr_intid : leg_amst_h_wr_intid;
    assign amst_h_wr_addr  = h_wr_p0_gnt ? p0_amst_h_wr_addr  : leg_amst_h_wr_addr;
    assign amst_h_wr_user  = h_wr_p0_gnt ? p0_amst_h_wr_user  : leg_amst_h_wr_user;
    assign amst_h_wr_size  = h_wr_p0_gnt ? p0_amst_h_wr_size  : leg_amst_h_wr_size;
    assign amst_h_wr_data  = h_wr_p0_gnt ? p0_amst_h_wr_data  : leg_amst_h_wr_data;
    assign amst_h_wr_bready = h_wr_p0_gnt ? p0_amst_h_wr_bready : leg_amst_h_wr_bready;

    assign leg_amst_h_wr_ack = h_wr_leg_gnt ? amst_h_wr_ack : 1'b0;
    assign drbb_intr = (ENGINE_MODE == 1) ? (leg_drbb_intr | p0_drbb_intr) : leg_drbb_intr;

    generate
        if (ENGINE_MODE != 0) begin : g_p0_datapath
            nvmc_nfc_legacy_to_axis256 u_be0_conv (
                .clk           (clk),
                .rst_n         (rst_n),
                .leg_req       (drbb_be0_req),
                .leg_req_info  (drbb_be0_req_info),
                .leg_ack       (p0_be0_ack),
                .leg_din       (drbb_be0_din),
                .leg_din_chid  (drbb_be0_din_chid),
                .leg_din_nlb   (drbb_be0_din_nlb),
                .leg_ecc_sts   (drbb_be0_ecc_sts),
                .leg_din_vld   (drbb_be0_din_vld),
                .leg_din_rdy   (p0_be0_din_rdy),
                .leg_fst       (drbb_be0_din_fst),
                .leg_lst       (drbb_be0_din_lst),
                .s_axis_tdata  (axis_be0_tdata),
                .s_axis_tvalid (axis_be0_tvalid),
                .s_axis_tready (axis_be0_tready),
                .s_axis_tlast  (axis_be0_tlast),
                .s_axis_tuser  (axis_be0_tuser)
            );
            nvmc_nfc_legacy_to_axis256 u_be1_conv (
                .clk           (clk),
                .rst_n         (rst_n),
                .leg_req       (drbb_be1_req),
                .leg_req_info  (drbb_be1_req_info),
                .leg_ack       (p0_be1_ack),
                .leg_din       (drbb_be1_din),
                .leg_din_chid  (drbb_be1_din_chid),
                .leg_din_nlb   (drbb_be1_din_nlb),
                .leg_ecc_sts   (drbb_be1_ecc_sts),
                .leg_din_vld   (drbb_be1_din_vld),
                .leg_din_rdy   (p0_be1_din_rdy),
                .leg_fst       (drbb_be1_din_fst),
                .leg_lst       (drbb_be1_din_lst),
                .s_axis_tdata  (axis_be1_tdata),
                .s_axis_tvalid (axis_be1_tvalid),
                .s_axis_tready (axis_be1_tready),
                .s_axis_tlast  (axis_be1_tlast),
                .s_axis_tuser  (axis_be1_tuser)
            );
            nvmc_nfc_legacy_to_axis256 u_be2_conv (
                .clk           (clk),
                .rst_n         (rst_n),
                .leg_req       (drbb_be2_req),
                .leg_req_info  (drbb_be2_req_info),
                .leg_ack       (p0_be2_ack),
                .leg_din       (drbb_be2_din),
                .leg_din_chid  (drbb_be2_din_chid),
                .leg_din_nlb   (drbb_be2_din_nlb),
                .leg_ecc_sts   (drbb_be2_ecc_sts),
                .leg_din_vld   (drbb_be2_din_vld),
                .leg_din_rdy   (p0_be2_din_rdy),
                .leg_fst       (drbb_be2_din_fst),
                .leg_lst       (drbb_be2_din_lst),
                .s_axis_tdata  (axis_be2_tdata),
                .s_axis_tvalid (axis_be2_tvalid),
                .s_axis_tready (axis_be2_tready),
                .s_axis_tlast  (axis_be2_tlast),
                .s_axis_tuser  (axis_be2_tuser)
            );
            nvmc_nfc_legacy_to_axis256 u_be3_conv (
                .clk           (clk),
                .rst_n         (rst_n),
                .leg_req       (drbb_be3_req),
                .leg_req_info  (drbb_be3_req_info),
                .leg_ack       (p0_be3_ack),
                .leg_din       (drbb_be3_din),
                .leg_din_chid  (drbb_be3_din_chid),
                .leg_din_nlb   (drbb_be3_din_nlb),
                .leg_ecc_sts   (drbb_be3_ecc_sts),
                .leg_din_vld   (drbb_be3_din_vld),
                .leg_din_rdy   (p0_be3_din_rdy),
                .leg_fst       (drbb_be3_din_fst),
                .leg_lst       (drbb_be3_din_lst),
                .s_axis_tdata  (axis_be3_tdata),
                .s_axis_tvalid (axis_be3_tvalid),
                .s_axis_tready (axis_be3_tready),
                .s_axis_tlast  (axis_be3_tlast),
                .s_axis_tuser  (axis_be3_tuser)
            );

            nvmc_p0_4ch_axis_top #(
                .QUEUE_DEPTH      (P0_QUEUE_DEPTH),
                .TUSER_W          (41),
                .LEGACY_INFO_MODE (P0_REQ_INFO_MODE)
            ) u_p0_cluster (
                .clk               (clk),
                .rst_n             (rst_n),
                .s_axis_be0_tdata (axis_be0_tdata),
                .s_axis_be0_tvalid (axis_be0_tvalid),
                .s_axis_be0_tready (axis_be0_tready),
                .s_axis_be0_tlast (axis_be0_tlast),
                .s_axis_be0_tuser  (axis_be0_tuser),
                .s_axis_be1_tdata (axis_be1_tdata),
                .s_axis_be1_tvalid (axis_be1_tvalid),
                .s_axis_be1_tready (axis_be1_tready),
                .s_axis_be1_tlast (axis_be1_tlast),
                .s_axis_be1_tuser  (axis_be1_tuser),
                .s_axis_be2_tdata (axis_be2_tdata),
                .s_axis_be2_tvalid (axis_be2_tvalid),
                .s_axis_be2_tready (axis_be2_tready),
                .s_axis_be2_tlast (axis_be2_tlast),
                .s_axis_be2_tuser  (axis_be2_tuser),
                .s_axis_be3_tdata (axis_be3_tdata),
                .s_axis_be3_tvalid (axis_be3_tvalid),
                .s_axis_be3_tready (axis_be3_tready),
                .s_axis_be3_tlast (axis_be3_tlast),
                .s_axis_be3_tuser  (axis_be3_tuser),
                .m_axi_awid       (p0_axi_awid),
                .m_axi_awaddr       (p0_axi_awaddr),
                .m_axi_awlen       (p0_axi_awlen),
                .m_axi_awsize       (p0_axi_awsize),
                .m_axi_awburst       (p0_axi_awburst),
                .m_axi_awlock       (p0_axi_awlock),
                .m_axi_awcache       (p0_axi_awcache),
                .m_axi_awprot       (p0_axi_awprot),
                .m_axi_awvalid       (p0_axi_awvalid),
                .m_axi_awready       (p0_axi_awready),
                .m_axi_wdata       (p0_axi_wdata),
                .m_axi_wstrb       (p0_axi_wstrb),
                .m_axi_wlast       (p0_axi_wlast),
                .m_axi_wvalid       (p0_axi_wvalid),
                .m_axi_wready       (p0_axi_wready),
                .m_axi_bid       (p0_axi_bid),
                .m_axi_bresp       (p0_axi_bresp),
                .m_axi_bvalid       (p0_axi_bvalid),
                .m_axi_bready       (p0_axi_bready),
                .intr_valid        (p0_intr_valid),
                .intr_vector       (p0_intr_vector),
                .intr_level        (p0_drbb_intr),
                .status_clr        (1'b0),
                .flush             (1'b0),
                .status_valid      (p0_status_valid),
                .status_code       (p0_status_code),
                .error             (p0_error)
            );

            nvmc_p0_axi_wr_to_legacy u_p0_wr (
                .clk           (clk),
                .rst_n         (rst_n),
                .s_axi_awid    (p0_axi_awid),
                .s_axi_awaddr  (p0_axi_awaddr),
                .s_axi_awlen   (p0_axi_awlen),
                .s_axi_awsize  (p0_axi_awsize),
                .s_axi_awburst (p0_axi_awburst),
                .s_axi_awvalid (p0_axi_awvalid),
                .s_axi_awready (p0_axi_awready),
                .s_axi_wdata   (p0_axi_wdata),
                .s_axi_wstrb   (p0_axi_wstrb),
                .s_axi_wlast   (p0_axi_wlast),
                .s_axi_wvalid  (p0_axi_wvalid),
                .s_axi_wready  (p0_axi_wready),
                .s_axi_bid     (p0_axi_bid),
                .s_axi_bresp   (p0_axi_bresp),
                .s_axi_bvalid  (p0_axi_bvalid),
                .s_axi_bready  (p0_axi_bready),
                .leg_req       (p0_amst_h_wr_req),
                .leg_ack       (h_wr_p0_gnt ? amst_h_wr_ack : 1'b0),
                .leg_intid     (p0_amst_h_wr_intid),
                .leg_addr      (p0_amst_h_wr_addr),
                .leg_user      (p0_amst_h_wr_user),
                .leg_size      (p0_amst_h_wr_size),
                .leg_data      (p0_amst_h_wr_data),
                .leg_bresp     (amst_h_wr_bresp),
                .leg_bretnid   (amst_h_wr_bretnid),
                .leg_bvalid    (amst_h_wr_bvalid),
                .leg_bready    (p0_amst_h_wr_bready)
            );
        end
    endgenerate

endmodule
