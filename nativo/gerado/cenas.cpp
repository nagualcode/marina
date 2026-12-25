// made by nativo/conversor from html/fonte/cenas.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[129];
Val CENAS_72=U;static Raiz R_CENAS_72(&CENAS_72);
Val D3_12238=U;static Raiz R_D3_12238(&D3_12238);
Val QUEM_12241=U;static Raiz R_QUEM_12241(&QUEM_12241);
Val POSES_12242=U;static Raiz R_POSES_12242(&POSES_12242);
Val PODE_12243=U;static Raiz R_PODE_12243(&PODE_12243);
Val FORA_12248=U;static Raiz R_FORA_12248(&FORA_12248);
Val COISAS_12250=U;static Raiz R_COISAS_12250(&COISAS_12250);
Val PAGINAS_12253=U;static Raiz R_PAGINAS_12253(&PAGINAS_12253);
Val TELA_12254=U;static Raiz R_TELA_12254(&TELA_12254);
Val FEITOS_12257=U;static Raiz R_FEITOS_12257(&FEITOS_12257);
Val PALCO_12262=U;static Raiz R_PALCO_12262(&PALCO_12262);

static Val C_f_12309(Fn* self,const Val* a,int n){Val a_12310=(n>0?a[0]:U);Val c_12311=(n>1?a[1]:U);if((len(get(TELA_12254,&T[1342],HH[126]))<3)){push(get(TELA_12254,&T[1342],HH[127]),arr({a_12310,c_12311}));}return U;}
static Fn F_f_12309=fixo(C_f_12309);
static Val C_f_12308(Fn* self,const Val* a,int n){return obj(KS694,{fnv(&F_f_12309)});}
static Fn F_f_12308=fixo(C_f_12308);
static Val C_f_12307(Fn* self,const Val* a,int n){j_inc(TELA_12254,&T[1343],HH[125],1,false);return U;}
static Fn F_f_12307=fixo(C_f_12307);
static Val C_f_12294(Fn* self,const Val* a,int n){Val k_12293=self->c[0];Val p_12295=(n>0?a[0]:U);return Go{idx(MAQUETES_63,k_12293)}({p_12295});}
static Val C_f_12287(Fn* self,const Val* a,int n){return nv(0.0);}
static Fn F_f_12287=fixo(C_f_12287);

