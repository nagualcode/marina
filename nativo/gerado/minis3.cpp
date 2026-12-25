// made by nativo/conversor from html/fonte/minis3.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[76];
extern const double CT300[];const double CT300[]={(-0.75),(-0.5),(-0.24),0.3,0.46};
extern const double CT301[];const double CT301[]={0.42,0.5,0.42,0.3,0.33};
extern const double CT302[];const double CT302[]={0.2,0.26,0.19,0.14,0.17};
extern const double CT303[];const double CT303[]={(-0.07),0.07,0.0,0.0};
extern const double CT304[];const double CT304[]={0.0,0.0,0.07,(-0.06)};
extern const double CT305[];const double CT305[]={(-1.7),(-1.5),1.6,1.78};
extern const double CT306[];const double CT306[]={(-0.72),(-0.95),(-0.85),(-0.62)};
extern const double CT307[];const double CT307[]={1.3,1.0,1.2,0.9};
Val AUDIO_52=U;static Raiz R_AUDIO_52(&AUDIO_52);
Val CHC_10390=U;static Raiz R_CHC_10390(&CHC_10390);
Val SYM_10391=U;static Raiz R_SYM_10391(&SYM_10391);
Val SEQ_10392=U;static Raiz R_SEQ_10392(&SEQ_10392);
Val CH_10395=U;static Raiz R_CH_10395(&CH_10395);
Val INGN_10402=U;static Raiz R_INGN_10402(&INGN_10402);
Val INGC_10403=U;static Raiz R_INGC_10403(&INGC_10403);
Val CK_10406=U;static Raiz R_CK_10406(&CK_10406);
Val FRC_10409=U;static Raiz R_FRC_10409(&FRC_10409);
Val FRS_10410=U;static Raiz R_FRS_10410(&FRS_10410);
Val RID_10414=U;static Raiz R_RID_10414(&RID_10414);

static Val C_f_10567(Fn* self,const Val* a,int n){Val i_10568=(n>0?a[0]:U);Val q_10569=frogAt_10547(i_10568);return arr({idx(q_10569,0),idx(q_10569,1),nv(0.28),nv(0.44)});}
static Fn F_f_10567=fixo(C_f_10567);
static Val C_f_10544(Fn* self,const Val* a,int n){Val i_10545=(n>0?a[0]:U);Val q_10546=place_10497(i_10545);return arr({idx(q_10546,0),idx(q_10546,1),nv(0.74),nv(0.33)});}
static Fn F_f_10544=fixo(C_f_10544);
static Val C_f_10495(Fn* self,const Val* a,int n){Val i_10496=(n>0?a[0]:U);return arr({nv(((num(i_10496)-2.0)*0.52)),nv(0.8),nv(0.52),nv(0.28)});}
static Fn F_f_10495=fixo(C_f_10495);
static Val C_f_10469(Fn* self,const Val* a,int n){Val p_10470=(n>0?a[0]:U);return (tru(p_10470)?nv(4.3):nv(5.2));}
static Fn F_f_10469=fixo(C_f_10469);
static Val C_f_10463(Fn* self,const Val* a,int n){Val gap_10459=self->c[0];Val g_10465=(n>1?a[1]:U);Val st_10466=(n>2?a[2]:U);chimeSet_10433(g_10465,obj(KS552,{Go{gap_10459}({}),nv(3.0),(port_10456()?nv(0.18):nv(0.2)),nv(1.0),get(st_10466,&T[831],HH[73])}));{int32_t k_10467=0;for(;(k_10467<5);({(k_10467++);})){double u_10468=mod(((num(get(g_10465,&T[54],HH[74]))*0.22)+(double(k_10467)*0.2)),1.0);P_spr(2.0,((-2.4)+(u_10468*5.0)),(-0.5),((0.7+(double(k_10467)*0.42))+(std::sin(((u_10468*5.0)+double(k_10467)))*0.2)),0.5,0.16,cor(0xffffff),(0.1*std::sin((u_10468*3.141592653589793))));}}return U;}
static Val C_f_10461(Fn* self,const Val* a,int n){Val gap_10459=self->c[0];Val i_10462=(n>0?a[0]:U);return arr({nv(((num(i_10462)-2.0)*num(Go{gap_10459}({})))),nv(0.0),nv((1.75+((num(i_10462)-2.0)*0.06))),nv((num(Go{gap_10459}({}))*0.5)),nv(0.62)});}
static Val C_gap_10460(Fn* self,const Val* a,int n){return (port_10456()?nv(0.64):nv(0.9));}
static Fn F_gap_10460=fixo(C_gap_10460);

