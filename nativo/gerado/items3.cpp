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
Val D_1824=U;static Raiz R_D_1824(&D_1824);
Val YAW_1827=U;static Raiz R_YAW_1827(&YAW_1827);

static Val C_f_1972(Fn* self,const Val* a,int n){Val t_1971=self->c[0];P_push();P_at(0.0,0.0,0.12);P_sc(1.2);Go{get(PD_10657,&T[168],HH[2])}({PENV,(tru(t_1971)?t_1971:nv(0.0))});P_pop();return U;}
static Val C_f_1969(Fn* self,const Val* a,int n){Val t_1971=(n>1?a[1]:U);P_push();P_rz((-0.6453981633974483));P_basis(1.0,0.0,0.0,0.0,0.36,(-0.93),0.0,0.93,0.36);P_sc(0.3);P_at(0.0,0.0,(-0.1));dial_10727((tru(t_1971)?t_1971:nv(0.0)),clo(C_f_1972,{t_1971}),arr({nv((((tru(t_1971)?num(t_1971):0.0)*0.1)+0.5)),nv(((tru(t_1971)?num(t_1971):0.0)*1.2))}),U);P_pop();return U;}
static Fn F_f_1969=fixo(C_f_1969);
static Val C_f_1966(Fn* self,const Val* a,int n){Val t_1968=(n>1?a[1]:U);P_push();P_rz(((tru(t_1968)?num(t_1968):0.0)*0.8));P_c(cor(0x5fa8f5),0.98,0.35);P_geo(T[69].v(),0.0,0.0,(-0.2),0.24,0.24,0.36);P_c(cor(0xbfe4ff),0.95,0.6);P_geo(T[69].v(),0.0,0.0,(-0.08),0.13,0.13,0.26);P_pop();P_glow(0.0,0.0,0.0,0.6,cor(0x9fd8ff),(0.45+(0.12*std::sin(((tru(t_1968)?num(t_1968):0.0)*3.0)))));return U;}
static Fn F_f_1966=fixo(C_f_1966);
static Val C_f_1963(Fn* self,const Val* a,int n){P_push();P_rz(0.4);{int32_t k_1965=0;for(;(k_1965<3);({(k_1965++);})){P_c(pick(879,3,k_1965),0.72);P_box(0.0,0.0,((-0.16)+(double(k_1965)*0.075)),(0.46-(0.03*double(k_1965))),(0.36-(0.02*double(k_1965))),0.085,0.04);}}P_c(cor(0xffd9e4),0.72);P_cap(0.2,(-0.14),(-0.02),0.28,(-0.1),(-0.2),0.05,0.03);P_cap(0.2,0.1,(-0.02),0.27,0.14,(-0.18),0.05,0.03);P_c(cor(0xffcb4a),0.8);P_at(0.0,0.0,0.08);bow_1924(cor(0xe8485a));P_pop();return U;}
static Fn F_f_1963=fixo(C_f_1963);
static Val C_f_1960(Fn* self,const Val* a,int n){P_push();P_ry(1.0);P_c(cor(0xc3ccd6),0.95);{int32_t k_1962=0;for(;(k_1962<4);({(k_1962++);})){P_tor(0.0,0.0,((-0.03)+(double(k_1962)*0.02)),(0.2+(0.012*double(imod(k_1962,2)))),0.011);}}P_cap(0.2,0.0,0.02,0.32,0.1,0.02,0.011);P_c(cor(0xc9a24a),0.9);P_tor((-0.2),0.0,0.0,0.035,0.02);P_c(cor(0xc9573f),0.5);P_box(0.0,0.21,(-0.05),0.1,0.05,0.1,0.015);P_pop();return U;}
static Fn F_f_1960=fixo(C_f_1960);
static Val C_f_1958(Fn* self,const Val* a,int n){P_c(cor(0xe6b45a),0.96,0.1);P_cyl(0.0,0.0,(-0.26),0.15,0.15,0.3,0.04);P_cyl(0.0,0.0,0.03,0.15,0.06,0.09,0.02);P_c(cor(0xfff6e2),0.4);P_cyl(0.0,0.0,(-0.2),0.153,0.153,0.16,0.01);P_c(cor(0xc9573f),0.5);P_push();P_at(0.152,0.0,(-0.12));P_ry(1.5707963267948966);P_geo(T[61].v(),0.0,0.0,0.0,0.05,0.05,0.01);P_pop();P_c(cor(0xa8743f),0.4);P_cyl(0.0,0.0,0.11,0.055,0.06,0.09,0.015);return U;}
static Fn F_f_1958=fixo(C_f_1958);
static Val C_f_1955(Fn* self,const Val* a,int n){P_push();P_ry(0.95);P_rz((-0.12));P_c(cor(0xf3d9c0),0.35);P_box(0.0,0.0,0.0,0.3,0.52,0.025,0.02);P_c(cor(0xc9573f),0.4);P_box((-0.08),0.0,0.024,0.05,0.44,0.006,0.002);P_c(cor(0x6a4a3a),0.4);{int32_t k_1957=0;for(;(k_1957<3);({(k_1957++);})){P_box((0.0+(double(k_1957)*0.045)),(-0.03),0.024,0.018,(0.32-(double(k_1957)*0.06)),0.006,0.002);}}P_c(cor(0x8a6a5a),0.3);P_cyl(0.08,0.2,0.018,0.03,0.03,0.012,0.002);P_pop();return U;}
static Fn F_f_1955=fixo(C_f_1955);
static Val C_f_1951(Fn* self,const Val* a,int n){Val t_1953=(n>1?a[1]:U);P_c(cor(0xc9a24a),0.92);P_cyl(0.0,0.0,(-0.27),0.07,0.085,0.14,0.015);{int32_t k_1954=0;for(;(k_1954<3);({(k_1954++);})){P_tor(0.0,0.0,((-0.24)+(double(k_1954)*0.042)),0.084,0.011);}}P_c(cor(0xffe9a8),0.9,1.0);P_sph(0.0,0.0,0.06,0.19,0.19,0.2);P_cyl(0.0,0.0,(-0.14),0.08,0.15,0.12,0.02);P_glow(0.0,0.0,0.06,0.6,cor(0xffe9a8),0.7);return U;}
static Fn F_f_1951=fixo(C_f_1951);
static Val C_f_1947(Fn* self,const Val* a,int n){Val t_1949=(n>1?a[1]:U);P_c(cor(0xc9a24a),0.92);P_cyl(0.0,0.0,(-0.27),0.07,0.085,0.14,0.015);{int32_t k_1950=0;for(;(k_1950<3);({(k_1950++);})){P_tor(0.0,0.0,((-0.24)+(double(k_1950)*0.042)),0.084,0.011);}}P_c(cor(0xdcebf2),0.98,0.12);P_sph(0.0,0.0,0.06,0.19,0.19,0.2);P_cyl(0.0,0.0,(-0.14),0.08,0.15,0.12,0.02);P_c(cor(0xc9862a),0.6,0.3);P_cap((-0.05),0.0,(-0.06),(-0.03),0.0,0.07,0.009);P_cap(0.05,0.0,(-0.06),0.03,0.0,0.07,0.009);P_cap((-0.03),0.0,0.07,0.03,0.0,0.07,0.009);return U;}
static Fn F_f_1947=fixo(C_f_1947);
static Val C_f_1945(Fn* self,const Val* a,int n){P_push();P_ry(0.95);P_rz(0.08);P_c(cor(0xfff6e6),0.35);P_box(0.0,0.0,0.0,0.42,0.5,0.03,0.01);P_c(cor(0xc9a878),0.3);P_box((-0.02),0.0,0.028,0.32,0.42,0.008,0.003);P_c(cor(0x8a6a48),0.3);P_cyl((-0.06),0.0,0.034,0.05,0.05,0.008,0.002);P_box(0.05,0.0,0.034,0.13,0.1,0.008,0.01);P_c(cor(0x4fae5a),0.6);P_sph((-0.09),0.06,0.045,0.026,0.03,0.012);P_sph((-0.09),(-0.06),0.045,0.026,0.03,0.012);P_pop();return U;}
static Fn F_f_1945=fixo(C_f_1945);
static Val C_f_1943(Fn* self,const Val* a,int n){P_push();P_rz(0.35);P_c(cor(0xc9965a),0.35);P_box(0.0,0.0,(-0.16),0.44,0.36,0.24,0.03);P_c(cor(0xefe0c0),0.4);P_box(0.0,0.0,(-0.165),0.06,0.37,0.25,0.01);P_box(0.0,0.0,(-0.165),0.45,0.06,0.25,0.01);P_at(0.0,0.0,0.11);bow_1924(cor(0xd8404a));P_pop();return U;}
static Fn F_f_1943=fixo(C_f_1943);
static Val C_f_1941(Fn* self,const Val* a,int n){P_push();P_at((-0.02),0.0,(-0.12));P_ry(0.32);P_rx(0.12);Go{get(PPL_44,&T[167],HH[1])}({(P_at(0.0,0.0,(-0.08)),PENV),nv(0.21)});P_pop();return U;}
static Fn F_f_1941=fixo(C_f_1941);
static Val C_f_1936(Fn* self,const Val* a,int n){P_push();P_rz(0.5);P_ry(0.2);P_c(cor(0x8fb0c4),0.92);P_sph(0.0,0.0,0.0,0.27,0.075,0.105);P_c(cor(0xe6f0f4),0.85);P_sph(0.02,0.0,(-0.035),0.23,0.07,0.075);P_c(cor(0x5f86a0),0.85);P_push();P_at((-0.3),0.0,0.0);P_ry(1.5707963267948966);P_geo(T[64].v(),0.0,0.0,(-0.015),0.13,0.09,0.03);P_pop();P_c(cor(0x2a3a4a),0.6);{int32_t k_1938=0;for(;(k_1938<4);({(k_1938++);})){{for(int32_t t339_=0;t339_<2;t339_++){int32_t s_1939=(CT12[t339_]);P_sph(((-0.08)+(double(k_1938)*0.07)),(double(s_1939)*0.062),0.045,0.012);}}}}{for(int32_t t340_=0;t340_<2;t340_++){int32_t s_1940=(CT12[t340_]);P_c(cor(0xfffdf0),0.8);P_sph(0.19,(double(s_1940)*0.055),0.02,0.028,0.018,0.028);P_c(cor(0x1a1a22),1.0);P_sph(0.195,(double(s_1940)*0.068),0.02,0.014,0.01,0.014);}}P_pop();return U;}
static Fn F_f_1936=fixo(C_f_1936);
static Val C_f_1931(Fn* self,const Val* a,int n){P_push();P_ry(0.75);{int32_t k_1933=0;for(;(k_1933<7);({(k_1933++);})){double a_1934=(double((k_1933-3))*0.42);double r_1935=(0.055+(0.06*std::cos((a_1934*0.95))));P_c(((imod(k_1933,2)!=0)?cor(0xe29a3c):cor(0xd98a30)),0.62);P_push();P_at(((std::cos(a_1934)*0.24)-0.16),(std::sin(a_1934)*0.27),0.0);P_rz(a_1934);P_sph(0.0,0.0,0.0,(r_1935*1.25),0.085,(r_1935*1.15));P_pop();P_c(cor(0xf6c878),0.6);P_push();P_at(((std::cos(a_1934)*0.24)-0.16),(std::sin(a_1934)*0.27),(r_1935*0.72));P_rz(a_1934);P_sph(0.0,0.0,0.0,(r_1935*0.8),0.03,0.03);P_pop();}}P_pop();return U;}
static Fn F_f_1931=fixo(C_f_1931);
static Val C_f_1928(Fn* self,const Val* a,int n){Val t_1930=(n>1?a[1]:U);P_push();P_rz(1.5707963267948966);P_sc(1.15);P_at(0.0,0.0,0.04);Go{get(OB_10655,&T[166],HH[0])}({PENV,(tru(t_1930)?t_1930:nv(0.0))});P_pop();return U;}
static Fn F_f_1928=fixo(C_f_1928);
static Val C_f_1921(Fn* self,const Val* a,int n){Val t_1923=(n>1?a[1]:U);P_push();P_ry(1.05);P_rz((std::sin(((tru(t_1923)?num(t_1923):0.0)*1.4))*0.12));P_c(cor(0xffc93a),0.75,0.4);P_geo(T[59].v(),0.0,0.0,(-0.08),0.33,0.33,0.16);P_c(cor(0xfff0a8),0.7,0.55);P_geo(T[59].v(),0.0,0.0,(-0.03),0.2,0.2,0.13);P_pop();P_glow(0.0,0.0,0.0,0.62,cor(0xffe27a),0.5);return U;}
static Fn F_f_1921=fixo(C_f_1921);
static Val C_f_1916(Fn* self,const Val* a,int n){Val t_1918=(n>1?a[1]:U);P_push();P_rz((-0.7));P_ry(1.5707963267948966);P_rz(((tru(t_1918)?num(t_1918):0.0)*1.1));P_c(cor(0xffcb4a),0.92);P_cyl(0.0,0.0,(-0.27),0.17,0.17,0.54,0.02);P_c(cor(0xb9861e),0.8);P_cyl(0.0,0.0,(-0.3),0.06,0.06,0.6,0.015);P_tor(0.0,0.0,(-0.25),0.17,0.014);P_tor(0.0,0.0,0.25,0.17,0.014);P_c(cor(0xfffbe8),0.85,0.15);{int32_t k_1919=0;for(;(k_1919<26);({(k_1919++);})){double a_1920=(double(k_1919)*2.4);P_sph((std::cos(a_1920)*0.172),(std::sin(a_1920)*0.172),((-0.21)+(mod((double(k_1919)*7.0),13.0)*0.034)),0.014);}}P_pop();return U;}
static Fn F_f_1916=fixo(C_f_1916);
static Val C_f_1908(Fn* self,const Val* a,int n){Val q_1910=NIL;P_c(cor(0xffcb4a),0.95);{int32_t i_1911=0;for(;(i_1911<=68);({(i_1911++);})){double a_1912=(double(i_1911)*0.4);double z_1913=((-0.26)+(double(i_1911)*0.00764));Val c_1915=arr({nv((std::cos(a_1912)*0.17)),nv((std::sin(a_1912)*0.17)),nv(z_1913)});if(tru(q_1910)){P_lod((-1.0));({Buf t335_;t335_.all(q_1910);t335_.all(c_1915);t335_.one(nv(0.027));P_cap(t335_.n(0),t335_.n(1),t335_.n(2),t335_.n(3),t335_.n(4),t335_.n(5),t335_.n(6),t335_.n(7));});}(q_1910=c_1915);}}P_lod(0.0);return U;}
static Fn F_f_1908=fixo(C_f_1908);
static Val C_f_1906(Fn* self,const Val* a,int n){P_push();P_ry((-0.5));P_rz((-0.2));P_c(cor(0xffcb4a),0.92);P_cap(0.0,(-0.24),(-0.06),0.0,0.1,(-0.06),0.042,0.04);P_cap(0.0,0.1,(-0.06),0.0,0.1,0.16,0.036);P_sph(0.0,(-0.24),(-0.06),0.075);P_c(cor(0xef4f48),0.75);P_cap(0.0,0.1,0.14,0.0,0.1,0.26,0.066,0.066);P_pop();return U;}
static Fn F_f_1906=fixo(C_f_1906);
static Val C_f_1901(Fn* self,const Val* a,int n){P_push();P_ry(1.0);P_c(cor(0xe09a3e),0.55);P_geo(T[59].v(),0.0,0.0,(-0.08),0.32,0.32,0.15);P_c(cor(0xffcf80),0.5);P_geo(T[59].v(),0.0,0.0,(-0.04),0.26,0.26,0.135);P_c(cor(0xfffaf0),0.6);{int32_t k_1903=0;for(;(k_1903<9);({(k_1903++);})){double a_1904=(double(k_1903)*2.4);double r_1905=(0.05+(double(imod(k_1903,4))*0.04));P_sph((std::cos(a_1904)*r_1905),(std::sin(a_1904)*r_1905),0.1,0.013);}}P_pop();P_glow(0.0,0.0,0.0,0.42,cor(0xffdf8a),0.25);return U;}
static Fn F_f_1901=fixo(C_f_1901);
static Val C_f_1897(Fn* self,const Val* a,int n){Val t_1899=(n>1?a[1]:U);P_push();P_ry(1.0);P_rz(((tru(t_1899)?num(t_1899):0.0)*1.6));P_c(cor(0x221648),0.95);P_cyl(0.0,0.0,(-0.02),0.31,0.31,0.04,0.012);P_c(cor(0x4a3a7a),0.95);{for(int32_t t334_=0;t334_<3;t334_++){double r_1900=(CT20[t334_]);P_tor(0.0,0.0,0.021,r_1900,0.005);}}P_c(cor(0xff7ff0),0.7,0.25);P_cyl(0.0,0.0,(-0.024),0.115,0.115,0.05,0.01);P_c(cor(0xffe27a),0.6,0.2);P_geo(T[60].v(),0.0,0.0,0.024,0.06,0.06,0.01);P_c(T[165].v(),0.5);P_cyl(0.0,0.0,0.02,0.018,0.018,0.02,0.004);P_pop();return U;}
static Fn F_f_1897=fixo(C_f_1897);
static Val C_f_1894(Fn* self,const Val* a,int n){Val t_1896=(n>1?a[1]:U);P_at(0.0,0.0,(std::sin(((tru(t_1896)?num(t_1896):0.0)*3.0))*0.02));P_c(cor(0xff8ad8),0.98,0.12);P_sph(0.0,0.0,0.0,0.24);P_c(cor(0xffd0f0),0.98,0.2);P_sph((-0.02),0.0,0.02,0.15);P_c(cor(0x7ff0c8),0.6);P_push();P_at(0.0,0.0,0.23);P_rz(0.8);P_ry((-0.6));P_geo(T[62].v(),0.1,0.0,0.0,0.13,0.13,0.03);P_pop();P_push();P_at(0.0,0.0,0.23);P_rz(3.4);P_ry((-0.6));P_geo(T[62].v(),0.1,0.0,0.0,0.11,0.11,0.03);P_pop();P_c(cor(0xffffff),0.9,0.5);P_sph(0.12,(-0.1),0.13,0.03);P_glow(0.0,0.0,0.0,0.42,cor(0xff9ae0),0.3);return U;}
static Fn F_f_1894=fixo(C_f_1894);
static Val C_f_1891(Fn* self,const Val* a,int n){P_push();P_ry(0.9);P_rz(0.05);P_c(cor(0xfff6e6),0.35);P_box(0.0,0.0,0.0,0.44,0.62,0.035,0.015);P_c(cor(0xf3e2c8),0.35);{for(int32_t t331_=0;t331_<2;t331_++){int32_t s_1893=(CT12[t331_]);P_cap((-0.2),(double(s_1893)*0.28),0.036,0.02,0.0,0.045,0.012);}}P_c(cor(0xef4f48),0.8);P_cyl(0.02,0.0,0.03,0.07,0.066,0.03,0.012);P_geo(T[61].v(),0.02,0.0,0.055,0.035,0.035,0.012);P_pop();return U;}
static Fn F_f_1891=fixo(C_f_1891);
static Val C_f_1889(Fn* self,const Val* a,int n){P_push();P_rz((-0.6653981633974483));P_at(0.0,0.0,(-0.02));P_rx((-1.15));P_rz(3.141592653589793);P_c(cor(0xff9d90),0.6);P_geo(T[80].v(),0.0,0.0,(-0.05),0.4,0.4,0.4);P_c(cor(0xe07a6c),0.5);P_sph(0.0,(-0.185),0.03,0.1,0.055,0.06);P_pop();return U;}
static Fn F_f_1889=fixo(C_f_1889);
static Val C_f_1886(Fn* self,const Val* a,int n){Val t_1888=(n>1?a[1]:U);return lantern_1839(true,t_1888);}
static Fn F_f_1886=fixo(C_f_1886);
static Val C_f_1883(Fn* self,const Val* a,int n){Val t_1885=(n>1?a[1]:U);return lantern_1839(false,t_1885);}
static Fn F_f_1883=fixo(C_f_1883);
static Val C_f_1880(Fn* self,const Val* a,int n){Val t_1882=(n>1?a[1]:U);feather_1830(cor(0x8fd0ff),cor(0xffffff));P_glow(0.0,0.0,0.05,0.4,cor(0x9fdcff),(0.35+(0.15*std::sin(((tru(t_1882)?num(t_1882):0.0)*3.0)))));return U;}
static Fn F_f_1880=fixo(C_f_1880);
static Val C_f_1878(Fn* self,const Val* a,int n){return feather_1830(cor(0xfffaf0),cor(0xd9c39a));}
static Fn F_f_1878=fixo(C_f_1878);
static Val C_f_1869(Fn* self,const Val* a,int n){{for(int32_t t329_=0;t329_<4;t329_++){double x_1871=(CT16[t329_]);double y_1872=(CT17[t329_]);double z_1873=(CT18[t329_]);double r_1874=(CT19[t329_]);{P_c(cor(0xdc9444),0.55);P_sph(x_1871,y_1872,z_1873,r_1874,r_1874,(r_1874*0.92));P_c(cor(0xf6c987),0.45);P_sph(x_1871,y_1872,(z_1873+0.03),(r_1874*0.86),(r_1874*0.86),(r_1874*0.76));P_c(cor(0xfffaf0),0.5);{int32_t k_1875=0;for(;(k_1875<9);({(k_1875++);})){double a_1876=((double(k_1875)*2.4)+(x_1871*9.0));double b_1877=(0.35+(double(imod(k_1875,3))*0.3));P_sph((x_1871+(((std::cos(a_1876)*r_1874)*std::sin(b_1877))*0.96)),(y_1872+(((std::sin(a_1876)*r_1874)*std::sin(b_1877))*0.96)),(z_1873+((std::cos(b_1877)*r_1874)*0.93)),0.013);}}}}}return U;}
static Fn F_f_1869=fixo(C_f_1869);
static Val C_f_1863(Fn* self,const Val* a,int n){P_c(cor(0xf0b95e),0.55);P_sph(0.0,0.0,(-0.04),0.28,0.28,0.2);P_c(cor(0xffd98e),0.5);P_sph(0.0,0.0,0.03,0.23,0.23,0.15);{int32_t k_1865=0;for(;(k_1865<4);({(k_1865++);})){P_c(cor(0xc98238),0.4);P_push();P_rz((((double(k_1865)*3.141592653589793)/4.0)+0.3));P_cap((-0.14),0.0,0.155,0.14,0.0,0.155,0.013);P_pop();}}P_c(cor(0xfff3cf),0.35);{int32_t k_1866=0;for(;(k_1866<9);({(k_1866++);})){double a_1867=(double(k_1866)*2.4);double r_1868=(0.08+(double(imod(k_1866,4))*0.04));P_sph((std::cos(a_1867)*r_1868),(std::sin(a_1867)*r_1868),(0.17-(r_1868*0.28)),0.016);}}return U;}
static Fn F_f_1863=fixo(C_f_1863);
static Val C_f_1854(Fn* self,const Val* a,int n){P_push();P_rz((-0.5));{for(int32_t t327_=0;t327_<3;t327_++){double y_1856=(CT13[t327_]);double z_1857=(CT14[t327_]);{P_push();P_at((-0.24),y_1856,z_1857);P_ry(1.5707963267948966);P_c(cor(0xa9744a),0.35);P_pat(2.0);P_cyl(0.0,0.0,0.0,0.125,0.125,0.48,0.02);P_pat(0.0);P_c(cor(0xf0d3a0),0.4);P_cyl(0.0,0.0,0.47,0.1,0.1,0.02,0.004);P_c(cor(0xc9a070),0.4);P_tor(0.0,0.0,0.49,0.055,0.007);P_c(cor(0xf0d3a0),0.4);P_cyl(0.0,0.0,(-0.01),0.1,0.1,0.02,0.004);P_pop();}}}P_c(cor(0xefe0b4),0.4);{for(int32_t t328_=0;t328_<2;t328_++){double x_1858=(CT15[t328_]);{int32_t k_1859=0;for(;(k_1859<12);({(k_1859++);})){double a_1860=(double(k_1859)*0.5236);double b_1861=(a_1860+0.5236);P_cap(x_1858,(std::cos(a_1860)*0.275),(((std::sin(a_1860)*0.275)*0.86)-0.02),x_1858,(std::cos(b_1861)*0.275),(((std::sin(b_1861)*0.275)*0.86)-0.02),0.016);}}}}P_pop();return U;}
static Fn F_f_1854=fixo(C_f_1854);
static Val C_f_1852(Fn* self,const Val* a,int n){P_push();P_ry(0.55);P_rz(0.2);P_c(cor(0xc98f5c),0.5);P_pat(2.0);P_cap(0.0,0.0,(-0.34),0.0,0.0,0.3,0.034,0.028);P_pat(0.0);P_c(cor(0xef4f48),0.6);P_cyl(0.0,0.0,(-0.2),0.04,0.04,0.08,0.01);P_c(cor(0xc3ccd6),0.95);P_push();P_at(0.0,0.0,0.2);P_rx(1.5707963267948966);P_geo(T[71].v(),0.1,0.0,(-0.035),0.26,0.24,0.07);P_pop();P_c(cor(0xeef3f8),0.98);P_push();P_at(0.22,0.0,0.2);P_rx(1.5707963267948966);P_geo(T[71].v(),0.0,0.0,(-0.02),0.07,0.3,0.04);P_pop();P_c(cor(0x8f99a6),0.9);P_box((-0.06),0.0,0.13,0.08,0.09,0.14,0.02);P_pop();return U;}
static Fn F_f_1852=fixo(C_f_1852);
static Val C_f_1850(Fn* self,const Val* a,int n){return orange_1847(0.26);}
static Fn F_f_1850=fixo(C_f_1850);

