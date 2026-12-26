// made by nativo/conversor from html/fonte/ch3minis3.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[18];
extern const double CT308[];const double CT308[]={(-0.25),0.25};
Val TN_10643=U;static Raiz R_TN_10643(&TN_10643);
Val EN_10644=U;static Raiz R_EN_10644(&EN_10644);
Val OB_10647=U;static Raiz R_OB_10647(&OB_10647);
Val PD_10649=U;static Raiz R_PD_10649(&PD_10649);

static Val C_f_10696(Fn* self,const Val* a,int n){Val p_10697=(n>0?a[0]:U);return (tru(p_10697)?nv(3.86):nv(5.5));}
static Fn F_f_10696=fixo(C_f_10696);
static Val C_f_10689(Fn* self,const Val* a,int n){Val gp_10680=self->c[0];Val g_10691=(n>1?a[1]:U);Val st_10692=(n>2?a[2]:U);bellTick_5074(({Val t2131_=get(g_10691,&T[724],HH[13]);tru(t2131_)?t2131_:nv(0.016);}));P_push();P_at(0.0,0.0,0.0);belfry_5058(g_10691,obj(KS564,{Go{gp_10680}({}),nv(2.5),(port_10652()?nv(0.86):nv(1.12)),get(st_10692,&T[831],HH[14]),nv(0.42)}));P_pop();{int32_t k_10693=0;for(;(k_10693<5);({(k_10693++);})){double l_10694=jmax(0.0,(1.0-((num(get(g_10691,&T[54],HH[15]))-num(idx(get(st_10692,&T[684],HH[16]),k_10693)))/0.7)));if((l_10694>0.0)){{int32_t q_10695=0;for(;(q_10695<2);({(q_10695++);})){P_spr(3.0,(double((k_10693-2))*num(Go{gp_10680}({}))),0.3,1.55,(0.3+((1.0-l_10694)*(0.7+(double(q_10695)*0.3)))),NN,idx(BC_4813,k_10693),(l_10694*0.5),objc(KS303,6760,1));}}}}}return U;}
static Val C_f_10687(Fn* self,const Val* a,int n){Val gp_10680=self->c[0];Val i_10688=(n>0?a[0]:U);return arr({nv(((num(i_10688)-2.0)*num(Go{gp_10680}({})))),nv(0.1),nv(1.15),nv((num(Go{gp_10680}({}))*0.5)),nv(0.85)});}
static Val C_gp_10683(Fn* self,const Val* a,int n){return (port_10652()?nv(0.68):nv(0.95));}
static Fn F_gp_10683=fixo(C_gp_10683);
static Val C_f_10656(Fn* self,const Val* a,int n){return nv(0.0);}
static Fn F_f_10656=fixo(C_f_10656);
static Val C_f_10715(Fn* self,const Val* a,int n){Val t_10717=(n>1?a[1]:U);Val h_10718=(n>2?a[2]:U);P_c(cor(0x3a2a4a),0.7);P_push();P_rz((tru(h_10718)?num(idx(h_10718,0)):0.6));P_cap(0.0,0.04,0.1,0.0,(-0.3),0.1,0.03,0.02);P_pop();P_push();P_rz((tru(h_10718)?num(idx(h_10718,1)):(-1.0)));P_cap(0.0,0.06,0.125,0.0,(-0.46),0.125,0.024,0.014);P_pop();P_c(cor(0xffcb4a),0.95);P_sph(0.0,0.0,0.14,0.045);return U;}
static Fn F_f_10715=fixo(C_f_10715);
static Val C_f_10712(Fn* self,const Val* a,int n){Val t_10714=(n>1?a[1]:U);P_c(cor(0x3f8fe8),0.98,0.22);P_geo(T[69].v(),0.0,0.0,0.0,0.2,0.2,0.15);P_c(cor(0x8fc8ff),0.98,0.3);P_geo(T[69].v(),0.0,0.0,0.1,0.1,0.1,0.07);P_glow(0.0,0.0,0.2,0.46,cor(0x6fb8ff),(0.24+(0.1*std::sin((num(t_10714)*3.0)))));return U;}
static Fn F_f_10712=fixo(C_f_10712);
static Val C_f_10709(Fn* self,const Val* a,int n){Val t_10711=(n>1?a[1]:U);P_push();P_rz(((-num(t_10711))*1.5));P_c(cor(0xe08a4a),0.92);P_geo(T[65].v(),0.0,0.0,0.0,0.24,0.24,0.07);P_c(cor(0xa85a2a),0.8);P_cyl(0.0,0.0,0.05,0.05,0.05,0.05,0.01);P_pop();return U;}
static Fn F_f_10709=fixo(C_f_10709);
static Val C_f_10706(Fn* self,const Val* a,int n){Val t_10708=(n>1?a[1]:U);P_push();P_rz(num(t_10708));P_c(cor(0xffcb4a),0.92);P_geo(T[65].v(),0.0,0.0,0.0,0.36,0.36,0.07);P_c(cor(0xc9862a),0.8);P_tor(0.0,0.0,0.07,0.19,0.018);P_cyl(0.0,0.0,0.05,0.06,0.06,0.05,0.01);P_pop();return U;}
static Fn F_f_10706=fixo(C_f_10706);
static Val C_f_10698(Fn* self,const Val* a,int n){Val t_10700=(n>1?a[1]:U);P_c(cor(0x8fb0d8),0.92);Val c_10701=NIL;{int32_t k_10702=0;for(;(k_10702<=30);({(k_10702++);})){double a_10703=((double(k_10702)*0.52)+(num(t_10700)*0.2));double r_10704=(0.05+(double(k_10702)*0.0075));Val d_10705=arr({nv((std::cos(a_10703)*r_10704)),nv((std::sin(a_10703)*r_10704)),nv(0.03)});if(tru(c_10701)){({Buf t2130_;t2130_.all(c_10701);t2130_.all(d_10705);t2130_.one(nv(0.013));P_cap(t2130_.n(0),t2130_.n(1),t2130_.n(2),t2130_.n(3),t2130_.n(4),t2130_.n(5),t2130_.n(6),t2130_.n(7));});}(c_10701=d_10705);}}return U;}
static Fn F_f_10698=fixo(C_f_10698);
static Val C_f_10671(Fn* self,const Val* a,int n){Val t_10673=(n>1?a[1]:U);P_c(cor(0xffcb4a),0.94);Val c_10674=NIL;{int32_t k_10675=0;for(;(k_10675<=22);({(k_10675++);})){double a_10676=((-2.6)+((double(k_10675)/22.0)*5.2));Val d_10677=arr({nv((std::sin(a_10676)*0.24)),nv(0.0),nv((((-std::cos(a_10676))*0.26)+0.08))});if(tru(c_10674)){({Buf t2129_;t2129_.all(c_10674);t2129_.all(d_10677);t2129_.one(nv(0.012));P_cap(t2129_.n(0),t2129_.n(1),t2129_.n(2),t2129_.n(3),t2129_.n(4),t2129_.n(5),t2129_.n(6),t2129_.n(7));});}(c_10674=d_10677);}}P_push();P_at(0.0,0.01,(-0.24));P_rx(1.5707963267948966);P_tor(0.0,0.0,0.0,0.075,0.02);P_c(cor(0x5a3a1a),0.4);P_cyl(0.0,0.0,(-0.012),0.066,0.066,0.02,0.004);P_pop();P_c(cor(0xffcb4a),0.9);{int32_t k_10678=0;for(;(k_10678<5);({(k_10678++);})){P_sph((std::sin((double(k_10678)*1.257))*0.105),0.01,((-0.24)+(std::cos((double(k_10678)*1.257))*0.105)),0.016);}}return U;}
static Fn F_f_10671=fixo(C_f_10671);
static Val C_f_10669(Fn* self,const Val* a,int n){P_push();P_rx((-1.2));P_rz(3.141592653589793);P_c(cor(0xff8f86),0.45);P_geo(T[80].v(),0.0,0.0,(-0.04),0.25,0.25,0.25);P_c(cor(0xd9685f),0.5);P_sph(0.0,(-0.115),0.02,0.06,0.035,0.04);P_pop();return U;}
static Fn F_f_10669=fixo(C_f_10669);
static Val C_f_10667(Fn* self,const Val* a,int n){P_c(cor(0xfff6e2),0.35);P_box(0.0,0.0,(-0.15),0.52,0.025,0.34,0.008);front_10418(0.0,0.016,0.0);P_c(cor(0x8fc8e8),0.3);P_box((-0.06),0.0,0.0,0.36,0.26,0.004,0.001);P_c(cor(0xe0a63e),0.5);P_geo(T[64].v(),(-0.06),(-0.02),0.004,0.06,0.13,0.006);P_c(cor(0xd8404a),0.5);P_box(0.2,0.09,0.0,0.07,0.08,0.005,0.001);P_pop();return U;}
static Fn F_f_10667=fixo(C_f_10667);
static Val C_f_10664(Fn* self,const Val* a,int n){P_c(cor(0x4fae5a),0.55);P_sph(0.0,0.0,0.0,0.05,0.045,0.045);{for(int32_t t2128_=0;t2128_<2;t2128_++){int32_t s_10666=(CT12[t2128_]);P_push();P_at((double(s_10666)*0.12),0.0,0.02);P_ry((double(s_10666)*0.25));P_sph(0.0,0.0,0.0,0.12,0.03,0.075);P_pop();P_cap((double(s_10666)*0.02),0.01,(-0.02),(double(s_10666)*0.11),0.02,(-0.2),0.035,0.045);}}return U;}
static Fn F_f_10664=fixo(C_f_10664);
static Val C_f_10662(Fn* self,const Val* a,int n){P_c(cor(0xefe2c6),0.35);P_box(0.0,0.0,(-0.17),0.5,0.03,0.38,0.01);P_c(cor(0xd9c7a2),0.3);P_cube(0.0,0.017,(-0.13),0.42,0.004,0.3);P_c(cor(0xc4b08a),0.3);front_10418(0.0,0.02,0.0);P_geo(T[64].v(),0.05,(-0.03),0.0,0.05,0.12,0.004);P_cyl((-0.1),0.06,0.0,0.045,0.045,0.004,0.001);P_box((-0.1),(-0.04),0.0,0.09,0.1,0.004,0.001);P_pop();return U;}
static Fn F_f_10662=fixo(C_f_10662);

