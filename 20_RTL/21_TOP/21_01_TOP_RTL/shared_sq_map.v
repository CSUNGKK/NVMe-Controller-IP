module shared_sq_map (
    clk,
    rst_n,
    ctrl_rst_n_vec,
    reg_write,
    reg_read,
    reg_addr,
    reg_ctrlid,
    reg_write_data,
    reg_write_ben,
    reg_read_data,
    reg_busy,

    mcu_reg_write,
    mcu_reg_addr,
    mcu_reg_write_data,
    mcu_reg_write_ben,

    admin_sq_en_vec,
    admin_sq_size_vec,
    phy_sq_en_vec,
    phy_sq_size_vec,
    host_sq_list_sel,
    host_sq_start_0_vec,
    host_sq_start_1_vec,

    admin_sq_head_ptr_vec,
    phy_sq_head_ptr_vec,


    admin_sq_tdbl_wr_vec,
    admin_sq_tail_ptr_vec,
    phy_sq_tdbl_wr_vec,
    phy_sq_tail_ptr_vec,
    phy_sq_hostid_vec,

    inv_db_head_ptr,
    inv_db_tail_ptr,
    inv_db_host_qid,
    inv_db_ctrl_id,
    inv_db_err_type,
    inv_db_update,

    slp_i,
    sd_i,
    dslplv_i,
    dft_scan_en_i,
    dft_mbist_mode_i,
    dft_scan_mode_i,
    uhd2prf_rtsel_i,
    uhd2prf_wtsel_i,
    uhd2prf_mtsel_i
);

input          clk;
input          rst_n;
input  [127:0] ctrl_rst_n_vec;

input          reg_write;
input          reg_read;
input  [31:0]  reg_addr;
input  [6:0]   reg_ctrlid;
input  [31:0]  reg_write_data;
input  [3:0]   reg_write_ben;
output [31:0]  reg_read_data;
output         reg_busy;

input          mcu_reg_write;
input  [31:0]  mcu_reg_addr;
input  [31:0]  mcu_reg_write_data;
input  [3:0]   mcu_reg_write_ben;

input  [127:0] admin_sq_en_vec;
input  [15:0]  admin_sq_size_vec[127:0];
input  [255:0] phy_sq_en_vec;
input  [15:0]  phy_sq_size_vec[255:0];
input          host_sq_list_sel;
input  [7:0]   host_sq_start_0_vec[127:0];
input  [7:0]   host_sq_start_1_vec[127:0];

input  [15:0]  admin_sq_head_ptr_vec[127:0];
input  [15:0]  phy_sq_head_ptr_vec[255:0];

output [127:0] admin_sq_tdbl_wr_vec;
output [15:0]  admin_sq_tail_ptr_vec[127:0];
output [255:0] phy_sq_tdbl_wr_vec;
output [15:0]  phy_sq_tail_ptr_vec[255:0];
output [15:0]  phy_sq_hostid_vec[255:0];

output [15:0]  inv_db_head_ptr;
output [15:0]  inv_db_tail_ptr;
output [8:0]   inv_db_host_qid;
output [6:0]   inv_db_ctrl_id;
output         inv_db_err_type;
output         inv_db_update;

input          slp_i;
input          sd_i;
input          dslplv_i;
input          dft_scan_en_i;
input          dft_mbist_mode_i;
input          dft_scan_mode_i;
input  [2:0]   uhd2prf_rtsel_i;
input  [2:0]   uhd2prf_wtsel_i;
input  [1:0]   uhd2prf_mtsel_i;


wire [127:0] equal_admin_sq_tail_ptr_wr_vec;
wire [127:0] inv_admin_sq_wr_vec;
wire         inv_admin_sq_wr;
reg  [127:0] inv_admin_sq_tail_ptr_wr_vec;
reg          inv_admin_sq_tail_ptr_wr;
wire [127:0] admin_sq_tdbl_wr_nxt_vec;
reg  [127:0] admin_sq_tdbl_wr_vec;
reg  [15:0]  admin_sq_tail_ptr_tmp[127:0];
wire [15:0]  admin_sq_tdbl_ptr_tmp_nxt_vec[127:0];