Val feather_1830(Val c1_1832,Val c2_1833){P_push();P_ry(0.5);P_rx(0.2);P_c(c2_1833,0.5);P_cap(0.0,0.0,(-0.34),0.0,0.0,0.26,0.012,0.006);{int32_t i_1834=0;for(;(i_1834<9);({(i_1834++);})){double u_1835=(double(i_1834)/8.0);double z_1836=((-0.16)+(u_1835*0.42));double w_1837=(0.115*std::pow(std::sin((jmin(1.0,(0.18+(u_1835*0.86)))*3.141592653589793)),0.7));{for(int32_t t324_=0;t324_<2;t324_++){int32_t s_1838=(CT12[t324_]);P_push();P_at(0.0,0.0,z_1836);P_rx(((-double(s_1838))*0.62));P_c(((imod(i_1834,2)!=0)?c1_1832:j_shade(c1_1832,0.95)),0.4);P_sph(0.0,((double(s_1838)*w_1837)*0.62),0.02,0.014,(w_1837*0.72),0.034);P_pop();}}}}P_c(c1_1832,0.4);P_sph(0.0,0.0,0.29,0.014,0.03,0.05);P_pop();return U;}
Val lantern_1839(bool lit_1841,Val t_1842){P_c(cor(0x4a4f5c),0.75);P_cyl(0.0,0.0,(-0.3),0.17,0.15,0.07,0.025);P_cyl(0.0,0.0,0.13,0.15,0.08,0.07,0.025);P_push();P_at(0.0,0.0,0.25);P_ry(1.5707963267948966);P_tor(0.0,0.0,0.0,0.085,0.017);P_pop();{int32_t k_1843=0;for(;(k_1843<4);({(k_1843++);})){double a_1844=(((double(k_1843)*3.141592653589793)/2.0)+0.78);P_cap((std::cos(a_1844)*0.135),(std::sin(a_1844)*0.135),(-0.24),(std::cos(a_1844)*0.135),(std::sin(a_1844)*0.135),0.15,0.014);}}P_c((lit_1841?cor(0xf6ffc8):cor(0xcfe4ee)),0.95,(lit_1841?0.75:0.05));P_cyl(0.0,0.0,(-0.235),0.118,0.118,0.37,0.03);if(lit_1841){{int32_t k_1845=0;for(;(k_1845<5);({(k_1845++);})){double a_1846=(((tru(t_1842)?num(t_1842):0.0)*1.6)+(double(k_1845)*1.257));P_c(cor(0xffffe0),0.4,1.0);P_sph((std::cos(a_1846)*0.125),(std::sin(a_1846)*0.125),((-0.06)+(std::sin(((a_1846*2.0)+double(k_1845)))*0.09)),0.024);P_glow((std::cos(a_1846)*0.125),(std::sin(a_1846)*0.125),((-0.06)+(std::sin(((a_1846*2.0)+double(k_1845)))*0.09)),0.14,cor(0xe8ff9a),0.6);}}P_glow(0.0,0.0,(-0.05),0.52,cor(0xe8ff9a),0.35);}return U;}
Val orange_1847(double r_1849){P_c(cor(0xff9422),0.62);P_sph(0.0,0.0,0.0,r_1849,r_1849,(r_1849*0.95));P_c(cor(0x58a844),0.5);P_push();P_at(0.0,0.0,(r_1849*0.9));P_rz(0.6);P_ry((-0.5));P_geo(T[62].v(),(r_1849*0.5),0.0,0.0,(r_1849*0.55),(r_1849*0.55),(r_1849*0.12));P_pop();P_c(cor(0x6a4a2a),0.4);P_cyl(0.0,0.0,(r_1849*0.86),(r_1849*0.07),(r_1849*0.06),(r_1849*0.16),0.005);return U;}
Val bow_1924(Val c_1926){P_c(c_1926,0.5);P_sph(0.0,0.0,0.0,0.05,0.05,0.04);{for(int32_t t326_=0;t326_<2;t326_++){int32_t s_1927=(CT12[t326_]);P_push();P_at(0.0,0.0,0.0);P_rz(((double(s_1927)*1.2)+0.8));P_sph(0.1,0.0,0.01,0.1,0.055,0.035);P_pop();}}return U;}
Val draw_1973(Val k_1975,Val t_1976){Val f_1977=idx(D_1824,k_1975);if(tru(f_1977)){P_push();Go{f_1977}({PENV,t_1976});P_pop();}return U;}

