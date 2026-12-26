// made by nativo/conversor from html/fonte/ch2minis3.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[16];
Val DC_10598=U;static Raiz R_DC_10598(&DC_10598);
Val DPOS_10599=U;static Raiz R_DPOS_10599(&DPOS_10599);
Val MOVES_10600=U;static Raiz R_MOVES_10600(&MOVES_10600);
Val DAN_10601=U;static Raiz R_DAN_10601(&DAN_10601);

static Val C_f_10641(Fn* self,const Val* a,int n){Val i_10642=(n>0?a[0]:U);return arr({idx(idx(DPOS_10599,i_10642),0),idx(idx(DPOS_10599,i_10642),1),nv(0.0),nv(0.36)});}
static Fn F_f_10641=fixo(C_f_10641);

Val danceSet_10604(Val g_10606,Val st_10607){Val t_10608=get(g_10606,&T[54],HH[0]);Val i_10609=get(st_10607,&T[1221],HH[1]);double dt_10610=(nil(i_10609)?9.0:(num(t_10608)-num(idx(get(st_10607,&T[688],HH[2]),i_10609))));double k_10611=(jmax(0.0,jmin(1.0,(dt_10610/0.09)))*jmax(0.0,jmin(1.0,((0.62-dt_10610)/0.3))));bool won_10612=(num(get(st_10607,&T[374],HH[3]))>0.0);P_c(cor(0x1f1548),0.6);P_box(0.0,(-0.35),(-0.12),2.9,2.1,0.12,0.05);{int32_t a_10615=0;for(;(a_10615<4);({(a_10615++);})){{int32_t b_10616=0;for(;(b_10616<2);({(b_10616++);})){Val c_10617=idx(DC_10598,mod((double(a_10615)+(double(b_10616)*2.0)),4.0));double e_10618=(won_10612?(0.35+(0.5*jmax(0.0,std::sin((((num(t_10608)*9.0)+double(a_10615))+(double(b_10616)*2.0)))))):(0.12+(0.3*jmax(0.0,std::sin((((num(t_10608)*3.0)+(double(a_10615)*1.3))+double(b_10616)))))));P_c(j_mix(c_10617,cor(0x1f1548),0.35),0.7,e_10618);P_box(((-1.05)+(double(a_10615)*0.7)),((-0.82)+(double(b_10616)*0.7)),(-0.03),0.64,0.64,0.05,0.025);}}}}auto who_10613=[&](Val e_10620,double x_10621,bool act_10622)->Val{set(e_10620,&T[983],HH[4],(won_10612?T[1020].v():T[754].v()));double K_10623=(act_10622?k_10611:0.0);set(e_10620,&T[974],HH[5],(won_10612?T[1007].v():((K_10623>0.0)?T[1017].v():T[756].v())));set(e_10620,&T[1017],HH[6],idx(MOVES_10600,(tru(i_10609)?i_10609:nv(0.0))));set(e_10620,&T[1018],HH[7],nv(K_10623));P_push();P_at(x_10621,(-0.42),0.02);P_rz((1.5707963267948966+((act_10622&&isn(i_10609,3.0))?((jmin(1.0,(dt_10610/0.5))*6.283185307179586)*((dt_10610<0.62)?1.0:0.0)):0.0)));P_sc(1.18);draw_8405(e_10620,obj(KS312,{t_10608,get(g_10606,&T[728],HH[8]),NIL}),objc(KS399,6549,1));P_pop();return U;};bool lis_10614=(is(get(st_10607,&T[974],HH[9]),T[1001].v())||is(get(st_10607,&T[974],HH[10]),T[1002].v()));who_10613(get(DAN_10601,&T[723],HH[11]),(-0.62),(lis_10614||won_10612));who_10613(get(DAN_10601,&T[52],HH[12]),0.62,(!lis_10614||won_10612));P_push();P_at(0.0,(-0.9),2.18);P_c(cor(0x5a66a8),0.8);P_sph(0.0,0.0,0.0,0.25);{int32_t r_10624=0;for(;(r_10624<7);({(r_10624++);})){double b_10625=(double((r_10624-3))*0.42);double n_10626=jmax(4.0,jround((std::cos(b_10625)*13.0)));{int32_t q_10627=0;for(;(double(q_10627)<n_10626);({(q_10627++);})){double a_10628=((((double(q_10627)/n_10626)*6.283185307179586)+(num(t_10608)*0.7))+(double(r_10624)*0.3));double tw_10629=jmax(0.0,std::sin((((num(t_10608)*3.1)+(double(q_10627)*2.3))+(double(r_10624)*4.1))));bool hot_10630=(tw_10629>0.93);P_c((hot_10630?cor(0xffffff):pick(9669,4,mod((double(q_10627)+(double(r_10624)*2.0)),4.0))),0.95,(hot_10630?0.8:0.06));P_push();P_rz(a_10628);P_ry((-b_10625));P_box(0.248,0.0,(-0.045),0.022,0.098,0.09,0.008);P_pop();}}}}P_c(cor(0x8a8f9a),0.6);P_cap(0.0,0.0,0.25,0.0,0.0,1.6,0.012);P_pop();P_glow(0.0,(-0.7),2.18,0.55,cor(0xc8d2ff),0.16);h_forEach(DPOS_10599,[&](Val a0_,int32_t a1_,Val a2_)->void{Val q_10632=a0_;int32_t j_10633=a1_;double l_10634=jmax(0.0,(1.0-((num(t_10608)-num(idx(get(st_10607,&T[688],HH[13]),j_10633)))/0.45)));double nx_10635=(eq(get(st_10607,&T[835],HH[14]),iv(j_10633))?(0.5+(0.5*std::sin((num(t_10608)*7.0)))):0.0);P_push();P_at(num(idx(q_10632,0)),num(idx(q_10632,1)),((-0.02)-(l_10634*0.05)));P_c(cor(0x3d2d80),0.6);P_cyl(0.0,0.0,(-0.08),0.34,0.32,0.1,0.03);P_c(idx(DC_10598,j_10633),0.85,((0.2+(l_10634*0.6))+(nx_10635*0.35)));P_cyl(0.0,0.0,(-0.01),0.29,0.29,0.07,0.03);P_c(cor(0xfffdf8),0.6,(0.3+(l_10634*0.4)));if((j_10633==3)){Val c_10636=NIL;{int32_t z_10637=0;for(;(z_10637<=9);({(z_10637++);})){double a_10638=((-0.4)+(double(z_10637)*0.55));Val d_10639=arr({nv((std::cos(a_10638)*0.13)),nv((std::sin(a_10638)*0.13)),nv(0.075)});if(tru(c_10636)){({Buf t2121_;t2121_.all(c_10636);t2121_.all(d_10639);t2121_.one(nv(0.022));P_cap(t2121_.n(0),t2121_.n(1),t2121_.n(2),t2121_.n(3),t2121_.n(4),t2121_.n(5),t2121_.n(6),t2121_.n(7));});}(c_10636=d_10639);}}P_push();P_at(num(idx(c_10636,0)),num(idx(c_10636,1)),0.06);P_rz(4.75);P_geo(T[64].v(),0.0,0.0,0.0,0.065,0.065,0.03);P_pop();}else {P_push();P_at(0.0,0.0,0.055);P_rz(pickn(9673,3,j_10633));P_geo(T[64].v(),0.0,0.05,0.0,0.12,0.11,0.03);P_box(0.0,(-0.07),0.0,0.07,0.17,0.03,0.01);P_pop();}P_pop();if((l_10634>0.0)){P_glow(num(idx(q_10632,0)),num(add(idx(q_10632,1),nv(0.05))),0.2,0.6,idx(DC_10598,j_10633),(l_10634*0.85));}if(tru(nx_10635)){P_glow(num(idx(q_10632,0)),num(add(idx(q_10632,1),nv(0.05))),0.2,0.5,cor(0xfff3b0),(0.3+(0.3*nx_10635)));}});return U;}
static Val W_danceSet_10604(Fn*,const Val* a,int n){return danceSet_10604((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_danceSet_10604=fixo(W_danceSet_10604);
Val dance_10640(){return obj(KS549,{T[1007].v(),nv(4.0),DC_10598,arrc(9676,4),fnv(&F_f_10641),fnv(&F_danceSet_10604),objc(KS550,9680,9)});}
static Val W_dance_10640(Fn*,const Val* a,int n){return dance_10640();}
Fn F_dance_10640=fixo(W_dance_10640);

void init_ch2minis3(){










DC_10598=arrc(9633,4);

DPOS_10599=arr({arrc(9637,2),arrc(9639,2),arrc(9641,2),arrc(9643,2)});

MOVES_10600=arr({obj(KS553,{arr({arrc(9645,3),arrc(9648,3)}),nv((-0.3)),nv(0.25),arr({arrc(9651,3),arrc(8303,3)})}),obj(KS554,{arr({arrc(9654,3),arrc(9654,3)}),nv((-0.25)),nv(0.16),arr({arrc(9657,3),arrc(9657,3)})}),obj(KS553,{arr({arrc(9648,3),arrc(9645,3)}),nv(0.3),nv((-0.25)),arr({arrc(8303,3),arrc(9651,3)})}),obj(KS555,{arr({arrc(9660,3),arrc(9660,3)}),nv(0.05),nv(1.0)})});

DAN_10601=obj(KS556,{objc(KS557,9663,3),objc(KS557,9666,3)});





}
