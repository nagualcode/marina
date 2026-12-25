// made by nativo/conversor from html/fonte/cenas.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[129];
Val CENAS_73=U;static Raiz R_CENAS_73(&CENAS_73);
Val D3_12527=U;static Raiz R_D3_12527(&D3_12527);
Val QUEM_12530=U;static Raiz R_QUEM_12530(&QUEM_12530);
Val POSES_12531=U;static Raiz R_POSES_12531(&POSES_12531);
Val PODE_12532=U;static Raiz R_PODE_12532(&PODE_12532);
Val FORA_12538=U;static Raiz R_FORA_12538(&FORA_12538);
Val COISAS_12540=U;static Raiz R_COISAS_12540(&COISAS_12540);
Val PAGINAS_12543=U;static Raiz R_PAGINAS_12543(&PAGINAS_12543);
Val TELA_12544=U;static Raiz R_TELA_12544(&TELA_12544);
Val FEITOS_12547=U;static Raiz R_FEITOS_12547(&FEITOS_12547);
Val PALCO_12552=U;static Raiz R_PALCO_12552(&PALCO_12552);

static Val C_f_12613(Fn* self,const Val* a,int n){Val a_12614=(n>0?a[0]:U);Val c_12615=(n>1?a[1]:U);if((len(get(TELA_12544,&T[1351],HH[126]))<3)){push(get(TELA_12544,&T[1351],HH[127]),arr({a_12614,c_12615}));}return U;}
static Fn F_f_12613=fixo(C_f_12613);
static Val C_f_12612(Fn* self,const Val* a,int n){return obj(KS697,{fnv(&F_f_12613)});}
static Fn F_f_12612=fixo(C_f_12612);
static Val C_f_12611(Fn* self,const Val* a,int n){j_inc(TELA_12544,&T[1352],HH[125],1,false);return U;}
static Fn F_f_12611=fixo(C_f_12611);
static Val C_f_12598(Fn* self,const Val* a,int n){Val k_12597=self->c[0];Val p_12599=(n>0?a[0]:U);return Go{idx(MAQUETES_64,k_12597)}({p_12599});}
static Val C_f_12591(Fn* self,const Val* a,int n){return nv(0.0);}
static Fn F_f_12591=fixo(C_f_12591);

