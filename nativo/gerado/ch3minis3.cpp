// made by nativo/conversor from html/fonte/ch3minis3.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[18];
extern const double CT308[];const double CT308[]={(-0.25),0.25};
Val TN_10354=U;static Raiz R_TN_10354(&TN_10354);
Val EN_10355=U;static Raiz R_EN_10355(&EN_10355);
Val OB_10358=U;static Raiz R_OB_10358(&OB_10358);
Val PD_10360=U;static Raiz R_PD_10360(&PD_10360);

static Val C_f_10407(Fn* self,const Val* a,int n){Val p_10408=(n>0?a[0]:U);return (tru(p_10408)?nv(3.86):nv(5.5));}
static Fn F_f_10407=fixo(C_f_10407);
static Val C_f_10400(Fn* self,const Val* a,int n){Val gp_10391=self->c[0];Val g_10402=(n>1?a[1]:U);Val st_10403=(n>2?a[2]:U);bellTick_4785(({Val t2066_=get(g_10402,&T[714],HH[13]);tru(t2066_)?t2066_:nv(0.016);}));P_push();P_at(0.0,0.0,0.0);belfry_4769(g_10402,obj(KS561,{Go{gp_10391}({}),nv(2.5),(port_10363()?nv(0.86):nv(1.12)),get(st_10403,&T[821],HH[14]),nv(0.42)}));P_pop();{int32_t k_10404=0;for(;(k_10404<5);({(k_10404++);})){double l_10405=jmax(0.0,(1.0-((num(get(g_10402,&T[49],HH[15]))-num(idx(get(st_10403,&T[674],HH[16]),k_10404)))/0.7)));if((l_10405>0.0)){{int32_t q_10406=0;for(;(q_10406<2);({(q_10406++);})){P_spr(3.0,(double((k_10404-2))*num(Go{gp_10391}({}))),0.3,1.55,(0.3+((1.0-l_10405)*(0.7+(double(q_10406)*0.3)))),NN,idx(BC_4524,k_10404),(l_10405*0.5),objc(KS300,6520,1));}}}}}return U;}
static Val C_f_10398(Fn* self,const Val* a,int n){Val gp_10391=self->c[0];Val i_10399=(n>0?a[0]:U);return arr({nv(((num(i_10399)-2.0)*num(Go{gp_10391}({})))),nv(0.1),nv(1.15),nv((num(Go{gp_10391}({}))*0.5)),nv(0.85)});}
static Val C_gp_10394(Fn* self,const Val* a,int n){return (port_10363()?nv(0.68):nv(0.95));}
static Fn F_gp_10394=fixo(C_gp_10394);
static Val C_f_10367(Fn* self,const Val* a,int n){return nv(0.0);}
static Fn F_f_10367=fixo(C_f_10367);
static Val C_f_10426(Fn* self,const Val* a,int n){Val t_10428=(n>1?a[1]:U);Val h_10429=(n>2?a[2]:U);P_c(cor(0x3a2a4a),0.7);P_push();P_rz((tru(h_10429)?num(idx(h_10429,0)):0.6));P_cap(0.0,0.04,0.1,0.0,(-0.3),0.1,0.03,0.02);P_pop();P_push();P_rz((tru(h_10429)?num(idx(h_10429,1)):(-1.0)));P_cap(0.0,0.06,0.125,0.0,(-0.46),0.125,0.024,0.014);P_pop();P_c(cor(0xffcb4a),0.95);P_sph(0.0,0.0,0.14,0.045);return U;}
static Fn F_f_10426=fixo(C_f_10426);
static Val C_f_10423(Fn* self,const Val* a,int n){Val t_10425=(n>1?a[1]:U);P_c(cor(0x3f8fe8),0.98,0.22);P_geo(T[64].v(),0.0,0.0,0.0,0.2,0.2,0.15);P_c(cor(0x8fc8ff),0.98,0.3);P_geo(T[64].v(),0.0,0.0,0.1,0.1,0.1,0.07);P_glow(0.0,0.0,0.2,0.46,cor(0x6fb8ff),(0.24+(0.1*std::sin((num(t_10425)*3.0)))));return U;}
static Fn F_f_10423=fixo(C_f_10423);
static Val C_f_10420(Fn* self,const Val* a,int n){Val t_10422=(n>1?a[1]:U);P_push();P_rz(((-num(t_10422))*1.5));P_c(cor(0xe08a4a),0.92);P_geo(T[60].v(),0.0,0.0,0.0,0.24,0.24,0.07);P_c(cor(0xa85a2a),0.8);P_cyl(0.0,0.0,0.05,0.05,0.05,0.05,0.01);P_pop();return U;}
static Fn F_f_10420=fixo(C_f_10420);
static Val C_f_10417(Fn* self,const Val* a,int n){Val t_10419=(n>1?a[1]:U);P_push();P_rz(num(t_10419));P_c(cor(0xffcb4a),0.92);P_geo(T[60].v(),0.0,0.0,0.0,0.36,0.36,0.07);P_c(cor(0xc9862a),0.8);P_tor(0.0,0.0,0.07,0.19,0.018);P_cyl(0.0,0.0,0.05,0.06,0.06,0.05,0.01);P_pop();return U;}
static Fn F_f_10417=fixo(C_f_10417);
static Val C_f_10409(Fn* self,const Val* a,int n){Val t_10411=(n>1?a[1]:U);P_c(cor(0x8fb0d8),0.92);Val c_10412=NIL;{int32_t k_10413=0;for(;(k_10413<=30);({(k_10413++);})){double a_10414=((double(k_10413)*0.52)+(num(t_10411)*0.2));double r_10415=(0.05+(double(k_10413)*0.0075));Val d_10416=arr({nv((std::cos(a_10414)*r_10415)),nv((std::sin(a_10414)*r_10415)),nv(0.03)});if(tru(c_10412)){({Buf t2065_;t2065_.all(c_10412);t2065_.all(d_10416);t2065_.one(nv(0.013));P_cap(t2065_.n(0),t2065_.n(1),t2065_.n(2),t2065_.n(3),t2065_.n(4),t2065_.n(5),t2065_.n(6),t2065_.n(7));});}(c_10412=d_10416);}}return U;}
static Fn F_f_10409=fixo(C_f_10409);
static Val C_f_10382(Fn* self,const Val* a,int n){Val t_10384=(n>1?a[1]:U);P_c(cor(0xffcb4a),0.94);Val c_10385=NIL;{int32_t k_10386=0;for(;(k_10386<=22);({(k_10386++);})){double a_10387=((-2.6)+((double(k_10386)/22.0)*5.2));Val d_10388=arr({nv((std::sin(a_10387)*0.24)),nv(0.0),nv((((-std::cos(a_10387))*0.26)+0.08))});if(tru(c_10385)){({Buf t2064_;t2064_.all(c_10385);t2064_.all(d_10388);t2064_.one(nv(0.012));P_cap(t2064_.n(0),t2064_.n(1),t2064_.n(2),t2064_.n(3),t2064_.n(4),t2064_.n(5),t2064_.n(6),t2064_.n(7));});}(c_10385=d_10388);}}P_push();P_at(0.0,0.01,(-0.24));P_rx(1.5707963267948966);P_tor(0.0,0.0,0.0,0.075,0.02);P_c(cor(0x5a3a1a),0.4);P_cyl(0.0,0.0,(-0.012),0.066,0.066,0.02,0.004);P_pop();P_c(cor(0xffcb4a),0.9);{int32_t k_10389=0;for(;(k_10389<5);({(k_10389++);})){P_sph((std::sin((double(k_10389)*1.257))*0.105),0.01,((-0.24)+(std::cos((double(k_10389)*1.257))*0.105)),0.016);}}return U;}
static Fn F_f_10382=fixo(C_f_10382);
static Val C_f_10380(Fn* self,const Val* a,int n){P_push();P_rx((-1.2));P_rz(3.141592653589793);P_c(cor(0xff8f86),0.45);P_geo(T[75].v(),0.0,0.0,(-0.04),0.25,0.25,0.25);P_c(cor(0xd9685f),0.5);P_sph(0.0,(-0.115),0.02,0.06,0.035,0.04);P_pop();return U;}
static Fn F_f_10380=fixo(C_f_10380);
static Val C_f_10378(Fn* self,const Val* a,int n){P_c(cor(0xfff6e2),0.35);P_box(0.0,0.0,(-0.15),0.52,0.025,0.34,0.008);front_10129(0.0,0.016,0.0);P_c(cor(0x8fc8e8),0.3);P_box((-0.06),0.0,0.0,0.36,0.26,0.004,0.001);P_c(cor(0xe0a63e),0.5);P_geo(T[59].v(),(-0.06),(-0.02),0.004,0.06,0.13,0.006);P_c(cor(0xd8404a),0.5);P_box(0.2,0.09,0.0,0.07,0.08,0.005,0.001);P_pop();return U;}
static Fn F_f_10378=fixo(C_f_10378);
static Val C_f_10375(Fn* self,const Val* a,int n){P_c(cor(0x4fae5a),0.55);P_sph(0.0,0.0,0.0,0.05,0.045,0.045);{for(int32_t t2063_=0;t2063_<2;t2063_++){int32_t s_10377=(CT2[t2063_]);P_push();P_at((double(s_10377)*0.12),0.0,0.02);P_ry((double(s_10377)*0.25));P_sph(0.0,0.0,0.0,0.12,0.03,0.075);P_pop();P_cap((double(s_10377)*0.02),0.01,(-0.02),(double(s_10377)*0.11),0.02,(-0.2),0.035,0.045);}}return U;}
static Fn F_f_10375=fixo(C_f_10375);
static Val C_f_10373(Fn* self,const Val* a,int n){P_c(cor(0xefe2c6),0.35);P_box(0.0,0.0,(-0.17),0.5,0.03,0.38,0.01);P_c(cor(0xd9c7a2),0.3);P_cube(0.0,0.017,(-0.13),0.42,0.004,0.3);P_c(cor(0xc4b08a),0.3);front_10129(0.0,0.02,0.0);P_geo(T[59].v(),0.05,(-0.03),0.0,0.05,0.12,0.004);P_cyl((-0.1),0.06,0.0,0.045,0.045,0.004,0.001);P_box((-0.1),(-0.04),0.0,0.09,0.1,0.004,0.001);P_pop();return U;}
static Fn F_f_10373=fixo(C_f_10373);

