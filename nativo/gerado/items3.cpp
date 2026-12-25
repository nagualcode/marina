// made by nativo/conversor from html/fonte/items3.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[4];
extern const double CT13[];const double CT13[]={(-0.13),0.13,0.0};
extern const double CT14[];const double CT14[]={(-0.1),(-0.1),0.12};
extern const double CT15[];const double CT15[]={(-0.12),0.12};
extern const double CT16[];const double CT16[]={(-0.14),0.13,0.0,0.0};
extern const double CT17[];const double CT17[]={(-0.07),(-0.09),0.14,0.0};
extern const double CT18[];const double CT18[]={(-0.07),(-0.07),(-0.07),0.14};
extern const double CT19[];const double CT19[]={0.15,0.15,0.15,0.15};
extern const double CT20[];const double CT20[]={0.15,0.2,0.25};
Val D_1527=U;static Raiz R_D_1527(&D_1527);
Val YAW_1530=U;static Raiz R_YAW_1530(&YAW_1530);

static Val C_f_1675(Fn* self,const Val* a,int n){Val t_1674=self->c[0];P_push();P_at(0.0,0.0,0.12);P_sc(1.2);Go{get(PD_10360,&T[154],HH[2])}({PENV,(tru(t_1674)?t_1674:nv(0.0))});P_pop();return U;}
static Val C_f_1672(Fn* self,const Val* a,int n){Val t_1674=(n>1?a[1]:U);P_push();P_rz((-0.6453981633974483));P_basis(1.0,0.0,0.0,0.0,0.36,(-0.93),0.0,0.93,0.36);P_sc(0.3);P_at(0.0,0.0,(-0.1));dial_10430((tru(t_1674)?t_1674:nv(0.0)),clo(C_f_1675,{t_1674}),arr({nv((((tru(t_1674)?num(t_1674):0.0)*0.1)+0.5)),nv(((tru(t_1674)?num(t_1674):0.0)*1.2))}),U);P_pop();return U;}
static Fn F_f_1672=fixo(C_f_1672);
static Val C_f_1669(Fn* self,const Val* a,int n){Val t_1671=(n>1?a[1]:U);P_push();P_rz(((tru(t_1671)?num(t_1671):0.0)*0.8));P_c(cor(0x5fa8f5),0.98,0.35);P_geo(T[64].v(),0.0,0.0,(-0.2),0.24,0.24,0.36);P_c(cor(0xbfe4ff),0.95,0.6);P_geo(T[64].v(),0.0,0.0,(-0.08),0.13,0.13,0.26);P_pop();P_glow(0.0,0.0,0.0,0.6,cor(0x9fd8ff),(0.45+(0.12*std::sin(((tru(t_1671)?num(t_1671):0.0)*3.0)))));return U;}
static Fn F_f_1669=fixo(C_f_1669);
static Val C_f_1666(Fn* self,const Val* a,int n){P_push();P_rz(0.4);{int32_t k_1668=0;for(;(k_1668<3);({(k_1668++);})){P_c(pick(617,3,k_1668),0.72);P_box(0.0,0.0,((-0.16)+(double(k_1668)*0.075)),(0.46-(0.03*double(k_1668))),(0.36-(0.02*double(k_1668))),0.085,0.04);}}P_c(cor(0xffd9e4),0.72);P_cap(0.2,(-0.14),(-0.02),0.28,(-0.1),(-0.2),0.05,0.03);P_cap(0.2,0.1,(-0.02),0.27,0.14,(-0.18),0.05,0.03);P_c(cor(0xffcb4a),0.8);P_at(0.0,0.0,0.08);bow_1627(cor(0xe8485a));P_pop();return U;}
static Fn F_f_1666=fixo(C_f_1666);
static Val C_f_1663(Fn* self,const Val* a,int n){P_push();P_ry(1.0);P_c(cor(0xc3ccd6),0.95);{int32_t k_1665=0;for(;(k_1665<4);({(k_1665++);})){P_tor(0.0,0.0,((-0.03)+(double(k_1665)*0.02)),(0.2+(0.012*double(imod(k_1665,2)))),0.011);}}P_cap(0.2,0.0,0.02,0.32,0.1,0.02,0.011);P_c(cor(0xc9a24a),0.9);P_tor((-0.2),0.0,0.0,0.035,0.02);P_c(cor(0xc9573f),0.5);P_box(0.0,0.21,(-0.05),0.1,0.05,0.1,0.015);P_pop();return U;}
static Fn F_f_1663=fixo(C_f_1663);
static Val C_f_1661(Fn* self,const Val* a,int n){P_c(cor(0xe6b45a),0.96,0.1);P_cyl(0.0,0.0,(-0.26),0.15,0.15,0.3,0.04);P_cyl(0.0,0.0,0.03,0.15,0.06,0.09,0.02);P_c(cor(0xfff6e2),0.4);P_cyl(0.0,0.0,(-0.2),0.153,0.153,0.16,0.01);P_c(cor(0xc9573f),0.5);P_push();P_at(0.152,0.0,(-0.12));P_ry(1.5707963267948966);P_geo(T[56].v(),0.0,0.0,0.0,0.05,0.05,0.01);P_pop();P_c(cor(0xa8743f),0.4);P_cyl(0.0,0.0,0.11,0.055,0.06,0.09,0.015);return U;}
static Fn F_f_1661=fixo(C_f_1661);
static Val C_f_1658(Fn* self,const Val* a,int n){P_push();P_ry(0.95);P_rz((-0.12));P_c(cor(0xf3d9c0),0.35);P_box(0.0,0.0,0.0,0.3,0.52,0.025,0.02);P_c(cor(0xc9573f),0.4);P_box((-0.08),0.0,0.024,0.05,0.44,0.006,0.002);P_c(cor(0x6a4a3a),0.4);{int32_t k_1660=0;for(;(k_1660<3);({(k_1660++);})){P_box((0.0+(double(k_1660)*0.045)),(-0.03),0.024,0.018,(0.32-(double(k_1660)*0.06)),0.006,0.002);}}P_c(cor(0x8a6a5a),0.3);P_cyl(0.08,0.2,0.018,0.03,0.03,0.012,0.002);P_pop();return U;}
static Fn F_f_1658=fixo(C_f_1658);
static Val C_f_1654(Fn* self,const Val* a,int n){Val t_1656=(n>1?a[1]:U);P_c(cor(0xc9a24a),0.92);P_cyl(0.0,0.0,(-0.27),0.07,0.085,0.14,0.015);{int32_t k_1657=0;for(;(k_1657<3);({(k_1657++);})){P_tor(0.0,0.0,((-0.24)+(double(k_1657)*0.042)),0.084,0.011);}}P_c(cor(0xffe9a8),0.9,1.0);P_sph(0.0,0.0,0.06,0.19,0.19,0.2);P_cyl(0.0,0.0,(-0.14),0.08,0.15,0.12,0.02);P_glow(0.0,0.0,0.06,0.6,cor(0xffe9a8),0.7);return U;}
static Fn F_f_1654=fixo(C_f_1654);
static Val C_f_1650(Fn* self,const Val* a,int n){Val t_1652=(n>1?a[1]:U);P_c(cor(0xc9a24a),0.92);P_cyl(0.0,0.0,(-0.27),0.07,0.085,0.14,0.015);{int32_t k_1653=0;for(;(k_1653<3);({(k_1653++);})){P_tor(0.0,0.0,((-0.24)+(double(k_1653)*0.042)),0.084,0.011);}}P_c(cor(0xdcebf2),0.98,0.12);P_sph(0.0,0.0,0.06,0.19,0.19,0.2);P_cyl(0.0,0.0,(-0.14),0.08,0.15,0.12,0.02);P_c(cor(0xc9862a),0.6,0.3);P_cap((-0.05),0.0,(-0.06),(-0.03),0.0,0.07,0.009);P_cap(0.05,0.0,(-0.06),0.03,0.0,0.07,0.009);P_cap((-0.03),0.0,0.07,0.03,0.0,0.07,0.009);return U;}
static Fn F_f_1650=fixo(C_f_1650);
static Val C_f_1648(Fn* self,const Val* a,int n){P_push();P_ry(0.95);P_rz(0.08);P_c(cor(0xfff6e6),0.35);P_box(0.0,0.0,0.0,0.42,0.5,0.03,0.01);P_c(cor(0xc9a878),0.3);P_box((-0.02),0.0,0.028,0.32,0.42,0.008,0.003);P_c(cor(0x8a6a48),0.3);P_cyl((-0.06),0.0,0.034,0.05,0.05,0.008,0.002);P_box(0.05,0.0,0.034,0.13,0.1,0.008,0.01);P_c(cor(0x4fae5a),0.6);P_sph((-0.09),0.06,0.045,0.026,0.03,0.012);P_sph((-0.09),(-0.06),0.045,0.026,0.03,0.012);P_pop();return U;}
static Fn F_f_1648=fixo(C_f_1648);
static Val C_f_1646(Fn* self,const Val* a,int n){P_push();P_rz(0.35);P_c(cor(0xc9965a),0.35);P_box(0.0,0.0,(-0.16),0.44,0.36,0.24,0.03);P_c(cor(0xefe0c0),0.4);P_box(0.0,0.0,(-0.165),0.06,0.37,0.25,0.01);P_box(0.0,0.0,(-0.165),0.45,0.06,0.25,0.01);P_at(0.0,0.0,0.11);bow_1627(cor(0xd8404a));P_pop();return U;}
static Fn F_f_1646=fixo(C_f_1646);
static Val C_f_1644(Fn* self,const Val* a,int n){P_push();P_at((-0.02),0.0,(-0.12));P_ry(0.32);P_rx(0.12);Go{get(PPL_43,&T[153],HH[1])}({(P_at(0.0,0.0,(-0.08)),PENV),nv(0.21)});P_pop();return U;}
static Fn F_f_1644=fixo(C_f_1644);
static Val C_f_1639(Fn* self,const Val* a,int n){P_push();P_rz(0.5);P_ry(0.2);P_c(cor(0x8fb0c4),0.92);P_sph(0.0,0.0,0.0,0.27,0.075,0.105);P_c(cor(0xe6f0f4),0.85);P_sph(0.02,0.0,(-0.035),0.23,0.07,0.075);P_c(cor(0x5f86a0),0.85);P_push();P_at((-0.3),0.0,0.0);P_ry(1.5707963267948966);P_geo(T[59].v(),0.0,0.0,(-0.015),0.13,0.09,0.03);P_pop();P_c(cor(0x2a3a4a),0.6);{int32_t k_1641=0;for(;(k_1641<4);({(k_1641++);})){{for(int32_t t273_=0;t273_<2;t273_++){int32_t s_1642=(CT2[t273_]);P_sph(((-0.08)+(double(k_1641)*0.07)),(double(s_1642)*0.062),0.045,0.012);}}}}{for(int32_t t274_=0;t274_<2;t274_++){int32_t s_1643=(CT2[t274_]);P_c(cor(0xfffdf0),0.8);P_sph(0.19,(double(s_1643)*0.055),0.02,0.028,0.018,0.028);P_c(cor(0x1a1a22),1.0);P_sph(0.195,(double(s_1643)*0.068),0.02,0.014,0.01,0.014);}}P_pop();return U;}
static Fn F_f_1639=fixo(C_f_1639);
static Val C_f_1634(Fn* self,const Val* a,int n){P_push();P_ry(0.75);{int32_t k_1636=0;for(;(k_1636<7);({(k_1636++);})){double a_1637=(double((k_1636-3))*0.42);double r_1638=(0.055+(0.06*std::cos((a_1637*0.95))));P_c(((imod(k_1636,2)!=0)?cor(0xe29a3c):cor(0xd98a30)),0.62);P_push();P_at(((std::cos(a_1637)*0.24)-0.16),(std::sin(a_1637)*0.27),0.0);P_rz(a_1637);P_sph(0.0,0.0,0.0,(r_1638*1.25),0.085,(r_1638*1.15));P_pop();P_c(cor(0xf6c878),0.6);P_push();P_at(((std::cos(a_1637)*0.24)-0.16),(std::sin(a_1637)*0.27),(r_1638*0.72));P_rz(a_1637);P_sph(0.0,0.0,0.0,(r_1638*0.8),0.03,0.03);P_pop();}}P_pop();return U;}
static Fn F_f_1634=fixo(C_f_1634);
static Val C_f_1631(Fn* self,const Val* a,int n){Val t_1633=(n>1?a[1]:U);P_push();P_rz(1.5707963267948966);P_sc(1.15);P_at(0.0,0.0,0.04);Go{get(OB_10358,&T[152],HH[0])}({PENV,(tru(t_1633)?t_1633:nv(0.0))});P_pop();return U;}
static Fn F_f_1631=fixo(C_f_1631);
static Val C_f_1624(Fn* self,const Val* a,int n){Val t_1626=(n>1?a[1]:U);P_push();P_ry(1.05);P_rz((std::sin(((tru(t_1626)?num(t_1626):0.0)*1.4))*0.12));P_c(cor(0xffc93a),0.75,0.4);P_geo(T[54].v(),0.0,0.0,(-0.08),0.33,0.33,0.16);P_c(cor(0xfff0a8),0.7,0.55);P_geo(T[54].v(),0.0,0.0,(-0.03),0.2,0.2,0.13);P_pop();P_glow(0.0,0.0,0.0,0.62,cor(0xffe27a),0.5);return U;}
static Fn F_f_1624=fixo(C_f_1624);
static Val C_f_1619(Fn* self,const Val* a,int n){Val t_1621=(n>1?a[1]:U);P_push();P_rz((-0.7));P_ry(1.5707963267948966);P_rz(((tru(t_1621)?num(t_1621):0.0)*1.1));P_c(cor(0xffcb4a),0.92);P_cyl(0.0,0.0,(-0.27),0.17,0.17,0.54,0.02);P_c(cor(0xb9861e),0.8);P_cyl(0.0,0.0,(-0.3),0.06,0.06,0.6,0.015);P_tor(0.0,0.0,(-0.25),0.17,0.014);P_tor(0.0,0.0,0.25,0.17,0.014);P_c(cor(0xfffbe8),0.85,0.15);{int32_t k_1622=0;for(;(k_1622<26);({(k_1622++);})){double a_1623=(double(k_1622)*2.4);P_sph((std::cos(a_1623)*0.172),(std::sin(a_1623)*0.172),((-0.21)+(mod((double(k_1622)*7.0),13.0)*0.034)),0.014);}}P_pop();return U;}
static Fn F_f_1619=fixo(C_f_1619);
static Val C_f_1611(Fn* self,const Val* a,int n){Val q_1613=NIL;P_c(cor(0xffcb4a),0.95);{int32_t i_1614=0;for(;(i_1614<=68);({(i_1614++);})){double a_1615=(double(i_1614)*0.4);double z_1616=((-0.26)+(double(i_1614)*0.00764));Val c_1618=arr({nv((std::cos(a_1615)*0.17)),nv((std::sin(a_1615)*0.17)),nv(z_1616)});if(tru(q_1613)){P_lod((-1.0));({Buf t269_;t269_.all(q_1613);t269_.all(c_1618);t269_.one(nv(0.027));P_cap(t269_.n(0),t269_.n(1),t269_.n(2),t269_.n(3),t269_.n(4),t269_.n(5),t269_.n(6),t269_.n(7));});}(q_1613=c_1618);}}P_lod(0.0);return U;}
static Fn F_f_1611=fixo(C_f_1611);
static Val C_f_1609(Fn* self,const Val* a,int n){P_push();P_ry((-0.5));P_rz((-0.2));P_c(cor(0xffcb4a),0.92);P_cap(0.0,(-0.24),(-0.06),0.0,0.1,(-0.06),0.042,0.04);P_cap(0.0,0.1,(-0.06),0.0,0.1,0.16,0.036);P_sph(0.0,(-0.24),(-0.06),0.075);P_c(cor(0xef4f48),0.75);P_cap(0.0,0.1,0.14,0.0,0.1,0.26,0.066,0.066);P_pop();return U;}
static Fn F_f_1609=fixo(C_f_1609);
static Val C_f_1604(Fn* self,const Val* a,int n){P_push();P_ry(1.0);P_c(cor(0xe09a3e),0.55);P_geo(T[54].v(),0.0,0.0,(-0.08),0.32,0.32,0.15);P_c(cor(0xffcf80),0.5);P_geo(T[54].v(),0.0,0.0,(-0.04),0.26,0.26,0.135);P_c(cor(0xfffaf0),0.6);{int32_t k_1606=0;for(;(k_1606<9);({(k_1606++);})){double a_1607=(double(k_1606)*2.4);double r_1608=(0.05+(double(imod(k_1606,4))*0.04));P_sph((std::cos(a_1607)*r_1608),(std::sin(a_1607)*r_1608),0.1,0.013);}}P_pop();P_glow(0.0,0.0,0.0,0.42,cor(0xffdf8a),0.25);return U;}
static Fn F_f_1604=fixo(C_f_1604);
static Val C_f_1600(Fn* self,const Val* a,int n){Val t_1602=(n>1?a[1]:U);P_push();P_ry(1.0);P_rz(((tru(t_1602)?num(t_1602):0.0)*1.6));P_c(cor(0x221648),0.95);P_cyl(0.0,0.0,(-0.02),0.31,0.31,0.04,0.012);P_c(cor(0x4a3a7a),0.95);{for(int32_t t268_=0;t268_<3;t268_++){double r_1603=(CT20[t268_]);P_tor(0.0,0.0,0.021,r_1603,0.005);}}P_c(cor(0xff7ff0),0.7,0.25);P_cyl(0.0,0.0,(-0.024),0.115,0.115,0.05,0.01);P_c(cor(0xffe27a),0.6,0.2);P_geo(T[55].v(),0.0,0.0,0.024,0.06,0.06,0.01);P_c(T[151].v(),0.5);P_cyl(0.0,0.0,0.02,0.018,0.018,0.02,0.004);P_pop();return U;}
static Fn F_f_1600=fixo(C_f_1600);
static Val C_f_1597(Fn* self,const Val* a,int n){Val t_1599=(n>1?a[1]:U);P_at(0.0,0.0,(std::sin(((tru(t_1599)?num(t_1599):0.0)*3.0))*0.02));P_c(cor(0xff8ad8),0.98,0.12);P_sph(0.0,0.0,0.0,0.24);P_c(cor(0xffd0f0),0.98,0.2);P_sph((-0.02),0.0,0.02,0.15);P_c(cor(0x7ff0c8),0.6);P_push();P_at(0.0,0.0,0.23);P_rz(0.8);P_ry((-0.6));P_geo(T[57].v(),0.1,0.0,0.0,0.13,0.13,0.03);P_pop();P_push();P_at(0.0,0.0,0.23);P_rz(3.4);P_ry((-0.6));P_geo(T[57].v(),0.1,0.0,0.0,0.11,0.11,0.03);P_pop();P_c(cor(0xffffff),0.9,0.5);P_sph(0.12,(-0.1),0.13,0.03);P_glow(0.0,0.0,0.0,0.42,cor(0xff9ae0),0.3);return U;}
static Fn F_f_1597=fixo(C_f_1597);
static Val C_f_1594(Fn* self,const Val* a,int n){P_push();P_ry(0.9);P_rz(0.05);P_c(cor(0xfff6e6),0.35);P_box(0.0,0.0,0.0,0.44,0.62,0.035,0.015);P_c(cor(0xf3e2c8),0.35);{for(int32_t t265_=0;t265_<2;t265_++){int32_t s_1596=(CT2[t265_]);P_cap((-0.2),(double(s_1596)*0.28),0.036,0.02,0.0,0.045,0.012);}}P_c(cor(0xef4f48),0.8);P_cyl(0.02,0.0,0.03,0.07,0.066,0.03,0.012);P_geo(T[56].v(),0.02,0.0,0.055,0.035,0.035,0.012);P_pop();return U;}
static Fn F_f_1594=fixo(C_f_1594);
static Val C_f_1592(Fn* self,const Val* a,int n){P_push();P_rz((-0.6653981633974483));P_at(0.0,0.0,(-0.02));P_rx((-1.15));P_rz(3.141592653589793);P_c(cor(0xff9d90),0.6);P_geo(T[75].v(),0.0,0.0,(-0.05),0.4,0.4,0.4);P_c(cor(0xe07a6c),0.5);P_sph(0.0,(-0.185),0.03,0.1,0.055,0.06);P_pop();return U;}
static Fn F_f_1592=fixo(C_f_1592);
static Val C_f_1589(Fn* self,const Val* a,int n){Val t_1591=(n>1?a[1]:U);return lantern_1542(true,t_1591);}
static Fn F_f_1589=fixo(C_f_1589);
static Val C_f_1586(Fn* self,const Val* a,int n){Val t_1588=(n>1?a[1]:U);return lantern_1542(false,t_1588);}
static Fn F_f_1586=fixo(C_f_1586);
static Val C_f_1583(Fn* self,const Val* a,int n){Val t_1585=(n>1?a[1]:U);feather_1533(cor(0x8fd0ff),cor(0xffffff));P_glow(0.0,0.0,0.05,0.4,cor(0x9fdcff),(0.35+(0.15*std::sin(((tru(t_1585)?num(t_1585):0.0)*3.0)))));return U;}
static Fn F_f_1583=fixo(C_f_1583);
static Val C_f_1581(Fn* self,const Val* a,int n){return feather_1533(cor(0xfffaf0),cor(0xd9c39a));}
static Fn F_f_1581=fixo(C_f_1581);
static Val C_f_1572(Fn* self,const Val* a,int n){{for(int32_t t263_=0;t263_<4;t263_++){double x_1574=(CT16[t263_]);double y_1575=(CT17[t263_]);double z_1576=(CT18[t263_]);double r_1577=(CT19[t263_]);{P_c(cor(0xdc9444),0.55);P_sph(x_1574,y_1575,z_1576,r_1577,r_1577,(r_1577*0.92));P_c(cor(0xf6c987),0.45);P_sph(x_1574,y_1575,(z_1576+0.03),(r_1577*0.86),(r_1577*0.86),(r_1577*0.76));P_c(cor(0xfffaf0),0.5);{int32_t k_1578=0;for(;(k_1578<9);({(k_1578++);})){double a_1579=((double(k_1578)*2.4)+(x_1574*9.0));double b_1580=(0.35+(double(imod(k_1578,3))*0.3));P_sph((x_1574+(((std::cos(a_1579)*r_1577)*std::sin(b_1580))*0.96)),(y_1575+(((std::sin(a_1579)*r_1577)*std::sin(b_1580))*0.96)),(z_1576+((std::cos(b_1580)*r_1577)*0.93)),0.013);}}}}}return U;}
static Fn F_f_1572=fixo(C_f_1572);
static Val C_f_1566(Fn* self,const Val* a,int n){P_c(cor(0xf0b95e),0.55);P_sph(0.0,0.0,(-0.04),0.28,0.28,0.2);P_c(cor(0xffd98e),0.5);P_sph(0.0,0.0,0.03,0.23,0.23,0.15);{int32_t k_1568=0;for(;(k_1568<4);({(k_1568++);})){P_c(cor(0xc98238),0.4);P_push();P_rz((((double(k_1568)*3.141592653589793)/4.0)+0.3));P_cap((-0.14),0.0,0.155,0.14,0.0,0.155,0.013);P_pop();}}P_c(cor(0xfff3cf),0.35);{int32_t k_1569=0;for(;(k_1569<9);({(k_1569++);})){double a_1570=(double(k_1569)*2.4);double r_1571=(0.08+(double(imod(k_1569,4))*0.04));P_sph((std::cos(a_1570)*r_1571),(std::sin(a_1570)*r_1571),(0.17-(r_1571*0.28)),0.016);}}return U;}
static Fn F_f_1566=fixo(C_f_1566);
static Val C_f_1557(Fn* self,const Val* a,int n){P_push();P_rz((-0.5));{for(int32_t t261_=0;t261_<3;t261_++){double y_1559=(CT13[t261_]);double z_1560=(CT14[t261_]);{P_push();P_at((-0.24),y_1559,z_1560);P_ry(1.5707963267948966);P_c(cor(0xa9744a),0.35);P_pat(2.0);P_cyl(0.0,0.0,0.0,0.125,0.125,0.48,0.02);P_pat(0.0);P_c(cor(0xf0d3a0),0.4);P_cyl(0.0,0.0,0.47,0.1,0.1,0.02,0.004);P_c(cor(0xc9a070),0.4);P_tor(0.0,0.0,0.49,0.055,0.007);P_c(cor(0xf0d3a0),0.4);P_cyl(0.0,0.0,(-0.01),0.1,0.1,0.02,0.004);P_pop();}}}P_c(cor(0xefe0b4),0.4);{for(int32_t t262_=0;t262_<2;t262_++){double x_1561=(CT15[t262_]);{int32_t k_1562=0;for(;(k_1562<12);({(k_1562++);})){double a_1563=(double(k_1562)*0.5236);double b_1564=(a_1563+0.5236);P_cap(x_1561,(std::cos(a_1563)*0.275),(((std::sin(a_1563)*0.275)*0.86)-0.02),x_1561,(std::cos(b_1564)*0.275),(((std::sin(b_1564)*0.275)*0.86)-0.02),0.016);}}}}P_pop();return U;}
static Fn F_f_1557=fixo(C_f_1557);
static Val C_f_1555(Fn* self,const Val* a,int n){P_push();P_ry(0.55);P_rz(0.2);P_c(cor(0xc98f5c),0.5);P_pat(2.0);P_cap(0.0,0.0,(-0.34),0.0,0.0,0.3,0.034,0.028);P_pat(0.0);P_c(cor(0xef4f48),0.6);P_cyl(0.0,0.0,(-0.2),0.04,0.04,0.08,0.01);P_c(cor(0xc3ccd6),0.95);P_push();P_at(0.0,0.0,0.2);P_rx(1.5707963267948966);P_geo(T[66].v(),0.1,0.0,(-0.035),0.26,0.24,0.07);P_pop();P_c(cor(0xeef3f8),0.98);P_push();P_at(0.22,0.0,0.2);P_rx(1.5707963267948966);P_geo(T[66].v(),0.0,0.0,(-0.02),0.07,0.3,0.04);P_pop();P_c(cor(0x8f99a6),0.9);P_box((-0.06),0.0,0.13,0.08,0.09,0.14,0.02);P_pop();return U;}
static Fn F_f_1555=fixo(C_f_1555);
static Val C_f_1553(Fn* self,const Val* a,int n){return orange_1550(0.26);}
static Fn F_f_1553=fixo(C_f_1553);

