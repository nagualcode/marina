// made by nativo/conversor from html/fonte/trecos.js: do not change it here
#include "gerado.hpp"
static uint8_t HH[10];
extern const double CT296[];const double CT296[]={0.0,0.62,(-0.6),0.18,1.05,(-1.05)};
extern const double CT297[];const double CT297[]={0.0,(-0.3),0.32,(-0.12),(-0.62),0.6};
extern const double CT298[];const double CT298[]={0.0,(-0.06),(-0.06),0.3,(-0.12),(-0.12)};
extern const double CT299[];const double CT299[]={0.62,0.46,0.48,0.4,0.3,0.3};
Val TRECO_49=U;static Raiz R_TRECO_49(&TRECO_49);
Val BALEIA_9871=U;static Raiz R_BALEIA_9871(&BALEIA_9871);


void nota_9872(){P_sph((-0.03),0.0,0.0,0.055,0.035,0.042);P_cap(0.02,0.0,0.01,0.02,0.0,0.2,0.012);P_cap(0.02,0.0,0.2,0.1,0.0,0.155,0.018,0.01);}
Val fita_9874(double z_9876,Val c_9877,int32_t k_9878,double w_9879,double a0_9880){P_c(c_9877,0.45);P_tor(0.0,0.0,z_9876,0.058,0.026);{for(int32_t t2000_=0;t2000_<2;t2000_++){int32_t s_9881=(CT2[t2000_]);{double a_9882=(a0_9880+(double(s_9881)*0.42));P_cap((std::cos(a_9882)*0.06),(std::sin(a_9882)*0.06),z_9876,(std::cos(a_9882)*(0.16+(w_9879*0.4))),(std::sin(a_9882)*0.16),(z_9876-0.21),0.024,0.02);P_cap((std::cos(a_9882)*(0.16+(w_9879*0.4))),(std::sin(a_9882)*0.16),(z_9876-0.21),(std::cos(a_9882)*(0.18+w_9879)),(std::sin(a_9882)*(0.2+(w_9879*0.6))),(z_9876-0.44),0.02,0.012);}}}return U;}
void poste_9883(){P_c(cor(0x8a5a36),0.4);P_cyl(0.0,0.0,(-0.05),0.055,0.045,1.05,0.012);P_c(cor(0xffcf4a),0.7);P_sph(0.0,0.0,1.02,0.055);}
Val sinal_9885(){P_glow(0.0,0.0,0.02,0.2,cor(0xffe27a),0.55);P_push();P_rx(1.5707963267948966);P_c(cor(0xffd23f),0.95,0.22);P_geo(T[54].v(),0.0,0.0,(-0.028),0.115,0.115,0.058);P_pop();return U;}
static Val W_sinal_9885(Fn*,const Val* a,int n){return sinal_9885();}
Fn F_sinal_9885=fixo(W_sinal_9885);
Val nuvem_9887(){P_c(cor(0xffffff),0.12,0.16);P_lod((-1.0));{for(int32_t t2001_=0;t2001_<6;t2001_++){double a_9889=(CT296[t2001_]);double b_9890=(CT297[t2001_]);double d_9891=(CT298[t2001_]);double r_9892=(CT299[t2001_]);P_sph(a_9889,b_9890,d_9891,r_9892,r_9892,(r_9892*0.78));}}P_lod(0.0);return U;}
static Val W_nuvem_9887(Fn*,const Val* a,int n){return nuvem_9887();}
Fn F_nuvem_9887=fixo(W_nuvem_9887);
Val nota_9893(){P_c(cor(0x3f7fbf),0.75,0.2);nota_9872();return U;}
static Val W_nota_9893(Fn*,const Val* a,int n){return nota_9893();}
Fn F_nota_9893=fixo(W_nota_9893);
Val mala_9895(){return suitcase_5141();}
static Val W_mala_9895(Fn*,const Val* a,int n){return mala_9895();}
Fn F_mala_9895=fixo(W_mala_9895);
Val papagaio_9897(Val t_9899){return parrot_8097(t_9899);}
static Val W_papagaio_9897(Fn*,const Val* a,int n){return papagaio_9897((n>1?a[1]:U));}
Fn F_papagaio_9897=fixo(W_papagaio_9897);
Val gaivota_9900(Val t_9902){return gull_8425(0.0,0.0,0.0,0.0,(num(t_9902)*5.0));}
static Val W_gaivota_9900(Fn*,const Val* a,int n){return gaivota_9900((n>1?a[1]:U));}
Fn F_gaivota_9900=fixo(W_gaivota_9900);
Val baleia_9903(Val p_9904,Val t_9905,Val G_9906){return Go{get(ALIEN_45,&T[1153],HH[0])}({p_9904,BALEIA_9871,G_9906});}
static Val W_baleia_9903(Fn*,const Val* a,int n){return baleia_9903((n>0?a[0]:U),(n>1?a[1]:U),(n>2?a[2]:U));}
Fn F_baleia_9903=fixo(W_baleia_9903);
Val fx_estrela_9907(){P_pat(9.0);P_c(cor(0xffffff),0.7,0.45);P_geo(T[54].v(),0.0,0.0,(-0.3),1.0,1.0,0.6);P_pat(0.0);return U;}
static Val W_fx_estrela_9907(Fn*,const Val* a,int n){return fx_estrela_9907();}
Fn F_fx_estrela_9907=fixo(W_fx_estrela_9907);
Val fx_bola_9909(){P_lod((-1.0));P_pat(9.0);P_c(cor(0xffffff),0.15,0.12);P_sph(0.0,0.0,0.0,1.0);P_pat(0.0);P_lod(0.0);return U;}
static Val W_fx_bola_9909(Fn*,const Val* a,int n){return fx_bola_9909();}
Fn F_fx_bola_9909=fixo(W_fx_bola_9909);
Val fx_lasca_9911(){P_c(cor(0xffffff),0.4);P_box(0.0,0.0,(-0.015),0.1,0.05,0.03,0.008);return U;}
static Val W_fx_lasca_9911(Fn*,const Val* a,int n){return fx_lasca_9911();}
Fn F_fx_lasca_9911=fixo(W_fx_lasca_9911);
Val fx_folha_9913(){P_c(cor(0xffffff),0.4);P_geo(T[57].v(),0.0,0.0,0.0,1.0,1.0,0.188);return U;}
static Val W_fx_folha_9913(Fn*,const Val* a,int n){return fx_folha_9913();}
Fn F_fx_folha_9913=fixo(W_fx_folha_9913);
Val fx_gota_9915(){P_c(cor(0xffffff),0.95,0.2);P_sph(0.0,0.0,0.0,0.038,0.038,0.05);return U;}
static Val W_fx_gota_9915(Fn*,const Val* a,int n){return fx_gota_9915();}
Fn F_fx_gota_9915=fixo(W_fx_gota_9915);
Val fx_coracao_9917(){P_push();P_basis(0.0,(-1.0),0.0,0.0,0.0,1.0,1.0,0.0,0.0);P_c(cor(0xffffff),0.85,0.15);P_geo(T[56].v(),0.0,0.0,(-0.35),1.0,1.0,0.7);P_pop();return U;}
static Val W_fx_coracao_9917(Fn*,const Val* a,int n){return fx_coracao_9917();}
Fn F_fx_coracao_9917=fixo(W_fx_coracao_9917);
Val fx_nota_9919(){P_c(cor(0xffffff),0.75,0.2);nota_9872();return U;}
static Val W_fx_nota_9919(Fn*,const Val* a,int n){return fx_nota_9919();}
Fn F_fx_nota_9919=fixo(W_fx_nota_9919);
Val fx_brisa_9921(){P_lod((-1.0));P_c(cor(0xffffff),0.2,0.35);Val q_9923=NIL;{int32_t i_9924=0;for(;(i_9924<=6);({(i_9924++);})){double v_9925=(double(i_9924)/6.0);Val c_9926=arr({nv((-v_9925)),nv(0.0),nv((std::sin((v_9925*4.0))*0.07))});if(tru(q_9923)){({Buf t2002_;t2002_.all(q_9923);t2002_.all(c_9926);t2002_.one(nv((0.018*(1.0-(v_9925*0.9)))));t2002_.one(nv((0.018*(1.0-(jmin(1.0,(v_9925+0.16))*0.9)))));P_cap(t2002_.n(0),t2002_.n(1),t2002_.n(2),t2002_.n(3),t2002_.n(4),t2002_.n(5),t2002_.n(6),t2002_.n(7));});}(q_9923=c_9926);}}P_lod(0.0);return U;}
static Val W_fx_brisa_9921(Fn*,const Val* a,int n){return fx_brisa_9921();}
Fn F_fx_brisa_9921=fixo(W_fx_brisa_9921);
Val fitas3_9927(Val t_9929){poste_9883();h_forEach(arrc(7698,3),[&](Val a0_,int32_t a1_,Val a2_)->void{Val c_9931=a0_;int32_t k_9932=a1_;fita_9874((0.62+(double(k_9932)*0.13)),c_9931,k_9932,(std::sin((((num(t_9929)*6.283185307179586)/3.25)+(double(k_9932)*1.3)))*0.1),(0.5+(double(k_9932)*0.3)));});return U;}
static Val W_fitas3_9927(Fn*,const Val* a,int n){return fitas3_9927((n>1?a[1]:U));}
Fn F_fitas3_9927=fixo(W_fitas3_9927);
Val fitas1_9933(Val t_9935){poste_9883();fita_9874(0.75,cor(0x7fd05a),0,(std::sin(((num(t_9935)*6.283185307179586)/3.25))*0.1),0.8);return U;}
static Val W_fitas1_9933(Fn*,const Val* a,int n){return fitas1_9933((n>1?a[1]:U));}
Fn F_fitas1_9933=fixo(W_fitas1_9933);
Val torto_9936(){return coqueiro_5532(nv(4.0),nv(1.05),objc(KS526,9221,3));}
static Val W_torto_9936(Fn*,const Val* a,int n){return torto_9936();}
Fn F_torto_9936=fixo(W_torto_9936);
Val reto_9938(){return coqueiro_5532(nv(7.0),nv(1.05),objc(KS492,285,2));}
static Val W_reto_9938(Fn*,const Val* a,int n){return reto_9938();}
Fn F_reto_9938=fixo(W_reto_9938);
Val rede_9940(){P_c(cor(0xe9dcc0),0.4);P_lod((-1.0));{int32_t k_9942=0;for(;(k_9942<7);({(k_9942++);})){P_cap((-0.34),((-0.3)+(double(k_9942)*0.1)),(0.02+(0.05*double(imod(k_9942,2)))),0.34,((-0.3)+(double(k_9942)*0.1)),(0.02+(0.05*double(imod((k_9942+1),2)))),0.014);P_cap(((-0.3)+(double(k_9942)*0.1)),(-0.34),0.04,((-0.3)+(double(k_9942)*0.1)),0.34,0.04,0.014);}}P_lod(0.0);P_c(cor(0xff7f5a),0.5);{int32_t k_9943=0;for(;(k_9943<5);({(k_9943++);})){P_sph(((-0.32)+(double(k_9943)*0.16)),(-0.36),0.05,0.045);}}return U;}
static Val W_rede_9940(Fn*,const Val* a,int n){return rede_9940();}
Fn F_rede_9940=fixo(W_rede_9940);
Val estrela_9944(Val t_9946){P_push();P_rz(((num(t_9946)*6.283185307179586)/3.25));P_push();P_rx(1.5707963267948966);P_c(cor(0xffd23f),0.95,0.3);P_geo(T[54].v(),0.0,0.0,(-0.05),0.2,0.2,0.1);P_pop();P_pop();P_glow(0.0,0.0,0.02,0.36,cor(0xffe27a),0.5);return U;}
static Val W_estrela_9944(Fn*,const Val* a,int n){return estrela_9944((n>1?a[1]:U));}
Fn F_estrela_9944=fixo(W_estrela_9944);
Val bolha_9947(){({int g_=caneta_glass(1);[&]()->Val{P_c(cor(0xbfeefb),0.98,0.12);P_al(0.4);P_sph(0.0,0.0,0.0,0.24);P_al(1.0);return U;}();caneta_glass(g_);U;});P_c(cor(0xffffff),0.6,0.9);P_sph((-0.08),0.1,0.1,0.035);return U;}
static Val W_bolha_9947(Fn*,const Val* a,int n){return bolha_9947();}
Fn F_bolha_9947=fixo(W_bolha_9947);
Val corrente_9950(Val t_9952){P_lod((-1.0));{int32_t k_9953=0;for(;(k_9953<3);({(k_9953++);})){double u_9954=mod(((num(t_9952)/1.625)+(double(k_9953)/3.0)),1.0);double y_9955=(double((k_9953-1))*0.24);P_c(cor(0xeafcff),0.7,0.4);P_box(((-0.9)+(u_9954*1.6)),y_9955,0.0,((0.62*std::sin((u_9954*3.141592653589793)))+0.04),0.05,0.02,0.008);}}P_lod(0.0);return U;}
static Val W_corrente_9950(Fn*,const Val* a,int n){return corrente_9950((n>1?a[1]:U));}
Fn F_corrente_9950=fixo(W_corrente_9950);
Val agua_viva_9956(Val t_9958){double b_9959=(std::sin(((num(t_9958)*6.283185307179586)/2.6))*0.05);P_c(cor(0xffb0dc),0.9,0.12);P_geo(T[46].v(),0.0,0.0,(0.02+b_9959),0.24,0.24,(0.2+b_9959));P_c(cor(0xff8fc8),0.7,0.1);P_tor(0.0,0.0,(0.03+b_9959),0.225,0.03);P_c(cor(0xffffff),0.7,0.2);{for(int32_t t2003_=0;t2003_<2;t2003_++){int32_t s_9960=(CT2[t2003_]);P_sph(0.15,(0.15+(double(s_9960)*0.07)),(0.12+b_9959),0.02,0.02,0.03);}}P_c(cor(0x2a1712),1.0);{for(int32_t t2004_=0;t2004_<2;t2004_++){int32_t s_9961=(CT2[t2004_]);P_sph(0.165,(0.165+(double(s_9961)*0.075)),(0.11+b_9959),0.018,0.018,0.026);}}return U;}
static Val W_agua_viva_9956(Fn*,const Val* a,int n){return agua_viva_9956((n>1?a[1]:U));}
Fn F_agua_viva_9956=fixo(W_agua_viva_9956);
Val tronco_9962(Val t_9964){double b_9965=(std::sin(((num(t_9964)*6.283185307179586)/3.25))*0.03);P_push();P_at(0.0,0.0,b_9965);P_rx(b_9965);P_c(cor(0xa57a54),0.35);P_pat(2.0);P_push();P_at((-0.5),0.0,0.0);P_ry(1.5707963267948966);P_cyl(0.0,0.0,0.0,0.15,0.13,1.0,0.03);P_pop();P_cap(0.1,0.05,0.08,0.2,0.16,0.3,0.05,0.03);P_pat(0.0);P_c(cor(0xe8cfa4),0.4);P_push();P_at(0.5,0.0,0.0);P_ry(1.5707963267948966);P_cyl(0.0,0.0,(-0.005),0.115,0.115,0.02,0.004);P_pop();P_c(cor(0x7cc262),0.35);P_pat(1.0);P_sph((-0.22),0.0,0.12,0.14,0.1,0.05);P_pat(0.0);P_pop();return U;}
static Val W_tronco_9962(Fn*,const Val* a,int n){return tronco_9962((n>1?a[1]:U));}
Fn F_tronco_9962=fixo(W_tronco_9962);
Val jangada_9966(Val t_9968){return saveiro_5647(t_9968,objc(KS18,9224,1));}
static Val W_jangada_9966(Fn*,const Val* a,int n){return jangada_9966((n>1?a[1]:U));}
Fn F_jangada_9966=fixo(W_jangada_9966);
Val aviao_9969(Val t_9971){return aviao_5985(obj(KS527,{t_9971,nv(20.0),nv(0.0)}));}
static Val W_aviao_9969(Fn*,const Val* a,int n){return aviao_9969((n>1?a[1]:U));}
Fn F_aviao_9969=fixo(W_aviao_9969);
Val coracao_9972(){P_push();P_basis(0.0,(-1.0),0.0,0.0,0.0,1.0,1.0,0.0,0.0);P_c(cor(0xff5f7e),0.85,0.15);P_geo(T[56].v(),0.0,0.0,(-0.045),0.13,0.13,0.09);P_pop();return U;}
static Val W_coracao_9972(Fn*,const Val* a,int n){return coracao_9972();}
Fn F_coracao_9972=fixo(W_coracao_9972);
Val castelo5_9974(){return castelo_6873(9);}
static Val W_castelo5_9974(Fn*,const Val* a,int n){return castelo5_9974();}
Fn F_castelo5_9974=fixo(W_castelo5_9974);
Val tombado5_9976(){return tombado_6883();}
static Val W_tombado5_9976(Fn*,const Val* a,int n){return tombado5_9976();}
Fn F_tombado5_9976=fixo(W_tombado5_9976);
Val bolo5a_9978(Val t_9980){return bolo_7396(1,t_9980);}
static Val W_bolo5a_9978(Fn*,const Val* a,int n){return bolo5a_9978((n>1?a[1]:U));}
Fn F_bolo5a_9978=fixo(W_bolo5a_9978);
Val bolo5b_9981(Val t_9983){return bolo_7396(0,t_9983);}
static Val W_bolo5b_9981(Fn*,const Val* a,int n){return bolo5b_9981((n>1?a[1]:U));}
Fn F_bolo5b_9981=fixo(W_bolo5b_9981);
Val bateria5_9984(){return bateria_7281();}
static Val W_bateria5_9984(Fn*,const Val* a,int n){return bateria5_9984();}
Fn F_bateria5_9984=fixo(W_bateria5_9984);
Val volto5_9986(){P_pat(2.0);P_c(cor(0xb5733f),0.45);{for(int32_t t2005_=0;t2005_<2;t2005_++){int32_t s_9988=(CT2[t2005_]);P_cap(0.0,(double(s_9988)*0.2),0.0,0.02,(double(s_9988)*0.17),0.62,0.022);P_cap((-0.2),(double(s_9988)*0.2),0.0,(-0.0),(double(s_9988)*0.17),0.6,0.018);}}P_push();P_at(0.012,0.0,0.34);P_ry(0.03);P_c(cor(0xc98a55),0.5);P_box(0.0,0.0,(-0.24),0.045,0.42,0.5,0.02);P_pat(0.0);P_c(cor(0xfffaf0),0.4);P_box(0.02,0.0,(-0.21),0.02,0.35,0.43,0.012);P_push();P_at(0.034,0.0,0.075);P_ry(1.5707963267948966);P_c(cor(0xff8fa8),0.5);P_tor(0.0,0.0,0.0,0.1,0.018);P_c(cor(0x5a3a4a),0.5);P_cap(0.0,0.0,0.005,(-0.066),0.0,0.005,0.011);P_cap(0.0,0.0,0.005,0.0,0.045,0.005,0.012);P_pop();P_c(cor(0xff5f7e),0.7,0.08);P_push();P_at(0.03,0.0,(-0.12));P_basis(0.0,(-1.0),0.0,0.0,0.0,1.0,1.0,0.0,0.0);P_geo(T[56].v(),0.0,0.0,(-0.008),0.055,0.055,0.02);P_pop();P_pop();P_c(cor(0xff5f7e),0.5);P_tor(0.0,0.0,0.62,0.03,0.01);return U;}
static Val W_volto5_9986(Fn*,const Val* a,int n){return volto5_9986();}
Fn F_volto5_9986=fixo(W_volto5_9986);
Val carro5a_9989(Val t_9991){return auto_7210(cor(0x4f9fe0),T[917].v(),t_9991);}
static Val W_carro5a_9989(Fn*,const Val* a,int n){return carro5a_9989((n>1?a[1]:U));}
Fn F_carro5a_9989=fixo(W_carro5a_9989);
Val carro5b_9992(Val t_9994){return auto_7210(cor(0xff7a5a),T[917].v(),t_9994);}
static Val W_carro5b_9992(Fn*,const Val* a,int n){return carro5b_9992((n>1?a[1]:U));}
Fn F_carro5b_9992=fixo(W_carro5b_9992);
Val carro5c_9995(Val t_9997){return auto_7210(cor(0xfff0c8),T[917].v(),t_9997);}
static Val W_carro5c_9995(Fn*,const Val* a,int n){return carro5c_9995((n>1?a[1]:U));}
Fn F_carro5c_9995=fixo(W_carro5c_9995);
Val van5_9998(Val t_10000){return auto_7210(cor(0xb98bdc),T[621].v(),t_10000);}
static Val W_van5_9998(Fn*,const Val* a,int n){return van5_9998((n>1?a[1]:U));}
Fn F_van5_9998=fixo(W_van5_9998);
Val taxi5_10001(Val t_10003){return auto_7210(cor(0xffcf3a),T[932].v(),t_10003);}
static Val W_taxi5_10001(Fn*,const Val* a,int n){return taxi5_10001((n>1?a[1]:U));}
Fn F_taxi5_10001=fixo(W_taxi5_10001);
Val onibus5_10004(Val t_10006){return auto_7210(cor(0xffb52a),T[931].v(),t_10006);}
static Val W_onibus5_10004(Fn*,const Val* a,int n){return onibus5_10004((n>1?a[1]:U));}
Fn F_onibus5_10004=fixo(W_onibus5_10004);
Val item_br_urso_10007(Val p_10008){return Go{get(TOY_6428,&T[920],HH[1])}({p_10008});}
static Val W_item_br_urso_10007(Fn*,const Val* a,int n){return item_br_urso_10007((n>0?a[0]:U));}
Fn F_item_br_urso_10007=fixo(W_item_br_urso_10007);
Val item_br_bola_10009(Val p_10010){return Go{get(TOY_6428,&T[952],HH[2])}({p_10010});}
static Val W_item_br_bola_10009(Fn*,const Val* a,int n){return item_br_bola_10009((n>0?a[0]:U));}
Fn F_item_br_bola_10009=fixo(W_item_br_bola_10009);
Val item_br_livro_10011(Val p_10012){return Go{get(TOY_6428,&T[599],HH[3])}({p_10012});}
static Val W_item_br_livro_10011(Fn*,const Val* a,int n){return item_br_livro_10011((n>0?a[0]:U));}
Fn F_item_br_livro_10011=fixo(W_item_br_livro_10011);
Val item_br_boneca_10013(Val p_10014){return Go{get(TOY_6428,&T[916],HH[4])}({p_10014});}
static Val W_item_br_boneca_10013(Fn*,const Val* a,int n){return item_br_boneca_10013((n>0?a[0]:U));}
Fn F_item_br_boneca_10013=fixo(W_item_br_boneca_10013);
Val item_br_dino_10015(Val p_10016){return Go{get(TOY_6428,&T[1193],HH[5])}({p_10016});}
static Val W_item_br_dino_10015(Fn*,const Val* a,int n){return item_br_dino_10015((n>0?a[0]:U));}
Fn F_item_br_dino_10015=fixo(W_item_br_dino_10015);
Val item_br_meia_10017(Val p_10018){return Go{get(TOY_6428,&T[1194],HH[6])}({p_10018});}
static Val W_item_br_meia_10017(Fn*,const Val* a,int n){return item_br_meia_10017((n>0?a[0]:U));}
Fn F_item_br_meia_10017=fixo(W_item_br_meia_10017);
Val item_br_carro_10019(Val p_10020){return Go{get(TOY_6428,&T[917],HH[7])}({p_10020});}
static Val W_item_br_carro_10019(Fn*,const Val* a,int n){return item_br_carro_10019((n>0?a[0]:U));}
Fn F_item_br_carro_10019=fixo(W_item_br_carro_10019);
Val item_br_pandeiro_10021(Val p_10022){return Go{get(TOY_6428,&T[1195],HH[8])}({p_10022});}
static Val W_item_br_pandeiro_10021(Fn*,const Val* a,int n){return item_br_pandeiro_10021((n>0?a[0]:U));}
Fn F_item_br_pandeiro_10021=fixo(W_item_br_pandeiro_10021);

