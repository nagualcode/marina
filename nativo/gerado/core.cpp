// made by nativo/conversor from html/fonte/core.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[49];
extern const int32_t CT0[];const int32_t CT0[]={1,-1,0,0};
extern const int32_t CT1[];const int32_t CT1[]={0,0,1,-1};
Val MIXED_14=U;static Raiz R_MIXED_14(&MIXED_14);
Val MAP_21=U;static Raiz R_MAP_21(&MAP_21);
Val GROUND_22=U;static Raiz R_GROUND_22(&GROUND_22);
Val BIOME_23=U;static Raiz R_BIOME_23(&BIOME_23);

static Val C_f_162(Fn* self,const Val* a,int n){Val at_139=self->c[0];Val i_163=(n>0?a[0]:U);Val j_164=(n>1?a[1]:U);return bv(wetc_131(Go{at_139}({i_163,j_164})));}
static Val C_f_159(Fn* self,const Val* a,int n){Val at_139=self->c[0];Val i_160=(n>0?a[0]:U);Val j_161=(n>1?a[1]:U);return bv(!is(Go{at_139}({i_160,j_161}),T[20].v()));}
static Val C_at_141(Fn* self,const Val* a,int n){Val L_136=self->c[0];Val W_137=self->c[1];Val H_138=self->c[2];Val i_142=(n>0?a[0]:U);Val j_143=(n>1?a[1]:U);return (((((num(i_142)<0.0)||(num(j_143)<0.0))||(num(i_142)>=num(W_137)))||(num(j_143)>=num(H_138)))?T[20].v():({Val t26_=idx(idx(get(L_136,&T[32],HH[47]),j_143),i_142);tru(t26_)?t26_:T[20].v();}));}
static Val C_f_106(Fn* self,const Val* a,int n){Cell* s_105=self->c[0].cell();cset(s_105,nv(mod((num(s_105->v)*16807.0),2147483647.0)));return nv((num(s_105->v)/2147483647.0));}
static Val C_f_116(Fn* self,const Val* a,int n){Val ch_117=(n>0?a[0]:U);return ({bool t25_=(is(ch_117,T[14].v())||is(ch_117,T[15].v()));t25_?bv(t25_):bv(is(ch_117,T[31].v()));});}
static Fn F_f_116=fixo(C_f_116);