Val pode_12265(Val quem_12266){return ((tru(idx(QUEM_12241,quem_12266))&&!nil(idx(PODE_12243,quem_12266)))?j_text({idx(PODE_12243,quem_12266),T[1336].v()}):NIL);}
static Val W_pode_12265(Fn*,const Val* a,int n){return pode_12265((n>0?a[0]:U));}
Fn F_pode_12265=fixo(W_pode_12265);
Val novo_12267(Val quem_12268,Val o_12269){Val q_12270=idx(QUEM_12241,quem_12268);Val e_12271=oas{({Val t2270_=objn(KS689,15);Val* q=t2270_.obj()->v;q[0]=nv(0.0);q[1]=nv(0.0);q[2]=nv(0.0);q[3]=arrc(241,2);q[4]=nv(0.0);q[5]=nv(0.0);q[6]=T[742].v();q[7]=nv(1.0);q[8]=nv(0.0);q[9]=nv(0.0);q[10]=T[1278].v();q[11]=quem_12268;q[12]=quem_12268;q[13]=(tru(q_12270)?get(q_12270,&T[11],HH[38]):fnv(&F_draw_8108));q[14]=NIL;t2270_;})}({(tru(q_12270)?get(q_12270,&T[1337],HH[39]):q_12270),o_12269});if(tru(get(e_12271,&T[743],HH[40]))){springs_7861(e_12271,nv(0.0),G_64,bv(true));}return e_12271;}
static Val W_novo_12267(Fn*,const Val* a,int n){return novo_12267((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_novo_12267=fixo(W_novo_12267);
Val pose_12272(Val e_12273,Val nome_12274){if(tru(get(e_12273,&T[1338],HH[41]))){{Val t2272_=okeys(get(e_12273,&T[1338],HH[42]));for(uint32_t t2273_=0;t2273_<t2272_.arr()->n;t2273_++){Val k_12277=t2272_.arr()->d[t2273_];seti(e_12273,k_12277,(is(k_12277,T[960].v())?T[742].v():(is(k_12277,T[1132].v())?nv((-9.0)):nv(0.0))));}}}Val P_12275=idx(POSES_12242,get(e_12273,&T[1339],HH[43]));Val q_12276=(tru(P_12275)?idx(P_12275,nome_12274):P_12275);set(e_12273,&T[1338],HH[44],(tru(q_12276)?q_12276:NIL));if(tru(q_12276)){set(e_12273,&T[960],HH[45],T[742].v());oas{e_12273}({q_12276});}else {set(e_12273,&T[960],HH[46],nome_12274);}return U;}
static Val W_pose_12272(Fn*,const Val* a,int n){return pose_12272((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_pose_12272=fixo(W_pose_12272);
Val passa_12278(Val e_12279,Val dt_12280,Val v_12281,Val x_12282,Val y_12283,Val z_12284,Val yaw_12285){set(e_12279,&T[959],HH[47],bv((num(v_12281)>0.05)));set(e_12279,&T[963],HH[48],((num(v_12281)>3.1)?nv(1.0):nv(0.0)));({Val t2276_=e_12279;set(t2276_,&T[962],HH[51],add(get(t2276_,&T[962],HH[49]),nv(((num(v_12281)*num(dt_12280))*(tru(get(e_12279,&T[963],HH[50]))?1.25:1.55)))));});if(is(get(e_12279,&T[1339],HH[52]),T[1169].v())){set(e_12279,&T[1165],HH[55],nv(jmax(0.0,jmin(1.0,num(add(get(e_12279,&T[1165],HH[53]),(tru(get(e_12279,&T[1340],HH[54]))?nv((num(dt_12280)*1.3)):nv(((-num(dt_12280))*0.9)))))))));}if(tru(get(e_12279,&T[743],HH[56]))){set(e_12279,&T[100],HH[57],x_12282);set(e_12279,&T[161],HH[58],y_12283);set(e_12279,&T[711],HH[59],z_12284);set(e_12279,&T[972],HH[60],yaw_12285);Val L_12286=get(e_12279,&T[1015],HH[61]);springs_7861(e_12279,dt_12280,G_64,({bool t2278_=!tru(L_12286);t2278_?bv(t2278_):bv((((std::fabs((num(x_12282)-num(idx(L_12286,0))))+std::fabs((num(y_12283)-num(idx(L_12286,1)))))+std::fabs((num(z_12284)-num(idx(L_12286,2)))))>0.9));}));set(e_12279,&T[100],HH[65],set(e_12279,&T[161],HH[64],set(e_12279,&T[711],HH[63],set(e_12279,&T[972],HH[62],nv(0.0)))));}if(tru(get(e_12279,&T[1341],HH[66]))){idle_7854(e_12279,dt_12280,G_64);}return U;}
static Val W_passa_12278(Fn*,const Val* a,int n){return passa_12278((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U),(n>3?a[3]:U),(n>4?a[4]:U),(n>5?a[5]:U),(n>6?a[6]:U));}
Fn F_passa_12278=fixo(W_passa_12278);
Val alguem_12288(Val p_12289,Val e_12290,Val fora_12291){Val g_12292=G_64;if(tru(fora_12291)){set(FORA_12248,&T[49],HH[68],get(G_64,&T[49],HH[67]));set(FORA_12248,&T[714],HH[70],get(G_64,&T[714],HH[69]));(g_12292=FORA_12248);}Go{get(e_12290,&T[11],HH[71])}({p_12289,e_12290,g_12292,obj(KS570,{get(e_12290,&T[969],HH[72])})});return U;}
static Val W_alguem_12288(Fn*,const Val* a,int n){return alguem_12288((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_alguem_12288=fixo(W_alguem_12288);
Val coisa_12296(Val nome_12298,Val item_12299,Val t_12300){Val f_12301=idx(COISAS_12250,nome_12298);if(tru(f_12301)){Go{f_12301}({PENV,t_12300,G_64});}else {if(tru(item_12299)){draw_1676(item_12299,t_12300);}}return U;}
static Val W_coisa_12296(Fn*,const Val* a,int n){return coisa_12296((n>1?a[1]:U),(n>2?a[2]:U),(n>3?a[3]:U));}
Fn F_coisa_12296=fixo(W_coisa_12296);
bool tem_12302(Val nome_12303,Val item_12304){return (!!tru(idx(COISAS_12250,nome_12303))||(!!tru(item_12304)&&!!tru(idx(D_1527,item_12304))));}
static Val W_tem_12302(Fn*,const Val* a,int n){return bv(tem_12302((n>0?a[0]:U),(n>1?a[1]:U)));}
Fn F_tem_12302=fixo(W_tem_12302);
Val nada_12305(){return U;}
static Val W_nada_12305(Fn*,const Val* a,int n){return nada_12305();}
Fn F_nada_12305=fixo(W_nada_12305);
Val pagina_12312(Val p_12313,Val nome_12314,Val t_12315){set(TELA_12254,&T[1342],HH[73],arr0());set(TELA_12254,&T[1343],HH[74],nv(0.0));Go{idx(PAGINAS_12253,nome_12314)}({TELA_12254,nv(1.5),nv(1.0),t_12315});return obj(KS690,{get(TELA_12254,&T[1342],HH[75]),bv((num(get(TELA_12254,&T[1343],HH[76]))>8.0)),idx(foto_237,0)});}
static Val W_pagina_12312(Fn*,const Val* a,int n){return pagina_12312((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_pagina_12312=fixo(W_pagina_12312);
Val jogo_12316(Val nome_12317){Val f_12318=idx(FEITOS_12257,nome_12317);Val o_12319=(tru(f_12318)?Go{f_12318}({}):idx(JOGOS_60,nome_12317));if(!tru(o_12319)){return NIL;}Val st_12320=obj(KS691,{m_fill(arrn(jmax(1.0,num(get(o_12319,&T[791],HH[77])))),nv((-9.0))),nv(0.0),nv(0.0),nv(0.0),arrc(416,5),T[989].v(),nv(0.0),nv((-1.0)),nv((-9.0)),nv((-9.0)),get(G_64,&T[49],HH[78]),nv((-9.0))});{Val t2280_=items(CH_10106);for(uint32_t t2279_=0;t2279_<t2280_.arr()->n;t2279_++){Val q_12321=t2280_.arr()->d[t2279_];set(q_12321,&T[779],HH[80],set(q_12321,&T[709],HH[79],nv(0.0)));}}{Val t2282_=items(BELL_4523);for(uint32_t t2281_=0;t2281_<t2282_.arr()->n;t2281_++){Val q_12322=t2282_.arr()->d[t2281_];set(q_12322,&T[779],HH[82],set(q_12322,&T[709],HH[81],nv(0.0)));}}{Val t2284_=items(CH_10106);for(uint32_t t2283_=0;t2283_<t2284_.arr()->n;t2283_++){Val q_12323=t2284_.arr()->d[t2283_];set(q_12323,&T[820],HH[83],nv((-9.0)));}}{Val t2286_=items(BELL_4523);for(uint32_t t2285_=0;t2285_<t2286_.arr()->n;t2285_++){Val q_12324=t2286_.arr()->d[t2285_];set(q_12324,&T[820],HH[84],nv((-9.0)));}}return obj(KS692,{nome_12317,o_12319,st_12320});}
static Val W_jogo_12316(Fn*,const Val* a,int n){return jogo_12316((n>0?a[0]:U));}
Fn F_jogo_12316=fixo(W_jogo_12316);
Val medida_12325(Val o_12326,Val k_12327){Val v_12328=idx(get(o_12326,&T[843],HH[85]),k_12327);return (is(j_typeof(v_12328),T[9].v())?Go{v_12328}({bv(true)}):(tru(v_12328)?v_12328:nv(0.0)));}
Val jogoDados_12329(Val s_12330){Val o_12331=get(s_12330,&T[15],HH[86]);Val pos_12332=arr0();{int32_t i_12333=0;for(;(double(i_12333)<num(get(o_12331,&T[791],HH[87])));({(i_12333++);})){push(pos_12332,Go{get(o_12331,&T[1344],HH[88])}({iv(i_12333),get(s_12330,&T[782],HH[89])}));}}return obj(KS693,{get(o_12331,&T[791],HH[90]),medida_12325(o_12331,T[14].v()),medida_12325(o_12331,T[683].v()),medida_12325(o_12331,T[148].v()),medida_12325(o_12331,T[1345].v()),medida_12325(o_12331,T[1346].v()),medida_12325(o_12331,T[354].v()),medida_12325(o_12331,T[1301].v()),({Val t2289_=get(get(o_12331,&T[843],HH[91]),&T[1347],HH[92]);tru(t2289_)?t2289_:NIL;}),pos_12332,get(o_12331,&T[702],HH[93])});}
static Val W_jogoDados_12329(Fn*,const Val* a,int n){return jogoDados_12329((n>0?a[0]:U));}
Fn F_jogoDados_12329=fixo(W_jogoDados_12329);
Val acende_12334(Val s_12335,Val k_12336){Val st_12337=get(s_12335,&T[782],HH[94]);if(((num(k_12336)<0.0)||(num(k_12336)>=num(get(get(s_12335,&T[15],HH[95]),&T[791],HH[96]))))){set(st_12337,&T[1207],HH[97],NIL);return U;}seti(get(st_12337,&T[674],HH[98]),k_12336,get(G_64,&T[49],HH[99]));set(st_12337,&T[1207],HH[100],k_12336);j_inc(st_12337,&T[1348],HH[101],1,false);if((tru(idx(CH_10106,k_12336))&&is(get(s_12335,&T[1349],HH[102]),T[244].v()))){({Val t2290_=idx(CH_10106,k_12336);set(t2290_,&T[709],HH[104],add(get(t2290_,&T[709],HH[103]),nv((2.6*(tru(mod(num(k_12336),2.0))?1.0:(-1.0))))));});set(idx(CH_10106,k_12336),&T[820],HH[106],get(G_64,&T[49],HH[105]));}if((tru(idx(BELL_4523,k_12336))&&is(get(s_12335,&T[1349],HH[107]),T[1350].v()))){({Val t2292_=idx(BELL_4523,k_12336);set(t2292_,&T[709],HH[109],add(get(t2292_,&T[709],HH[108]),nv((3.4*(tru(mod(num(k_12336),2.0))?1.0:(-1.0))))));});set(idx(BELL_4523,k_12336),&T[820],HH[111],get(G_64,&T[49],HH[110]));}return U;}
static Val W_acende_12334(Fn*,const Val* a,int n){return acende_12334((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_acende_12334=fixo(W_acende_12334);
Val jogoDesenha_12338(Val p_12339,Val s_12340,Val dt_12341){{Val t2295_=items(CH_10106);for(uint32_t t2294_=0;t2294_<t2295_.arr()->n;t2294_++){Val q_12343=t2295_.arr()->d[t2294_];{({Val t2296_=q_12343;set(t2296_,&T[709],HH[115],add(get(t2296_,&T[709],HH[112]),nv(((((-num(get(q_12343,&T[779],HH[113])))*30.0)-(num(get(q_12343,&T[709],HH[114]))*1.6))*num(dt_12341)))));});set(q_12343,&T[779],HH[118],nv(jmax((-0.6),jmin(0.6,num(add(get(q_12343,&T[779],HH[116]),nv((num(get(q_12343,&T[709],HH[117]))*num(dt_12341)))))))));}}}bellTick_4785(dt_12341);Val era_12342=get(G_64,&T[843],HH[119]);set(G_64,&T[843],HH[120],PALCO_12262);Go{get(get(s_12340,&T[15],HH[121]),&T[808],HH[122])}({p_12339,G_64,get(s_12340,&T[782],HH[123])});set(G_64,&T[843],HH[124],era_12342);return U;}
static Val W_jogoDesenha_12338(Fn*,const Val* a,int n){return jogoDesenha_12338((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_jogoDesenha_12338=fixo(W_jogoDesenha_12338);
Val ar_12344(){return draw_10052(G_64);}
static Val W_ar_12344(Fn*,const Val* a,int n){return ar_12344();}
Fn F_ar_12344=fixo(W_ar_12344);

void init_cenas(){
D3_12238=get(ALIEN3_46,&T[1314],HH[0]);

QUEM_12241=({Val t2264_=objn(KS659,50);Val* q=t2264_.obj()->v;q[0]=obj(KS660,{fnv(&F_cat_8125)});q[1]=obj(KS661,{fnv(&F_cat_8125),objc(KS662,11249,1)});q[2]=obj(KS660,{fnv(&F_mochibu_8600)});q[3]=obj(KS660,{fnv(&F_hen_8304)});q[4]=obj(KS660,{fnv(&F_dog_8341)});q[5]=obj(KS660,{fnv(&F_sparrow_8359)});q[6]=obj(KS660,{fnv(&F_fox_8469)});q[7]=obj(KS660,{fnv(&F_tortoise_8434)});q[8]=obj(KS661,{fnv(&F_frog_8379),objc(KS663,1627,1)});q[9]=obj(KS660,{fnv(&F_hedgehog_8398)});q[10]=obj(KS660,{fnv(&F_crab_8413)});q[11]=obj(KS660,{fnv(&F_bat_8370)});q[12]=obj(KS660,{fnv(&F_goat_8323)});q[13]=obj(KS660,{fnv(&F_sopro_8498)});q[14]=obj(KS660,{fnv(&F_luminho_8488)});q[15]=obj(KS661,{fnv(&F_duck_8389),objc(KS664,6290,1)});q[16]=obj(KS660,{fnv(&F_owlNap_8546)});q[17]=obj(KS660,{fnv(&F_cartDraw_10281)});q[18]=obj(KS661,{fnv(&F_draw_8108),objc(KS665,11250,1)});q[19]=obj(KS661,{fnv(&F_draw_8108),objc(KS665,11251,1)});q[20]=obj(KS661,{fnv(&F_draw_8108),objc(KS666,6290,1)});q[21]=obj(KS660,{get(ALIEN_45,&T[1315],HH[1])});q[22]=obj(KS660,{get(ALIEN_45,&T[1316],HH[2])});q[23]=obj(KS660,{get(ALIEN_45,&T[1317],HH[3])});q[24]=obj(KS660,{get(ALIEN_45,&T[1271],HH[4])});q[25]=obj(KS660,{get(ALIEN_45,&T[1318],HH[5])});q[26]=obj(KS660,{get(ALIEN_45,&T[1319],HH[6])});q[27]=obj(KS660,{get(ALIEN_45,&T[1320],HH[7])});q[28]=obj(KS660,{get(ALIEN_45,&T[1270],HH[8])});q[29]=obj(KS660,{get(ALIEN_45,&T[1298],HH[9])});q[30]=obj(KS660,{get(ALIEN_45,&T[1321],HH[10])});q[31]=obj(KS660,{get(ALIEN_45,&T[1144],HH[11])});q[32]=obj(KS661,{get(ALIEN_45,&T[1147],HH[12]),objc(KS667,11252,2)});q[33]=obj(KS660,{get(ALIEN_45,&T[1322],HH[13])});q[34]=obj(KS661,{get(ALIEN_45,&T[1150],HH[14]),objc(KS668,7691,1)});q[35]=obj(KS660,{get(ALIEN_45,&T[1155],HH[15])});q[36]=obj(KS661,{get(ALIEN_45,&T[1158],HH[16]),objc(KS669,11254,1)});q[37]=obj(KS661,{get(ALIEN_45,&T[1153],HH[17]),objc(KS670,6290,1)});q[38]=obj(KS660,{get(D3_12238,&T[1323],HH[18])});q[39]=obj(KS660,{get(D3_12238,&T[1166],HH[19])});q[40]=obj(KS660,{get(D3_12238,&T[1324],HH[20])});q[41]=obj(KS660,{get(D3_12238,&T[1325],HH[21])});q[42]=obj(KS661,{get(D3_12238,&T[1169],HH[22]),objc(KS671,1627,1)});q[43]=obj(KS660,{get(DRAW_9391,&T[1326],HH[23])});q[44]=obj(KS660,{get(DRAW_9391,&T[1248],HH[24])});q[45]=obj(KS660,{get(DRAW_9391,&T[1327],HH[25])});q[46]=obj(KS660,{get(DRAW_9391,&T[1243],HH[26])});q[47]=obj(KS660,{get(DRAW_9391,&T[1328],HH[27])});q[48]=obj(KS660,{get(DRAW_9688,&T[1329],HH[28])});q[49]=obj(KS660,{get(DRAW_9688,&T[1250],HH[29])});t2264_;});

POSES_12242=obj(KS672,{obj(KS673,{objc(KS673,11255,1)}),obj(KS674,{objc(KS573,11256,1),objc(KS675,11257,2)}),obj(KS676,{objc(KS320,6290,1)}),obj(KS676,{objc(KS320,6290,1)}),obj(KS676,{objc(KS320,6290,1)}),obj(KS664,{objc(KS664,6290,1)}),obj(KS677,{objc(KS677,6290,1)}),obj(KS676,{objc(KS676,6290,1)}),obj(KS678,{objc(KS678,11255,1)}),obj(KS679,{objc(KS680,6290,1)}),obj(KS671,{objc(KS681,6290,1)})});

PODE_12243=objc(KS682,11259,47);






FORA_12248=obj(KS683,{nv(0.0),nv(0.016),NIL,NIL,fnv(&F_f_12287),nv(0.0),NIL});


COISAS_12250=TRECO_49;

{Val t2266_=items(okeys(MAQUETES_63));for(uint32_t t2265_=0;t2265_<t2266_.arr()->n;t2265_++){Val k_12293=t2266_.arr()->d[t2265_];seti(COISAS_12250,j_text({T[1330].v(),k_12293}),clo(C_f_12294,{k_12293}));}}



PAGINAS_12253=({Val t2267_=objn(KS684,30);Val* q=t2267_.obj()->v;q[0]=fnv(&F_hill_10509);q[1]=fnv(&F_window1_10549);q[2]=fnv(&F_asleep_10574);q[3]=fnv(&F_fly_10597);q[4]=fnv(&F_bed_10607);q[5]=get(CARDS3_57,&T[1331],HH[30]);q[6]=get(CARDS3_57,&T[1332],HH[31]);q[7]=get(CARDS3_57,&T[1333],HH[32]);q[8]=get(CARDS3_57,&T[1334],HH[33]);q[9]=get(CARDS3_57,&T[1312],HH[34]);q[10]=get(CARDS3_57,&T[1335],HH[35]);q[11]=fnv(&F_escada_10808);q[12]=fnv(&F_convite_10832);q[13]=fnv(&F_chegada4_10848);q[14]=fnv(&F_noite4_10856);q[15]=fnv(&F_podio4_10891);q[16]=fnv(&F_festa4_10908);q[17]=fnv(&F_mapa4_10929);q[18]=fnv(&F_fita4_10941);q[19]=fnv(&F_voo4_10962);q[20]=fnv(&F_casa5_11104);q[21]=fnv(&F_choro5_11130);q[22]=fnv(&F_cha5_11152);q[23]=fnv(&F_torre5_11171);q[24]=fnv(&F_caminho5_11189);q[25]=fnv(&F_surpresa5_11205);q[26]=fnv(&F_bolo5_11231);q[27]=fnv(&F_foto5_11247);q[28]=fnv(&F_capa_11059);q[29]=fnv(&F_natal_11076);t2267_;});

TELA_12254=obj(KS685,{arr0(),nv(0.0)});

{for(int32_t t2268_=0;t2268_<14;t2268_++){Val k_12306=PV[11306+t2268_];seti(TELA_12254,k_12306,fnv(&F_nada_12305));}}
set(TELA_12254,&T[1224],HH[36],fnv(&F_f_12307));
set(TELA_12254,&T[1216],HH[37],fnv(&F_f_12308));

FEITOS_12257=obj(KS686,{fnv(&F_musicbox_10202),fnv(&F_cook_10254),fnv(&F_frogs_10277),fnv(&F_chimesPlay_10169),fnv(&F_dance_10343),fnv(&F_bells_10390)});






PALCO_12262=objc(KS687,11320,2);




CENAS_72=({Val t2269_=objn(KS688,16);Val* q=t2269_.obj()->v;q[0]=QUEM_12241;q[1]=COISAS_12250;q[2]=PAGINAS_12253;q[3]=fnv(&F_pode_12265);q[4]=fnv(&F_novo_12267);q[5]=fnv(&F_pose_12272);q[6]=fnv(&F_passa_12278);q[7]=fnv(&F_alguem_12288);q[8]=fnv(&F_coisa_12296);q[9]=fnv(&F_tem_12302);q[10]=fnv(&F_pagina_12312);q[11]=fnv(&F_jogo_12316);q[12]=fnv(&F_jogoDados_12329);q[13]=fnv(&F_acende_12334);q[14]=fnv(&F_jogoDesenha_12338);q[15]=fnv(&F_ar_12344);t2269_;});

}