Val G_10362(){return get(A_65,&T[12],HH[0]);}
bool port_10363(){Val l_10364=get(G_10362(),&T[122],HH[1]);return (num(get(l_10364,&T[1201],HH[2]))<num(get(l_10364,&T[1202],HH[3])));}
Val NS_10365(Val t_10366){return obj(KS559,{t_10366,nv(0.016),NIL,fnv(&F_f_10367)});}
Val fig_10368(Val e_10370,Val t_10371,Val o_10372){return ({Val t2056_=oas{e_10370}({o_10372});draw_8108(t2056_,NS_10365(t_10371),objc(KS396,6290,1));});}
Val bells_10390(){Val gp_10391=fnv(&F_gp_10394);auto hit_10392=[&](Val i_10396)->Val{Val b_10397=idx(BELL_4523,i_10396);({Val t2057_=b_10397;set(t2057_,&T[709],HH[5],add(get(t2057_,&T[709],HH[4]),nv(((tru(mod(num(i_10396),2.0))?1.0:(-1.0))*3.4))));});set(b_10397,&T[820],HH[7],get(G_10362(),&T[49],HH[6]));Go{get(AUDIO_51,&T[998],HH[8])}({T[76].v(),idx(TN_10354,i_10396),nv(0.9)});Go{get(AUDIO_51,&T[998],HH[9])}({T[76].v(),add(idx(TN_10354,i_10396),nv(12.0)),nv(0.3)});Go{get(AUDIO_51,&T[998],HH[10])}({T[1213].v(),nv((num(idx(TN_10354,i_10396))-12.0)),nv(0.3)});return U;};return obj(KS542,{T[846].v(),nv(5.0),BC_4524,clo(C_f_10398,{gp_10391}),clo(C_f_10400,{gp_10391}),obj(KS560,{fnv(&F_f_10407),nv(3.0),nv(1.42),nv(0.42),nv(0.98),nv(0.61),nv(0.56),nv(0.66),nv(0.76),cor(0x3a2438)})});}
static Val W_bells_10390(Fn*,const Val* a,int n){return bells_10390();}
Fn F_bells_10390=fixo(W_bells_10390);
Val dial_10430(Val t_10432,Val f_10433,Val h_10434,Val o_10435){(o_10435=(tru(o_10435)?o_10435:obj0()));Val SL_10436=({Val t2060_=get(o_10435,&T[1214],HH[11]);tru(t2060_)?t2060_:nv(1.1);});P_c(cor(0xa8653a),0.45);{for(int32_t t2061_=0;t2061_<2;t2061_++){int32_t s_10437=(CT2[t2061_]);{P_box(0.0,(double(s_10437)*(0.77+(num(SL_10436)/2.0))),(-0.06),0.62,num(SL_10436),0.09,0.035);P_c(cor(0x7a4527),0.4);{for(int32_t t2062_=0;t2062_<2;t2062_++){double x_10438=(CT308[t2062_]);{int32_t k_10439=0;for(;(double(k_10439)<std::floor(((num(SL_10436)-0.16)/0.16)));({(k_10439++);})){P_cube(x_10438,(double(s_10437)*(0.92+(double(k_10439)*0.16))),0.03,0.02,0.08,0.01);}}}}P_c(cor(0xa8653a),0.45);}}}P_c(cor(0xffcb4a),0.93);P_cyl(0.0,0.0,(-0.1),0.98,0.98,0.2,0.06);P_c(cor(0xfff6e2),0.5);P_cyl(0.0,0.0,0.06,0.86,0.86,0.05,0.02);P_c(cor(0xc9862a),0.85);P_tor(0.0,0.0,0.1,0.9,0.05);{int32_t k_10440=0;for(;(k_10440<12);({(k_10440++);})){double a_10441=((double(k_10440)*3.141592653589793)/6.0);P_c(cor(0x7a4a3a),0.5);P_push();P_rz(a_10441);P_cube(0.0,(-0.76),0.105,((imod(k_10440,3)!=0)?0.025:0.05),0.1,0.02);P_pop();}}P_push();P_at(0.86,(-0.365),0.0);P_rz((-0.4));P_ry(1.5707963267948966);P_c(cor(0xffcb4a),0.93);P_cyl(0.0,0.0,(-0.02),0.1,0.12,0.26,0.03);P_lod((-1.0));{int32_t k_10442=0;for(;(k_10442<10);({(k_10442++);})){P_cube((std::cos((double(k_10442)*0.628))*0.12),(std::sin((double(k_10442)*0.628))*0.12),0.13,0.03,0.03,0.1);}}P_lod(0.0);P_pop();if(tru(f_10433)){Go{f_10433}({});}if(tru(h_10434)){Go{get(PD_10360,&T[1215],HH[12])}({PENV,t_10432,h_10434});}return U;}

void init_ch3minis3(){














TN_10354=arrc(9423,5);

EN_10355=obj(KS555,{objc(KS554,9428,3),objc(KS554,9431,3),objc(KS556,374,2),objc(KS554,9434,3)});





OB_10358=obj(KS557,{fnv(&F_f_10373),fnv(&F_f_10375),fnv(&F_f_10378),fnv(&F_f_10380),fnv(&F_f_10382)});


PD_10360=obj(KS558,{fnv(&F_f_10409),fnv(&F_f_10417),fnv(&F_f_10420),fnv(&F_f_10423),fnv(&F_f_10426)});




}