wire         phy_sq_tdbl_wr;
reg          phy_sq_tdbl_wr_d1;
reg          phy_sq_tdbl_wr_d2;

wire         phy_sq_tdbl_rd;
reg          phy_sq_tdbl_rd_d1;
reg          phy_sq_tdbl_rd_d2;
reg          phy_sq_tdbl_rd_d3;

reg  [15:0]  reg_write_sqtp_d1;
reg  [15:0]  reg_write_sqtp_d2;
reg  [8:0]   reg_write_sqid_d1;
reg  [8:0]   reg_write_sqid_d2;
reg  [6:0]   reg_write_ctrl_d1;
reg  [6:0]   reg_write_ctrl_d2;

wire [7:0]   host_sq_start_sel;

wire [14:0]  cur_host_sq_id;
reg  [15:0]  cur_host_sq_id_d1;
reg  [15:0]  cur_host_sq_id_d2;
wire [16:0]  next_host_sq_list_addr;
reg  [15:0]  host_sq_list_addr;


wire         host_sq_sram_list0_wr;
wire [31:0]  host_sq_sram_list0_waddr;
reg  [31:0]  host_sq_sram_list0_wdata;
wire [31:0]  host_sq_sram_list0_wbe;
wire         host_sq_sram_list0_rd;
wire [5:0]   host_sq_sram_list0_raddr;
wire [31:0]  host_sq_sram_list0_rdata;

wire         host_sq_sram_list1_wr;
wire [31:0]  host_sq_sram_list1_waddr;
reg  [31:0]  host_sq_sram_list1_wdata;
wire [31:0]  host_sq_sram_list1_wbe;
wire         host_sq_sram_list1_rd;
wire [5:0]   host_sq_sram_list1_raddr;
wire [31:0]  host_sq_sram_list1_rdata;

wire [31:0]  host_sq_sram_list_rdata;

wire [5:0]   host_sq_sram_list_raddr_d_nxt;
reg  [5:0]   host_sq_sram_list_raddr_d;
wire         host_sq_list_sel_d_nxt;
reg          host_sq_list_sel_d;
wire         host_sq_list_sel_dd_nxt;
reg          host_sq_list_sel_dd;

wire [255:0] phy_sq_sel_vec;
wire [255:0] admin_sq_sel_vec;
wire [255:0] inv_phy_sq_wr_vec;
reg          inv_phy_sq_wr;
wire [255:0] equal_phy_sq_tail_ptr_wr_vec;
reg  [255:0] inv_phy_sq_tail_ptr_wr_vec;
reg          inv_phy_sq_tail_ptr_wr;
wire [255:0] phy_sq_tdbl_wr_nxt_vec;
reg  [255:0] phy_sq_tdbl_wr_vec;
wire [15:0]  phy_sq_tail_ptr_tmp_nxt_vec[255:0];
reg  [15:0]  phy_sq_tail_ptr_tmp_vec[255:0];
wire [15:0]  phy_sq_hostid_nxt_vec[255:0];
reg  [15:0]  phy_sq_hostid_vec[255:0];

wire  [7:0]   phy_sq_id;

assign host_sq_sram_list0_wr    = mcu_reg_write && mcu_reg_addr >= 32'hA904 && mcu_reg_addr < 32'hB904;
assign host_sq_sram_list0_waddr = mcu_reg_addr - 32'hA904;
assign host_sq_sram_list0_wdata = mcu_reg_write_data;
assign host_sq_sram_list0_wbe   = {{8{mcu_reg_write_ben[3]}},{8{mcu_reg_write_ben[2]}},{8{mcu_reg_write_ben[1]}},{8{mcu_reg_write_ben[0]}}};

