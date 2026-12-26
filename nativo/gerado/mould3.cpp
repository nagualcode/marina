// made by nativo/conversor from html/fonte/mould3.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[1];
Val L_908=U;static Raiz R_L_908(&L_908);
Val P_911=U;static Raiz R_P_911(&P_911);
Val N_912=U;static Raiz R_N_912(&N_912);
Val I_913=U;static Raiz R_I_913(&I_913);

static Val C_f_827(Fn* self,const Val* a,int n){int32_t a_825=i32(num(self->c[0]));double b_826=num(self->c[1]);Val t_828=(n>0?a[0]:U);Val i_829=(n>1?a[1]:U);double r_830=(tru(mod(num(i_829),2.0))?b_826:double(a_825));return arr({nv((std::cos(num(add(t_828,nv(1.5707963267948966))))*r_830)),nv((std::sin(num(add(t_828,nv(1.5707963267948966))))*r_830))});}
static Val C_f_897(Fn* self,const Val* a,int n){Val t_898=(n>0?a[0]:U);double c_899=std::cos(num(t_898));double s_900=std::sin(num(t_898));double k_901=(1.0/std::pow((std::pow(std::fabs(c_899),5.0)+std::pow(std::fabs(s_900),5.0)),0.2));return arr({nv(((c_899*k_901)*0.5)),nv(((s_900*k_901)*0.5))});}
static Fn F_f_897=fixo(C_f_897);
static Val C_f_891(Fn* self,const Val* a,int n){Val t_892=(n>0?a[0]:U);return arr({nv(std::cos(num(t_892))),nv(std::sin(num(t_892)))});}
static Fn F_f_891=fixo(C_f_891);
static Val C_f_874(Fn* self,const Val* a,int n){Val u_875=(n>0?a[0]:U);Val v_876=(n>1?a[1]:U);double a_877=((-2.12)+(4.24*num(u_875)));double ca_878=std::cos(a_877);double sa_879=std::sin(a_877);double ri_880=(((-0.42)*ca_878)+std::sqrt((0.7396-((0.1764*sa_879)*sa_879))));double w_881=jmax(0.006,((1.0-ri_880)/2.0));double c_882=((1.0+ri_880)/2.0);double h_883=(0.5*jmin(1.0,std::pow((w_881/0.28),0.6)));double f_884=(num(v_876)*6.283185307179586);double x_885=std::cos(f_884);double z_886=std::sin(f_884);double r_887=(c_882+(w_881*x_885));double nr_888=(x_885*h_883);double nz_889=(z_886*w_881);double l_890=({double t175_=hyp(nr_888,nz_889);tru(t175_)?t175_:1.0;});return arr({nv((ca_878*r_887)),nv((sa_879*r_887)),nv((0.5+(h_883*z_886))),nv(0.0),nv(((ca_878*nr_888)/l_890)),nv(((sa_879*nr_888)/l_890)),nv((nz_889/l_890))});}
static Fn F_f_874=fixo(C_f_874);
static Val C_f_859(Fn* self,const Val* a,int n){Val u_860=(n>0?a[0]:U);Val v_861=(n>1?a[1]:U);Val i_862=(n>2?a[2]:U);double a_864=((num(i_862)<2.0)?(num(i_862)*0.07):((num(i_862)>98.0)?(25.132741228718345-((100.0-num(i_862))*0.07)):(0.2+((24.732741228718346*(num(i_862)-2.0))/96.0))));double r_865=(0.2*std::sqrt(jmax(0.0,(1.0-std::pow((1.0-jmin(1.0,((num(i_862)<3.0)?pickn(566,3,i_862):((num(i_862)>97.0)?pickn(569,3,(num(i_862)-98.0)):1.0)))),2.0)))));double c_868=std::cos(a_864);double s_869=std::sin(a_864);double f_870=(num(v_861)*6.283185307179586);double m_871=std::cos(f_870);double k_872=std::sin(f_870);Val n_873=arr({nv(((c_868*m_871)+(((0.1472183223600032*s_869)/1.010778528876872)*k_872))),nv(((s_869*m_871)-(((0.1472183223600032*c_868)/1.010778528876872)*k_872))),nv((k_872/1.010778528876872))});return ({Val t174_=arr0();push(t174_,nv((c_868+(num(idx(n_873,0))*r_865))));push(t174_,nv((s_869+(num(idx(n_873,1))*r_865))));push(t174_,nv(((a_864*0.1472183223600032)+(num(idx(n_873,2))*r_865))));push(t174_,nv(0.0));spread(t174_,n_873);t174_;});}
static Fn F_f_859=fixo(C_f_859);
static Val C_f_851(Fn* self,const Val* a,int n){Val t_852=(n>0?a[0]:U);Val i_853=(n>1?a[1]:U);double r_854=((mod(num(i_853),5.0)<3.0)?1.0:0.76);return arr({nv((std::cos(num(t_852))*r_854)),nv((std::sin(num(t_852))*r_854))});}
static Fn F_f_851=fixo(C_f_851);

