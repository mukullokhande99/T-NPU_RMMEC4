`timescale 1ns / 1ps
module rmm4ec (
input logic [3:0] A,
input logic [3:0] B,
input logic rmmec, //0-MM , 1 EC
input logic simd24, //0- 4 bit, 1-2 bit
output logic [7:0] pp,
output logic [3:0] EMax,
output logic [3:0] OE1,
output logic [3:0] OE2
);
logic [1:0] A0, B0;
logic [1:0] A1, B1;
logic [1:0] A2, B2;
logic [1:0] A3, B3;
logic [3:0] pp0,pp1,pp2,pp3;
logic [1:0] Em0,Em1,Em2,Em3;
logic [1:0] oe10,oe11,oe12,oe13;
logic [1:0] oe20,oe21,oe22,oe23;
logic [7:0] A4, B4;
logic [7:0] A5, B5;

logic [8:0] S0,S1;

always_comb
begin
case(rmmec)

1'b1:
begin
A3 = A[3:2];
B3 = B[3:2];

A0 = A[1:0];
B0 = B[1:0];

A1 = oe13;
B1 = oe23;

A2 = oe10;
B2 = oe20;

if (Em3[1]|Em3[0] == 1'b0)
if(Em0[1]|Em0[0] == 1'b0)


begin
EMax = 4'b0;
OE1 = 4'b0;
OE2 = 4'b0;

end

else

begin
EMax = {2'b0, Em0};
OE1 = {2'b0,oe10};
OE2 = {2'b0,oe20};

end

else
begin
if (Em1[1]|Em1[0] == 1'b0)
begin
EMax = {Em3,Em0};
OE1 = {2'b0,oe10};
OE2 = {2'b0,oe20};

end

else

begin
EMax= (oe13 == 2'b00)? A: B;
OE1= (oe13 == 2'b00)? 4'b0: S1;
OE2= (oe13 == 2'b00)? S0: 4'b0;

end

end

A4 = {4'b0, A};
B4 = {4'b0, B};

A5 = {4'b0, B};
B5 = {4'b0, A};

end

default:
begin
if (~simd24)
begin
A0 = A[1:0];
B0 = B[1:0];

A1 = A[3:2];
B1 = B[1:0];

A2 =A[1:0];
B2 = B[3:2];

A3 = A[3:2];
B3 = B[3:2];

A4 = {pp3, pp0};
B4 = S1[7:0];

A5 = {2'b0, pp1, 2'b0};
B5 = {2'b0, pp2, 2'b0};

pp= S0[7:0];

end

else
begin
A1 = A[3:2];
B1 = B[1:0];

A2 = A[1:0];
B2 = B[3:2];

A4 = {4'b0, pp1};
B4 = {4'b0, pp2};

pp= S0[7:0];

end

end

endcase

end

rmm2ec block0 (
.A(A0),
.B(B0),
.pp(pp0),
.EMax(Em0),
.OE1(oe10),
.OE2(oe20));

rmm2ec block1 (
.A(A1),
.B(B1),
.pp(pp1),
.EMax(Em1),
.OE1(oe11),
.OE2(oe21)
);

rmm2ec block2 (
.A(A2),
.B(B2),
.pp(pp2),
.EMax(Em2),
.OE1(oe12),
.OE2(oe22)
);
rmm2ec block3 (
.A(A3),
.B(B3),
.pp(pp3),
.EMax(Em3),
.OE1(oe13),
.OE2(oe23)
);

// assign mul_out= pp0 + (pp1+pp2) << 1+pp3 << 2;

add_sub add0 (
.A(A4),
.B(B4),
.addsuben(rmmec?1'b1:1'b0),
.S(S0)
);


add_sub add1 (
.A(A5),
.B(B5),
.addsuben(rmmec?1'b1:1'b0),
.S(S1)
);
endmodule