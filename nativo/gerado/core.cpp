// made by nativo/conversor from html/fonte/core.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[49];
extern const int32_t CT0[];const int32_t CT0[]={1,-1,0,0};
extern const int32_t CT1[];const int32_t CT1[]={0,0,1,-1};
Val MIXED_14=U;static Raiz R_MIXED_14(&MIXED_14);
Val MAP_21=U;static Raiz R_MAP_21(&MAP_21);
Val GROUND_22=U;static Raiz R_GROUND_22(&GROUND_22);
Val BIOME_23=U;static Raiz R_BIOME_23(&BIOME_23);

static Val C_f_163(Fn* self,const Val* a,int n){Val at_140=self->c[0];Val i_164=(n>0?a[0]:U);Val j_165=(n>1?a[1]:U);return bv(wetc_132(Go{at_140}({i_164,j_165})));}
static Val C_f_160(Fn* self,const Val* a,int n){Val at_140=self->c[0];Val i_161=(n>0?a[0]:U);Val j_162=(n>1?a[1]:U);return bv(!is(Go{at_140}({i_161,j_162}),T[20].v()));}
static Val C_at_142(Fn* self,const Val* a,int n){Val L_137=self->c[0];Val W_138=self->c[1];Val H_139=self->c[2];Val i_143=(n>0?a[0]:U);Val j_144=(n>1?a[1]:U);return (((((num(i_143)<0.0)||(num(j_144)<0.0))||(num(i_143)>=num(W_138)))||(num(j_144)>=num(H_139)))?T[20].v():({Val t26_=idx(idx(get(L_137,&T[32],HH[47]),j_144),i_143);tru(t26_)?t26_:T[20].v();}));}
static Val C_f_107(Fn* self,const Val* a,int n){Cell* s_106=self->c[0].cell();cset(s_106,nv(mod((num(s_106->v)*16807.0),2147483647.0)));return nv((num(s_106->v)/2147483647.0));}
static Val C_f_117(Fn* self,const Val* a,int n){Val ch_118=(n>0?a[0]:U);return ({bool t25_=(is(ch_118,T[14].v())||is(ch_118,T[15].v()));t25_?bv(t25_):bv(is(ch_118,T[31].v()));});}
static Fn F_f_117=fixo(C_f_117);