void init_trecos(){








BALEIA_9871=obj(KS524,{nv(1.0),nv(3.0),T[742].v(),nv(0.0),arrc(241,2),nv(0.0),nv(0.0),nv(0.0)});

TRECO_49=({Val t1999_=objn(KS525,48);Val* q=t1999_.obj()->v;q[0]=fnv(&F_sinal_9885);q[1]=fnv(&F_nuvem_9887);q[2]=fnv(&F_nota_9893);q[3]=fnv(&F_mala_9895);q[4]=fnv(&F_papagaio_9897);q[5]=fnv(&F_gaivota_9900);q[6]=fnv(&F_baleia_9903);q[7]=fnv(&F_fx_estrela_9907);q[8]=fnv(&F_fx_bola_9909);q[9]=fnv(&F_fx_lasca_9911);q[10]=fnv(&F_fx_folha_9913);q[11]=fnv(&F_fx_gota_9915);q[12]=fnv(&F_fx_coracao_9917);q[13]=fnv(&F_fx_nota_9919);q[14]=fnv(&F_fx_brisa_9921);q[15]=fnv(&F_fitas3_9927);q[16]=fnv(&F_fitas1_9933);q[17]=fnv(&F_torto_9936);q[18]=fnv(&F_reto_9938);q[19]=fnv(&F_rede_9940);q[20]=fnv(&F_estrela_9944);q[21]=fnv(&F_bolha_9947);q[22]=fnv(&F_corrente_9950);q[23]=fnv(&F_agua_viva_9956);q[24]=fnv(&F_tronco_9962);q[25]=fnv(&F_jangada_9966);q[26]=fnv(&F_aviao_9969);q[27]=fnv(&F_coracao_9972);q[28]=fnv(&F_castelo5_9974);q[29]=fnv(&F_tombado5_9976);q[30]=fnv(&F_bolo5a_9978);q[31]=fnv(&F_bolo5b_9981);q[32]=fnv(&F_bateria5_9984);q[33]=fnv(&F_volto5_9986);q[34]=fnv(&F_carro5a_9989);q[35]=fnv(&F_carro5b_9992);q[36]=fnv(&F_carro5c_9995);q[37]=fnv(&F_van5_9998);q[38]=fnv(&F_taxi5_10001);q[39]=fnv(&F_onibus5_10004);q[40]=fnv(&F_item_br_urso_10007);q[41]=fnv(&F_item_br_bola_10009);q[42]=fnv(&F_item_br_livro_10011);q[43]=fnv(&F_item_br_boneca_10013);q[44]=fnv(&F_item_br_dino_10015);q[45]=fnv(&F_item_br_meia_10017);q[46]=fnv(&F_item_br_carro_10019);q[47]=fnv(&F_item_br_pandeiro_10021);t1999_;});

}
