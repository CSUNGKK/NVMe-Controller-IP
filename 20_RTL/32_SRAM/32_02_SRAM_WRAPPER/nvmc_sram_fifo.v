module nvmc_sram_fifo#(
    parameter WIDTH    = 97,
    parameter DEPTH    = 512,
    parameter DEPTHLOG = 9
) (
    input                     clk,
    input                     rst_n,
    input      [WIDTH-1:0]    data_in,
    output     [WIDTH-1:0]    data_out,
    output reg                full,
    output reg                empty,
    output     [DEPTHLOG-1:0] avail,
    input                     flush,
    input                     push,
    input                     pop,
    input                     slp_i,
    input                     sd_i,
    input                     dslplv_i,
    input                     dft_scan_en_i,
    input                     dft_mbist_mode_i,
    input                     dft_scan_mode_i,
    input      [2:0]          uhd2prf_rtsel_i,
    input      [2:0]          uhd2prf_wtsel_i,
    input      [1:0]          uhd2prf_mtsel_i

);

    wire [DEPTHLOG:0]   avail_compu;



    reg  [DEPTHLOG-1:0] wr_ptr;
    reg  [DEPTHLOG-1:0] rd_ptr;
    wire [DEPTHLOG:0]   wr_ptr_nxt;
    wire [DEPTHLOG:0]   rd_ptr_nxt;

    reg                 wr_wrap;
    reg                 rd_wrap;
    wire                wr_wrap_nxt;
    wire                rd_wrap_nxt;

    wire [DEPTHLOG-1:0] wr_addr;
    wire [DEPTHLOG-1:0] rd_addr;
    wire                wr_en;
    wire                rd_en;

    reg  [WIDTH-1:0]    din_d1;
    wire [WIDTH-1:0]    mem_rdata;
    reg                 dout_sel;

    wire                rd_clk_sram;
    wire                wr_clk_sram;
    wire [DEPTHLOG-1:0] wr_addr_sram;
    wire                wr_en_sram;
    wire [WIDTH-1:0]    wr_data_sram;
    wire [DEPTHLOG-1:0] rd_addr_sram;
    wire                rd_en_sram;
    wire [WIDTH-1:0]    rd_data_sram;
    wire [31:0]         depth_wrap;

    assign wr_addr = wr_ptr;
    assign rd_addr = dout_sel ? rd_ptr :
                     pop ? rd_ptr_nxt[DEPTHLOG-1:0] : rd_ptr;


    assign depth_wrap  = DEPTH - 32'd1;
    assign wr_ptr_nxt  = (wr_ptr == depth_wrap[DEPTHLOG-1 :0]) ? {(DEPTHLOG+1){1'b0}} : {1'b0,wr_ptr} + {{DEPTHLOG{1'b0}},1'b1};
    assign wr_wrap_nxt = (wr_ptr == depth_wrap[DEPTHLOG-1 :0]) ? ~wr_wrap : wr_wrap;



    assign rd_ptr_nxt  = (rd_ptr == depth_wrap[DEPTHLOG-1 :0]) ? {(DEPTHLOG+1){1'b0}} : {1'b0,rd_ptr} +  {{DEPTHLOG{1'b0}},1'b1};
    assign rd_wrap_nxt = (rd_ptr == depth_wrap[DEPTHLOG-1 :0]) ? ~rd_wrap : rd_wrap;
    assign wr_en       = push && ( ~full | pop );

    assign rd_en       = dout_sel | ((!((wr_addr==rd_addr) & push & pop)) & pop);

    always@( posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            wr_ptr  <= {DEPTHLOG{1'b0}};
        end
        else begin
            if( flush )begin
                wr_ptr  <= {DEPTHLOG{1'b0}};
            end else begin
                if ( wr_en )
                    wr_ptr <= wr_ptr_nxt[DEPTHLOG-1:0];
                else
                    wr_ptr <= wr_ptr;
            end
        end
    end
    always@( posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            wr_wrap <= 1'b0;
        end else begin
            if( flush )begin
                wr_wrap <= 1'b0;
            end else begin
                if ( wr_en )
                    wr_wrap <= wr_wrap_nxt;
                else
                    wr_wrap <= wr_wrap;
            end
        end
    end
    always@( posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            rd_ptr  <= {DEPTHLOG{1'b0}};
        end else begin
            if( flush )begin
                rd_ptr  <= {DEPTHLOG{1'b0}};
            end else begin
                if (pop && ~empty)
                    rd_ptr <= rd_ptr_nxt[DEPTHLOG-1:0];
                else
                    rd_ptr <= rd_ptr;
            end
        end
    end
    always@( posedge clk or negedge rst_n)begin
        if(~rst_n)begin
            rd_wrap <= 1'b0;
        end else begin
            if( flush )begin
                rd_wrap <= 1'b0;
            end else begin
                if (pop && ~empty)
                    rd_wrap <= rd_wrap_nxt;
                else
                    rd_wrap <= rd_wrap;
            end
        end
    end









    always@( posedge clk or negedge rst_n)begin
        if (~rst_n)
            dout_sel <= 1'b0;
        else
            dout_sel <= (push & empty) | (push & pop & {rd_wrap_nxt, rd_ptr_nxt[DEPTHLOG-1:0]} == {wr_wrap, wr_ptr});
    end
    always@( posedge clk or negedge rst_n)begin
        if (~rst_n)
            din_d1 <= {WIDTH{1'b0}};
        else if(push)
            din_d1 <= data_in;
        else
            din_d1 <= din_d1;
    end

    assign data_out = dout_sel ? din_d1 : mem_rdata;

    assign wr_clk_sram  = clk;
    assign wr_addr_sram = wr_ptr;
    assign wr_en_sram   = wr_en;
    assign wr_data_sram = data_in;

    assign rd_clk_sram  = clk;
    assign rd_addr_sram = rd_addr;
    assign rd_en_sram   = rd_en;
    assign mem_rdata    = rd_data_sram;









    always@( posedge clk or negedge rst_n) begin
        if (~rst_n)begin
            empty <= 1'b1;
        end else if( flush )begin
            empty <= 1'b1;
        end else begin
            if (pop && ~push)
                empty <= (({rd_wrap_nxt, rd_ptr_nxt[DEPTHLOG-1:0]} == {wr_wrap, wr_ptr})|empty);
            else if (~pop && push)
                empty <= 1'b0;
            else if ( empty & pop && push)
                empty <= 1'b0;
            else
                empty <= empty;
        end
    end
    always@( posedge clk or negedge rst_n) begin
        if (~rst_n)begin
            full  <= 1'b0;
        end else if( flush )begin
            full  <= 1'b0;
        end else begin
            if (~pop && push)
                full <= (({wr_wrap_nxt, wr_ptr_nxt[DEPTHLOG-1:0]} == {~rd_wrap, rd_ptr})|full);
            else if (pop && ~push)
                full <= 1'b0;
            else
                full <= full;
        end
    end
    assign avail_compu = {1'b0,rd_ptr} - {1'b0,wr_ptr};
    assign avail       = empty ? {DEPTHLOG{1'b1}} : avail_compu[DEPTHLOG-1:0];
    sram_fifo_sram_wraper #(
        .DEPTH (DEPTH),
        .WIDTH (WIDTH)
    )data_sram_inst(
        .clk              (clk             ),

        .rd_addr          (rd_addr_sram    ),
        .rd_en            (rd_en_sram      ),
        .rd_data          (rd_data_sram    ),

        .wr_addr          (wr_addr_sram    ),
        .wr_en            (wr_en_sram      ),
        .wr_data          (wr_data_sram    ),
        .slp_i            (slp_i           ),
        .sd_i             (sd_i            ),
        .dslplv_i         (dslplv_i        ),
        .dft_scan_en_i    (dft_scan_en_i   ),
        .dft_mbist_mode_i (dft_mbist_mode_i),
        .dft_scan_mode_i  (dft_scan_mode_i ),
        .uhd2prf_rtsel_i  (uhd2prf_rtsel_i ),
        .uhd2prf_wtsel_i  (uhd2prf_wtsel_i ),
        .uhd2prf_mtsel_i  (uhd2prf_mtsel_i )
    );

    always @ (posedge clk)
    begin
        if (pop & empty)
            $display ($time, "%m ERROR : Reg SC FIFO pop when empty");

        if (push & full)
            $display ($time, "%m ERROR : Reg SC FIFO push when full");
    end
endmodule
