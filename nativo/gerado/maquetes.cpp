// made by nativo/conversor from html/fonte/maquetes.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[3];
extern const double CT355[];const double CT355[]={(-0.32),0.3,0.0};
extern const double CT356[];const double CT356[]={(-0.14),(-0.05),0.28};
extern const double CT357[];const double CT357[]={0.82,1.0,0.62};
Val MAQUETES_64=U;static Raiz R_MAQUETES_64(&MAQUETES_64);
Val SET_12274=U;static Raiz R_SET_12274(&SET_12274);

static Val C_f_12287(Fn* self,const Val* a,int n){P_c(cor(0x8ad968),0.3);P_sph(0.0,0.0,(-0.34),0.8,0.6,0.42);P_c(cor(0xfff3e0),0.4);P_cyl(0.0,(-0.05),0.02,0.2,0.13,0.62,0.02);P_c(cor(0x5f8fd0),0.5);P_geo(T[85].v(),0.0,(-0.05),0.62,0.19,0.19,0.24);P_push();P_at(0.0,0.14,0.66);P_ry(0.5);P_c(cor(0xfffaf0),0.4);{int32_t k_12289=0;for(;(k_12289<4);({(k_12289++);})){P_push();P_ry(((double(k_12289)*3.141592653589793)/2.0));P_box(0.03,0.0,0.07,0.13,0.02,0.38,0.008);P_pop();}}P_pop();return U;}
static Fn F_f_12287=fixo(C_f_12287);
static Val C_f_12284(Fn* self,const Val* a,int n){P_pat(3.0);P_c(cor(0xb0a290),0.3);P_sph(0.0,(-0.1),0.1,0.66,0.44,0.62);P_sph((-0.36),0.06,0.02,0.36,0.34,0.36);P_sph(0.38,0.04,0.02,0.34,0.32,0.34);P_pat(0.0);P_c(cor(0x1a1220),0.2);P_sph(0.0,0.26,0.16,0.26,0.16,0.32);P_c(cor(0xc98f5c),0.4);{for(int32_t t2258_=0;t2258_<2;t2258_++){int32_t s_12286=(CT12[t2258_]);P_box((double(s_12286)*0.27),0.38,(-0.02),0.08,0.08,0.5,0.02);}}P_box(0.0,0.38,0.46,0.72,0.1,0.09,0.02);return U;}
static Fn F_f_12284=fixo(C_f_12284);
static Val C_f_12282(Fn* self,const Val* a,int n){P_sc(0.9);P_c(cor(0xf3dca6),0.25);P_sph(0.0,0.0,(-0.12),0.72,0.5,0.2);P_c(cor(0xfffdf8),0.5);P_cyl(0.0,(-0.05),0.02,0.23,0.15,0.9,0.03);P_c(cor(0xef4f48),0.5);P_cyl(0.0,(-0.05),0.26,0.207,0.187,0.2,0.01);P_cyl(0.0,(-0.05),0.62,0.182,0.166,0.16,0.01);P_c(cor(0xffe27a),0.7,0.5);P_cyl(0.0,(-0.05),0.92,0.1,0.1,0.13,0.01);P_c(cor(0xef4f48),0.5);P_geo(T[85].v(),0.0,(-0.05),1.04,0.16,0.16,0.16);P_c(cor(0xffb09c),0.6);P_geo(T[80].v(),0.42,0.26,0.08,0.13,0.13,0.13);return U;}
static Fn F_f_12282=fixo(C_f_12282);
static Val C_f_12277(Fn* self,const Val* a,int n){{for(int32_t t2257_=0;t2257_<3;t2257_++){double x_12279=(CT355[t2257_]);double y_12280=(CT356[t2257_]);double s_12281=(CT357[t2257_]);{P_pat(2.0);P_c(cor(0x8a5c3c),0.3);P_cyl(x_12279,y_12280,0.0,(0.08*s_12281),(0.06*s_12281),(0.34*s_12281),0.01);P_pat(1.0);P_c(cor(0x4fae4a),0.35);P_sph(x_12279,y_12280,(0.55*s_12281),(0.34*s_12281),(0.34*s_12281),(0.32*s_12281));P_c(cor(0x76cc56),0.35);P_sph((x_12279-(0.08*s_12281)),(y_12280+(0.1*s_12281)),(0.68*s_12281),(0.22*s_12281),(0.22*s_12281),(0.2*s_12281));P_pat(0.0);}}}return U;}
static Fn F_f_12277=fixo(C_f_12277);
static Val C_f_12275(Fn* self,const Val* a,int n){P_rz((-0.52));P_sc(0.9);P_c(cor(0xfff3e0),0.35);P_box(0.0,0.0,0.0,0.86,0.6,0.52,0.05);P_push();P_at((-0.43),(-0.3),0.0);roof_2366(nv(0.86),nv(0.6),0.52,0.4,T[109].v(),cor(0xe8574a),objc(KS635,10779,4));P_pop();P_c(cor(0x4f9e6a),0.5);P_box(0.12,0.31,0.0,0.2,0.04,0.34,0.04);P_c(cor(0xffe9a0),0.6,0.3);P_box((-0.2),0.31,0.2,0.17,0.03,0.17,0.03);P_c(cor(0xc98f5c),0.4);P_box(0.26,(-0.08),0.62,0.12,0.12,0.36,0.02);return U;}
static Fn F_f_12275=fixo(C_f_12275);


void init_maquetes(){
SET_12274=obj(KS634,{fnv(&F_f_12275),fnv(&F_f_12277),fnv(&F_f_12282),fnv(&F_f_12284),fnv(&F_f_12287)});

MAQUETES_64=oas{SET_12274}({get(ALIEN_46,&T[1190],HH[0]),get(ALIEN3_47,&T[1190],HH[1])});

}
