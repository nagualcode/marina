// made by nativo/conversor from html/fonte/cenas.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[129];
Val CENAS_73=U;static Raiz R_CENAS_73(&CENAS_73);
Val D3_12535=U;static Raiz R_D3_12535(&D3_12535);
Val QUEM_12538=U;static Raiz R_QUEM_12538(&QUEM_12538);
Val POSES_12539=U;static Raiz R_POSES_12539(&POSES_12539);
Val PODE_12540=U;static Raiz R_PODE_12540(&PODE_12540);
Val FORA_12546=U;static Raiz R_FORA_12546(&FORA_12546);
Val COISAS_12548=U;static Raiz R_COISAS_12548(&COISAS_12548);
Val PAGINAS_12551=U;static Raiz R_PAGINAS_12551(&PAGINAS_12551);
Val TELA_12552=U;static Raiz R_TELA_12552(&TELA_12552);
Val FEITOS_12555=U;static Raiz R_FEITOS_12555(&FEITOS_12555);
Val PALCO_12560=U;static Raiz R_PALCO_12560(&PALCO_12560);

static Val C_f_12621(Fn* self,const Val* a,int n){Val a_12622=(n>0?a[0]:U);Val c_12623=(n>1?a[1]:U);if((len(get(TELA_12552,&T[1353],HH[126]))<3)){push(get(TELA_12552,&T[1353],HH[127]),arr({a_12622,c_12623}));}return U;}
static Fn F_f_12621=fixo(C_f_12621);
static Val C_f_12620(Fn* self,const Val* a,int n){return obj(KS697,{fnv(&F_f_12621)});}
static Fn F_f_12620=fixo(C_f_12620);
static Val C_f_12619(Fn* self,const Val* a,int n){j_inc(TELA_12552,&T[1354],HH[125],1,false);return U;}
static Fn F_f_12619=fixo(C_f_12619);
static Val C_f_12606(Fn* self,const Val* a,int n){Val k_12605=self->c[0];Val p_12607=(n>0?a[0]:U);return Go{idx(MAQUETES_64,k_12605)}({p_12607});}
static Val C_f_12599(Fn* self,const Val* a,int n){return nv(0.0);}
static Fn F_f_12599=fixo(C_f_12599);

