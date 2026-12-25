// made by nativo/conversor from html/fonte/trecos.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[10];
extern const double CT296[];const double CT296[]={0.0,0.62,(-0.6),0.18,1.05,(-1.05)};
extern const double CT297[];const double CT297[]={0.0,(-0.3),0.32,(-0.12),(-0.62),0.6};
extern const double CT298[];const double CT298[]={0.0,(-0.06),(-0.06),0.3,(-0.12),(-0.12)};
extern const double CT299[];const double CT299[]={0.62,0.46,0.48,0.4,0.3,0.3};
Val TRECO_50=U;static Raiz R_TRECO_50(&TRECO_50);
Val BALEIA_10160=U;static Raiz R_BALEIA_10160(&BALEIA_10160);


void nota_10161(){P_sph((-0.03),0.0,0.0,0.055,0.035,0.042);P_cap(0.02,0.0,0.01,0.02,0.0,0.2,0.012);P_cap(0.02,0.0,0.2,0.1,0.0,0.155,0.018,0.01);}
Val fita_10163(double z_10165,Val c_10166,int32_t k_10167,double w_10168,double a0_10169){P_c(c_10166,0.45);P_tor(0.0,0.0,z_10165,0.058,0.026);{for(int32_t t2065_=0;t2065_<2;t2065_++){int32_t s_10170=(CT12[t2065_]);{double a_10171=(a0_10169+(double(s_10170)*0.42));P_cap((std::cos(a_10171)*0.06),(std::sin(a_10171)*0.06),z_10165,(std::cos(a_10171)*(0.16+(w_10168*0.4))),(std::sin(a_10171)*0.16),(z_10165-0.21),0.024,0.02);P_cap((std::cos(a_10171)*(0.16+(w_10168*0.4))),(std::sin(a_10171)*0.16),(z_10165-0.21),(std::cos(a_10171)*(0.18+w_10168)),(std::sin(a_10171)*(0.2+(w_10168*0.6))),(z_10165-0.44),0.02,0.012);}}}return U;}
void poste_10172(){P_c(cor(0x8a5a36),0.4);P_cyl(0.0,0.0,(-0.05),0.055,0.045,1.05,0.012);P_c(cor(0xffcf4a),0.7);P_sph(0.0,0.0,1.02,0.055);}
Val sinal_10174(){P_glow(0.0,0.0,0.02,0.2,cor(0xffe27a),0.55);P_push();P_rx(1.5707963267948966);P_c(cor(0xffd23f),0.95,0.22);P_geo(T[59].v(),0.0,0.0,(-0.028),0.115,0.115,0.058);P_pop();return U;}
static Val W_sinal_10174(Fn*,const Val* a,int n){return sinal_10174();}
Fn F_sinal_10174=fixo(W_sinal_10174);
Val nuvem_10176(){P_c(cor(0xffffff),0.12,0.16);P_lod((-1.0));{for(int32_t t2066_=0;t2066_<6;t2066_++){double a_10178=(CT296[t2066_]);double b_10179=(CT297[t2066_]);double d_10180=(CT298[t2066_]);double r_10181=(CT299[t2066_]);P_sph(a_10178,b_10179,d_10180,r_10181,r_10181,(r_10181*0.78));}}P_lod(0.0);return U;}
static Val W_nuvem_10176(Fn*,const Val* a,int n){return nuvem_10176();}
Fn F_nuvem_10176=fixo(W_nuvem_10176);
Val nota_10182(){P_c(cor(0x3f7fbf),0.75,0.2);nota_10161();return U;}
static Val W_nota_10182(Fn*,const Val* a,int n){return nota_10182();}
Fn F_nota_10182=fixo(W_nota_10182);
Val mala_10184(){return suitcase_5430();}
static Val W_mala_10184(Fn*,const Val* a,int n){return mala_10184();}
Fn F_mala_10184=fixo(W_mala_10184);
Val papagaio_10186(Val t_10188){return parrot_8386(t_10188);}
static Val W_papagaio_10186(Fn*,const Val* a,int n){return papagaio_10186((n>1?a[1]:U));}
Fn F_papagaio_10186=fixo(W_papagaio_10186);
Val gaivota_10189(Val t_10191){return gull_8714(0.0,0.0,0.0,0.0,(num(t_10191)*5.0));}
static Val W_gaivota_10189(Fn*,const Val* a,int n){return gaivota_10189((n>1?a[1]:U));}
Fn F_gaivota_10189=fixo(W_gaivota_10189);
Val baleia_10192(Val p_10193,Val t_10194,Val G_10195){return Go{get(ALIEN_46,&T[1163],HH[0])}({p_10193,BALEIA_10160,G_10195});}
static Val W_baleia_10192(Fn*,const Val* a,int n){return baleia_10192((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_baleia_10192=fixo(W_baleia_10192);
Val fx_estrela_10196(){P_pat(9.0);P_c(cor(0xffffff),0.7,0.45);P_geo(T[59].v(),0.0,0.0,(-0.3),1.0,1.0,0.6);P_pat(0.0);return U;}
static Val W_fx_estrela_10196(Fn*,const Val* a,int n){return fx_estrela_10196();}
Fn F_fx_estrela_10196=fixo(W_fx_estrela_10196);
Val fx_bola_10198(){P_lod((-1.0));P_pat(9.0);P_c(cor(0xffffff),0.15,0.12);P_sph(0.0,0.0,0.0,1.0);P_pat(0.0);P_lod(0.0);return U;}
static Val W_fx_bola_10198(Fn*,const Val* a,int n){return fx_bola_10198();}
Fn F_fx_bola_10198=fixo(W_fx_bola_10198);
Val fx_lasca_10200(){P_c(cor(0xffffff),0.4);P_box(0.0,0.0,(-0.015),0.1,0.05,0.03,0.008);return U;}
static Val W_fx_lasca_10200(Fn*,const Val* a,int n){return fx_lasca_10200();}
Fn F_fx_lasca_10200=fixo(W_fx_lasca_10200);
Val fx_folha_10202(){P_c(cor(0xffffff),0.4);P_geo(T[62].v(),0.0,0.0,0.0,1.0,1.0,0.188);return U;}
static Val W_fx_folha_10202(Fn*,const Val* a,int n){return fx_folha_10202();}
Fn F_fx_folha_10202=fixo(W_fx_folha_10202);
Val fx_gota_10204(){P_c(cor(0xffffff),0.95,0.2);P_sph(0.0,0.0,0.0,0.038,0.038,0.05);return U;}
static Val W_fx_gota_10204(Fn*,const Val* a,int n){return fx_gota_10204();}
Fn F_fx_gota_10204=fixo(W_fx_gota_10204);
Val fx_coracao_10206(){P_push();P_basis(0.0,(-1.0),0.0,0.0,0.0,1.0,1.0,0.0,0.0);P_c(cor(0xffffff),0.85,0.15);P_geo(T[61].v(),0.0,0.0,(-0.35),1.0,1.0,0.7);P_pop();return U;}
static Val W_fx_coracao_10206(Fn*,const Val* a,int n){return fx_coracao_10206();}
Fn F_fx_coracao_10206=fixo(W_fx_coracao_10206);
Val fx_nota_10208(){P_c(cor(0xffffff),0.75,0.2);nota_10161();return U;}
static Val W_fx_nota_10208(Fn*,const Val* a,int n){return fx_nota_10208();}
Fn F_fx_nota_10208=fixo(W_fx_nota_10208);
Val fx_brisa_10210(){P_lod((-1.0));P_c(cor(0xffffff),0.2,0.35);Val q_10212=NIL;{int32_t i_10213=0;for(;(i_10213<=6);({(i_10213++);})){double v_10214=(double(i_10213)/6.0);Val c_10215=arr({nv((-v_10214)),nv(0.0),nv((std::sin((v_10214*4.0))*0.07))});if(tru(q_10212)){({Buf t2067_;t2067_.all(q_10212);t2067_.all(c_10215);t2067_.one(nv((0.018*(1.0-(v_10214*0.9)))));t2067_.one(nv((0.018*(1.0-(jmin(1.0,(v_10214+0.16))*0.9)))));P_cap(t2067_.n(0),t2067_.n(1),t2067_.n(2),t2067_.n(3),t2067_.n(4),t2067_.n(5),t2067_.n(6),t2067_.n(7));});}(q_10212=c_10215);}}P_lod(0.0);return U;}
static Val W_fx_brisa_10210(Fn*,const Val* a,int n){return fx_brisa_10210();}
Fn F_fx_brisa_10210=fixo(W_fx_brisa_10210);
Val fitas3_10216(Val t_10218){poste_10172();h_forEach(arrc(7936,3),[&](Val a0_,int32_t a1_,Val a2_)->void{Val c_10220=a0_;int32_t k_10221=a1_;fita_10163((0.62+(double(k_10221)*0.13)),c_10220,k_10221,(std::sin((((num(t_10218)*6.283185307179586)/3.25)+(double(k_10221)*1.3)))*0.1),(0.5+(double(k_10221)*0.3)));});return U;}
static Val W_fitas3_10216(Fn*,const Val* a,int n){return fitas3_10216((n>1?a[1]:U));}
Fn F_fitas3_10216=fixo(W_fitas3_10216);
Val fitas1_10222(Val t_10224){poste_10172();fita_10163(0.75,cor(0x7fd05a),0,(std::sin(((num(t_10224)*6.283185307179586)/3.25))*0.1),0.8);return U;}
static Val W_fitas1_10222(Fn*,const Val* a,int n){return fitas1_10222((n>1?a[1]:U));}
Fn F_fitas1_10222=fixo(W_fitas1_10222);
Val torto_10225(){return coqueiro_5821(nv(4.0),nv(1.05),objc(KS529,9468,3));}
static Val W_torto_10225(Fn*,const Val* a,int n){return torto_10225();}
Fn F_torto_10225=fixo(W_torto_10225);
Val reto_10227(){return coqueiro_5821(nv(7.0),nv(1.05),objc(KS495,500,2));}
static Val W_reto_10227(Fn*,const Val* a,int n){return reto_10227();}
Fn F_reto_10227=fixo(W_reto_10227);
Val rede_10229(){P_c(cor(0xe9dcc0),0.4);P_lod((-1.0));{int32_t k_10231=0;for(;(k_10231<7);({(k_10231++);})){P_cap((-0.34),((-0.3)+(double(k_10231)*0.1)),(0.02+(0.05*double(imod(k_10231,2)))),0.34,((-0.3)+(double(k_10231)*0.1)),(0.02+(0.05*double(imod((k_10231+1),2)))),0.014);P_cap(((-0.3)+(double(k_10231)*0.1)),(-0.34),0.04,((-0.3)+(double(k_10231)*0.1)),0.34,0.04,0.014);}}P_lod(0.0);P_c(cor(0xff7f5a),0.5);{int32_t k_10232=0;for(;(k_10232<5);({(k_10232++);})){P_sph(((-0.32)+(double(k_10232)*0.16)),(-0.36),0.05,0.045);}}return U;}
static Val W_rede_10229(Fn*,const Val* a,int n){return rede_10229();}
Fn F_rede_10229=fixo(W_rede_10229);
Val estrela_10233(Val t_10235){P_push();P_rz(((num(t_10235)*6.283185307179586)/3.25));P_push();P_rx(1.5707963267948966);P_c(cor(0xffd23f),0.95,0.3);P_geo(T[59].v(),0.0,0.0,(-0.05),0.2,0.2,0.1);P_pop();P_pop();P_glow(0.0,0.0,0.02,0.36,cor(0xffe27a),0.5);return U;}
static Val W_estrela_10233(Fn*,const Val* a,int n){return estrela_10233((n>1?a[1]:U));}
Fn F_estrela_10233=fixo(W_estrela_10233);
Val bolha_10236(){({int g_=caneta_glass(1);[&]()->Val{P_c(cor(0xbfeefb),0.98,0.12);P_al(0.4);P_sph(0.0,0.0,0.0,0.24);P_al(1.0);return U;}();caneta_glass(g_);U;});P_c(cor(0xffffff),0.6,0.9);P_sph((-0.08),0.1,0.1,0.035);return U;}
static Val W_bolha_10236(Fn*,const Val* a,int n){return bolha_10236();}
Fn F_bolha_10236=fixo(W_bolha_10236);
Val corrente_10239(Val t_10241){P_lod((-1.0));{int32_t k_10242=0;for(;(k_10242<3);({(k_10242++);})){double u_10243=mod(((num(t_10241)/1.625)+(double(k_10242)/3.0)),1.0);double y_10244=(double((k_10242-1))*0.24);P_c(cor(0xeafcff),0.7,0.4);P_box(((-0.9)+(u_10243*1.6)),y_10244,0.0,((0.62*std::sin((u_10243*3.141592653589793)))+0.04),0.05,0.02,0.008);}}P_lod(0.0);return U;}
static Val W_corrente_10239(Fn*,const Val* a,int n){return corrente_10239((n>1?a[1]:U));}
Fn F_corrente_10239=fixo(W_corrente_10239);
Val agua_viva_10245(Val t_10247){double b_10248=(std::sin(((num(t_10247)*6.283185307179586)/2.6))*0.05);P_c(cor(0xffb0dc),0.9,0.12);P_geo(T[51].v(),0.0,0.0,(0.02+b_10248),0.24,0.24,(0.2+b_10248));P_c(cor(0xff8fc8),0.7,0.1);P_tor(0.0,0.0,(0.03+b_10248),0.225,0.03);P_c(cor(0xffffff),0.7,0.2);{for(int32_t t2068_=0;t2068_<2;t2068_++){int32_t s_10249=(CT12[t2068_]);P_sph(0.15,(0.15+(double(s_10249)*0.07)),(0.12+b_10248),0.02,0.02,0.03);}}P_c(cor(0x2a1712),1.0);{for(int32_t t2069_=0;t2069_<2;t2069_++){int32_t s_10250=(CT12[t2069_]);P_sph(0.165,(0.165+(double(s_10250)*0.075)),(0.11+b_10248),0.018,0.018,0.026);}}return U;}
static Val W_agua_viva_10245(Fn*,const Val* a,int n){return agua_viva_10245((n>1?a[1]:U));}
Fn F_agua_viva_10245=fixo(W_agua_viva_10245);
Val tronco_10251(Val t_10253){double b_10254=(std::sin(((num(t_10253)*6.283185307179586)/3.25))*0.03);P_push();P_at(0.0,0.0,b_10254);P_rx(b_10254);P_c(cor(0xa57a54),0.35);P_pat(2.0);P_push();P_at((-0.5),0.0,0.0);P_ry(1.5707963267948966);P_cyl(0.0,0.0,0.0,0.15,0.13,1.0,0.03);P_pop();P_cap(0.1,0.05,0.08,0.2,0.16,0.3,0.05,0.03);P_pat(0.0);P_c(cor(0xe8cfa4),0.4);P_push();P_at(0.5,0.0,0.0);P_ry(1.5707963267948966);P_cyl(0.0,0.0,(-0.005),0.115,0.115,0.02,0.004);P_pop();P_c(cor(0x7cc262),0.35);P_pat(1.0);P_sph((-0.22),0.0,0.12,0.14,0.1,0.05);P_pat(0.0);P_pop();return U;}
static Val W_tronco_10251(Fn*,const Val* a,int n){return tronco_10251((n>1?a[1]:U));}
Fn F_tronco_10251=fixo(W_tronco_10251);
Val jangada_10255(Val t_10257){return saveiro_5936(t_10257,objc(KS19,9471,1));}
static Val W_jangada_10255(Fn*,const Val* a,int n){return jangada_10255((n>1?a[1]:U));}
Fn F_jangada_10255=fixo(W_jangada_10255);
Val aviao_10258(Val t_10260){return aviao_6274(obj(KS530,{t_10260,nv(20.0),nv(0.0)}));}
static Val W_aviao_10258(Fn*,const Val* a,int n){return aviao_10258((n>1?a[1]:U));}
Fn F_aviao_10258=fixo(W_aviao_10258);
Val coracao_10261(){P_push();P_basis(0.0,(-1.0),0.0,0.0,0.0,1.0,1.0,0.0,0.0);P_c(cor(0xff5f7e),0.85,0.15);P_geo(T[61].v(),0.0,0.0,(-0.045),0.13,0.13,0.09);P_pop();return U;}
static Val W_coracao_10261(Fn*,const Val* a,int n){return coracao_10261();}
Fn F_coracao_10261=fixo(W_coracao_10261);
Val castelo5_10263(){return castelo_7162(9);}
static Val W_castelo5_10263(Fn*,const Val* a,int n){return castelo5_10263();}
Fn F_castelo5_10263=fixo(W_castelo5_10263);
Val tombado5_10265(){return tombado_7172();}
static Val W_tombado5_10265(Fn*,const Val* a,int n){return tombado5_10265();}
Fn F_tombado5_10265=fixo(W_tombado5_10265);
Val bolo5a_10267(Val t_10269){return bolo_7685(1,t_10269);}
static Val W_bolo5a_10267(Fn*,const Val* a,int n){return bolo5a_10267((n>1?a[1]:U));}
Fn F_bolo5a_10267=fixo(W_bolo5a_10267);
Val bolo5b_10270(Val t_10272){return bolo_7685(0,t_10272);}
static Val W_bolo5b_10270(Fn*,const Val* a,int n){return bolo5b_10270((n>1?a[1]:U));}
Fn F_bolo5b_10270=fixo(W_bolo5b_10270);
Val bateria5_10273(){return bateria_7570();}
static Val W_bateria5_10273(Fn*,const Val* a,int n){return bateria5_10273();}
Fn F_bateria5_10273=fixo(W_bateria5_10273);
Val volto5_10275(){P_pat(2.0);P_c(cor(0xb5733f),0.45);{for(int32_t t2070_=0;t2070_<2;t2070_++){int32_t s_10277=(CT12[t2070_]);P_cap(0.0,(double(s_10277)*0.2),0.0,0.02,(double(s_10277)*0.17),0.62,0.022);P_cap((-0.2),(double(s_10277)*0.2),0.0,(-0.0),(double(s_10277)*0.17),0.6,0.018);}}P_push();P_at(0.012,0.0,0.34);P_ry(0.03);P_c(cor(0xc98a55),0.5);P_box(0.0,0.0,(-0.24),0.045,0.42,0.5,0.02);P_pat(0.0);P_c(cor(0xfffaf0),0.4);P_box(0.02,0.0,(-0.21),0.02,0.35,0.43,0.012);P_push();P_at(0.034,0.0,0.075);P_ry(1.5707963267948966);P_c(cor(0xff8fa8),0.5);P_tor(0.0,0.0,0.0,0.1,0.018);P_c(cor(0x5a3a4a),0.5);P_cap(0.0,0.0,0.005,(-0.066),0.0,0.005,0.011);P_cap(0.0,0.0,0.005,0.0,0.045,0.005,0.012);P_pop();P_c(cor(0xff5f7e),0.7,0.08);P_push();P_at(0.03,0.0,(-0.12));P_basis(0.0,(-1.0),0.0,0.0,0.0,1.0,1.0,0.0,0.0);P_geo(T[61].v(),0.0,0.0,(-0.008),0.055,0.055,0.02);P_pop();P_pop();P_c(cor(0xff5f7e),0.5);P_tor(0.0,0.0,0.62,0.03,0.01);return U;}
static Val W_volto5_10275(Fn*,const Val* a,int n){return volto5_10275();}
Fn F_volto5_10275=fixo(W_volto5_10275);
Val carro5a_10278(Val t_10280){return auto_7499(cor(0x4f9fe0),T[927].v(),t_10280);}
static Val W_carro5a_10278(Fn*,const Val* a,int n){return carro5a_10278((n>1?a[1]:U));}
Fn F_carro5a_10278=fixo(W_carro5a_10278);
Val carro5b_10281(Val t_10283){return auto_7499(cor(0xff7a5a),T[927].v(),t_10283);}
static Val W_carro5b_10281(Fn*,const Val* a,int n){return carro5b_10281((n>1?a[1]:U));}
Fn F_carro5b_10281=fixo(W_carro5b_10281);
Val carro5c_10284(Val t_10286){return auto_7499(cor(0xfff0c8),T[927].v(),t_10286);}
static Val W_carro5c_10284(Fn*,const Val* a,int n){return carro5c_10284((n>1?a[1]:U));}
Fn F_carro5c_10284=fixo(W_carro5c_10284);
Val van5_10287(Val t_10289){return auto_7499(cor(0xb98bdc),T[631].v(),t_10289);}
static Val W_van5_10287(Fn*,const Val* a,int n){return van5_10287((n>1?a[1]:U));}
Fn F_van5_10287=fixo(W_van5_10287);
Val taxi5_10290(Val t_10292){return auto_7499(cor(0xffcf3a),T[942].v(),t_10292);}
static Val W_taxi5_10290(Fn*,const Val* a,int n){return taxi5_10290((n>1?a[1]:U));}
Fn F_taxi5_10290=fixo(W_taxi5_10290);
Val onibus5_10293(Val t_10295){return auto_7499(cor(0xffb52a),T[941].v(),t_10295);}
static Val W_onibus5_10293(Fn*,const Val* a,int n){return onibus5_10293((n>1?a[1]:U));}
Fn F_onibus5_10293=fixo(W_onibus5_10293);
Val item_br_urso_10296(Val p_10297){return Go{get(TOY_6717,&T[930],HH[1])}({p_10297});}
static Val W_item_br_urso_10296(Fn*,const Val* a,int n){return item_br_urso_10296((n>0?a[0]:U));}
Fn F_item_br_urso_10296=fixo(W_item_br_urso_10296);
Val item_br_bola_10298(Val p_10299){return Go{get(TOY_6717,&T[962],HH[2])}({p_10299});}
static Val W_item_br_bola_10298(Fn*,const Val* a,int n){return item_br_bola_10298((n>0?a[0]:U));}
Fn F_item_br_bola_10298=fixo(W_item_br_bola_10298);
Val item_br_livro_10300(Val p_10301){return Go{get(TOY_6717,&T[609],HH[3])}({p_10301});}
static Val W_item_br_livro_10300(Fn*,const Val* a,int n){return item_br_livro_10300((n>0?a[0]:U));}
Fn F_item_br_livro_10300=fixo(W_item_br_livro_10300);
Val item_br_boneca_10302(Val p_10303){return Go{get(TOY_6717,&T[926],HH[4])}({p_10303});}
static Val W_item_br_boneca_10302(Fn*,const Val* a,int n){return item_br_boneca_10302((n>0?a[0]:U));}
Fn F_item_br_boneca_10302=fixo(W_item_br_boneca_10302);
Val item_br_dino_10304(Val p_10305){return Go{get(TOY_6717,&T[1203],HH[5])}({p_10305});}
static Val W_item_br_dino_10304(Fn*,const Val* a,int n){return item_br_dino_10304((n>0?a[0]:U));}
Fn F_item_br_dino_10304=fixo(W_item_br_dino_10304);
Val item_br_meia_10306(Val p_10307){return Go{get(TOY_6717,&T[1204],HH[6])}({p_10307});}
static Val W_item_br_meia_10306(Fn*,const Val* a,int n){return item_br_meia_10306((n>0?a[0]:U));}
Fn F_item_br_meia_10306=fixo(W_item_br_meia_10306);
Val item_br_carro_10308(Val p_10309){return Go{get(TOY_6717,&T[927],HH[7])}({p_10309});}
static Val W_item_br_carro_10308(Fn*,const Val* a,int n){return item_br_carro_10308((n>0?a[0]:U));}
Fn F_item_br_carro_10308=fixo(W_item_br_carro_10308);
Val item_br_pandeiro_10310(Val p_10311){return Go{get(TOY_6717,&T[1205],HH[8])}({p_10311});}
static Val W_item_br_pandeiro_10310(Fn*,const Val* a,int n){return item_br_pandeiro_10310((n>0?a[0]:U));}
Fn F_item_br_pandeiro_10310=fixo(W_item_br_pandeiro_10310);

void init_trecos(){








BALEIA_10160=obj(KS527,{nv(1.0),nv(3.0),T[752].v(),nv(0.0),arrc(456,2),nv(0.0),nv(0.0),nv(0.0)});

TRECO_50=({Val t2064_=objn(KS528,48);Val* q=t2064_.obj()->v;q[0]=fnv(&F_sinal_10174);q[1]=fnv(&F_nuvem_10176);q[2]=fnv(&F_nota_10182);q[3]=fnv(&F_mala_10184);q[4]=fnv(&F_papagaio_10186);q[5]=fnv(&F_gaivota_10189);q[6]=fnv(&F_baleia_10192);q[7]=fnv(&F_fx_estrela_10196);q[8]=fnv(&F_fx_bola_10198);q[9]=fnv(&F_fx_lasca_10200);q[10]=fnv(&F_fx_folha_10202);q[11]=fnv(&F_fx_gota_10204);q[12]=fnv(&F_fx_coracao_10206);q[13]=fnv(&F_fx_nota_10208);q[14]=fnv(&F_fx_brisa_10210);q[15]=fnv(&F_fitas3_10216);q[16]=fnv(&F_fitas1_10222);q[17]=fnv(&F_torto_10225);q[18]=fnv(&F_reto_10227);q[19]=fnv(&F_rede_10229);q[20]=fnv(&F_estrela_10233);q[21]=fnv(&F_bolha_10236);q[22]=fnv(&F_corrente_10239);q[23]=fnv(&F_agua_viva_10245);q[24]=fnv(&F_tronco_10251);q[25]=fnv(&F_jangada_10255);q[26]=fnv(&F_aviao_10258);q[27]=fnv(&F_coracao_10261);q[28]=fnv(&F_castelo5_10263);q[29]=fnv(&F_tombado5_10265);q[30]=fnv(&F_bolo5a_10267);q[31]=fnv(&F_bolo5b_10270);q[32]=fnv(&F_bateria5_10273);q[33]=fnv(&F_volto5_10275);q[34]=fnv(&F_carro5a_10278);q[35]=fnv(&F_carro5b_10281);q[36]=fnv(&F_carro5c_10284);q[37]=fnv(&F_van5_10287);q[38]=fnv(&F_taxi5_10290);q[39]=fnv(&F_onibus5_10293);q[40]=fnv(&F_item_br_urso_10296);q[41]=fnv(&F_item_br_bola_10298);q[42]=fnv(&F_item_br_livro_10300);q[43]=fnv(&F_item_br_boneca_10302);q[44]=fnv(&F_item_br_dino_10304);q[45]=fnv(&F_item_br_meia_10306);q[46]=fnv(&F_item_br_carro_10308);q[47]=fnv(&F_item_br_pandeiro_10310);t2064_;});

}
