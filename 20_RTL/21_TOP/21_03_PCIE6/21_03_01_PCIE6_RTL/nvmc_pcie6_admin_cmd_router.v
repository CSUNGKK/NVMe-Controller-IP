module nvmc_pcie6_admin_cmd_router (
    input  wire         clk,
    input  wire         rst_n,

    input  wire         s_cmd_valid,
    input  wire [572:0] s_cmd,
    output wire         s_cmd_ready,

    output wire         adm_valid,
    output wire [511:0] adm_cmd,
    output wire         adm_admin_qid,
    input  wire         adm_ready,

    output wire         m_cmd_valid,
    output wire [572:0] m_cmd,
    input  wire         m_cmd_ready
);
    wire [10:0] global_qid = s_cmd[535:525];
    wire        is_admin   = (global_qid <= 11'd1);

    assign adm_valid     = s_cmd_valid & is_admin;
    assign adm_cmd       = s_cmd[511:0];
    assign adm_admin_qid = global_qid[0];

    assign m_cmd_valid = s_cmd_valid & ~is_admin;
    assign m_cmd       = s_cmd;

    assign s_cmd_ready = is_admin ? adm_ready : m_cmd_ready;
endmodule
