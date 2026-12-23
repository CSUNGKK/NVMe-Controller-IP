module nvmc_pcie6_function_map #(
    parameter  integer        PORTS         = 2,
    parameter  integer        VF_PER_PORT   = 64,
    parameter  integer        IO_PER_VF     = 16
) (
    input  wire [6:0]  vf_func_id,
    output wire        vf_port_id,
    output wire [5:0]  vf_local_id,
    output wire [10:0] vf_io_q_base,
    output wire [4:0]  vf_io_q_count,

    input  wire [10:0] io_q_id,
    output wire        io_q_port_id,
    output wire [6:0]  io_q_func_id,
    output wire [3:0]  io_q_index,
    output wire        io_q_valid,

    input  wire [11:0] queue_id,
    output wire        queue_is_io,
    output wire        queue_is_vf_admin,
    output wire        queue_is_pf_admin,
    output wire        queue_port_id,
    output wire [6:0]  queue_func_id,
    output wire [3:0]  queue_io_index
);
    localparam integer        VF_TOTAL      = PORTS * VF_PER_PORT;
    localparam integer        IO_TOTAL      = VF_TOTAL * IO_PER_VF;
    localparam         [31:0] IO_TOTAL_32   = IO_TOTAL;
    localparam         [11:0] VF_ADMIN_B_12 = IO_TOTAL[11:0];
    localparam         [11:0] PF_ADMIN_B_12 = IO_TOTAL[11:0] + VF_TOTAL[11:0];

    assign vf_port_id    = vf_func_id[6];
    assign vf_local_id   = vf_func_id[5:0];
    assign vf_io_q_base  = {vf_func_id[6], vf_func_id[5:0], 4'b0000};
    assign vf_io_q_count = IO_PER_VF[4:0];

    assign io_q_port_id = io_q_id[10];
    assign io_q_func_id = io_q_id[10:4];
    assign io_q_index   = io_q_id[3:0];
    assign io_q_valid   = ({21'd0, io_q_id} < IO_TOTAL_32);

    assign queue_is_io       = (queue_id < VF_ADMIN_B_12);
    assign queue_is_vf_admin = (queue_id >= VF_ADMIN_B_12) && (queue_id < PF_ADMIN_B_12);
    assign queue_is_pf_admin = (queue_id >= PF_ADMIN_B_12);
    assign queue_port_id     = queue_is_pf_admin ? queue_id[0] :
                               queue_is_vf_admin ? queue_id[6] :
                               queue_id[10];
    assign queue_func_id     = queue_is_vf_admin ? queue_id[6:0] :
                               queue_is_io ? queue_id[10:4] : 7'd0;
    assign queue_io_index = queue_is_io ? queue_id[3:0] : 4'd0;
endmodule