Val feather_1533(Val c1_1535,Val c2_1536){P_push();P_ry(0.5);P_rx(0.2);P_c(c2_1536,0.5);P_cap(0.0,0.0,(-0.34),0.0,0.0,0.26,0.012,0.006);{int32_t i_1537=0;for(;(i_1537<9);({(i_1537++);})){double u_1538=(double(i_1537)/8.0);double z_1539=((-0.16)+(u_1538*0.42));double w_1540=(0.115*std::pow(std::sin((jmin(1.0,(0.18+(u_1538*0.86)))*3.141592653589793)),0.7));{for(int32_t t258_=0;t258_<2;t258_++){int32_t s_1541=(CT2[t258_]);P_push();P_at(0.0,0.0,z_1539);P_rx(((-double(s_1541))*0.62));P_c(((imod(i_1537,2)!=0)?c1_1535:j_shade(c1_1535,0.95)),0.4);P_sph(0.0,((double(s_1541)*w_1540)*0.62),0.02,0.014,(w_1540*0.72),0.034);P_pop();}}}}P_c(c1_1535,0.4);P_sph(0.0,0.0,0.29,0.014,0.03,0.05);P_pop();return U;}
Val lantern_1542(bool lit_1544,Val t_1545){P_c(cor(0x4a4f5c),0.75);P_cyl(0.0,0.0,(-0.3),0.17,0.15,0.07,0.025);P_cyl(0.0,0.0,0.13,0.15,0.08,0.07,0.025);P_push();P_at(0.0,0.0,0.25);P_ry(1.5707963267948966);P_tor(0.0,0.0,0.0,0.085,0.017);P_pop();{int32_t k_1546=0;for(;(k_1546<4);({(k_1546++);})){double a_1547=(((double(k_1546)*3.141592653589793)/2.0)+0.78);P_cap((std::cos(a_1547)*0.135),(std::sin(a_1547)*0.135),(-0.24),(std::cos(a_1547)*0.135),(std::sin(a_1547)*0.135),0.15,0.014);}}P_c((lit_1544?cor(0xf6ffc8):cor(0xcfe4ee)),0.95,(lit_1544?0.75:0.05));P_cyl(0.0,0.0,(-0.235),0.118,0.118,0.37,0.03);if(lit_1544){{int32_t k_1548=0;for(;(k_1548<5);({(k_1548++);})){double a_1549=(((tru(t_1545)?num(t_1545):0.0)*1.6)+(double(k_1548)*1.257));P_c(cor(0xffffe0),0.4,1.0);P_sph((std::cos(a_1549)*0.125),(std::sin(a_1549)*0.125),((-0.06)+(std::sin(((a_1549*2.0)+double(k_1548)))*0.09)),0.024);P_glow((std::cos(a_1549)*0.125),(std::sin(a_1549)*0.125),((-0.06)+(std::sin(((a_1549*2.0)+double(k_1548)))*0.09)),0.14,cor(0xe8ff9a),0.6);}}P_glow(0.0,0.0,(-0.05),0.52,cor(0xe8ff9a),0.35);}return U;}
Val orange_1550(double r_1552){P_c(cor(0xff9422),0.62);P_sph(0.0,0.0,0.0,r_1552,r_1552,(r_1552*0.95));P_c(cor(0x58a844),0.5);P_push();P_at(0.0,0.0,(r_1552*0.9));P_rz(0.6);P_ry((-0.5));P_geo(T[57].v(),(r_1552*0.5),0.0,0.0,(r_1552*0.55),(r_1552*0.55),(r_1552*0.12));P_pop();P_c(cor(0x6a4a2a),0.4);P_cyl(0.0,0.0,(r_1552*0.86),(r_1552*0.07),(r_1552*0.06),(r_1552*0.16),0.005);return U;}
Val bow_1627(Val c_1629){P_c(c_1629,0.5);P_sph(0.0,0.0,0.0,0.05,0.05,0.04);{for(int32_t t260_=0;t260_<2;t260_++){int32_t s_1630=(CT2[t260_]);P_push();P_at(0.0,0.0,0.0);P_rz(((double(s_1630)*1.2)+0.8));P_sph(0.1,0.0,0.01,0.1,0.055,0.035);P_pop();}}return U;}
Val draw_1676(Val k_1678,Val t_1679){Val f_1680=idx(D_1527,k_1678);if(tru(f_1680)){P_push();Go{f_1680}({PENV,t_1679});P_pop();}return U;}

