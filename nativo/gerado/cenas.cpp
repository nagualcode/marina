// made by nativo/conversor from html/fonte/cenas.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[129];
Val CENAS_72=U;static Raiz R_CENAS_72(&CENAS_72);
Val D3_12238=U;static Raiz R_D3_12238(&D3_12238);
Val QUEM_12241=U;static Raiz R_QUEM_12241(&QUEM_12241);
Val POSES_12242=U;static Raiz R_POSES_12242(&POSES_12242);
Val PODE_12243=U;static Raiz R_PODE_12243(&PODE_12243);
Val FORA_12249=U;static Raiz R_FORA_12249(&FORA_12249);
Val COISAS_12251=U;static Raiz R_COISAS_12251(&COISAS_12251);
Val PAGINAS_12254=U;static Raiz R_PAGINAS_12254(&PAGINAS_12254);
Val TELA_12255=U;static Raiz R_TELA_12255(&TELA_12255);
Val FEITOS_12258=U;static Raiz R_FEITOS_12258(&FEITOS_12258);
Val PALCO_12263=U;static Raiz R_PALCO_12263(&PALCO_12263);

static Val C_f_12324(Fn* self,const Val* a,int n){Val a_12325=(n>0?a[0]:U);Val c_12326=(n>1?a[1]:U);if((len(get(TELA_12255,&T[1342],HH[126]))<3)){push(get(TELA_12255,&T[1342],HH[127]),arr({a_12325,c_12326}));}return U;}
static Fn F_f_12324=fixo(C_f_12324);
static Val C_f_12323(Fn* self,const Val* a,int n){return obj(KS694,{fnv(&F_f_12324)});}
static Fn F_f_12323=fixo(C_f_12323);
static Val C_f_12322(Fn* self,const Val* a,int n){j_inc(TELA_12255,&T[1343],HH[125],1,false);return U;}
static Fn F_f_12322=fixo(C_f_12322);
static Val C_f_12309(Fn* self,const Val* a,int n){Val k_12308=self->c[0];Val p_12310=(n>0?a[0]:U);return Go{idx(MAQUETES_63,k_12308)}({p_12310});}
static Val C_f_12302(Fn* self,const Val* a,int n){return nv(0.0);}
static Fn F_f_12302=fixo(C_f_12302);

