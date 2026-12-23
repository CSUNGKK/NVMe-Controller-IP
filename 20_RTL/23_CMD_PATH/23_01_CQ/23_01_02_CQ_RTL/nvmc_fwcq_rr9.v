module nvmc_fwcq_rr9 (
    req_vec          ,
    ptr              ,
    arb_done         ,
    arb_next         ,
    req_rot          ,
    ptr_nxt          ,
    gnt_vec
);

input  [8:0]    req_vec;
input  [3:0]    ptr;
input           arb_done;
input           arb_next;
output [8:0]    req_rot;
output [3:0]    ptr_nxt;
output [8:0]    gnt_vec;

localparam [3:0] PTR_LAST = 4'd8;
localparam [4:0] RING_LEN = 5'd9;
localparam [4:0] RING_TOP = 5'd8;

wire   [3:0]    ptr_ring;
wire   [4:0]    rot_ofs;
reg    [3:0]    hit_idx;
reg             hit_any;
reg    [3:0]    scan_i;

wire   [8:0]    rot_low;
wire   [8:0]    rot_high;
wire   [4:0]    ptr_sum;
wire   [4:0]    ptr_red;





assign ptr_ring = (ptr > PTR_LAST) ? PTR_LAST : ptr;
assign rot_ofs  = {1'b0, ptr_ring} + 5'd1;

assign rot_low  = req_vec >> rot_ofs[3:0];
assign rot_high = req_vec << (RING_LEN[3:0] - rot_ofs[3:0]);

assign req_rot  = rot_low | rot_high;





always @(*) begin
    hit_idx = 4'd0;
    hit_any = 1'b0;
    for (scan_i = 4'd0; scan_i < 4'd9; scan_i = scan_i + 4'd1) begin
        if (req_rot[scan_i] & (~hit_any)) begin
            hit_idx = scan_i;
            hit_any = 1'b1;
        end
    end
end




assign ptr_sum = {1'b0, ptr_ring} + {1'b0, hit_idx} + 5'd1;
assign ptr_red = (ptr_sum > RING_TOP) ? (ptr_sum - RING_LEN) : ptr_sum;

assign ptr_nxt = (arb_next & hit_any) ? ptr_red[3:0] : ptr;




assign gnt_vec = arb_done ? (9'b1 << ptr) : 9'b0;

endmodule
