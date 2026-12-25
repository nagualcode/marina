// made by nativo/conversor from html/fonte/items3.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[4];
extern const int32_t CT12[];const int32_t CT12[]={-1,1};
extern const double CT13[];const double CT13[]={(-0.13),0.13,0.0};
extern const double CT14[];const double CT14[]={(-0.1),(-0.1),0.12};
extern const double CT15[];const double CT15[]={(-0.12),0.12};
extern const double CT16[];const double CT16[]={(-0.14),0.13,0.0,0.0};
extern const double CT17[];const double CT17[]={(-0.07),(-0.09),0.14,0.0};
extern const double CT18[];const double CT18[]={(-0.07),(-0.07),(-0.07),0.14};
extern const double CT19[];const double CT19[]={0.15,0.15,0.15,0.15};
extern const double CT20[];const double CT20[]={0.15,0.2,0.25};
Val D_1816=U;static Raiz R_D_1816(&D_1816);
Val YAW_1819=U;static Raiz R_YAW_1819(&YAW_1819);

static Val C_f_1964(Fn* self,const Val* a,int n){Val t_1963=self->c[0];P_push();P_at(0.0,0.0,0.12);P_sc(1.2);Go{get(PD_10649,&T[164],HH[2])}({PENV,(tru(t_1963)?t_1963:nv(0.0))});P_pop();return U;}
static Val C_f_1961(Fn* self,const Val* a,int n){Val t_1963=(n>1?a[1]:U);P_push();P_rz((-0.6453981633974483));P_basis(1.0,0.0,0.0,0.0,0.36,(-0.93),0.0,0.93,0.36);P_sc(0.3);P_at(0.0,0.0,(-0.1));dial_10719((tru(t_1963)?t_1963:nv(0.0)),clo(C_f_1964,{t_1963}),arr({nv((((tru(t_1963)?num(t_1963):0.0)*0.1)+0.5)),nv(((tru(t_1963)?num(t_1963):0.0)*1.2))}),U);P_pop();return U;}
static Fn F_f_1961=fixo(C_f_1961);
static Val C_f_1958(Fn* self,const Val* a,int n){Val t_1960=(n>1?a[1]:U);P_push();P_rz(((tru(t_1960)?num(t_1960):0.0)*0.8));P_c(cor(0x5fa8f5),0.98,0.35);P_geo(T[69].v(),0.0,0.0,(-0.2),0.24,0.24,0.36);P_c(cor(0xbfe4ff),0.95,0.6);P_geo(T[69].v(),0.0,0.0,(-0.08),0.13,0.13,0.26);P_pop();P_glow(0.0,0.0,0.0,0.6,cor(0x9fd8ff),(0.45+(0.12*std::sin(((tru(t_1960)?num(t_1960):0.0)*3.0)))));return U;}
static Fn F_f_1958=fixo(C_f_1958);
static Val C_f_1955(Fn* self,const Val* a,int n){P_push();P_rz(0.4);{int32_t k_1957=0;for(;(k_1957<3);({(k_1957++);})){P_c(pick(860,3,k_1957),0.72);P_box(0.0,0.0,((-0.16)+(double(k_1957)*0.075)),(0.46-(0.03*double(k_1957))),(0.36-(0.02*double(k_1957))),0.085,0.04);}}P_c(cor(0xffd9e4),0.72);P_cap(0.2,(-0.14),(-0.02),0.28,(-0.1),(-0.2),0.05,0.03);P_cap(0.2,0.1,(-0.02),0.27,0.14,(-0.18),0.05,0.03);P_c(cor(0xffcb4a),0.8);P_at(0.0,0.0,0.08);bow_1916(cor(0xe8485a));P_pop();return U;}
static Fn F_f_1955=fixo(C_f_1955);
static Val C_f_1952(Fn* self,const Val* a,int n){P_push();P_ry(1.0);P_c(cor(0xc3ccd6),0.95);{int32_t k_1954=0;for(;(k_1954<4);({(k_1954++);})){P_tor(0.0,0.0,((-0.03)+(double(k_1954)*0.02)),(0.2+(0.012*double(imod(k_1954,2)))),0.011);}}P_cap(0.2,0.0,0.02,0.32,0.1,0.02,0.011);P_c(cor(0xc9a24a),0.9);P_tor((-0.2),0.0,0.0,0.035,0.02);P_c(cor(0xc9573f),0.5);P_box(0.0,0.21,(-0.05),0.1,0.05,0.1,0.015);P_pop();return U;}
static Fn F_f_1952=fixo(C_f_1952);
static Val C_f_1950(Fn* self,const Val* a,int n){P_c(cor(0xe6b45a),0.96,0.1);P_cyl(0.0,0.0,(-0.26),0.15,0.15,0.3,0.04);P_cyl(0.0,0.0,0.03,0.15,0.06,0.09,0.02);P_c(cor(0xfff6e2),0.4);P_cyl(0.0,0.0,(-0.2),0.153,0.153,0.16,0.01);P_c(cor(0xc9573f),0.5);P_push();P_at(0.152,0.0,(-0.12));P_ry(1.5707963267948966);P_geo(T[61].v(),0.0,0.0,0.0,0.05,0.05,0.01);P_pop();P_c(cor(0xa8743f),0.4);P_cyl(0.0,0.0,0.11,0.055,0.06,0.09,0.015);return U;}
static Fn F_f_1950=fixo(C_f_1950);
static Val C_f_1947(Fn* self,const Val* a,int n){P_push();P_ry(0.95);P_rz((-0.12));P_c(cor(0xf3d9c0),0.35);P_box(0.0,0.0,0.0,0.3,0.52,0.025,0.02);P_c(cor(0xc9573f),0.4);P_box((-0.08),0.0,0.024,0.05,0.44,0.006,0.002);P_c(cor(0x6a4a3a),0.4);{int32_t k_1949=0;for(;(k_1949<3);({(k_1949++);})){P_box((0.0+(double(k_1949)*0.045)),(-0.03),0.024,0.018,(0.32-(double(k_1949)*0.06)),0.006,0.002);}}P_c(cor(0x8a6a5a),0.3);P_cyl(0.08,0.2,0.018,0.03,0.03,0.012,0.002);P_pop();return U;}
static Fn F_f_1947=fixo(C_f_1947);
static Val C_f_1943(Fn* self,const Val* a,int n){Val t_1945=(n>1?a[1]:U);P_c(cor(0xc9a24a),0.92);P_cyl(0.0,0.0,(-0.27),0.07,0.085,0.14,0.015);{int32_t k_1946=0;for(;(k_1946<3);({(k_1946++);})){P_tor(0.0,0.0,((-0.24)+(double(k_1946)*0.042)),0.084,0.011);}}P_c(cor(0xffe9a8),0.9,1.0);P_sph(0.0,0.0,0.06,0.19,0.19,0.2);P_cyl(0.0,0.0,(-0.14),0.08,0.15,0.12,0.02);P_glow(0.0,0.0,0.06,0.6,cor(0xffe9a8),0.7);return U;}
static Fn F_f_1943=fixo(C_f_1943);
static Val C_f_1939(Fn* self,const Val* a,int n){Val t_1941=(n>1?a[1]:U);P_c(cor(0xc9a24a),0.92);P_cyl(0.0,0.0,(-0.27),0.07,0.085,0.14,0.015);{int32_t k_1942=0;for(;(k_1942<3);({(k_1942++);})){P_tor(0.0,0.0,((-0.24)+(double(k_1942)*0.042)),0.084,0.011);}}P_c(cor(0xdcebf2),0.98,0.12);P_sph(0.0,0.0,0.06,0.19,0.19,0.2);P_cyl(0.0,0.0,(-0.14),0.08,0.15,0.12,0.02);P_c(cor(0xc9862a),0.6,0.3);P_cap((-0.05),0.0,(-0.06),(-0.03),0.0,0.07,0.009);P_cap(0.05,0.0,(-0.06),0.03,0.0,0.07,0.009);P_cap((-0.03),0.0,0.07,0.03,0.0,0.07,0.009);return U;}
static Fn F_f_1939=fixo(C_f_1939);
static Val C_f_1937(Fn* self,const Val* a,int n){P_push();P_ry(0.95);P_rz(0.08);P_c(cor(0xfff6e6),0.35);P_box(0.0,0.0,0.0,0.42,0.5,0.03,0.01);P_c(cor(0xc9a878),0.3);P_box((-0.02),0.0,0.028,0.32,0.42,0.008,0.003);P_c(cor(0x8a6a48),0.3);P_cyl((-0.06),0.0,0.034,0.05,0.05,0.008,0.002);P_box(0.05,0.0,0.034,0.13,0.1,0.008,0.01);P_c(cor(0x4fae5a),0.6);P_sph((-0.09),0.06,0.045,0.026,0.03,0.012);P_sph((-0.09),(-0.06),0.045,0.026,0.03,0.012);P_pop();return U;}
static Fn F_f_1937=fixo(C_f_1937);
static Val C_f_1935(Fn* self,const Val* a,int n){P_push();P_rz(0.35);P_c(cor(0xc9965a),0.35);P_box(0.0,0.0,(-0.16),0.44,0.36,0.24,0.03);P_c(cor(0xefe0c0),0.4);P_box(0.0,0.0,(-0.165),0.06,0.37,0.25,0.01);P_box(0.0,0.0,(-0.165),0.45,0.06,0.25,0.01);P_at(0.0,0.0,0.11);bow_1916(cor(0xd8404a));P_pop();return U;}
static Fn F_f_1935=fixo(C_f_1935);
static Val C_f_1933(Fn* self,const Val* a,int n){P_push();P_at((-0.02),0.0,(-0.12));P_ry(0.32);P_rx(0.12);Go{get(PPL_44,&T[163],HH[1])}({(P_at(0.0,0.0,(-0.08)),PENV),nv(0.21)});P_pop();return U;}
static Fn F_f_1933=fixo(C_f_1933);
static Val C_f_1928(Fn* self,const Val* a,int n){P_push();P_rz(0.5);P_ry(0.2);P_c(cor(0x8fb0c4),0.92);P_sph(0.0,0.0,0.0,0.27,0.075,0.105);P_c(cor(0xe6f0f4),0.85);P_sph(0.02,0.0,(-0.035),0.23,0.07,0.075);P_c(cor(0x5f86a0),0.85);P_push();P_at((-0.3),0.0,0.0);P_ry(1.5707963267948966);P_geo(T[64].v(),0.0,0.0,(-0.015),0.13,0.09,0.03);P_pop();P_c(cor(0x2a3a4a),0.6);{int32_t k_1930=0;for(;(k_1930<4);({(k_1930++);})){{for(int32_t t338_=0;t338_<2;t338_++){int32_t s_1931=(CT12[t338_]);P_sph(((-0.08)+(double(k_1930)*0.07)),(double(s_1931)*0.062),0.045,0.012);}}}}{for(int32_t t339_=0;t339_<2;t339_++){int32_t s_1932=(CT12[t339_]);P_c(cor(0xfffdf0),0.8);P_sph(0.19,(double(s_1932)*0.055),0.02,0.028,0.018,0.028);P_c(cor(0x1a1a22),1.0);P_sph(0.195,(double(s_1932)*0.068),0.02,0.014,0.01,0.014);}}P_pop();return U;}
static Fn F_f_1928=fixo(C_f_1928);
static Val C_f_1923(Fn* self,const Val* a,int n){P_push();P_ry(0.75);{int32_t k_1925=0;for(;(k_1925<7);({(k_1925++);})){double a_1926=(double((k_1925-3))*0.42);double r_1927=(0.055+(0.06*std::cos((a_1926*0.95))));P_c(((imod(k_1925,2)!=0)?cor(0xe29a3c):cor(0xd98a30)),0.62);P_push();P_at(((std::cos(a_1926)*0.24)-0.16),(std::sin(a_1926)*0.27),0.0);P_rz(a_1926);P_sph(0.0,0.0,0.0,(r_1927*1.25),0.085,(r_1927*1.15));P_pop();P_c(cor(0xf6c878),0.6);P_push();P_at(((std::cos(a_1926)*0.24)-0.16),(std::sin(a_1926)*0.27),(r_1927*0.72));P_rz(a_1926);P_sph(0.0,0.0,0.0,(r_1927*0.8),0.03,0.03);P_pop();}}P_pop();return U;}
static Fn F_f_1923=fixo(C_f_1923);
static Val C_f_1920(Fn* self,const Val* a,int n){Val t_1922=(n>1?a[1]:U);P_push();P_rz(1.5707963267948966);P_sc(1.15);P_at(0.0,0.0,0.04);Go{get(OB_10647,&T[162],HH[0])}({PENV,(tru(t_1922)?t_1922:nv(0.0))});P_pop();return U;}
static Fn F_f_1920=fixo(C_f_1920);
static Val C_f_1913(Fn* self,const Val* a,int n){Val t_1915=(n>1?a[1]:U);P_push();P_ry(1.05);P_rz((std::sin(((tru(t_1915)?num(t_1915):0.0)*1.4))*0.12));P_c(cor(0xffc93a),0.75,0.4);P_geo(T[59].v(),0.0,0.0,(-0.08),0.33,0.33,0.16);P_c(cor(0xfff0a8),0.7,0.55);P_geo(T[59].v(),0.0,0.0,(-0.03),0.2,0.2,0.13);P_pop();P_glow(0.0,0.0,0.0,0.62,cor(0xffe27a),0.5);return U;}
static Fn F_f_1913=fixo(C_f_1913);
static Val C_f_1908(Fn* self,const Val* a,int n){Val t_1910=(n>1?a[1]:U);P_push();P_rz((-0.7));P_ry(1.5707963267948966);P_rz(((tru(t_1910)?num(t_1910):0.0)*1.1));P_c(cor(0xffcb4a),0.92);P_cyl(0.0,0.0,(-0.27),0.17,0.17,0.54,0.02);P_c(cor(0xb9861e),0.8);P_cyl(0.0,0.0,(-0.3),0.06,0.06,0.6,0.015);P_tor(0.0,0.0,(-0.25),0.17,0.014);P_tor(0.0,0.0,0.25,0.17,0.014);P_c(cor(0xfffbe8),0.85,0.15);{int32_t k_1911=0;for(;(k_1911<26);({(k_1911++);})){double a_1912=(double(k_1911)*2.4);P_sph((std::cos(a_1912)*0.172),(std::sin(a_1912)*0.172),((-0.21)+(mod((double(k_1911)*7.0),13.0)*0.034)),0.014);}}P_pop();return U;}
static Fn F_f_1908=fixo(C_f_1908);
static Val C_f_1900(Fn* self,const Val* a,int n){Val q_1902=NIL;P_c(cor(0xffcb4a),0.95);{int32_t i_1903=0;for(;(i_1903<=68);({(i_1903++);})){double a_1904=(double(i_1903)*0.4);double z_1905=((-0.26)+(double(i_1903)*0.00764));Val c_1907=arr({nv((std::cos(a_1904)*0.17)),nv((std::sin(a_1904)*0.17)),nv(z_1905)});if(tru(q_1902)){P_lod((-1.0));({Buf t334_;t334_.all(q_1902);t334_.all(c_1907);t334_.one(nv(0.027));P_cap(t334_.n(0),t334_.n(1),t334_.n(2),t334_.n(3),t334_.n(4),t334_.n(5),t334_.n(6),t334_.n(7));});}(q_1902=c_1907);}}P_lod(0.0);return U;}
static Fn F_f_1900=fixo(C_f_1900);
static Val C_f_1898(Fn* self,const Val* a,int n){P_push();P_ry((-0.5));P_rz((-0.2));P_c(cor(0xffcb4a),0.92);P_cap(0.0,(-0.24),(-0.06),0.0,0.1,(-0.06),0.042,0.04);P_cap(0.0,0.1,(-0.06),0.0,0.1,0.16,0.036);P_sph(0.0,(-0.24),(-0.06),0.075);P_c(cor(0xef4f48),0.75);P_cap(0.0,0.1,0.14,0.0,0.1,0.26,0.066,0.066);P_pop();return U;}
static Fn F_f_1898=fixo(C_f_1898);
static Val C_f_1893(Fn* self,const Val* a,int n){P_push();P_ry(1.0);P_c(cor(0xe09a3e),0.55);P_geo(T[59].v(),0.0,0.0,(-0.08),0.32,0.32,0.15);P_c(cor(0xffcf80),0.5);P_geo(T[59].v(),0.0,0.0,(-0.04),0.26,0.26,0.135);P_c(cor(0xfffaf0),0.6);{int32_t k_1895=0;for(;(k_1895<9);({(k_1895++);})){double a_1896=(double(k_1895)*2.4);double r_1897=(0.05+(double(imod(k_1895,4))*0.04));P_sph((std::cos(a_1896)*r_1897),(std::sin(a_1896)*r_1897),0.1,0.013);}}P_pop();P_glow(0.0,0.0,0.0,0.42,cor(0xffdf8a),0.25);return U;}
static Fn F_f_1893=fixo(C_f_1893);
static Val C_f_1889(Fn* self,const Val* a,int n){Val t_1891=(n>1?a[1]:U);P_push();P_ry(1.0);P_rz(((tru(t_1891)?num(t_1891):0.0)*1.6));P_c(cor(0x221648),0.95);P_cyl(0.0,0.0,(-0.02),0.31,0.31,0.04,0.012);P_c(cor(0x4a3a7a),0.95);{for(int32_t t333_=0;t333_<3;t333_++){double r_1892=(CT20[t333_]);P_tor(0.0,0.0,0.021,r_1892,0.005);}}P_c(cor(0xff7ff0),0.7,0.25);P_cyl(0.0,0.0,(-0.024),0.115,0.115,0.05,0.01);P_c(cor(0xffe27a),0.6,0.2);P_geo(T[60].v(),0.0,0.0,0.024,0.06,0.06,0.01);P_c(T[161].v(),0.5);P_cyl(0.0,0.0,0.02,0.018,0.018,0.02,0.004);P_pop();return U;}
static Fn F_f_1889=fixo(C_f_1889);
static Val C_f_1886(Fn* self,const Val* a,int n){Val t_1888=(n>1?a[1]:U);P_at(0.0,0.0,(std::sin(((tru(t_1888)?num(t_1888):0.0)*3.0))*0.02));P_c(cor(0xff8ad8),0.98,0.12);P_sph(0.0,0.0,0.0,0.24);P_c(cor(0xffd0f0),0.98,0.2);P_sph((-0.02),0.0,0.02,0.15);P_c(cor(0x7ff0c8),0.6);P_push();P_at(0.0,0.0,0.23);P_rz(0.8);P_ry((-0.6));P_geo(T[62].v(),0.1,0.0,0.0,0.13,0.13,0.03);P_pop();P_push();P_at(0.0,0.0,0.23);P_rz(3.4);P_ry((-0.6));P_geo(T[62].v(),0.1,0.0,0.0,0.11,0.11,0.03);P_pop();P_c(cor(0xffffff),0.9,0.5);P_sph(0.12,(-0.1),0.13,0.03);P_glow(0.0,0.0,0.0,0.42,cor(0xff9ae0),0.3);return U;}
static Fn F_f_1886=fixo(C_f_1886);
static Val C_f_1883(Fn* self,const Val* a,int n){P_push();P_ry(0.9);P_rz(0.05);P_c(cor(0xfff6e6),0.35);P_box(0.0,0.0,0.0,0.44,0.62,0.035,0.015);P_c(cor(0xf3e2c8),0.35);{for(int32_t t330_=0;t330_<2;t330_++){int32_t s_1885=(CT12[t330_]);P_cap((-0.2),(double(s_1885)*0.28),0.036,0.02,0.0,0.045,0.012);}}P_c(cor(0xef4f48),0.8);P_cyl(0.02,0.0,0.03,0.07,0.066,0.03,0.012);P_geo(T[61].v(),0.02,0.0,0.055,0.035,0.035,0.012);P_pop();return U;}
static Fn F_f_1883=fixo(C_f_1883);
static Val C_f_1881(Fn* self,const Val* a,int n){P_push();P_rz((-0.6653981633974483));P_at(0.0,0.0,(-0.02));P_rx((-1.15));P_rz(3.141592653589793);P_c(cor(0xff9d90),0.6);P_geo(T[80].v(),0.0,0.0,(-0.05),0.4,0.4,0.4);P_c(cor(0xe07a6c),0.5);P_sph(0.0,(-0.185),0.03,0.1,0.055,0.06);P_pop();return U;}
static Fn F_f_1881=fixo(C_f_1881);
static Val C_f_1878(Fn* self,const Val* a,int n){Val t_1880=(n>1?a[1]:U);return lantern_1831(true,t_1880);}
static Fn F_f_1878=fixo(C_f_1878);
static Val C_f_1875(Fn* self,const Val* a,int n){Val t_1877=(n>1?a[1]:U);return lantern_1831(false,t_1877);}
static Fn F_f_1875=fixo(C_f_1875);
static Val C_f_1872(Fn* self,const Val* a,int n){Val t_1874=(n>1?a[1]:U);feather_1822(cor(0x8fd0ff),cor(0xffffff));P_glow(0.0,0.0,0.05,0.4,cor(0x9fdcff),(0.35+(0.15*std::sin(((tru(t_1874)?num(t_1874):0.0)*3.0)))));return U;}
static Fn F_f_1872=fixo(C_f_1872);
static Val C_f_1870(Fn* self,const Val* a,int n){return feather_1822(cor(0xfffaf0),cor(0xd9c39a));}
static Fn F_f_1870=fixo(C_f_1870);
static Val C_f_1861(Fn* self,const Val* a,int n){{for(int32_t t328_=0;t328_<4;t328_++){double x_1863=(CT16[t328_]);double y_1864=(CT17[t328_]);double z_1865=(CT18[t328_]);double r_1866=(CT19[t328_]);{P_c(cor(0xdc9444),0.55);P_sph(x_1863,y_1864,z_1865,r_1866,r_1866,(r_1866*0.92));P_c(cor(0xf6c987),0.45);P_sph(x_1863,y_1864,(z_1865+0.03),(r_1866*0.86),(r_1866*0.86),(r_1866*0.76));P_c(cor(0xfffaf0),0.5);{int32_t k_1867=0;for(;(k_1867<9);({(k_1867++);})){double a_1868=((double(k_1867)*2.4)+(x_1863*9.0));double b_1869=(0.35+(double(imod(k_1867,3))*0.3));P_sph((x_1863+(((std::cos(a_1868)*r_1866)*std::sin(b_1869))*0.96)),(y_1864+(((std::sin(a_1868)*r_1866)*std::sin(b_1869))*0.96)),(z_1865+((std::cos(b_1869)*r_1866)*0.93)),0.013);}}}}}return U;}
static Fn F_f_1861=fixo(C_f_1861);
static Val C_f_1855(Fn* self,const Val* a,int n){P_c(cor(0xf0b95e),0.55);P_sph(0.0,0.0,(-0.04),0.28,0.28,0.2);P_c(cor(0xffd98e),0.5);P_sph(0.0,0.0,0.03,0.23,0.23,0.15);{int32_t k_1857=0;for(;(k_1857<4);({(k_1857++);})){P_c(cor(0xc98238),0.4);P_push();P_rz((((double(k_1857)*3.141592653589793)/4.0)+0.3));P_cap((-0.14),0.0,0.155,0.14,0.0,0.155,0.013);P_pop();}}P_c(cor(0xfff3cf),0.35);{int32_t k_1858=0;for(;(k_1858<9);({(k_1858++);})){double a_1859=(double(k_1858)*2.4);double r_1860=(0.08+(double(imod(k_1858,4))*0.04));P_sph((std::cos(a_1859)*r_1860),(std::sin(a_1859)*r_1860),(0.17-(r_1860*0.28)),0.016);}}return U;}
static Fn F_f_1855=fixo(C_f_1855);
static Val C_f_1846(Fn* self,const Val* a,int n){P_push();P_rz((-0.5));{for(int32_t t326_=0;t326_<3;t326_++){double y_1848=(CT13[t326_]);double z_1849=(CT14[t326_]);{P_push();P_at((-0.24),y_1848,z_1849);P_ry(1.5707963267948966);P_c(cor(0xa9744a),0.35);P_pat(2.0);P_cyl(0.0,0.0,0.0,0.125,0.125,0.48,0.02);P_pat(0.0);P_c(cor(0xf0d3a0),0.4);P_cyl(0.0,0.0,0.47,0.1,0.1,0.02,0.004);P_c(cor(0xc9a070),0.4);P_tor(0.0,0.0,0.49,0.055,0.007);P_c(cor(0xf0d3a0),0.4);P_cyl(0.0,0.0,(-0.01),0.1,0.1,0.02,0.004);P_pop();}}}P_c(cor(0xefe0b4),0.4);{for(int32_t t327_=0;t327_<2;t327_++){double x_1850=(CT15[t327_]);{int32_t k_1851=0;for(;(k_1851<12);({(k_1851++);})){double a_1852=(double(k_1851)*0.5236);double b_1853=(a_1852+0.5236);P_cap(x_1850,(std::cos(a_1852)*0.275),(((std::sin(a_1852)*0.275)*0.86)-0.02),x_1850,(std::cos(b_1853)*0.275),(((std::sin(b_1853)*0.275)*0.86)-0.02),0.016);}}}}P_pop();return U;}
static Fn F_f_1846=fixo(C_f_1846);
static Val C_f_1844(Fn* self,const Val* a,int n){P_push();P_ry(0.55);P_rz(0.2);P_c(cor(0xc98f5c),0.5);P_pat(2.0);P_cap(0.0,0.0,(-0.34),0.0,0.0,0.3,0.034,0.028);P_pat(0.0);P_c(cor(0xef4f48),0.6);P_cyl(0.0,0.0,(-0.2),0.04,0.04,0.08,0.01);P_c(cor(0xc3ccd6),0.95);P_push();P_at(0.0,0.0,0.2);P_rx(1.5707963267948966);P_geo(T[71].v(),0.1,0.0,(-0.035),0.26,0.24,0.07);P_pop();P_c(cor(0xeef3f8),0.98);P_push();P_at(0.22,0.0,0.2);P_rx(1.5707963267948966);P_geo(T[71].v(),0.0,0.0,(-0.02),0.07,0.3,0.04);P_pop();P_c(cor(0x8f99a6),0.9);P_box((-0.06),0.0,0.13,0.08,0.09,0.14,0.02);P_pop();return U;}
static Fn F_f_1844=fixo(C_f_1844);
static Val C_f_1842(Fn* self,const Val* a,int n){return orange_1839(0.26);}
static Fn F_f_1842=fixo(C_f_1842);