void init_items3(){








D_1824=({Val t322_=objn(KS36,18);Val* q=t322_.obj()->v;q[0]=fnv(&F_f_1850);q[1]=fnv(&F_f_1852);q[2]=fnv(&F_f_1854);q[3]=fnv(&F_f_1863);q[4]=fnv(&F_f_1869);q[5]=fnv(&F_f_1878);q[6]=fnv(&F_f_1880);q[7]=fnv(&F_f_1883);q[8]=fnv(&F_f_1886);q[9]=fnv(&F_f_1889);q[10]=fnv(&F_f_1891);q[11]=fnv(&F_f_1894);q[12]=fnv(&F_f_1897);q[13]=fnv(&F_f_1901);q[14]=fnv(&F_f_1906);q[15]=fnv(&F_f_1908);q[16]=fnv(&F_f_1916);q[17]=fnv(&F_f_1921);t322_;});



oas{D_1824}({({Val t323_=objn(KS37,14);Val* q=t323_.obj()->v;q[0]=fnv(&F_f_1928);q[1]=fnv(&F_f_1931);q[2]=fnv(&F_f_1936);q[3]=fnv(&F_f_1941);q[4]=fnv(&F_f_1943);q[5]=fnv(&F_f_1945);q[6]=fnv(&F_f_1947);q[7]=fnv(&F_f_1951);q[8]=fnv(&F_f_1955);q[9]=fnv(&F_f_1958);q[10]=fnv(&F_f_1960);q[11]=fnv(&F_f_1963);q[12]=fnv(&F_f_1966);q[13]=fnv(&F_f_1969);t323_;})});

YAW_1827=objc(KS38,874,5);






}
