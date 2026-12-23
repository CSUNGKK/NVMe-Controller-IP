module nvmc_pcie6_cmb_pmr_guard (
    input  wire [6:0]  func_id,
    input  wire        cmb_req,
    input  wire        pmr_req,
    input  wire [1:0]  cmb_win_en,
    input  wire [1:0]  pmr_win_en,
    input  wire [63:0] addr,
    input  wire [63:0] cmb_base[1:0],
    input  wire [63:0] cmb_end[1:0],
    input  wire [63:0] pmr_base[1:0],
    input  wire [63:0] pmr_end[1:0],
    output wire        is_pf,
    output wire        is_vf,
    output wire        cmb_allowed,
    output wire        pmr_allowed,
    output wire        vf_block,
    output wire        cmb_hit,
    output wire        pmr_hit
);
    wire [5:0]  vf_id;
    wire        port_id;
    wire [63:0] cmb_base_sel;
    wire [63:0] cmb_end_sel;
    wire [63:0] pmr_base_sel;
    wire [63:0] pmr_end_sel;
    wire        cmb_in_win;
    wire        pmr_in_win;

    assign vf_id   = func_id[5:0];
    assign port_id = func_id[6];
    assign is_pf   = (vf_id == 6'd0);
    assign is_vf   = ~is_pf;

    assign cmb_base_sel = cmb_base[port_id];
    assign cmb_end_sel  = cmb_end[port_id];
    assign pmr_base_sel = pmr_base[port_id];
    assign pmr_end_sel  = pmr_end[port_id];
    assign cmb_in_win   = (addr >= cmb_base_sel) && (addr <= cmb_end_sel);
    assign pmr_in_win   = (addr >= pmr_base_sel) && (addr <= pmr_end_sel);


    assign cmb_allowed = is_pf && cmb_win_en[port_id];
    assign pmr_allowed = is_pf && pmr_win_en[port_id];
    assign vf_block    = is_vf && (cmb_req || pmr_req);
    assign cmb_hit     = cmb_req && cmb_allowed && cmb_in_win;
    assign pmr_hit     = pmr_req && pmr_allowed && pmr_in_win;
endmodule
