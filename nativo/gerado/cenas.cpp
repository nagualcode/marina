// made by nativo/conversor from html/fonte/cenas.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[129];
Val CENAS_73=U;static Raiz R_CENAS_73(&CENAS_73);
Val D3_12543=U;static Raiz R_D3_12543(&D3_12543);
Val QUEM_12546=U;static Raiz R_QUEM_12546(&QUEM_12546);
Val POSES_12547=U;static Raiz R_POSES_12547(&POSES_12547);
Val PODE_12548=U;static Raiz R_PODE_12548(&PODE_12548);
Val FORA_12554=U;static Raiz R_FORA_12554(&FORA_12554);
Val COISAS_12556=U;static Raiz R_COISAS_12556(&COISAS_12556);
Val PAGINAS_12559=U;static Raiz R_PAGINAS_12559(&PAGINAS_12559);
Val TELA_12560=U;static Raiz R_TELA_12560(&TELA_12560);
Val FEITOS_12563=U;static Raiz R_FEITOS_12563(&FEITOS_12563);
Val PALCO_12568=U;static Raiz R_PALCO_12568(&PALCO_12568);

static Val C_f_12629(Fn* self,const Val* a,int n){Val a_12630=(n>0?a[0]:U);Val c_12631=(n>1?a[1]:U);if((len(get(TELA_12560,&T[1357],HH[126]))<3)){push(get(TELA_12560,&T[1357],HH[127]),arr({a_12630,c_12631}));}return U;}
static Fn F_f_12629=fixo(C_f_12629);
static Val C_f_12628(Fn* self,const Val* a,int n){return obj(KS697,{fnv(&F_f_12629)});}
static Fn F_f_12628=fixo(C_f_12628);
static Val C_f_12627(Fn* self,const Val* a,int n){j_inc(TELA_12560,&T[1358],HH[125],1,false);return U;}
static Fn F_f_12627=fixo(C_f_12627);
static Val C_f_12614(Fn* self,const Val* a,int n){Val k_12613=self->c[0];Val p_12615=(n>0?a[0]:U);return Go{idx(MAQUETES_64,k_12613)}({p_12615});}
static Val C_f_12607(Fn* self,const Val* a,int n){return nv(0.0);}
static Fn F_f_12607=fixo(C_f_12607);

