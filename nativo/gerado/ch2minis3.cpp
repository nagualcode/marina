// made by nativo/conversor from html/fonte/ch2minis3.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[16];
Val DC_10301=U;static Raiz R_DC_10301(&DC_10301);
Val DPOS_10302=U;static Raiz R_DPOS_10302(&DPOS_10302);
Val MOVES_10303=U;static Raiz R_MOVES_10303(&MOVES_10303);
Val DAN_10304=U;static Raiz R_DAN_10304(&DAN_10304);

static Val C_f_10344(Fn* self,const Val* a,int n){Val i_10345=(n>0?a[0]:U);return arr({idx(idx(DPOS_10302,i_10345),0),idx(idx(DPOS_10302,i_10345),1),nv(0.0),nv(0.36)});}
static Fn F_f_10344=fixo(C_f_10344);

Val danceSet_10307(Val g_10309,Val st_10310){Val t_10311=get(g_10309,&T[49],HH[0]);Val i_10312=get(st_10310,&T[1207],HH[1]);double dt_10313=(nil(i_10312)?9.0:(num(t_10311)-num(idx(get(st_10310,&T[674],HH[2]),i_10312))));double k_10314=(jmax(0.0,jmin(1.0,(dt_10313/0.09)))*jmax(0.0,jmin(1.0,((0.62-dt_10313)/0.3))));bool won_10315=(num(get(st_10310,&T[360],HH[3]))>0.0);P_c(cor(0x1f1548),0.6);P_box(0.0,(-0.35),(-0.12),2.9,2.1,0.12,0.05);{int32_t a_10318=0;for(;(a_10318<4);({(a_10318++);})){{int32_t b_10319=0;for(;(b_10319<2);({(b_10319++);})){Val c_10320=idx(DC_10301,mod((double(a_10318)+(double(b_10319)*2.0)),4.0));double e_10321=(won_10315?(0.35+(0.5*jmax(0.0,std::sin((((num(t_10311)*9.0)+double(a_10318))+(double(b_10319)*2.0)))))):(0.12+(0.3*jmax(0.0,std::sin((((num(t_10311)*3.0)+(double(a_10318)*1.3))+double(b_10319)))))));P_c(j_mix(c_10320,cor(0x1f1548),0.35),0.7,e_10321);P_box(((-1.05)+(double(a_10318)*0.7)),((-0.82)+(double(b_10319)*0.7)),(-0.03),0.64,0.64,0.05,0.025);}}}}auto who_10316=[&](Val e_10323,double x_10324,bool act_10325)->Val{set(e_10323,&T[969],HH[4],(won_10315?T[1006].v():T[740].v()));double K_10326=(act_10325?k_10314:0.0);set(e_10323,&T[960],HH[5],(won_10315?T[993].v():((K_10326>0.0)?T[1003].v():T[742].v())));set(e_10323,&T[1003],HH[6],idx(MOVES_10303,(tru(i_10312)?i_10312:nv(0.0))));set(e_10323,&T[1004],HH[7],nv(K_10326));P_push();P_at(x_10324,(-0.42),0.02);P_rz((1.5707963267948966+((act_10325&&isn(i_10312,3.0))?((jmin(1.0,(dt_10313/0.5))*6.283185307179586)*((dt_10313<0.62)?1.0:0.0)):0.0)));P_sc(1.18);draw_8108(e_10323,obj(KS309,{t_10311,get(g_10309,&T[714],HH[8]),NIL}),objc(KS396,6290,1));P_pop();return U;};bool lis_10317=(is(get(st_10310,&T[960],HH[9]),T[987].v())||is(get(st_10310,&T[960],HH[10]),T[988].v()));who_10316(get(DAN_10304,&T[709],HH[11]),(-0.62),(lis_10317||won_10315));who_10316(get(DAN_10304,&T[47],HH[12]),0.62,(!lis_10317||won_10315));P_push();P_at(0.0,(-0.9),2.18);P_c(cor(0x5a66a8),0.8);P_sph(0.0,0.0,0.0,0.25);{int32_t r_10327=0;for(;(r_10327<7);({(r_10327++);})){double b_10328=(double((r_10327-3))*0.42);double n_10329=jmax(4.0,jround((std::cos(b_10328)*13.0)));{int32_t q_10330=0;for(;(double(q_10330)<n_10329);({(q_10330++);})){double a_10331=((((double(q_10330)/n_10329)*6.283185307179586)+(num(t_10311)*0.7))+(double(r_10327)*0.3));double tw_10332=jmax(0.0,std::sin((((num(t_10311)*3.1)+(double(q_10330)*2.3))+(double(r_10327)*4.1))));bool hot_10333=(tw_10332>0.93);P_c((hot_10333?cor(0xffffff):pick(9403,4,mod((double(q_10330)+(double(r_10327)*2.0)),4.0))),0.95,(hot_10333?0.8:0.06));P_push();P_rz(a_10331);P_ry((-b_10328));P_box(0.248,0.0,(-0.045),0.022,0.098,0.09,0.008);P_pop();}}}}P_c(cor(0x8a8f9a),0.6);P_cap(0.0,0.0,0.25,0.0,0.0,1.6,0.012);P_pop();P_glow(0.0,(-0.7),2.18,0.55,cor(0xc8d2ff),0.16);h_forEach(DPOS_10302,[&](Val a0_,int32_t a1_,Val a2_)->void{Val q_10335=a0_;int32_t j_10336=a1_;double l_10337=jmax(0.0,(1.0-((num(t_10311)-num(idx(get(st_10310,&T[674],HH[13]),j_10336)))/0.45)));double nx_10338=(eq(get(st_10310,&T[821],HH[14]),iv(j_10336))?(0.5+(0.5*std::sin((num(t_10311)*7.0)))):0.0);P_push();P_at(num(idx(q_10335,0)),num(idx(q_10335,1)),((-0.02)-(l_10337*0.05)));P_c(cor(0x3d2d80),0.6);P_cyl(0.0,0.0,(-0.08),0.34,0.32,0.1,0.03);P_c(idx(DC_10301,j_10336),0.85,((0.2+(l_10337*0.6))+(nx_10338*0.35)));P_cyl(0.0,0.0,(-0.01),0.29,0.29,0.07,0.03);P_c(cor(0xfffdf8),0.6,(0.3+(l_10337*0.4)));if((j_10336==3)){Val c_10339=NIL;{int32_t z_10340=0;for(;(z_10340<=9);({(z_10340++);})){double a_10341=((-0.4)+(double(z_10340)*0.55));Val d_10342=arr({nv((std::cos(a_10341)*0.13)),nv((std::sin(a_10341)*0.13)),nv(0.075)});if(tru(c_10339)){({Buf t2055_;t2055_.all(c_10339);t2055_.all(d_10342);t2055_.one(nv(0.022));P_cap(t2055_.n(0),t2055_.n(1),t2055_.n(2),t2055_.n(3),t2055_.n(4),t2055_.n(5),t2055_.n(6),t2055_.n(7));});}(c_10339=d_10342);}}P_push();P_at(num(idx(c_10339,0)),num(idx(c_10339,1)),0.06);P_rz(4.75);P_geo(T[59].v(),0.0,0.0,0.0,0.065,0.065,0.03);P_pop();}else {P_push();P_at(0.0,0.0,0.055);P_rz(pickn(9407,3,j_10336));P_geo(T[59].v(),0.0,0.05,0.0,0.12,0.11,0.03);P_box(0.0,(-0.07),0.0,0.07,0.17,0.03,0.01);P_pop();}P_pop();if((l_10337>0.0)){P_glow(num(idx(q_10335,0)),num(add(idx(q_10335,1),nv(0.05))),0.2,0.6,idx(DC_10301,j_10336),(l_10337*0.85));}if(tru(nx_10338)){P_glow(num(idx(q_10335,0)),num(add(idx(q_10335,1),nv(0.05))),0.2,0.5,cor(0xfff3b0),(0.3+(0.3*nx_10338)));}});return U;}
static Val W_danceSet_10307(Fn*,const Val* a,int n){return danceSet_10307((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_danceSet_10307=fixo(W_danceSet_10307);
Val dance_10343(){return obj(KS546,{T[993].v(),nv(4.0),DC_10301,arrc(9410,4),fnv(&F_f_10344),fnv(&F_danceSet_10307),objc(KS547,9414,9)});}
static Val W_dance_10343(Fn*,const Val* a,int n){return dance_10343();}
Fn F_dance_10343=fixo(W_dance_10343);

void init_ch2minis3(){










DC_10301=arrc(9367,4);

DPOS_10302=arr({arrc(9371,2),arrc(9373,2),arrc(9375,2),arrc(9377,2)});

MOVES_10303=arr({obj(KS550,{arr({arrc(9379,3),arrc(9382,3)}),nv((-0.3)),nv(0.25),arr({arrc(9385,3),arrc(8037,3)})}),obj(KS551,{arr({arrc(9388,3),arrc(9388,3)}),nv((-0.25)),nv(0.16),arr({arrc(9391,3),arrc(9391,3)})}),obj(KS550,{arr({arrc(9382,3),arrc(9379,3)}),nv(0.3),nv((-0.25)),arr({arrc(8037,3),arrc(9385,3)})}),obj(KS552,{arr({arrc(9394,3),arrc(9394,3)}),nv(0.05),nv(1.0)})});

DAN_10304=obj(KS553,{objc(KS554,9397,3),objc(KS554,9400,3)});





}
