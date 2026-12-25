// made by nativo/conversor from html/fonte/mould3.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[1];
Val L_718=U;static Raiz R_L_718(&L_718);
Val P_721=U;static Raiz R_P_721(&P_721);
Val N_722=U;static Raiz R_N_722(&N_722);
Val I_723=U;static Raiz R_I_723(&I_723);

static Val C_f_637(Fn* self,const Val* a,int n){int32_t a_635=i32(num(self->c[0]));double b_636=num(self->c[1]);Val t_638=(n>0?a[0]:U);Val i_639=(n>1?a[1]:U);double r_640=(tru(mod(num(i_639),2.0))?b_636:double(a_635));return arr({nv((std::cos(num(add(t_638,nv(1.5707963267948966))))*r_640)),nv((std::sin(num(add(t_638,nv(1.5707963267948966))))*r_640))});}
static Val C_f_707(Fn* self,const Val* a,int n){Val t_708=(n>0?a[0]:U);double c_709=std::cos(num(t_708));double s_710=std::sin(num(t_708));double k_711=(1.0/std::pow((std::pow(std::fabs(c_709),5.0)+std::pow(std::fabs(s_710),5.0)),0.2));return arr({nv(((c_709*k_711)*0.5)),nv(((s_710*k_711)*0.5))});}
static Fn F_f_707=fixo(C_f_707);
static Val C_f_701(Fn* self,const Val* a,int n){Val t_702=(n>0?a[0]:U);return arr({nv(std::cos(num(t_702))),nv(std::sin(num(t_702)))});}
static Fn F_f_701=fixo(C_f_701);
static Val C_f_684(Fn* self,const Val* a,int n){Val u_685=(n>0?a[0]:U);Val v_686=(n>1?a[1]:U);double a_687=((-2.12)+(4.24*num(u_685)));double ca_688=std::cos(a_687);double sa_689=std::sin(a_687);double ri_690=(((-0.42)*ca_688)+std::sqrt((0.7396-((0.1764*sa_689)*sa_689))));double w_691=jmax(0.006,((1.0-ri_690)/2.0));double c_692=((1.0+ri_690)/2.0);double h_693=(0.5*jmin(1.0,std::pow((w_691/0.28),0.6)));double f_694=(num(v_686)*6.283185307179586);double x_695=std::cos(f_694);double z_696=std::sin(f_694);double r_697=(c_692+(w_691*x_695));double nr_698=(x_695*h_693);double nz_699=(z_696*w_691);double l_700=({double t130_=hyp(nr_698,nz_699);tru(t130_)?t130_:1.0;});return arr({nv((ca_688*r_697)),nv((sa_689*r_697)),nv((0.5+(h_693*z_696))),nv(0.0),nv(((ca_688*nr_698)/l_700)),nv(((sa_689*nr_698)/l_700)),nv((nz_699/l_700))});}
static Fn F_f_684=fixo(C_f_684);
static Val C_f_669(Fn* self,const Val* a,int n){Val u_670=(n>0?a[0]:U);Val v_671=(n>1?a[1]:U);Val i_672=(n>2?a[2]:U);double a_674=((num(i_672)<2.0)?(num(i_672)*0.07):((num(i_672)>98.0)?(25.132741228718345-((100.0-num(i_672))*0.07)):(0.2+((24.732741228718346*(num(i_672)-2.0))/96.0))));double r_675=(0.2*std::sqrt(jmax(0.0,(1.0-std::pow((1.0-jmin(1.0,((num(i_672)<3.0)?pickn(351,3,i_672):((num(i_672)>97.0)?pickn(354,3,(num(i_672)-98.0)):1.0)))),2.0)))));double c_678=std::cos(a_674);double s_679=std::sin(a_674);double f_680=(num(v_671)*6.283185307179586);double m_681=std::cos(f_680);double k_682=std::sin(f_680);Val n_683=arr({nv(((c_678*m_681)+(((0.1472183223600032*s_679)/1.010778528876872)*k_682))),nv(((s_679*m_681)-(((0.1472183223600032*c_678)/1.010778528876872)*k_682))),nv((k_682/1.010778528876872))});return ({Val t129_=arr0();push(t129_,nv((c_678+(num(idx(n_683,0))*r_675))));push(t129_,nv((s_679+(num(idx(n_683,1))*r_675))));push(t129_,nv(((a_674*0.1472183223600032)+(num(idx(n_683,2))*r_675))));push(t129_,nv(0.0));spread(t129_,n_683);t129_;});}
static Fn F_f_669=fixo(C_f_669);
static Val C_f_661(Fn* self,const Val* a,int n){Val t_662=(n>0?a[0]:U);Val i_663=(n>1?a[1]:U);double r_664=((mod(num(i_663),5.0)<3.0)?1.0:0.76);return arr({nv((std::cos(num(t_662))*r_664)),nv((std::sin(num(t_662))*r_664))});}
static Fn F_f_661=fixo(C_f_661);

