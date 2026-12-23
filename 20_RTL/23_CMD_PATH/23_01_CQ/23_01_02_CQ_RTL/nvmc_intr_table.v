`timescale 1ns/1ps


`include "pcie_cap_addr.vh"
module nvmc_intr_table #(
    parameter QUEUE_NUM     = 256,
    parameter QUEUE_NUM_LOG = 9
)(
    input                          clk,
    input                          rst_n,
    input      [127:0]             ctrl_rst_n_vec,

    input      [31:0]              ctrl_msi_intx_mask_vec[127:0],

    input                          phy_cq_dist,
    input      [6:0]               phy_cq_dist_ctrl,
    input      [QUEUE_NUM_LOG-1:0] phy_cq_dist_num,
    output                         phy_cq_dist_done,
    input                          phy_cq_dist_clear,
    input      [6:0]               phy_cq_dist_clear_ctrl,

    input                          mcu_intr_inf_rd,
    input      [6:0]               mcu_intr_inf_ctrl,
    input      [15:0]              mcu_intr_inf_vector,
    output reg                     mcu_intr_inf_rd_done,
    output reg [63:0]              intr_address,
    output reg [31:0]              intr_data,
    output reg [31:0]              intr_ctrl_inf,

    input                          pcie0_reg_wr,
    input      [31:0]              pcie0_reg_waddr,
    input      [31:0]              pcie0_reg_wdata,
    input                          pcie1_reg_wr,
    input      [31:0]              pcie1_reg_waddr,
    input      [31:0]              pcie1_reg_wdata,
    output                         msix_mask_wr,
    output     [6:0]               msix_mask_wr_ctrl,
    output     [QUEUE_NUM_LOG-1:0] msix_mask_wr_vec,
    output                         msix_mask_wr_data,

    output reg [127:0]             ctrl_msi_en_vec,
    output reg [64-1:0]            ctrl_msi_addr_vec[127:0],
    output reg [32-1:0]            ctrl_msi_data_vec[127:0],
    output reg [3-1:0]             ctrl_multi_msi_num_vec[127:0],
    output reg [127:0]             ctrl_msix_en_vec,
    output reg [127:0]             ctrl_msix_vec0_mask_vec,
    output reg [127:0]             ctrl_msix_funmask_vec,

    input                          pend_set_fifo_push,
    input      [QUEUE_NUM_LOG+6:0] pend_set_fifo_wdata,
    output                         pend_set_fifo_full,
    input                          pend_clear,
    input      [6:0]               pend_clear_ctrl,
    input      [QUEUE_NUM_LOG-1:0] pend_clear_vector,

    input                          msix_table_read,
    input      [6:0]               msix_table_ctrl,
    input      [QUEUE_NUM_LOG-1:0] msix_table_vector,
    output     [63:0]              msix_intr_addr,
    output     [31:0]              msix_intr_data,
    output                         msix_intr_mask,
    output reg                     msix_table_read_ack,

    input      [5:0]               axi_s_msix_arid,
    input      [7:0]               axi_s_msix_aruser,
    input      [31:0]              axi_s_msix_araddr,
    input      [6:0]               axi_s_msix_arlen,
    input      [2:0]               axi_s_msix_arsize,
    input      [1:0]               axi_s_msix_arburst,
    input                          axi_s_msix_arvalid,
    output                         axi_s_msix_arready,


    output     [5:0]               axi_s_msix_rid,
    output     [7:0]               axi_s_msix_ruser,
    output     [255:0]             axi_s_msix_rdata,
    output     [1:0]               axi_s_msix_rresp,
    output                         axi_s_msix_rlast,
    output                         axi_s_msix_rvalid,
    input                          axi_s_msix_rready,


    input      [5:0]               axi_s_msix_awid,
    input      [7:0]               axi_s_msix_awuser,
    input      [31:0]              axi_s_msix_awaddr,
    input      [6:0]               axi_s_msix_awlen,
    input      [2:0]               axi_s_msix_awsize,
    input      [1:0]               axi_s_msix_awburst,
    input                          axi_s_msix_awvalid,
    output                         axi_s_msix_awready,


    input      [5:0]               axi_s_msix_wid,
    input      [255:0]             axi_s_msix_wdata,
    input      [31:0]              axi_s_msix_wstrb,
    input                          axi_s_msix_wlast,
    input                          axi_s_msix_wvalid,
    output                         axi_s_msix_wready,


    output     [5:0]               axi_s_msix_bid,
    output     [7:0]               axi_s_msix_buser,
    output     [1:0]               axi_s_msix_bresp,
    output                         axi_s_msix_bvalid,
    input                          axi_s_msix_bready,

    input                          slp_i,
    input                          sd_i,
    input                          dslplv_i,
    input                          dft_scan_en_i,
    input                          dft_mbist_mode_i,
    input                          dft_scan_mode_i,
    input      [2:0]               uhd2prf_rtsel_i,
    input      [2:0]               uhd2prf_wtsel_i,
    input      [1:0]               uhd2prf_mtsel_i
);


    wire [QUEUE_NUM-1:0]       seg_en_vec;
    wire [6:0]                 seg_ctrl_vec[QUEUE_NUM-1:0];
    wire [QUEUE_NUM_LOG-1:0]   seg_vector_vec[QUEUE_NUM-1:0];

    wire                       seg256_0_en;
    wire [6:0]                 seg256_0_for_ctrl;
    wire                       seg128_0_en;
    wire [6:0]                 seg128_0_for_ctrl;
    wire                       seg128_1_en;
    wire [6:0]                 seg128_1_for_ctrl;
    wire                       seg64_0_en;
    wire [6:0]                 seg64_0_for_ctrl;

    wire [31:0]                axi2sram_maddr;
    wire                       axi2sram_mread;
    wire                       axi2sram_mwrite;
    wire [255:0]               axi2sram_mdata;
    wire [31:0]                axi2sram_mstrb;
    wire [7:0]                 axi2sram_muser;
    wire [255:0]               axi2sram_mrdata;
    wire [7:0]                 axi2sram_srsideband_nxt;
    reg  [7:0]                 axi2sram_srsideband;
    wire                       axi2sram_accept;


    wire                       mcu_intr_inf_rd_latch_nxt;
    reg                        mcu_intr_inf_rd_latch;
    wire                       mcu_intr_inf_rd_valid;
    wire                       mcu_intr_inf_rd_done_nxt;
    wire [63:0]                intr_address_nxt;
    wire [31:0]                intr_data_nxt;
    wire [31:0]                intr_ctrl_inf_nxt;
    wire                       mcu_msi_inf_rd_valid;
    wire                       mcu_msix_inf_rd_valid;
    reg                        mcu_msix_inf_rd_valid_d;
    wire                       mcu_msix_inf_rd_valid_d_nxt;
    reg                        mcu_msix_inf_rd_valid_dd;
    wire                       mcu_msix_inf_rd_valid_dd_nxt;
    wire [31:0]                msi_mask_vec;
    wire                       msi_mask;
    wire                       msix_mask_to_mcu;
    wire                       msix_flag;
    wire                       msix_mask_wr_rd_flag_nxt;
    reg                        msix_mask_wr_rd_flag;
    wire                       msix_mask_instant_nxt;
    reg                        msix_mask_instant;

    wire                       pcie_rw_flag_nxt;
    reg                        pcie_rw_flag;
    wire [31:0]                pcie_maddr;
    wire [8:0]                 pcie_mctrl;
    wire                       pcie_mport;
    wire                       pcie_mread;
    wire                       pcie_mwrite;
    wire [127:0]               pcie_mdata;
    wire [15:0]                pcie_mstrb;
    reg  [255:0]               pcie_mrdata;

    wire [31:0]                pcie_pending_base_addr;
    wire [32:0]                pcie_pending_addr;
    wire                       pcie_msix_table_sel;
    wire                       pcie_pending_sel;


    wire [31:0]                pcie_maddr_d_nxt;
    wire [6:0]                 pcie_mctrl_d_nxt;
    wire                       pcie_mread_d_nxt;
    wire                       pcie_mwrite_d_nxt;
    wire [127:0]               pcie_mdata_d_nxt;
    wire [15:0]                pcie_mstrb_d_nxt;
    wire                       pcie_pending_sel_d_nxt;
    wire [31:0]                pcie_maddr_dd_nxt;
    wire                       pcie_mread_dd_nxt;
    reg  [31:0]                pcie_maddr_d;
    reg  [6:0]                 pcie_mctrl_d;
    reg                        pcie_mread_d;
    reg                        pcie_mwrite_d;
    reg  [127:0]               pcie_mdata_d;
    reg  [15:0]                pcie_mstrb_d;
    reg                        pcie_pending_sel_d;
    reg  [31:0]                pcie_maddr_dd;
    reg                        pcie_mread_dd;

    wire [6:0]                 seg_write_ctrl;
    wire [QUEUE_NUM_LOG-1:0]   seg_write_vector;
    wire [QUEUE_NUM-1:0]       seg_wr_vec_nxt;
    wire [6:0]                 seg_read_ctrl;
    wire [QUEUE_NUM_LOG-1:0]   seg_read_vector;
    wire [QUEUE_NUM-1:0]       seg_rd_vec_nxt;

    reg  [QUEUE_NUM-1:0]       seg_wr_vec;
    reg  [QUEUE_NUM-1:0]       seg_rd_vec;
    wire                       seg_wr;
    wire                       seg_rd;

    wire [6:0]                 msix_table_ctrl_d_nxt;
    wire [QUEUE_NUM_LOG-1:0]   msix_table_vector_d_nxt;
    wire                       msix_table_read_d_nxt;

    reg  [6:0]                 msix_table_ctrl_d;
    reg  [QUEUE_NUM_LOG-1:0]   msix_table_vector_d;
    reg                        msix_table_read_d;

    wire [6:0]                 msix_table0_waddr;
    wire [127:0]               msix_table0_wdata;
    wire [15:0]                msix_table0_be;
    wire [127:0]               msix_table0_bit_en;
    wire                       msix_table0_wr;
    wire                       msix_table0_wr_n;
    wire [QUEUE_NUM_LOG-2:0]   msix_table1_waddr;
    wire [15:0]                msix_table1_be;
    wire [127:0]               msix_table1_bit_en;
    wire [127:0]               msix_table1_wdata;
    wire                       msix_table1_wr;
    wire                       msix_table1_wr_n;

    wire [6:0]                 msix_table0_raddr;
    wire [127:0]               msix_table0_rdata;
    wire                       msix_table0_rd;
    wire                       msix_table0_rd_n;
    wire                       msix_table0_rd_d_nxt;
    reg                        msix_table0_rd_d;

    wire [QUEUE_NUM_LOG-2:0]   msix_table1_raddr;
    wire [127:0]               msix_table1_rdata;
    wire                       msix_table1_rd;
    wire                       msix_table1_rd_n;
    wire                       msix_table1_rd_d_nxt;
    reg                        msix_table1_rd_d;
    reg                        msix_table1_rd_hit_d;
    wire                       msix_table1_rd_hit;

    wire [127:0]               msix_table_rdata;


    wire [127:0]               ctrl_msix_vec0_mask_vec_nxt;

    wire [QUEUE_NUM_LOG+7-1:0] pend_set_fifo_rdata;
    wire                       pend_set_fifo_empty;
    wire                       pend_set_fifo_pop;
    wire                       pend_set;
    wire [6:0]                 pend_set_ctrl;
    wire [QUEUE_NUM_LOG-1:0]   pend_set_vector;

    wire                       pend_table_wr;
    wire [6:0]                 pend_table_wr_ctrl;
    wire [QUEUE_NUM_LOG-1:0]   pend_table_wr_vec;
    wire [63:0]                pend_table_wr_be;
    wire                       pend_table_wr_data;
    wire                       pend_table_rd;
    wire [6:0]                 pend_table_rd_ctrl;
    wire [5:0]                 pend_table_rd_addr;
    wire [63:0]                pend_table_rd_data;

    wire [127:0]               port0_ctrl_reg_wr_vec;
    wire [127:0]               port1_ctrl_reg_wr_vec;

    wire [8:0]                 pcie1_reg_ctrl_id;
    genvar i;
    genvar j;
    assign pcie1_reg_ctrl_id = {1'b0,8'd64} + {2'b0,pcie1_reg_waddr[18:12]};
    generate
        for(i=0;i<128;i=i+1)begin:pcie_reg
            assign port0_ctrl_reg_wr_vec[i] = pcie0_reg_wr && pcie0_reg_waddr[18:12] == i[6:0];
            assign port1_ctrl_reg_wr_vec[i] = pcie1_reg_wr && pcie1_reg_ctrl_id[6:0] == i[6:0];

            wire        wr_vld  = port0_ctrl_reg_wr_vec[i] | port1_ctrl_reg_wr_vec[i];
            wire        wr_p1   = port1_ctrl_reg_wr_vec[i];
            wire [31:0] wr_addr = wr_p1 ? pcie1_reg_waddr : pcie0_reg_waddr;
            wire [31:0] wr_data = wr_p1 ? pcie1_reg_wdata : pcie0_reg_wdata;
            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    ctrl_msi_en_vec[i]  <= 1'b0;
                end else if(wr_vld && wr_addr[11:0] == `MSICAP_DW0)begin
                    ctrl_msi_en_vec[i] <= wr_data[16];
                end
            end
            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    ctrl_multi_msi_num_vec[i]  <= 3'd0;
                end else if(wr_vld && wr_addr[11:0] == `MSICAP_DW0)begin
                    ctrl_multi_msi_num_vec[i] <= wr_data[22:20];
                end
            end
            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    ctrl_msi_addr_vec[i][31:0]  <= 32'd0;
                end else if(wr_vld && wr_addr[11:0] == `MSICAP_DW1)begin
                    ctrl_msi_addr_vec[i][31:0] <= {wr_data[31:2],2'b0};
                end
            end
            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    ctrl_msi_addr_vec[i][63:32]  <= 32'd0;
                end else if(wr_vld && wr_addr[11:0] == `MSICAP_DW2)begin
                    ctrl_msi_addr_vec[i][63:32] <= wr_data;
                end
            end
            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    ctrl_msi_data_vec[i]  <= 32'd0;
                end else if(wr_vld && wr_addr[11:0] == `MSICAP_DW3)begin
                    ctrl_msi_data_vec[i] <= {16'd0,wr_data[15:0]};
                end
            end

            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    ctrl_msix_en_vec[i] <= 1'd0;
                end else if(wr_vld && wr_addr[11:0] == `MSIXCAP_DW0)begin
                    ctrl_msix_en_vec[i] <= wr_data[31];
                end
            end
            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    ctrl_msix_funmask_vec[i] <= 1'd0;
                end else if(wr_vld && wr_addr[11:0] == `MSIXCAP_DW0)begin
                    ctrl_msix_funmask_vec[i] <= wr_data[30];
                end
            end
        end
     endgenerate


    assign pcie_mwrite            = axi2sram_mwrite && ~pcie_rw_flag;
    assign pcie_mread             = axi2sram_mread && ~pcie_rw_flag && (pcie_pending_sel || ~msix_table_read);
    assign pcie_maddr             = axi2sram_maddr;
    assign pcie_mport             = axi2sram_muser[7];
    assign pcie_mctrl             = pcie_mport ? {1'b0,8'd64} + {2'b0,axi2sram_muser[6:0]} : {2'b0,axi2sram_muser[6:0]};
    assign pcie_mdata             = axi2sram_maddr[4] ? axi2sram_mdata[255:128] : axi2sram_mdata[127:0];
    assign pcie_mstrb             = axi2sram_maddr[4] ? axi2sram_mstrb[31:16] : axi2sram_mstrb[15:0];
    assign pcie_pending_base_addr = 32'h5000;
    assign pcie_msix_table_sel    = pcie_maddr[14:12] < pcie_pending_base_addr[14:12];
    assign pcie_pending_sel       = ~pcie_msix_table_sel;
    assign pcie_rw_flag_nxt         = axi2sram_accept ? 1'b0 :
                                      ~pcie_rw_flag && (axi2sram_mwrite || (axi2sram_mread && (pcie_pending_sel || ~msix_table_read))) ? 1'b1 : pcie_rw_flag;

    assign pcie_maddr_d_nxt       = (pcie_mwrite || pcie_mread) ? pcie_maddr : pcie_maddr_d;
    assign pcie_mctrl_d_nxt       = (pcie_mwrite || pcie_mread) ? pcie_mctrl[6:0] : pcie_mctrl_d;
    assign pcie_mdata_d_nxt       = pcie_mwrite ? pcie_mdata : pcie_mdata_d;
    assign pcie_mstrb_d_nxt       = pcie_mwrite ? pcie_mstrb : pcie_mstrb_d;
    assign pcie_mwrite_d_nxt      = pcie_mwrite;
    assign pcie_mread_d_nxt       = pcie_mread;
    assign pcie_pending_sel_d_nxt = pcie_pending_sel;
    assign pcie_mread_dd_nxt      = pcie_mread_d && ~pcie_pending_sel_d;
    assign pcie_maddr_dd_nxt      = pcie_mread_d && ~pcie_pending_sel_d ? pcie_maddr_d : pcie_maddr_dd;

    assign axi2sram_mrdata         = pcie_mrdata;
    assign axi2sram_accept         = pcie_mwrite_d || (pcie_mread && pcie_pending_sel) || (pcie_mread_d && ~pcie_pending_sel_d);
    assign axi2sram_srsideband_nxt = pcie_mwrite || pcie_mread ? axi2sram_muser : axi2sram_srsideband;


    assign mcu_intr_inf_rd_latch_nxt    = mcu_intr_inf_rd ? 1'b1 : mcu_intr_inf_rd_valid ? 1'b0 : mcu_intr_inf_rd_latch;
    assign mcu_intr_inf_rd_valid        = mcu_intr_inf_rd_latch && (~(pcie_mread && pcie_msix_table_sel) && ~msix_table_read);
    assign mcu_msi_inf_rd_valid         = mcu_intr_inf_rd_valid && ctrl_msi_en_vec[mcu_intr_inf_ctrl];
    assign mcu_msix_inf_rd_valid        = mcu_intr_inf_rd_valid && ctrl_msix_en_vec[mcu_intr_inf_ctrl];
    assign mcu_msix_inf_rd_valid_d_nxt  = mcu_msix_inf_rd_valid;
    assign mcu_msix_inf_rd_valid_dd_nxt = mcu_msix_inf_rd_valid_d;
    assign mcu_intr_inf_rd_done_nxt     = mcu_intr_inf_rd ? 1'b0 :
                                          mcu_msix_inf_rd_valid_dd || mcu_msi_inf_rd_valid ? 1'b1 : mcu_intr_inf_rd_done;

    assign intr_address_nxt = mcu_msi_inf_rd_valid ? ctrl_msi_addr_vec[mcu_intr_inf_ctrl] :
                              mcu_msix_inf_rd_valid_dd ? msix_table_rdata[63:0] : intr_address;

    assign intr_data_nxt    = mcu_msi_inf_rd_valid ? ctrl_msi_data_vec[mcu_intr_inf_ctrl] :
                              mcu_msix_inf_rd_valid_dd ? msix_table_rdata[95:64] : intr_data;

    assign msi_mask_vec = mcu_msi_inf_rd_valid ? ctrl_msi_intx_mask_vec[mcu_intr_inf_ctrl] : 32'd0;
    assign msi_mask     = msi_mask_vec[mcu_intr_inf_vector];
    assign msix_flag    = ctrl_msix_en_vec[mcu_intr_inf_ctrl];

    assign msix_mask_to_mcu = msix_mask_wr_rd_flag ? msix_mask_instant : msix_table_rdata[96];
    assign intr_ctrl_inf_nxt= mcu_msi_inf_rd_valid ? {27'd0,msix_flag,ctrl_multi_msi_num_vec[mcu_intr_inf_ctrl],msi_mask} :
                              mcu_msix_inf_rd_valid_dd ? {27'd0,msix_flag,2'b0,ctrl_msix_funmask_vec[mcu_intr_inf_ctrl],msix_mask_to_mcu} : intr_ctrl_inf;

    assign msix_mask_wr_rd_flag_nxt = mcu_msix_inf_rd_valid_dd ? 1'b0 : mcu_msix_inf_rd_valid_d &&
                                     ((msix_table0_rd && msix_table0_rd == msix_table0_wr && msix_table0_raddr == msix_table0_waddr && msix_table0_be[12]) ||
                                      (msix_table1_rd && msix_table1_rd == msix_table1_wr && msix_table1_raddr == msix_table1_waddr && msix_table1_be[12])) ? 1'b1 :
                                       msix_mask_wr_rd_flag;
    assign msix_mask_instant_nxt = msix_mask_wr_rd_flag_nxt ? (msix_table0_wr ? msix_table0_wdata[96] : msix_table1_wdata[96]) : 1'b0;


    assign msix_table_ctrl_d_nxt   = msix_table_read ? msix_table_ctrl : mcu_msix_inf_rd_valid ? mcu_intr_inf_ctrl : msix_table_ctrl_d;
    assign msix_table_vector_d_nxt = msix_table_read ? msix_table_vector :mcu_msix_inf_rd_valid ? mcu_intr_inf_vector[QUEUE_NUM_LOG-1:0] : msix_table_vector_d;
    assign msix_table_read_d_nxt   = msix_table_read || mcu_msix_inf_rd_valid;

    assign seg_write_ctrl   = pcie_mctrl[6:0];
    assign seg_write_vector = pcie_maddr[4+:QUEUE_NUM_LOG];
    assign seg_read_ctrl    = msix_table_read ? msix_table_ctrl : pcie_mread && pcie_msix_table_sel ? pcie_mctrl[6:0] : mcu_intr_inf_ctrl;
    assign seg_read_vector  = msix_table_read ? msix_table_vector : pcie_mread && pcie_msix_table_sel ? pcie_maddr[4+:QUEUE_NUM_LOG] : mcu_intr_inf_vector[QUEUE_NUM_LOG-1:0];

    assign seg_wr = pcie_mwrite && ~pcie_pending_sel;
    assign seg_rd = msix_table_read || (pcie_mread && ~pcie_pending_sel) || mcu_msix_inf_rd_valid;
    generate
        for(i=0;i<QUEUE_NUM;i=i+1)begin:msix_table_wr_rd
            assign seg_wr_vec_nxt[i] = seg_en_vec[i] && seg_wr &&
                                       (seg_write_ctrl == seg_ctrl_vec[i]) && (seg_write_vector == seg_vector_vec[i]);
            assign seg_rd_vec_nxt[i] = seg_en_vec[i] && seg_rd &&
                                       (seg_read_ctrl == seg_ctrl_vec[i]) && (seg_read_vector[QUEUE_NUM_LOG-1:0] == seg_vector_vec[i]);
            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    seg_wr_vec[i]    <= 1'b0;
                    seg_rd_vec[i]    <= 1'b0;
                end else begin
                    seg_wr_vec[i]    <= seg_wr_vec_nxt[i];
                    seg_rd_vec[i]    <= seg_rd_vec_nxt[i];
                end
            end
        end
    endgenerate

    assign msix_table0_waddr = pcie_mctrl_d;
    assign msix_table0_wdata = pcie_mdata_d;
    assign msix_table0_be    = pcie_mstrb_d;
    assign msix_table0_wr    = pcie_mwrite_d && pcie_maddr_d[4+:QUEUE_NUM_LOG] == {QUEUE_NUM_LOG{1'b0}};
    assign msix_table0_wr_n  = ~msix_table0_wr;
    assign msix_table1_waddr = encode(msix_table1_wr,seg_wr_vec);
    assign msix_table1_wdata = pcie_mdata_d;
    assign msix_table1_be    = pcie_mstrb_d;
    assign msix_table1_wr    = pcie_mwrite_d && pcie_maddr_d[4+:QUEUE_NUM_LOG] != {QUEUE_NUM_LOG{1'b0}} && (|seg_wr_vec);
    assign msix_table1_wr_n  = ~msix_table1_wr;
    assign msix_table0_raddr = msix_table_read_d ? msix_table_ctrl_d : pcie_mctrl_d;
    assign msix_table0_rd       = (msix_table_read_d && msix_table_vector_d == {QUEUE_NUM_LOG{1'b0}}) ||
                                  (pcie_mread_d && ~pcie_pending_sel_d && pcie_maddr_d[4+:QUEUE_NUM_LOG] == {QUEUE_NUM_LOG{1'b0}});
    assign msix_table0_rd_n     = ~msix_table0_rd;
    assign msix_table0_rd_d_nxt = msix_table0_rd;
    assign msix_table1_raddr    = encode(msix_table1_rd,seg_rd_vec);
    assign msix_table1_rd       = (msix_table_read_d && msix_table_vector_d != {QUEUE_NUM_LOG{1'b0}}) ||
                                  (pcie_mread_d && ~pcie_pending_sel_d && pcie_maddr_d[4+:QUEUE_NUM_LOG] != {QUEUE_NUM_LOG{1'b0}});
    assign msix_table1_rd_n     = ~msix_table1_rd;
    assign msix_table1_rd_d_nxt = msix_table1_rd;
    assign msix_table1_rd_hit   = msix_table1_rd && (|seg_rd_vec);
    assign msix_table1_rd_hit_d_nxt = msix_table1_rd_hit;
    assign msix_table_rdata     = ({128{msix_table0_rd_d}} & msix_table0_rdata) |
                                  ({128{msix_table1_rd_d & msix_table1_rd_hit_d}} & msix_table1_rdata);
    assign msix_intr_addr       = msix_table_rdata[63:0];
    assign msix_intr_data       = msix_table_rdata[64+:32];
    assign msix_intr_mask       = msix_table_rdata[96];
    assign msix_table_read_ack  = (msix_table0_rd_d || msix_table1_rd_d) && ~pcie_mread_dd && ~mcu_msix_inf_rd_valid_dd;


    assign msix_mask_wr = (msix_table0_wr && msix_table0_be[12] ) ||
                          (msix_table1_wr && msix_table1_be[12] ) ;
    assign msix_mask_wr_ctrl = pcie_mctrl_d;
    assign msix_mask_wr_vec  = pcie_maddr_d[QUEUE_NUM_LOG+4-1:4];
    assign msix_mask_wr_data = pcie_mdata_d[96];

    generate
        for(i=0;i<128;i=i+1)begin:ctrl_vec0_mask_set
            assign ctrl_msix_vec0_mask_vec_nxt[i] = msix_mask_wr && msix_mask_wr_ctrl == i[6:0] && ~|msix_mask_wr_vec ?
                                                    msix_mask_wr_data : ctrl_msix_vec0_mask_vec[i];
            always@(posedge clk or negedge rst_n)begin
                if(~rst_n)begin
                    ctrl_msix_vec0_mask_vec[i] <= 1'b0;
                end else begin
                    ctrl_msix_vec0_mask_vec[i] <= ctrl_msix_vec0_mask_vec_nxt[i];
                end
            end
        end
    endgenerate


    assign pend_set          = ~pend_set_fifo_empty && ~pend_clear;
    assign pend_set_ctrl     = pend_set_fifo_rdata[QUEUE_NUM_LOG+:7];
    assign pend_set_vector   = pend_set_fifo_rdata[QUEUE_NUM_LOG-1:0];
    assign pend_set_fifo_pop = pend_set;

    assign pend_table_wr      = (pend_clear || pend_set);
    assign pend_table_wr_ctrl = pend_clear ? pend_clear_ctrl : pend_set_ctrl;
    assign pend_table_wr_vec  = pend_clear ? pend_clear_vector :pend_set_vector;
    assign pend_table_wr_be   = 64'b1 << pend_table_wr_vec[5:0];
    assign pend_table_wr_data = pend_clear ? 1'b0 : 1'b1;

    assign pcie_pending_addr  = {1'b0,pcie_maddr} - {1'b0,pcie_pending_base_addr};
    assign pend_table_rd      = (pcie_mread && pcie_pending_sel);
    assign pend_table_rd_ctrl = pcie_mctrl[6:0];
    assign pend_table_rd_addr = pcie_pending_addr[5:0];


    wire [7:0]  pend_lane_shift = {6'd0, pcie_maddr_d[4:3]} * 8'd64;
    wire [7:0]  msix_lane_shift = {7'd0, pcie_maddr_dd[4]} * 8'd128;
    always@(*)begin
        pcie_mrdata = 256'd0;
        if(pcie_mread_d)begin
            pcie_mrdata = {192'd0, pend_table_rd_data} << pend_lane_shift;
        end else if (pcie_mread_dd)begin
            pcie_mrdata = {128'd0, msix_table_rdata} << msix_lane_shift;
        end
    end

    always@(posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            pcie_rw_flag        <= 1'b0;
            pcie_mread_d        <= 1'b0;
            pcie_mread_dd       <= 1'b0;
            pcie_mwrite_d       <= 1'b0;
            msix_table_read_d   <= 1'b0;
            msix_table0_rd_d    <= 1'b0;
            msix_table1_rd_d    <= 1'b0;
            pcie_pending_sel_d  <= 1'b0;
        end else begin
            pcie_rw_flag        <= pcie_rw_flag_nxt;
            pcie_mread_d        <= pcie_mread_d_nxt;
            pcie_mread_dd       <= pcie_mread_dd_nxt;
            pcie_mwrite_d       <= pcie_mwrite_d_nxt;
            msix_table_read_d   <= msix_table_read_d_nxt;
            msix_table0_rd_d    <= msix_table0_rd_d_nxt;
            msix_table1_rd_d    <= msix_table1_rd_d_nxt;
            msix_table1_rd_hit_d <= msix_table1_rd_hit_d_nxt;
            pcie_pending_sel_d  <= pcie_pending_sel_d_nxt;
        end
    end
    always@(posedge clk)begin
        pcie_maddr_d                <= pcie_maddr_d_nxt;
        pcie_mctrl_d                <= pcie_mctrl_d_nxt;
        pcie_mdata_d                <= pcie_mdata_d_nxt;
        pcie_mstrb_d                <= pcie_mstrb_d_nxt;
        pcie_maddr_dd               <= pcie_maddr_dd_nxt;
        msix_table_ctrl_d           <= msix_table_ctrl_d_nxt;
        msix_table_vector_d         <= msix_table_vector_d_nxt;
        axi2sram_srsideband         <= axi2sram_srsideband_nxt;
    end

    always@(posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            mcu_intr_inf_rd_latch       <= 1'b0;
            mcu_intr_inf_rd_done        <= 1'b0;
            intr_address                <= 64'd0;
            intr_data                   <= 32'd0;
            intr_ctrl_inf               <= 32'd0;
            mcu_msix_inf_rd_valid_d     <= 1'b0;
            mcu_msix_inf_rd_valid_dd    <= 1'b0;
            msix_mask_wr_rd_flag        <= 1'b0;
            msix_mask_instant           <= 1'b0;
        end else begin
            mcu_intr_inf_rd_latch       <= mcu_intr_inf_rd_latch_nxt;
            mcu_intr_inf_rd_done        <= mcu_intr_inf_rd_done_nxt;
            intr_address                <= intr_address_nxt;
            intr_data                   <= intr_data_nxt;
            intr_ctrl_inf               <= intr_ctrl_inf_nxt;
            mcu_msix_inf_rd_valid_d     <= mcu_msix_inf_rd_valid_d_nxt;
            mcu_msix_inf_rd_valid_dd    <= mcu_msix_inf_rd_valid_dd_nxt;
            msix_mask_wr_rd_flag        <= msix_mask_wr_rd_flag_nxt;
            msix_mask_instant           <= msix_mask_instant_nxt;
        end
    end

    cq_rb #(
        .QUEUE_NUM     (QUEUE_NUM    ),
        .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
    ) cq_rb_inst (
        .clk                    (clk                   ),
        .rst_n                  (rst_n                 ),

        .phy_cq_dist            (phy_cq_dist           ),
        .phy_cq_dist_ctrl       (phy_cq_dist_ctrl      ),
        .phy_cq_dist_num        (phy_cq_dist_num       ),
        .phy_cq_dist_done       (phy_cq_dist_done      ),
        .phy_cq_dist_clear      (phy_cq_dist_clear     ),
        .phy_cq_dist_clear_ctrl (phy_cq_dist_clear_ctrl),

        .seg_en_vec             (seg_en_vec            ),
        .seg_ctrl_vec           (seg_ctrl_vec          ),
        .seg_vector_vec         (seg_vector_vec        ),

        .seg256_0_en            (seg256_0_en           ),
        .seg256_0_for_ctrl      (seg256_0_for_ctrl     ),
        .seg128_0_en            (seg128_0_en           ),
        .seg128_0_for_ctrl      (seg128_0_for_ctrl     ),
        .seg128_1_en            (seg128_1_en           ),
        .seg128_1_for_ctrl      (seg128_1_for_ctrl     ),
        .seg64_0_en             (seg64_0_en            ),
        .seg64_0_for_ctrl       (seg64_0_for_ctrl      )

    );

    axi2sram_bridge #(
        .AXI_ID_W    (6  ),
        .AXI_ADDR_W  (32 ),
        .AXI_LEN_W   (7  ),
        .AXI_DATA_W  (256),
        .AXI_USER_W  (8  ),
        .AXI_WUSER_W (8  ),
        .AXI_RUSER_W (8  )
    ) axi_s_pcie (
        .aclk       (clk                ),
        .aresetn    (rst_n              ),
        .gclken     (1'b1               ),

        .awid       (axi_s_msix_awid    ),
        .awaddr     (axi_s_msix_awaddr  ),
        .awlen      (axi_s_msix_awlen   ),
        .awsize     (axi_s_msix_awsize  ),
        .awburst    (axi_s_msix_awburst ),
        .awlock     (1'b0               ),
        .awcache    (4'd0               ),
        .awprot     (3'd0               ),
        .wlast      (axi_s_msix_wlast   ),
        .awvalid    (axi_s_msix_awvalid ),
        .awuser     (axi_s_msix_awuser  ),
        .awready    (axi_s_msix_awready ),

        .wid        (axi_s_msix_wid     ),
        .wdata      (axi_s_msix_wdata   ),
        .wstrb      (axi_s_msix_wstrb   ),
        .wvalid     (axi_s_msix_wvalid  ),
        .wuser      (8'd0               ),
        .wready     (axi_s_msix_wready  ),

        .bid        (axi_s_msix_bid     ),
        .bresp      (axi_s_msix_bresp   ),
        .bvalid     (axi_s_msix_bvalid  ),
        .bready     (axi_s_msix_bready  ),
        .buser      (axi_s_msix_buser   ),

        .arid       (axi_s_msix_arid    ),
        .araddr     (axi_s_msix_araddr  ),
        .arlen      (axi_s_msix_arlen   ),
        .arsize     (axi_s_msix_arsize  ),
        .arburst    (axi_s_msix_arburst ),
        .arlock     (1'b0               ),
        .arcache    (4'b0               ),
        .arprot     (3'b0               ),
        .arvalid    (axi_s_msix_arvalid ),
        .aruser     (axi_s_msix_aruser  ),
        .arready    (axi_s_msix_arready ),

        .rid        (axi_s_msix_rid     ),
        .rdata      (axi_s_msix_rdata   ),
        .rresp      (axi_s_msix_rresp   ),
        .rlast      (axi_s_msix_rlast   ),
        .rvalid     (axi_s_msix_rvalid  ),
        .rready     (axi_s_msix_rready  ),
        .ruser      (axi_s_msix_ruser   ),

        .maddr      (axi2sram_maddr     ),
        .mread      (axi2sram_mread     ),
        .mwrite     (axi2sram_mwrite    ),
        .msize      (),
        .mburst     (),
        .mlen       (),
        .mlast      (),
        .mdata      (axi2sram_mdata     ),
        .mwstrb     (axi2sram_mstrb     ),
        .masideband (axi2sram_muser     ),
        .mwsideband (),
        .saccept    (axi2sram_accept    ),
        .svalid     (1'b0               ),
        .sresp      (2'b00              ),
        .sdata      (axi2sram_mrdata    ),
        .srsideband (axi2sram_srsideband),
        .mready     ()
    );

    assign msix_table0_bit_en = {{8{~msix_table0_be[15]}},{8{~msix_table0_be[14]}},{8{~msix_table0_be[13]}},{8{~msix_table0_be[12]}},{8{~msix_table0_be[11]}},
                                 {8{~msix_table0_be[10]}},{8{~msix_table0_be[9]}},{8{~msix_table0_be[8]}},{8{~msix_table0_be[7]}},{8{~msix_table0_be[6]}},
                                 {8{~msix_table0_be[5]}},{8{~msix_table0_be[4]}},{8{~msix_table0_be[3]}},{8{~msix_table0_be[2]}},{8{~msix_table0_be[1]}},
                                 {8{~msix_table0_be[0]}}};

    nvmc_1tpram_b_128x128_wrapper msix_table0(
        .bw_n_i           (msix_table0_bit_en),
        .clk_i            (clk               ),

        .ab_i             (msix_table0_raddr ),
        .ren_i            (msix_table0_rd_n  ),
        .q_o              (msix_table0_rdata ),

        .aa_i             (msix_table0_waddr ),
        .wen_i            (msix_table0_wr_n  ),
        .d_i              (msix_table0_wdata ),
        .slp_i            (slp_i             ),
        .sd_i             (sd_i              ),
        .dslplv_i         (dslplv_i          ),
        .dft_scan_en_i    (dft_scan_en_i     ),
        .dft_mbist_mode_i (dft_mbist_mode_i  ),
        .dft_scan_mode_i  (dft_scan_mode_i   ),
        .uhd2prf_rtsel_i  (uhd2prf_rtsel_i   ),
        .uhd2prf_wtsel_i  (uhd2prf_wtsel_i   ),
        .uhd2prf_mtsel_i  (uhd2prf_mtsel_i   )
    );

    assign msix_table1_bit_en = {{8{~msix_table1_be[15]}},{8{~msix_table1_be[14]}},{8{~msix_table1_be[13]}},{8{~msix_table1_be[12]}},{8{~msix_table1_be[11]}},
                                 {8{~msix_table1_be[10]}},{8{~msix_table1_be[9]}},{8{~msix_table1_be[8]}},{8{~msix_table1_be[7]}},{8{~msix_table1_be[6]}},
                                 {8{~msix_table1_be[5]}},{8{~msix_table1_be[4]}},{8{~msix_table1_be[3]}},{8{~msix_table1_be[2]}},{8{~msix_table1_be[1]}},
                                 {8{~msix_table1_be[0]}}};

    nvmc_1tpram_b_256x128_wrapper msix_table1(
        .bw_n_i           (msix_table1_bit_en),
        .clk_i            (clk               ),

        .ab_i             (msix_table1_raddr ),
        .ren_i            (msix_table1_rd_n  ),
        .q_o              (msix_table1_rdata ),

        .aa_i             (msix_table1_waddr ),
        .wen_i            (msix_table1_wr_n  ),
        .d_i              (msix_table1_wdata ),
        .slp_i            (slp_i             ),
        .sd_i             (sd_i              ),
        .dslplv_i         (dslplv_i          ),
        .dft_scan_en_i    (dft_scan_en_i     ),
        .dft_mbist_mode_i (dft_mbist_mode_i  ),
        .dft_scan_mode_i  (dft_scan_mode_i   ),
        .uhd2prf_rtsel_i  (uhd2prf_rtsel_i   ),
        .uhd2prf_wtsel_i  (uhd2prf_wtsel_i   ),
        .uhd2prf_mtsel_i  (uhd2prf_mtsel_i   )
    );
    intr_pending_table #(
        .QUEUE_NUM     (QUEUE_NUM    ),
        .QUEUE_NUM_LOG (QUEUE_NUM_LOG)
     ) pend_table_inst (
        .clk                (clk               ),
        .rst_n              (rst_n             ),
        .ctrl_rst_n_vec     (ctrl_rst_n_vec    ),
        .seg256_0_en        (seg256_0_en       ),
        .seg256_0_for_ctrl  (seg256_0_for_ctrl ),
        .seg128_0_en        (seg128_0_en       ),
        .seg128_0_for_ctrl  (seg128_0_for_ctrl ),
        .seg128_1_en        (seg128_1_en       ),
        .seg128_1_for_ctrl  (seg128_1_for_ctrl ),
        .seg64_0_en         (seg64_0_en        ),
        .seg64_0_for_ctrl   (seg64_0_for_ctrl  ),

        .pend_table_wr      (pend_table_wr     ),
        .pend_table_wr_ctrl (pend_table_wr_ctrl),
        .pend_table_wr_vec  (pend_table_wr_vec ),
        .pend_table_wr_be   (pend_table_wr_be  ),
        .pend_table_wr_data (pend_table_wr_data),

        .pend_table_rd      (pend_table_rd     ),
        .pend_table_rd_ctrl (pend_table_rd_ctrl),
        .pend_table_rd_addr (pend_table_rd_addr),
        .pend_table_rd_data (pend_table_rd_data)
    );
    nvmc_sync_fifo #(
        .WIDTH    (QUEUE_NUM_LOG+7),
        .DEPTH    (2              ),
        .DEPTHLOG (1              )
    )pend_set_fifo_inst(
        .clk      (clk                ),
        .rst_n    (rst_n              ),
        .data_in  (pend_set_fifo_wdata),
        .data_out (pend_set_fifo_rdata),
        .full     (pend_set_fifo_full ),
        .empty    (pend_set_fifo_empty),
        .avail    (),
        .flush    (1'b0               ),
        .push     (pend_set_fifo_push ),
        .pop      (pend_set_fifo_pop  )
    );
    function [QUEUE_NUM_LOG-2:0] encode(
        input                 encode_en,
        input [QUEUE_NUM-1:0] encode_in
    );
        integer  index;
        reg [QUEUE_NUM_LOG-2:0] result;
        result = {QUEUE_NUM_LOG-1{1'b0}};
        if(encode_en)begin
            for(index=0;index<QUEUE_NUM;index=index+1)begin
                if(encode_in[index[QUEUE_NUM_LOG-2:0]])begin
                    result = index[QUEUE_NUM_LOG-2:0];
                end
            end
        end else begin
                result = {QUEUE_NUM_LOG-1{1'b0}};
        end
        encode = result;
    endfunction

endmodule