Val G_10416(){return get(A_66,&T[12],HH[2]);}
Val M_10417(){return get(get(A_66,&T[12],HH[3]),&T[1129],HH[4]);}
void front_10418(double x_10420,double y_10421,double z_10422){P_push();P_at(x_10420,y_10421,z_10422);P_rx((-1.5707963267948966));P_rz(3.141592653589793);}
Val sign_10423(Val i_10425,double x_10426,double y_10427,double z_10428,double s_10429,double em_10430){front_10418(x_10426,y_10427,z_10428);Val c_10431=idx(SYM_10391,i_10425);if(is(c_10431,T[62].v())){P_rz((-0.9));}else {if(is(c_10431,T[66].v())){P_rz(3.141592653589793);}else {if(is(c_10431,T[68].v())){P_rz((-0.5));}}}P_c(cor(0xfffdf6),0.6,(tru(em_10430)?em_10430:0.05));P_geo(c_10431,0.0,0.0,0.0,s_10429,s_10429,(s_10429*0.42));P_pop();return U;}
Val chimeSet_10433(Val g_10435,Val o_10436){Val gp_10437=get(o_10436,&T[829],HH[5]);Val H_10438=get(o_10436,&T[19],HH[6]);double w_10439=((num(gp_10437)*5.0)+0.26);Val L_10440=arrc(9558,5);P_pat(2.0);P_c(cor(0xa8764a),0.5);{for(int32_t t2100_=0;t2100_<2;t2100_++){int32_t s_10443=(CT12[t2100_]);{P_cyl(((double(s_10443)*w_10439)/2.0),0.0,0.0,0.13,0.1,num(H_10438),0.04);P_c(cor(0x8a5c38),0.4);P_cyl(((double(s_10443)*w_10439)/2.0),0.0,0.0,0.2,0.17,0.14,0.04);P_c(cor(0xa8764a),0.5);}}}P_pat(0.0);P_c(cor(0xe8574a),0.55);Val q_10442=NIL;{int32_t i_10444=0;for(;(i_10444<=8);({(i_10444++);})){double u_10445=(((double(i_10444)/8.0)*2.0)-1.0);Val c_10446=arr({nv((u_10445*((w_10439/2.0)+0.12))),nv(0.0),add(add(H_10438,nv(0.16)),nv(((u_10445*u_10445)*0.14)))});if(tru(q_10442)){({Buf t2101_;t2101_.all(q_10442);t2101_.all(c_10446);t2101_.one(nv(0.13));t2101_.one(nv(0.13));P_cap(t2101_.n(0),t2101_.n(1),t2101_.n(2),t2101_.n(3),t2101_.n(4),t2101_.n(5),t2101_.n(6),t2101_.n(7));});}(q_10442=c_10446);}}P_pat(2.0);P_c(cor(0xc08a58),0.5);P_box(0.0,0.0,(num(H_10438)-0.13),(w_10439+0.06),0.2,0.16,0.05);P_pat(0.0);P_c(cor(0xffd25a),0.9);P_sph(0.0,0.0,num(add(H_10438,nv(0.3))),0.1);{int32_t i_10447=0;for(;(i_10447<5);({(i_10447++);})){Val q2_10448=idx(CH_10395,i_10447);double x_10449=(double((i_10447-2))*num(gp_10437));double lit_10450=jmax(0.0,(1.0-((num(get(g_10435,&T[54],HH[7]))-num(get(q2_10448,&T[830],HH[8])))/0.7)));double len_10451=(num(idx(L_10440,i_10447))*({Val t2102_=get(o_10436,&T[277],HH[9]);tru(t2102_)?num(t2102_):1.0;}));Val rr_10452=({Val t2103_=get(o_10436,&T[23],HH[10]);tru(t2103_)?t2103_:nv(0.15);});P_push();P_at(x_10449,0.0,(num(H_10438)-0.12));P_ry(num(get(q2_10448,&T[789],HH[11])));P_c(cor(0x6a5040),0.3);P_cap(0.0,0.0,0.0,0.0,0.0,(-0.22),0.018);P_c(idx(CHC_10390,i_10447),0.92,(lit_10450*0.55));P_cyl(0.0,0.0,((-0.22)-len_10451),num(rr_10452),num(rr_10452),len_10451,(num(rr_10452)*0.4));P_c(j_shade(idx(CHC_10390,i_10447),1.35),0.95,(lit_10450*0.5));P_tor(0.0,0.0,(-0.3),(num(rr_10452)*0.98),0.028);P_tor(0.0,0.0,(((-0.18)-len_10451)+0.06),(num(rr_10452)*0.98),0.028);if(tru(get(o_10436,&T[196],HH[12]))){sign_10423(iv(i_10447),0.0,(num(rr_10452)*0.94),((-0.22)-(len_10451*0.52)),(num(rr_10452)*0.62),(lit_10450*0.6));}if((lit_10450>0.0)){P_glow(0.0,num(rr_10452),((-0.22)-(len_10451*0.55)),(0.55+(lit_10450*0.5)),idx(CHC_10390,i_10447),(lit_10450*0.75));}if(eq(get(o_10436,&T[831],HH[13]),iv(i_10447))){P_glow(0.0,num(rr_10452),((-0.22)-(len_10451*0.55)),(0.5+(0.12*std::sin((num(get(g_10435,&T[54],HH[14]))*7.0)))),cor(0xfff6c0),(0.55+(0.25*std::sin((num(get(g_10435,&T[54],HH[15]))*7.0)))));}P_pop();}}return U;}
Val chimes_10453(Val g_10455){P_push();P_sc(0.46);chimeSet_10433(g_10455,objc(KS544,9563,4));P_pop();return U;}
bool port_10456(){Val l_10457=get(G_10416(),&T[131],HH[16]);return (num(get(l_10457,&T[1211],HH[17]))<num(get(l_10457,&T[1212],HH[18])));}
Val chimesPlay_10458(){Val gap_10459=fnv(&F_gap_10460);return obj(KS545,{T[254].v(),nv(5.0),CHC_10390,clo(C_f_10461,{gap_10459}),clo(C_f_10463,{gap_10459}),obj(KS546,{fnv(&F_f_10469),nv(3.4),nv(1.62),nv(0.5),nv(0.97),nv(0.62),nv(0.55),nv(0.58),nv(0.71)})});}
static Val W_chimesPlay_10458(Fn*,const Val* a,int n){return chimesPlay_10458();}
Fn F_chimesPlay_10458=fixo(W_chimesPlay_10458);
Val boxSet_10471(Val g_10473,Val st_10474){Val t_10475=get(g_10473,&T[54],HH[19]);P_pat(2.0);P_c(cor(0xb9794a),0.65);P_box(0.0,0.0,0.08,2.9,1.5,0.92,0.12);P_c(j_shade(cor(0xb9794a),0.82),0.6);P_box(0.0,0.0,0.0,3.05,1.62,0.16,0.06);P_pat(0.0);P_c(cor(0xffcb4a),0.95);P_box(0.0,0.0,0.95,2.98,1.58,0.09,0.04);{for(int32_t t2104_=0;t2104_<2;t2104_++){int32_t s_10479=(CT12[t2104_]);{for(int32_t t2105_=0;t2105_<2;t2105_++){int32_t q_10480=(CT12[t2105_]);P_sph((double(s_10479)*1.45),(double(q_10480)*0.74),0.1,0.11);}}}}P_c(cor(0xff9db8),0.2);P_box(0.0,0.0,0.98,2.6,1.24,0.08,0.04);P_c(cor(0xffb8cc),0.2);{int32_t i_10481=0;for(;(i_10481<9);({(i_10481++);})){P_sph(((-1.15)+(double(i_10481)*0.288)),(-0.52),1.05,0.1,0.06,0.05);}}P_push();P_at(0.0,(-0.76),1.02);P_rx(0.32);P_pat(2.0);P_c(cor(0xb9794a),0.65);P_box(0.0,0.0,0.0,2.9,0.18,1.5,0.08);P_pat(0.0);P_c(cor(0x8fc8f5),0.25);P_box(0.0,0.1,0.12,2.6,0.04,1.26,0.02);P_c(cor(0xfff3c0),0.5,0.35);front_10418(0.72,0.14,0.86);P_geo(T[68].v(),0.0,0.0,0.0,0.24,0.24,0.06);P_pop();P_c(cor(0xffffff),0.3,0.12);{for(int32_t t2106_=0;t2106_<5;t2106_++){double x_10482=(CT300[t2106_]);double z_10483=(CT301[t2106_]);double r_10484=(CT302[t2106_]);P_sph(x_10482,0.13,z_10483,r_10484,0.05,(r_10484*0.8));}}P_pop();P_push();P_at(1.52,0.0,0.55);P_ry(1.5707963267948966);P_c(cor(0xffcb4a),0.95);P_cyl(0.0,0.0,(-0.06),0.1,0.1,0.14,0.03);P_rz((num(t_10475)*3.2));P_cap(0.0,0.0,0.1,0.32,0.0,0.1,0.045);P_cap(0.32,0.0,0.1,0.32,0.0,0.3,0.04);P_c(cor(0xf0584c),0.8);P_sph(0.32,0.0,0.34,0.1);P_pop();P_c(cor(0xffcb4a),0.95);P_cyl(0.0,(-0.06),1.04,0.46,0.42,0.1,0.03);P_push();P_at(0.0,(-0.06),1.14);P_rz((num(t_10475)*1.5));P_sc(1.55);cat_8414(objc(KS547,9567,4),obj(KS312,{t_10475,nv(0.016),NIL}),objc(KS313,9571,2));P_pop();{int32_t i_10485=0;for(;(i_10485<5);({(i_10485++);})){double x_10486=(double((i_10485-2))*0.52);double lit_10487=jmax(0.0,(1.0-((num(t_10475)-num(idx(get(st_10474,&T[684],HH[20]),i_10485)))/0.62)));double nx_10488=(eq(get(st_10474,&T[831],HH[21]),iv(i_10485))?(0.5+(0.5*std::sin((num(t_10475)*7.0)))):0.0);double k_10489=((1.0+(lit_10487*0.16))+(nx_10488*0.06));P_c(cor(0xffcb4a),0.95);P_push();P_at(x_10486,0.76,0.52);P_rx((-1.5707963267948966));P_tor(0.0,0.0,0.0,(0.215*k_10489),0.035);P_pop();P_c(idx(CHC_10390,i_10485),0.98,((lit_10487*0.7)+(nx_10488*0.22)));P_sph(x_10486,0.77,0.52,(0.2*k_10489),0.12,(0.2*k_10489));sign_10423(iv(i_10485),x_10486,0.87,0.52,(0.1*k_10489),((lit_10487*0.7)+(nx_10488*0.3)));if((lit_10487>0.0)){P_glow(x_10486,0.95,0.52,(0.55+(lit_10487*0.35)),idx(CHC_10390,i_10485),(lit_10487*0.9));double u_10490=(1.0-lit_10487);P_push();P_at((x_10486+(std::sin((u_10490*6.0))*0.08)),0.8,(0.85+(u_10490*1.1)));P_sc((1.5*(1.0-(u_10490*0.5))));P_c(idx(CHC_10390,i_10485),0.8,0.3);P_sph((-0.05),0.0,0.0,0.075,0.05,0.058);P_cap(0.02,0.0,0.01,0.02,0.0,0.27,0.017);P_cap(0.02,0.0,0.27,0.13,0.0,0.2,0.024,0.014);P_pop();}}}return U;}
static Val W_boxSet_10471(Fn*,const Val* a,int n){return boxSet_10471((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_boxSet_10471=fixo(W_boxSet_10471);
Val musicbox_10491(){Val col_10492=CHC_10390;Val chord_10493=arr({arrc(9573,3),arrc(9573,3),arrc(9576,3),arrc(9573,3),arrc(9573,3),arrc(9579,3)});return obj(KS545,{T[36].v(),nv(5.0),col_10492,fnv(&F_f_10495),fnv(&F_boxSet_10471),objc(KS548,9582,8)});}
static Val W_musicbox_10491(Fn*,const Val* a,int n){return musicbox_10491();}
Fn F_musicbox_10491=fixo(W_musicbox_10491);
Val place_10497(Val i_10498){double a_10499=(3.141592653589793*(1.0-(num(add(i_10498,nv(0.5)))/5.0)));return arr({nv((std::cos(a_10499)*1.2)),nv((0.34+(std::sin(a_10499)*0.52)))});}
Val ingredient_10500(int32_t i_10502,Val t_10503){if((i_10502==0)){P_c(cor(0x7fc4f5),0.8);P_cyl(0.0,0.0,0.0,0.1,0.06,0.06,0.02);P_cyl(0.0,0.0,0.05,0.06,0.13,0.1,0.02);P_c(cor(0xffe6cf),0.55);P_geo(T[82].v(),0.0,0.0,0.26,0.14,0.14,0.14);}else {if((i_10502==1)){P_c(cor(0xff9fc0),0.85);P_geo(T[84].v(),0.0,0.0,0.0,0.2,0.2,0.27);P_c(cor(0xffffff),0.3);P_sph(0.0,0.0,0.25,0.17,0.17,0.09);{int32_t k_10504=0;for(;(k_10504<6);({(k_10504++);})){P_box((std::cos((double(k_10504)*1.1))*0.08),(std::sin((double(k_10504)*1.1))*0.08),(0.3+(double(imod(k_10504,2))*0.03)),0.055,0.055,0.055,0.008);}}P_c(cor(0xc3ccd6),0.95);P_cap(0.06,0.02,0.3,0.2,(-0.05),0.48,0.016);}else {if((i_10502==2)){P_c(cor(0xfdfdff),0.92);P_cyl(0.0,0.0,0.0,0.14,0.14,0.3,0.05);P_cyl(0.0,0.0,0.27,0.13,0.07,0.12,0.04);P_cyl(0.0,0.0,0.36,0.07,0.075,0.08,0.02);P_c(cor(0x4f8ff0),0.7);P_cyl(0.0,0.0,0.43,0.082,0.082,0.06,0.02);P_c(cor(0x7fc4f5),0.6);front_10418(0.0,0.135,0.15);P_geo(T[66].v(),0.0,0.0,0.0,0.065,0.065,0.02);P_pop();}else {if((i_10502==3)){P_c(cor(0xf5e6c8),0.25);P_box(0.0,0.0,0.0,0.32,0.24,0.34,0.08);P_c(cor(0xe8d2a8),0.25);P_box(0.0,0.0,0.32,0.28,0.2,0.07,0.03);P_c(cor(0xc9973f),0.4);front_10418(0.0,0.125,0.17);{for(int32_t t2107_=0;t2107_<2;t2107_++){int32_t s_10505=(CT12[t2107_]);{int32_t k_10506=0;for(;(k_10506<3);({(k_10506++);})){P_push();P_at((double(s_10505)*0.028),((-0.05)+(double(k_10506)*0.045)),0.0);P_rz((double(s_10505)*(-0.6)));P_geo(T[63].v(),0.0,0.0,0.0,0.05,0.05,0.02);P_pop();}}}}P_pop();P_c(cor(0xe8574a),0.5);P_cap((-0.14),0.0,0.33,0.14,0.0,0.33,0.022);}else {P_push();P_rx(0.12);{for(int32_t t2108_=0;t2108_<4;t2108_++){double a_10507=(CT303[t2108_]);double b_10508=(CT304[t2108_]);P_c(cor(0xb0653a),0.35);P_cyl(a_10507,b_10508,0.0,0.05,0.05,0.38,0.012);P_c(cor(0x7a4022),0.3);P_cyl(a_10507,b_10508,0.375,0.024,0.024,0.01,0.003);}}P_c(cor(0xe8574a),0.6);P_tor(0.0,0.0,0.17,0.115,0.022);P_sph(0.0,0.125,0.17,0.035);P_pop();}}}}return U;}
Val cookSet_10509(Val g_10511,Val st_10512){Val t_10513=get(g_10511,&T[54],HH[22]);double win_10514=(num(t_10513)-num(get(st_10512,&T[370],HH[23])));bool won_10515=(num(get(st_10512,&T[370],HH[24]))>0.0);auto cook_10516=[&](Val e_10522,double x_10523,double k_10524,double turn_10525)->Val{set(e_10522,&T[979],HH[26],(won_10515?T[1016].v():(((num(t_10513)-num(get(st_10512,&T[1213],HH[25])))<1.0)?T[749].v():T[750].v())));set(e_10522,&T[970],HH[29],(won_10515?T[821].v():((eq(e_10522,get(CK_10406,&T[1214],HH[27]))&&is(get(st_10512,&T[970],HH[28]),T[997].v()))?T[990].v():T[752].v())));P_push();P_at(x_10523,(-1.0),(-0.12));P_rz((1.5707963267948966+turn_10525));P_sc(k_10524);draw_8397(e_10522,obj(KS312,{t_10513,get(g_10511,&T[724],HH[30]),NIL}),objc(KS399,6530,1));P_pop();return U;};cook_10516(get(CK_10406,&T[1214],HH[31]),(-0.78),1.5,(-0.24));cook_10516(get(CK_10406,&T[1215],HH[32]),0.82,1.42,0.24);P_pat(2.0);P_c(cor(0xc98f5c),0.5);P_cyl(0.0,0.0,(-0.1),0.5,0.42,0.5,0.05);P_pat(0.0);P_c(cor(0xfffaf0),0.3);P_cyl(0.0,0.05,0.36,1.62,1.62,0.1,0.05);P_c(cor(0xff8fa6),0.3);P_tor(0.0,0.05,0.45,1.56,0.045);P_push();P_at(0.0,0.05,0.0);P_c(cor(0xffd0d8),0.3);{int32_t k_10526=0;for(;(k_10526<18);({(k_10526++);})){double a_10527=((double(k_10526)/18.0)*6.283185307179586);P_push();P_rz(a_10527);P_at(1.58,0.0,0.26);P_sph(0.0,0.0,0.0,0.09,0.25,0.13);P_pop();}}P_pop();int32_t n_10517=len(get(st_10512,&T[1210],HH[33]));double u_10518=(num(get(st_10512,&T[1216],HH[34]))/double(n_10517));double lv_10519=(0.12+(u_10518*0.14));double tilt_10520=(won_10515?(std::sin((win_10514*9.0))*0.05):0.0);P_push();P_at(0.0,(-0.38),0.46);P_ry(tilt_10520);P_c(cor(0x5aa8e8),0.88);P_geo(T[86].v(),0.0,0.0,0.0,0.62,0.62,0.56);P_c(cor(0xffffff),0.7);P_tor(0.0,0.0,0.35,0.55,0.02);P_c(j_mix(cor(0xfff6e0),cor(0xf0c47a),jmin(1.0,(u_10518*1.2))),0.35);P_cyl(0.0,0.0,0.1,0.36,(0.4+(u_10518*0.12)),lv_10519,0.05);if((num(get(st_10512,&T[1216],HH[35]))>0.0)){double a_10528=((won_10515||((num(t_10513)-num(idx(get(st_10512,&T[684],HH[36]),i32(num(get(st_10512,&T[1217],HH[37]))))))<0.5))?(num(t_10513)*9.0):0.6);P_pat(2.0);P_c(cor(0xb0774a),0.4);P_cap((std::cos(a_10528)*0.16),(std::sin(a_10528)*0.16),0.22,(std::cos((a_10528+0.5))*0.42),((std::sin((a_10528+0.5))*0.3)-0.1),0.85,0.035,0.045);P_pat(0.0);}P_pop();{int32_t i_10529=0;for(;(i_10529<5);({(i_10529++);})){Val q_10530=place_10497(iv(i_10529));double l_10531=(num(t_10513)-num(idx(get(st_10512,&T[684],HH[38]),i_10529)));double h_10532=((l_10531<0.55)?std::sin(((l_10531/0.55)*3.141592653589793)):0.0);double nx_10533=(eq(get(st_10512,&T[831],HH[39]),iv(i_10529))?(0.5+(0.5*std::sin((num(t_10513)*7.0)))):0.0);P_push();P_at(num(idx(q_10530,0)),num(idx(q_10530,1)),(0.46+(h_10532*0.5)));P_ry(((h_10532*(-0.7))*jsign(({Val t2109_=idx(q_10530,0);tru(t2109_)?num(t2109_):0.01;}))));P_rx((h_10532*0.5));P_sc((1.5+(nx_10533*0.1)));ingredient_10500(i_10529,t_10513);P_pop();if(tru(nx_10533)){P_glow(num(idx(q_10530,0)),num(add(idx(q_10530,1),nv(0.1))),0.7,0.5,cor(0xfff3b0),(0.35+(0.3*nx_10533)));}if((l_10531<0.5)){P_glow(num(idx(q_10530,0)),num(add(idx(q_10530,1),nv(0.15))),0.8,0.55,idx(INGC_10403,i_10529),((1.0-(l_10531/0.5))*0.55));if((l_10531>0.12)){double v_10534=((l_10531-0.12)/0.38);double x_10535=(num(idx(q_10530,0))*(1.0-v_10534));Val y_10536=add(idx(q_10530,1),nv((((-0.38)-num(idx(q_10530,1)))*v_10534)));double z_10537=((0.95+(std::sin((v_10534*3.141592653589793))*0.55))-(v_10534*0.2));P_c(pick(9590,5,i_10529),0.6,0.1);if((i_10529==0)){P_sph(x_10535,num(y_10536),z_10537,0.09);}else {{int32_t k_10538=0;for(;(k_10538<6);({(k_10538++);})){P_sph((x_10535+(std::sin((double(k_10538)*2.1))*0.07)),num(add(y_10536,nv((std::cos((double(k_10538)*2.1))*0.07)))),(z_10537+(std::sin((double(k_10538)*5.0))*0.06)),((i_10529==2)?0.05:0.032));}}}}}}}if((won_10515&&(win_10514>0.75))){double k_10539=jmin(1.0,((win_10514-0.75)*4.0));double s_10540=(k_10539*(1.0+(std::sin((jmin(1.0,((win_10514-0.75)*3.0))*3.141592653589793))*0.18)));P_push();P_at(0.0,0.62,0.47);P_sc(s_10540);P_c(cor(0xffffff),0.8);P_cyl(0.0,0.0,0.0,0.4,0.52,0.05,0.02);P_at(0.0,0.0,0.3);P_sc(1.35);draw_1965(T[1218].v(),t_10513);P_pop();{int32_t j_10541=0;for(;(j_10541<3);({(j_10541++);})){double v_10542=mod(((num(t_10513)*0.5)+(double(j_10541)/3.0)),1.0);P_spr(2.0,(double((j_10541-1))*0.16),0.62,(1.05+(v_10542*0.7)),(0.1+(v_10542*0.14)),NN,cor(0xffffff),((0.3*std::sin((v_10542*3.141592653589793)))*k_10539));}}}return U;}
static Val W_cookSet_10509(Fn*,const Val* a,int n){return cookSet_10509((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_cookSet_10509=fixo(W_cookSet_10509);
Val cook_10543(){return obj(KS549,{T[1219].v(),nv(5.0),INGC_10403,INGN_10402,fnv(&F_f_10544),fnv(&F_cookSet_10509),objc(KS550,9595,9)});}
static Val W_cook_10543(Fn*,const Val* a,int n){return cook_10543();}
Fn F_cook_10543=fixo(W_cook_10543);
Val frogAt_10547(Val i_10548){return arr({nv(((num(i_10548)-1.5)*0.92)),(tru(mod(num(i_10548),2.0))?nv(0.18):nv((-0.06)))});}
Val frogSet_10549(Val g_10551,Val st_10552){Val t_10553=get(g_10551,&T[54],HH[40]);P_c(cor(0x3f8f8a),0.95);P_cyl(0.0,0.0,(-0.16),2.02,2.02,0.1,0.05);P_c(cor(0x63b8a8),0.95,0.05);P_tor(0.0,0.0,(-0.07),1.97,0.05);{int32_t k_10554=0;for(;(k_10554<5);({(k_10554++);})){double u_10555=mod(((num(t_10553)*0.25)+(double(k_10554)*0.2)),1.0);P_spr(3.0,(std::sin((double(k_10554)*2.4))*1.3),(std::cos((double(k_10554)*1.7))*0.8),(-0.05),(0.1+(u_10555*0.7)),(0.06+(u_10555*0.42)),cor(0xffffff),((1.0-u_10555)*0.35),objc(KS303,9604,1));}}{int32_t i_10556=0;for(;(i_10556<4);({(i_10556++);})){Val q_10557=frogAt_10547(iv(i_10556));double l_10558=(num(t_10553)-num(idx(get(st_10552,&T[684],HH[41]),i_10556)));double a_10559=((l_10558<0.5)?(1.0-(l_10558/0.5)):0.0);double nx_10560=(eq(get(st_10552,&T[831],HH[42]),iv(i_10556))?(0.5+(0.5*std::sin((num(t_10553)*7.0)))):0.0);P_c(cor(0x5fae52),0.6);P_cyl(num(idx(q_10557,0)),num(idx(q_10557,1)),(-0.06),0.42,0.42,0.06,0.025);P_c(cor(0x7cc45f),0.6);P_tor(num(idx(q_10557,0)),num(idx(q_10557,1)),(-0.005),0.38,0.02);if((i_10556==3)){P_c(cor(0xffb3cf),0.5);P_push();P_at(num(add(idx(q_10557,0),nv(0.3))),(num(idx(q_10557,1))-0.12),0.0);P_sc(0.12);}if((i_10556==3)){{int32_t k_10561=0;for(;(k_10561<6);({(k_10561++);})){P_push();P_rz((double(k_10561)*1.047));P_ry((-0.6));P_geo(T[63].v(),0.0,0.0,0.0,1.0,1.0,0.2);P_pop();}}P_c(cor(0xffd23f),0.5);P_sph(0.0,0.0,0.2,0.35);P_pop();}P_push();P_at(num(idx(q_10557,0)),num(idx(q_10557,1)),(0.0+((a_10559>0.0)?(std::sin((a_10559*3.141592653589793))*0.1):0.0)));P_rz((1.5707963267948966+((1.5-double(i_10556))*0.12)));P_sc((num(idx(FRS_10410,i_10556))*2.35));frog_8668(obj(KS551,{nv((double(i_10556)*1.7)),nv(a_10559),idx(FRC_10409,i_10556),nv(0.0)}),obj(KS312,{t_10553,nv(0.016),NIL}),objc(KS399,6530,1));P_pop();if((a_10559>0.0)){P_glow(num(idx(q_10557,0)),num(add(idx(q_10557,1),nv(0.2))),0.42,0.75,idx(FRC_10409,i_10556),(a_10559*0.55));double u_10562=(1.0-a_10559);P_push();P_at(num(add(idx(q_10557,0),nv((std::sin((u_10562*6.0))*0.1)))),num(idx(q_10557,1)),(0.75+(u_10562*0.9)));P_sc((1.6*(1.0-(u_10562*0.4))));P_c(idx(FRC_10409,i_10556),0.8,0.3);P_sph((-0.05),0.0,0.0,0.075,0.05,0.058);P_cap(0.02,0.0,0.01,0.02,0.0,0.27,0.017);P_cap(0.02,0.0,0.27,0.13,0.0,0.2,0.024,0.014);P_pop();}if(tru(nx_10560)){P_glow(num(idx(q_10557,0)),num(add(idx(q_10557,1),nv(0.2))),0.4,0.65,cor(0xfff3b0),(0.3+(0.3*nx_10560)));}}}{for(int32_t t2110_=0;t2110_<4;t2110_++){double x_10563=(CT305[t2110_]);double y_10564=(CT306[t2110_]);double h_10565=(CT307[t2110_]);{P_c(cor(0x6fae4a),0.4);P_cap(x_10563,y_10564,(-0.05),(x_10563+(std::sin(num(add(t_10553,nv(x_10563))))*0.05)),y_10564,h_10565,0.035,0.02);P_c(cor(0x8a5a34),0.4);P_cap((x_10563+(std::sin(num(add(t_10553,nv(x_10563))))*0.05)),y_10564,h_10565,(x_10563+(std::sin(num(add(t_10553,nv(x_10563))))*0.06)),y_10564,(h_10565+0.3),0.07);}}}return U;}
static Val W_frogSet_10549(Fn*,const Val* a,int n){return frogSet_10549((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_frogSet_10549=fixo(W_frogSet_10549);
Val frogs_10566(){return obj(KS545,{T[1220].v(),nv(4.0),FRC_10409,fnv(&F_f_10567),fnv(&F_frogSet_10549),objc(KS550,9605,9)});}
static Val W_frogs_10566(Fn*,const Val* a,int n){return frogs_10566();}
Fn F_frogs_10566=fixo(W_frogs_10566);
Val cartDraw_10570(Val e_10572,Val g_10573){Val d_10574=({Val t2111_=get(e_10572,&T[705],HH[43]);tru(t2111_)?t2111_:arrc(456,2);});double y_10575=std::atan2(num(idx(d_10574,1)),num(idx(d_10574,0)));if(nil(get(e_10572,&T[1221],HH[44]))){set(e_10572,&T[1221],HH[45],nv(y_10575));}double dy_10576=std::atan2(std::sin((y_10575-num(get(e_10572,&T[1221],HH[46])))),std::cos((y_10575-num(get(e_10572,&T[1221],HH[47])))));if((std::fabs(dy_10576)>2.0)){set(e_10572,&T[1221],HH[48],nv(y_10575));}else {({Val t2112_=e_10572;set(t2112_,&T[1221],HH[51],add(get(t2112_,&T[1221],HH[49]),nv((dy_10576*jmin(1.0,(({Val t2114_=get(g_10573,&T[724],HH[50]);tru(t2114_)?num(t2114_):0.016;})*9.0))))));});}P_push();P_rz(num(get(e_10572,&T[1221],HH[52])));P_at(0.0,0.0,(0.03+(tru(get(e_10572,&T[817],HH[53]))?((std::sin((num(get(g_10573,&T[54],HH[54]))*21.0))*0.005)*({Val t2115_=get(e_10572,&T[719],HH[55]);tru(t2115_)?num(t2115_):0.0;})):0.0)));cart_3012(cor(0xc4643f),({Val t2116_=get(e_10572,&T[432],HH[56]);tru(t2116_)?t2116_:nv(0.0);}));double pa_10577=(tru(get(e_10572,&T[817],HH[57]))?(std::sin((num(get(g_10573,&T[54],HH[58]))*9.0))*0.4):0.16);P_c(cor(0x5a5e6a),0.7);P_cap(0.14,0.0,0.5,0.14,0.0,0.88,0.03);P_push();P_at(0.14,0.0,0.88);P_ry(pa_10577);P_c(cor(0xaeb8c4),0.9);P_cap((-0.3),0.0,0.0,0.3,0.0,0.0,0.024);P_c(cor(0xe8453c),0.6);P_cap((-0.3),(-0.12),0.0,(-0.3),0.12,0.0,0.03);P_cap(0.3,(-0.12),0.0,0.3,0.12,0.0,0.03);P_pop();if(tru(get(e_10572,&T[817],HH[59]))){Val m_10578=M_10417();set(RID_10414,&T[1110],HH[61],get(m_10578,&T[1110],HH[60]));set(RID_10414,&T[1023],HH[63],get(m_10578,&T[1023],HH[62]));set(RID_10414,&T[1019],HH[65],get(m_10578,&T[1019],HH[64]));set(RID_10414,&T[979],HH[67],get(m_10578,&T[979],HH[66]));set(RID_10414,&T[364],HH[69],get(m_10578,&T[364],HH[68]));P_push();P_at((-0.24),0.0,0.5);draw_8397(RID_10414,g_10573,objc(KS399,6530,1));P_pop();}if((tru(get(e_10572,&T[1222],HH[70]))&&((num(get(g_10573,&T[54],HH[71]))-num(get(e_10572,&T[1222],HH[72])))<0.4))){{int32_t k_10579=0;for(;(k_10579<8);({(k_10579++);})){P_c(cor(0xffd23f),0.6,0.9);({double t2117_=(0.4+(j_random()*0.2));double t2118_=((j_random()-0.5)*0.6);P_sph(t2117_,t2118_,(j_random()*0.4),0.02);});}}}P_pop();return U;}
static Val W_cartDraw_10570(Fn*,const Val* a,int n){return cartDraw_10570((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_cartDraw_10570=fixo(W_cartDraw_10570);
Val BOX3_10580(Val g_10582,Val st_10583){return boxSet_10471(g_10582,st_10583);}

void init_minis3(){
AUDIO_52=obj(KS539,{obj(KS540,{arrc(9512,5),arrc(9517,6)})});

















CHC_10390=arrc(6621,5);

SYM_10391=arrc(9523,5);

SEQ_10392=get(get(AUDIO_52,&T[1209],HH[0]),&T[1210],HH[1]);





CH_10395=h_map(CHC_10390,[&](Val a0_,int32_t a1_,Val a2_)->Val{return objc(KS325,7001,3);});









INGN_10402=arrc(9528,5);

INGC_10403=arrc(9533,5);




CK_10406=obj(KS541,{objc(KS542,9538,4),objc(KS542,9542,4)});



FRC_10409=arrc(9546,4);

FRS_10410=arrc(9550,4);





RID_10414=objc(KS543,9554,4);






}
