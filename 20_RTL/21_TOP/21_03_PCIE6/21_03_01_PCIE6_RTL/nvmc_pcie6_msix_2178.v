module nvmc_pcie6_msix_2178 #(
    parameter  integer        PORTS           = 2,
    parameter  integer        VEC_PER_PORT    = 1089,
    parameter  integer        ADDRW           = 64,
    parameter  integer        DATAW           = 128,
    parameter  integer        IDW             = 6
) (
    input  wire               clk,
    input  wire               rst_n,


    input  wire [IDW-1:0]     s_awid,
    input  wire [ADDRW-1:0]   s_awaddr,
    input  wire [7:0]         s_awlen,
    input  wire [2:0]         s_awsize,
    input  wire [1:0]         s_awburst,
    input  wire               s_awvalid,
    output wire               s_awready,

    input  wire [DATAW-1:0]   s_wdata,
    input  wire [DATAW/8-1:0] s_wstrb,
    input  wire               s_wlast,
    input  wire               s_wvalid,
    output wire               s_wready,

    output reg  [IDW-1:0]     s_bid,
    output reg  [1:0]         s_bresp,
    output reg                s_bvalid,
    input  wire               s_bready,

    input  wire [IDW-1:0]     s_arid,
    input  wire [ADDRW-1:0]   s_araddr,
    input  wire [7:0]         s_arlen,
    input  wire [2:0]         s_arsize,
    input  wire [1:0]         s_arburst,
    input  wire               s_arvalid,
    output wire               s_arready,

    output reg  [IDW-1:0]     s_rid,
    output reg  [DATAW-1:0]   s_rdata,
    output reg  [1:0]         s_rresp,
    output reg                s_rlast,
    output reg                s_rvalid,
    input  wire               s_rready,


    input  wire [10:0]        rd_vec,
    input  wire               rd_port,
    output wire [DATAW-1:0]   rd_data,


    input  wire [PORTS-1:0]   set_pending,
    input  wire [10:0]        set_vec,
    input  wire [PORTS-1:0]   clr_pending,
    input  wire [10:0]        clr_vec,
    output wire [PORTS-1:0]   pending
);
    localparam         [63:0] TABLE_BYTES_64  = VEC_PER_PORT * 16;
    localparam         [63:0] PBA_BASE_64     = TABLE_BYTES_64;
    localparam         [63:0] PBA_END_64      = TABLE_BYTES_64 + 64'd256;
    localparam         [11:0] VEC_PER_PORT_12 = VEC_PER_PORT[11:0];

    reg [127:0]            msix_table[0:PORTS*VEC_PER_PORT-1];
    reg [VEC_PER_PORT-1:0] pba[0:PORTS-1];

    wire [16:0] wr_addr = s_awaddr[16:0];
    wire [16:0] rd_addr = s_araddr[16:0];
    wire [63:0] wr_local = {48'd0, wr_addr[15:0]};
    wire [63:0] rd_local = {48'd0, rd_addr[15:0]};
    wire wr_table = (wr_local < PBA_BASE_64);
    wire wr_pba   = (wr_local >= PBA_BASE_64) && (wr_local < PBA_END_64);
    wire rd_table = (rd_local < PBA_BASE_64);
    wire rd_pba   = (rd_local >= PBA_BASE_64) && (rd_local < PBA_END_64);

    wire [63:0] wr_pba_off = wr_local - PBA_BASE_64;
    wire [63:0] rd_pba_off = rd_local - PBA_BASE_64;
    wire [10:0] wr_vec = wr_addr[14:4];
    wire [10:0] rd_vec_axi = rd_addr[14:4];
    wire        wr_port = wr_addr[16];
    wire        rd_port_axi = rd_addr[16];
    wire [11:0] wr_index = wr_port ? (VEC_PER_PORT_12 + {1'b0,wr_vec}) : {1'b0,wr_vec};
    wire [11:0] rd_index = rd_port_axi ? (VEC_PER_PORT_12 + {1'b0,rd_vec_axi}) : {1'b0,rd_vec_axi};

    wire unused_ok = &{1'b0, s_awlen, s_awsize, s_awburst, s_wlast,
                        s_arlen, s_arsize, s_arburst, s_bready,
                        |s_awaddr[63:17], |s_araddr[63:17],
                        |wr_pba_off[63:16], |wr_pba_off[1:0],
                        |rd_pba_off[63:16], |rd_pba_off[1:0], 1'b0};
    assign s_awready = 1'b1;
    assign s_wready  = 1'b1;
    assign s_arready = 1'b1;

    assign rd_data    = msix_table[rd_port ? (VEC_PER_PORT_12 + {1'b0,rd_vec}) : {1'b0,rd_vec}];
    assign pending[0] = |pba[0];
    assign pending[1] = |pba[1];

    integer i;
    integer j;
    integer k;
    reg [127:0]            rd_pba_data;

    always @(*) begin
        rd_pba_data = 128'd0;
        for (k = 0; k < 4; k = k + 1) begin
            for (j = 0; j < 32; j = j + 1) begin
                if (((({18'd0, rd_pba_off[15:2]} + k) * 32) + j) < VEC_PER_PORT)
                    rd_pba_data[k*32 + j] = pba[rd_port_axi][(({18'd0, rd_pba_off[15:2]} + k) * 32) + j];
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s_bid    <= {IDW{1'b0}};
            s_bresp  <= 2'b00;
            s_bvalid <= 1'b0;
            s_rid    <= {IDW{1'b0}};
            s_rdata  <= {DATAW{1'b0}};
            s_rresp  <= 2'b00;
            s_rlast  <= 1'b0;
            s_rvalid <= 1'b0;
            pba[0] <= {VEC_PER_PORT{1'b0}};
            pba[1] <= {VEC_PER_PORT{1'b0}};
        end else begin
            s_bvalid <= 1'b0;
            if (s_awvalid && s_wvalid) begin
                s_bid    <= s_awid;
                s_bresp  <= (wr_table || wr_pba) ? 2'b00 : 2'b10;
                s_bvalid <= 1'b1;
                if (wr_table && ({21'd0, wr_vec} < VEC_PER_PORT)) begin
                    for (i = 0; i < DATAW/8; i = i + 1)
                        if (s_wstrb[i])
                            msix_table[wr_index][i*8 +: 8] <= s_wdata[i*8 +: 8];
                end else if (wr_pba) begin
                    for (k = 0; k < 4; k = k + 1) begin
                        for (j = 0; j < 32; j = j + 1) begin
                            if (((({18'd0, wr_pba_off[15:2]} + k) * 32) + j) < VEC_PER_PORT) begin
                                if (s_wstrb[k*4 + (j/8)])
                                    pba[wr_port][(({18'd0, wr_pba_off[15:2]} + k) * 32) + j] <= s_wdata[k*32 + j];
                            end
                        end
                    end
                end
            end

            s_rvalid <= 1'b0;
            if (s_arvalid && s_rready) begin
                s_rid    <= s_arid;
                s_rresp  <= (rd_table || rd_pba) ? 2'b00 : 2'b10;
                s_rdata  <= rd_table ? msix_table[rd_index] : rd_pba_data;
                s_rlast  <= 1'b1;
                s_rvalid <= 1'b1;
            end

            if (set_pending[0] && ({21'd0, set_vec} < VEC_PER_PORT)) pba[0][set_vec] <= 1'b1;
            if (set_pending[1] && ({21'd0, set_vec} < VEC_PER_PORT)) pba[1][set_vec] <= 1'b1;
            if (clr_pending[0] && ({21'd0, clr_vec} < VEC_PER_PORT)) pba[0][clr_vec] <= 1'b0;
            if (clr_pending[1] && ({21'd0, clr_vec} < VEC_PER_PORT)) pba[1][clr_vec] <= 1'b0;
        end
    end
endmodule