Val pode_12555(Val quem_12556){return ((tru(idx(QUEM_12530,quem_12556))&&!nil(idx(PODE_12532,quem_12556)))?j_text({idx(PODE_12532,quem_12556),T[1345].v()}):NIL);}
static Val W_pode_12555(Fn*,const Val* a,int n){return pode_12555((n>0?a[0]:U));}
Fn F_pode_12555=fixo(W_pode_12555);
Val novo_12557(Val quem_12558,Val o_12559){Val q_12560=idx(QUEM_12530,quem_12558);Val e_12561=oas{({Val t2335_=objn(KS692,15);Val* q=t2335_.obj()->v;q[0]=nv(0.0);q[1]=nv(0.0);q[2]=nv(0.0);q[3]=arrc(456,2);q[4]=nv(0.0);q[5]=nv(0.0);q[6]=T[752].v();q[7]=nv(1.0);q[8]=nv(0.0);q[9]=nv(0.0);q[10]=T[1287].v();q[11]=quem_12558;q[12]=quem_12558;q[13]=(tru(q_12560)?get(q_12560,&T[11],HH[38]):fnv(&F_draw_8397));q[14]=NIL;t2335_;})}({(tru(q_12560)?get(q_12560,&T[1346],HH[39]):q_12560),o_12559});if(tru(get(e_12561,&T[753],HH[40]))){springs_8150(e_12561,nv(0.0),G_65,bv(true));}return e_12561;}
static Val W_novo_12557(Fn*,const Val* a,int n){return novo_12557((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_novo_12557=fixo(W_novo_12557);
Val pose_12562(Val e_12563,Val nome_12564){if(tru(get(e_12563,&T[1347],HH[41]))){{Val t2337_=okeys(get(e_12563,&T[1347],HH[42]));for(uint32_t t2338_=0;t2338_<t2337_.arr()->n;t2338_++){Val k_12567=t2337_.arr()->d[t2338_];seti(e_12563,k_12567,(is(k_12567,T[970].v())?T[752].v():(is(k_12567,T[1142].v())?nv((-9.0)):nv(0.0))));}}}Val P_12565=idx(POSES_12531,get(e_12563,&T[1348],HH[43]));Val q_12566=(tru(P_12565)?idx(P_12565,nome_12564):P_12565);set(e_12563,&T[1347],HH[44],(tru(q_12566)?q_12566:NIL));if(tru(q_12566)){set(e_12563,&T[970],HH[45],T[752].v());oas{e_12563}({q_12566});}else {set(e_12563,&T[970],HH[46],nome_12564);}return U;}
static Val W_pose_12562(Fn*,const Val* a,int n){return pose_12562((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_pose_12562=fixo(W_pose_12562);
Val molas_12568(Val e_12569,Val dt_12570,Val x_12571,Val y_12572,Val z_12573,Val yaw_12574){set(e_12569,&T[982],HH[47],yaw_12574);Val L_12575=get(e_12569,&T[1025],HH[48]);Val x0_12576=(tru(L_12575)?nv(num(idx(L_12575,0))):x_12571);Val y0_12577=(tru(L_12575)?nv(num(idx(L_12575,1))):y_12572);Val z0_12578=(tru(L_12575)?nv(num(idx(L_12575,2))):z_12573);bool longe_12579=(!tru(L_12575)||(((std::fabs((num(x_12571)-num(x0_12576)))+std::fabs((num(y_12572)-num(y0_12577))))+std::fabs((num(z_12573)-num(z0_12578))))>jmax(0.9,(num(dt_12570)*7.0))));double n_12580=(longe_12579?1.0:jmax(1.0,std::ceil(((jmin(num(dt_12570),1.0)/0.034)-0.001))));{int32_t i_12581=1;for(;(double(i_12581)<=n_12580);({(i_12581++);})){double u_12582=(double(i_12581)/n_12580);set(e_12569,&T[109],HH[49],add(x0_12576,nv(((num(x_12571)-num(x0_12576))*u_12582))));set(e_12569,&T[171],HH[50],add(y0_12577,nv(((num(y_12572)-num(y0_12577))*u_12582))));set(e_12569,&T[721],HH[51],add(z0_12578,nv(((num(z_12573)-num(z0_12578))*u_12582))));springs_8150(e_12569,nv((num(dt_12570)/n_12580)),G_65,bv(longe_12579));}}set(e_12569,&T[109],HH[55],set(e_12569,&T[171],HH[54],set(e_12569,&T[721],HH[53],set(e_12569,&T[982],HH[52],nv(0.0)))));return U;}
Val passa_12583(Val e_12584,Val dt_12585,Val v_12586,Val x_12587,Val y_12588,Val z_12589,Val yaw_12590){set(e_12584,&T[969],HH[56],bv((num(v_12586)>0.05)));set(e_12584,&T[973],HH[57],((num(v_12586)>3.1)?nv(1.0):nv(0.0)));({Val t2341_=e_12584;set(t2341_,&T[972],HH[60],add(get(t2341_,&T[972],HH[58]),nv(((num(v_12586)*num(dt_12585))*(tru(get(e_12584,&T[973],HH[59]))?1.25:1.55)))));});if(is(get(e_12584,&T[1348],HH[61]),T[1179].v())){set(e_12584,&T[1175],HH[64],nv(jmax(0.0,jmin(1.0,num(add(get(e_12584,&T[1175],HH[62]),(tru(get(e_12584,&T[1349],HH[63]))?nv((num(dt_12585)*1.3)):nv(((-num(dt_12585))*0.9)))))))));}if(tru(get(e_12584,&T[753],HH[65]))){molas_12568(e_12584,dt_12585,x_12587,y_12588,z_12589,yaw_12590);}if(tru(get(e_12584,&T[1350],HH[66]))){idle_8143(e_12584,dt_12585,G_65);}return U;}
static Val W_passa_12583(Fn*,const Val* a,int n){return passa_12583((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U),(n>3?a[3]:U),(n>4?a[4]:U),(n>5?a[5]:U),(n>6?a[6]:U));}
Fn F_passa_12583=fixo(W_passa_12583);
Val alguem_12592(Val p_12593,Val e_12594,Val fora_12595){Val g_12596=G_65;if(tru(fora_12595)){set(FORA_12538,&T[54],HH[68],get(G_65,&T[54],HH[67]));set(FORA_12538,&T[724],HH[70],get(G_65,&T[724],HH[69]));(g_12596=FORA_12538);}Go{get(e_12594,&T[11],HH[71])}({p_12593,e_12594,g_12596,obj(KS573,{get(e_12594,&T[979],HH[72])})});return U;}
static Val W_alguem_12592(Fn*,const Val* a,int n){return alguem_12592((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_alguem_12592=fixo(W_alguem_12592);
Val coisa_12600(Val nome_12602,Val item_12603,Val t_12604){Val f_12605=idx(COISAS_12540,nome_12602);if(tru(f_12605)){Go{f_12605}({PENV,t_12604,G_65});}else {if(tru(item_12603)){draw_1965(item_12603,t_12604);}}return U;}
static Val W_coisa_12600(Fn*,const Val* a,int n){return coisa_12600((n>1?a[1]:U),(n>2?a[2]:U),(n>3?a[3]:U));}
Fn F_coisa_12600=fixo(W_coisa_12600);
bool tem_12606(Val nome_12607,Val item_12608){return (!!tru(idx(COISAS_12540,nome_12607))||(!!tru(item_12608)&&!!tru(idx(D_1816,item_12608))));}
static Val W_tem_12606(Fn*,const Val* a,int n){return bv(tem_12606((n>0?a[0]:U),(n>1?a[1]:U)));}
Fn F_tem_12606=fixo(W_tem_12606);
Val nada_12609(){return U;}
static Val W_nada_12609(Fn*,const Val* a,int n){return nada_12609();}
Fn F_nada_12609=fixo(W_nada_12609);
Val pagina_12616(Val p_12617,Val nome_12618,Val t_12619){set(TELA_12544,&T[1351],HH[73],arr0());set(TELA_12544,&T[1352],HH[74],nv(0.0));Go{idx(PAGINAS_12543,nome_12618)}({TELA_12544,nv(1.5),nv(1.0),t_12619});return obj(KS693,{get(TELA_12544,&T[1351],HH[75]),bv((num(get(TELA_12544,&T[1352],HH[76]))>8.0)),idx(foto_251,0)});}
static Val W_pagina_12616(Fn*,const Val* a,int n){return pagina_12616((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_pagina_12616=fixo(W_pagina_12616);
Val jogo_12620(Val nome_12621){Val f_12622=idx(FEITOS_12547,nome_12621);Val o_12623=(tru(f_12622)?Go{f_12622}({}):idx(JOGOS_61,nome_12621));if(!tru(o_12623)){return NIL;}Val st_12624=obj(KS694,{m_fill(arrn(jmax(1.0,num(get(o_12623,&T[801],HH[77])))),nv((-9.0))),nv(0.0),nv(0.0),nv(0.0),arrc(631,5),T[999].v(),nv(0.0),nv((-1.0)),nv((-9.0)),nv((-9.0)),get(G_65,&T[54],HH[78]),nv((-9.0))});{Val t2344_=items(CH_10395);for(uint32_t t2343_=0;t2343_<t2344_.arr()->n;t2343_++){Val q_12625=t2344_.arr()->d[t2343_];set(q_12625,&T[789],HH[80],set(q_12625,&T[719],HH[79],nv(0.0)));}}{Val t2346_=items(BELL_4812);for(uint32_t t2345_=0;t2345_<t2346_.arr()->n;t2345_++){Val q_12626=t2346_.arr()->d[t2345_];set(q_12626,&T[789],HH[82],set(q_12626,&T[719],HH[81],nv(0.0)));}}{Val t2348_=items(CH_10395);for(uint32_t t2347_=0;t2347_<t2348_.arr()->n;t2347_++){Val q_12627=t2348_.arr()->d[t2347_];set(q_12627,&T[830],HH[83],nv((-9.0)));}}{Val t2350_=items(BELL_4812);for(uint32_t t2349_=0;t2349_<t2350_.arr()->n;t2349_++){Val q_12628=t2350_.arr()->d[t2349_];set(q_12628,&T[830],HH[84],nv((-9.0)));}}return obj(KS695,{nome_12621,o_12623,st_12624});}
static Val W_jogo_12620(Fn*,const Val* a,int n){return jogo_12620((n>0?a[0]:U));}
Fn F_jogo_12620=fixo(W_jogo_12620);
Val medida_12629(Val o_12630,Val k_12631){Val v_12632=idx(get(o_12630,&T[853],HH[85]),k_12631);return (is(j_typeof(v_12632),T[9].v())?Go{v_12632}({bv(true)}):(tru(v_12632)?v_12632:nv(0.0)));}
Val jogoDados_12633(Val s_12634){Val o_12635=get(s_12634,&T[15],HH[86]);Val pos_12636=arr0();{int32_t i_12637=0;for(;(double(i_12637)<num(get(o_12635,&T[801],HH[87])));({(i_12637++);})){push(pos_12636,Go{get(o_12635,&T[1353],HH[88])}({iv(i_12637),get(s_12634,&T[792],HH[89])}));}}return obj(KS696,{get(o_12635,&T[801],HH[90]),medida_12629(o_12635,T[14].v()),medida_12629(o_12635,T[693].v()),medida_12629(o_12635,T[158].v()),medida_12629(o_12635,T[1354].v()),medida_12629(o_12635,T[1355].v()),medida_12629(o_12635,T[364].v()),medida_12629(o_12635,T[1310].v()),({Val t2353_=get(get(o_12635,&T[853],HH[91]),&T[1356],HH[92]);tru(t2353_)?t2353_:NIL;}),pos_12636,get(o_12635,&T[712],HH[93])});}
static Val W_jogoDados_12633(Fn*,const Val* a,int n){return jogoDados_12633((n>0?a[0]:U));}
Fn F_jogoDados_12633=fixo(W_jogoDados_12633);
Val acende_12638(Val s_12639,Val k_12640){Val st_12641=get(s_12639,&T[792],HH[94]);if(((num(k_12640)<0.0)||(num(k_12640)>=num(get(get(s_12639,&T[15],HH[95]),&T[801],HH[96]))))){set(st_12641,&T[1217],HH[97],NIL);return U;}seti(get(st_12641,&T[684],HH[98]),k_12640,get(G_65,&T[54],HH[99]));set(st_12641,&T[1217],HH[100],k_12640);j_inc(st_12641,&T[1357],HH[101],1,false);if((tru(idx(CH_10395,k_12640))&&is(get(s_12639,&T[1358],HH[102]),T[254].v()))){({Val t2354_=idx(CH_10395,k_12640);set(t2354_,&T[719],HH[104],add(get(t2354_,&T[719],HH[103]),nv((2.6*(tru(mod(num(k_12640),2.0))?1.0:(-1.0))))));});set(idx(CH_10395,k_12640),&T[830],HH[106],get(G_65,&T[54],HH[105]));}if((tru(idx(BELL_4812,k_12640))&&is(get(s_12639,&T[1358],HH[107]),T[1359].v()))){({Val t2356_=idx(BELL_4812,k_12640);set(t2356_,&T[719],HH[109],add(get(t2356_,&T[719],HH[108]),nv((3.4*(tru(mod(num(k_12640),2.0))?1.0:(-1.0))))));});set(idx(BELL_4812,k_12640),&T[830],HH[111],get(G_65,&T[54],HH[110]));}return U;}
static Val W_acende_12638(Fn*,const Val* a,int n){return acende_12638((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_acende_12638=fixo(W_acende_12638);
Val jogoDesenha_12642(Val p_12643,Val s_12644,Val dt_12645){{Val t2359_=items(CH_10395);for(uint32_t t2358_=0;t2358_<t2359_.arr()->n;t2358_++){Val q_12647=t2359_.arr()->d[t2358_];{({Val t2360_=q_12647;set(t2360_,&T[719],HH[115],add(get(t2360_,&T[719],HH[112]),nv(((((-num(get(q_12647,&T[789],HH[113])))*30.0)-(num(get(q_12647,&T[719],HH[114]))*1.6))*num(dt_12645)))));});set(q_12647,&T[789],HH[118],nv(jmax((-0.6),jmin(0.6,num(add(get(q_12647,&T[789],HH[116]),nv((num(get(q_12647,&T[719],HH[117]))*num(dt_12645)))))))));}}}bellTick_5074(dt_12645);Val era_12646=get(G_65,&T[853],HH[119]);set(G_65,&T[853],HH[120],PALCO_12552);Go{get(get(s_12644,&T[15],HH[121]),&T[818],HH[122])}({p_12643,G_65,get(s_12644,&T[792],HH[123])});set(G_65,&T[853],HH[124],era_12646);return U;}
static Val W_jogoDesenha_12642(Fn*,const Val* a,int n){return jogoDesenha_12642((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_jogoDesenha_12642=fixo(W_jogoDesenha_12642);
Val ar_12648(){return draw_10341(G_65);}
static Val W_ar_12648(Fn*,const Val* a,int n){return ar_12648();}
Fn F_ar_12648=fixo(W_ar_12648);

void init_cenas(){
D3_12527=get(ALIEN3_47,&T[1323],HH[0]);

QUEM_12530=({Val t2329_=objn(KS662,50);Val* q=t2329_.obj()->v;q[0]=obj(KS663,{fnv(&F_cat_8414)});q[1]=obj(KS664,{fnv(&F_cat_8414),objc(KS665,11494,1)});q[2]=obj(KS663,{fnv(&F_mochibu_8889)});q[3]=obj(KS663,{fnv(&F_hen_8593)});q[4]=obj(KS663,{fnv(&F_dog_8630)});q[5]=obj(KS663,{fnv(&F_sparrow_8648)});q[6]=obj(KS663,{fnv(&F_fox_8758)});q[7]=obj(KS663,{fnv(&F_tortoise_8723)});q[8]=obj(KS664,{fnv(&F_frog_8668),objc(KS666,1870,1)});q[9]=obj(KS663,{fnv(&F_hedgehog_8687)});q[10]=obj(KS663,{fnv(&F_crab_8702)});q[11]=obj(KS663,{fnv(&F_bat_8659)});q[12]=obj(KS663,{fnv(&F_goat_8612)});q[13]=obj(KS663,{fnv(&F_sopro_8787)});q[14]=obj(KS663,{fnv(&F_luminho_8777)});q[15]=obj(KS664,{fnv(&F_duck_8678),objc(KS667,6530,1)});q[16]=obj(KS663,{fnv(&F_owlNap_8835)});q[17]=obj(KS663,{fnv(&F_cartDraw_10570)});q[18]=obj(KS664,{fnv(&F_draw_8397),objc(KS668,11495,1)});q[19]=obj(KS664,{fnv(&F_draw_8397),objc(KS668,11496,1)});q[20]=obj(KS664,{fnv(&F_draw_8397),objc(KS669,6530,1)});q[21]=obj(KS663,{get(ALIEN_46,&T[1324],HH[1])});q[22]=obj(KS663,{get(ALIEN_46,&T[1325],HH[2])});q[23]=obj(KS663,{get(ALIEN_46,&T[1326],HH[3])});q[24]=obj(KS663,{get(ALIEN_46,&T[1281],HH[4])});q[25]=obj(KS663,{get(ALIEN_46,&T[1327],HH[5])});q[26]=obj(KS663,{get(ALIEN_46,&T[1328],HH[6])});q[27]=obj(KS663,{get(ALIEN_46,&T[1329],HH[7])});q[28]=obj(KS663,{get(ALIEN_46,&T[1280],HH[8])});q[29]=obj(KS663,{get(ALIEN_46,&T[1307],HH[9])});q[30]=obj(KS663,{get(ALIEN_46,&T[1330],HH[10])});q[31]=obj(KS663,{get(ALIEN_46,&T[1154],HH[11])});q[32]=obj(KS664,{get(ALIEN_46,&T[1157],HH[12]),objc(KS670,11497,2)});q[33]=obj(KS663,{get(ALIEN_46,&T[1331],HH[13])});q[34]=obj(KS664,{get(ALIEN_46,&T[1160],HH[14]),objc(KS671,7929,1)});q[35]=obj(KS663,{get(ALIEN_46,&T[1165],HH[15])});q[36]=obj(KS664,{get(ALIEN_46,&T[1168],HH[16]),objc(KS672,11499,1)});q[37]=obj(KS664,{get(ALIEN_46,&T[1163],HH[17]),objc(KS673,6530,1)});q[38]=obj(KS663,{get(D3_12527,&T[1332],HH[18])});q[39]=obj(KS663,{get(D3_12527,&T[1176],HH[19])});q[40]=obj(KS663,{get(D3_12527,&T[1333],HH[20])});q[41]=obj(KS663,{get(D3_12527,&T[1334],HH[21])});q[42]=obj(KS664,{get(D3_12527,&T[1179],HH[22]),objc(KS674,1870,1)});q[43]=obj(KS663,{get(DRAW_9680,&T[1335],HH[23])});q[44]=obj(KS663,{get(DRAW_9680,&T[1258],HH[24])});q[45]=obj(KS663,{get(DRAW_9680,&T[1336],HH[25])});q[46]=obj(KS663,{get(DRAW_9680,&T[1253],HH[26])});q[47]=obj(KS663,{get(DRAW_9680,&T[1337],HH[27])});q[48]=obj(KS663,{get(DRAW_9977,&T[1338],HH[28])});q[49]=obj(KS663,{get(DRAW_9977,&T[1260],HH[29])});t2329_;});

POSES_12531=obj(KS675,{obj(KS676,{objc(KS676,11500,1)}),obj(KS677,{objc(KS576,11501,1),objc(KS678,11502,2)}),obj(KS679,{objc(KS323,6530,1)}),obj(KS679,{objc(KS323,6530,1)}),obj(KS679,{objc(KS323,6530,1)}),obj(KS667,{objc(KS667,6530,1)}),obj(KS680,{objc(KS680,6530,1)}),obj(KS679,{objc(KS679,6530,1)}),obj(KS681,{objc(KS681,11500,1)}),obj(KS682,{objc(KS683,6530,1)}),obj(KS674,{objc(KS684,6530,1)})});

PODE_12532=objc(KS685,11504,47);







FORA_12538=obj(KS686,{nv(0.0),nv(0.016),NIL,NIL,fnv(&F_f_12591),nv(0.0),NIL});


COISAS_12540=TRECO_50;

{Val t2331_=items(okeys(MAQUETES_64));for(uint32_t t2330_=0;t2330_<t2331_.arr()->n;t2330_++){Val k_12597=t2331_.arr()->d[t2330_];seti(COISAS_12540,j_text({T[1339].v(),k_12597}),clo(C_f_12598,{k_12597}));}}



PAGINAS_12543=({Val t2332_=objn(KS687,30);Val* q=t2332_.obj()->v;q[0]=fnv(&F_hill_10798);q[1]=fnv(&F_window1_10838);q[2]=fnv(&F_asleep_10863);q[3]=fnv(&F_fly_10886);q[4]=fnv(&F_bed_10896);q[5]=get(CARDS3_58,&T[1340],HH[30]);q[6]=get(CARDS3_58,&T[1341],HH[31]);q[7]=get(CARDS3_58,&T[1342],HH[32]);q[8]=get(CARDS3_58,&T[1343],HH[33]);q[9]=get(CARDS3_58,&T[1321],HH[34]);q[10]=get(CARDS3_58,&T[1344],HH[35]);q[11]=fnv(&F_escada_11097);q[12]=fnv(&F_convite_11121);q[13]=fnv(&F_chegada4_11137);q[14]=fnv(&F_noite4_11145);q[15]=fnv(&F_podio4_11180);q[16]=fnv(&F_festa4_11197);q[17]=fnv(&F_mapa4_11218);q[18]=fnv(&F_fita4_11230);q[19]=fnv(&F_voo4_11251);q[20]=fnv(&F_casa5_11393);q[21]=fnv(&F_choro5_11419);q[22]=fnv(&F_cha5_11441);q[23]=fnv(&F_torre5_11460);q[24]=fnv(&F_caminho5_11478);q[25]=fnv(&F_surpresa5_11494);q[26]=fnv(&F_bolo5_11520);q[27]=fnv(&F_foto5_11536);q[28]=fnv(&F_capa_11348);q[29]=fnv(&F_natal_11365);t2332_;});

TELA_12544=obj(KS688,{arr0(),nv(0.0)});

{for(int32_t t2333_=0;t2333_<14;t2333_++){Val k_12610=PV[11551+t2333_];seti(TELA_12544,k_12610,fnv(&F_nada_12609));}}
set(TELA_12544,&T[1234],HH[36],fnv(&F_f_12611));
set(TELA_12544,&T[1226],HH[37],fnv(&F_f_12612));

FEITOS_12547=obj(KS689,{fnv(&F_musicbox_10491),fnv(&F_cook_10543),fnv(&F_frogs_10566),fnv(&F_chimesPlay_10458),fnv(&F_dance_10632),fnv(&F_bells_10679)});






PALCO_12552=objc(KS690,11565,2);




CENAS_73=({Val t2334_=objn(KS691,16);Val* q=t2334_.obj()->v;q[0]=QUEM_12530;q[1]=COISAS_12540;q[2]=PAGINAS_12543;q[3]=fnv(&F_pode_12555);q[4]=fnv(&F_novo_12557);q[5]=fnv(&F_pose_12562);q[6]=fnv(&F_passa_12583);q[7]=fnv(&F_alguem_12592);q[8]=fnv(&F_coisa_12600);q[9]=fnv(&F_tem_12606);q[10]=fnv(&F_pagina_12616);q[11]=fnv(&F_jogo_12620);q[12]=fnv(&F_jogoDados_12633);q[13]=fnv(&F_acende_12638);q[14]=fnv(&F_jogoDesenha_12642);q[15]=fnv(&F_ar_12648);t2334_;});

}