Val P2_73(Val x_74,Val y_75,double z_76){return arr({nv(((num(x_74)-num(y_75))*32.0)),nv(((num(add(x_74,y_75))*20.0)-((tru(z_76)?z_76:0.0)*22.0)))});}
Val seeded_103(Val seed_104){Cell* s_105=cell(({double t2_=double(uint32_t(i32(num(seed_104)))>>(0&31));tru(t2_)?nv(t2_):nv(1.0);}));return clo(C_f_106,{cellv(s_105)});}
Val rrect_107(Val P_108,double x_109,double y_110,double w_111,double h_112,double r_113){(r_113=jmin(jmin(r_113,(w_111/2.0)),(h_112/2.0)));Go{get(P_108,&T[5],HH[0])}({nv((x_109+r_113)),nv(y_110)});Go{get(P_108,&T[6],HH[1])}({nv((x_109+w_111)),nv(y_110),nv((x_109+w_111)),nv((y_110+h_112)),nv(r_113)});Go{get(P_108,&T[6],HH[2])}({nv((x_109+w_111)),nv((y_110+h_112)),nv(x_109),nv((y_110+h_112)),nv(r_113)});Go{get(P_108,&T[6],HH[3])}({nv(x_109),nv((y_110+h_112)),nv(x_109),nv(y_110),nv(r_113)});Go{get(P_108,&T[6],HH[4])}({nv(x_109),nv(y_110),nv((x_109+w_111)),nv(y_110),nv(r_113)});Go{get(P_108,&T[7],HH[5])}({});return U;}
Val HERLOOK_114(){Val L_115=get(STORY_70,&T[8],HH[6]);return ({Val t3_=(is(j_typeof(L_115),T[9].v())?Go{L_115}({}):L_115);tru(t3_)?t3_:T[10].v();});}
Val grp_129(Val ch_130){return ((is(ch_130,T[11].v())||is(ch_130,T[12].v()))?T[13].v():ch_130);}
bool wetc_131(Val ch_132){return (is(ch_132,T[14].v())||is(ch_132,T[15].v()));}
Val depth_133(Val L_134){return ({Val t4_=(tru(L_134)?get(L_134,&T[16],HH[7]):L_134);tru(t4_)?t4_:nv(1.25);});}
Val grid_135(Val L_136){if(tru(get(L_136,&T[17],HH[8]))){return get(L_136,&T[17],HH[9]);}Val W_137=get(L_136,&T[18],HH[10]);Val H_138=get(L_136,&T[19],HH[11]);Val at_139=clo(C_at_141,{L_136,W_137,H_138});Val T_140=arr0();{int32_t j_144=0;for(;(double(j_144)<num(H_138));({(j_144++);})){push(T_140,arr0());{int32_t i_145=0;for(;(double(i_145)<num(W_137));({(i_145++);})){Val ch_146=Go{at_139}({iv(i_145),iv(j_144)});push(idx(T_140,j_144),(is(ch_146,T[20].v())?NIL:(wetc_131(ch_146)?T[21].v():grp_129(ch_146))));}}}}{int32_t pass_147=0;for(;(double(pass_147)<num(add(W_137,H_138)));({(pass_147++);})){int32_t left_148=0;{int32_t j_149=0;for(;(double(j_149)<num(H_138));({(j_149++);})){{int32_t i_150=0;for(;(double(i_150)<num(W_137));({(i_150++);})){if(!is(idx(idx(T_140,j_149),i_150),T[21].v())){continue;}Val best_151=NIL;{for(int32_t t8_=0;t8_<4;t8_++){int32_t di_152=(CT0[t8_]);int32_t dj_153=(CT1[t8_]);{Val v_154=idx(({Val t9_=idx(T_140,(double(j_149)+double(dj_153)));tru(t9_)?t9_:arr0();}),(double(i_150)+double(di_152)));if(((tru(v_154)&&!is(v_154,T[21].v()))&&(nil(best_151)||(m_indexOf(T[22].v(),v_154)>m_indexOf(T[22].v(),best_151))))){(best_151=v_154);}}}}if(tru(best_151)){seti(idx(T_140,j_149),i_150,m_toUpperCase(best_151));}else {(left_148++);}}}}}{int32_t j_155=0;for(;(double(j_155)<num(H_138));({(j_155++);})){{int32_t i_156=0;for(;(double(i_156)<num(W_137));({(i_156++);})){if((((tru(idx(idx(T_140,j_155),i_156))&&!is(idx(idx(T_140,j_155),i_156),T[21].v()))&&eq(idx(idx(T_140,j_155),i_156),m_toUpperCase(idx(idx(T_140,j_155),i_156))))&&!eq(idx(idx(T_140,j_155),i_156),m_toLowerCase(idx(idx(T_140,j_155),i_156))))){seti(idx(T_140,j_155),i_156,m_toLowerCase(idx(idx(T_140,j_155),i_156)));}}}}}if(!(left_148!=0)){break;}}}{int32_t j_157=0;for(;(double(j_157)<num(H_138));({(j_157++);})){{int32_t i_158=0;for(;(double(i_158)<num(W_137));({(i_158++);})){if(is(idx(idx(T_140,j_157),i_158),T[21].v())){seti(idx(T_140,j_157),i_158,T[13].v());}}}}}return set(L_136,&T[17],HH[12],obj(KS10,{W_137,H_138,at_139,T_140,clo(C_f_159,{at_139}),clo(C_f_162,{at_139})}));}
Val areaBox_165(Val A_166){if(tru(get(A_166,&T[23],HH[13]))){return get(A_166,&T[23],HH[14]);}if(tru(get(A_166,&T[24],HH[15]))){return arr({nv((num(idx(get(A_166,&T[24],HH[16]),0))-num(idx(get(A_166,&T[24],HH[17]),2)))),nv((num(idx(get(A_166,&T[24],HH[18]),1))-({Val t10_=idx(get(A_166,&T[24],HH[19]),3);tru(t10_)?num(t10_):num(idx(get(A_166,&T[24],HH[20]),2));}))),add(idx(get(A_166,&T[24],HH[21]),0),idx(get(A_166,&T[24],HH[22]),2)),add(idx(get(A_166,&T[24],HH[23]),1),({Val t11_=idx(get(A_166,&T[24],HH[24]),3);tru(t11_)?t11_:idx(get(A_166,&T[24],HH[25]),2);}))});}Val X_167=h_map(get(A_166,&T[25],HH[26]),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val p_170=a0_;return idx(p_170,0);});Val Y_168=h_map(get(A_166,&T[25],HH[27]),[&](Val a0_,int32_t a1_,Val a2_)->Val{Val p_172=a0_;return idx(p_172,1);});return arr({nv(({Buf t12_;t12_.all(X_167);bm_min(t12_);})),nv(({Buf t13_;t13_.all(Y_168);bm_min(t13_);})),nv(({Buf t14_;t14_.all(X_167);bm_max(t14_);})),nv(({Buf t15_;t15_.all(Y_168);bm_max(t15_);}))});}
bool inPoly_173(Val P_174,Val x_175,Val y_176){bool v_177=false;{int32_t i_178=0;int32_t j_179=(len(P_174)-1);for(;(i_178<len(P_174));({(j_179=(i_178++));})){Val a_180=idx(P_174,i_178);Val b_181=idx(P_174,j_179);if((((num(idx(a_180,1))>num(y_176))!=(num(idx(b_181,1))>num(y_176)))&&(num(x_175)<num(add(nv((((num(idx(b_181,0))-num(idx(a_180,0)))*(num(y_176)-num(idx(a_180,1))))/(num(idx(b_181,1))-num(idx(a_180,1))))),idx(a_180,0)))))){(v_177=!v_177);}}}return v_177;}
bool inArea_182(Val A_183,Val x_184,Val y_185){if((tru(get(A_183,&T[26],HH[28]))&&inArea_182(get(A_183,&T[26],HH[29]),x_184,y_185))){return false;}if(tru(get(A_183,&T[24],HH[30]))){return (hyp(((num(x_184)-num(idx(get(A_183,&T[24],HH[31]),0)))/num(idx(get(A_183,&T[24],HH[32]),2))),((num(y_185)-num(idx(get(A_183,&T[24],HH[33]),1)))/({Val t16_=idx(get(A_183,&T[24],HH[34]),3);tru(t16_)?num(t16_):num(idx(get(A_183,&T[24],HH[35]),2));})))<=1.0);}if(tru(get(A_183,&T[23],HH[36]))){Val t17_=get(A_183,&T[23],HH[37]);Val a_186=idx(t17_,0);Val b_187=idx(t17_,1);Val c_188=idx(t17_,2);Val d_189=idx(t17_,3);Val r_190=({Val t18_=get(A_183,&T[27],HH[38]);tru(t18_)?t18_:nv(0.0);});if(((((num(x_184)<num(a_186))||(num(y_185)<num(b_187)))||(num(x_184)>num(c_188)))||(num(y_185)>num(d_189)))){return false;}double u_191=jmax(jmax((num(add(a_186,r_190))-num(x_184)),num(add(nv((num(x_184)-num(c_188))),r_190))),0.0);double v_192=jmax(jmax((num(add(b_187,r_190))-num(y_185)),num(add(nv((num(y_185)-num(d_189))),r_190))),0.0);return ((hyp(u_191,v_192)<=num(add(r_190,nv(0.000001))))||!(tru(u_191)&&tru(v_192)));}return inPoly_173(get(A_183,&T[25],HH[39]),x_184,y_185);}
Val bounds_193(Val L_194){if(tru(get(L_194,&T[28],HH[40]))){double x0_200=1000000000.0;double x1_201=(-1000000000.0);double y0_202=1000000000.0;double y1_203=(-1000000000.0);{Val t20_=items(get(L_194,&T[28],HH[41]));for(uint32_t t19_=0;t19_<t20_.arr()->n;t19_++){Val q_204=t20_.arr()->d[t19_];{Val p_205=P2_73(idx(q_204,0),idx(q_204,1),(({Val t21_=idx(q_204,2);tru(t21_)?num(t21_):0.0;})/0.6227523687795276));(x0_200=jmin(x0_200,num(idx(p_205,0))));(x1_201=jmax(x1_201,num(idx(p_205,0))));(y0_202=jmin(y0_202,num(idx(p_205,1))));(y1_203=jmax(y1_203,num(idx(p_205,1))));}}}return obj(KS11,{nv(x0_200),nv(x1_201),nv(y0_202),nv(y1_203)});}Val I_195=grid_135(L_194);double x0_196=1000000000.0;double x1_197=(-1000000000.0);double y0_198=1000000000.0;double y1_199=(-1000000000.0);{int32_t j_206=0;for(;(double(j_206)<num(get(I_195,&T[19],HH[42])));({(j_206++);})){{int32_t i_207=0;for(;(double(i_207)<num(get(I_195,&T[18],HH[43])));({(i_207++);})){if(tru(Go{get(I_195,&T[29],HH[44])}({iv(i_207),iv(j_206)}))){{int32_t t23_[4];int32_t t24_[4];t23_[0]=i_207;t24_[0]=j_206;t23_[1]=(i_207+1);t24_[1]=j_206;t23_[2]=i_207;t24_[2]=(j_206+1);t23_[3]=(i_207+1);t24_[3]=(j_206+1);for(int32_t t22_=0;t22_<4;t22_++){int32_t a_208=t23_[t22_];int32_t b_209=t24_[t22_];{Val p_210=P2_73(iv(a_208),iv(b_209),0.0);(x0_196=jmin(x0_196,num(idx(p_210,0))));(x1_197=jmax(x1_197,num(idx(p_210,0))));(y0_198=jmin(y0_198,num(idx(p_210,1))));(y1_199=jmax(y1_199,num(idx(p_210,1))));}}}}}}}}return obj(KS11,{nv((x0_196-20.0)),nv((x1_197+20.0)),nv((y0_198-(nil(get(L_194,&T[30],HH[45]))?50.0:num(get(L_194,&T[30],HH[46]))))),nv(((y1_199+(num(depth_133(L_194))*22.0))+12.0))});}

