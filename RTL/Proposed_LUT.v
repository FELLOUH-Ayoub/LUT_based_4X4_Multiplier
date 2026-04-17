
`timescale 1ns/1ps

module Proposed_LUT(
    input  wire [3:0] A,
    input  wire [3:0] B,
    output wire [7:0] P
);

    // -------------------------
    // Bit extraction
    // -------------------------
    wire a0 = A[0], a1 = A[1], a2 = A[2], a3 = A[3];
    wire b0 = B[0], b1 = B[1], b2 = B[2], b3 = B[3];

    // -------------------------
    // INIT constants
    // -------------------------
    localparam [63:0] INIT_P0P1        = 64'h78887888A0A0A0A0;
    localparam [63:0] INIT_P2          = 64'h47787878B7888888;
    localparam [63:0] INIT_P2C         = 64'hFAC0800080008000;
    localparam [63:0] INIT_P3S         = 64'hF878888878788888;
    localparam [63:0] INIT_P4S         = 64'h47B7788878887888;
    localparam [63:0] INIT_PROP0_GEN0  = 64'h7007070787787878;
    localparam [63:0] INIT_PROP1_GEN1  = 64'h4c004c00b34cb34c;
    localparam [63:0] INIT_PROP2       = 64'hF4E4A393075FAF5F;
    localparam [63:0] INIT_GEN2        = 64'h0000000008000000;
    localparam [63:0] INIT_PROP3       = 64'hFAEFAF8FFFFF7F7F;
    localparam [63:0] INIT_GEN3        = 64'h0517000000000000;

    // -------------------------
    // LUT-derived signals 
    // -------------------------
    wire P0, P1;
    wire P2;
    wire P2_c;
    wire P3_s;
    wire P4_s;

    wire Prop0, Gen0;
    wire Prop1, Gen1;
    wire Prop2, Gen2;
    wire Prop3, Gen3;

    // LUT-1 (LUT6_2): [a0,b1,b0,a1,1,1] -> O5=P0, O6=P1
    LUT6_2 #(.INIT(INIT_P0P1)) u_lut_P0P1 (
        .I0(a0), .I1(b1), .I2(b0), .I3(a1), .I4(1'b1), .I5(1'b1),
        .O5(P0), .O6(P1)
    );

    // LUT-2: [a2,b0,a0,b1,a1,b2] -> P2
    LUT6 #(.INIT(INIT_P2)) u_lut_P2 (
        .I0(a2), .I1(b0), .I2(a0), .I3(b1), .I4(a1), .I5(b2),
        .O(P2)
    );

    // LUT-3: [b2,a2,b0,a0,b1,a1] -> P2_c
    LUT6 #(.INIT(INIT_P2C)) u_lut_P2c (
        .I0(b2), .I1(a2), .I2(b0), .I3(a0), .I4(b1), .I5(a1),
        .O(P2_c)
    );

    // LUT-4: [a1,b2,a2,a0,b1,b0] -> P3_s
    LUT6 #(.INIT(INIT_P3S)) u_lut_P3s (
        .I0(a1), .I1(b2), .I2(a2), .I3(a0), .I4(b1), .I5(b0),
        .O(P3_s)
    );

    // LUT-5: [b3,a1,b1,a3,b2,a2] -> P4_s
    LUT6 #(.INIT(INIT_P4S)) u_lut_P4s (
        .I0(b3), .I1(a1), .I2(b1), .I3(a3), .I4(b2), .I5(a2),
        .O(P4_s)
    );

    // LUT-6 (LUT6_2): [b3,a0,P3_s,a3,b0,1] -> O5=Prop0, O6=Gen0
    LUT6_2 #(.INIT(INIT_PROP0_GEN0)) u_lut_Prop0Gen0 (
        .I0(b3), .I1(a0), .I2(P3_s), .I3(a3), .I4(b0), .I5(1'b1),
        .O5(Prop0), .O6(Gen0)
    );

    // LUT-7 (LUT6_2): [b0,P3_s,a3,P4_s,1,1] -> O5=Prop1, O6=Gen1
    LUT6_2 #(.INIT(INIT_PROP1_GEN1)) u_lut_Prop1Gen1 (
        .I0(b0), .I1(P3_s), .I2(a3), .I3(P4_s), .I4(1'b1), .I5(1'b1),
        .O5(Prop1), .O6(Gen1)
    );

    // LUT-8: [a2,b1,b3,a1,b2,a3] -> Prop2
    LUT6 #(.INIT(INIT_PROP2)) u_lut_Prop2 (
        .I0(a2), .I1(b1), .I2(b3), .I3(a1), .I4(b2), .I5(a3),
        .O(Prop2)
    );

    // LUT-9: [a2,b1,b3,a1,b2,a3] -> Gen2
    LUT6 #(.INIT(INIT_GEN2)) u_lut_Gen2 (
        .I0(a2), .I1(b1), .I2(b3), .I3(a1), .I4(b2), .I5(a3),
        .O(Gen2)
    );

    // LUT-10: [b2,b1,a3,a1,a2,b3] -> Prop3
    LUT6 #(.INIT(INIT_PROP3)) u_lut_Prop3 (
        .I0(b2), .I1(b1), .I2(a3), .I3(a1), .I4(a2), .I5(b3),
        .O(Prop3)
    );

    // LUT-11: [a2,b1,b2,a1,b3,a3] -> Gen3
    LUT6 #(.INIT(INIT_GEN3)) u_lut_Gen3 (
        .I0(a2), .I1(b1), .I2(b2), .I3(a1), .I4(b3), .I5(a3),
        .O(Gen3)
    );

    // --------------------------------------
    // CARRY4 #1 (main): CI=P2_c
    // O[0..3] -> P3, P4_pre, P5_pre, P6_pre
    // CO[3]   -> P7_pre
    // --------------------------------------
    wire [3:0] S_main  = {Prop3, Prop2, Prop1, Prop0};
    wire [3:0] DI_main = {Gen3 , Gen2 , Gen1 , Gen0 };

    wire [3:0] CO_main;
    wire [3:0] O_main;

    CARRY4 u_carry_main (
        .CI     (P2_c),
        .CYINIT (1'b0),
        .DI     (DI_main),
        .S      (S_main),
        .CO     (CO_main),
        .O      (O_main)
    );

    wire P3     = O_main[0];
    wire P4_pre = O_main[1];
    wire P5_pre = O_main[2];
    wire P6_pre = O_main[3];
    wire P7_pre = CO_main[3];

    // --------------------------------------
    // ORIGINAL correction CARRY4: add 4'b1001 to {P7_pre,P6_pre,P5_pre,P4_pre}.
    // --------------------------------------
    wire [3:0] X = {P7_pre, P6_pre, P5_pre, P4_pre};

    wire [3:0] S2c  = {~X[3], X[2], X[1], X[0]};
    wire [3:0] DI2c = { X[3], 1'b0, 1'b0, 1'b0};

    wire [3:0] O2c, CO2c;

    CARRY4 u_carryCorr (
        .CI     (1'b1),    // IMPORTANT: keep original
        .CYINIT (1'b0),
        .DI     (DI2c),
        .S      (S2c),
        .CO     (CO2c),
        .O      (O2c)
    );

    wire P4 = O2c[0];
    wire P5 = O2c[1];
    wire P6 = O2c[2];
    wire P7 = O2c[3];

    // -------------------------
    // Final product assembly
    // -------------------------
    assign P = {P7, P6, P5, P4, P3, P2, P1, P0};

endmodule