Val ring_627(double n_628,Val f_629){return h_map(({Val t128_=arr0();spread(t128_,arrn(n_628));t128_;}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val __631=a0_;int32_t i_632=a1_;return Go{f_629}({nv(((double(i_632)/n_628)*6.283185307179586)),iv(i_632)});});}
Val starP_633(int32_t n_634,int32_t a_635,double b_636){return ring_627((double(n_634)*2.0),clo(C_f_637,{iv(a_635),nv(b_636)}));}
Val f_642(Val t_643){return arr({nv((0.992*std::pow(std::sin(num(t_643)),3.0))),nv((0.062*((((13.0*std::cos(num(t_643)))-(5.0*std::cos((2.0*num(t_643)))))-(2.0*std::cos((3.0*num(t_643)))))-std::cos((4.0*num(t_643))))))});}
static Val W_f_642(Fn*,const Val* a,int n){return f_642((n>0?a[0]:U));}
Fn F_f_642=fixo(W_f_642);
Val f_645(Val t_646){return arr({nv(std::cos(num(t_646))),nv((((std::sin(num(t_646))*0.42)*(1.0-(0.35*std::cos(num(t_646)))))*(0.55+(0.45*std::fabs(std::sin(num(t_646)))))))});}
static Val W_f_645(Fn*,const Val* a,int n){return f_645((n>0?a[0]:U));}
Fn F_f_645=fixo(W_f_645);
Val f_648(Val t_649){return arr({nv((0.5+(0.5*std::cos(num(t_649))))),nv(((0.34*std::sin(num(t_649)))*(0.75+(0.35*std::cos(num(t_649))))))});}
static Val W_f_648(Fn*,const Val* a,int n){return f_648((n>0?a[0]:U));}
Fn F_f_648=fixo(W_f_648);
Val f_666(Val t_667){double s_668=std::sin((num(t_667)/2.0));return arr({nv(((std::sin(num(t_667))*0.62)*std::pow(s_668,0.9))),nv(((-std::cos(num(t_667)))*1.0))});}
static Val W_f_666(Fn*,const Val* a,int n){return f_666((n>0?a[0]:U));}
Fn F_f_666=fixo(W_f_666);

