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
Val CHC_10398=U;static Raiz R_CHC_10398(&CHC_10398);
Val SYM_10399=U;static Raiz R_SYM_10399(&SYM_10399);
Val SEQ_10400=U;static Raiz R_SEQ_10400(&SEQ_10400);
Val CH_10403=U;static Raiz R_CH_10403(&CH_10403);
Val INGN_10410=U;static Raiz R_INGN_10410(&INGN_10410);
Val INGC_10411=U;static Raiz R_INGC_10411(&INGC_10411);
Val CK_10414=U;static Raiz R_CK_10414(&CK_10414);
Val FRC_10417=U;static Raiz R_FRC_10417(&FRC_10417);
Val FRS_10418=U;static Raiz R_FRS_10418(&FRS_10418);
Val RID_10422=U;static Raiz R_RID_10422(&RID_10422);

static Val C_f_10575(Fn* self,const Val* a,int n){Val i_10576=(n>0?a[0]:U);Val q_10577=frogAt_10555(i_10576);return arr({idx(q_10577,0),idx(q_10577,1),nv(0.28),nv(0.44)});}
static Fn F_f_10575=fixo(C_f_10575);
static Val C_f_10552(Fn* self,const Val* a,int n){Val i_10553=(n>0?a[0]:U);Val q_10554=place_10505(i_10553);return arr({idx(q_10554,0),idx(q_10554,1),nv(0.74),nv(0.33)});}
static Fn F_f_10552=fixo(C_f_10552);
static Val C_f_10503(Fn* self,const Val* a,int n){Val i_10504=(n>0?a[0]:U);return arr({nv(((num(i_10504)-2.0)*0.52)),nv(0.8),nv(0.52),nv(0.28)});}
static Fn F_f_10503=fixo(C_f_10503);
static Val C_f_10477(Fn* self,const Val* a,int n){Val p_10478=(n>0?a[0]:U);return (tru(p_10478)?nv(4.3):nv(5.2));}
static Fn F_f_10477=fixo(C_f_10477);
static Val C_f_10471(Fn* self,const Val* a,int n){Val gap_10467=self->c[0];Val g_10473=(n>1?a[1]:U);Val st_10474=(n>2?a[2]:U);chimeSet_10441(g_10473,obj(KS552,{Go{gap_10467}({}),nv(3.0),(port_10464()?nv(0.18):nv(0.2)),nv(1.0),get(st_10474,&T[835],HH[73])}));{int32_t k_10475=0;for(;(k_10475<5);({(k_10475++);})){double u_10476=mod(((num(get(g_10473,&T[54],HH[74]))*0.22)+(double(k_10475)*0.2)),1.0);P_spr(2.0,((-2.4)+(u_10476*5.0)),(-0.5),((0.7+(double(k_10475)*0.42))+(std::sin(((u_10476*5.0)+double(k_10475)))*0.2)),0.5,0.16,cor(0xffffff),(0.1*std::sin((u_10476*3.141592653589793))));}}return U;}
static Val C_f_10469(Fn* self,const Val* a,int n){Val gap_10467=self->c[0];Val i_10470=(n>0?a[0]:U);return arr({nv(((num(i_10470)-2.0)*num(Go{gap_10467}({})))),nv(0.0),nv((1.75+((num(i_10470)-2.0)*0.06))),nv((num(Go{gap_10467}({}))*0.5)),nv(0.62)});}
static Val C_gap_10468(Fn* self,const Val* a,int n){return (port_10464()?nv(0.64):nv(0.9));}
static Fn F_gap_10468=fixo(C_gap_10468);

