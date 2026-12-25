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
Val AUDIO_51=U;static Raiz R_AUDIO_51(&AUDIO_51);
Val CHC_10101=U;static Raiz R_CHC_10101(&CHC_10101);
Val SYM_10102=U;static Raiz R_SYM_10102(&SYM_10102);
Val SEQ_10103=U;static Raiz R_SEQ_10103(&SEQ_10103);
Val CH_10106=U;static Raiz R_CH_10106(&CH_10106);
Val INGN_10113=U;static Raiz R_INGN_10113(&INGN_10113);
Val INGC_10114=U;static Raiz R_INGC_10114(&INGC_10114);
Val CK_10117=U;static Raiz R_CK_10117(&CK_10117);
Val FRC_10120=U;static Raiz R_FRC_10120(&FRC_10120);
Val FRS_10121=U;static Raiz R_FRS_10121(&FRS_10121);
Val RID_10125=U;static Raiz R_RID_10125(&RID_10125);

static Val C_f_10278(Fn* self,const Val* a,int n){Val i_10279=(n>0?a[0]:U);Val q_10280=frogAt_10258(i_10279);return arr({idx(q_10280,0),idx(q_10280,1),nv(0.28),nv(0.44)});}
static Fn F_f_10278=fixo(C_f_10278);
static Val C_f_10255(Fn* self,const Val* a,int n){Val i_10256=(n>0?a[0]:U);Val q_10257=place_10208(i_10256);return arr({idx(q_10257,0),idx(q_10257,1),nv(0.74),nv(0.33)});}
static Fn F_f_10255=fixo(C_f_10255);
static Val C_f_10206(Fn* self,const Val* a,int n){Val i_10207=(n>0?a[0]:U);return arr({nv(((num(i_10207)-2.0)*0.52)),nv(0.8),nv(0.52),nv(0.28)});}
static Fn F_f_10206=fixo(C_f_10206);
static Val C_f_10180(Fn* self,const Val* a,int n){Val p_10181=(n>0?a[0]:U);return (tru(p_10181)?nv(4.3):nv(5.2));}
static Fn F_f_10180=fixo(C_f_10180);
static Val C_f_10174(Fn* self,const Val* a,int n){Val gap_10170=self->c[0];Val g_10176=(n>1?a[1]:U);Val st_10177=(n>2?a[2]:U);chimeSet_10144(g_10176,obj(KS549,{Go{gap_10170}({}),nv(3.0),(port_10167()?nv(0.18):nv(0.2)),nv(1.0),get(st_10177,&T[821],HH[73])}));{int32_t k_10178=0;for(;(k_10178<5);({(k_10178++);})){double u_10179=mod(((num(get(g_10176,&T[49],HH[74]))*0.22)+(double(k_10178)*0.2)),1.0);P_spr(2.0,((-2.4)+(u_10179*5.0)),(-0.5),((0.7+(double(k_10178)*0.42))+(std::sin(((u_10179*5.0)+double(k_10178)))*0.2)),0.5,0.16,cor(0xffffff),(0.1*std::sin((u_10179*3.141592653589793))));}}return U;}
static Val C_f_10172(Fn* self,const Val* a,int n){Val gap_10170=self->c[0];Val i_10173=(n>0?a[0]:U);return arr({nv(((num(i_10173)-2.0)*num(Go{gap_10170}({})))),nv(0.0),nv((1.75+((num(i_10173)-2.0)*0.06))),nv((num(Go{gap_10170}({}))*0.5)),nv(0.62)});}
static Val C_gap_10171(Fn* self,const Val* a,int n){return (port_10167()?nv(0.64):nv(0.9));}
static Fn F_gap_10171=fixo(C_gap_10171);