assign host_sq_sram_list1_wr    = mcu_reg_write && mcu_reg_addr >= 32'hBA04 && mcu_reg_addr < 32'hC104;
assign host_sq_sram_list1_waddr = mcu_reg_addr - 32'hBA04;
assign host_sq_sram_list1_wdata = mcu_reg_write_data;
assign host_sq_sram_list1_wbe   = {{8{mcu_reg_write_ben[3]}},{8{mcu_reg_write_ben[2]}},{8{mcu_reg_write_ben[1]}},{8{mcu_reg_write_ben[0]}}};


always @(posedge clk or negedge rst_n) begin
    if(!rst_n)
        reg_write_sqtp_d1           <= 16'h0;
    else if(phy_sq_tdbl_wr)
        reg_write_sqtp_d1           <= reg_write_data[15:0];
    else
        reg_write_sqtp_d1           <= reg_write_sqtp_d1;
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)
        reg_write_sqtp_d2           <= 16'h0;
    else if(phy_sq_tdbl_wr_d1)
        reg_write_sqtp_d2           <= reg_write_sqtp_d1;
    else
        reg_write_sqtp_d2           <= reg_write_sqtp_d2;
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        phy_sq_tdbl_wr_d1 <= 1'b0;
        phy_sq_tdbl_wr_d2 <= 1'b0;
        phy_sq_tdbl_rd_d1 <= 1'b0;
        phy_sq_tdbl_rd_d2 <= 1'b0;
        phy_sq_tdbl_rd_d3 <= 1'b0;
    end else begin
        phy_sq_tdbl_wr_d1 <= phy_sq_tdbl_wr;
        phy_sq_tdbl_wr_d2 <= phy_sq_tdbl_wr_d1;
        phy_sq_tdbl_rd_d1 <= phy_sq_tdbl_rd;
        phy_sq_tdbl_rd_d2 <= phy_sq_tdbl_rd_d1;
        phy_sq_tdbl_rd_d3 <= phy_sq_tdbl_rd_d2;
    end
end


wire  [31:0]  next_reg_read_data_admin;
reg  [31:0]  reg_read_data_admin;
wire         reg_read_admin;
reg          reg_read_admin_d1;
reg          reg_read_admin_d2;
wire         reg_read_admin_vld;
reg          reg_read_admin_vld_d1;
wire  [31:0]  next_reg_read_data_io;
reg  [31:0]  reg_read_data_io;
wire         reg_read_io;
wire         reg_read_io_vld;
reg          reg_read_io_vld_d1;
wire         next_reg_read_io_1st;
reg          reg_read_io_1st;

assign reg_read_data = reg_read_admin_vld_d1 ? reg_read_data_admin :
                       reg_read_io_vld_d1 ? reg_read_data_io : 32'h0;
assign reg_busy = (reg_read_io & !reg_read_io_vld_d1) | (reg_read_admin & !reg_read_admin_vld_d1) ? 1'b1 : 1'b0;


