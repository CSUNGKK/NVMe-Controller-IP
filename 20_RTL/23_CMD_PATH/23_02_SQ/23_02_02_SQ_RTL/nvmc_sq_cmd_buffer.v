module nvmc_sq_cmd_buffer (

    clk,
    rst_n,
    push,
    push_eop,
    push_err,
    push_seg,
    seg_consumed,
    aval_seg_num,
    aval_seg,

    pop,
    pop_eop,
    pop_seg,
    empty,
    full,
    data_in,
    data_out
);
    parameter width        = 260;
    parameter depth        = 64;
    parameter depth_log    = 6;
    parameter seg_size     = 2;
    parameter seg_size_log = 1;
    input                  clk;
    input                  rst_n;

    input                  push;
    input                  push_eop;
    input                  push_err;

    input  [depth_log-1:0] push_seg;
    input                  seg_consumed;
    output [depth_log-1:0] aval_seg_num;
    output [depth_log:0]   aval_seg;
    input                  pop;
    input                  pop_eop;
    input  [depth_log-1:0] pop_seg;
    output                 empty;
    output                 full;
    input  [width-1:0]     data_in;
    output [width-1:0]     data_out;

parameter depth_addr_log = 7;
parameter depth_addr     = 128;





    reg  [depth-1:0]        seg_aval;
    reg  [depth-1:0]        seg_filled;
    reg  [depth-1:0]        seg_write_error;
    reg  [depth-1:0]        seg_fill_status;
    reg  [depth-1:0]        seg_read;
    reg  [depth-1:0]        seg_read_error;
    reg                     seg_num_error;
    reg  [seg_size_log-1:0] wr_ptr;
    reg  [seg_size_log-1:0] rd_ptr;
    reg  [depth_log:0]      seg_count;
    wire [depth_log+1:0]    next_seg_count;
    wire [depth_log-1:0]    aval_seg_num;
    wire                    int_seg_push, int_seg_pop;
    reg                     full;
    reg                     empty;


    wire [depth-1:0]        seg_one;
    wire [depth-1:0]        hit_push_seg;
    wire [depth-1:0]        hit_pop_seg;
    wire [depth-1:0]        hit_aval_seg;

    assign seg_one      = {{(depth-1){1'b0}}, 1'b1};
    assign hit_push_seg = seg_one << push_seg;
    assign hit_pop_seg  = seg_one << pop_seg;
    assign hit_aval_seg = seg_one << aval_seg_num;






    reg  [depth_log-1:0]    aval_idx;
    integer                 idx;

    always @(*)
    begin
        aval_idx = {depth_log{1'b0}};
        for (idx = depth-1; idx >= 0; idx = idx - 1)
            if (seg_aval[idx])
                aval_idx = idx[depth_log-1:0];
    end

    assign aval_seg_num = aval_idx;



    assign int_seg_push = seg_consumed & ~full;
    assign int_seg_pop  = pop_eop  & ~empty;


    wire [depth-1:0]        seg_aval_clr;
    wire [depth-1:0]        seg_aval_set;

    assign seg_aval_clr = seg_consumed ? hit_aval_seg : {depth{1'b0}};
    assign seg_aval_set = pop_eop      ? hit_pop_seg  : {depth{1'b0}};

    always @(posedge clk or negedge rst_n)
    begin
        if (~rst_n)
            seg_aval <= {depth{1'b1}};
        else
            seg_aval <= (seg_aval | seg_aval_set) & ~seg_aval_clr;
    end


    wire [depth-1:0]        seg_push_hit;

    assign seg_push_hit = push ? hit_push_seg : {depth{1'b0}};

    always @(posedge clk or negedge rst_n)
    begin
        if (~rst_n)
            seg_filled <= {depth{1'b0}};
        else
            seg_filled <= push_eop ? seg_push_hit : (seg_filled | seg_push_hit);
    end


    always @(posedge clk or negedge rst_n)
    begin
        if (~rst_n)
            seg_write_error <= {depth{1'b0}};
        else
            seg_write_error <= push_eop ? (seg_filled & (seg_aval | seg_fill_status))
                                        : {depth{1'b0}};
    end


    wire [depth-1:0]        seg_fill_set;
    wire [depth-1:0]        seg_fill_clr;

    assign seg_fill_set = push_eop ? (seg_filled & ~seg_aval & ~seg_fill_status)
                                   : {depth{1'b0}};
    assign seg_fill_clr = pop_eop  ? hit_pop_seg : {depth{1'b0}};

    always @(posedge clk or negedge rst_n)
    begin
        if (~rst_n)
            seg_fill_status <= {depth{1'b0}};
        else
            seg_fill_status <= seg_fill_set | (seg_fill_status & ~seg_fill_clr);
    end


    wire [depth-1:0]        seg_pop_hit;

    assign seg_pop_hit = pop ? hit_pop_seg : {depth{1'b0}};

    always @(posedge clk or negedge rst_n)
    begin
        if (~rst_n)
            seg_read <= {depth{1'b0}};
        else
            seg_read <= pop_eop ? seg_pop_hit : (seg_read | seg_pop_hit);
    end


    always @(posedge clk or negedge rst_n)
    begin
        if (~rst_n)
            seg_read_error <= {depth{1'b0}};
        else
            seg_read_error <= pop_eop ? (seg_read & (seg_aval | ~seg_fill_status))
                                      : {depth{1'b0}};
    end



    always @(posedge clk)
    begin
        if (seg_consumed & full)
            $display ($time, "%m ERROR : Segment Buffer Reservation when full");
        if (pop_eop & empty)
            $display ($time, "%m ERROR : Segment Buffer pop when Empty");
        if (push & seg_aval[push_seg])
            $display ($time, "%m ERROR : Segment Buffer push when Segment un-reserved");
        if (pop & seg_aval[pop_seg])
            $display ($time, "%m ERROR : Segment Buffer pop when Segment un-reserved");
        if (seg_num_error)
            $display ($time, "%m ERROR : Segment Number Error, Same Segment Number is accessed in one clock");
    end

    always @(posedge clk or negedge rst_n)
    begin
        if (~rst_n)
            seg_num_error <= 1'b0;
        else if (push & pop & (push_seg == pop_seg) & (wr_ptr == rd_ptr))
            seg_num_error <= 1'b1;
    end



    assign aval_seg = depth[depth_log:0] - seg_count[depth_log:0];

    wire [depth_log+1:0]    seg_count_step;

    assign seg_count_step = {{(depth_log+1){1'b0}}, 1'b1};

    assign next_seg_count = (int_seg_push ^ int_seg_pop)
                          ? (int_seg_push ? ({1'b0, seg_count} + seg_count_step)
                                          : ({1'b0, seg_count} - seg_count_step))
                          : {1'b0, seg_count};

    always @(posedge clk or negedge rst_n)
    begin
        if (~rst_n) begin
            seg_count <= {(depth_log+1){1'b0}};
            empty     <= 1'b1;
            full      <= 1'b0;
        end
        else begin
            seg_count <= next_seg_count[depth_log:0];
            empty     <= (next_seg_count[depth_log:0] == {(depth_log+1){1'b0}});
            full      <= (next_seg_count == {1'b0, depth[depth_log:0]});
        end
    end



    always @(posedge clk or negedge rst_n)
    begin
        if (~rst_n)
            rd_ptr <= {seg_size_log{1'b0}};
        else if (pop_eop)
            rd_ptr <= {seg_size_log{1'b0}};
        else if (pop)
            rd_ptr <= rd_ptr + 1'b1;
    end

    always @(posedge clk or negedge rst_n)
    begin
        if (~rst_n)
            wr_ptr <= {seg_size_log{1'b0}};
        else if (push_eop | push_err)
            wr_ptr <= {seg_size_log{1'b0}};
        else if (push)
            wr_ptr <= wr_ptr + 1'b1;
    end


wire [depth_addr_log-1:0] sq_cmd_waddr;
wire [depth_addr_log-1:0] sq_cmd_raddr;
reg  [width -1:0]         sq_cmd_rdata;
wire [width -1:0]         sq_cmd_wdata;
wire                      sq_cmd_wen;
wire                      sq_cmd_ren;

assign sq_cmd_waddr = {push_seg,wr_ptr};
assign sq_cmd_wen   = push;
assign sq_cmd_wdata = data_in;
assign sq_cmd_raddr = {pop_seg,rd_ptr};
assign sq_cmd_ren   = pop;
assign data_out     = sq_cmd_rdata;

reg  [width-1:0]          mem[depth_addr-1:0];
integer k;

always@( posedge clk or negedge rst_n)
    begin
        if(~rst_n) begin
            for(k=0; k<depth_addr; k=k+1)
              mem[k] <= {width{1'b0}};
        end
        else if (sq_cmd_wen)
            mem[sq_cmd_waddr] <= sq_cmd_wdata;
    end


always@( posedge clk or negedge rst_n)
    begin
        if(~rst_n)
            sq_cmd_rdata <= {width{1'b0}};
        else if (sq_cmd_ren)
            sq_cmd_rdata <= mem[sq_cmd_raddr];
        else
            sq_cmd_rdata <= sq_cmd_rdata;
    end

endmodule