Val G_10127(){return get(A_65,&T[12],HH[2]);}
Val M_10128(){return get(get(A_65,&T[12],HH[3]),&T[1119],HH[4]);}
void front_10129(double x_10131,double y_10132,double z_10133){P_push();P_at(x_10131,y_10132,z_10133);P_rx((-1.5707963267948966));P_rz(3.141592653589793);}
Val sign_10134(Val i_10136,double x_10137,double y_10138,double z_10139,double s_10140,double em_10141){front_10129(x_10137,y_10138,z_10139);Val c_10142=idx(SYM_10102,i_10136);if(is(c_10142,T[57].v())){P_rz((-0.9));}else {if(is(c_10142,T[61].v())){P_rz(3.141592653589793);}else {if(is(c_10142,T[63].v())){P_rz((-0.5));}}}P_c(cor(0xfffdf6),0.6,(tru(em_10141)?em_10141:0.05));P_geo(c_10142,0.0,0.0,0.0,s_10140,s_10140,(s_10140*0.42));P_pop();return U;}
Val chimeSet_10144(Val g_10146,Val o_10147){Val gp_10148=get(o_10147,&T[819],HH[5]);Val H_10149=get(o_10147,&T[19],HH[6]);double w_10150=((num(gp_10148)*5.0)+0.26);Val L_10151=arrc(9311,5);P_pat(2.0);P_c(cor(0xa8764a),0.5);{for(int32_t t2035_=0;t2035_<2;t2035_++){int32_t s_10154=(CT2[t2035_]);{P_cyl(((double(s_10154)*w_10150)/2.0),0.0,0.0,0.13,0.1,num(H_10149),0.04);P_c(cor(0x8a5c38),0.4);P_cyl(((double(s_10154)*w_10150)/2.0),0.0,0.0,0.2,0.17,0.14,0.04);P_c(cor(0xa8764a),0.5);}}}P_pat(0.0);P_c(cor(0xe8574a),0.55);Val q_10153=NIL;{int32_t i_10155=0;for(;(i_10155<=8);({(i_10155++);})){double u_10156=(((double(i_10155)/8.0)*2.0)-1.0);Val c_10157=arr({nv((u_10156*((w_10150/2.0)+0.12))),nv(0.0),add(add(H_10149,nv(0.16)),nv(((u_10156*u_10156)*0.14)))});if(tru(q_10153)){({Buf t2036_;t2036_.all(q_10153);t2036_.all(c_10157);t2036_.one(nv(0.13));t2036_.one(nv(0.13));P_cap(t2036_.n(0),t2036_.n(1),t2036_.n(2),t2036_.n(3),t2036_.n(4),t2036_.n(5),t2036_.n(6),t2036_.n(7));});}(q_10153=c_10157);}}P_pat(2.0);P_c(cor(0xc08a58),0.5);P_box(0.0,0.0,(num(H_10149)-0.13),(w_10150+0.06),0.2,0.16,0.05);P_pat(0.0);P_c(cor(0xffd25a),0.9);P_sph(0.0,0.0,num(add(H_10149,nv(0.3))),0.1);{int32_t i_10158=0;for(;(i_10158<5);({(i_10158++);})){Val q2_10159=idx(CH_10106,i_10158);double x_10160=(double((i_10158-2))*num(gp_10148));double lit_10161=jmax(0.0,(1.0-((num(get(g_10146,&T[49],HH[7]))-num(get(q2_10159,&T[820],HH[8])))/0.7)));double len_10162=(num(idx(L_10151,i_10158))*({Val t2037_=get(o_10147,&T[267],HH[9]);tru(t2037_)?num(t2037_):1.0;}));Val rr_10163=({Val t2038_=get(o_10147,&T[23],HH[10]);tru(t2038_)?t2038_:nv(0.15);});P_push();P_at(x_10160,0.0,(num(H_10149)-0.12));P_ry(num(get(q2_10159,&T[779],HH[11])));P_c(cor(0x6a5040),0.3);P_cap(0.0,0.0,0.0,0.0,0.0,(-0.22),0.018);P_c(idx(CHC_10101,i_10158),0.92,(lit_10161*0.55));P_cyl(0.0,0.0,((-0.22)-len_10162),num(rr_10163),num(rr_10163),len_10162,(num(rr_10163)*0.4));P_c(j_shade(idx(CHC_10101,i_10158),1.35),0.95,(lit_10161*0.5));P_tor(0.0,0.0,(-0.3),(num(rr_10163)*0.98),0.028);P_tor(0.0,0.0,(((-0.18)-len_10162)+0.06),(num(rr_10163)*0.98),0.028);if(tru(get(o_10147,&T[186],HH[12]))){sign_10134(iv(i_10158),0.0,(num(rr_10163)*0.94),((-0.22)-(len_10162*0.52)),(num(rr_10163)*0.62),(lit_10161*0.6));}if((lit_10161>0.0)){P_glow(0.0,num(rr_10163),((-0.22)-(len_10162*0.55)),(0.55+(lit_10161*0.5)),idx(CHC_10101,i_10158),(lit_10161*0.75));}if(eq(get(o_10147,&T[821],HH[13]),iv(i_10158))){P_glow(0.0,num(rr_10163),((-0.22)-(len_10162*0.55)),(0.5+(0.12*std::sin((num(get(g_10146,&T[49],HH[14]))*7.0)))),cor(0xfff6c0),(0.55+(0.25*std::sin((num(get(g_10146,&T[49],HH[15]))*7.0)))));}P_pop();}}return U;}
Val chimes_10164(Val g_10166){P_push();P_sc(0.46);chimeSet_10144(g_10166,objc(KS541,9316,4));P_pop();return U;}
bool port_10167(){Val l_10168=get(G_10127(),&T[122],HH[16]);return (num(get(l_10168,&T[1201],HH[17]))<num(get(l_10168,&T[1202],HH[18])));}
Val chimesPlay_10169(){Val gap_10170=fnv(&F_gap_10171);return obj(KS542,{T[244].v(),nv(5.0),CHC_10101,clo(C_f_10172,{gap_10170}),clo(C_f_10174,{gap_10170}),obj(KS543,{fnv(&F_f_10180),nv(3.4),nv(1.62),nv(0.5),nv(0.97),nv(0.62),nv(0.55),nv(0.58),nv(0.71)})});}
static Val W_chimesPlay_10169(Fn*,const Val* a,int n){return chimesPlay_10169();}
Fn F_chimesPlay_10169=fixo(W_chimesPlay_10169);
Val boxSet_10182(Val g_10184,Val st_10185){Val t_10186=get(g_10184,&T[49],HH[19]);P_pat(2.0);P_c(cor(0xb9794a),0.65);P_box(0.0,0.0,0.08,2.9,1.5,0.92,0.12);P_c(j_shade(cor(0xb9794a),0.82),0.6);P_box(0.0,0.0,0.0,3.05,1.62,0.16,0.06);P_pat(0.0);P_c(cor(0xffcb4a),0.95);P_box(0.0,0.0,0.95,2.98,1.58,0.09,0.04);{for(int32_t t2039_=0;t2039_<2;t2039_++){int32_t s_10190=(CT2[t2039_]);{for(int32_t t2040_=0;t2040_<2;t2040_++){int32_t q_10191=(CT2[t2040_]);P_sph((double(s_10190)*1.45),(double(q_10191)*0.74),0.1,0.11);}}}}P_c(cor(0xff9db8),0.2);P_box(0.0,0.0,0.98,2.6,1.24,0.08,0.04);P_c(cor(0xffb8cc),0.2);{int32_t i_10192=0;for(;(i_10192<9);({(i_10192++);})){P_sph(((-1.15)+(double(i_10192)*0.288)),(-0.52),1.05,0.1,0.06,0.05);}}P_push();P_at(0.0,(-0.76),1.02);P_rx(0.32);P_pat(2.0);P_c(cor(0xb9794a),0.65);P_box(0.0,0.0,0.0,2.9,0.18,1.5,0.08);P_pat(0.0);P_c(cor(0x8fc8f5),0.25);P_box(0.0,0.1,0.12,2.6,0.04,1.26,0.02);P_c(cor(0xfff3c0),0.5,0.35);front_10129(0.72,0.14,0.86);P_geo(T[63].v(),0.0,0.0,0.0,0.24,0.24,0.06);P_pop();P_c(cor(0xffffff),0.3,0.12);{for(int32_t t2041_=0;t2041_<5;t2041_++){double x_10193=(CT300[t2041_]);double z_10194=(CT301[t2041_]);double r_10195=(CT302[t2041_]);P_sph(x_10193,0.13,z_10194,r_10195,0.05,(r_10195*0.8));}}P_pop();P_push();P_at(1.52,0.0,0.55);P_ry(1.5707963267948966);P_c(cor(0xffcb4a),0.95);P_cyl(0.0,0.0,(-0.06),0.1,0.1,0.14,0.03);P_rz((num(t_10186)*3.2));P_cap(0.0,0.0,0.1,0.32,0.0,0.1,0.045);P_cap(0.32,0.0,0.1,0.32,0.0,0.3,0.04);P_c(cor(0xf0584c),0.8);P_sph(0.32,0.0,0.34,0.1);P_pop();P_c(cor(0xffcb4a),0.95);P_cyl(0.0,(-0.06),1.04,0.46,0.42,0.1,0.03);P_push();P_at(0.0,(-0.06),1.14);P_rz((num(t_10186)*1.5));P_sc(1.55);cat_8125(objc(KS544,9320,4),obj(KS309,{t_10186,nv(0.016),NIL}),objc(KS310,9324,2));P_pop();{int32_t i_10196=0;for(;(i_10196<5);({(i_10196++);})){double x_10197=(double((i_10196-2))*0.52);double lit_10198=jmax(0.0,(1.0-((num(t_10186)-num(idx(get(st_10185,&T[674],HH[20]),i_10196)))/0.62)));double nx_10199=(eq(get(st_10185,&T[821],HH[21]),iv(i_10196))?(0.5+(0.5*std::sin((num(t_10186)*7.0)))):0.0);double k_10200=((1.0+(lit_10198*0.16))+(nx_10199*0.06));P_c(cor(0xffcb4a),0.95);P_push();P_at(x_10197,0.76,0.52);P_rx((-1.5707963267948966));P_tor(0.0,0.0,0.0,(0.215*k_10200),0.035);P_pop();P_c(idx(CHC_10101,i_10196),0.98,((lit_10198*0.7)+(nx_10199*0.22)));P_sph(x_10197,0.77,0.52,(0.2*k_10200),0.12,(0.2*k_10200));sign_10134(iv(i_10196),x_10197,0.87,0.52,(0.1*k_10200),((lit_10198*0.7)+(nx_10199*0.3)));if((lit_10198>0.0)){P_glow(x_10197,0.95,0.52,(0.55+(lit_10198*0.35)),idx(CHC_10101,i_10196),(lit_10198*0.9));double u_10201=(1.0-lit_10198);P_push();P_at((x_10197+(std::sin((u_10201*6.0))*0.08)),0.8,(0.85+(u_10201*1.1)));P_sc((1.5*(1.0-(u_10201*0.5))));P_c(idx(CHC_10101,i_10196),0.8,0.3);P_sph((-0.05),0.0,0.0,0.075,0.05,0.058);P_cap(0.02,0.0,0.01,0.02,0.0,0.27,0.017);P_cap(0.02,0.0,0.27,0.13,0.0,0.2,0.024,0.014);P_pop();}}}return U;}
static Val W_boxSet_10182(Fn*,const Val* a,int n){return boxSet_10182((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_boxSet_10182=fixo(W_boxSet_10182);
Val musicbox_10202(){Val col_10203=CHC_10101;Val chord_10204=arr({arrc(9326,3),arrc(9326,3),arrc(9329,3),arrc(9326,3),arrc(9326,3),arrc(9332,3)});return obj(KS542,{T[36].v(),nv(5.0),col_10203,fnv(&F_f_10206),fnv(&F_boxSet_10182),objc(KS545,9335,8)});}
static Val W_musicbox_10202(Fn*,const Val* a,int n){return musicbox_10202();}
Fn F_musicbox_10202=fixo(W_musicbox_10202);
Val place_10208(Val i_10209){double a_10210=(3.141592653589793*(1.0-(num(add(i_10209,nv(0.5)))/5.0)));return arr({nv((std::cos(a_10210)*1.2)),nv((0.34+(std::sin(a_10210)*0.52)))});}
Val ingredient_10211(int32_t i_10213,Val t_10214){if((i_10213==0)){P_c(cor(0x7fc4f5),0.8);P_cyl(0.0,0.0,0.0,0.1,0.06,0.06,0.02);P_cyl(0.0,0.0,0.05,0.06,0.13,0.1,0.02);P_c(cor(0xffe6cf),0.55);P_geo(T[77].v(),0.0,0.0,0.26,0.14,0.14,0.14);}else {if((i_10213==1)){P_c(cor(0xff9fc0),0.85);P_geo(T[79].v(),0.0,0.0,0.0,0.2,0.2,0.27);P_c(cor(0xffffff),0.3);P_sph(0.0,0.0,0.25,0.17,0.17,0.09);{int32_t k_10215=0;for(;(k_10215<6);({(k_10215++);})){P_box((std::cos((double(k_10215)*1.1))*0.08),(std::sin((double(k_10215)*1.1))*0.08),(0.3+(double(imod(k_10215,2))*0.03)),0.055,0.055,0.055,0.008);}}P_c(cor(0xc3ccd6),0.95);P_cap(0.06,0.02,0.3,0.2,(-0.05),0.48,0.016);}else {if((i_10213==2)){P_c(cor(0xfdfdff),0.92);P_cyl(0.0,0.0,0.0,0.14,0.14,0.3,0.05);P_cyl(0.0,0.0,0.27,0.13,0.07,0.12,0.04);P_cyl(0.0,0.0,0.36,0.07,0.075,0.08,0.02);P_c(cor(0x4f8ff0),0.7);P_cyl(0.0,0.0,0.43,0.082,0.082,0.06,0.02);P_c(cor(0x7fc4f5),0.6);front_10129(0.0,0.135,0.15);P_geo(T[61].v(),0.0,0.0,0.0,0.065,0.065,0.02);P_pop();}else {if((i_10213==3)){P_c(cor(0xf5e6c8),0.25);P_box(0.0,0.0,0.0,0.32,0.24,0.34,0.08);P_c(cor(0xe8d2a8),0.25);P_box(0.0,0.0,0.32,0.28,0.2,0.07,0.03);P_c(cor(0xc9973f),0.4);front_10129(0.0,0.125,0.17);{for(int32_t t2042_=0;t2042_<2;t2042_++){int32_t s_10216=(CT2[t2042_]);{int32_t k_10217=0;for(;(k_10217<3);({(k_10217++);})){P_push();P_at((double(s_10216)*0.028),((-0.05)+(double(k_10217)*0.045)),0.0);P_rz((double(s_10216)*(-0.6)));P_geo(T[58].v(),0.0,0.0,0.0,0.05,0.05,0.02);P_pop();}}}}P_pop();P_c(cor(0xe8574a),0.5);P_cap((-0.14),0.0,0.33,0.14,0.0,0.33,0.022);}else {P_push();P_rx(0.12);{for(int32_t t2043_=0;t2043_<4;t2043_++){double a_10218=(CT303[t2043_]);double b_10219=(CT304[t2043_]);P_c(cor(0xb0653a),0.35);P_cyl(a_10218,b_10219,0.0,0.05,0.05,0.38,0.012);P_c(cor(0x7a4022),0.3);P_cyl(a_10218,b_10219,0.375,0.024,0.024,0.01,0.003);}}P_c(cor(0xe8574a),0.6);P_tor(0.0,0.0,0.17,0.115,0.022);P_sph(0.0,0.125,0.17,0.035);P_pop();}}}}return U;}
Val cookSet_10220(Val g_10222,Val st_10223){Val t_10224=get(g_10222,&T[49],HH[22]);double win_10225=(num(t_10224)-num(get(st_10223,&T[360],HH[23])));bool won_10226=(num(get(st_10223,&T[360],HH[24]))>0.0);auto cook_10227=[&](Val e_10233,double x_10234,double k_10235,double turn_10236)->Val{set(e_10233,&T[969],HH[26],(won_10226?T[1006].v():(((num(t_10224)-num(get(st_10223,&T[1203],HH[25])))<1.0)?T[739].v():T[740].v())));set(e_10233,&T[960],HH[29],(won_10226?T[811].v():((eq(e_10233,get(CK_10117,&T[1204],HH[27]))&&is(get(st_10223,&T[960],HH[28]),T[987].v()))?T[980].v():T[742].v())));P_push();P_at(x_10234,(-1.0),(-0.12));P_rz((1.5707963267948966+turn_10236));P_sc(k_10235);draw_8108(e_10233,obj(KS309,{t_10224,get(g_10222,&T[714],HH[30]),NIL}),objc(KS396,6290,1));P_pop();return U;};cook_10227(get(CK_10117,&T[1204],HH[31]),(-0.78),1.5,(-0.24));cook_10227(get(CK_10117,&T[1205],HH[32]),0.82,1.42,0.24);P_pat(2.0);P_c(cor(0xc98f5c),0.5);P_cyl(0.0,0.0,(-0.1),0.5,0.42,0.5,0.05);P_pat(0.0);P_c(cor(0xfffaf0),0.3);P_cyl(0.0,0.05,0.36,1.62,1.62,0.1,0.05);P_c(cor(0xff8fa6),0.3);P_tor(0.0,0.05,0.45,1.56,0.045);P_push();P_at(0.0,0.05,0.0);P_c(cor(0xffd0d8),0.3);{int32_t k_10237=0;for(;(k_10237<18);({(k_10237++);})){double a_10238=((double(k_10237)/18.0)*6.283185307179586);P_push();P_rz(a_10238);P_at(1.58,0.0,0.26);P_sph(0.0,0.0,0.0,0.09,0.25,0.13);P_pop();}}P_pop();int32_t n_10228=len(get(st_10223,&T[1200],HH[33]));double u_10229=(num(get(st_10223,&T[1206],HH[34]))/double(n_10228));double lv_10230=(0.12+(u_10229*0.14));double tilt_10231=(won_10226?(std::sin((win_10225*9.0))*0.05):0.0);P_push();P_at(0.0,(-0.38),0.46);P_ry(tilt_10231);P_c(cor(0x5aa8e8),0.88);P_geo(T[81].v(),0.0,0.0,0.0,0.62,0.62,0.56);P_c(cor(0xffffff),0.7);P_tor(0.0,0.0,0.35,0.55,0.02);P_c(j_mix(cor(0xfff6e0),cor(0xf0c47a),jmin(1.0,(u_10229*1.2))),0.35);P_cyl(0.0,0.0,0.1,0.36,(0.4+(u_10229*0.12)),lv_10230,0.05);if((num(get(st_10223,&T[1206],HH[35]))>0.0)){double a_10239=((won_10226||((num(t_10224)-num(idx(get(st_10223,&T[674],HH[36]),i32(num(get(st_10223,&T[1207],HH[37]))))))<0.5))?(num(t_10224)*9.0):0.6);P_pat(2.0);P_c(cor(0xb0774a),0.4);P_cap((std::cos(a_10239)*0.16),(std::sin(a_10239)*0.16),0.22,(std::cos((a_10239+0.5))*0.42),((std::sin((a_10239+0.5))*0.3)-0.1),0.85,0.035,0.045);P_pat(0.0);}P_pop();{int32_t i_10240=0;for(;(i_10240<5);({(i_10240++);})){Val q_10241=place_10208(iv(i_10240));double l_10242=(num(t_10224)-num(idx(get(st_10223,&T[674],HH[38]),i_10240)));double h_10243=((l_10242<0.55)?std::sin(((l_10242/0.55)*3.141592653589793)):0.0);double nx_10244=(eq(get(st_10223,&T[821],HH[39]),iv(i_10240))?(0.5+(0.5*std::sin((num(t_10224)*7.0)))):0.0);P_push();P_at(num(idx(q_10241,0)),num(idx(q_10241,1)),(0.46+(h_10243*0.5)));P_ry(((h_10243*(-0.7))*jsign(({Val t2044_=idx(q_10241,0);tru(t2044_)?num(t2044_):0.01;}))));P_rx((h_10243*0.5));P_sc((1.5+(nx_10244*0.1)));ingredient_10211(i_10240,t_10224);P_pop();if(tru(nx_10244)){P_glow(num(idx(q_10241,0)),num(add(idx(q_10241,1),nv(0.1))),0.7,0.5,cor(0xfff3b0),(0.35+(0.3*nx_10244)));}if((l_10242<0.5)){P_glow(num(idx(q_10241,0)),num(add(idx(q_10241,1),nv(0.15))),0.8,0.55,idx(INGC_10114,i_10240),((1.0-(l_10242/0.5))*0.55));if((l_10242>0.12)){double v_10245=((l_10242-0.12)/0.38);double x_10246=(num(idx(q_10241,0))*(1.0-v_10245));Val y_10247=add(idx(q_10241,1),nv((((-0.38)-num(idx(q_10241,1)))*v_10245)));double z_10248=((0.95+(std::sin((v_10245*3.141592653589793))*0.55))-(v_10245*0.2));P_c(pick(9343,5,i_10240),0.6,0.1);if((i_10240==0)){P_sph(x_10246,num(y_10247),z_10248,0.09);}else {{int32_t k_10249=0;for(;(k_10249<6);({(k_10249++);})){P_sph((x_10246+(std::sin((double(k_10249)*2.1))*0.07)),num(add(y_10247,nv((std::cos((double(k_10249)*2.1))*0.07)))),(z_10248+(std::sin((double(k_10249)*5.0))*0.06)),((i_10240==2)?0.05:0.032));}}}}}}}if((won_10226&&(win_10225>0.75))){double k_10250=jmin(1.0,((win_10225-0.75)*4.0));double s_10251=(k_10250*(1.0+(std::sin((jmin(1.0,((win_10225-0.75)*3.0))*3.141592653589793))*0.18)));P_push();P_at(0.0,0.62,0.47);P_sc(s_10251);P_c(cor(0xffffff),0.8);P_cyl(0.0,0.0,0.0,0.4,0.52,0.05,0.02);P_at(0.0,0.0,0.3);P_sc(1.35);draw_1676(T[1208].v(),t_10224);P_pop();{int32_t j_10252=0;for(;(j_10252<3);({(j_10252++);})){double v_10253=mod(((num(t_10224)*0.5)+(double(j_10252)/3.0)),1.0);P_spr(2.0,(double((j_10252-1))*0.16),0.62,(1.05+(v_10253*0.7)),(0.1+(v_10253*0.14)),NN,cor(0xffffff),((0.3*std::sin((v_10253*3.141592653589793)))*k_10250));}}}return U;}
static Val W_cookSet_10220(Fn*,const Val* a,int n){return cookSet_10220((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_cookSet_10220=fixo(W_cookSet_10220);
Val cook_10254(){return obj(KS546,{T[1209].v(),nv(5.0),INGC_10114,INGN_10113,fnv(&F_f_10255),fnv(&F_cookSet_10220),objc(KS547,9348,9)});}
static Val W_cook_10254(Fn*,const Val* a,int n){return cook_10254();}
Fn F_cook_10254=fixo(W_cook_10254);
Val frogAt_10258(Val i_10259){return arr({nv(((num(i_10259)-1.5)*0.92)),(tru(mod(num(i_10259),2.0))?nv(0.18):nv((-0.06)))});}
Val frogSet_10260(Val g_10262,Val st_10263){Val t_10264=get(g_10262,&T[49],HH[40]);P_c(cor(0x3f8f8a),0.95);P_cyl(0.0,0.0,(-0.16),2.02,2.02,0.1,0.05);P_c(cor(0x63b8a8),0.95,0.05);P_tor(0.0,0.0,(-0.07),1.97,0.05);{int32_t k_10265=0;for(;(k_10265<5);({(k_10265++);})){double u_10266=mod(((num(t_10264)*0.25)+(double(k_10265)*0.2)),1.0);P_spr(3.0,(std::sin((double(k_10265)*2.4))*1.3),(std::cos((double(k_10265)*1.7))*0.8),(-0.05),(0.1+(u_10266*0.7)),(0.06+(u_10266*0.42)),cor(0xffffff),((1.0-u_10266)*0.35),objc(KS300,9357,1));}}{int32_t i_10267=0;for(;(i_10267<4);({(i_10267++);})){Val q_10268=frogAt_10258(iv(i_10267));double l_10269=(num(t_10264)-num(idx(get(st_10263,&T[674],HH[41]),i_10267)));double a_10270=((l_10269<0.5)?(1.0-(l_10269/0.5)):0.0);double nx_10271=(eq(get(st_10263,&T[821],HH[42]),iv(i_10267))?(0.5+(0.5*std::sin((num(t_10264)*7.0)))):0.0);P_c(cor(0x5fae52),0.6);P_cyl(num(idx(q_10268,0)),num(idx(q_10268,1)),(-0.06),0.42,0.42,0.06,0.025);P_c(cor(0x7cc45f),0.6);P_tor(num(idx(q_10268,0)),num(idx(q_10268,1)),(-0.005),0.38,0.02);if((i_10267==3)){P_c(cor(0xffb3cf),0.5);P_push();P_at(num(add(idx(q_10268,0),nv(0.3))),(num(idx(q_10268,1))-0.12),0.0);P_sc(0.12);}if((i_10267==3)){{int32_t k_10272=0;for(;(k_10272<6);({(k_10272++);})){P_push();P_rz((double(k_10272)*1.047));P_ry((-0.6));P_geo(T[58].v(),0.0,0.0,0.0,1.0,1.0,0.2);P_pop();}}P_c(cor(0xffd23f),0.5);P_sph(0.0,0.0,0.2,0.35);P_pop();}P_push();P_at(num(idx(q_10268,0)),num(idx(q_10268,1)),(0.0+((a_10270>0.0)?(std::sin((a_10270*3.141592653589793))*0.1):0.0)));P_rz((1.5707963267948966+((1.5-double(i_10267))*0.12)));P_sc((num(idx(FRS_10121,i_10267))*2.35));frog_8379(obj(KS548,{nv((double(i_10267)*1.7)),nv(a_10270),idx(FRC_10120,i_10267),nv(0.0)}),obj(KS309,{t_10264,nv(0.016),NIL}),objc(KS396,6290,1));P_pop();if((a_10270>0.0)){P_glow(num(idx(q_10268,0)),num(add(idx(q_10268,1),nv(0.2))),0.42,0.75,idx(FRC_10120,i_10267),(a_10270*0.55));double u_10273=(1.0-a_10270);P_push();P_at(num(add(idx(q_10268,0),nv((std::sin((u_10273*6.0))*0.1)))),num(idx(q_10268,1)),(0.75+(u_10273*0.9)));P_sc((1.6*(1.0-(u_10273*0.4))));P_c(idx(FRC_10120,i_10267),0.8,0.3);P_sph((-0.05),0.0,0.0,0.075,0.05,0.058);P_cap(0.02,0.0,0.01,0.02,0.0,0.27,0.017);P_cap(0.02,0.0,0.27,0.13,0.0,0.2,0.024,0.014);P_pop();}if(tru(nx_10271)){P_glow(num(idx(q_10268,0)),num(add(idx(q_10268,1),nv(0.2))),0.4,0.65,cor(0xfff3b0),(0.3+(0.3*nx_10271)));}}}{for(int32_t t2045_=0;t2045_<4;t2045_++){double x_10274=(CT305[t2045_]);double y_10275=(CT306[t2045_]);double h_10276=(CT307[t2045_]);{P_c(cor(0x6fae4a),0.4);P_cap(x_10274,y_10275,(-0.05),(x_10274+(std::sin(num(add(t_10264,nv(x_10274))))*0.05)),y_10275,h_10276,0.035,0.02);P_c(cor(0x8a5a34),0.4);P_cap((x_10274+(std::sin(num(add(t_10264,nv(x_10274))))*0.05)),y_10275,h_10276,(x_10274+(std::sin(num(add(t_10264,nv(x_10274))))*0.06)),y_10275,(h_10276+0.3),0.07);}}}return U;}
static Val W_frogSet_10260(Fn*,const Val* a,int n){return frogSet_10260((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_frogSet_10260=fixo(W_frogSet_10260);
Val frogs_10277(){return obj(KS542,{T[1210].v(),nv(4.0),FRC_10120,fnv(&F_f_10278),fnv(&F_frogSet_10260),objc(KS547,9358,9)});}
static Val W_frogs_10277(Fn*,const Val* a,int n){return frogs_10277();}
Fn F_frogs_10277=fixo(W_frogs_10277);
Val cartDraw_10281(Val e_10283,Val g_10284){Val d_10285=({Val t2046_=get(e_10283,&T[695],HH[43]);tru(t2046_)?t2046_:arrc(241,2);});double y_10286=std::atan2(num(idx(d_10285,1)),num(idx(d_10285,0)));if(nil(get(e_10283,&T[1211],HH[44]))){set(e_10283,&T[1211],HH[45],nv(y_10286));}double dy_10287=std::atan2(std::sin((y_10286-num(get(e_10283,&T[1211],HH[46])))),std::cos((y_10286-num(get(e_10283,&T[1211],HH[47])))));if((std::fabs(dy_10287)>2.0)){set(e_10283,&T[1211],HH[48],nv(y_10286));}else {({Val t2047_=e_10283;set(t2047_,&T[1211],HH[51],add(get(t2047_,&T[1211],HH[49]),nv((dy_10287*jmin(1.0,(({Val t2049_=get(g_10284,&T[714],HH[50]);tru(t2049_)?num(t2049_):0.016;})*9.0))))));});}P_push();P_rz(num(get(e_10283,&T[1211],HH[52])));P_at(0.0,0.0,(0.03+(tru(get(e_10283,&T[807],HH[53]))?((std::sin((num(get(g_10284,&T[49],HH[54]))*21.0))*0.005)*({Val t2050_=get(e_10283,&T[709],HH[55]);tru(t2050_)?num(t2050_):0.0;})):0.0)));cart_2723(cor(0xc4643f),({Val t2051_=get(e_10283,&T[422],HH[56]);tru(t2051_)?t2051_:nv(0.0);}));double pa_10288=(tru(get(e_10283,&T[807],HH[57]))?(std::sin((num(get(g_10284,&T[49],HH[58]))*9.0))*0.4):0.16);P_c(cor(0x5a5e6a),0.7);P_cap(0.14,0.0,0.5,0.14,0.0,0.88,0.03);P_push();P_at(0.14,0.0,0.88);P_ry(pa_10288);P_c(cor(0xaeb8c4),0.9);P_cap((-0.3),0.0,0.0,0.3,0.0,0.0,0.024);P_c(cor(0xe8453c),0.6);P_cap((-0.3),(-0.12),0.0,(-0.3),0.12,0.0,0.03);P_cap(0.3,(-0.12),0.0,0.3,0.12,0.0,0.03);P_pop();if(tru(get(e_10283,&T[807],HH[59]))){Val m_10289=M_10128();set(RID_10125,&T[1100],HH[61],get(m_10289,&T[1100],HH[60]));set(RID_10125,&T[1013],HH[63],get(m_10289,&T[1013],HH[62]));set(RID_10125,&T[1009],HH[65],get(m_10289,&T[1009],HH[64]));set(RID_10125,&T[969],HH[67],get(m_10289,&T[969],HH[66]));set(RID_10125,&T[354],HH[69],get(m_10289,&T[354],HH[68]));P_push();P_at((-0.24),0.0,0.5);draw_8108(RID_10125,g_10284,objc(KS396,6290,1));P_pop();}if((tru(get(e_10283,&T[1212],HH[70]))&&((num(get(g_10284,&T[49],HH[71]))-num(get(e_10283,&T[1212],HH[72])))<0.4))){{int32_t k_10290=0;for(;(k_10290<8);({(k_10290++);})){P_c(cor(0xffd23f),0.6,0.9);({double t2052_=(0.4+(j_random()*0.2));double t2053_=((j_random()-0.5)*0.6);P_sph(t2052_,t2053_,(j_random()*0.4),0.02);});}}}P_pop();return U;}
static Val W_cartDraw_10281(Fn*,const Val* a,int n){return cartDraw_10281((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_cartDraw_10281=fixo(W_cartDraw_10281);
Val BOX3_10291(Val g_10293,Val st_10294){return boxSet_10182(g_10293,st_10294);}

void init_minis3(){
AUDIO_51=obj(KS536,{obj(KS537,{arrc(9265,5),arrc(9270,6)})});

















CHC_10101=arrc(6381,5);

SYM_10102=arrc(9276,5);

SEQ_10103=get(get(AUDIO_51,&T[1199],HH[0]),&T[1200],HH[1]);





CH_10106=h_map(CHC_10101,[&](Val a0_,int32_t a1_,Val a2_)->Val{return objc(KS322,6763,3);});









INGN_10113=arrc(9281,5);

INGC_10114=arrc(9286,5);




CK_10117=obj(KS538,{objc(KS539,9291,4),objc(KS539,9295,4)});



FRC_10120=arrc(9299,4);

FRS_10121=arrc(9303,4);





RID_10125=objc(KS540,9307,4);






}