void init_items3(){








D_1527=({Val t256_=objn(KS33,18);Val* q=t256_.obj()->v;q[0]=fnv(&F_f_1553);q[1]=fnv(&F_f_1555);q[2]=fnv(&F_f_1557);q[3]=fnv(&F_f_1566);q[4]=fnv(&F_f_1572);q[5]=fnv(&F_f_1581);q[6]=fnv(&F_f_1583);q[7]=fnv(&F_f_1586);q[8]=fnv(&F_f_1589);q[9]=fnv(&F_f_1592);q[10]=fnv(&F_f_1594);q[11]=fnv(&F_f_1597);q[12]=fnv(&F_f_1600);q[13]=fnv(&F_f_1604);q[14]=fnv(&F_f_1609);q[15]=fnv(&F_f_1611);q[16]=fnv(&F_f_1619);q[17]=fnv(&F_f_1624);t256_;});



oas{D_1527}({({Val t257_=objn(KS34,14);Val* q=t257_.obj()->v;q[0]=fnv(&F_f_1631);q[1]=fnv(&F_f_1634);q[2]=fnv(&F_f_1639);q[3]=fnv(&F_f_1644);q[4]=fnv(&F_f_1646);q[5]=fnv(&F_f_1648);q[6]=fnv(&F_f_1650);q[7]=fnv(&F_f_1654);q[8]=fnv(&F_f_1658);q[9]=fnv(&F_f_1661);q[10]=fnv(&F_f_1663);q[11]=fnv(&F_f_1666);q[12]=fnv(&F_f_1669);q[13]=fnv(&F_f_1672);t257_;})});

YAW_1530=objc(KS35,612,5);






}
