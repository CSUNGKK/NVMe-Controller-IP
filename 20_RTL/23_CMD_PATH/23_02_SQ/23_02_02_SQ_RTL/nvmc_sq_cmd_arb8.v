module nvmc_sq_cmd_arb8 (
    clk              ,
    rst_n            ,
    req              ,
    gnt              ,
    sel
);

input           clk;
input           rst_n;
input  [7:0]    req;
output          gnt;
output [6:0]    sel;

nvmc_rr_arbiter128 u_rr_arb (
    .clk              (clk            ),
    .rst_n            (rst_n          ),
    .nvmc_arb_gnt     (gnt            ),
    .nvmc_arb_sel     (sel            ),
    .nvmc_arb_req_0   (req[0]         ),
    .nvmc_arb_req_1   (req[1]         ),
    .nvmc_arb_req_2   (req[2]         ),
    .nvmc_arb_req_3   (req[3]         ),
    .nvmc_arb_req_4   (req[4]         ),
    .nvmc_arb_req_5   (req[5]         ),
    .nvmc_arb_req_6   (req[6]         ),
    .nvmc_arb_req_7   (req[7]         ),
    .nvmc_arb_req_8   (1'b0), .nvmc_arb_req_9   (1'b0), .nvmc_arb_req_10  (1'b0), .nvmc_arb_req_11  (1'b0),
    .nvmc_arb_req_12  (1'b0), .nvmc_arb_req_13  (1'b0), .nvmc_arb_req_14  (1'b0), .nvmc_arb_req_15  (1'b0),
    .nvmc_arb_req_16  (1'b0), .nvmc_arb_req_17  (1'b0), .nvmc_arb_req_18  (1'b0), .nvmc_arb_req_19  (1'b0),
    .nvmc_arb_req_20  (1'b0), .nvmc_arb_req_21  (1'b0), .nvmc_arb_req_22  (1'b0), .nvmc_arb_req_23  (1'b0),
    .nvmc_arb_req_24  (1'b0), .nvmc_arb_req_25  (1'b0), .nvmc_arb_req_26  (1'b0), .nvmc_arb_req_27  (1'b0),
    .nvmc_arb_req_28  (1'b0), .nvmc_arb_req_29  (1'b0), .nvmc_arb_req_30  (1'b0), .nvmc_arb_req_31  (1'b0),
    .nvmc_arb_req_32  (1'b0), .nvmc_arb_req_33  (1'b0), .nvmc_arb_req_34  (1'b0), .nvmc_arb_req_35  (1'b0),
    .nvmc_arb_req_36  (1'b0), .nvmc_arb_req_37  (1'b0), .nvmc_arb_req_38  (1'b0), .nvmc_arb_req_39  (1'b0),
    .nvmc_arb_req_40  (1'b0), .nvmc_arb_req_41  (1'b0), .nvmc_arb_req_42  (1'b0), .nvmc_arb_req_43  (1'b0),
    .nvmc_arb_req_44  (1'b0), .nvmc_arb_req_45  (1'b0), .nvmc_arb_req_46  (1'b0), .nvmc_arb_req_47  (1'b0),
    .nvmc_arb_req_48  (1'b0), .nvmc_arb_req_49  (1'b0), .nvmc_arb_req_50  (1'b0), .nvmc_arb_req_51  (1'b0),
    .nvmc_arb_req_52  (1'b0), .nvmc_arb_req_53  (1'b0), .nvmc_arb_req_54  (1'b0), .nvmc_arb_req_55  (1'b0),
    .nvmc_arb_req_56  (1'b0), .nvmc_arb_req_57  (1'b0), .nvmc_arb_req_58  (1'b0), .nvmc_arb_req_59  (1'b0),
    .nvmc_arb_req_60  (1'b0), .nvmc_arb_req_61  (1'b0), .nvmc_arb_req_62  (1'b0), .nvmc_arb_req_63  (1'b0),
    .nvmc_arb_req_64  (1'b0), .nvmc_arb_req_65  (1'b0), .nvmc_arb_req_66  (1'b0), .nvmc_arb_req_67  (1'b0),
    .nvmc_arb_req_68  (1'b0), .nvmc_arb_req_69  (1'b0), .nvmc_arb_req_70  (1'b0), .nvmc_arb_req_71  (1'b0),
    .nvmc_arb_req_72  (1'b0), .nvmc_arb_req_73  (1'b0), .nvmc_arb_req_74  (1'b0), .nvmc_arb_req_75  (1'b0),
    .nvmc_arb_req_76  (1'b0), .nvmc_arb_req_77  (1'b0), .nvmc_arb_req_78  (1'b0), .nvmc_arb_req_79  (1'b0),
    .nvmc_arb_req_80  (1'b0), .nvmc_arb_req_81  (1'b0), .nvmc_arb_req_82  (1'b0), .nvmc_arb_req_83  (1'b0),
    .nvmc_arb_req_84  (1'b0), .nvmc_arb_req_85  (1'b0), .nvmc_arb_req_86  (1'b0), .nvmc_arb_req_87  (1'b0),
    .nvmc_arb_req_88  (1'b0), .nvmc_arb_req_89  (1'b0), .nvmc_arb_req_90  (1'b0), .nvmc_arb_req_91  (1'b0),
    .nvmc_arb_req_92  (1'b0), .nvmc_arb_req_93  (1'b0), .nvmc_arb_req_94  (1'b0), .nvmc_arb_req_95  (1'b0),
    .nvmc_arb_req_96  (1'b0), .nvmc_arb_req_97  (1'b0), .nvmc_arb_req_98  (1'b0), .nvmc_arb_req_99  (1'b0),
    .nvmc_arb_req_100 (1'b0), .nvmc_arb_req_101 (1'b0), .nvmc_arb_req_102 (1'b0), .nvmc_arb_req_103 (1'b0),
    .nvmc_arb_req_104 (1'b0), .nvmc_arb_req_105 (1'b0), .nvmc_arb_req_106 (1'b0), .nvmc_arb_req_107 (1'b0),
    .nvmc_arb_req_108 (1'b0), .nvmc_arb_req_109 (1'b0), .nvmc_arb_req_110 (1'b0), .nvmc_arb_req_111 (1'b0),
    .nvmc_arb_req_112 (1'b0), .nvmc_arb_req_113 (1'b0), .nvmc_arb_req_114 (1'b0), .nvmc_arb_req_115 (1'b0),
    .nvmc_arb_req_116 (1'b0), .nvmc_arb_req_117 (1'b0), .nvmc_arb_req_118 (1'b0), .nvmc_arb_req_119 (1'b0),
    .nvmc_arb_req_120 (1'b0), .nvmc_arb_req_121 (1'b0), .nvmc_arb_req_122 (1'b0), .nvmc_arb_req_123 (1'b0),
    .nvmc_arb_req_124 (1'b0), .nvmc_arb_req_125 (1'b0), .nvmc_arb_req_126 (1'b0), .nvmc_arb_req_127 (1'b0)
);

endmodule