Val pode_12571(Val quem_12572){return ((tru(idx(QUEM_12546,quem_12572))&&!nil(idx(PODE_12548,quem_12572)))?j_text({idx(PODE_12548,quem_12572),T[1351].v()}):NIL);}
static Val W_pode_12571(Fn*,const Val* a,int n){return pode_12571((n>0?a[0]:U));}
Fn F_pode_12571=fixo(W_pode_12571);
Val novo_12573(Val quem_12574,Val o_12575){Val q_12576=idx(QUEM_12546,quem_12574);Val e_12577=oas{({Val t2337_=objn(KS692,15);Val* q=t2337_.obj()->v;q[0]=nv(0.0);q[1]=nv(0.0);q[2]=nv(0.0);q[3]=arrc(456,2);q[4]=nv(0.0);q[5]=nv(0.0);q[6]=T[756].v();q[7]=nv(1.0);q[8]=nv(0.0);q[9]=nv(0.0);q[10]=T[1291].v();q[11]=quem_12574;q[12]=quem_12574;q[13]=(tru(q_12576)?get(q_12576,&T[11],HH[38]):fnv(&F_draw_8405));q[14]=NIL;t2337_;})}({(tru(q_12576)?get(q_12576,&T[1352],HH[39]):q_12576),o_12575});if(tru(get(e_12577,&T[757],HH[40]))){springs_8158(e_12577,nv(0.0),G_65,bv(true));}return e_12577;}
static Val W_novo_12573(Fn*,const Val* a,int n){return novo_12573((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_novo_12573=fixo(W_novo_12573);
Val pose_12578(Val e_12579,Val nome_12580){if(tru(get(e_12579,&T[1353],HH[41]))){{Val t2339_=okeys(get(e_12579,&T[1353],HH[42]));for(uint32_t t2340_=0;t2340_<t2339_.arr()->n;t2340_++){Val k_12583=t2339_.arr()->d[t2340_];seti(e_12579,k_12583,(is(k_12583,T[974].v())?T[756].v():(is(k_12583,T[1146].v())?nv((-9.0)):nv(0.0))));}}}Val P_12581=idx(POSES_12547,get(e_12579,&T[1354],HH[43]));Val q_12582=(tru(P_12581)?idx(P_12581,nome_12580):P_12581);set(e_12579,&T[1353],HH[44],(tru(q_12582)?q_12582:NIL));if(tru(q_12582)){set(e_12579,&T[974],HH[45],T[756].v());oas{e_12579}({q_12582});}else {set(e_12579,&T[974],HH[46],nome_12580);}return U;}
static Val W_pose_12578(Fn*,const Val* a,int n){return pose_12578((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_pose_12578=fixo(W_pose_12578);
Val molas_12584(Val e_12585,Val dt_12586,Val x_12587,Val y_12588,Val z_12589,Val yaw_12590){set(e_12585,&T[986],HH[47],yaw_12590);Val L_12591=get(e_12585,&T[1029],HH[48]);Val x0_12592=(tru(L_12591)?nv(num(idx(L_12591,0))):x_12587);Val y0_12593=(tru(L_12591)?nv(num(idx(L_12591,1))):y_12588);Val z0_12594=(tru(L_12591)?nv(num(idx(L_12591,2))):z_12589);bool longe_12595=(!tru(L_12591)||(((std::fabs((num(x_12587)-num(x0_12592)))+std::fabs((num(y_12588)-num(y0_12593))))+std::fabs((num(z_12589)-num(z0_12594))))>jmax(0.9,(num(dt_12586)*7.0))));double n_12596=(longe_12595?1.0:jmax(1.0,std::ceil(((jmin(num(dt_12586),1.0)/0.034)-0.001))));{int32_t i_12597=1;for(;(double(i_12597)<=n_12596);({(i_12597++);})){double u_12598=(double(i_12597)/n_12596);set(e_12585,&T[113],HH[49],add(x0_12592,nv(((num(x_12587)-num(x0_12592))*u_12598))));set(e_12585,&T[175],HH[50],add(y0_12593,nv(((num(y_12588)-num(y0_12593))*u_12598))));set(e_12585,&T[725],HH[51],add(z0_12594,nv(((num(z_12589)-num(z0_12594))*u_12598))));springs_8158(e_12585,nv((num(dt_12586)/n_12596)),G_65,bv(longe_12595));}}set(e_12585,&T[113],HH[55],set(e_12585,&T[175],HH[54],set(e_12585,&T[725],HH[53],set(e_12585,&T[986],HH[52],nv(0.0)))));return U;}
Val passa_12599(Val e_12600,Val dt_12601,Val v_12602,Val x_12603,Val y_12604,Val z_12605,Val yaw_12606){set(e_12600,&T[973],HH[56],bv((num(v_12602)>0.05)));set(e_12600,&T[977],HH[57],((num(v_12602)>3.1)?nv(1.0):nv(0.0)));({Val t2343_=e_12600;set(t2343_,&T[976],HH[60],add(get(t2343_,&T[976],HH[58]),nv(((num(v_12602)*num(dt_12601))*(tru(get(e_12600,&T[977],HH[59]))?1.25:1.55)))));});if(is(get(e_12600,&T[1354],HH[61]),T[1183].v())){set(e_12600,&T[1179],HH[64],nv(jmax(0.0,jmin(1.0,num(add(get(e_12600,&T[1179],HH[62]),(tru(get(e_12600,&T[1355],HH[63]))?nv((num(dt_12601)*1.3)):nv(((-num(dt_12601))*0.9)))))))));}if(tru(get(e_12600,&T[757],HH[65]))){molas_12584(e_12600,dt_12601,x_12603,y_12604,z_12605,yaw_12606);}if(tru(get(e_12600,&T[1356],HH[66]))){idle_8151(e_12600,dt_12601,G_65);}return U;}
static Val W_passa_12599(Fn*,const Val* a,int n){return passa_12599((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U),(n>3?a[3]:U),(n>4?a[4]:U),(n>5?a[5]:U),(n>6?a[6]:U));}
Fn F_passa_12599=fixo(W_passa_12599);
Val alguem_12608(Val p_12609,Val e_12610,Val fora_12611){Val g_12612=G_65;if(tru(fora_12611)){set(FORA_12554,&T[54],HH[68],get(G_65,&T[54],HH[67]));set(FORA_12554,&T[728],HH[70],get(G_65,&T[728],HH[69]));(g_12612=FORA_12554);}Go{get(e_12610,&T[11],HH[71])}({p_12609,e_12610,g_12612,obj(KS573,{get(e_12610,&T[983],HH[72])})});return U;}
static Val W_alguem_12608(Fn*,const Val* a,int n){return alguem_12608((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_alguem_12608=fixo(W_alguem_12608);
Val coisa_12616(Val nome_12618,Val item_12619,Val t_12620){Val f_12621=idx(COISAS_12556,nome_12618);if(tru(f_12621)){Go{f_12621}({PENV,t_12620,G_65});}else {if(tru(item_12619)){draw_1973(item_12619,t_12620);}}return U;}
static Val W_coisa_12616(Fn*,const Val* a,int n){return coisa_12616((n>1?a[1]:U),(n>2?a[2]:U),(n>3?a[3]:U));}
Fn F_coisa_12616=fixo(W_coisa_12616);
bool tem_12622(Val nome_12623,Val item_12624){return (!!tru(idx(COISAS_12556,nome_12623))||(!!tru(item_12624)&&!!tru(idx(D_1824,item_12624))));}
static Val W_tem_12622(Fn*,const Val* a,int n){return bv(tem_12622((n>0?a[0]:U),(n>1?a[1]:U)));}
Fn F_tem_12622=fixo(W_tem_12622);
Val nada_12625(){return U;}
static Val W_nada_12625(Fn*,const Val* a,int n){return nada_12625();}
Fn F_nada_12625=fixo(W_nada_12625);
Val pagina_12632(Val p_12633,Val nome_12634,Val t_12635){set(TELA_12560,&T[1357],HH[73],arr0());set(TELA_12560,&T[1358],HH[74],nv(0.0));Go{idx(PAGINAS_12559,nome_12634)}({TELA_12560,nv(1.5),nv(1.0),t_12635});return obj(KS693,{get(TELA_12560,&T[1357],HH[75]),bv((num(get(TELA_12560,&T[1358],HH[76]))>8.0)),idx(foto_251,0)});}
static Val W_pagina_12632(Fn*,const Val* a,int n){return pagina_12632((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_pagina_12632=fixo(W_pagina_12632);
Val jogo_12636(Val nome_12637){Val f_12638=idx(FEITOS_12563,nome_12637);Val o_12639=(tru(f_12638)?Go{f_12638}({}):idx(JOGOS_61,nome_12637));if(!tru(o_12639)){return NIL;}Val st_12640=obj(KS694,{m_fill(arrn(jmax(1.0,num(get(o_12639,&T[805],HH[77])))),nv((-9.0))),nv(0.0),nv(0.0),nv(0.0),arrc(631,5),T[1003].v(),nv(0.0),nv((-1.0)),nv((-9.0)),nv((-9.0)),get(G_65,&T[54],HH[78]),nv((-9.0))});{Val t2346_=items(CH_10403);for(uint32_t t2345_=0;t2345_<t2346_.arr()->n;t2345_++){Val q_12641=t2346_.arr()->d[t2345_];set(q_12641,&T[793],HH[80],set(q_12641,&T[723],HH[79],nv(0.0)));}}{Val t2348_=items(BELL_4820);for(uint32_t t2347_=0;t2347_<t2348_.arr()->n;t2347_++){Val q_12642=t2348_.arr()->d[t2347_];set(q_12642,&T[793],HH[82],set(q_12642,&T[723],HH[81],nv(0.0)));}}{Val t2350_=items(CH_10403);for(uint32_t t2349_=0;t2349_<t2350_.arr()->n;t2349_++){Val q_12643=t2350_.arr()->d[t2349_];set(q_12643,&T[834],HH[83],nv((-9.0)));}}{Val t2352_=items(BELL_4820);for(uint32_t t2351_=0;t2351_<t2352_.arr()->n;t2351_++){Val q_12644=t2352_.arr()->d[t2351_];set(q_12644,&T[834],HH[84],nv((-9.0)));}}return obj(KS695,{nome_12637,o_12639,st_12640});}
static Val W_jogo_12636(Fn*,const Val* a,int n){return jogo_12636((n>0?a[0]:U));}
Fn F_jogo_12636=fixo(W_jogo_12636);
Val medida_12645(Val o_12646,Val k_12647){Val v_12648=idx(get(o_12646,&T[857],HH[85]),k_12647);return (is(j_typeof(v_12648),T[9].v())?Go{v_12648}({bv(true)}):(tru(v_12648)?v_12648:nv(0.0)));}
Val jogoDados_12649(Val s_12650){Val o_12651=get(s_12650,&T[15],HH[86]);Val pos_12652=arr0();{int32_t i_12653=0;for(;(double(i_12653)<num(get(o_12651,&T[805],HH[87])));({(i_12653++);})){push(pos_12652,Go{get(o_12651,&T[1359],HH[88])}({iv(i_12653),get(s_12650,&T[796],HH[89])}));}}return obj(KS696,{get(o_12651,&T[805],HH[90]),medida_12645(o_12651,T[14].v()),medida_12645(o_12651,T[697].v()),medida_12645(o_12651,T[162].v()),medida_12645(o_12651,T[1360].v()),medida_12645(o_12651,T[1361].v()),medida_12645(o_12651,T[368].v()),medida_12645(o_12651,T[1314].v()),({Val t2355_=get(get(o_12651,&T[857],HH[91]),&T[1362],HH[92]);tru(t2355_)?t2355_:NIL;}),pos_12652,get(o_12651,&T[716],HH[93])});}
static Val W_jogoDados_12649(Fn*,const Val* a,int n){return jogoDados_12649((n>0?a[0]:U));}
Fn F_jogoDados_12649=fixo(W_jogoDados_12649);
Val acende_12654(Val s_12655,Val k_12656){Val st_12657=get(s_12655,&T[796],HH[94]);if(((num(k_12656)<0.0)||(num(k_12656)>=num(get(get(s_12655,&T[15],HH[95]),&T[805],HH[96]))))){set(st_12657,&T[1221],HH[97],NIL);return U;}seti(get(st_12657,&T[688],HH[98]),k_12656,get(G_65,&T[54],HH[99]));set(st_12657,&T[1221],HH[100],k_12656);j_inc(st_12657,&T[1363],HH[101],1,false);if((tru(idx(CH_10403,k_12656))&&is(get(s_12655,&T[1364],HH[102]),T[258].v()))){({Val t2356_=idx(CH_10403,k_12656);set(t2356_,&T[723],HH[104],add(get(t2356_,&T[723],HH[103]),nv((2.6*(tru(mod(num(k_12656),2.0))?1.0:(-1.0))))));});set(idx(CH_10403,k_12656),&T[834],HH[106],get(G_65,&T[54],HH[105]));}if((tru(idx(BELL_4820,k_12656))&&is(get(s_12655,&T[1364],HH[107]),T[1365].v()))){({Val t2358_=idx(BELL_4820,k_12656);set(t2358_,&T[723],HH[109],add(get(t2358_,&T[723],HH[108]),nv((3.4*(tru(mod(num(k_12656),2.0))?1.0:(-1.0))))));});set(idx(BELL_4820,k_12656),&T[834],HH[111],get(G_65,&T[54],HH[110]));}return U;}
static Val W_acende_12654(Fn*,const Val* a,int n){return acende_12654((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_acende_12654=fixo(W_acende_12654);
Val jogoDesenha_12658(Val p_12659,Val s_12660,Val dt_12661){{Val t2361_=items(CH_10403);for(uint32_t t2360_=0;t2360_<t2361_.arr()->n;t2360_++){Val q_12663=t2361_.arr()->d[t2360_];{({Val t2362_=q_12663;set(t2362_,&T[723],HH[115],add(get(t2362_,&T[723],HH[112]),nv(((((-num(get(q_12663,&T[793],HH[113])))*30.0)-(num(get(q_12663,&T[723],HH[114]))*1.6))*num(dt_12661)))));});set(q_12663,&T[793],HH[118],nv(jmax((-0.6),jmin(0.6,num(add(get(q_12663,&T[793],HH[116]),nv((num(get(q_12663,&T[723],HH[117]))*num(dt_12661)))))))));}}}bellTick_5082(dt_12661);Val era_12662=get(G_65,&T[857],HH[119]);set(G_65,&T[857],HH[120],PALCO_12568);Go{get(get(s_12660,&T[15],HH[121]),&T[822],HH[122])}({p_12659,G_65,get(s_12660,&T[796],HH[123])});set(G_65,&T[857],HH[124],era_12662);return U;}
static Val W_jogoDesenha_12658(Fn*,const Val* a,int n){return jogoDesenha_12658((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_jogoDesenha_12658=fixo(W_jogoDesenha_12658);
Val ar_12664(){return draw_10349(G_65);}
static Val W_ar_12664(Fn*,const Val* a,int n){return ar_12664();}
Fn F_ar_12664=fixo(W_ar_12664);

void init_cenas(){
D3_12543=get(ALIEN3_47,&T[1329],HH[0]);

QUEM_12546=({Val t2331_=objn(KS662,50);Val* q=t2331_.obj()->v;q[0]=obj(KS663,{fnv(&F_cat_8422)});q[1]=obj(KS664,{fnv(&F_cat_8422),objc(KS665,11513,1)});q[2]=obj(KS663,{fnv(&F_mochibu_8897)});q[3]=obj(KS663,{fnv(&F_hen_8601)});q[4]=obj(KS663,{fnv(&F_dog_8638)});q[5]=obj(KS663,{fnv(&F_sparrow_8656)});q[6]=obj(KS663,{fnv(&F_fox_8766)});q[7]=obj(KS663,{fnv(&F_tortoise_8731)});q[8]=obj(KS664,{fnv(&F_frog_8676),objc(KS666,1889,1)});q[9]=obj(KS663,{fnv(&F_hedgehog_8695)});q[10]=obj(KS663,{fnv(&F_crab_8710)});q[11]=obj(KS663,{fnv(&F_bat_8667)});q[12]=obj(KS663,{fnv(&F_goat_8620)});q[13]=obj(KS663,{fnv(&F_sopro_8795)});q[14]=obj(KS663,{fnv(&F_luminho_8785)});q[15]=obj(KS664,{fnv(&F_duck_8686),objc(KS667,6549,1)});q[16]=obj(KS663,{fnv(&F_owlNap_8843)});q[17]=obj(KS663,{fnv(&F_cartDraw_10578)});q[18]=obj(KS664,{fnv(&F_draw_8405),objc(KS668,11514,1)});q[19]=obj(KS664,{fnv(&F_draw_8405),objc(KS668,11515,1)});q[20]=obj(KS664,{fnv(&F_draw_8405),objc(KS669,6549,1)});q[21]=obj(KS663,{get(ALIEN_46,&T[1330],HH[1])});q[22]=obj(KS663,{get(ALIEN_46,&T[1331],HH[2])});q[23]=obj(KS663,{get(ALIEN_46,&T[1332],HH[3])});q[24]=obj(KS663,{get(ALIEN_46,&T[1285],HH[4])});q[25]=obj(KS663,{get(ALIEN_46,&T[1333],HH[5])});q[26]=obj(KS663,{get(ALIEN_46,&T[1334],HH[6])});q[27]=obj(KS663,{get(ALIEN_46,&T[1335],HH[7])});q[28]=obj(KS663,{get(ALIEN_46,&T[1284],HH[8])});q[29]=obj(KS663,{get(ALIEN_46,&T[1311],HH[9])});q[30]=obj(KS663,{get(ALIEN_46,&T[1336],HH[10])});q[31]=obj(KS663,{get(ALIEN_46,&T[1158],HH[11])});q[32]=obj(KS664,{get(ALIEN_46,&T[1161],HH[12]),objc(KS670,11516,2)});q[33]=obj(KS663,{get(ALIEN_46,&T[1337],HH[13])});q[34]=obj(KS664,{get(ALIEN_46,&T[1164],HH[14]),objc(KS671,7948,1)});q[35]=obj(KS663,{get(ALIEN_46,&T[1169],HH[15])});q[36]=obj(KS664,{get(ALIEN_46,&T[1172],HH[16]),objc(KS672,11518,1)});q[37]=obj(KS664,{get(ALIEN_46,&T[1167],HH[17]),objc(KS673,6549,1)});q[38]=obj(KS663,{get(D3_12543,&T[1338],HH[18])});q[39]=obj(KS663,{get(D3_12543,&T[1180],HH[19])});q[40]=obj(KS663,{get(D3_12543,&T[1339],HH[20])});q[41]=obj(KS663,{get(D3_12543,&T[1340],HH[21])});q[42]=obj(KS664,{get(D3_12543,&T[1183],HH[22]),objc(KS674,1889,1)});q[43]=obj(KS663,{get(DRAW_9688,&T[1341],HH[23])});q[44]=obj(KS663,{get(DRAW_9688,&T[1262],HH[24])});q[45]=obj(KS663,{get(DRAW_9688,&T[1342],HH[25])});q[46]=obj(KS663,{get(DRAW_9688,&T[1257],HH[26])});q[47]=obj(KS663,{get(DRAW_9688,&T[1343],HH[27])});q[48]=obj(KS663,{get(DRAW_9985,&T[1344],HH[28])});q[49]=obj(KS663,{get(DRAW_9985,&T[1264],HH[29])});t2331_;});

POSES_12547=obj(KS675,{obj(KS676,{objc(KS676,11519,1)}),obj(KS677,{objc(KS576,11520,1),objc(KS678,11521,2)}),obj(KS679,{objc(KS323,6549,1)}),obj(KS679,{objc(KS323,6549,1)}),obj(KS679,{objc(KS323,6549,1)}),obj(KS667,{objc(KS667,6549,1)}),obj(KS680,{objc(KS680,6549,1)}),obj(KS679,{objc(KS679,6549,1)}),obj(KS681,{objc(KS681,11519,1)}),obj(KS682,{objc(KS683,6549,1)}),obj(KS674,{objc(KS684,6549,1)})});

PODE_12548=objc(KS685,11523,47);







FORA_12554=obj(KS686,{nv(0.0),nv(0.016),NIL,NIL,fnv(&F_f_12607),nv(0.0),NIL});


COISAS_12556=TRECO_50;

{Val t2333_=items(okeys(MAQUETES_64));for(uint32_t t2332_=0;t2332_<t2333_.arr()->n;t2332_++){Val k_12613=t2333_.arr()->d[t2332_];seti(COISAS_12556,j_text({T[1345].v(),k_12613}),clo(C_f_12614,{k_12613}));}}



PAGINAS_12559=({Val t2334_=objn(KS687,30);Val* q=t2334_.obj()->v;q[0]=fnv(&F_hill_10806);q[1]=fnv(&F_window1_10846);q[2]=fnv(&F_asleep_10871);q[3]=fnv(&F_fly_10894);q[4]=fnv(&F_bed_10904);q[5]=get(CARDS3_58,&T[1346],HH[30]);q[6]=get(CARDS3_58,&T[1347],HH[31]);q[7]=get(CARDS3_58,&T[1348],HH[32]);q[8]=get(CARDS3_58,&T[1349],HH[33]);q[9]=get(CARDS3_58,&T[1327],HH[34]);q[10]=get(CARDS3_58,&T[1350],HH[35]);q[11]=fnv(&F_escada_11105);q[12]=fnv(&F_convite_11129);q[13]=fnv(&F_chegada4_11145);q[14]=fnv(&F_noite4_11153);q[15]=fnv(&F_podio4_11188);q[16]=fnv(&F_festa4_11205);q[17]=fnv(&F_mapa4_11226);q[18]=fnv(&F_fita4_11238);q[19]=fnv(&F_voo4_11259);q[20]=fnv(&F_casa5_11401);q[21]=fnv(&F_choro5_11427);q[22]=fnv(&F_cha5_11449);q[23]=fnv(&F_torre5_11468);q[24]=fnv(&F_caminho5_11486);q[25]=fnv(&F_surpresa5_11502);q[26]=fnv(&F_bolo5_11528);q[27]=fnv(&F_foto5_11544);q[28]=fnv(&F_capa_11356);q[29]=fnv(&F_natal_11373);t2334_;});

TELA_12560=obj(KS688,{arr0(),nv(0.0)});

{for(int32_t t2335_=0;t2335_<14;t2335_++){Val k_12626=PV[11570+t2335_];seti(TELA_12560,k_12626,fnv(&F_nada_12625));}}
set(TELA_12560,&T[1238],HH[36],fnv(&F_f_12627));
set(TELA_12560,&T[1230],HH[37],fnv(&F_f_12628));

FEITOS_12563=obj(KS689,{fnv(&F_musicbox_10499),fnv(&F_cook_10551),fnv(&F_frogs_10574),fnv(&F_chimesPlay_10466),fnv(&F_dance_10640),fnv(&F_bells_10687)});






PALCO_12568=objc(KS690,11584,2);




CENAS_73=({Val t2336_=objn(KS691,16);Val* q=t2336_.obj()->v;q[0]=QUEM_12546;q[1]=COISAS_12556;q[2]=PAGINAS_12559;q[3]=fnv(&F_pode_12571);q[4]=fnv(&F_novo_12573);q[5]=fnv(&F_pose_12578);q[6]=fnv(&F_passa_12599);q[7]=fnv(&F_alguem_12608);q[8]=fnv(&F_coisa_12616);q[9]=fnv(&F_tem_12622);q[10]=fnv(&F_pagina_12632);q[11]=fnv(&F_jogo_12636);q[12]=fnv(&F_jogoDados_12649);q[13]=fnv(&F_acende_12654);q[14]=fnv(&F_jogoDesenha_12658);q[15]=fnv(&F_ar_12664);t2336_;});

}