Val P2_74(Val x_75,Val y_76,double z_77){return arr({nv(((num(x_75)-num(y_76))*32.0)),nv(((num(add(x_75,y_76))*20.0)-((tru(z_77)?z_77:0.0)*22.0)))});}
Val seeded_104(Val seed_105){Cell* s_106=cell(({double t2_=double(uint32_t(i32(num(seed_105)))>>(0&31));tru(t2_)?nv(t2_):nv(1.0);}));return clo(C_f_107,{cellv(s_106)});}
Val rrect_108(Val P_109,double x_110,double y_111,double w_112,double h_113,double r_114){(r_114=jmin(jmin(r_114,(w_112/2.0)),(h_113/2.0)));Go{get(P_109,&T[5],HH[0])}({nv((x_110+r_114)),nv(y_111)});Go{get(P_109,&T[6],HH[1])}({nv((x_110+w_112)),nv(y_111),nv((x_110+w_112)),nv((y_111+h_113)),nv(r_114)});Go{get(P_109,&T[6],HH[2])}({nv((x_110+w_112)),nv((y_111+h_113)),nv(x_110),nv((y_111+h_113)),nv(r_114)});Go{get(P_109,&T[6],HH[3])}({nv(x_110),nv((y_111+h_113)),nv(x_110),nv(y_111),nv(r_114)});Go{get(P_109,&T[6],HH[4])}({nv(x_110),nv(y_111),nv((x_110+w_112)),nv(y_111),nv(r_114)});Go{get(P_109,&T[7],HH[5])}({});return U;}
Val HERLOOK_115(){Val L_116=get(STORY_71,&T[8],HH[6]);return ({Val t3_=(is(j_typeof(L_116),T[9].v())?Go{L_116}({}):L_116);tru(t3_)?t3_:T[10].v();});}
Val grp_130(Val ch_131){return ((is(ch_131,T[11].v())||is(ch_131,T[12].v()))?T[13].v():ch_131);}
bool wetc_132(Val ch_133){return (is(ch_133,T[14].v())||is(ch_133,T[15].v()));}
Val depth_134(Val L_135){return ({Val t4_=(tru(L_135)?get(L_135,&T[16],HH[7]):L_135);tru(t4_)?t4_:nv(1.25);});}
Val grid_136(Val L_137){if(tru(get(L_137,&T[17],HH[8]))){return get(L_137,&T[17],HH[9]);}Val W_138=get(L_137,&T[18],HH[10]);Val H_139=get(L_137,&T[19],HH[11]);Val at_140=clo(C_at_142,{L_137,W_138,H_139});Val T_141=arr0();{int32_t j_145=0;for(;(double(j_145)<num(H_139));({(j_145++);})){push(T_141,arr0());{int32_t i_146=0;for(;(double(i_146)<num(W_138));({(i_146++);})){Val ch_147=Go{at_140}({iv(i_146),iv(j_145)});push(idx(T_141,j_145),(is(ch_147,T[20].v())?NIL:(wetc_132(ch_147)?T[21].v():grp_130(ch_147))));}}}}{int32_t pass_148=0;for(;(double(pass_148)<num(add(W_138,H_139)));({(pass_148++);})){int32_t left_149=0;{int32_t j_150=0;for(;(double(j_150)<num(H_139));({(j_150++);})){{int32_t i_151=0;for(;(double(i_151)<num(W_138));({(i_151++);})){if(!is(idx(idx(T_141,j_150),i_151),T[21].v())){continue;}Val best_152=NIL;{for(int32_t t8_=0;t8_<4;t8_++){int32_t di_153=(CT0[t8_]);int32_t dj_154=(CT1[t8_]);{Val v_155=idx(({Val t9_=idx(T_141,(double(j_150)+double(dj_154)));tru(t9_)?t9_:arr0();}),(double(i_151)+double(di_153)));if(((tru(v_155)&&!is(v_155,T[21].v()))&&(nil(best_152)||(m_indexOf(T[22].v(),v_155)>m_indexOf(T[22].v(),best_152))))){(best_152=v_155);}}}}if(tru(best_152)){seti(idx(T_141,j_150),i_151,m_toUpperCase(best_152));}else {(left_149++);}}}}}{int32_t j_156=0;for(;(double(j_156)<num(H_139));({(j_156++);})){{int32_t i_157=0;for(;(double(i_157)<num(W_138));({(i_157++);})){if((((tru(idx(idx(T_141,j_156),i_157))&&!is(idx(idx(T_141,j_156),i_157),T[21].v()))&&eq(idx(idx(T_141,j_156),i_157),m_toUpperCase(idx(idx(T_141,j_156),i_157))))&&!eq(idx(idx(T_141,j_156),i_157),m_toLowerCase(idx(idx(T_141,j_156),i_157))))){seti(idx(T_141,j_156),i_157,m_toLowerCase(idx(idx(T_141,j_156),i_157)));}}}}}if(!(left_149!=0)){break;}}}{int32_t j_158=0;for(;(double(j_158)<num(H_139));({(j_158++);})){{int32_t i_159=0;for(;(double(i_159)<num(W_138));({(i_159++);})){if(is(idx(idx(T_141,j_158),i_159),T[21].v())){seti(idx(T_141,j_158),i_159,T[13].v());}}}}}return set(L_137,&T[17],HH[12],obj(KS10,{W_138,H_139,at_140,T_141,clo(C_f_160,{at_140}),clo(C_f_163,{at_140})}));}
Val areaBox_166(Val A_167){if(tru(get(A_167,&T[23],HH[13]))){return get(A_167,&T[23],HH[14]);}if(tru(get(A_167,&T[24],HH[15]))){return arr({nv((num(idx(get(A_167,&T[24],HH[16]),0))-num(idx(get(A_167,&T[24],HH[17]),2)))),nv((num(idx(get(A_167,&T[24],HH[18]),1))-({Val t10_=idx(get(A_167,&T[24],HH[19]),3);tru(t10_)?num(t10_):num(idx(get(A_167,&T[24],HH[20]),2));}))),add(idx(get(A_167,&T[24],HH[21]),0),idx(get(A_167,&T[24],HH[22]),2)),add(idx(get(A_167,&T[24],HH[23]),1),({Val t11_=idx(get(A_167,&T[24],HH[24]),3);tru(t11_)?t11_:idx(get(A_167,&T[24],HH[25]),2);}))});}Val X_168=h_map(get(A_167,&T[25],HH[26]),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val p_171=a0_;return idx(p_171,0);});Val Y_169=h_map(get(A_167,&T[25],HH[27]),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val p_173=a0_;return idx(p_173,1);});return arr({nv(({Buf t12_;t12_.all(X_168);bm_min(t12_);})),nv(({Buf t13_;t13_.all(Y_169);bm_min(t13_);})),nv(({Buf t14_;t14_.all(X_168);bm_max(t14_);})),nv(({Buf t15_;t15_.all(Y_169);bm_max(t15_);}))});}
bool inPoly_174(Val P_175,Val x_176,Val y_177){bool v_178=false;{int32_t i_179=0;int32_t j_180=(len(P_175)-1);for(;(i_179<len(P_175));({(j_180=(i_179++));})){Val a_181=idx(P_175,i_179);Val b_182=idx(P_175,j_180);if((((num(idx(a_181,1))>num(y_177))!=(num(idx(b_182,1))>num(y_177)))&&(num(x_176)<num(add(nv((((num(idx(b_182,0))-num(idx(a_181,0)))*(num(y_177)-num(idx(a_181,1))))/(num(idx(b_182,1))-num(idx(a_181,1))))),idx(a_181,0)))))){(v_178=!v_178);}}}return v_178;}
bool inArea_183(Val A_184,Val x_185,Val y_186){if((tru(get(A_184,&T[26],HH[28]))&&inArea_183(get(A_184,&T[26],HH[29]),x_185,y_186))){return false;}if(tru(get(A_184,&T[24],HH[30]))){return (hyp(((num(x_185)-num(idx(get(A_184,&T[24],HH[31]),0)))/num(idx(get(A_184,&T[24],HH[32]),2))),((num(y_186)-num(idx(get(A_184,&T[24],HH[33]),1)))/({Val t16_=idx(get(A_184,&T[24],HH[34]),3);tru(t16_)?num(t16_):num(idx(get(A_184,&T[24],HH[35]),2));})))<=1.0);}if(tru(get(A_184,&T[23],HH[36]))){Val t17_=get(A_184,&T[23],HH[37]);Val a_187=idx(t17_,0);Val b_188=idx(t17_,1);Val c_189=idx(t17_,2);Val d_190=idx(t17_,3);Val r_191=({Val t18_=get(A_184,&T[27],HH[38]);tru(t18_)?t18_:nv(0.0);});if(((((num(x_185)<num(a_187))||(num(y_186)<num(b_188)))||(num(x_185)>num(c_189)))||(num(y_186)>num(d_190)))){return false;}double u_192=jmax(jmax((num(add(a_187,r_191))-num(x_185)),num(add(nv((num(x_185)-num(c_189))),r_191))),0.0);double v_193=jmax(jmax((num(add(b_188,r_191))-num(y_186)),num(add(nv((num(y_186)-num(d_190))),r_191))),0.0);return ((hyp(u_192,v_193)<=num(add(r_191,nv(0.000001))))||!(tru(u_192)&&tru(v_193)));}return inPoly_174(get(A_184,&T[25],HH[39]),x_185,y_186);}
Val bounds_194(Val L_195){if(tru(get(L_195,&T[28],HH[40]))){double x0_201=1000000000.0;double x1_202=(-1000000000.0);double y0_203=1000000000.0;double y1_204=(-1000000000.0);{Val t20_=items(get(L_195,&T[28],HH[41]));for(uint32_t t19_=0;t19_<t20_.arr()->n;t19_++){Val q_205=t20_.arr()->d[t19_];{Val p_206=P2_74(idx(q_205,0),idx(q_205,1),(({Val t21_=idx(q_205,2);tru(t21_)?num(t21_):0.0;})/0.6227523687795276));(x0_201=jmin(x0_201,num(idx(p_206,0))));(x1_202=jmax(x1_202,num(idx(p_206,0))));(y0_203=jmin(y0_203,num(idx(p_206,1))));(y1_204=jmax(y1_204,num(idx(p_206,1))));}}}return obj(KS11,{nv(x0_201),nv(x1_202),nv(y0_203),nv(y1_204)});}Val I_196=grid_136(L_195);double x0_197=1000000000.0;double x1_198=(-1000000000.0);double y0_199=1000000000.0;double y1_200=(-1000000000.0);{int32_t j_207=0;for(;(double(j_207)<num(get(I_196,&T[19],HH[42])));({(j_207++);})){{int32_t i_208=0;for(;(double(i_208)<num(get(I_196,&T[18],HH[43])));({(i_208++);})){if(tru(Go{get(I_196,&T[29],HH[44])}({iv(i_208),iv(j_207)}))){{int32_t t23_[4];int32_t t24_[4];t23_[0]=i_208;t24_[0]=j_207;t23_[1]=(i_208+1);t24_[1]=j_207;t23_[2]=i_208;t24_[2]=(j_207+1);t23_[3]=(i_208+1);t24_[3]=(j_207+1);for(int32_t t22_=0;t22_<4;t22_++){int32_t a_209=t23_[t22_];int32_t b_210=t24_[t22_];{Val p_211=P2_74(iv(a_209),iv(b_210),0.0);(x0_197=jmin(x0_197,num(idx(p_211,0))));(x1_198=jmax(x1_198,num(idx(p_211,0))));(y0_199=jmin(y0_199,num(idx(p_211,1))));(y1_200=jmax(y1_200,num(idx(p_211,1))));}}}}}}}}return obj(KS11,{nv((x0_197-20.0)),nv((x1_198+20.0)),nv((y0_199-(nil(get(L_195,&T[30],HH[45]))?50.0:num(get(L_195,&T[30],HH[46]))))),nv(((y1_200+(num(depth_134(L_195))*22.0))+12.0))});}