Val ring_817(double n_818,Val f_819){return h_map(({Val t173_=arr0();spread(t173_,arrn(n_818));t173_;}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val __821=a0_;int32_t i_822=a1_;return Go{f_819}({nv(((double(i_822)/n_818)*6.283185307179586)),iv(i_822)});});}
Val starP_823(int32_t n_824,int32_t a_825,double b_826){return ring_817((double(n_824)*2.0),clo(C_f_827,{iv(a_825),nv(b_826)}));}
Val f_832(Val t_833){return arr({nv((0.992*std::pow(std::sin(num(t_833)),3.0))),nv((0.062*((((13.0*std::cos(num(t_833)))-(5.0*std::cos((2.0*num(t_833)))))-(2.0*std::cos((3.0*num(t_833)))))-std::cos((4.0*num(t_833))))))});}
static Val W_f_832(Fn*,const Val* a,int n){return f_832((n>0?a[0]:U));}
Fn F_f_832=fixo(W_f_832);
Val f_835(Val t_836){return arr({nv(std::cos(num(t_836))),nv((((std::sin(num(t_836))*0.42)*(1.0-(0.35*std::cos(num(t_836)))))*(0.55+(0.45*std::fabs(std::sin(num(t_836)))))))});}
static Val W_f_835(Fn*,const Val* a,int n){return f_835((n>0?a[0]:U));}
Fn F_f_835=fixo(W_f_835);
Val f_838(Val t_839){return arr({nv((0.5+(0.5*std::cos(num(t_839))))),nv(((0.34*std::sin(num(t_839)))*(0.75+(0.35*std::cos(num(t_839))))))});}
static Val W_f_838(Fn*,const Val* a,int n){return f_838((n>0?a[0]:U));}
Fn F_f_838=fixo(W_f_838);
Val f_856(Val t_857){double s_858=std::sin((num(t_857)/2.0));return arr({nv(((std::sin(num(t_857))*0.62)*std::pow(s_858,0.9))),nv(((-std::cos(num(t_857)))*1.0))});}
static Val W_f_856(Fn*,const Val* a,int n){return f_856((n>0?a[0]:U));}
Fn F_f_856=fixo(W_f_856);