assign reg_read_admin = reg_read & (reg_addr[14:0] ==15'h1000);
assign reg_read_io    = reg_read & (reg_addr[14:12] != 3'h0) & (reg_addr[2:0] == 3'h0) & (reg_addr[12:0] !=13'h1000);

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        reg_read_admin_d1 <= 1'b0;
    end else begin
        reg_read_admin_d1 <= reg_read_admin;
    end
end


assign next_reg_read_data_admin = {16'h0, admin_sq_tail_ptr_vec[reg_ctrlid]};

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      reg_read_data_admin   <= 32'h0;
      reg_read_admin_vld_d1 <= 1'b0;
    end
    else if(reg_read_admin_vld) begin
      reg_read_data_admin   <= next_reg_read_data_admin;
      reg_read_admin_vld_d1 <= 1'b1;
    end
    else begin
      reg_read_data_admin   <= reg_read_data_admin;
      reg_read_admin_vld_d1 <= 1'b0;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      reg_read_admin_d2 <= 1'b0;
    else if(reg_read_admin_d1)
      reg_read_admin_d2 <= 1'b1;
    else
      reg_read_admin_d2 <= 1'b0;
end

assign reg_read_admin_vld = reg_read_admin & !reg_read_admin_d1;


assign next_reg_read_io_1st = reg_read_io & !reg_busy ? 1'b1 : reg_read_io & reg_busy ? 1'b0 : reg_read_io_1st;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      reg_read_io_1st <= 1'b1;
    else if(reg_read_io)
      reg_read_io_1st <= next_reg_read_io_1st;
    else
      reg_read_io_1st <= reg_read_io_1st;
end

assign reg_read_io_vld = phy_sq_tdbl_rd_d2 & !phy_sq_tdbl_rd_d3;


assign next_reg_read_data_io = {16'h0, phy_sq_tail_ptr_vec[phy_sq_id]};

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      reg_read_data_io   <= 32'h0;
      reg_read_io_vld_d1 <= 1'b0;
    end
    else if(reg_read_io_vld) begin
      reg_read_data_io   <= next_reg_read_data_io;
      reg_read_io_vld_d1 <= 1'b1;
    end
    else begin
      reg_read_data_io   <= reg_read_data_io;
      reg_read_io_vld_d1 <= 1'b0;
    end
end



genvar i;
    generate
        for(i=0;i<128;i=i+1)begin:adm_hdbl_wr
            assign admin_sq_sel_vec[i]               = reg_write && (reg_ctrlid == i[6:0]) && (reg_addr[14:0] ==15'h1000 )&& |reg_write_ben;
            assign equal_admin_sq_tail_ptr_wr_vec[i] = reg_write_data[15:0] == admin_sq_tail_ptr_vec[i];
            assign inv_admin_sq_wr_vec[i]            = admin_sq_sel_vec[i] && ~admin_sq_en_vec[i];
            always@(*)begin
                inv_admin_sq_tail_ptr_wr_vec[i] = admin_sq_sel_vec[i] & ctrl_rst_n_vec[i] &
                    ~((reg_write_data[15:0] <= admin_sq_size_vec[i]) &
                      ((admin_sq_tail_ptr_vec[i] == admin_sq_head_ptr_vec[i]) ? (reg_write_data[15:0] != admin_sq_tail_ptr_vec[i]) :
                       ((admin_sq_tail_ptr_vec[i] < admin_sq_head_ptr_vec[i]) ?
                          ((reg_write_data[15:0] < admin_sq_head_ptr_vec[i]) & (reg_write_data[15:0] > admin_sq_tail_ptr_vec[i])) :
                          ((reg_write_data[15:0] < admin_sq_head_ptr_vec[i]) | (reg_write_data[15:0] > admin_sq_tail_ptr_vec[i])))));
            end

            assign admin_sq_tdbl_wr_nxt_vec[i]      = admin_sq_en_vec[i] && admin_sq_sel_vec[i] && ~equal_admin_sq_tail_ptr_wr_vec[i] && ~inv_admin_sq_tail_ptr_wr_vec[i];
            assign admin_sq_tdbl_ptr_tmp_nxt_vec[i] = !admin_sq_en_vec[i] ? 16'h0 : admin_sq_tdbl_wr_nxt_vec[i] ? reg_write_data[15:0] : admin_sq_tail_ptr_tmp[i];

            always @(posedge clk or negedge rst_n) begin
                if(!rst_n)
                    admin_sq_tdbl_wr_vec[i] <= 1'b0;
                else
                    admin_sq_tdbl_wr_vec[i] <= admin_sq_tdbl_wr_nxt_vec[i];
            end
            always @(posedge clk or negedge rst_n) begin
                if(!rst_n)
                    admin_sq_tail_ptr_tmp[i] <= 16'h0;
                else if(!admin_sq_en_vec[i] | admin_sq_tdbl_wr_nxt_vec[i])
                    admin_sq_tail_ptr_tmp[i] <= admin_sq_tdbl_ptr_tmp_nxt_vec[i];
            end

            assign admin_sq_tail_ptr_vec[i] = admin_sq_tail_ptr_tmp[i] & {16{admin_sq_en_vec[i]}};
        end
    endgenerate

assign phy_sq_tdbl_wr         = reg_write && (reg_addr[14:12] != 3'd0) && (reg_addr[2:0] == 3'h0) && (reg_addr[12:0] != 13'h1000) && |reg_write_ben;
assign phy_sq_tdbl_rd         = reg_read_io & reg_read_io_1st;
assign host_sq_start_sel      = host_sq_list_sel ? host_sq_start_1_vec[reg_ctrlid] : host_sq_start_0_vec[reg_ctrlid];
assign host_sq_list_sel_d_nxt = host_sq_list_sel;

assign cur_host_sq_id         = (reg_addr[14:0] > 15'h1000) ? (reg_addr[14:0]-15'h1000) >> 3 : 15'h0;
assign next_host_sq_list_addr = {9'b0, host_sq_start_sel} + {6'h0, cur_host_sq_id[10:0]} - 1'b1;
always @(posedge clk) begin
    if(phy_sq_tdbl_wr)begin
        reg_write_sqid_d1           <= cur_host_sq_id[8:0];
        reg_write_ctrl_d1           <= reg_ctrlid;
    end else begin
        reg_write_sqid_d1           <= reg_write_sqid_d1;
        reg_write_ctrl_d1           <= reg_write_ctrl_d1;
    end
end
always @(posedge clk) begin
    if(phy_sq_tdbl_wr_d1) begin
        reg_write_sqid_d2           <= reg_write_sqid_d1;
        reg_write_ctrl_d2           <= reg_write_ctrl_d1;
    end else begin
        reg_write_sqid_d2           <= reg_write_sqid_d2;
        reg_write_ctrl_d2           <= reg_write_ctrl_d2;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        host_sq_list_addr       <= 16'd0;
        host_sq_list_sel_d      <= 1'b0;
    end else if (phy_sq_tdbl_wr | phy_sq_tdbl_rd) begin
        host_sq_list_addr       <= next_host_sq_list_addr[15:0];
        host_sq_list_sel_d      <= host_sq_list_sel_d_nxt;
    end else begin
        host_sq_list_addr       <= host_sq_list_addr;
        host_sq_list_sel_d      <= host_sq_list_sel_d_nxt;
    end
end



wire [5:0]   host_sq_list_raddr_d_nxt;
reg  [5:0]   host_sq_list_raddr_d;

assign host_sq_sram_list0_rd    = (phy_sq_tdbl_wr_d1 | phy_sq_tdbl_rd_d1) && ~host_sq_list_sel_d;
assign host_sq_sram_list0_raddr = host_sq_list_addr[2+:6];

assign host_sq_sram_list1_rd    = (phy_sq_tdbl_wr_d1 | phy_sq_tdbl_rd_d1) && host_sq_list_sel_d;
assign host_sq_sram_list1_raddr = host_sq_list_addr[2+:6];

assign host_sq_list_raddr_d_nxt = (phy_sq_tdbl_wr_d1 | phy_sq_tdbl_rd_d1) ? host_sq_list_addr[5:0] : host_sq_list_raddr_d;
assign host_sq_list_sel_dd_nxt  = host_sq_list_sel_d;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        host_sq_list_raddr_d    <= 6'd0;
        host_sq_list_sel_dd     <= 1'b0;
    end else if(phy_sq_tdbl_wr_d1 | phy_sq_tdbl_rd_d1) begin
        host_sq_list_raddr_d    <= host_sq_list_raddr_d_nxt;
        host_sq_list_sel_dd     <= host_sq_list_sel_dd_nxt;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      cur_host_sq_id_d1 <= 16'h0;
    end else if (phy_sq_tdbl_wr) begin
      cur_host_sq_id_d1 <= {1'b0, cur_host_sq_id};
    end else begin
      cur_host_sq_id_d1 <= cur_host_sq_id_d1;
    end
end



always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      cur_host_sq_id_d2 <= 16'h0;
    end else if (phy_sq_tdbl_wr_d1) begin
      cur_host_sq_id_d2 <= cur_host_sq_id_d1;
    end else begin
      cur_host_sq_id_d2 <= cur_host_sq_id_d2;
    end
end

assign host_sq_sram_list_rdata = ({32{~host_sq_list_sel_dd}} & host_sq_sram_list0_rdata) | ({32{host_sq_list_sel_dd}} & host_sq_sram_list1_rdata);
wire [4:0] sq_rd_byte_off = {host_sq_list_raddr_d[1:0], 3'b0};
assign phy_sq_id = host_sq_sram_list_rdata[sq_rd_byte_off +: 8];
generate
    for(i=0;i<256;i=i+1)begin:phy_sq_temp
        assign phy_sq_sel_vec[i]               = phy_sq_id == i[7:0] && phy_sq_tdbl_wr_d2;
        assign equal_phy_sq_tail_ptr_wr_vec[i] = reg_write_sqtp_d2 == phy_sq_tail_ptr_vec[i];
        assign inv_phy_sq_wr_vec[i]            = phy_sq_sel_vec[i] && ~phy_sq_en_vec[i];
        always@(*)begin
            inv_phy_sq_tail_ptr_wr_vec[i] = phy_sq_sel_vec[i] & phy_sq_en_vec[i] &
                ~((reg_write_sqtp_d2 <= phy_sq_size_vec[i]) &
                  ((phy_sq_tail_ptr_vec[i] == phy_sq_head_ptr_vec[i]) ? (reg_write_sqtp_d2 != phy_sq_tail_ptr_vec[i]) :
                   ((phy_sq_tail_ptr_vec[i] < phy_sq_head_ptr_vec[i]) ?
                      ((reg_write_sqtp_d2 <= phy_sq_head_ptr_vec[i]) & (reg_write_sqtp_d2 > phy_sq_tail_ptr_vec[i])) :
                      ((reg_write_sqtp_d2 < phy_sq_head_ptr_vec[i]) | (reg_write_sqtp_d2 > phy_sq_tail_ptr_vec[i])))));
        end

        assign phy_sq_tdbl_wr_nxt_vec[i]      = phy_sq_en_vec[i] && phy_sq_sel_vec[i] && ~inv_phy_sq_tail_ptr_wr_vec[i] && ~equal_phy_sq_tail_ptr_wr_vec[i];
        assign phy_sq_tail_ptr_tmp_nxt_vec[i] = !phy_sq_en_vec[i] ? 16'h0 : phy_sq_tdbl_wr_nxt_vec[i] ? reg_write_sqtp_d2 : phy_sq_tail_ptr_tmp_vec[i];
        assign phy_sq_hostid_nxt_vec[i]       = phy_sq_sel_vec[i] ? cur_host_sq_id_d2 : phy_sq_hostid_vec[i];
        always@(posedge clk or negedge rst_n)begin
            if(~rst_n)begin
                phy_sq_tdbl_wr_vec[i]       <= 1'b0;
                phy_sq_hostid_vec[i]        <= 16'h0;
            end else begin
                phy_sq_tdbl_wr_vec[i]       <= phy_sq_tdbl_wr_nxt_vec[i];
                phy_sq_hostid_vec[i]        <= phy_sq_hostid_nxt_vec[i];
            end
        end

        always@(posedge clk or negedge rst_n)begin
            if(~rst_n)begin
                phy_sq_tail_ptr_tmp_vec[i]  <= 16'd0;
            end else if (!phy_sq_en_vec[i] | phy_sq_tdbl_wr_nxt_vec[i]) begin
                phy_sq_tail_ptr_tmp_vec[i]  <= phy_sq_tail_ptr_tmp_nxt_vec[i];
            end
        end

        assign phy_sq_tail_ptr_vec[i] = phy_sq_tail_ptr_tmp_vec[i] & {16{phy_sq_en_vec[i]}};
    end
endgenerate









assign inv_admin_sq_wr          = |inv_admin_sq_wr_vec;
assign inv_admin_sq_tail_ptr_wr = |inv_admin_sq_tail_ptr_wr_vec || |equal_admin_sq_tail_ptr_wr_vec;
assign inv_phy_sq_wr            = |inv_phy_sq_wr_vec;
assign inv_phy_sq_tail_ptr_wr   = |inv_phy_sq_tail_ptr_wr_vec || |equal_phy_sq_tail_ptr_wr_vec;
assign inv_db_update            = inv_admin_sq_wr || inv_admin_sq_tail_ptr_wr || inv_phy_sq_wr || inv_phy_sq_tail_ptr_wr;
assign inv_db_err_type          = ~(inv_admin_sq_wr || inv_phy_sq_wr);
assign inv_db_tail_ptr          = inv_admin_sq_tail_ptr_wr ? reg_write_data[15:0] : reg_write_sqtp_d2;
assign inv_db_head_ptr          = inv_admin_sq_tail_ptr_wr ? admin_sq_head_ptr_vec[reg_ctrlid] : phy_sq_head_ptr_vec[phy_sq_id];
assign inv_db_host_qid          = inv_admin_sq_tail_ptr_wr ? cur_host_sq_id[8:0] : reg_write_sqid_d2;
assign inv_db_ctrl_id           = inv_admin_sq_tail_ptr_wr ? reg_ctrlid : reg_write_ctrl_d2;

host_q_list_sram_wraper host_sq_sram_list0_inst(
    .clk              (clk                           ),

    .rd_addr          (host_sq_sram_list0_raddr      ),
    .rd_en            (host_sq_sram_list0_rd         ),
    .rd_data          (host_sq_sram_list0_rdata      ),

    .wr_addr          (host_sq_sram_list0_waddr[2+:6]),
    .wr_en            (host_sq_sram_list0_wr         ),
    .wr_be            (host_sq_sram_list0_wbe        ),
    .wr_data          (host_sq_sram_list0_wdata      ),

    .slp_i            (slp_i                         ),
    .sd_i             (sd_i                          ),
    .dslplv_i         (dslplv_i                      ),
    .dft_scan_en_i    (dft_scan_en_i                 ),
    .dft_mbist_mode_i (dft_mbist_mode_i              ),
    .dft_scan_mode_i  (dft_scan_mode_i               ),
    .uhd2prf_rtsel_i  (uhd2prf_rtsel_i               ),
    .uhd2prf_wtsel_i  (uhd2prf_wtsel_i               ),
    .uhd2prf_mtsel_i  (uhd2prf_mtsel_i               )
);

host_q_list_sram_wraper host_sq_sram_list1_inst(
    .clk              (clk                           ),

    .rd_addr          (host_sq_sram_list1_raddr      ),
    .rd_en            (host_sq_sram_list1_rd         ),
    .rd_data          (host_sq_sram_list1_rdata      ),

    .wr_addr          (host_sq_sram_list1_waddr[2+:6]),
    .wr_en            (host_sq_sram_list1_wr         ),
    .wr_be            (host_sq_sram_list1_wbe        ),
    .wr_data          (host_sq_sram_list1_wdata      ),

    .slp_i            (slp_i                         ),
    .sd_i             (sd_i                          ),
    .dslplv_i         (dslplv_i                      ),
    .dft_scan_en_i    (dft_scan_en_i                 ),
    .dft_mbist_mode_i (dft_mbist_mode_i              ),
    .dft_scan_mode_i  (dft_scan_mode_i               ),
    .uhd2prf_rtsel_i  (uhd2prf_rtsel_i               ),
    .uhd2prf_wtsel_i  (uhd2prf_wtsel_i               ),
    .uhd2prf_mtsel_i  (uhd2prf_mtsel_i               )
);
endmodule
