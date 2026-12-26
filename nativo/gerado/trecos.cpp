// made by nativo/conversor from html/fonte/trecos.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[10];
extern const double CT296[];const double CT296[]={0.0,0.62,(-0.6),0.18,1.05,(-1.05)};
extern const double CT297[];const double CT297[]={0.0,(-0.3),0.32,(-0.12),(-0.62),0.6};
extern const double CT298[];const double CT298[]={0.0,(-0.06),(-0.06),0.3,(-0.12),(-0.12)};
extern const double CT299[];const double CT299[]={0.62,0.46,0.48,0.4,0.3,0.3};
Val TRECO_50=U;static Raiz R_TRECO_50(&TRECO_50);
Val BALEIA_10168=U;static Raiz R_BALEIA_10168(&BALEIA_10168);


void nota_10169(){P_sph((-0.03),0.0,0.0,0.055,0.035,0.042);P_cap(0.02,0.0,0.01,0.02,0.0,0.2,0.012);P_cap(0.02,0.0,0.2,0.1,0.0,0.155,0.018,0.01);}
Val fita_10171(double z_10173,Val c_10174,int32_t k_10175,double w_10176,double a0_10177){P_c(c_10174,0.45);P_tor(0.0,0.0,z_10173,0.058,0.026);{for(int32_t t2066_=0;t2066_<2;t2066_++){int32_t s_10178=(CT12[t2066_]);{double a_10179=(a0_10177+(double(s_10178)*0.42));P_cap((std::cos(a_10179)*0.06),(std::sin(a_10179)*0.06),z_10173,(std::cos(a_10179)*(0.16+(w_10176*0.4))),(std::sin(a_10179)*0.16),(z_10173-0.21),0.024,0.02);P_cap((std::cos(a_10179)*(0.16+(w_10176*0.4))),(std::sin(a_10179)*0.16),(z_10173-0.21),(std::cos(a_10179)*(0.18+w_10176)),(std::sin(a_10179)*(0.2+(w_10176*0.6))),(z_10173-0.44),0.02,0.012);}}}return U;}
void poste_10180(){P_c(cor(0x8a5a36),0.4);P_cyl(0.0,0.0,(-0.05),0.055,0.045,1.05,0.012);P_c(cor(0xffcf4a),0.7);P_sph(0.0,0.0,1.02,0.055);}
Val sinal_10182(){P_glow(0.0,0.0,0.02,0.2,cor(0xffe27a),0.55);P_push();P_rx(1.5707963267948966);P_c(cor(0xffd23f),0.95,0.22);P_geo(T[59].v(),0.0,0.0,(-0.028),0.115,0.115,0.058);P_pop();return U;}
static Val W_sinal_10182(Fn*,const Val* a,int n){return sinal_10182();}
Fn F_sinal_10182=fixo(W_sinal_10182);
Val nuvem_10184(){P_c(cor(0xffffff),0.12,0.16);P_lod((-1.0));{for(int32_t t2067_=0;t2067_<6;t2067_++){double a_10186=(CT296[t2067_]);double b_10187=(CT297[t2067_]);double d_10188=(CT298[t2067_]);double r_10189=(CT299[t2067_]);P_sph(a_10186,b_10187,d_10188,r_10189,r_10189,(r_10189*0.78));}}P_lod(0.0);return U;}
static Val W_nuvem_10184(Fn*,const Val* a,int n){return nuvem_10184();}
Fn F_nuvem_10184=fixo(W_nuvem_10184);
Val nota_10190(){P_c(cor(0x3f7fbf),0.75,0.2);nota_10169();return U;}
static Val W_nota_10190(Fn*,const Val* a,int n){return nota_10190();}
Fn F_nota_10190=fixo(W_nota_10190);
Val mala_10192(){return suitcase_5438();}
static Val W_mala_10192(Fn*,const Val* a,int n){return mala_10192();}
Fn F_mala_10192=fixo(W_mala_10192);
Val papagaio_10194(Val t_10196){return parrot_8394(t_10196);}
static Val W_papagaio_10194(Fn*,const Val* a,int n){return papagaio_10194((n>1?a[1]:U));}
Fn F_papagaio_10194=fixo(W_papagaio_10194);
Val gaivota_10197(Val t_10199){return gull_8722(0.0,0.0,0.0,0.0,(num(t_10199)*5.0));}
static Val W_gaivota_10197(Fn*,const Val* a,int n){return gaivota_10197((n>1?a[1]:U));}
Fn F_gaivota_10197=fixo(W_gaivota_10197);
Val baleia_10200(Val p_10201,Val t_10202,Val G_10203){return Go{get(ALIEN_46,&T[1167],HH[0])}({p_10201,BALEIA_10168,G_10203});}
static Val W_baleia_10200(Fn*,const Val* a,int n){return baleia_10200((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_baleia_10200=fixo(W_baleia_10200);
Val fx_estrela_10204(){P_pat(9.0);P_c(cor(0xffffff),0.7,0.45);P_geo(T[59].v(),0.0,0.0,(-0.3),1.0,1.0,0.6);P_pat(0.0);return U;}
static Val W_fx_estrela_10204(Fn*,const Val* a,int n){return fx_estrela_10204();}
Fn F_fx_estrela_10204=fixo(W_fx_estrela_10204);
Val fx_bola_10206(){P_lod((-1.0));P_pat(9.0);P_c(cor(0xffffff),0.15,0.12);P_sph(0.0,0.0,0.0,1.0);P_pat(0.0);P_lod(0.0);return U;}
static Val W_fx_bola_10206(Fn*,const Val* a,int n){return fx_bola_10206();}
Fn F_fx_bola_10206=fixo(W_fx_bola_10206);
Val fx_lasca_10208(){P_c(cor(0xffffff),0.4);P_box(0.0,0.0,(-0.015),0.1,0.05,0.03,0.008);return U;}
static Val W_fx_lasca_10208(Fn*,const Val* a,int n){return fx_lasca_10208();}
Fn F_fx_lasca_10208=fixo(W_fx_lasca_10208);
Val fx_folha_10210(){P_c(cor(0xffffff),0.4);P_geo(T[62].v(),0.0,0.0,0.0,1.0,1.0,0.188);return U;}
static Val W_fx_folha_10210(Fn*,const Val* a,int n){return fx_folha_10210();}
Fn F_fx_folha_10210=fixo(W_fx_folha_10210);
Val fx_gota_10212(){P_c(cor(0xffffff),0.95,0.2);P_sph(0.0,0.0,0.0,0.038,0.038,0.05);return U;}
static Val W_fx_gota_10212(Fn*,const Val* a,int n){return fx_gota_10212();}
Fn F_fx_gota_10212=fixo(W_fx_gota_10212);
Val fx_coracao_10214(){P_push();P_basis(0.0,(-1.0),0.0,0.0,0.0,1.0,1.0,0.0,0.0);P_c(cor(0xffffff),0.85,0.15);P_geo(T[61].v(),0.0,0.0,(-0.35),1.0,1.0,0.7);P_pop();return U;}
static Val W_fx_coracao_10214(Fn*,const Val* a,int n){return fx_coracao_10214();}
Fn F_fx_coracao_10214=fixo(W_fx_coracao_10214);
Val fx_nota_10216(){P_c(cor(0xffffff),0.75,0.2);nota_10169();return U;}
static Val W_fx_nota_10216(Fn*,const Val* a,int n){return fx_nota_10216();}
Fn F_fx_nota_10216=fixo(W_fx_nota_10216);
Val fx_brisa_10218(){P_lod((-1.0));P_c(cor(0xffffff),0.2,0.35);Val q_10220=NIL;{int32_t i_10221=0;for(;(i_10221<=6);({(i_10221++);})){double v_10222=(double(i_10221)/6.0);Val c_10223=arr({nv((-v_10222)),nv(0.0),nv((std::sin((v_10222*4.0))*0.07))});if(tru(q_10220)){({Buf t2068_;t2068_.all(q_10220);t2068_.all(c_10223);t2068_.one(nv((0.018*(1.0-(v_10222*0.9)))));t2068_.one(nv((0.018*(1.0-(jmin(1.0,(v_10222+0.16))*0.9)))));P_cap(t2068_.n(0),t2068_.n(1),t2068_.n(2),t2068_.n(3),t2068_.n(4),t2068_.n(5),t2068_.n(6),t2068_.n(7));});}(q_10220=c_10223);}}P_lod(0.0);return U;}
static Val W_fx_brisa_10218(Fn*,const Val* a,int n){return fx_brisa_10218();}
Fn F_fx_brisa_10218=fixo(W_fx_brisa_10218);
Val fitas3_10224(Val t_10226){poste_10180();h_forEach(arrc(7955,3),[&](Val a0_,int32_t a1_,Val a2_)->void{Val c_10228=a0_;int32_t k_10229=a1_;fita_10171((0.62+(double(k_10229)*0.13)),c_10228,k_10229,(std::sin((((num(t_10226)*6.283185307179586)/3.25)+(double(k_10229)*1.3)))*0.1),(0.5+(double(k_10229)*0.3)));});return U;}
static Val W_fitas3_10224(Fn*,const Val* a,int n){return fitas3_10224((n>1?a[1]:U));}
Fn F_fitas3_10224=fixo(W_fitas3_10224);
Val fitas1_10230(Val t_10232){poste_10180();fita_10171(0.75,cor(0x7fd05a),0,(std::sin(((num(t_10232)*6.283185307179586)/3.25))*0.1),0.8);return U;}
static Val W_fitas1_10230(Fn*,const Val* a,int n){return fitas1_10230((n>1?a[1]:U));}
Fn F_fitas1_10230=fixo(W_fitas1_10230);
Val torto_10233(){return coqueiro_5829(nv(4.0),nv(1.05),objc(KS529,9487,3));}
static Val W_torto_10233(Fn*,const Val* a,int n){return torto_10233();}
Fn F_torto_10233=fixo(W_torto_10233);
Val reto_10235(){return coqueiro_5829(nv(7.0),nv(1.05),objc(KS495,500,2));}
static Val W_reto_10235(Fn*,const Val* a,int n){return reto_10235();}
Fn F_reto_10235=fixo(W_reto_10235);
Val rede_10237(){P_c(cor(0xe9dcc0),0.4);P_lod((-1.0));{int32_t k_10239=0;for(;(k_10239<7);({(k_10239++);})){P_cap((-0.34),((-0.3)+(double(k_10239)*0.1)),(0.02+(0.05*double(imod(k_10239,2)))),0.34,((-0.3)+(double(k_10239)*0.1)),(0.02+(0.05*double(imod((k_10239+1),2)))),0.014);P_cap(((-0.3)+(double(k_10239)*0.1)),(-0.34),0.04,((-0.3)+(double(k_10239)*0.1)),0.34,0.04,0.014);}}P_lod(0.0);P_c(cor(0xff7f5a),0.5);{int32_t k_10240=0;for(;(k_10240<5);({(k_10240++);})){P_sph(((-0.32)+(double(k_10240)*0.16)),(-0.36),0.05,0.045);}}return U;}
static Val W_rede_10237(Fn*,const Val* a,int n){return rede_10237();}
Fn F_rede_10237=fixo(W_rede_10237);
Val estrela_10241(Val t_10243){P_push();P_rz(((num(t_10243)*6.283185307179586)/3.25));P_push();P_rx(1.5707963267948966);P_c(cor(0xffd23f),0.95,0.3);P_geo(T[59].v(),0.0,0.0,(-0.05),0.2,0.2,0.1);P_pop();P_pop();P_glow(0.0,0.0,0.02,0.36,cor(0xffe27a),0.5);return U;}
static Val W_estrela_10241(Fn*,const Val* a,int n){return estrela_10241((n>1?a[1]:U));}
Fn F_estrela_10241=fixo(W_estrela_10241);
Val bolha_10244(){({int g_=caneta_glass(1);[&]()->Val{P_c(cor(0xbfeefb),0.98,0.12);P_al(0.4);P_sph(0.0,0.0,0.0,0.24);P_al(1.0);return U;}();caneta_glass(g_);U;});P_c(cor(0xffffff),0.6,0.9);P_sph((-0.08),0.1,0.1,0.035);return U;}
static Val W_bolha_10244(Fn*,const Val* a,int n){return bolha_10244();}
Fn F_bolha_10244=fixo(W_bolha_10244);
Val corrente_10247(Val t_10249){P_lod((-1.0));{int32_t k_10250=0;for(;(k_10250<3);({(k_10250++);})){double u_10251=mod(((num(t_10249)/1.625)+(double(k_10250)/3.0)),1.0);double y_10252=(double((k_10250-1))*0.24);P_c(cor(0xeafcff),0.7,0.4);P_box(((-0.9)+(u_10251*1.6)),y_10252,0.0,((0.62*std::sin((u_10251*3.141592653589793)))+0.04),0.05,0.02,0.008);}}P_lod(0.0);return U;}
static Val W_corrente_10247(Fn*,const Val* a,int n){return corrente_10247((n>1?a[1]:U));}
Fn F_corrente_10247=fixo(W_corrente_10247);
Val agua_viva_10253(Val t_10255){double b_10256=(std::sin(((num(t_10255)*6.283185307179586)/2.6))*0.05);P_c(cor(0xffb0dc),0.9,0.12);P_geo(T[51].v(),0.0,0.0,(0.02+b_10256),0.24,0.24,(0.2+b_10256));P_c(cor(0xff8fc8),0.7,0.1);P_tor(0.0,0.0,(0.03+b_10256),0.225,0.03);P_c(cor(0xffffff),0.7,0.2);{for(int32_t t2069_=0;t2069_<2;t2069_++){int32_t s_10257=(CT12[t2069_]);P_sph(0.15,(0.15+(double(s_10257)*0.07)),(0.12+b_10256),0.02,0.02,0.03);}}P_c(cor(0x2a1712),1.0);{for(int32_t t2070_=0;t2070_<2;t2070_++){int32_t s_10258=(CT12[t2070_]);P_sph(0.165,(0.165+(double(s_10258)*0.075)),(0.11+b_10256),0.018,0.018,0.026);}}return U;}
static Val W_agua_viva_10253(Fn*,const Val* a,int n){return agua_viva_10253((n>1?a[1]:U));}
Fn F_agua_viva_10253=fixo(W_agua_viva_10253);
Val tronco_10259(Val t_10261){double b_10262=(std::sin(((num(t_10261)*6.283185307179586)/3.25))*0.03);P_push();P_at(0.0,0.0,b_10262);P_rx(b_10262);P_c(cor(0xa57a54),0.35);P_pat(2.0);P_push();P_at((-0.5),0.0,0.0);P_ry(1.5707963267948966);P_cyl(0.0,0.0,0.0,0.15,0.13,1.0,0.03);P_pop();P_cap(0.1,0.05,0.08,0.2,0.16,0.3,0.05,0.03);P_pat(0.0);P_c(cor(0xe8cfa4),0.4);P_push();P_at(0.5,0.0,0.0);P_ry(1.5707963267948966);P_cyl(0.0,0.0,(-0.005),0.115,0.115,0.02,0.004);P_pop();P_c(cor(0x7cc262),0.35);P_pat(1.0);P_sph((-0.22),0.0,0.12,0.14,0.1,0.05);P_pat(0.0);P_pop();return U;}
static Val W_tronco_10259(Fn*,const Val* a,int n){return tronco_10259((n>1?a[1]:U));}
Fn F_tronco_10259=fixo(W_tronco_10259);
Val jangada_10263(Val t_10265){return saveiro_5944(t_10265,objc(KS19,9490,1));}
static Val W_jangada_10263(Fn*,const Val* a,int n){return jangada_10263((n>1?a[1]:U));}
Fn F_jangada_10263=fixo(W_jangada_10263);
Val aviao_10266(Val t_10268){return aviao_6282(obj(KS530,{t_10268,nv(20.0),nv(0.0)}));}
static Val W_aviao_10266(Fn*,const Val* a,int n){return aviao_10266((n>1?a[1]:U));}
Fn F_aviao_10266=fixo(W_aviao_10266);
Val coracao_10269(){P_push();P_basis(0.0,(-1.0),0.0,0.0,0.0,1.0,1.0,0.0,0.0);P_c(cor(0xff5f7e),0.85,0.15);P_geo(T[61].v(),0.0,0.0,(-0.045),0.13,0.13,0.09);P_pop();return U;}
static Val W_coracao_10269(Fn*,const Val* a,int n){return coracao_10269();}
Fn F_coracao_10269=fixo(W_coracao_10269);
Val castelo5_10271(){return castelo_7170(9);}
static Val W_castelo5_10271(Fn*,const Val* a,int n){return castelo5_10271();}
Fn F_castelo5_10271=fixo(W_castelo5_10271);
Val tombado5_10273(){return tombado_7180();}
static Val W_tombado5_10273(Fn*,const Val* a,int n){return tombado5_10273();}
Fn F_tombado5_10273=fixo(W_tombado5_10273);
Val bolo5a_10275(Val t_10277){return bolo_7693(1,t_10277);}
static Val W_bolo5a_10275(Fn*,const Val* a,int n){return bolo5a_10275((n>1?a[1]:U));}
Fn F_bolo5a_10275=fixo(W_bolo5a_10275);
Val bolo5b_10278(Val t_10280){return bolo_7693(0,t_10280);}
static Val W_bolo5b_10278(Fn*,const Val* a,int n){return bolo5b_10278((n>1?a[1]:U));}
Fn F_bolo5b_10278=fixo(W_bolo5b_10278);
Val bateria5_10281(){return bateria_7578();}
static Val W_bateria5_10281(Fn*,const Val* a,int n){return bateria5_10281();}
Fn F_bateria5_10281=fixo(W_bateria5_10281);
Val volto5_10283(){P_pat(2.0);P_c(cor(0xb5733f),0.45);{for(int32_t t2071_=0;t2071_<2;t2071_++){int32_t s_10285=(CT12[t2071_]);P_cap(0.0,(double(s_10285)*0.2),0.0,0.02,(double(s_10285)*0.17),0.62,0.022);P_cap((-0.2),(double(s_10285)*0.2),0.0,(-0.0),(double(s_10285)*0.17),0.6,0.018);}}P_push();P_at(0.012,0.0,0.34);P_ry(0.03);P_c(cor(0xc98a55),0.5);P_box(0.0,0.0,(-0.24),0.045,0.42,0.5,0.02);P_pat(0.0);P_c(cor(0xfffaf0),0.4);P_box(0.02,0.0,(-0.21),0.02,0.35,0.43,0.012);P_push();P_at(0.034,0.0,0.075);P_ry(1.5707963267948966);P_c(cor(0xff8fa8),0.5);P_tor(0.0,0.0,0.0,0.1,0.018);P_c(cor(0x5a3a4a),0.5);P_cap(0.0,0.0,0.005,(-0.066),0.0,0.005,0.011);P_cap(0.0,0.0,0.005,0.0,0.045,0.005,0.012);P_pop();P_c(cor(0xff5f7e),0.7,0.08);P_push();P_at(0.03,0.0,(-0.12));P_basis(0.0,(-1.0),0.0,0.0,0.0,1.0,1.0,0.0,0.0);P_geo(T[61].v(),0.0,0.0,(-0.008),0.055,0.055,0.02);P_pop();P_pop();P_c(cor(0xff5f7e),0.5);P_tor(0.0,0.0,0.62,0.03,0.01);return U;}
static Val W_volto5_10283(Fn*,const Val* a,int n){return volto5_10283();}
Fn F_volto5_10283=fixo(W_volto5_10283);
Val carro5a_10286(Val t_10288){return auto_7507(cor(0x4f9fe0),T[931].v(),t_10288);}
static Val W_carro5a_10286(Fn*,const Val* a,int n){return carro5a_10286((n>1?a[1]:U));}
Fn F_carro5a_10286=fixo(W_carro5a_10286);
Val carro5b_10289(Val t_10291){return auto_7507(cor(0xff7a5a),T[931].v(),t_10291);}
static Val W_carro5b_10289(Fn*,const Val* a,int n){return carro5b_10289((n>1?a[1]:U));}
Fn F_carro5b_10289=fixo(W_carro5b_10289);
Val carro5c_10292(Val t_10294){return auto_7507(cor(0xfff0c8),T[931].v(),t_10294);}
static Val W_carro5c_10292(Fn*,const Val* a,int n){return carro5c_10292((n>1?a[1]:U));}
Fn F_carro5c_10292=fixo(W_carro5c_10292);
Val van5_10295(Val t_10297){return auto_7507(cor(0xb98bdc),T[635].v(),t_10297);}
static Val W_van5_10295(Fn*,const Val* a,int n){return van5_10295((n>1?a[1]:U));}
Fn F_van5_10295=fixo(W_van5_10295);
Val taxi5_10298(Val t_10300){return auto_7507(cor(0xffcf3a),T[946].v(),t_10300);}
static Val W_taxi5_10298(Fn*,const Val* a,int n){return taxi5_10298((n>1?a[1]:U));}
Fn F_taxi5_10298=fixo(W_taxi5_10298);
Val onibus5_10301(Val t_10303){return auto_7507(cor(0xffb52a),T[945].v(),t_10303);}
static Val W_onibus5_10301(Fn*,const Val* a,int n){return onibus5_10301((n>1?a[1]:U));}
Fn F_onibus5_10301=fixo(W_onibus5_10301);
Val item_br_urso_10304(Val p_10305){return Go{get(TOY_6725,&T[934],HH[1])}({p_10305});}
static Val W_item_br_urso_10304(Fn*,const Val* a,int n){return item_br_urso_10304((n>0?a[0]:U));}
Fn F_item_br_urso_10304=fixo(W_item_br_urso_10304);
Val item_br_bola_10306(Val p_10307){return Go{get(TOY_6725,&T[966],HH[2])}({p_10307});}
static Val W_item_br_bola_10306(Fn*,const Val* a,int n){return item_br_bola_10306((n>0?a[0]:U));}
Fn F_item_br_bola_10306=fixo(W_item_br_bola_10306);
Val item_br_livro_10308(Val p_10309){return Go{get(TOY_6725,&T[613],HH[3])}({p_10309});}
static Val W_item_br_livro_10308(Fn*,const Val* a,int n){return item_br_livro_10308((n>0?a[0]:U));}
Fn F_item_br_livro_10308=fixo(W_item_br_livro_10308);
Val item_br_boneca_10310(Val p_10311){return Go{get(TOY_6725,&T[930],HH[4])}({p_10311});}
static Val W_item_br_boneca_10310(Fn*,const Val* a,int n){return item_br_boneca_10310((n>0?a[0]:U));}
Fn F_item_br_boneca_10310=fixo(W_item_br_boneca_10310);
Val item_br_dino_10312(Val p_10313){return Go{get(TOY_6725,&T[1207],HH[5])}({p_10313});}
static Val W_item_br_dino_10312(Fn*,const Val* a,int n){return item_br_dino_10312((n>0?a[0]:U));}
Fn F_item_br_dino_10312=fixo(W_item_br_dino_10312);
Val item_br_meia_10314(Val p_10315){return Go{get(TOY_6725,&T[1208],HH[6])}({p_10315});}
static Val W_item_br_meia_10314(Fn*,const Val* a,int n){return item_br_meia_10314((n>0?a[0]:U));}
Fn F_item_br_meia_10314=fixo(W_item_br_meia_10314);
Val item_br_carro_10316(Val p_10317){return Go{get(TOY_6725,&T[931],HH[7])}({p_10317});}
static Val W_item_br_carro_10316(Fn*,const Val* a,int n){return item_br_carro_10316((n>0?a[0]:U));}
Fn F_item_br_carro_10316=fixo(W_item_br_carro_10316);
Val item_br_pandeiro_10318(Val p_10319){return Go{get(TOY_6725,&T[1209],HH[8])}({p_10319});}
static Val W_item_br_pandeiro_10318(Fn*,const Val* a,int n){return item_br_pandeiro_10318((n>0?a[0]:U));}
Fn F_item_br_pandeiro_10318=fixo(W_item_br_pandeiro_10318);

void init_trecos(){








BALEIA_10168=obj(KS527,{nv(1.0),nv(3.0),T[756].v(),nv(0.0),arrc(456,2),nv(0.0),nv(0.0),nv(0.0)});

TRECO_50=({Val t2065_=objn(KS528,48);Val* q=t2065_.obj()->v;q[0]=fnv(&F_sinal_10182);q[1]=fnv(&F_nuvem_10184);q[2]=fnv(&F_nota_10190);q[3]=fnv(&F_mala_10192);q[4]=fnv(&F_papagaio_10194);q[5]=fnv(&F_gaivota_10197);q[6]=fnv(&F_baleia_10200);q[7]=fnv(&F_fx_estrela_10204);q[8]=fnv(&F_fx_bola_10206);q[9]=fnv(&F_fx_lasca_10208);q[10]=fnv(&F_fx_folha_10210);q[11]=fnv(&F_fx_gota_10212);q[12]=fnv(&F_fx_coracao_10214);q[13]=fnv(&F_fx_nota_10216);q[14]=fnv(&F_fx_brisa_10218);q[15]=fnv(&F_fitas3_10224);q[16]=fnv(&F_fitas1_10230);q[17]=fnv(&F_torto_10233);q[18]=fnv(&F_reto_10235);q[19]=fnv(&F_rede_10237);q[20]=fnv(&F_estrela_10241);q[21]=fnv(&F_bolha_10244);q[22]=fnv(&F_corrente_10247);q[23]=fnv(&F_agua_viva_10253);q[24]=fnv(&F_tronco_10259);q[25]=fnv(&F_jangada_10263);q[26]=fnv(&F_aviao_10266);q[27]=fnv(&F_coracao_10269);q[28]=fnv(&F_castelo5_10271);q[29]=fnv(&F_tombado5_10273);q[30]=fnv(&F_bolo5a_10275);q[31]=fnv(&F_bolo5b_10278);q[32]=fnv(&F_bateria5_10281);q[33]=fnv(&F_volto5_10283);q[34]=fnv(&F_carro5a_10286);q[35]=fnv(&F_carro5b_10289);q[36]=fnv(&F_carro5c_10292);q[37]=fnv(&F_van5_10295);q[38]=fnv(&F_taxi5_10298);q[39]=fnv(&F_onibus5_10301);q[40]=fnv(&F_item_br_urso_10304);q[41]=fnv(&F_item_br_bola_10306);q[42]=fnv(&F_item_br_livro_10308);q[43]=fnv(&F_item_br_boneca_10310);q[44]=fnv(&F_item_br_dino_10312);q[45]=fnv(&F_item_br_meia_10314);q[46]=fnv(&F_item_br_carro_10316);q[47]=fnv(&F_item_br_pandeiro_10318);t2065_;});

}