void init_core(){












MIXED_14=newmap();









MAP_21=obj(KS0,{fnv(&F_f_117)});

GROUND_22=obj(KS1,{arrc(0,3),arrc(3,3),arrc(6,3),arrc(9,3),arrc(12,3),arrc(15,3),arrc(18,3),arrc(21,3),arrc(24,3)});

BIOME_23=obj(KS2,{obj(KS3,{nv(1.0),cor(0x74e3e4),cor(0x33b9dc),arrc(27,3),cor(0x5fd6ea),cor(0x35b7d9),cor(0xfff0c4),cor(0xe2c487),T[0].v()}),obj(KS4,{cor(0x86daf3),cor(0x56b9e9),arrc(30,3),cor(0x5cc4f0),cor(0x43a9de),cor(0xf6e0ac),cor(0xd8b675),T[1].v(),obj(KS5,{arrc(33,3),arrc(36,3),arrc(39,3)})}),obj(KS4,{cor(0x6fb6c0),cor(0x3f8b9e),arrc(42,3),cor(0x58b9c9),cor(0x3c97ab),cor(0xeedcaa),cor(0xc3a46a),T[2].v(),obj(KS6,{arrc(45,3),arrc(48,3),arrc(48,3)})}),obj(KS4,{cor(0x100b16),cor(0x08050c),arrc(51,3),cor(0x2f5a78),cor(0x22445e),cor(0x8f8577),cor(0x6c6358),T[3].v(),obj(KS7,{arrc(54,3),arrc(57,3)})}),obj(KS8,{nv(1.0),cor(0xa9dcf7),cor(0xe7f5ff),arrc(60,3),cor(0x5cc4f0),cor(0x43a9de),cor(0xf7e6b8),cor(0xd4b67c),T[4].v(),obj(KS9,{arrc(63,3),arrc(66,3),arrc(69,3)})})});











}