Val G_10424(){return get(A_66,&T[12],HH[2]);}
Val M_10425(){return get(get(A_66,&T[12],HH[3]),&T[1133],HH[4]);}
void front_10426(double x_10428,double y_10429,double z_10430){P_push();P_at(x_10428,y_10429,z_10430);P_rx((-1.5707963267948966));P_rz(3.141592653589793);}
Val sign_10431(Val i_10433,double x_10434,double y_10435,double z_10436,double s_10437,double em_10438){front_10426(x_10434,y_10435,z_10436);Val c_10439=idx(SYM_10399,i_10433);if(is(c_10439,T[62].v())){P_rz((-0.9));}else {if(is(c_10439,T[66].v())){P_rz(3.141592653589793);}else {if(is(c_10439,T[68].v())){P_rz((-0.5));}}}P_c(cor(0xfffdf6),0.6,(tru(em_10438)?em_10438:0.05));P_geo(c_10439,0.0,0.0,0.0,s_10437,s_10437,(s_10437*0.42));P_pop();return U;}
Val chimeSet_10441(Val g_10443,Val o_10444){Val gp_10445=get(o_10444,&T[833],HH[5]);Val H_10446=get(o_10444,&T[19],HH[6]);double w_10447=((num(gp_10445)*5.0)+0.26);Val L_10448=arrc(9577,5);P_pat(2.0);P_c(cor(0xa8764a),0.5);{for(int32_t t2101_=0;t2101_<2;t2101_++){int32_t s_10451=(CT12[t2101_]);{P_cyl(((double(s_10451)*w_10447)/2.0),0.0,0.0,0.13,0.1,num(H_10446),0.04);P_c(cor(0x8a5c38),0.4);P_cyl(((double(s_10451)*w_10447)/2.0),0.0,0.0,0.2,0.17,0.14,0.04);P_c(cor(0xa8764a),0.5);}}}P_pat(0.0);P_c(cor(0xe8574a),0.55);Val q_10450=NIL;{int32_t i_10452=0;for(;(i_10452<=8);({(i_10452++);})){double u_10453=(((double(i_10452)/8.0)*2.0)-1.0);Val c_10454=arr({nv((u_10453*((w_10447/2.0)+0.12))),nv(0.0),add(add(H_10446,nv(0.16)),nv(((u_10453*u_10453)*0.14)))});if(tru(q_10450)){({Buf t2102_;t2102_.all(q_10450);t2102_.all(c_10454);t2102_.one(nv(0.13));t2102_.one(nv(0.13));P_cap(t2102_.n(0),t2102_.n(1),t2102_.n(2),t2102_.n(3),t2102_.n(4),t2102_.n(5),t2102_.n(6),t2102_.n(7));});}(q_10450=c_10454);}}P_pat(2.0);P_c(cor(0xc08a58),0.5);P_box(0.0,0.0,(num(H_10446)-0.13),(w_10447+0.06),0.2,0.16,0.05);P_pat(0.0);P_c(cor(0xffd25a),0.9);P_sph(0.0,0.0,num(add(H_10446,nv(0.3))),0.1);{int32_t i_10455=0;for(;(i_10455<5);({(i_10455++);})){Val q2_10456=idx(CH_10403,i_10455);double x_10457=(double((i_10455-2))*num(gp_10445));double lit_10458=jmax(0.0,(1.0-((num(get(g_10443,&T[54],HH[7]))-num(get(q2_10456,&T[834],HH[8])))/0.7)));double len_10459=(num(idx(L_10448,i_10455))*({Val t2103_=get(o_10444,&T[281],HH[9]);tru(t2103_)?num(t2103_):1.0;}));Val rr_10460=({Val t2104_=get(o_10444,&T[23],HH[10]);tru(t2104_)?t2104_:nv(0.15);});P_push();P_at(x_10457,0.0,(num(H_10446)-0.12));P_ry(num(get(q2_10456,&T[793],HH[11])));P_c(cor(0x6a5040),0.3);P_cap(0.0,0.0,0.0,0.0,0.0,(-0.22),0.018);P_c(idx(CHC_10398,i_10455),0.92,(lit_10458*0.55));P_cyl(0.0,0.0,((-0.22)-len_10459),num(rr_10460),num(rr_10460),len_10459,(num(rr_10460)*0.4));P_c(j_shade(idx(CHC_10398,i_10455),1.35),0.95,(lit_10458*0.5));P_tor(0.0,0.0,(-0.3),(num(rr_10460)*0.98),0.028);P_tor(0.0,0.0,(((-0.18)-len_10459)+0.06),(num(rr_10460)*0.98),0.028);if(tru(get(o_10444,&T[200],HH[12]))){sign_10431(iv(i_10455),0.0,(num(rr_10460)*0.94),((-0.22)-(len_10459*0.52)),(num(rr_10460)*0.62),(lit_10458*0.6));}if((lit_10458>0.0)){P_glow(0.0,num(rr_10460),((-0.22)-(len_10459*0.55)),(0.55+(lit_10458*0.5)),idx(CHC_10398,i_10455),(lit_10458*0.75));}if(eq(get(o_10444,&T[835],HH[13]),iv(i_10455))){P_glow(0.0,num(rr_10460),((-0.22)-(len_10459*0.55)),(0.5+(0.12*std::sin((num(get(g_10443,&T[54],HH[14]))*7.0)))),cor(0xfff6c0),(0.55+(0.25*std::sin((num(get(g_10443,&T[54],HH[15]))*7.0)))));}P_pop();}}return U;}
Val chimes_10461(Val g_10463){P_push();P_sc(0.46);chimeSet_10441(g_10463,objc(KS544,9582,4));P_pop();return U;}
bool port_10464(){Val l_10465=get(G_10424(),&T[135],HH[16]);return (num(get(l_10465,&T[1215],HH[17]))<num(get(l_10465,&T[1216],HH[18])));}
Val chimesPlay_10466(){Val gap_10467=fnv(&F_gap_10468);return obj(KS545,{T[258].v(),nv(5.0),CHC_10398,clo(C_f_10469,{gap_10467}),clo(C_f_10471,{gap_10467}),obj(KS546,{fnv(&F_f_10477),nv(3.4),nv(1.62),nv(0.5),nv(0.97),nv(0.62),nv(0.55),nv(0.58),nv(0.71)})});}
static Val W_chimesPlay_10466(Fn*,const Val* a,int n){return chimesPlay_10466();}
Fn F_chimesPlay_10466=fixo(W_chimesPlay_10466);
Val boxSet_10479(Val g_10481,Val st_10482){Val t_10483=get(g_10481,&T[54],HH[19]);P_pat(2.0);P_c(cor(0xb9794a),0.65);P_box(0.0,0.0,0.08,2.9,1.5,0.92,0.12);P_c(j_shade(cor(0xb9794a),0.82),0.6);P_box(0.0,0.0,0.0,3.05,1.62,0.16,0.06);P_pat(0.0);P_c(cor(0xffcb4a),0.95);P_box(0.0,0.0,0.95,2.98,1.58,0.09,0.04);{for(int32_t t2105_=0;t2105_<2;t2105_++){int32_t s_10487=(CT12[t2105_]);{for(int32_t t2106_=0;t2106_<2;t2106_++){int32_t q_10488=(CT12[t2106_]);P_sph((double(s_10487)*1.45),(double(q_10488)*0.74),0.1,0.11);}}}}P_c(cor(0xff9db8),0.2);P_box(0.0,0.0,0.98,2.6,1.24,0.08,0.04);P_c(cor(0xffb8cc),0.2);{int32_t i_10489=0;for(;(i_10489<9);({(i_10489++);})){P_sph(((-1.15)+(double(i_10489)*0.288)),(-0.52),1.05,0.1,0.06,0.05);}}P_push();P_at(0.0,(-0.76),1.02);P_rx(0.32);P_pat(2.0);P_c(cor(0xb9794a),0.65);P_box(0.0,0.0,0.0,2.9,0.18,1.5,0.08);P_pat(0.0);P_c(cor(0x8fc8f5),0.25);P_box(0.0,0.1,0.12,2.6,0.04,1.26,0.02);P_c(cor(0xfff3c0),0.5,0.35);front_10426(0.72,0.14,0.86);P_geo(T[68].v(),0.0,0.0,0.0,0.24,0.24,0.06);P_pop();P_c(cor(0xffffff),0.3,0.12);{for(int32_t t2107_=0;t2107_<5;t2107_++){double x_10490=(CT300[t2107_]);double z_10491=(CT301[t2107_]);double r_10492=(CT302[t2107_]);P_sph(x_10490,0.13,z_10491,r_10492,0.05,(r_10492*0.8));}}P_pop();P_push();P_at(1.52,0.0,0.55);P_ry(1.5707963267948966);P_c(cor(0xffcb4a),0.95);P_cyl(0.0,0.0,(-0.06),0.1,0.1,0.14,0.03);P_rz((num(t_10483)*3.2));P_cap(0.0,0.0,0.1,0.32,0.0,0.1,0.045);P_cap(0.32,0.0,0.1,0.32,0.0,0.3,0.04);P_c(cor(0xf0584c),0.8);P_sph(0.32,0.0,0.34,0.1);P_pop();P_c(cor(0xffcb4a),0.95);P_cyl(0.0,(-0.06),1.04,0.46,0.42,0.1,0.03);P_push();P_at(0.0,(-0.06),1.14);P_rz((num(t_10483)*1.5));P_sc(1.55);cat_8422(objc(KS547,9586,4),obj(KS312,{t_10483,nv(0.016),NIL}),objc(KS313,9590,2));P_pop();{int32_t i_10493=0;for(;(i_10493<5);({(i_10493++);})){double x_10494=(double((i_10493-2))*0.52);double lit_10495=jmax(0.0,(1.0-((num(t_10483)-num(idx(get(st_10482,&T[688],HH[20]),i_10493)))/0.62)));double nx_10496=(eq(get(st_10482,&T[835],HH[21]),iv(i_10493))?(0.5+(0.5*std::sin((num(t_10483)*7.0)))):0.0);double k_10497=((1.0+(lit_10495*0.16))+(nx_10496*0.06));P_c(cor(0xffcb4a),0.95);P_push();P_at(x_10494,0.76,0.52);P_rx((-1.5707963267948966));P_tor(0.0,0.0,0.0,(0.215*k_10497),0.035);P_pop();P_c(idx(CHC_10398,i_10493),0.98,((lit_10495*0.7)+(nx_10496*0.22)));P_sph(x_10494,0.77,0.52,(0.2*k_10497),0.12,(0.2*k_10497));sign_10431(iv(i_10493),x_10494,0.87,0.52,(0.1*k_10497),((lit_10495*0.7)+(nx_10496*0.3)));if((lit_10495>0.0)){P_glow(x_10494,0.95,0.52,(0.55+(lit_10495*0.35)),idx(CHC_10398,i_10493),(lit_10495*0.9));double u_10498=(1.0-lit_10495);P_push();P_at((x_10494+(std::sin((u_10498*6.0))*0.08)),0.8,(0.85+(u_10498*1.1)));P_sc((1.5*(1.0-(u_10498*0.5))));P_c(idx(CHC_10398,i_10493),0.8,0.3);P_sph((-0.05),0.0,0.0,0.075,0.05,0.058);P_cap(0.02,0.0,0.01,0.02,0.0,0.27,0.017);P_cap(0.02,0.0,0.27,0.13,0.0,0.2,0.024,0.014);P_pop();}}}return U;}
static Val W_boxSet_10479(Fn*,const Val* a,int n){return boxSet_10479((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_boxSet_10479=fixo(W_boxSet_10479);
Val musicbox_10499(){Val col_10500=CHC_10398;Val chord_10501=arr({arrc(9592,3),arrc(9592,3),arrc(9595,3),arrc(9592,3),arrc(9592,3),arrc(9598,3)});return obj(KS545,{T[36].v(),nv(5.0),col_10500,fnv(&F_f_10503),fnv(&F_boxSet_10479),objc(KS548,9601,8)});}
static Val W_musicbox_10499(Fn*,const Val* a,int n){return musicbox_10499();}
Fn F_musicbox_10499=fixo(W_musicbox_10499);
Val place_10505(Val i_10506){double a_10507=(3.141592653589793*(1.0-(num(add(i_10506,nv(0.5)))/5.0)));return arr({nv((std::cos(a_10507)*1.2)),nv((0.34+(std::sin(a_10507)*0.52)))});}
Val ingredient_10508(int32_t i_10510,Val t_10511){if((i_10510==0)){P_c(cor(0x7fc4f5),0.8);P_cyl(0.0,0.0,0.0,0.1,0.06,0.06,0.02);P_cyl(0.0,0.0,0.05,0.06,0.13,0.1,0.02);P_c(cor(0xffe6cf),0.55);P_geo(T[82].v(),0.0,0.0,0.26,0.14,0.14,0.14);}else {if((i_10510==1)){P_c(cor(0xff9fc0),0.85);P_geo(T[84].v(),0.0,0.0,0.0,0.2,0.2,0.27);P_c(cor(0xffffff),0.3);P_sph(0.0,0.0,0.25,0.17,0.17,0.09);{int32_t k_10512=0;for(;(k_10512<6);({(k_10512++);})){P_box((std::cos((double(k_10512)*1.1))*0.08),(std::sin((double(k_10512)*1.1))*0.08),(0.3+(double(imod(k_10512,2))*0.03)),0.055,0.055,0.055,0.008);}}P_c(cor(0xc3ccd6),0.95);P_cap(0.06,0.02,0.3,0.2,(-0.05),0.48,0.016);}else {if((i_10510==2)){P_c(cor(0xfdfdff),0.92);P_cyl(0.0,0.0,0.0,0.14,0.14,0.3,0.05);P_cyl(0.0,0.0,0.27,0.13,0.07,0.12,0.04);P_cyl(0.0,0.0,0.36,0.07,0.075,0.08,0.02);P_c(cor(0x4f8ff0),0.7);P_cyl(0.0,0.0,0.43,0.082,0.082,0.06,0.02);P_c(cor(0x7fc4f5),0.6);front_10426(0.0,0.135,0.15);P_geo(T[66].v(),0.0,0.0,0.0,0.065,0.065,0.02);P_pop();}else {if((i_10510==3)){P_c(cor(0xf5e6c8),0.25);P_box(0.0,0.0,0.0,0.32,0.24,0.34,0.08);P_c(cor(0xe8d2a8),0.25);P_box(0.0,0.0,0.32,0.28,0.2,0.07,0.03);P_c(cor(0xc9973f),0.4);front_10426(0.0,0.125,0.17);{for(int32_t t2108_=0;t2108_<2;t2108_++){int32_t s_10513=(CT12[t2108_]);{int32_t k_10514=0;for(;(k_10514<3);({(k_10514++);})){P_push();P_at((double(s_10513)*0.028),((-0.05)+(double(k_10514)*0.045)),0.0);P_rz((double(s_10513)*(-0.6)));P_geo(T[63].v(),0.0,0.0,0.0,0.05,0.05,0.02);P_pop();}}}}P_pop();P_c(cor(0xe8574a),0.5);P_cap((-0.14),0.0,0.33,0.14,0.0,0.33,0.022);}else {P_push();P_rx(0.12);{for(int32_t t2109_=0;t2109_<4;t2109_++){double a_10515=(CT303[t2109_]);double b_10516=(CT304[t2109_]);P_c(cor(0xb0653a),0.35);P_cyl(a_10515,b_10516,0.0,0.05,0.05,0.38,0.012);P_c(cor(0x7a4022),0.3);P_cyl(a_10515,b_10516,0.375,0.024,0.024,0.01,0.003);}}P_c(cor(0xe8574a),0.6);P_tor(0.0,0.0,0.17,0.115,0.022);P_sph(0.0,0.125,0.17,0.035);P_pop();}}}}return U;}
Val cookSet_10517(Val g_10519,Val st_10520){Val t_10521=get(g_10519,&T[54],HH[22]);double win_10522=(num(t_10521)-num(get(st_10520,&T[374],HH[23])));bool won_10523=(num(get(st_10520,&T[374],HH[24]))>0.0);auto cook_10524=[&](Val e_10530,double x_10531,double k_10532,double turn_10533)->Val{set(e_10530,&T[983],HH[26],(won_10523?T[1020].v():(((num(t_10521)-num(get(st_10520,&T[1217],HH[25])))<1.0)?T[753].v():T[754].v())));set(e_10530,&T[974],HH[29],(won_10523?T[825].v():((eq(e_10530,get(CK_10414,&T[1218],HH[27]))&&is(get(st_10520,&T[974],HH[28]),T[1001].v()))?T[994].v():T[756].v())));P_push();P_at(x_10531,(-1.0),(-0.12));P_rz((1.5707963267948966+turn_10533));P_sc(k_10532);draw_8405(e_10530,obj(KS312,{t_10521,get(g_10519,&T[728],HH[30]),NIL}),objc(KS399,6549,1));P_pop();return U;};cook_10524(get(CK_10414,&T[1218],HH[31]),(-0.78),1.5,(-0.24));cook_10524(get(CK_10414,&T[1219],HH[32]),0.82,1.42,0.24);P_pat(2.0);P_c(cor(0xc98f5c),0.5);P_cyl(0.0,0.0,(-0.1),0.5,0.42,0.5,0.05);P_pat(0.0);P_c(cor(0xfffaf0),0.3);P_cyl(0.0,0.05,0.36,1.62,1.62,0.1,0.05);P_c(cor(0xff8fa6),0.3);P_tor(0.0,0.05,0.45,1.56,0.045);P_push();P_at(0.0,0.05,0.0);P_c(cor(0xffd0d8),0.3);{int32_t k_10534=0;for(;(k_10534<18);({(k_10534++);})){double a_10535=((double(k_10534)/18.0)*6.283185307179586);P_push();P_rz(a_10535);P_at(1.58,0.0,0.26);P_sph(0.0,0.0,0.0,0.09,0.25,0.13);P_pop();}}P_pop();int32_t n_10525=len(get(st_10520,&T[1214],HH[33]));double u_10526=(num(get(st_10520,&T[1220],HH[34]))/double(n_10525));double lv_10527=(0.12+(u_10526*0.14));double tilt_10528=(won_10523?(std::sin((win_10522*9.0))*0.05):0.0);P_push();P_at(0.0,(-0.38),0.46);P_ry(tilt_10528);P_c(cor(0x5aa8e8),0.88);P_geo(T[86].v(),0.0,0.0,0.0,0.62,0.62,0.56);P_c(cor(0xffffff),0.7);P_tor(0.0,0.0,0.35,0.55,0.02);P_c(j_mix(cor(0xfff6e0),cor(0xf0c47a),jmin(1.0,(u_10526*1.2))),0.35);P_cyl(0.0,0.0,0.1,0.36,(0.4+(u_10526*0.12)),lv_10527,0.05);if((num(get(st_10520,&T[1220],HH[35]))>0.0)){double a_10536=((won_10523||((num(t_10521)-num(idx(get(st_10520,&T[688],HH[36]),i32(num(get(st_10520,&T[1221],HH[37]))))))<0.5))?(num(t_10521)*9.0):0.6);P_pat(2.0);P_c(cor(0xb0774a),0.4);P_cap((std::cos(a_10536)*0.16),(std::sin(a_10536)*0.16),0.22,(std::cos((a_10536+0.5))*0.42),((std::sin((a_10536+0.5))*0.3)-0.1),0.85,0.035,0.045);P_pat(0.0);}P_pop();{int32_t i_10537=0;for(;(i_10537<5);({(i_10537++);})){Val q_10538=place_10505(iv(i_10537));double l_10539=(num(t_10521)-num(idx(get(st_10520,&T[688],HH[38]),i_10537)));double h_10540=((l_10539<0.55)?std::sin(((l_10539/0.55)*3.141592653589793)):0.0);double nx_10541=(eq(get(st_10520,&T[835],HH[39]),iv(i_10537))?(0.5+(0.5*std::sin((num(t_10521)*7.0)))):0.0);P_push();P_at(num(idx(q_10538,0)),num(idx(q_10538,1)),(0.46+(h_10540*0.5)));P_ry(((h_10540*(-0.7))*jsign(({Val t2110_=idx(q_10538,0);tru(t2110_)?num(t2110_):0.01;}))));P_rx((h_10540*0.5));P_sc((1.5+(nx_10541*0.1)));ingredient_10508(i_10537,t_10521);P_pop();if(tru(nx_10541)){P_glow(num(idx(q_10538,0)),num(add(idx(q_10538,1),nv(0.1))),0.7,0.5,cor(0xfff3b0),(0.35+(0.3*nx_10541)));}if((l_10539<0.5)){P_glow(num(idx(q_10538,0)),num(add(idx(q_10538,1),nv(0.15))),0.8,0.55,idx(INGC_10411,i_10537),((1.0-(l_10539/0.5))*0.55));if((l_10539>0.12)){double v_10542=((l_10539-0.12)/0.38);double x_10543=(num(idx(q_10538,0))*(1.0-v_10542));Val y_10544=add(idx(q_10538,1),nv((((-0.38)-num(idx(q_10538,1)))*v_10542)));double z_10545=((0.95+(std::sin((v_10542*3.141592653589793))*0.55))-(v_10542*0.2));P_c(pick(9609,5,i_10537),0.6,0.1);if((i_10537==0)){P_sph(x_10543,num(y_10544),z_10545,0.09);}else {{int32_t k_10546=0;for(;(k_10546<6);({(k_10546++);})){P_sph((x_10543+(std::sin((double(k_10546)*2.1))*0.07)),num(add(y_10544,nv((std::cos((double(k_10546)*2.1))*0.07)))),(z_10545+(std::sin((double(k_10546)*5.0))*0.06)),((i_10537==2)?0.05:0.032));}}}}}}}if((won_10523&&(win_10522>0.75))){double k_10547=jmin(1.0,((win_10522-0.75)*4.0));double s_10548=(k_10547*(1.0+(std::sin((jmin(1.0,((win_10522-0.75)*3.0))*3.141592653589793))*0.18)));P_push();P_at(0.0,0.62,0.47);P_sc(s_10548);P_c(cor(0xffffff),0.8);P_cyl(0.0,0.0,0.0,0.4,0.52,0.05,0.02);P_at(0.0,0.0,0.3);P_sc(1.35);draw_1973(T[1222].v(),t_10521);P_pop();{int32_t j_10549=0;for(;(j_10549<3);({(j_10549++);})){double v_10550=mod(((num(t_10521)*0.5)+(double(j_10549)/3.0)),1.0);P_spr(2.0,(double((j_10549-1))*0.16),0.62,(1.05+(v_10550*0.7)),(0.1+(v_10550*0.14)),NN,cor(0xffffff),((0.3*std::sin((v_10550*3.141592653589793)))*k_10547));}}}return U;}
static Val W_cookSet_10517(Fn*,const Val* a,int n){return cookSet_10517((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_cookSet_10517=fixo(W_cookSet_10517);
Val cook_10551(){return obj(KS549,{T[1223].v(),nv(5.0),INGC_10411,INGN_10410,fnv(&F_f_10552),fnv(&F_cookSet_10517),objc(KS550,9614,9)});}
static Val W_cook_10551(Fn*,const Val* a,int n){return cook_10551();}
Fn F_cook_10551=fixo(W_cook_10551);
Val frogAt_10555(Val i_10556){return arr({nv(((num(i_10556)-1.5)*0.92)),(tru(mod(num(i_10556),2.0))?nv(0.18):nv((-0.06)))});}
Val frogSet_10557(Val g_10559,Val st_10560){Val t_10561=get(g_10559,&T[54],HH[40]);P_c(cor(0x3f8f8a),0.95);P_cyl(0.0,0.0,(-0.16),2.02,2.02,0.1,0.05);P_c(cor(0x63b8a8),0.95,0.05);P_tor(0.0,0.0,(-0.07),1.97,0.05);{int32_t k_10562=0;for(;(k_10562<5);({(k_10562++);})){double u_10563=mod(((num(t_10561)*0.25)+(double(k_10562)*0.2)),1.0);P_spr(3.0,(std::sin((double(k_10562)*2.4))*1.3),(std::cos((double(k_10562)*1.7))*0.8),(-0.05),(0.1+(u_10563*0.7)),(0.06+(u_10563*0.42)),cor(0xffffff),((1.0-u_10563)*0.35),objc(KS303,9623,1));}}{int32_t i_10564=0;for(;(i_10564<4);({(i_10564++);})){Val q_10565=frogAt_10555(iv(i_10564));double l_10566=(num(t_10561)-num(idx(get(st_10560,&T[688],HH[41]),i_10564)));double a_10567=((l_10566<0.5)?(1.0-(l_10566/0.5)):0.0);double nx_10568=(eq(get(st_10560,&T[835],HH[42]),iv(i_10564))?(0.5+(0.5*std::sin((num(t_10561)*7.0)))):0.0);P_c(cor(0x5fae52),0.6);P_cyl(num(idx(q_10565,0)),num(idx(q_10565,1)),(-0.06),0.42,0.42,0.06,0.025);P_c(cor(0x7cc45f),0.6);P_tor(num(idx(q_10565,0)),num(idx(q_10565,1)),(-0.005),0.38,0.02);if((i_10564==3)){P_c(cor(0xffb3cf),0.5);P_push();P_at(num(add(idx(q_10565,0),nv(0.3))),(num(idx(q_10565,1))-0.12),0.0);P_sc(0.12);}if((i_10564==3)){{int32_t k_10569=0;for(;(k_10569<6);({(k_10569++);})){P_push();P_rz((double(k_10569)*1.047));P_ry((-0.6));P_geo(T[63].v(),0.0,0.0,0.0,1.0,1.0,0.2);P_pop();}}P_c(cor(0xffd23f),0.5);P_sph(0.0,0.0,0.2,0.35);P_pop();}P_push();P_at(num(idx(q_10565,0)),num(idx(q_10565,1)),(0.0+((a_10567>0.0)?(std::sin((a_10567*3.141592653589793))*0.1):0.0)));P_rz((1.5707963267948966+((1.5-double(i_10564))*0.12)));P_sc((num(idx(FRS_10418,i_10564))*2.35));frog_8676(obj(KS551,{nv((double(i_10564)*1.7)),nv(a_10567),idx(FRC_10417,i_10564),nv(0.0)}),obj(KS312,{t_10561,nv(0.016),NIL}),objc(KS399,6549,1));P_pop();if((a_10567>0.0)){P_glow(num(idx(q_10565,0)),num(add(idx(q_10565,1),nv(0.2))),0.42,0.75,idx(FRC_10417,i_10564),(a_10567*0.55));double u_10570=(1.0-a_10567);P_push();P_at(num(add(idx(q_10565,0),nv((std::sin((u_10570*6.0))*0.1)))),num(idx(q_10565,1)),(0.75+(u_10570*0.9)));P_sc((1.6*(1.0-(u_10570*0.4))));P_c(idx(FRC_10417,i_10564),0.8,0.3);P_sph((-0.05),0.0,0.0,0.075,0.05,0.058);P_cap(0.02,0.0,0.01,0.02,0.0,0.27,0.017);P_cap(0.02,0.0,0.27,0.13,0.0,0.2,0.024,0.014);P_pop();}if(tru(nx_10568)){P_glow(num(idx(q_10565,0)),num(add(idx(q_10565,1),nv(0.2))),0.4,0.65,cor(0xfff3b0),(0.3+(0.3*nx_10568)));}}}{for(int32_t t2111_=0;t2111_<4;t2111_++){double x_10571=(CT305[t2111_]);double y_10572=(CT306[t2111_]);double h_10573=(CT307[t2111_]);{P_c(cor(0x6fae4a),0.4);P_cap(x_10571,y_10572,(-0.05),(x_10571+(std::sin(num(add(t_10561,nv(x_10571))))*0.05)),y_10572,h_10573,0.035,0.02);P_c(cor(0x8a5a34),0.4);P_cap((x_10571+(std::sin(num(add(t_10561,nv(x_10571))))*0.05)),y_10572,h_10573,(x_10571+(std::sin(num(add(t_10561,nv(x_10571))))*0.06)),y_10572,(h_10573+0.3),0.07);}}}return U;}
static Val W_frogSet_10557(Fn*,const Val* a,int n){return frogSet_10557((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_frogSet_10557=fixo(W_frogSet_10557);
Val frogs_10574(){return obj(KS545,{T[1224].v(),nv(4.0),FRC_10417,fnv(&F_f_10575),fnv(&F_frogSet_10557),objc(KS550,9624,9)});}
static Val W_frogs_10574(Fn*,const Val* a,int n){return frogs_10574();}
Fn F_frogs_10574=fixo(W_frogs_10574);
Val cartDraw_10578(Val e_10580,Val g_10581){Val d_10582=({Val t2112_=get(e_10580,&T[709],HH[43]);tru(t2112_)?t2112_:arrc(456,2);});double y_10583=std::atan2(num(idx(d_10582,1)),num(idx(d_10582,0)));if(nil(get(e_10580,&T[1225],HH[44]))){set(e_10580,&T[1225],HH[45],nv(y_10583));}double dy_10584=std::atan2(std::sin((y_10583-num(get(e_10580,&T[1225],HH[46])))),std::cos((y_10583-num(get(e_10580,&T[1225],HH[47])))));if((std::fabs(dy_10584)>2.0)){set(e_10580,&T[1225],HH[48],nv(y_10583));}else {({Val t2113_=e_10580;set(t2113_,&T[1225],HH[51],add(get(t2113_,&T[1225],HH[49]),nv((dy_10584*jmin(1.0,(({Val t2115_=get(g_10581,&T[728],HH[50]);tru(t2115_)?num(t2115_):0.016;})*9.0))))));});}P_push();P_rz(num(get(e_10580,&T[1225],HH[52])));P_at(0.0,0.0,(0.03+(tru(get(e_10580,&T[821],HH[53]))?((std::sin((num(get(g_10581,&T[54],HH[54]))*21.0))*0.005)*({Val t2116_=get(e_10580,&T[723],HH[55]);tru(t2116_)?num(t2116_):0.0;})):0.0)));cart_3020(cor(0xc4643f),({Val t2117_=get(e_10580,&T[436],HH[56]);tru(t2117_)?t2117_:nv(0.0);}));double pa_10585=(tru(get(e_10580,&T[821],HH[57]))?(std::sin((num(get(g_10581,&T[54],HH[58]))*9.0))*0.4):0.16);P_c(cor(0x5a5e6a),0.7);P_cap(0.14,0.0,0.5,0.14,0.0,0.88,0.03);P_push();P_at(0.14,0.0,0.88);P_ry(pa_10585);P_c(cor(0xaeb8c4),0.9);P_cap((-0.3),0.0,0.0,0.3,0.0,0.0,0.024);P_c(cor(0xe8453c),0.6);P_cap((-0.3),(-0.12),0.0,(-0.3),0.12,0.0,0.03);P_cap(0.3,(-0.12),0.0,0.3,0.12,0.0,0.03);P_pop();if(tru(get(e_10580,&T[821],HH[59]))){Val m_10586=M_10425();set(RID_10422,&T[1114],HH[61],get(m_10586,&T[1114],HH[60]));set(RID_10422,&T[1027],HH[63],get(m_10586,&T[1027],HH[62]));set(RID_10422,&T[1023],HH[65],get(m_10586,&T[1023],HH[64]));set(RID_10422,&T[983],HH[67],get(m_10586,&T[983],HH[66]));set(RID_10422,&T[368],HH[69],get(m_10586,&T[368],HH[68]));P_push();P_at((-0.24),0.0,0.5);draw_8405(RID_10422,g_10581,objc(KS399,6549,1));P_pop();}if((tru(get(e_10580,&T[1226],HH[70]))&&((num(get(g_10581,&T[54],HH[71]))-num(get(e_10580,&T[1226],HH[72])))<0.4))){{int32_t k_10587=0;for(;(k_10587<8);({(k_10587++);})){P_c(cor(0xffd23f),0.6,0.9);({double t2118_=(0.4+(j_random()*0.2));double t2119_=((j_random()-0.5)*0.6);P_sph(t2118_,t2119_,(j_random()*0.4),0.02);});}}}P_pop();return U;}
static Val W_cartDraw_10578(Fn*,const Val* a,int n){return cartDraw_10578((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_cartDraw_10578=fixo(W_cartDraw_10578);
Val BOX3_10588(Val g_10590,Val st_10591){return boxSet_10479(g_10590,st_10591);}

void init_minis3(){
AUDIO_52=obj(KS539,{obj(KS540,{arrc(9531,5),arrc(9536,6)})});

















CHC_10398=arrc(6640,5);

SYM_10399=arrc(9542,5);

SEQ_10400=get(get(AUDIO_52,&T[1213],HH[0]),&T[1214],HH[1]);





CH_10403=h_map(CHC_10398,[&](Val a0_,int32_t a1_,Val a2_)->Val{return objc(KS325,7020,3);});









INGN_10410=arrc(9547,5);

INGC_10411=arrc(9552,5);




CK_10414=obj(KS541,{objc(KS542,9557,4),objc(KS542,9561,4)});



FRC_10417=arrc(9565,4);

FRS_10418=arrc(9569,4);





RID_10422=objc(KS543,9573,4);






}