Val G_10651(){return get(A_66,&T[12],HH[0]);}
bool port_10652(){Val l_10653=get(G_10651(),&T[131],HH[1]);return (num(get(l_10653,&T[1211],HH[2]))<num(get(l_10653,&T[1212],HH[3])));}
Val NS_10654(Val t_10655){return obj(KS562,{t_10655,nv(0.016),NIL,fnv(&F_f_10656)});}
Val fig_10657(Val e_10659,Val t_10660,Val o_10661){return ({Val t2121_=oas{e_10659}({o_10661});draw_8397(t2121_,NS_10654(t_10660),objc(KS399,6530,1));});}
Val bells_10679(){Val gp_10680=fnv(&F_gp_10683);auto hit_10681=[&](Val i_10685)->Val{Val b_10686=idx(BELL_4812,i_10685);({Val t2122_=b_10686;set(t2122_,&T[719],HH[5],add(get(t2122_,&T[719],HH[4]),nv(((tru(mod(num(i_10685),2.0))?1.0:(-1.0))*3.4))));});set(b_10686,&T[830],HH[7],get(G_10651(),&T[54],HH[6]));Go{get(AUDIO_52,&T[1008],HH[8])}({T[81].v(),idx(TN_10643,i_10685),nv(0.9)});Go{get(AUDIO_52,&T[1008],HH[9])}({T[81].v(),add(idx(TN_10643,i_10685),nv(12.0)),nv(0.3)});Go{get(AUDIO_52,&T[1008],HH[10])}({T[1223].v(),nv((num(idx(TN_10643,i_10685))-12.0)),nv(0.3)});return U;};return obj(KS545,{T[856].v(),nv(5.0),BC_4813,clo(C_f_10687,{gp_10680}),clo(C_f_10689,{gp_10680}),obj(KS563,{fnv(&F_f_10696),nv(3.0),nv(1.42),nv(0.42),nv(0.98),nv(0.61),nv(0.56),nv(0.66),nv(0.76),cor(0x3a2438)})});}
static Val W_bells_10679(Fn*,const Val* a,int n){return bells_10679();}
Fn F_bells_10679=fixo(W_bells_10679);
Val dial_10719(Val t_10721,Val f_10722,Val h_10723,Val o_10724){(o_10724=(tru(o_10724)?o_10724:obj0()));Val SL_10725=({Val t2125_=get(o_10724,&T[1224],HH[11]);tru(t2125_)?t2125_:nv(1.1);});P_c(cor(0xa8653a),0.45);{for(int32_t t2126_=0;t2126_<2;t2126_++){int32_t s_10726=(CT12[t2126_]);{P_box(0.0,(double(s_10726)*(0.77+(num(SL_10725)/2.0))),(-0.06),0.62,num(SL_10725),0.09,0.035);P_c(cor(0x7a4527),0.4);{for(int32_t t2127_=0;t2127_<2;t2127_++){double x_10727=(CT308[t2127_]);{int32_t k_10728=0;for(;(double(k_10728)<std::floor(((num(SL_10725)-0.16)/0.16)));({(k_10728++);})){P_cube(x_10727,(double(s_10726)*(0.92+(double(k_10728)*0.16))),0.03,0.02,0.08,0.01);}}}}P_c(cor(0xa8653a),0.45);}}}P_c(cor(0xffcb4a),0.93);P_cyl(0.0,0.0,(-0.1),0.98,0.98,0.2,0.06);P_c(cor(0xfff6e2),0.5);P_cyl(0.0,0.0,0.06,0.86,0.86,0.05,0.02);P_c(cor(0xc9862a),0.85);P_tor(0.0,0.0,0.1,0.9,0.05);{int32_t k_10729=0;for(;(k_10729<12);({(k_10729++);})){double a_10730=((double(k_10729)*3.141592653589793)/6.0);P_c(cor(0x7a4a3a),0.5);P_push();P_rz(a_10730);P_cube(0.0,(-0.76),0.105,((imod(k_10729,3)!=0)?0.025:0.05),0.1,0.02);P_pop();}}P_push();P_at(0.86,(-0.365),0.0);P_rz((-0.4));P_ry(1.5707963267948966);P_c(cor(0xffcb4a),0.93);P_cyl(0.0,0.0,(-0.02),0.1,0.12,0.26,0.03);P_lod((-1.0));{int32_t k_10731=0;for(;(k_10731<10);({(k_10731++);})){P_cube((std::cos((double(k_10731)*0.628))*0.12),(std::sin((double(k_10731)*0.628))*0.12),0.13,0.03,0.03,0.1);}}P_lod(0.0);P_pop();if(tru(f_10722)){Go{f_10722}({});}if(tru(h_10723)){Go{get(PD_10649,&T[1225],HH[12])}({PENV,t_10721,h_10723});}return U;}

void init_ch3minis3(){














TN_10643=arrc(9670,5);

EN_10644=obj(KS558,{objc(KS557,9675,3),objc(KS557,9678,3),objc(KS559,589,2),objc(KS557,9681,3)});





OB_10647=obj(KS560,{fnv(&F_f_10662),fnv(&F_f_10664),fnv(&F_f_10667),fnv(&F_f_10669),fnv(&F_f_10671)});


PD_10649=obj(KS561,{fnv(&F_f_10698),fnv(&F_f_10706),fnv(&F_f_10709),fnv(&F_f_10712),fnv(&F_f_10715)});




}