void init_mould3(){




puff_551(T[59].v(),starP_823(5,1,0.52),nv(1.0),nv(0.32),nv(3.0),objc(KS16,350,1));
puff_551(T[60].v(),starP_823(4,1,0.42),nv(1.0),nv(0.3),nv(3.0),objc(KS16,351,1));
{
({Val t158_=ring_817(28.0,fnv(&F_f_832));puff_551(T[61].v(),t158_,nv(1.0),nv(0.38),nv(4.0),obj(KS17,{ring_817(56.0,fnv(&F_f_832)),nv(0.1)}));});}
{
({Val t159_=ring_817(18.0,fnv(&F_f_835));puff_551(T[62].v(),t159_,nv(1.0),nv(0.35),nv(2.0),obj(KS18,{ring_817(40.0,fnv(&F_f_835))}));});}
{
({Val t160_=ring_817(16.0,fnv(&F_f_838));puff_551(T[63].v(),t160_,nv(1.0),nv(0.4),nv(3.0),obj(KS18,{ring_817(36.0,fnv(&F_f_838))}));});}
puff_551(T[64].v(),h_flatMap(arr({arrc(354,2),arrc(356,2),arrc(358,2)}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val p_841=a0_;int32_t i_842=a1_;Val a_843=a2_;Val q_844=idx(a_843,imod((i_842+1),3));Val o_845=idx(a_843,imod((i_842+2),3));auto m_846=[&](Val u_848,Val v_849,double t_850)->Val{return arr({add(idx(u_848,0),nv(((num(idx(v_849,0))-num(idx(u_848,0)))*t_850))),add(idx(u_848,1),nv(((num(idx(v_849,1))-num(idx(u_848,1)))*t_850)))});};return arr({m_846(p_841,o_845,0.16),m_846(p_841,arrc(352,2),0.1),m_846(p_841,q_844,0.16)});}),nv(1.0),nv(0.3),nv(2.0),U);
puff_551(T[65].v(),ring_817(40.0,fnv(&F_f_851)),nv(1.0),nv(0.12),nv(1.0),U);
{
({Val t161_=ring_817(24.0,fnv(&F_f_856));puff_551(T[66].v(),t161_,nv(1.0),nv(0.4),nv(3.0),obj(KS18,{ring_817(48.0,fnv(&F_f_856))}));});}
mesh_777(T[67].v(),nv(100.0),nv(8.0),fnv(&F_f_859));
mesh_777(T[68].v(),nv(26.0),nv(10.0),fnv(&F_f_874));
puff_551(T[69].v(),ring_817(6.0,fnv(&F_f_891)),nv(1.0),nv(0.3),nv(1.0),U);
puff_551(T[70].v(),({Val t162_=arr0();push(t162_,arrc(360,2));spread(t162_,h_map(({Val t163_=arr0();spread(t163_,arrn(13.0));t163_;}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val __894=a0_;int32_t i_895=a1_;double a_896=(3.141592653589793-((3.141592653589793*double(i_895))/12.0));return arr({nv((std::cos(a_896)*0.5)),nv(((-1.1)-(std::sin(a_896)*0.5)))});}));push(t162_,arrc(362,2));t162_;}),nv(1.0),nv(0.18),nv(2.0),obj(KS19,{arrc(364,2)}));
puff_551(T[71].v(),ring_817(32.0,fnv(&F_f_897)),nv(1.0),nv(0.2),nv(3.0),U);
faces_745(T[72].v(),arr({arr({arrc(366,3),arrc(369,3),arrc(372,3)}),arr({arrc(375,3),arrc(378,3),arrc(381,3)}),arr({arrc(378,3),arrc(366,3),arrc(372,3),arrc(381,3)}),arr({arrc(369,3),arrc(375,3),arrc(381,3),arrc(372,3)})}),U);
puff_551(T[73].v(),[&]()->Val{Val P_903=arr0();{int32_t i_904=0;for(;(i_904<=14);({(i_904++);})){double u_905=(double(i_904)/14.0);push(P_903,arr({nv(((-1.0)+(u_905*2.0))),nv(((0.46*std::pow(std::sin(((jmin(1.0,(((1.0-u_905)*1.25)+0.06))*3.141592653589793)/2.0)),0.8))*((u_905<0.08)?(0.75+(u_905*3.0)):1.0)))}));}}{int32_t i_906=14;for(;(i_906>=0);({(i_906--);})){double u_907=(double(i_906)/14.0);push(P_903,arr({nv((((-1.0)+(u_907*2.0))-((u_907==1.0)?0.001:0.0))),nv((((-0.46)*std::pow(std::sin(((jmin(1.0,(((1.0-u_907)*1.25)+0.06))*3.141592653589793)/2.0)),0.8))*((u_907<0.08)?(0.75+(u_907*3.0)):1.0)))}));}}return P_903;}(),nv(1.0),nv(0.24),nv(3.0),obj(KS19,{arrc(384,2)}));
blob_648(T[74].v(),arr({arrc(386,6),arrc(392,6)}),nv(0.3),nv(0.004));
blob_648(T[75].v(),arr({arrc(398,6),arrc(404,6)}),nv(0.3),nv(0.004));
{L_908=arr({arrc(410,2),arrc(412,2)});
{int32_t k_909=8;for(;(k_909>=0);({(k_909--);})){push(L_908,arr({nv((std::sin((double(k_909)*0.0975))*1.013)),nv((std::cos((double(k_909)*0.0975))*1.013))}));}}lathe_487(T[76].v(),L_908,nv(40.0),U);}
blob_648(T[77].v(),arr({arrc(414,6),arrc(420,6),arrc(426,6),arrc(432,6),arrc(438,6),arrc(444,6),arrc(450,6)}),nv(0.022),U);
lathe_487(T[78].v(),arr({arrc(456,2),arrc(458,2),arrc(460,2),arrc(462,2),arrc(464,2),arrc(466,2),arrc(468,2)}),nv(40.0),U);
lathe_487(T[79].v(),arr({arrc(352,2),arrc(470,2),arrc(472,2),arrc(474,2),arrc(476,2),arrc(478,2),arrc(480,2),arrc(482,2),arrc(354,2)}),nv(24.0),U);
{P_911=arr0();N_912=arr0();I_913=arr0();
{int32_t j_914=0;for(;(j_914<=6);({(j_914++);})){{int32_t i_915=0;for(;(i_915<=22);({(i_915++);})){double u_916=(((double(i_915)/22.0)-0.5)*2.5);double v_917=(double(j_914)/6.0);double rb_918=(1.0+((0.06*((imod(i_915,2)!=0)?1.0:(-1.0)))*v_917));double x_919=((std::sin(u_916)*v_917)*rb_918);double y_920=(((std::cos(u_916)*v_917)*rb_918)-0.45);double z_921=(((std::sin((((v_917*3.141592653589793)*0.55)+0.35))*0.42)*(1.0-(0.28*std::fabs(u_916))))+(((imod(i_915,2)!=0)?0.035:0.0)*v_917));({Val t167_=P_911;push(t167_,nv(x_919));push(t167_,nv(y_920));push(t167_,nv(z_921));push(t167_,nv(0.0));U;});({Val t168_=N_912;push(t168_,nv((std::sin(u_916)*0.45)));push(t168_,nv(((std::cos(u_916)*0.45)*(v_917-0.3))));push(t168_,nv(0.9));U;});}}}}{int32_t j_922=0;for(;(j_922<6);({(j_922++);})){{int32_t i_923=0;for(;(i_923<22);({(i_923++);})){double a_924=((double(j_922)*23.0)+double(i_923));double b_925=(a_924+1.0);double c_926=((a_924+22.0)+1.0);({Val t169_=I_913;push(t169_,nv(a_924));push(t169_,nv(b_925));push(t169_,nv((c_926+1.0)));push(t169_,nv(a_924));push(t169_,nv((c_926+1.0)));push(t169_,nv(c_926));U;});}}}}raw_784(T[80].v(),P_911,N_912,I_913);}
lathe_487(T[81].v(),arr({arrc(354,2),arrc(484,2),arrc(486,2),arrc(488,2),arrc(490,2),arrc(492,2),arrc(494,2),arrc(496,2),arrc(498,2),arrc(500,2)}),nv(24.0),U);
lathe_487(T[82].v(),h_map(({Val t170_=arr0();spread(t170_,arrn(13.0));t170_;}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val __928=a0_;int32_t i_929=a1_;double a_930=((-1.5707963267948966)+((3.141592653589793*double(i_929))/12.0));return arr({nv((std::cos(a_930)*(1.0-(0.16*std::sin(a_930))))),nv((std::sin(a_930)*1.22))});}),nv(20.0),U);
lathe_487(T[83].v(),h_map(({Val t171_=arr0();spread(t171_,arrn(15.0));t171_;}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val __932=a0_;int32_t i_933=a1_;double u_934=(double(i_933)/14.0);return arr({nv(((std::sin((std::pow(u_934,0.62)*3.141592653589793))*(1.0-(0.12*u_934)))+((u_934>0.9)?0.02:0.0))),nv(((u_934*1.7)-0.2))});}),nv(20.0),U);
lathe_487(T[34].v(),arr({arrc(502,2),arrc(504,2),arrc(506,2),arrc(508,2),arrc(510,2),arrc(512,2),arrc(514,2),arrc(516,2),arrc(518,2),arrc(520,2)}),nv(28.0),U);
lathe_487(T[51].v(),h_map(({Val t172_=arr0();spread(t172_,arrn(11.0));t172_;}),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val __936=a0_;int32_t i_937=a1_;double a_938=((1.5707963267948966*double(i_937))/10.0);return arr({nv(std::cos(a_938)),nv(std::sin(a_938))});}),nv(36.0),U);
lathe_487(T[84].v(),arr({arrc(352,2),arrc(496,2),arrc(522,2),arrc(524,2),arrc(526,2),arrc(528,2),arrc(530,2),arrc(532,2),arrc(534,2),arrc(536,2),arrc(538,2)}),nv(24.0),U);
lathe_487(T[85].v(),arr({arrc(352,2),arrc(456,2),arrc(540,2),arrc(542,2),arrc(354,2)}),nv(24.0),U);
lathe_487(T[86].v(),arr({arrc(352,2),arrc(544,2),arrc(546,2),arrc(548,2),arrc(550,2),arrc(528,2),arrc(552,2),arrc(554,2),arrc(556,2)}),nv(28.0),U);
lathe_487(T[87].v(),arr({arrc(352,2),arrc(558,2),arrc(560,2),arrc(562,2),arrc(564,2),arrc(354,2)}),nv(32.0),U);

}