Val feather_1822(Val c1_1824,Val c2_1825){P_push();P_ry(0.5);P_rx(0.2);P_c(c2_1825,0.5);P_cap(0.0,0.0,(-0.34),0.0,0.0,0.26,0.012,0.006);{int32_t i_1826=0;for(;(i_1826<9);({(i_1826++);})){double u_1827=(double(i_1826)/8.0);double z_1828=((-0.16)+(u_1827*0.42));double w_1829=(0.115*std::pow(std::sin((jmin(1.0,(0.18+(u_1827*0.86)))*3.141592653589793)),0.7));{for(int32_t t323_=0;t323_<2;t323_++){int32_t s_1830=(CT12[t323_]);P_push();P_at(0.0,0.0,z_1828);P_rx(((-double(s_1830))*0.62));P_c(((imod(i_1826,2)!=0)?c1_1824:j_shade(c1_1824,0.95)),0.4);P_sph(0.0,((double(s_1830)*w_1829)*0.62),0.02,0.014,(w_1829*0.72),0.034);P_pop();}}}}P_c(c1_1824,0.4);P_sph(0.0,0.0,0.29,0.014,0.03,0.05);P_pop();return U;}
Val lantern_1831(bool lit_1833,Val t_1834){P_c(cor(0x4a4f5c),0.75);P_cyl(0.0,0.0,(-0.3),0.17,0.15,0.07,0.025);P_cyl(0.0,0.0,0.13,0.15,0.08,0.07,0.025);P_push();P_at(0.0,0.0,0.25);P_ry(1.5707963267948966);P_tor(0.0,0.0,0.0,0.085,0.017);P_pop();{int32_t k_1835=0;for(;(k_1835<4);({(k_1835++);})){double a_1836=(((double(k_1835)*3.141592653589793)/2.0)+0.78);P_cap((std::cos(a_1836)*0.135),(std::sin(a_1836)*0.135),(-0.24),(std::cos(a_1836)*0.135),(std::sin(a_1836)*0.135),0.15,0.014);}}P_c((lit_1833?cor(0xf6ffc8):cor(0xcfe4ee)),0.95,(lit_1833?0.75:0.05));P_cyl(0.0,0.0,(-0.235),0.118,0.118,0.37,0.03);if(lit_1833){{int32_t k_1837=0;for(;(k_1837<5);({(k_1837++);})){double a_1838=(((tru(t_1834)?num(t_1834):0.0)*1.6)+(double(k_1837)*1.257));P_c(cor(0xffffe0),0.4,1.0);P_sph((std::cos(a_1838)*0.125),(std::sin(a_1838)*0.125),((-0.06)+(std::sin(((a_1838*2.0)+double(k_1837)))*0.09)),0.024);P_glow((std::cos(a_1838)*0.125),(std::sin(a_1838)*0.125),((-0.06)+(std::sin(((a_1838*2.0)+double(k_1837)))*0.09)),0.14,cor(0xe8ff9a),0.6);}}P_glow(0.0,0.0,(-0.05),0.52,cor(0xe8ff9a),0.35);}return U;}
Val orange_1839(double r_1841){P_c(cor(0xff9422),0.62);P_sph(0.0,0.0,0.0,r_1841,r_1841,(r_1841*0.95));P_c(cor(0x58a844),0.5);P_push();P_at(0.0,0.0,(r_1841*0.9));P_rz(0.6);P_ry((-0.5));P_geo(T[62].v(),(r_1841*0.5),0.0,0.0,(r_1841*0.55),(r_1841*0.55),(r_1841*0.12));P_pop();P_c(cor(0x6a4a2a),0.4);P_cyl(0.0,0.0,(r_1841*0.86),(r_1841*0.07),(r_1841*0.06),(r_1841*0.16),0.005);return U;}
Val bow_1916(Val c_1918){P_c(c_1918,0.5);P_sph(0.0,0.0,0.0,0.05,0.05,0.04);{for(int32_t t325_=0;t325_<2;t325_++){int32_t s_1919=(CT12[t325_]);P_push();P_at(0.0,0.0,0.0);P_rz(((double(s_1919)*1.2)+0.8));P_sph(0.1,0.0,0.01,0.1,0.055,0.035);P_pop();}}return U;}
Val draw_1965(Val k_1967,Val t_1968){Val f_1969=idx(D_1816,k_1967);if(tru(f_1969)){P_push();Go{f_1969}({PENV,t_1968});P_pop();}return U;}