Val pode_12266(Val quem_12267){return ((tru(idx(QUEM_12241,quem_12267))&&!nil(idx(PODE_12243,quem_12267)))?j_text({idx(PODE_12243,quem_12267),T[1336].v()}):NIL);}
static Val W_pode_12266(Fn*,const Val* a,int n){return pode_12266((n>0?a[0]:U));}
Fn F_pode_12266=fixo(W_pode_12266);
Val novo_12268(Val quem_12269,Val o_12270){Val q_12271=idx(QUEM_12241,quem_12269);Val e_12272=oas{({Val t2270_=objn(KS689,15);Val* q=t2270_.obj()->v;q[0]=nv(0.0);q[1]=nv(0.0);q[2]=nv(0.0);q[3]=arrc(241,2);q[4]=nv(0.0);q[5]=nv(0.0);q[6]=T[742].v();q[7]=nv(1.0);q[8]=nv(0.0);q[9]=nv(0.0);q[10]=T[1278].v();q[11]=quem_12269;q[12]=quem_12269;q[13]=(tru(q_12271)?get(q_12271,&T[11],HH[38]):fnv(&F_draw_8108));q[14]=NIL;t2270_;})}({(tru(q_12271)?get(q_12271,&T[1337],HH[39]):q_12271),o_12270});if(tru(get(e_12272,&T[743],HH[40]))){springs_7861(e_12272,nv(0.0),G_64,bv(true));}return e_12272;}
static Val W_novo_12268(Fn*,const Val* a,int n){return novo_12268((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_novo_12268=fixo(W_novo_12268);
Val pose_12273(Val e_12274,Val nome_12275){if(tru(get(e_12274,&T[1338],HH[41]))){{Val t2272_=okeys(get(e_12274,&T[1338],HH[42]));for(uint32_t t2273_=0;t2273_<t2272_.arr()->n;t2273_++){Val k_12278=t2272_.arr()->d[t2273_];seti(e_12274,k_12278,(is(k_12278,T[960].v())?T[742].v():(is(k_12278,T[1132].v())?nv((-9.0)):nv(0.0))));}}}Val P_12276=idx(POSES_12242,get(e_12274,&T[1339],HH[43]));Val q_12277=(tru(P_12276)?idx(P_12276,nome_12275):P_12276);set(e_12274,&T[1338],HH[44],(tru(q_12277)?q_12277:NIL));if(tru(q_12277)){set(e_12274,&T[960],HH[45],T[742].v());oas{e_12274}({q_12277});}else {set(e_12274,&T[960],HH[46],nome_12275);}return U;}
static Val W_pose_12273(Fn*,const Val* a,int n){return pose_12273((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_pose_12273=fixo(W_pose_12273);
Val molas_12279(Val e_12280,Val dt_12281,Val x_12282,Val y_12283,Val z_12284,Val yaw_12285){set(e_12280,&T[972],HH[47],yaw_12285);Val L_12286=get(e_12280,&T[1015],HH[48]);Val x0_12287=(tru(L_12286)?nv(num(idx(L_12286,0))):x_12282);Val y0_12288=(tru(L_12286)?nv(num(idx(L_12286,1))):y_12283);Val z0_12289=(tru(L_12286)?nv(num(idx(L_12286,2))):z_12284);bool longe_12290=(!tru(L_12286)||(((std::fabs((num(x_12282)-num(x0_12287)))+std::fabs((num(y_12283)-num(y0_12288))))+std::fabs((num(z_12284)-num(z0_12289))))>jmax(0.9,(num(dt_12281)*7.0))));double n_12291=(longe_12290?1.0:jmax(1.0,std::ceil(((jmin(num(dt_12281),1.0)/0.034)-0.001))));{int32_t i_12292=1;for(;(double(i_12292)<=n_12291);({(i_12292++);})){double u_12293=(double(i_12292)/n_12291);set(e_12280,&T[100],HH[49],add(x0_12287,nv(((num(x_12282)-num(x0_12287))*u_12293))));set(e_12280,&T[161],HH[50],add(y0_12288,nv(((num(y_12283)-num(y0_12288))*u_12293))));set(e_12280,&T[711],HH[51],add(z0_12289,nv(((num(z_12284)-num(z0_12289))*u_12293))));springs_7861(e_12280,nv((num(dt_12281)/n_12291)),G_64,bv(longe_12290));}}set(e_12280,&T[100],HH[55],set(e_12280,&T[161],HH[54],set(e_12280,&T[711],HH[53],set(e_12280,&T[972],HH[52],nv(0.0)))));return U;}
Val passa_12294(Val e_12295,Val dt_12296,Val v_12297,Val x_12298,Val y_12299,Val z_12300,Val yaw_12301){set(e_12295,&T[959],HH[56],bv((num(v_12297)>0.05)));set(e_12295,&T[963],HH[57],((num(v_12297)>3.1)?nv(1.0):nv(0.0)));({Val t2276_=e_12295;set(t2276_,&T[962],HH[60],add(get(t2276_,&T[962],HH[58]),nv(((num(v_12297)*num(dt_12296))*(tru(get(e_12295,&T[963],HH[59]))?1.25:1.55)))));});if(is(get(e_12295,&T[1339],HH[61]),T[1169].v())){set(e_12295,&T[1165],HH[64],nv(jmax(0.0,jmin(1.0,num(add(get(e_12295,&T[1165],HH[62]),(tru(get(e_12295,&T[1340],HH[63]))?nv((num(dt_12296)*1.3)):nv(((-num(dt_12296))*0.9)))))))));}if(tru(get(e_12295,&T[743],HH[65]))){molas_12279(e_12295,dt_12296,x_12298,y_12299,z_12300,yaw_12301);}if(tru(get(e_12295,&T[1341],HH[66]))){idle_7854(e_12295,dt_12296,G_64);}return U;}
static Val W_passa_12294(Fn*,const Val* a,int n){return passa_12294((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U),(n>3?a[3]:U),(n>4?a[4]:U),(n>5?a[5]:U),(n>6?a[6]:U));}
Fn F_passa_12294=fixo(W_passa_12294);
Val alguem_12303(Val p_12304,Val e_12305,Val fora_12306){Val g_12307=G_64;if(tru(fora_12306)){set(FORA_12249,&T[49],HH[68],get(G_64,&T[49],HH[67]));set(FORA_12249,&T[714],HH[70],get(G_64,&T[714],HH[69]));(g_12307=FORA_12249);}Go{get(e_12305,&T[11],HH[71])}({p_12304,e_12305,g_12307,obj(KS570,{get(e_12305,&T[969],HH[72])})});return U;}
static Val W_alguem_12303(Fn*,const Val* a,int n){return alguem_12303((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_alguem_12303=fixo(W_alguem_12303);
Val coisa_12311(Val nome_12313,Val item_12314,Val t_12315){Val f_12316=idx(COISAS_12251,nome_12313);if(tru(f_12316)){Go{f_12316}({PENV,t_12315,G_64});}else {if(tru(item_12314)){draw_1676(item_12314,t_12315);}}return U;}
static Val W_coisa_12311(Fn*,const Val* a,int n){return coisa_12311((n>1?a[1]:U),(n>2?a[2]:U),(n>3?a[3]:U));}
Fn F_coisa_12311=fixo(W_coisa_12311);
bool tem_12317(Val nome_12318,Val item_12319){return (!!tru(idx(COISAS_12251,nome_12318))||(!!tru(item_12319)&&!!tru(idx(D_1527,item_12319))));}
static Val W_tem_12317(Fn*,const Val* a,int n){return bv(tem_12317((n>0?a[0]:U),(n>1?a[1]:U)));}
Fn F_tem_12317=fixo(W_tem_12317);
Val nada_12320(){return U;}
static Val W_nada_12320(Fn*,const Val* a,int n){return nada_12320();}
Fn F_nada_12320=fixo(W_nada_12320);
Val pagina_12327(Val p_12328,Val nome_12329,Val t_12330){set(TELA_12255,&T[1342],HH[73],arr0());set(TELA_12255,&T[1343],HH[74],nv(0.0));Go{idx(PAGINAS_12254,nome_12329)}({TELA_12255,nv(1.5),nv(1.0),t_12330});return obj(KS690,{get(TELA_12255,&T[1342],HH[75]),bv((num(get(TELA_12255,&T[1343],HH[76]))>8.0)),idx(foto_237,0)});}
static Val W_pagina_12327(Fn*,const Val* a,int n){return pagina_12327((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_pagina_12327=fixo(W_pagina_12327);
Val jogo_12331(Val nome_12332){Val f_12333=idx(FEITOS_12258,nome_12332);Val o_12334=(tru(f_12333)?Go{f_12333}({}):idx(JOGOS_60,nome_12332));if(!tru(o_12334)){return NIL;}Val st_12335=obj(KS691,{m_fill(arrn(jmax(1.0,num(get(o_12334,&T[791],HH[77])))),nv((-9.0))),nv(0.0),nv(0.0),nv(0.0),arrc(416,5),T[989].v(),nv(0.0),nv((-1.0)),nv((-9.0)),nv((-9.0)),get(G_64,&T[49],HH[78]),nv((-9.0))});{Val t2279_=items(CH_10106);for(uint32_t t2278_=0;t2278_<t2279_.arr()->n;t2278_++){Val q_12336=t2279_.arr()->d[t2278_];set(q_12336,&T[779],HH[80],set(q_12336,&T[709],HH[79],nv(0.0)));}}{Val t2281_=items(BELL_4523);for(uint32_t t2280_=0;t2280_<t2281_.arr()->n;t2280_++){Val q_12337=t2281_.arr()->d[t2280_];set(q_12337,&T[779],HH[82],set(q_12337,&T[709],HH[81],nv(0.0)));}}{Val t2283_=items(CH_10106);for(uint32_t t2282_=0;t2282_<t2283_.arr()->n;t2282_++){Val q_12338=t2283_.arr()->d[t2282_];set(q_12338,&T[820],HH[83],nv((-9.0)));}}{Val t2285_=items(BELL_4523);for(uint32_t t2284_=0;t2284_<t2285_.arr()->n;t2284_++){Val q_12339=t2285_.arr()->d[t2284_];set(q_12339,&T[820],HH[84],nv((-9.0)));}}return obj(KS692,{nome_12332,o_12334,st_12335});}
static Val W_jogo_12331(Fn*,const Val* a,int n){return jogo_12331((n>0?a[0]:U));}
Fn F_jogo_12331=fixo(W_jogo_12331);
Val medida_12340(Val o_12341,Val k_12342){Val v_12343=idx(get(o_12341,&T[843],HH[85]),k_12342);return (is(j_typeof(v_12343),T[9].v())?Go{v_12343}({bv(true)}):(tru(v_12343)?v_12343:nv(0.0)));}
Val jogoDados_12344(Val s_12345){Val o_12346=get(s_12345,&T[15],HH[86]);Val pos_12347=arr0();{int32_t i_12348=0;for(;(double(i_12348)<num(get(o_12346,&T[791],HH[87])));({(i_12348++);})){push(pos_12347,Go{get(o_12346,&T[1344],HH[88])}({iv(i_12348),get(s_12345,&T[782],HH[89])}));}}return obj(KS693,{get(o_12346,&T[791],HH[90]),medida_12340(o_12346,T[14].v()),medida_12340(o_12346,T[683].v()),medida_12340(o_12346,T[148].v()),medida_12340(o_12346,T[1345].v()),medida_12340(o_12346,T[1346].v()),medida_12340(o_12346,T[354].v()),medida_12340(o_12346,T[1301].v()),({Val t2288_=get(get(o_12346,&T[843],HH[91]),&T[1347],HH[92]);tru(t2288_)?t2288_:NIL;}),pos_12347,get(o_12346,&T[702],HH[93])});}
static Val W_jogoDados_12344(Fn*,const Val* a,int n){return jogoDados_12344((n>0?a[0]:U));}
Fn F_jogoDados_12344=fixo(W_jogoDados_12344);
Val acende_12349(Val s_12350,Val k_12351){Val st_12352=get(s_12350,&T[782],HH[94]);if(((num(k_12351)<0.0)||(num(k_12351)>=num(get(get(s_12350,&T[15],HH[95]),&T[791],HH[96]))))){set(st_12352,&T[1207],HH[97],NIL);return U;}seti(get(st_12352,&T[674],HH[98]),k_12351,get(G_64,&T[49],HH[99]));set(st_12352,&T[1207],HH[100],k_12351);j_inc(st_12352,&T[1348],HH[101],1,false);if((tru(idx(CH_10106,k_12351))&&is(get(s_12350,&T[1349],HH[102]),T[244].v()))){({Val t2289_=idx(CH_10106,k_12351);set(t2289_,&T[709],HH[104],add(get(t2289_,&T[709],HH[103]),nv((2.6*(tru(mod(num(k_12351),2.0))?1.0:(-1.0))))));});set(idx(CH_10106,k_12351),&T[820],HH[106],get(G_64,&T[49],HH[105]));}if((tru(idx(BELL_4523,k_12351))&&is(get(s_12350,&T[1349],HH[107]),T[1350].v()))){({Val t2291_=idx(BELL_4523,k_12351);set(t2291_,&T[709],HH[109],add(get(t2291_,&T[709],HH[108]),nv((3.4*(tru(mod(num(k_12351),2.0))?1.0:(-1.0))))));});set(idx(BELL_4523,k_12351),&T[820],HH[111],get(G_64,&T[49],HH[110]));}return U;}
static Val W_acende_12349(Fn*,const Val* a,int n){return acende_12349((n>0?a[0]:U),(n>1?a[1]:U));}
Fn F_acende_12349=fixo(W_acende_12349);
Val jogoDesenha_12353(Val p_12354,Val s_12355,Val dt_12356){{Val t2294_=items(CH_10106);for(uint32_t t2293_=0;t2293_<t2294_.arr()->n;t2293_++){Val q_12358=t2294_.arr()->d[t2293_];{({Val t2295_=q_12358;set(t2295_,&T[709],HH[115],add(get(t2295_,&T[709],HH[112]),nv(((((-num(get(q_12358,&T[779],HH[113])))*30.0)-(num(get(q_12358,&T[709],HH[114]))*1.6))*num(dt_12356)))));});set(q_12358,&T[779],HH[118],nv(jmax((-0.6),jmin(0.6,num(add(get(q_12358,&T[779],HH[116]),nv((num(get(q_12358,&T[709],HH[117]))*num(dt_12356)))))))));}}}bellTick_4785(dt_12356);Val era_12357=get(G_64,&T[843],HH[119]);set(G_64,&T[843],HH[120],PALCO_12263);Go{get(get(s_12355,&T[15],HH[121]),&T[808],HH[122])}({p_12354,G_64,get(s_12355,&T[782],HH[123])});set(G_64,&T[843],HH[124],era_12357);return U;}
static Val W_jogoDesenha_12353(Fn*,const Val* a,int n){return jogoDesenha_12353((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_jogoDesenha_12353=fixo(W_jogoDesenha_12353);
Val ar_12359(){return draw_10052(G_64);}
static Val W_ar_12359(Fn*,const Val* a,int n){return ar_12359();}
Fn F_ar_12359=fixo(W_ar_12359);

void init_cenas(){
D3_12238=get(ALIEN3_46,&T[1314],HH[0]);

QUEM_12241=({Val t2264_=objn(KS659,50);Val* q=t2264_.obj()->v;q[0]=obj(KS660,{fnv(&F_cat_8125)});q[1]=obj(KS661,{fnv(&F_cat_8125),objc(KS662,11249,1)});q[2]=obj(KS660,{fnv(&F_mochibu_8600)});q[3]=obj(KS660,{fnv(&F_hen_8304)});q[4]=obj(KS660,{fnv(&F_dog_8341)});q[5]=obj(KS660,{fnv(&F_sparrow_8359)});q[6]=obj(KS660,{fnv(&F_fox_8469)});q[7]=obj(KS660,{fnv(&F_tortoise_8434)});q[8]=obj(KS661,{fnv(&F_frog_8379),objc(KS663,1627,1)});q[9]=obj(KS660,{fnv(&F_hedgehog_8398)});q[10]=obj(KS660,{fnv(&F_crab_8413)});q[11]=obj(KS660,{fnv(&F_bat_8370)});q[12]=obj(KS660,{fnv(&F_goat_8323)});q[13]=obj(KS660,{fnv(&F_sopro_8498)});q[14]=obj(KS660,{fnv(&F_luminho_8488)});q[15]=obj(KS661,{fnv(&F_duck_8389),objc(KS664,6290,1)});q[16]=obj(KS660,{fnv(&F_owlNap_8546)});q[17]=obj(KS660,{fnv(&F_cartDraw_10281)});q[18]=obj(KS661,{fnv(&F_draw_8108),objc(KS665,11250,1)});q[19]=obj(KS661,{fnv(&F_draw_8108),objc(KS665,11251,1)});q[20]=obj(KS661,{fnv(&F_draw_8108),objc(KS666,6290,1)});q[21]=obj(KS660,{get(ALIEN_45,&T[1315],HH[1])});q[22]=obj(KS660,{get(ALIEN_45,&T[1316],HH[2])});q[23]=obj(KS660,{get(ALIEN_45,&T[1317],HH[3])});q[24]=obj(KS660,{get(ALIEN_45,&T[1271],HH[4])});q[25]=obj(KS660,{get(ALIEN_45,&T[1318],HH[5])});q[26]=obj(KS660,{get(ALIEN_45,&T[1319],HH[6])});q[27]=obj(KS660,{get(ALIEN_45,&T[1320],HH[7])});q[28]=obj(KS660,{get(ALIEN_45,&T[1270],HH[8])});q[29]=obj(KS660,{get(ALIEN_45,&T[1298],HH[9])});q[30]=obj(KS660,{get(ALIEN_45,&T[1321],HH[10])});q[31]=obj(KS660,{get(ALIEN_45,&T[1144],HH[11])});q[32]=obj(KS661,{get(ALIEN_45,&T[1147],HH[12]),objc(KS667,11252,2)});q[33]=obj(KS660,{get(ALIEN_45,&T[1322],HH[13])});q[34]=obj(KS661,{get(ALIEN_45,&T[1150],HH[14]),objc(KS668,7691,1)});q[35]=obj(KS660,{get(ALIEN_45,&T[1155],HH[15])});q[36]=obj(KS661,{get(ALIEN_45,&T[1158],HH[16]),objc(KS669,11254,1)});q[37]=obj(KS661,{get(ALIEN_45,&T[1153],HH[17]),objc(KS670,6290,1)});q[38]=obj(KS660,{get(D3_12238,&T[1323],HH[18])});q[39]=obj(KS660,{get(D3_12238,&T[1166],HH[19])});q[40]=obj(KS660,{get(D3_12238,&T[1324],HH[20])});q[41]=obj(KS660,{get(D3_12238,&T[1325],HH[21])});q[42]=obj(KS661,{get(D3_12238,&T[1169],HH[22]),objc(KS671,1627,1)});q[43]=obj(KS660,{get(DRAW_9391,&T[1326],HH[23])});q[44]=obj(KS660,{get(DRAW_9391,&T[1248],HH[24])});q[45]=obj(KS660,{get(DRAW_9391,&T[1327],HH[25])});q[46]=obj(KS660,{get(DRAW_9391,&T[1243],HH[26])});q[47]=obj(KS660,{get(DRAW_9391,&T[1328],HH[27])});q[48]=obj(KS660,{get(DRAW_9688,&T[1329],HH[28])});q[49]=obj(KS660,{get(DRAW_9688,&T[1250],HH[29])});t2264_;});

POSES_12242=obj(KS672,{obj(KS673,{objc(KS673,11255,1)}),obj(KS674,{objc(KS573,11256,1),objc(KS675,11257,2)}),obj(KS676,{objc(KS320,6290,1)}),obj(KS676,{objc(KS320,6290,1)}),obj(KS676,{objc(KS320,6290,1)}),obj(KS664,{objc(KS664,6290,1)}),obj(KS677,{objc(KS677,6290,1)}),obj(KS676,{objc(KS676,6290,1)}),obj(KS678,{objc(KS678,11255,1)}),obj(KS679,{objc(KS680,6290,1)}),obj(KS671,{objc(KS681,6290,1)})});

PODE_12243=objc(KS682,11259,47);







FORA_12249=obj(KS683,{nv(0.0),nv(0.016),NIL,NIL,fnv(&F_f_12302),nv(0.0),NIL});


COISAS_12251=TRECO_49;

{Val t2266_=items(okeys(MAQUETES_63));for(uint32_t t2265_=0;t2265_<t2266_.arr()->n;t2265_++){Val k_12308=t2266_.arr()->d[t2265_];seti(COISAS_12251,j_text({T[1330].v(),k_12308}),clo(C_f_12309,{k_12308}));}}



PAGINAS_12254=({Val t2267_=objn(KS684,30);Val* q=t2267_.obj()->v;q[0]=fnv(&F_hill_10509);q[1]=fnv(&F_window1_10549);q[2]=fnv(&F_asleep_10574);q[3]=fnv(&F_fly_10597);q[4]=fnv(&F_bed_10607);q[5]=get(CARDS3_57,&T[1331],HH[30]);q[6]=get(CARDS3_57,&T[1332],HH[31]);q[7]=get(CARDS3_57,&T[1333],HH[32]);q[8]=get(CARDS3_57,&T[1334],HH[33]);q[9]=get(CARDS3_57,&T[1312],HH[34]);q[10]=get(CARDS3_57,&T[1335],HH[35]);q[11]=fnv(&F_escada_10808);q[12]=fnv(&F_convite_10832);q[13]=fnv(&F_chegada4_10848);q[14]=fnv(&F_noite4_10856);q[15]=fnv(&F_podio4_10891);q[16]=fnv(&F_festa4_10908);q[17]=fnv(&F_mapa4_10929);q[18]=fnv(&F_fita4_10941);q[19]=fnv(&F_voo4_10962);q[20]=fnv(&F_casa5_11104);q[21]=fnv(&F_choro5_11130);q[22]=fnv(&F_cha5_11152);q[23]=fnv(&F_torre5_11171);q[24]=fnv(&F_caminho5_11189);q[25]=fnv(&F_surpresa5_11205);q[26]=fnv(&F_bolo5_11231);q[27]=fnv(&F_foto5_11247);q[28]=fnv(&F_capa_11059);q[29]=fnv(&F_natal_11076);t2267_;});

TELA_12255=obj(KS685,{arr0(),nv(0.0)});

{for(int32_t t2268_=0;t2268_<14;t2268_++){Val k_12321=PV[11306+t2268_];seti(TELA_12255,k_12321,fnv(&F_nada_12320));}}
set(TELA_12255,&T[1224],HH[36],fnv(&F_f_12322));
set(TELA_12255,&T[1216],HH[37],fnv(&F_f_12323));

FEITOS_12258=obj(KS686,{fnv(&F_musicbox_10202),fnv(&F_cook_10254),fnv(&F_frogs_10277),fnv(&F_chimesPlay_10169),fnv(&F_dance_10343),fnv(&F_bells_10390)});






PALCO_12263=objc(KS687,11320,2);




CENAS_72=({Val t2269_=objn(KS688,16);Val* q=t2269_.obj()->v;q[0]=QUEM_12241;q[1]=COISAS_12251;q[2]=PAGINAS_12254;q[3]=fnv(&F_pode_12266);q[4]=fnv(&F_novo_12268);q[5]=fnv(&F_pose_12273);q[6]=fnv(&F_passa_12294);q[7]=fnv(&F_alguem_12303);q[8]=fnv(&F_coisa_12311);q[9]=fnv(&F_tem_12317);q[10]=fnv(&F_pagina_12327);q[11]=fnv(&F_jogo_12331);q[12]=fnv(&F_jogoDados_12344);q[13]=fnv(&F_acende_12349);q[14]=fnv(&F_jogoDesenha_12353);q[15]=fnv(&F_ar_12359);t2269_;});

}
