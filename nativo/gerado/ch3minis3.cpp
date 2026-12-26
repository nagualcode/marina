// made by nativo/conversor from html/fonte/ch3minis3.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[18];
extern const double CT308[];const double CT308[]={(-0.25),0.25};
Val TN_10651=U;static Raiz R_TN_10651(&TN_10651);
Val EN_10652=U;static Raiz R_EN_10652(&EN_10652);
Val OB_10655=U;static Raiz R_OB_10655(&OB_10655);
Val PD_10657=U;static Raiz R_PD_10657(&PD_10657);

static Val C_f_10704(Fn* self,const Val* a,int n){Val p_10705=(n>0?a[0]:U);return (tru(p_10705)?nv(3.86):nv(5.5));}
static Fn F_f_10704=fixo(C_f_10704);
static Val C_f_10697(Fn* self,const Val* a,int n){Val gp_10688=self->c[0];Val g_10699=(n>1?a[1]:U);Val st_10700=(n>2?a[2]:U);bellTick_5082(({Val t2132_=get(g_10699,&T[728],HH[13]);tru(t2132_)?t2132_:nv(0.016);}));P_push();P_at(0.0,0.0,0.0);belfry_5066(g_10699,obj(KS564,{Go{gp_10688}({}),nv(2.5),(port_10660()?nv(0.86):nv(1.12)),get(st_10700,&T[835],HH[14]),nv(0.42)}));P_pop();{int32_t k_10701=0;for(;(k_10701<5);({(k_10701++);})){double l_10702=jmax(0.0,(1.0-((num(get(g_10699,&T[54],HH[15]))-num(idx(get(st_10700,&T[688],HH[16]),k_10701)))/0.7)));if((l_10702>0.0)){{int32_t q_10703=0;for(;(q_10703<2);({(q_10703++);})){P_spr(3.0,(double((k_10701-2))*num(Go{gp_10688}({}))),0.3,1.55,(0.3+((1.0-l_10702)*(0.7+(double(q_10703)*0.3)))),NN,idx(BC_4821,k_10701),(l_10702*0.5),objc(KS303,6779,1));}}}}}return U;}
static Val C_f_10695(Fn* self,const Val* a,int n){Val gp_10688=self->c[0];Val i_10696=(n>0?a[0]:U);return arr({nv(((num(i_10696)-2.0)*num(Go{gp_10688}({})))),nv(0.1),nv(1.15),nv((num(Go{gp_10688}({}))*0.5)),nv(0.85)});}
static Val C_gp_10691(Fn* self,const Val* a,int n){return (port_10660()?nv(0.68):nv(0.95));}
static Fn F_gp_10691=fixo(C_gp_10691);
static Val C_f_10664(Fn* self,const Val* a,int n){return nv(0.0);}
static Fn F_f_10664=fixo(C_f_10664);
static Val C_f_10723(Fn* self,const Val* a,int n){Val t_10725=(n>1?a[1]:U);Val h_10726=(n>2?a[2]:U);P_c(cor(0x3a2a4a),0.7);P_push();P_rz((tru(h_10726)?num(idx(h_10726,0)):0.6));P_cap(0.0,0.04,0.1,0.0,(-0.3),0.1,0.03,0.02);P_pop();P_push();P_rz((tru(h_10726)?num(idx(h_10726,1)):(-1.0)));P_cap(0.0,0.06,0.125,0.0,(-0.46),0.125,0.024,0.014);P_pop();P_c(cor(0xffcb4a),0.95);P_sph(0.0,0.0,0.14,0.045);return U;}
static Fn F_f_10723=fixo(C_f_10723);
static Val C_f_10720(Fn* self,const Val* a,int n){Val t_10722=(n>1?a[1]:U);P_c(cor(0x3f8fe8),0.98,0.22);P_geo(T[69].v(),0.0,0.0,0.0,0.2,0.2,0.15);P_c(cor(0x8fc8ff),0.98,0.3);P_geo(T[69].v(),0.0,0.0,0.1,0.1,0.1,0.07);P_glow(0.0,0.0,0.2,0.46,cor(0x6fb8ff),(0.24+(0.1*std::sin((num(t_10722)*3.0)))));return U;}
static Fn F_f_10720=fixo(C_f_10720);
static Val C_f_10717(Fn* self,const Val* a,int n){Val t_10719=(n>1?a[1]:U);P_push();P_rz(((-num(t_10719))*1.5));P_c(cor(0xe08a4a),0.92);P_geo(T[65].v(),0.0,0.0,0.0,0.24,0.24,0.07);P_c(cor(0xa85a2a),0.8);P_cyl(0.0,0.0,0.05,0.05,0.05,0.05,0.01);P_pop();return U;}
static Fn F_f_10717=fixo(C_f_10717);
static Val C_f_10714(Fn* self,const Val* a,int n){Val t_10716=(n>1?a[1]:U);P_push();P_rz(num(t_10716));P_c(cor(0xffcb4a),0.92);P_geo(T[65].v(),0.0,0.0,0.0,0.36,0.36,0.07);P_c(cor(0xc9862a),0.8);P_tor(0.0,0.0,0.07,0.19,0.018);P_cyl(0.0,0.0,0.05,0.06,0.06,0.05,0.01);P_pop();return U;}
static Fn F_f_10714=fixo(C_f_10714);
static Val C_f_10706(Fn* self,const Val* a,int n){Val t_10708=(n>1?a[1]:U);P_c(cor(0x8fb0d8),0.92);Val c_10709=NIL;{int32_t k_10710=0;for(;(k_10710<=30);({(k_10710++);})){double a_10711=((double(k_10710)*0.52)+(num(t_10708)*0.2));double r_10712=(0.05+(double(k_10710)*0.0075));Val d_10713=arr({nv((std::cos(a_10711)*r_10712)),nv((std::sin(a_10711)*r_10712)),nv(0.03)});if(tru(c_10709)){({Buf t2131_;t2131_.all(c_10709);t2131_.all(d_10713);t2131_.one(nv(0.013));P_cap(t2131_.n(0),t2131_.n(1),t2131_.n(2),t2131_.n(3),t2131_.n(4),t2131_.n(5),t2131_.n(6),t2131_.n(7));});}(c_10709=d_10713);}}return U;}
static Fn F_f_10706=fixo(C_f_10706);
static Val C_f_10679(Fn* self,const Val* a,int n){Val t_10681=(n>1?a[1]:U);P_c(cor(0xffcb4a),0.94);Val c_10682=NIL;{int32_t k_10683=0;for(;(k_10683<=22);({(k_10683++);})){double a_10684=((-2.6)+((double(k_10683)/22.0)*5.2));Val d_10685=arr({nv((std::sin(a_10684)*0.24)),nv(0.0),nv((((-std::cos(a_10684))*0.26)+0.08))});if(tru(c_10682)){({Buf t2130_;t2130_.all(c_10682);t2130_.all(d_10685);t2130_.one(nv(0.012));P_cap(t2130_.n(0),t2130_.n(1),t2130_.n(2),t2130_.n(3),t2130_.n(4),t2130_.n(5),t2130_.n(6),t2130_.n(7));});}(c_10682=d_10685);}}P_push();P_at(0.0,0.01,(-0.24));P_rx(1.5707963267948966);P_tor(0.0,0.0,0.0,0.075,0.02);P_c(cor(0x5a3a1a),0.4);P_cyl(0.0,0.0,(-0.012),0.066,0.066,0.02,0.004);P_pop();P_c(cor(0xffcb4a),0.9);{int32_t k_10686=0;for(;(k_10686<5);({(k_10686++);})){P_sph((std::sin((double(k_10686)*1.257))*0.105),0.01,((-0.24)+(std::cos((double(k_10686)*1.257))*0.105)),0.016);}}return U;}
static Fn F_f_10679=fixo(C_f_10679);
static Val C_f_10677(Fn* self,const Val* a,int n){P_push();P_rx((-1.2));P_rz(3.141592653589793);P_c(cor(0xff8f86),0.45);P_geo(T[80].v(),0.0,0.0,(-0.04),0.25,0.25,0.25);P_c(cor(0xd9685f),0.5);P_sph(0.0,(-0.115),0.02,0.06,0.035,0.04);P_pop();return U;}
static Fn F_f_10677=fixo(C_f_10677);
static Val C_f_10675(Fn* self,const Val* a,int n){P_c(cor(0xfff6e2),0.35);P_box(0.0,0.0,(-0.15),0.52,0.025,0.34,0.008);front_10426(0.0,0.016,0.0);P_c(cor(0x8fc8e8),0.3);P_box((-0.06),0.0,0.0,0.36,0.26,0.004,0.001);P_c(cor(0xe0a63e),0.5);P_geo(T[64].v(),(-0.06),(-0.02),0.004,0.06,0.13,0.006);P_c(cor(0xd8404a),0.5);P_box(0.2,0.09,0.0,0.07,0.08,0.005,0.001);P_pop();return U;}
static Fn F_f_10675=fixo(C_f_10675);
static Val C_f_10672(Fn* self,const Val* a,int n){P_c(cor(0x4fae5a),0.55);P_sph(0.0,0.0,0.0,0.05,0.045,0.045);{for(int32_t t2129_=0;t2129_<2;t2129_++){int32_t s_10674=(CT12[t2129_]);P_push();P_at((double(s_10674)*0.12),0.0,0.02);P_ry((double(s_10674)*0.25));P_sph(0.0,0.0,0.0,0.12,0.03,0.075);P_pop();P_cap((double(s_10674)*0.02),0.01,(-0.02),(double(s_10674)*0.11),0.02,(-0.2),0.035,0.045);}}return U;}
static Fn F_f_10672=fixo(C_f_10672);
static Val C_f_10670(Fn* self,const Val* a,int n){P_c(cor(0xefe2c6),0.35);P_box(0.0,0.0,(-0.17),0.5,0.03,0.38,0.01);P_c(cor(0xd9c7a2),0.3);P_cube(0.0,0.017,(-0.13),0.42,0.004,0.3);P_c(cor(0xc4b08a),0.3);front_10426(0.0,0.02,0.0);P_geo(T[64].v(),0.05,(-0.03),0.0,0.05,0.12,0.004);P_cyl((-0.1),0.06,0.0,0.045,0.045,0.004,0.001);P_box((-0.1),(-0.04),0.0,0.09,0.1,0.004,0.001);P_pop();return U;}
static Fn F_f_10670=fixo(C_f_10670);

