module arb_rr_2req (
    input      clk,
    input      rst_n,
    input      req0,
    input      req1,
    input      re_arb,
    output reg out_grant
);







    reg  held_idx;
    reg  busy;

    wire any_req    = req0 | req1;
    wire first_idx  = ~held_idx;
    wire first_req  = first_idx ? req1 : req0;
    wire pick_idx   = first_req ? first_idx : ~first_idx;
    wire pick_vld   = any_req;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            held_idx <= 1'b0;
            busy     <= 1'b0;
        end else if (busy) begin
            if (re_arb) begin
                busy <= 1'b0;
            end
        end else if (pick_vld) begin
            busy     <= 1'b1;
            held_idx <= pick_idx;
        end
    end



    always @(*) begin
        if (!busy && pick_vld) begin
            out_grant = pick_idx;
        end else begin
            out_grant = held_idx;
        end
    end

endmodule
