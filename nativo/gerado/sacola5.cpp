// made by nativo/conversor from html/fonte/sacola5.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[2];
extern const double CT352[];const double CT352[]={0.02,(-0.05),0.04};
extern const double CT353[];const double CT353[]={0.02,(-0.04),(-0.06)};
extern const int32_t CT354[];const int32_t CT354[]={0,2,4};
Val SACOLA5_63=U;static Raiz R_SACOLA5_63(&SACOLA5_63);
Val D_12240=U;static Raiz R_D_12240(&D_12240);

static Val C_f_12277(Fn* self,const Val* a,int n){P_push();P_rz((-0.5));P_ry((-0.35));P_rx(0.3);P_sc(1.05);P_c(cor(0xfff6e0),0.35);{for(int32_t t2257_=0;t2257_<2;t2257_++){int32_t s_12279=(CT12[t2257_]);{P_push();P_at((-0.02),(double(s_12279)*0.1),0.05);P_rx((double(s_12279)*0.16));P_rz((double(s_12279)*(-0.32)));P_box(0.0,0.0,0.0,0.62,0.17,0.014,0.005);P_pop();P_push();P_at((-0.04),(double(s_12279)*0.03),(-0.03));P_rx((double(s_12279)*1.15));P_box(0.0,0.0,(-0.0),0.58,0.12,0.012,0.004);P_pop();}}}P_c(cor(0xe6d6b0),0.35);P_cap((-0.32),0.0,0.06,0.33,0.0,0.03,0.014);P_c(cor(0x7a5a4a),0.3);{int32_t k_12280=0;for(;(k_12280<3);({(k_12280++);})){P_push();P_at(((-0.16)+(double(k_12280)*0.1)),0.13,0.07);P_rx(0.16);P_box(0.0,0.0,0.0,0.014,0.12,0.006,0.002);P_pop();}}P_c(cor(0xe2574a),0.5);P_geo(T[61].v(),(-0.2),(-0.13),0.08,0.04,0.04,0.012);P_pop();return U;}
static Fn F_f_12277=fixo(C_f_12277);
static Val C_f_12273(Fn* self,const Val* a,int n){P_push();P_rx(0.12);P_ry(0.28);P_at(0.0,0.0,(-0.14));P_sc(0.27);P_c(cor(0xffcb4a),0.75,0.06);P_cyl(0.0,0.0,0.0,0.86,0.9,0.34,0.03);P_c(cor(0xc9862a),0.5);P_cyl(0.0,0.0,0.03,0.82,0.84,0.33,0.02);{int32_t k_12275=0;for(;(k_12275<9);({(k_12275++);})){P_push();P_rz((((double(k_12275)*6.283185307179586)/9.0)+0.35));P_at(0.89,0.0,0.3);P_ry(0.1);P_basis(0.0,1.0,0.0,0.0,0.0,1.0,1.0,0.0,0.0);P_c(cor(0xffcb4a),0.75,0.06);P_geo(T[64].v(),0.0,0.12,(-0.03),0.33,0.4,0.06);P_c(pick(9444,3,imod(k_12275,3)),0.6,0.1);P_sph(0.0,0.52,0.0,0.1);P_pop();}}{int32_t k_12276=0;for(;(k_12276<9);({(k_12276++);})){P_push();P_rz((((double(k_12276)*6.283185307179586)/9.0)+0.35));P_at(0.9,0.0,0.15);P_ry(1.5707963267948966);P_c(pick(9444,3,imod((k_12276+1),3)),0.7,0.08);P_geo(T[59].v(),0.0,0.0,(-0.02),0.11,0.11,0.05);P_pop();}}P_pop();return U;}
static Fn F_f_12273=fixo(C_f_12273);
static Val C_f_12269(Fn* self,const Val* a,int n){P_push();P_rz(0.25);P_c(cor(0xee4f3f),0.45);P_box(0.0,0.0,(-0.3),0.3,0.46,0.56,0.1);P_c(cor(0xff6f5f),0.45);P_box(0.16,0.0,(-0.26),0.12,0.34,0.26,0.05);P_c(cor(0xc93a2c),0.45);P_box(0.0,0.0,0.04,0.32,0.48,0.022,0.008);P_c(cor(0xffd23f),0.6);P_push();P_at(0.228,0.0,(-0.13));P_ry(1.5707963267948966);P_geo(T[59].v(),0.0,0.0,0.0,0.075,0.075,0.02);P_pop();P_push();P_at(0.0,0.0,0.25);P_rx(1.5707963267948966);P_c(cor(0xc93a2c),0.45);P_tor(0.0,0.0,0.0,0.065,0.02);P_pop();{for(int32_t t2256_=0;t2256_<2;t2256_++){int32_t s_12272=(CT12[t2256_]);P_c(cor(0xc93a2c),0.45);P_cap((-0.14),(double(s_12272)*0.13),0.2,(-0.24),(double(s_12272)*0.15),0.0,0.03);P_cap((-0.24),(double(s_12272)*0.15),0.0,(-0.14),(double(s_12272)*0.15),(-0.24),0.03);}}P_push();P_at(0.16,0.13,0.13);P_rx(0.2);P_sc(0.35);Go{get(TOY_6725,&T[934],HH[0])}({PENV});P_pop();P_pop();return U;}
static Fn F_f_12269=fixo(C_f_12269);
static Val C_f_12267(Fn* self,const Val* a,int n){P_push();P_rz(0.7853981633974483);P_rx(0.35);P_sc(3.6);P_at(0.0,0.0,(-0.02));chocalho_10107();P_pop();return U;}
static Fn F_f_12267=fixo(C_f_12267);
static Val C_f_12259(Fn* self,const Val* a,int n){P_push();P_rz(0.1);P_c(cor(0xf3e2c0),0.3);P_sph(0.0,0.0,(-0.1),0.24,0.22,0.22);P_c(cor(0xe6d2aa),0.3);P_cyl(0.0,0.0,0.08,0.1,0.14,0.12,0.03);P_c(cor(0x4fa86a),0.45);P_tor(0.0,0.0,0.09,0.105,0.022);P_cap(0.09,0.05,0.09,0.2,0.09,(-0.02),0.014);P_cap(0.09,0.02,0.09,0.2,0.02,(-0.05),0.014);P_push();P_at(0.225,0.0,(-0.12));P_ry(1.5707963267948966);P_c(cor(0xffffff),0.5);{int32_t k_12261=0;for(;(k_12261<9);({(k_12261++);})){P_push();P_rz(((double(k_12261)*6.283185307179586)/9.0));P_geo(T[63].v(),0.03,0.0,0.0,0.1,0.09,0.02);P_pop();}}P_c(cor(0xffcf2a),0.5);P_sph(0.0,0.0,0.02,0.044,0.044,0.03);P_pop();{for(int32_t t2255_=0;t2255_<3;t2255_++){double x_12262=(CT352[t2255_]);double y_12263=(CT353[t2255_]);int32_t a_12264=(CT354[t2255_]);P_push();P_at(x_12262,y_12263,0.22);P_rz(double(a_12264));P_ry(0.5);P_c(cor(0xffffff),0.5);h_forEach(arrc(10792,6),[&](Val a0_,int32_t a1_,Val a2_)->void{int32_t k_12266=i32(num(a0_));P_push();P_rz(((double(k_12266)*3.141592653589793)/3.0));P_geo(T[63].v(),0.01,0.0,0.0,0.055,0.05,0.014);P_pop();});P_c(cor(0xffcf2a),0.5);P_sph(0.0,0.0,0.012,0.024);P_pop();}}P_pop();return U;}
static Fn F_f_12259=fixo(C_f_12259);
static Val C_f_12256(Fn* self,const Val* a,int n){P_push();P_ry(1.02);P_rz(0.5);P_c(cor(0xe8c080),0.5);P_box(0.0,0.0,0.0,0.62,0.17,0.05,0.022);P_c(cor(0xf6dca8),0.45);P_box(0.2,0.0,0.012,0.24,0.165,0.034,0.014);P_c(cor(0xc9543f),0.45);P_box((-0.16),0.0,0.047,0.12,0.1,0.008,0.003);P_c(cor(0xa8743f),0.4);P_lod((-1.0));{int32_t k_12258=0;for(;(k_12258<5);({(k_12258++);})){P_cap((-0.28),((-0.06)+(double(k_12258)*0.03)),0.05,0.06,((-0.06)+(double(k_12258)*0.03)),0.05,0.004);}}P_lod(0.0);P_pop();return U;}
static Fn F_f_12256=fixo(C_f_12256);
static Val C_f_12249(Fn* self,const Val* a,int n){P_push();P_sc(1.05);P_at(0.0,0.0,(-0.04));P_c(cor(0xfffaf0),0.45);P_cyl(0.0,0.0,(-0.3),0.14,0.21,0.42,0.02);{int32_t k_12252=0;for(;(k_12252<10);({(k_12252++);})){P_push();P_rz(((double(k_12252)*6.283185307179586)/10.0));P_c(cor(0xe2483f),0.5);P_push();P_at(0.143,0.0,(-0.29));P_ry(0.165);P_box(0.0,0.0,0.0,0.02,0.055,0.41,0.006);P_pop();P_pop();}}Val r_12251=seeded_104(nv(3.0));{int32_t k_12253=0;for(;(k_12253<26);({(k_12253++);})){double a_12254=(double(k_12253)*2.4);double q_12255=(0.19*std::sqrt(((double(k_12253)+0.5)/26.0)));P_c(pick(10789,3,imod(k_12253,3)),0.32,0.05);({double t2254_=((0.14+(0.13*std::sqrt((1.0-std::pow((q_12255/0.21),2.0)))))+(num(Go{r_12251}({}))*0.02));P_sph((std::cos(a_12254)*q_12255),(std::sin(a_12254)*q_12255),t2254_,(0.062+(num(Go{r_12251}({}))*0.012)));});}}P_pop();return U;}
static Fn F_f_12249=fixo(C_f_12249);
static Val C_f_12246(Fn* self,const Val* a,int n){P_push();P_ry(0.98);P_rz((-0.1));P_c(cor(0xfffaf0),0.35);P_box(0.0,0.0,0.0,0.52,0.4,0.018,0.015);P_c(cor(0xffb0c0),0.4);P_box((-0.215),0.0,0.012,0.07,0.38,0.01,0.003);P_c(cor(0x8a6a5a),0.3);{int32_t k_12248=0;for(;(k_12248<4);({(k_12248++);})){P_box(((-0.1)+(double(k_12248)*0.085)),0.03,0.017,0.014,(0.22-(double(imod(k_12248,2))*0.05)),0.005,0.002);P_box(((-0.1)+(double(k_12248)*0.085)),(-0.135),0.017,0.035,0.035,0.005,0.004);}}P_c(cor(0xff5f7e),0.5);P_geo(T[61].v(),0.2,(-0.0),0.02,0.045,0.045,0.012);P_pop();return U;}
static Fn F_f_12246=fixo(C_f_12246);


void init_sacola5(){
D_12240=obj0();

oas{D_12240}({obj(KS633,{fnv(&F_f_12246),fnv(&F_f_12249),fnv(&F_f_12256),fnv(&F_f_12259),fnv(&F_f_12267),fnv(&F_f_12269),fnv(&F_f_12273),fnv(&F_f_12277)})});
oas{D_1824}({D_12240});
SACOLA5_63=D_12240;

}