Val pode_12563(Val quem_12564){return ((tru(idx(QUEM_12538,quem_12564))&&!nil(idx(PODE_12540,quem_12564)))?j_text({idx(PODE_12540,quem_12564),T[1347].v()}):NIL);}
static Val W_pode_12563(Fn*,const Val* a,int n){return pode_12563((n>0?a[0]:U));}
Fn F_pode_12563=fixo(W_pode_12563);
Val novo_12565(Val quem_12566,Val o_12567){Val q_12568=idx(QUEM_12538,quem_12566);Val e_12569=oas{({Val t2336_=objn(KS692,15);Val* q=t2336_.obj()->v;q[0]=nv(0.0);q[1]=nv(0.0);q[2]=nv(0.0);q[3]=arrc(456,2);q[4]=nv(0.0);q[5]=nv(0.0);q[6]=T[752].v();q[7]=nv(1.0);q[8]=nv(0.0);q[9]=nv(0.0);q[10]=T[1287].v();q[11]=quem_12566;q[12]=quem_12566;q[13]=(tru(q_12568)?get(q_12568,&T[11],HH[38]):fnv(&F_draw_8397));q[14]=NIL;t2336_;})}({(tru(q_12568)?get(q_12568,&T[1348],HH[39]):q_12568),o_12567});if(tru(get(e_12569,&T[753],HH[40]))){springs_8150(e_12569,nv(0.0),G_65,bv(true));}return e_12569;}
static Val W_novo_12565(Fn*,const Val* a,int n){return novo_12565((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_novo_12565=fixo(W_novo_12565);
Val pose_12570(Val e_12571,Val nome_12572){if(tru(get(e_12571,&T[1349],HH[41]))){{Val t2338_=okeys(get(e_12571,&T[1349],HH[42]));for(uint32_t t2339_=0;t2339_<t2338_.arr()->n;t2339_++){Val k_12575=t2338_.arr()->d[t2339_];seti(e_12571,k_12575,(is(k_12575,T[970].v())?T[752].v():(is(k_12575,T[1142].v())?nv((-9.0)):nv(0.0))));}}}Val P_12573=idx(POSES_12539,get(e_12571,&T[1350],HH[43]));Val q_12574=(tru(P_12573)?idx(P_12573,nome_12572):P_12573);set(e_12571,&T[1349],HH[44],(tru(q_12574)?q_12574:NIL));if(tru(q_12574)){set(e_12571,&T[970],HH[45],T[752].v());oas{e_12571}({q_12574});}else {set(e_12571,&T[970],HH[46],nome_12572);}return U;}
static Val W_pose_12570(Fn*,const Val* a,int n){return pose_12570((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_pose_12570=fixo(W_pose_12570);
Val molas_12576(Val e_12577,Val dt_12578,Val x_12579,Val y_12580,Val z_12581,Val yaw_12582){set(e_12577,&T[982],HH[47],yaw_12582);Val L_12583=get(e_12577,&T[1025],HH[48]);Val x0_12584=(tru(L_12583)?nv(num(idx(L_12583,0))):x_12579);Val y0_12585=(tru(L_12583)?nv(num(idx(L_12583,1))):y_12580);Val z0_12586=(tru(L_12583)?nv(num(idx(L_12583,2))):z_12581);bool longe_12587=(!tru(L_12583)||(((std::fabs((num(x_12579)-num(x0_12584)))+std::fabs((num(y_12580)-num(y0_12585))))+std::fabs((num(z_12581)-num(z0_12586))))>jmax(0.9,(num(dt_12578)*7.0))));double n_12588=(longe_12587?1.0:jmax(1.0,std::ceil(((jmin(num(dt_12578),1.0)/0.034)-0.001))));{int32_t i_12589=1;for(;(double(i_12589)<=n_12588);({(i_12589++);})){double u_12590=(double(i_12589)/n_12588);set(e_12577,&T[109],HH[49],add(x0_12584,nv(((num(x_12579)-num(x0_12584))*u_12590))));set(e_12577,&T[171],HH[50],add(y0_12585,nv(((num(y_12580)-num(y0_12585))*u_12590))));set(e_12577,&T[721],HH[51],add(z0_12586,nv(((num(z_12581)-num(z0_12586))*u_12590))));springs_8150(e_12577,nv((num(dt_12578)/n_12588)),G_65,bv(longe_12587));}}set(e_12577,&T[109],HH[55],set(e_12577,&T[171],HH[54],set(e_12577,&T[721],HH[53],set(e_12577,&T[982],HH[52],nv(0.0)))));return U;}
Val passa_12591(Val e_12592,Val dt_12593,Val v_12594,Val x_12595,Val y_12596,Val z_12597,Val yaw_12598){set(e_12592,&T[969],HH[56],bv((num(v_12594)>0.05)));set(e_12592,&T[973],HH[57],((num(v_12594)>3.1)?nv(1.0):nv(0.0)));({Val t2342_=e_12592;set(t2342_,&T[972],HH[60],add(get(t2342_,&T[972],HH[58]),nv(((num(v_12594)*num(dt_12593))*(tru(get(e_12592,&T[973],HH[59]))?1.25:1.55)))));});if(is(get(e_12592,&T[1350],HH[61]),T[1179].v())){set(e_12592,&T[1175],HH[64],nv(jmax(0.0,jmin(1.0,num(add(get(e_12592,&T[1175],HH[62]),(tru(get(e_12592,&T[1351],HH[63]))?nv((num(dt_12593)*1.3)):nv(((-num(dt_12593))*0.9)))))))));}if(tru(get(e_12592,&T[753],HH[65]))){molas_12576(e_12592,dt_12593,x_12595,y_12596,z_12597,yaw_12598);}if(tru(get(e_12592,&T[1352],HH[66]))){idle_8143(e_12592,dt_12593,G_65);}return U;}
static Val W_passa_12591(Fn*,const Val* a,int n){return passa_12591((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U),(n>3?a[3]:U),(n>4?a[4]:U),(n>5?a[5]:U),(n>6?a[6]:U));}
Fn F_passa_12591=fixo(W_passa_12591);
Val alguem_12600(Val p_12601,Val e_12602,Val fora_12603){Val g_12604=G_65;if(tru(fora_12603)){set(FORA_12546,&T[54],HH[68],get(G_65,&T[54],HH[67]));set(FORA_12546,&T[724],HH[70],get(G_65,&T[724],HH[69]));(g_12604=FORA_12546);}Go{get(e_12602,&T[11],HH[71])}({p_12601,e_12602,g_12604,obj(KS573,{get(e_12602,&T[979],HH[72])})});return U;}
static Val W_alguem_12600(Fn*,const Val* a,int n){return alguem_12600((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_alguem_12600=fixo(W_alguem_12600);
Val coisa_12608(Val nome_12610,Val item_12611,Val t_12612){Val f_12613=idx(COISAS_12548,nome_12610);if(tru(f_12613)){Go{f_12613}({PENV,t_12612,G_65});}else {if(tru(item_12611)){draw_1965(item_12611,t_12612);}}return U;}
static Val W_coisa_12608(Fn*,const Val* a,int n){return coisa_12608((n>1?a[1]:U),(n>2?a[2]:U),(n>3?a[3]:U));}
Fn F_coisa_12608=fixo(W_coisa_12608);
bool tem_12614(Val nome_12615,Val item_12616){return (!!tru(idx(COISAS_12548,nome_12615))||(!!tru(item_12616)&&!!tru(idx(D_1816,item_12616))));}
static Val W_tem_12614(Fn*,const Val* a,int n){return bv(tem_12614((n>0?a[0]:U),(n>1?a[1]:U)));}
Fn F_tem_12614=fixo(W_tem_12614);
Val nada_12617(){return U;}
static Val W_nada_12617(Fn*,const Val* a,int n){return nada_12617();}
Fn F_nada_12617=fixo(W_nada_12617);
Val pagina_12624(Val p_12625,Val nome_12626,Val t_12627){set(TELA_12552,&T[1353],HH[73],arr0());set(TELA_12552,&T[1354],HH[74],nv(0.0));Go{idx(PAGINAS_12551,nome_12626)}({TELA_12552,nv(1.5),nv(1.0),t_12627});return obj(KS693,{get(TELA_12552,&T[1353],HH[75]),bv((num(get(TELA_12552,&T[1354],HH[76]))>8.0)),idx(foto_251,0)});}
static Val W_pagina_12624(Fn*,const Val* a,int n){return pagina_12624((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_pagina_12624=fixo(W_pagina_12624);
Val jogo_12628(Val nome_12629){Val f_12630=idx(FEITOS_12555,nome_12629);Val o_12631=(tru(f_12630)?Go{f_12630}({}):idx(JOGOS_61,nome_12629));if(!tru(o_12631)){return NIL;}Val st_12632=obj(KS694,{m_fill(arrn(jmax(1.0,num(get(o_12631,&T[801],HH[77])))),nv((-9.0))),nv(0.0),nv(0.0),nv(0.0),arrc(631,5),T[999].v(),nv(0.0),nv((-1.0)),nv((-9.0)),nv((-9.0)),get(G_65,&T[54],HH[78]),nv((-9.0))});{Val t2345_=items(CH_10395);for(uint32_t t2344_=0;t2344_<t2345_.arr()->n;t2344_++){Val q_12633=t2345_.arr()->d[t2344_];set(q_12633,&T[789],HH[80],set(q_12633,&T[719],HH[79],nv(0.0)));}}{Val t2347_=items(BELL_4812);for(uint32_t t2346_=0;t2346_<t2347_.arr()->n;t2346_++){Val q_12634=t2347_.arr()->d[t2346_];set(q_12634,&T[789],HH[82],set(q_12634,&T[719],HH[81],nv(0.0)));}}{Val t2349_=items(CH_10395);for(uint32_t t2348_=0;t2348_<t2349_.arr()->n;t2348_++){Val q_12635=t2349_.arr()->d[t2348_];set(q_12635,&T[830],HH[83],nv((-9.0)));}}{Val t2351_=items(BELL_4812);for(uint32_t t2350_=0;t2350_<t2351_.arr()->n;t2350_++){Val q_12636=t2351_.arr()->d[t2350_];set(q_12636,&T[830],HH[84],nv((-9.0)));}}return obj(KS695,{nome_12629,o_12631,st_12632});}
static Val W_jogo_12628(Fn*,const Val* a,int n){return jogo_12628((n>0?a[0]:U));}
Fn F_jogo_12628=fixo(W_jogo_12628);
Val medida_12637(Val o_12638,Val k_12639){Val v_12640=idx(get(o_12638,&T[853],HH[85]),k_12639);return (is(j_typeof(v_12640),T[9].v())?Go{v_12640}({bv(true)}):(tru(v_12640)?v_12640:nv(0.0)));}
Val jogoDados_12641(Val s_12642){Val o_12643=get(s_12642,&T[15],HH[86]);Val pos_12644=arr0();{int32_t i_12645=0;for(;(double(i_12645)<num(get(o_12643,&T[801],HH[87])));({(i_12645++);})){push(pos_12644,Go{get(o_12643,&T[1355],HH[88])}({iv(i_12645),get(s_12642,&T[792],HH[89])}));}}return obj(KS696,{get(o_12643,&T[801],HH[90]),medida_12637(o_12643,T[14].v()),medida_12637(o_12643,T[693].v()),medida_12637(o_12643,T[158].v()),medida_12637(o_12643,T[1356].v()),medida_12637(o_12643,T[1357].v()),medida_12637(o_12643,T[364].v()),medida_12637(o_12643,T[1310].v()),({Val t2354_=get(get(o_12643,&T[853],HH[91]),&T[1358],HH[92]);tru(t2354_)?t2354_:NIL;}),pos_12644,get(o_12643,&T[712],HH[93])});}
static Val W_jogoDados_12641(Fn*,const Val* a,int n){return jogoDados_12641((n>0?a[0]:U));}
Fn F_jogoDados_12641=fixo(W_jogoDados_12641);
Val acende_12646(Val s_12647,Val k_12648){Val st_12649=get(s_12647,&T[792],HH[94]);if(((num(k_12648)<0.0)||(num(k_12648)>=num(get(get(s_12647,&T[15],HH[95]),&T[801],HH[96]))))){set(st_12649,&T[1217],HH[97],NIL);return U;}seti(get(st_12649,&T[684],HH[98]),k_12648,get(G_65,&T[54],HH[99]));set(st_12649,&T[1217],HH[100],k_12648);j_inc(st_12649,&T[1359],HH[101],1,false);if((tru(idx(CH_10395,k_12648))&&is(get(s_12647,&T[1360],HH[102]),T[254].v()))){({Val t2355_=idx(CH_10395,k_12648);set(t2355_,&T[719],HH[104],add(get(t2355_,&T[719],HH[103]),nv((2.6*(tru(mod(num(k_12648),2.0))?1.0:(-1.0))))));});set(idx(CH_10395,k_12648),&T[830],HH[106],get(G_65,&T[54],HH[105]));}if((tru(idx(BELL_4812,k_12648))&&is(get(s_12647,&T[1360],HH[107]),T[1361].v()))){({Val t2357_=idx(BELL_4812,k_12648);set(t2357_,&T[719],HH[109],add(get(t2357_,&T[719],HH[108]),nv((3.4*(tru(mod(num(k_12648),2.0))?1.0:(-1.0))))));});set(idx(BELL_4812,k_12648),&T[830],HH[111],get(G_65,&T[54],HH[110]));}return U;}
static Val W_acende_12646(Fn*,const Val* a,int n){return acende_12646((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_acende_12646=fixo(W_acende_12646);
Val jogoDesenha_12650(Val p_12651,Val s_12652,Val dt_12653){{Val t2360_=items(CH_10395);for(uint32_t t2359_=0;t2359_<t2360_.arr()->n;t2359_++){Val q_12655=t2360_.arr()->d[t2359_];{({Val t2361_=q_12655;set(t2361_,&T[719],HH[115],add(get(t2361_,&T[719],HH[112]),nv(((((-num(get(q_12655,&T[789],HH[113])))*30.0)-(num(get(q_12655,&T[719],HH[114]))*1.6))*num(dt_12653)))));});set(q_12655,&T[789],HH[118],nv(jmax((-0.6),jmin(0.6,num(add(get(q_12655,&T[789],HH[116]),nv((num(get(q_12655,&T[719],HH[117]))*num(dt_12653)))))))));}}}bellTick_5074(dt_12653);Val era_12654=get(G_65,&T[853],HH[119]);set(G_65,&T[853],HH[120],PALCO_12560);Go{get(get(s_12652,&T[15],HH[121]),&T[818],HH[122])}({p_12651,G_65,get(s_12652,&T[792],HH[123])});set(G_65,&T[853],HH[124],era_12654);return U;}
static Val W_jogoDesenha_12650(Fn*,const Val* a,int n){return jogoDesenha_12650((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_jogoDesenha_12650=fixo(W_jogoDesenha_12650);
Val ar_12656(){return draw_10341(G_65);}
static Val W_ar_12656(Fn*,const Val* a,int n){return ar_12656();}
Fn F_ar_12656=fixo(W_ar_12656);

void init_cenas(){
D3_12535=get(ALIEN3_47,&T[1325],HH[0]);

QUEM_12538=({Val t2330_=objn(KS662,50);Val* q=t2330_.obj()->v;q[0]=obj(KS663,{fnv(&F_cat_8414)});q[1]=obj(KS664,{fnv(&F_cat_8414),objc(KS665,11494,1)});q[2]=obj(KS663,{fnv(&F_mochibu_8889)});q[3]=obj(KS663,{fnv(&F_hen_8593)});q[4]=obj(KS663,{fnv(&F_dog_8630)});q[5]=obj(KS663,{fnv(&F_sparrow_8648)});q[6]=obj(KS663,{fnv(&F_fox_8758)});q[7]=obj(KS663,{fnv(&F_tortoise_8723)});q[8]=obj(KS664,{fnv(&F_frog_8668),objc(KS666,1870,1)});q[9]=obj(KS663,{fnv(&F_hedgehog_8687)});q[10]=obj(KS663,{fnv(&F_crab_8702)});q[11]=obj(KS663,{fnv(&F_bat_8659)});q[12]=obj(KS663,{fnv(&F_goat_8612)});q[13]=obj(KS663,{fnv(&F_sopro_8787)});q[14]=obj(KS663,{fnv(&F_luminho_8777)});q[15]=obj(KS664,{fnv(&F_duck_8678),objc(KS667,6530,1)});q[16]=obj(KS663,{fnv(&F_owlNap_8835)});q[17]=obj(KS663,{fnv(&F_cartDraw_10570)});q[18]=obj(KS664,{fnv(&F_draw_8397),objc(KS668,11495,1)});q[19]=obj(KS664,{fnv(&F_draw_8397),objc(KS668,11496,1)});q[20]=obj(KS664,{fnv(&F_draw_8397),objc(KS669,6530,1)});q[21]=obj(KS663,{get(ALIEN_46,&T[1326],HH[1])});q[22]=obj(KS663,{get(ALIEN_46,&T[1327],HH[2])});q[23]=obj(KS663,{get(ALIEN_46,&T[1328],HH[3])});q[24]=obj(KS663,{get(ALIEN_46,&T[1281],HH[4])});q[25]=obj(KS663,{get(ALIEN_46,&T[1329],HH[5])});q[26]=obj(KS663,{get(ALIEN_46,&T[1330],HH[6])});q[27]=obj(KS663,{get(ALIEN_46,&T[1331],HH[7])});q[28]=obj(KS663,{get(ALIEN_46,&T[1280],HH[8])});q[29]=obj(KS663,{get(ALIEN_46,&T[1307],HH[9])});q[30]=obj(KS663,{get(ALIEN_46,&T[1332],HH[10])});q[31]=obj(KS663,{get(ALIEN_46,&T[1154],HH[11])});q[32]=obj(KS664,{get(ALIEN_46,&T[1157],HH[12]),objc(KS670,11497,2)});q[33]=obj(KS663,{get(ALIEN_46,&T[1333],HH[13])});q[34]=obj(KS664,{get(ALIEN_46,&T[1160],HH[14]),objc(KS671,7929,1)});q[35]=obj(KS663,{get(ALIEN_46,&T[1165],HH[15])});q[36]=obj(KS664,{get(ALIEN_46,&T[1168],HH[16]),objc(KS672,11499,1)});q[37]=obj(KS664,{get(ALIEN_46,&T[1163],HH[17]),objc(KS673,6530,1)});q[38]=obj(KS663,{get(D3_12535,&T[1334],HH[18])});q[39]=obj(KS663,{get(D3_12535,&T[1176],HH[19])});q[40]=obj(KS663,{get(D3_12535,&T[1335],HH[20])});q[41]=obj(KS663,{get(D3_12535,&T[1336],HH[21])});q[42]=obj(KS664,{get(D3_12535,&T[1179],HH[22]),objc(KS674,1870,1)});q[43]=obj(KS663,{get(DRAW_9680,&T[1337],HH[23])});q[44]=obj(KS663,{get(DRAW_9680,&T[1258],HH[24])});q[45]=obj(KS663,{get(DRAW_9680,&T[1338],HH[25])});q[46]=obj(KS663,{get(DRAW_9680,&T[1253],HH[26])});q[47]=obj(KS663,{get(DRAW_9680,&T[1339],HH[27])});q[48]=obj(KS663,{get(DRAW_9977,&T[1340],HH[28])});q[49]=obj(KS663,{get(DRAW_9977,&T[1260],HH[29])});t2330_;});

POSES_12539=obj(KS675,{obj(KS676,{objc(KS676,11500,1)}),obj(KS677,{objc(KS576,11501,1),objc(KS678,11502,2)}),obj(KS679,{objc(KS323,6530,1)}),obj(KS679,{objc(KS323,6530,1)}),obj(KS679,{objc(KS323,6530,1)}),obj(KS667,{objc(KS667,6530,1)}),obj(KS680,{objc(KS680,6530,1)}),obj(KS679,{objc(KS679,6530,1)}),obj(KS681,{objc(KS681,11500,1)}),obj(KS682,{objc(KS683,6530,1)}),obj(KS674,{objc(KS684,6530,1)})});

PODE_12540=objc(KS685,11504,47);







FORA_12546=obj(KS686,{nv(0.0),nv(0.016),NIL,NIL,fnv(&F_f_12599),nv(0.0),NIL});


COISAS_12548=TRECO_50;

{Val t2332_=items(okeys(MAQUETES_64));for(uint32_t t2331_=0;t2331_<t2332_.arr()->n;t2331_++){Val k_12605=t2332_.arr()->d[t2331_];seti(COISAS_12548,j_text({T[1341].v(),k_12605}),clo(C_f_12606,{k_12605}));}}



PAGINAS_12551=({Val t2333_=objn(KS687,30);Val* q=t2333_.obj()->v;q[0]=fnv(&F_hill_10798);q[1]=fnv(&F_window1_10838);q[2]=fnv(&F_asleep_10863);q[3]=fnv(&F_fly_10886);q[4]=fnv(&F_bed_10896);q[5]=get(CARDS3_58,&T[1342],HH[30]);q[6]=get(CARDS3_58,&T[1343],HH[31]);q[7]=get(CARDS3_58,&T[1344],HH[32]);q[8]=get(CARDS3_58,&T[1345],HH[33]);q[9]=get(CARDS3_58,&T[1323],HH[34]);q[10]=get(CARDS3_58,&T[1346],HH[35]);q[11]=fnv(&F_escada_11097);q[12]=fnv(&F_convite_11121);q[13]=fnv(&F_chegada4_11137);q[14]=fnv(&F_noite4_11145);q[15]=fnv(&F_podio4_11180);q[16]=fnv(&F_festa4_11197);q[17]=fnv(&F_mapa4_11218);q[18]=fnv(&F_fita4_11230);q[19]=fnv(&F_voo4_11251);q[20]=fnv(&F_casa5_11393);q[21]=fnv(&F_choro5_11419);q[22]=fnv(&F_cha5_11441);q[23]=fnv(&F_torre5_11460);q[24]=fnv(&F_caminho5_11478);q[25]=fnv(&F_surpresa5_11494);q[26]=fnv(&F_bolo5_11520);q[27]=fnv(&F_foto5_11536);q[28]=fnv(&F_capa_11348);q[29]=fnv(&F_natal_11365);t2333_;});

TELA_12552=obj(KS688,{arr0(),nv(0.0)});

{for(int32_t t2334_=0;t2334_<14;t2334_++){Val k_12618=PV[11551+t2334_];seti(TELA_12552,k_12618,fnv(&F_nada_12617));}}
set(TELA_12552,&T[1234],HH[36],fnv(&F_f_12619));
set(TELA_12552,&T[1226],HH[37],fnv(&F_f_12620));

FEITOS_12555=obj(KS689,{fnv(&F_musicbox_10491),fnv(&F_cook_10543),fnv(&F_frogs_10566),fnv(&F_chimesPlay_10458),fnv(&F_dance_10632),fnv(&F_bells_10679)});






PALCO_12560=objc(KS690,11565,2);




CENAS_73=({Val t2335_=objn(KS691,16);Val* q=t2335_.obj()->v;q[0]=QUEM_12538;q[1]=COISAS_12548;q[2]=PAGINAS_12551;q[3]=fnv(&F_pode_12563);q[4]=fnv(&F_novo_12565);q[5]=fnv(&F_pose_12570);q[6]=fnv(&F_passa_12591);q[7]=fnv(&F_alguem_12600);q[8]=fnv(&F_coisa_12608);q[9]=fnv(&F_tem_12614);q[10]=fnv(&F_pagina_12624);q[11]=fnv(&F_jogo_12628);q[12]=fnv(&F_jogoDados_12641);q[13]=fnv(&F_acende_12646);q[14]=fnv(&F_jogoDesenha_12650);q[15]=fnv(&F_ar_12656);t2335_;});

}