void init_mould3(){




puff_385(T[54].v(),starP_633(5,1,0.52),nv(1.0),nv(0.32),nv(3.0),objc(KS16,135,1));
puff_385(T[55].v(),starP_633(4,1,0.42),nv(1.0),nv(0.3),nv(3.0),objc(KS16,136,1));
{
({Val t113_=ring_627(28.0,fnv(&F_f_642));puff_385(T[56].v(),t113_,nv(1.0),nv(0.38),nv(4.0),obj(KS17,{ring_627(56.0,fnv(&F_f_642)),nv(0.1)}));});}
{
({Val t114_=ring_627(18.0,fnv(&F_f_645));puff_385(T[57].v(),t114_,nv(1.0),nv(0.35),nv(2.0),obj(KS14,{ring_627(40.0,fnv(&F_f_645))}));});}
{
({Val t115_=ring_627(16.0,fnv(&F_f_648));puff_385(T[58].v(),t115_,nv(1.0),nv(0.4),nv(3.0),obj(KS14,{ring_627(36.0,fnv(&F_f_648))}));});}
puff_385(T[59].v(),h_flatMap(arr({arrc(139,2),arrc(141,2),arrc(143,2)}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val p_651=a0_;int32_t i_652=a1_;Val a_653=a2_;Val q_654=idx(a_653,imod((i_652+1),3));Val o_655=idx(a_653,imod((i_652+2),3));auto m_656=[&](Val u_658,Val v_659,double t_660)->Val{return arr({add(idx(u_658,0),nv(((num(idx(v_659,0))-num(idx(u_658,0)))*t_660))),add(idx(u_658,1),nv(((num(idx(v_659,1))-num(idx(u_658,1)))*t_660)))});};return arr({m_656(p_651,o_655,0.16),m_656(p_651,arrc(137,2),0.1),m_656(p_651,q_654,0.16)});}),nv(1.0),nv(0.3),nv(2.0),U);
puff_385(T[60].v(),ring_627(40.0,fnv(&F_f_661)),nv(1.0),nv(0.12),nv(1.0),U);
{
({Val t116_=ring_627(24.0,fnv(&F_f_666));puff_385(T[61].v(),t116_,nv(1.0),nv(0.4),nv(3.0),obj(KS14,{ring_627(48.0,fnv(&F_f_666))}));});}
mesh_597(T[62].v(),nv(100.0),nv(8.0),fnv(&F_f_669));
mesh_597(T[63].v(),nv(26.0),nv(10.0),fnv(&F_f_684));
puff_385(T[64].v(),ring_627(6.0,fnv(&F_f_701)),nv(1.0),nv(0.3),nv(1.0),U);
puff_385(T[65].v(),({Val t117_=arr0();push(t117_,arrc(145,2));spread(t117_,h_map(({Val t118_=arr0();spread(t118_,arrn(13.0));t118_;}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val __704=a0_;int32_t i_705=a1_;double a_706=(3.141592653589793-((3.141592653589793*double(i_705))/12.0));return arr({nv((std::cos(a_706)*0.5)),nv(((-1.1)-(std::sin(a_706)*0.5)))});}));push(t117_,arrc(147,2));t117_;}),nv(1.0),nv(0.18),nv(2.0),obj(KS18,{arrc(149,2)}));
puff_385(T[66].v(),ring_627(32.0,fnv(&F_f_707)),nv(1.0),nv(0.2),nv(3.0),U);
faces_565(T[67].v(),arr({arr({arrc(151,3),arrc(154,3),arrc(157,3)}),arr({arrc(160,3),arrc(163,3),arrc(166,3)}),arr({arrc(163,3),arrc(151,3),arrc(157,3),arrc(166,3)}),arr({arrc(154,3),arrc(160,3),arrc(166,3),arrc(157,3)})}),U);
puff_385(T[68].v(),[&]()->Val{Val P_713=arr0();{int32_t i_714=0;for(;(i_714<=14);({(i_714++);})){double u_715=(double(i_714)/14.0);push(P_713,arr({nv(((-1.0)+(u_715*2.0))),nv(((0.46*std::pow(std::sin(((jmin(1.0,(((1.0-u_715)*1.25)+0.06))*3.141592653589793)/2.0)),0.8))*((u_715<0.08)?(0.75+(u_715*3.0)):1.0)))}));}}{int32_t i_716=14;for(;(i_716>=0);({(i_716--);})){double u_717=(double(i_716)/14.0);push(P_713,arr({nv((((-1.0)+(u_717*2.0))-((u_717==1.0)?0.001:0.0))),nv((((-0.46)*std::pow(std::sin(((jmin(1.0,(((1.0-u_717)*1.25)+0.06))*3.141592653589793)/2.0)),0.8))*((u_717<0.08)?(0.75+(u_717*3.0)):1.0)))}));}}return P_713;}(),nv(1.0),nv(0.24),nv(3.0),obj(KS18,{arrc(169,2)}));
blob_470(T[69].v(),arr({arrc(171,6),arrc(177,6)}),nv(0.3),nv(0.004));
blob_470(T[70].v(),arr({arrc(183,6),arrc(189,6)}),nv(0.3),nv(0.004));
{L_718=arr({arrc(195,2),arrc(197,2)});
{int32_t k_719=8;for(;(k_719>=0);({(k_719--);})){push(L_718,arr({nv((std::sin((double(k_719)*0.0975))*1.013)),nv((std::cos((double(k_719)*0.0975))*1.013))}));}}lathe_359(T[71].v(),L_718,nv(40.0),U);}
blob_470(T[72].v(),arr({arrc(199,6),arrc(205,6),arrc(211,6),arrc(217,6),arrc(223,6),arrc(229,6),arrc(235,6)}),nv(0.022),U);
lathe_359(T[73].v(),arr({arrc(241,2),arrc(243,2),arrc(245,2),arrc(247,2),arrc(249,2),arrc(251,2),arrc(253,2)}),nv(40.0),U);
lathe_359(T[74].v(),arr({arrc(137,2),arrc(255,2),arrc(257,2),arrc(259,2),arrc(261,2),arrc(263,2),arrc(265,2),arrc(267,2),arrc(139,2)}),nv(24.0),U);
{P_721=arr0();N_722=arr0();I_723=arr0();
{int32_t j_724=0;for(;(j_724<=6);({(j_724++);})){{int32_t i_725=0;for(;(i_725<=22);({(i_725++);})){double u_726=(((double(i_725)/22.0)-0.5)*2.5);double v_727=(double(j_724)/6.0);double rb_728=(1.0+((0.06*((imod(i_725,2)!=0)?1.0:(-1.0)))*v_727));double x_729=((std::sin(u_726)*v_727)*rb_728);double y_730=(((std::cos(u_726)*v_727)*rb_728)-0.45);double z_731=(((std::sin((((v_727*3.141592653589793)*0.55)+0.35))*0.42)*(1.0-(0.28*std::fabs(u_726))))+(((imod(i_725,2)!=0)?0.035:0.0)*v_727));({Val t122_=P_721;push(t122_,nv(x_729));push(t122_,nv(y_730));push(t122_,nv(z_731));push(t122_,nv(0.0));U;});({Val t123_=N_722;push(t123_,nv((std::sin(u_726)*0.45)));push(t123_,nv(((std::cos(u_726)*0.45)*(v_727-0.3))));push(t123_,nv(0.9));U;});}}}}{int32_t j_732=0;for(;(j_732<6);({(j_732++);})){{int32_t i_733=0;for(;(i_733<22);({(i_733++);})){double a_734=((double(j_732)*23.0)+double(i_733));double b_735=(a_734+1.0);double c_736=((a_734+22.0)+1.0);({Val t124_=I_723;push(t124_,nv(a_734));push(t124_,nv(b_735));push(t124_,nv((c_736+1.0)));push(t124_,nv(a_734));push(t124_,nv((c_736+1.0)));push(t124_,nv(c_736));U;});}}}}raw_604(T[75].v(),P_721,N_722,I_723);}
lathe_359(T[76].v(),arr({arrc(139,2),arrc(269,2),arrc(271,2),arrc(273,2),arrc(275,2),arrc(277,2),arrc(279,2),arrc(281,2),arrc(283,2),arrc(285,2)}),nv(24.0),U);
lathe_359(T[77].v(),h_map(({Val t125_=arr0();spread(t125_,arrn(13.0));t125_;}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val __738=a0_;int32_t i_739=a1_;double a_740=((-1.5707963267948966)+((3.141592653589793*double(i_739))/12.0));return arr({nv((std::cos(a_740)*(1.0-(0.16*std::sin(a_740))))),nv((std::sin(a_740)*1.22))});}),nv(20.0),U);
lathe_359(T[78].v(),h_map(({Val t126_=arr0();spread(t126_,arrn(15.0));t126_;}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val __742=a0_;int32_t i_743=a1_;double u_744=(double(i_743)/14.0);return arr({nv(((std::sin((std::pow(u_744,0.62)*3.141592653589793))*(1.0-(0.12*u_744)))+((u_744>0.9)?0.02:0.0))),nv(((u_744*1.7)-0.2))});}),nv(20.0),U);
lathe_359(T[34].v(),arr({arrc(287,2),arrc(289,2),arrc(291,2),arrc(293,2),arrc(295,2),arrc(297,2),arrc(299,2),arrc(301,2),arrc(303,2),arrc(305,2)}),nv(28.0),U);
lathe_359(T[46].v(),h_map(({Val t127_=arr0();spread(t127_,arrn(11.0));t127_;}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val __746=a0_;int32_t i_747=a1_;double a_748=((1.5707963267948966*double(i_747))/10.0);return arr({nv(std::cos(a_748)),nv(std::sin(a_748))});}),nv(36.0),U);
lathe_359(T[79].v(),arr({arrc(137,2),arrc(281,2),arrc(307,2),arrc(309,2),arrc(311,2),arrc(313,2),arrc(315,2),arrc(317,2),arrc(319,2),arrc(321,2),arrc(323,2)}),nv(24.0),U);
lathe_359(T[80].v(),arr({arrc(137,2),arrc(241,2),arrc(325,2),arrc(327,2),arrc(139,2)}),nv(24.0),U);
lathe_359(T[81].v(),arr({arrc(137,2),arrc(329,2),arrc(331,2),arrc(333,2),arrc(335,2),arrc(313,2),arrc(337,2),arrc(339,2),arrc(341,2)}),nv(28.0),U);
lathe_359(T[82].v(),arr({arrc(137,2),arrc(343,2),arrc(345,2),arrc(347,2),arrc(349,2),arrc(139,2)}),nv(32.0),U);

}