void init_items3(){








D_1816=({Val t321_=objn(KS36,18);Val* q=t321_.obj()->v;q[0]=fnv(&F_f_1842);q[1]=fnv(&F_f_1844);q[2]=fnv(&F_f_1846);q[3]=fnv(&F_f_1855);q[4]=fnv(&F_f_1861);q[5]=fnv(&F_f_1870);q[6]=fnv(&F_f_1872);q[7]=fnv(&F_f_1875);q[8]=fnv(&F_f_1878);q[9]=fnv(&F_f_1881);q[10]=fnv(&F_f_1883);q[11]=fnv(&F_f_1886);q[12]=fnv(&F_f_1889);q[13]=fnv(&F_f_1893);q[14]=fnv(&F_f_1898);q[15]=fnv(&F_f_1900);q[16]=fnv(&F_f_1908);q[17]=fnv(&F_f_1913);t321_;});



oas{D_1816}({({Val t322_=objn(KS37,14);Val* q=t322_.obj()->v;q[0]=fnv(&F_f_1920);q[1]=fnv(&F_f_1923);q[2]=fnv(&F_f_1928);q[3]=fnv(&F_f_1933);q[4]=fnv(&F_f_1935);q[5]=fnv(&F_f_1937);q[6]=fnv(&F_f_1939);q[7]=fnv(&F_f_1943);q[8]=fnv(&F_f_1947);q[9]=fnv(&F_f_1950);q[10]=fnv(&F_f_1952);q[11]=fnv(&F_f_1955);q[12]=fnv(&F_f_1958);q[13]=fnv(&F_f_1961);t322_;})});

YAW_1819=objc(KS38,855,5);






}