void init_core(){












MIXED_14=newmap();









MAP_21=obj(KS0,{fnv(&F_f_116)});

GROUND_22=obj(KS1,{arrc(0,3),arrc(3,3),arrc(6,3),arrc(9,3),arrc(12,3),arrc(15,3),arrc(18,3),arrc(21,3),arrc(24,3)});

BIOME_23=obj(KS2,{obj(KS3,{nv(1.0),cor(0x74e3e4),cor(0x33b9dc),arrc(27,3),cor(0x5fd6ea),cor(0x35b7d9),cor(0xfff0c4),cor(0xe2c487),T[0].v()}),obj(KS4,{cor(0x86daf3),cor(0x56b9e9),arrc(30,3),cor(0x5cc4f0),cor(0x43a9de),cor(0xf6e0ac),cor(0xd8b675),T[1].v(),obj(KS5,{arrc(33,3),arrc(36,3),arrc(39,3)})}),obj(KS4,{cor(0x6fb6c0),cor(0x3f8b9e),arrc(42,3),cor(0x58b9c9),cor(0x3c97ab),cor(0xeedcaa),cor(0xc3a46a),T[2].v(),obj(KS6,{arrc(45,3),arrc(48,3),arrc(48,3)})}),obj(KS4,{cor(0x100b16),cor(0x08050c),arrc(51,3),cor(0x2f5a78),cor(0x22445e),cor(0x8f8577),cor(0x6c6358),T[3].v(),obj(KS7,{arrc(54,3),arrc(57,3)})}),obj(KS8,{nv(1.0),cor(0xa9dcf7),cor(0xe7f5ff),arrc(60,3),cor(0x5cc4f0),cor(0x43a9de),cor(0xf7e6b8),cor(0xd4b67c),T[4].v(),obj(KS9,{arrc(63,3),arrc(66,3),arrc(69,3)})})});











}
