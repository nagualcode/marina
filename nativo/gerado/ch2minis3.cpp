// made by nativo/conversor from html/fonte/ch2minis3.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[16];
Val DC_10590=U;static Raiz R_DC_10590(&DC_10590);
Val DPOS_10591=U;static Raiz R_DPOS_10591(&DPOS_10591);
Val MOVES_10592=U;static Raiz R_MOVES_10592(&MOVES_10592);
Val DAN_10593=U;static Raiz R_DAN_10593(&DAN_10593);

static Val C_f_10633(Fn* self,const Val* a,int n){Val i_10634=(n>0?a[0]:U);return arr({idx(idx(DPOS_10591,i_10634),0),idx(idx(DPOS_10591,i_10634),1),nv(0.0),nv(0.36)});}
static Fn F_f_10633=fixo(C_f_10633);

Val danceSet_10596(Val g_10598,Val st_10599){Val t_10600=get(g_10598,&T[54],HH[0]);Val i_10601=get(st_10599,&T[1217],HH[1]);double dt_10602=(nil(i_10601)?9.0:(num(t_10600)-num(idx(get(st_10599,&T[684],HH[2]),i_10601))));double k_10603=(jmax(0.0,jmin(1.0,(dt_10602/0.09)))*jmax(0.0,jmin(1.0,((0.62-dt_10602)/0.3))));bool won_10604=(num(get(st_10599,&T[370],HH[3]))>0.0);P_c(cor(0x1f1548),0.6);P_box(0.0,(-0.35),(-0.12),2.9,2.1,0.12,0.05);{int32_t a_10607=0;for(;(a_10607<4);({(a_10607++);})){{int32_t b_10608=0;for(;(b_10608<2);({(b_10608++);})){Val c_10609=idx(DC_10590,mod((double(a_10607)+(double(b_10608)*2.0)),4.0));double e_10610=(won_10604?(0.35+(0.5*jmax(0.0,std::sin((((num(t_10600)*9.0)+double(a_10607))+(double(b_10608)*2.0)))))):(0.12+(0.3*jmax(0.0,std::sin((((num(t_10600)*3.0)+(double(a_10607)*1.3))+double(b_10608)))))));P_c(j_mix(c_10609,cor(0x1f1548),0.35),0.7,e_10610);P_box(((-1.05)+(double(a_10607)*0.7)),((-0.82)+(double(b_10608)*0.7)),(-0.03),0.64,0.64,0.05,0.025);}}}}auto who_10605=[&](Val e_10612,double x_10613,bool act_10614)->Val{set(e_10612,&T[979],HH[4],(won_10604?T[1016].v():T[750].v()));double K_10615=(act_10614?k_10603:0.0);set(e_10612,&T[970],HH[5],(won_10604?T[1003].v():((K_10615>0.0)?T[1013].v():T[752].v())));set(e_10612,&T[1013],HH[6],idx(MOVES_10592,(tru(i_10601)?i_10601:nv(0.0))));set(e_10612,&T[1014],HH[7],nv(K_10615));P_push();P_at(x_10613,(-0.42),0.02);P_rz((1.5707963267948966+((act_10614&&isn(i_10601,3.0))?((jmin(1.0,(dt_10602/0.5))*6.283185307179586)*((dt_10602<0.62)?1.0:0.0)):0.0)));P_sc(1.18);draw_8397(e_10612,obj(KS312,{t_10600,get(g_10598,&T[724],HH[8]),NIL}),objc(KS399,6530,1));P_pop();return U;};bool lis_10606=(is(get(st_10599,&T[970],HH[9]),T[997].v())||is(get(st_10599,&T[970],HH[10]),T[998].v()));who_10605(get(DAN_10593,&T[719],HH[11]),(-0.62),(lis_10606||won_10604));who_10605(get(DAN_10593,&T[52],HH[12]),0.62,(!lis_10606||won_10604));P_push();P_at(0.0,(-0.9),2.18);P_c(cor(0x5a66a8),0.8);P_sph(0.0,0.0,0.0,0.25);{int32_t r_10616=0;for(;(r_10616<7);({(r_10616++);})){double b_10617=(double((r_10616-3))*0.42);double n_10618=jmax(4.0,jround((std::cos(b_10617)*13.0)));{int32_t q_10619=0;for(;(double(q_10619)<n_10618);({(q_10619++);})){double a_10620=((((double(q_10619)/n_10618)*6.283185307179586)+(num(t_10600)*0.7))+(double(r_10616)*0.3));double tw_10621=jmax(0.0,std::sin((((num(t_10600)*3.1)+(double(q_10619)*2.3))+(double(r_10616)*4.1))));bool hot_10622=(tw_10621>0.93);P_c((hot_10622?cor(0xffffff):pick(9650,4,mod((double(q_10619)+(double(r_10616)*2.0)),4.0))),0.95,(hot_10622?0.8:0.06));P_push();P_rz(a_10620);P_ry((-b_10617));P_box(0.248,0.0,(-0.045),0.022,0.098,0.09,0.008);P_pop();}}}}P_c(cor(0x8a8f9a),0.6);P_cap(0.0,0.0,0.25,0.0,0.0,1.6,0.012);P_pop();P_glow(0.0,(-0.7),2.18,0.55,cor(0xc8d2ff),0.16);h_forEach(DPOS_10591,[&](Val a0_,int32_t a1_,Val a2_)->void{Val q_10624=a0_;int32_t j_10625=a1_;double l_10626=jmax(0.0,(1.0-((num(t_10600)-num(idx(get(st_10599,&T[684],HH[13]),j_10625)))/0.45)));double nx_10627=(eq(get(st_10599,&T[831],HH[14]),iv(j_10625))?(0.5+(0.5*std::sin((num(t_10600)*7.0)))):0.0);P_push();P_at(num(idx(q_10624,0)),num(idx(q_10624,1)),((-0.02)-(l_10626*0.05)));P_c(cor(0x3d2d80),0.6);P_cyl(0.0,0.0,(-0.08),0.34,0.32,0.1,0.03);P_c(idx(DC_10590,j_10625),0.85,((0.2+(l_10626*0.6))+(nx_10627*0.35)));P_cyl(0.0,0.0,(-0.01),0.29,0.29,0.07,0.03);P_c(cor(0xfffdf8),0.6,(0.3+(l_10626*0.4)));if((j_10625==3)){Val c_10628=NIL;{int32_t z_10629=0;for(;(z_10629<=9);({(z_10629++);})){double a_10630=((-0.4)+(double(z_10629)*0.55));Val d_10631=arr({nv((std::cos(a_10630)*0.13)),nv((std::sin(a_10630)*0.13)),nv(0.075)});if(tru(c_10628)){({Buf t2120_;t2120_.all(c_10628);t2120_.all(d_10631);t2120_.one(nv(0.022));P_cap(t2120_.n(0),t2120_.n(1),t2120_.n(2),t2120_.n(3),t2120_.n(4),t2120_.n(5),t2120_.n(6),t2120_.n(7));});}(c_10628=d_10631);}}P_push();P_at(num(idx(c_10628,0)),num(idx(c_10628,1)),0.06);P_rz(4.75);P_geo(T[64].v(),0.0,0.0,0.0,0.065,0.065,0.03);P_pop();}else {P_push();P_at(0.0,0.0,0.055);P_rz(pickn(9654,3,j_10625));P_geo(T[64].v(),0.0,0.05,0.0,0.12,0.11,0.03);P_box(0.0,(-0.07),0.0,0.07,0.17,0.03,0.01);P_pop();}P_pop();if((l_10626>0.0)){P_glow(num(idx(q_10624,0)),num(add(idx(q_10624,1),nv(0.05))),0.2,0.6,idx(DC_10590,j_10625),(l_10626*0.85));}if(tru(nx_10627)){P_glow(num(idx(q_10624,0)),num(add(idx(q_10624,1),nv(0.05))),0.2,0.5,cor(0xfff3b0),(0.3+(0.3*nx_10627)));}});return U;}
static Val W_danceSet_10596(Fn*,const Val* a,int n){return danceSet_10596((n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_danceSet_10596=fixo(W_danceSet_10596);
Val dance_10632(){return obj(KS549,{T[1003].v(),nv(4.0),DC_10590,arrc(9657,4),fnv(&F_f_10633),fnv(&F_danceSet_10596),objc(KS550,9661,9)});}
static Val W_dance_10632(Fn*,const Val* a,int n){return dance_10632();}
Fn F_dance_10632=fixo(W_dance_10632);

void init_ch2minis3(){










DC_10590=arrc(9614,4);

DPOS_10591=arr({arrc(9618,2),arrc(9620,2),arrc(9622,2),arrc(9624,2)});

MOVES_10592=arr({obj(KS553,{arr({arrc(9626,3),arrc(9629,3)}),nv((-0.3)),nv(0.25),arr({arrc(9632,3),arrc(8284,3)})}),obj(KS554,{arr({arrc(9635,3),arrc(9635,3)}),nv((-0.25)),nv(0.16),arr({arrc(9638,3),arrc(9638,3)})}),obj(KS553,{arr({arrc(9629,3),arrc(9626,3)}),nv(0.3),nv((-0.25)),arr({arrc(8284,3),arrc(9632,3)})}),obj(KS555,{arr({arrc(9641,3),arrc(9641,3)}),nv(0.05),nv(1.0)})});

DAN_10593=obj(KS556,{objc(KS557,9644,3),objc(KS557,9647,3)});





}
