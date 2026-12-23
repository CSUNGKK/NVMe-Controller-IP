module nvmc_pcie6_msix_msg #(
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
    output wire [IDW-1:0]     s_bid,
    output wire [1:0]         s_bresp,
    output wire               s_bvalid,
    input  wire               s_bready,
    input  wire [IDW-1:0]     s_arid,
    input  wire [ADDRW-1:0]   s_araddr,
    input  wire [7:0]         s_arlen,
    input  wire [2:0]         s_arsize,
    input  wire [1:0]         s_arburst,
    input  wire               s_arvalid,
    output wire               s_arready,
    output wire [IDW-1:0]     s_rid,
    output wire [DATAW-1:0]   s_rdata,
    output wire [1:0]         s_rresp,
    output wire               s_rlast,
    output wire               s_rvalid,
    input  wire               s_rready,


    input  wire               intr_valid,
    input  wire               intr_port,
    input  wire [10:0]        intr_vec,
    output reg  [ADDRW-1:0]   msg_addr,
    output reg  [DATAW-1:0]   msg_data,
    output reg                msg_valid,


    input  wire [PORTS-1:0]   clr_pending,
    input  wire [10:0]        clr_vec,
    output wire [PORTS-1:0]   pending
);
    wire [DATAW-1:0] tbl_data;
    wire [PORTS-1:0] set_pending;
    wire             set_vec_ok;
    wire [10:0]      set_vec_local;
    localparam         [10:0] VEC_PER_PORT_11 = VEC_PER_PORT[10:0];

    assign set_vec_ok     = (intr_vec < VEC_PER_PORT_11);
    assign set_vec_local  = intr_vec;
    assign set_pending[0] = intr_valid && !intr_port && set_vec_ok;
    assign set_pending[1] = intr_valid &&  intr_port && set_vec_ok;

    nvmc_pcie6_msix_2178 #(
        .PORTS        (PORTS       ),
        .VEC_PER_PORT (VEC_PER_PORT),
        .ADDRW        (ADDRW       ),
        .DATAW        (DATAW       ),
        .IDW          (IDW         )
    ) u_table (
        .clk         (clk          ),
        .rst_n       (rst_n        ),
        .s_awid      (s_awid       ),
        .s_awaddr    (s_awaddr     ),
        .s_awlen     (s_awlen      ),
        .s_awsize    (s_awsize     ),
        .s_awburst   (s_awburst    ),
        .s_awvalid   (s_awvalid    ),
        .s_awready   (s_awready    ),
        .s_wdata     (s_wdata      ),
        .s_wstrb     (s_wstrb      ),
        .s_wlast     (s_wlast      ),
        .s_wvalid    (s_wvalid     ),
        .s_wready    (s_wready     ),
        .s_bid       (s_bid        ),
        .s_bresp     (s_bresp      ),
        .s_bvalid    (s_bvalid     ),
        .s_bready    (s_bready     ),
        .s_arid      (s_arid       ),
        .s_araddr    (s_araddr     ),
        .s_arlen     (s_arlen      ),
        .s_arsize    (s_arsize     ),
        .s_arburst   (s_arburst    ),
        .s_arvalid   (s_arvalid    ),
        .s_arready   (s_arready    ),
        .s_rid       (s_rid        ),
        .s_rdata     (s_rdata      ),
        .s_rresp     (s_rresp      ),
        .s_rlast     (s_rlast      ),
        .s_rvalid    (s_rvalid     ),
        .s_rready    (s_rready     ),
        .rd_vec      (intr_vec     ),
        .rd_port     (intr_port    ),
        .rd_data     (tbl_data     ),
        .set_pending (set_pending  ),
        .set_vec     (set_vec_local),
        .clr_pending (clr_pending  ),
        .clr_vec     (clr_vec      ),
        .pending     (pending      )
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            msg_addr  <= {ADDRW{1'b0}};
            msg_data  <= {DATAW{1'b0}};
            msg_valid <= 1'b0;
        end else begin
            msg_valid <= 1'b0;
            if (intr_valid && set_vec_ok) begin
                msg_addr  <= tbl_data[ADDRW-1:0];
                msg_data  <= tbl_data;
                msg_valid <= 1'b1;
            end
        end
    end
endmodule