Val G_10659(){return get(A_66,&T[12],HH[0]);}
bool port_10660(){Val l_10661=get(G_10659(),&T[135],HH[1]);return (num(get(l_10661,&T[1215],HH[2]))<num(get(l_10661,&T[1216],HH[3])));}
Val NS_10662(Val t_10663){return obj(KS562,{t_10663,nv(0.016),NIL,fnv(&F_f_10664)});}
Val fig_10665(Val e_10667,Val t_10668,Val o_10669){return ({Val t2122_=oas{e_10667}({o_10669});draw_8405(t2122_,NS_10662(t_10668),objc(KS399,6549,1));});}
Val bells_10687(){Val gp_10688=fnv(&F_gp_10691);auto hit_10689=[&](Val i_10693)->Val{Val b_10694=idx(BELL_4820,i_10693);({Val t2123_=b_10694;set(t2123_,&T[723],HH[5],add(get(t2123_,&T[723],HH[4]),nv(((tru(mod(num(i_10693),2.0))?1.0:(-1.0))*3.4))));});set(b_10694,&T[834],HH[7],get(G_10659(),&T[54],HH[6]));Go{get(AUDIO_52,&T[1012],HH[8])}({T[81].v(),idx(TN_10651,i_10693),nv(0.9)});Go{get(AUDIO_52,&T[1012],HH[9])}({T[81].v(),add(idx(TN_10651,i_10693),nv(12.0)),nv(0.3)});Go{get(AUDIO_52,&T[1012],HH[10])}({T[1227].v(),nv((num(idx(TN_10651,i_10693))-12.0)),nv(0.3)});return U;};return obj(KS545,{T[860].v(),nv(5.0),BC_4821,clo(C_f_10695,{gp_10688}),clo(C_f_10697,{gp_10688}),obj(KS563,{fnv(&F_f_10704),nv(3.0),nv(1.42),nv(0.42),nv(0.98),nv(0.61),nv(0.56),nv(0.66),nv(0.76),cor(0x3a2438)})});}
static Val W_bells_10687(Fn*,const Val* a,int n){return bells_10687();}
Fn F_bells_10687=fixo(W_bells_10687);
Val dial_10727(Val t_10729,Val f_10730,Val h_10731,Val o_10732){(o_10732=(tru(o_10732)?o_10732:obj0()));Val SL_10733=({Val t2126_=get(o_10732,&T[1228],HH[11]);tru(t2126_)?t2126_:nv(1.1);});P_c(cor(0xa8653a),0.45);{for(int32_t t2127_=0;t2127_<2;t2127_++){int32_t s_10734=(CT12[t2127_]);{P_box(0.0,(double(s_10734)*(0.77+(num(SL_10733)/2.0))),(-0.06),0.62,num(SL_10733),0.09,0.035);P_c(cor(0x7a4527),0.4);{for(int32_t t2128_=0;t2128_<2;t2128_++){double x_10735=(CT308[t2128_]);{int32_t k_10736=0;for(;(double(k_10736)<std::floor(((num(SL_10733)-0.16)/0.16)));({(k_10736++);})){P_cube(x_10735,(double(s_10734)*(0.92+(double(k_10736)*0.16))),0.03,0.02,0.08,0.01);}}}}P_c(cor(0xa8653a),0.45);}}}P_c(cor(0xffcb4a),0.93);P_cyl(0.0,0.0,(-0.1),0.98,0.98,0.2,0.06);P_c(cor(0xfff6e2),0.5);P_cyl(0.0,0.0,0.06,0.86,0.86,0.05,0.02);P_c(cor(0xc9862a),0.85);P_tor(0.0,0.0,0.1,0.9,0.05);{int32_t k_10737=0;for(;(k_10737<12);({(k_10737++);})){double a_10738=((double(k_10737)*3.141592653589793)/6.0);P_c(cor(0x7a4a3a),0.5);P_push();P_rz(a_10738);P_cube(0.0,(-0.76),0.105,((imod(k_10737,3)!=0)?0.025:0.05),0.1,0.02);P_pop();}}P_push();P_at(0.86,(-0.365),0.0);P_rz((-0.4));P_ry(1.5707963267948966);P_c(cor(0xffcb4a),0.93);P_cyl(0.0,0.0,(-0.02),0.1,0.12,0.26,0.03);P_lod((-1.0));{int32_t k_10739=0;for(;(k_10739<10);({(k_10739++);})){P_cube((std::cos((double(k_10739)*0.628))*0.12),(std::sin((double(k_10739)*0.628))*0.12),0.13,0.03,0.03,0.1);}}P_lod(0.0);P_pop();if(tru(f_10730)){Go{f_10730}({});}if(tru(h_10731)){Go{get(PD_10657,&T[1229],HH[12])}({PENV,t_10729,h_10731});}return U;}

void init_ch3minis3(){














TN_10651=arrc(9689,5);

EN_10652=obj(KS558,{objc(KS557,9694,3),objc(KS557,9697,3),objc(KS559,589,2),objc(KS557,9700,3)});





OB_10655=obj(KS560,{fnv(&F_f_10670),fnv(&F_f_10672),fnv(&F_f_10675),fnv(&F_f_10677),fnv(&F_f_10679)});


PD_10657=obj(KS561,{fnv(&F_f_10706),fnv(&F_f_10714),fnv(&F_f_10717),fnv(&F_f_10720),fnv(&F_f_10723)});




}
