"""Ícones da ronda: prêmios das portas, salas sem luta e melhorias das armas novas."""
import ui,fase3
from fase3 import *
O=os.environ.get('SAIDA','saida')+'/ui'
def rodo(c,x,y,rot,e=1.):
    c.save();c.translate(x,y);c.rotate(rot);c.scale(e,e);forma(c,ret(-34,-3.4,56,6.8,3),'#aab6c6',4,(0,2));forma(c,ret(-35,-4.6,18,9.2,3),'#2f7fa8',3.6,(0,3));forma(c,ret(22,-27,9,54,4),'#e6eef6',4.4,(3,3));forma(c,ret(31,-25,6,50,2),'#3a4152',3.4,(0,0));c.restore()
def prego(c,x,y,rot,e=1.,cor='#dfe7f0'):
    c.save();c.translate(x,y);c.rotate(rot);c.scale(e,e);forma(c,pol((-22,-4),(18,-4),(32,0),(18,4),(-22,4)),cor,4,(0,2.4));forma(c,ret(-29,-10,8,20,2),cor,4,(2,3));c.restore()
def ventosa(c,x,y,rot,e=1.):
    c.save();c.translate(x,y);c.rotate(rot);c.scale(e,e);forma(c,ret(-40,-4,30,8,3),'#c0874c',4,(0,2));forma(c,suave((-12,-7),(0,-10),(12,-24),(22,-25),(24,0),(22,25),(12,24),(0,10),(-12,7),t=.35),'#d9463a',5,(4,6),(3,3));forma(c,suave((20,-25),(28,-23),(30,0),(28,23),(20,25),(23,0),t=.3),'#a52c28',4,(0,0));c.restore()
def onda(c,x,y,r0,a0,a1,cor,w=6):
    for q,l in((INK+(1,),w+6),(hx(cor),w)):c.new_path();c.arc(x,y,r0,a0,a1);c.set_source_rgba(*q);c.set_line_width(l);c.set_line_cap(C.LINE_CAP_ROUND);c.stroke()
def i_r_onda(c):rodo(c,34,56,-.5,.9);[onda(c,30,58,r,-1.1,.1,'#7fd6e8',5) for r in(46,60)]
def i_r_cabo(c):rodo(c,42,50,-.6,1.15);seta(c,[(52,80),(84,60)],'#ffd24a',5)
def i_r_limpo(c):rodo(c,44,42,-.4,1.);[forma(c,pol(*[(x+math.cos(q*math.pi/4)*(s if q%2==0 else s*.35),y+math.sin(q*math.pi/4)*(s if q%2==0 else s*.35)) for q in range(8)]),'#fff4da',3,(0,0)) for x,y,s in((24,74,13),(58,80,9),(80,72,11))]
def i_r_sabao(c):rodo(c,46,36,-.3,.95);[forma(c,oval(x,y,r),'#bfe9ff',3.6,(2,2),(2,2)) for x,y,r in((20,72,11),(42,78,13),(66,72,10),(82,80,7))]
def i_r_giro(c):onda(c,48,48,37,.3,2.9,'#ff9a3a');onda(c,48,48,37,3.4,6.0,'#7fd6e8');rodo(c,46,50,-.8,.8)
def i_p_pente(c):[prego(c,24+i*17,48,math.pi/2,.95) for i in range(4)];forma(c,ret(10,66,76,20,4),'#ffb02a',5,(5,5),(3,3))
def i_p_fura(c):forma(c,oval(52,48,24),'#8a6494',5,(5,5),(3,3));forma(c,oval(52,48,8),'#2a1a34',0,(0,0));prego(c,46,48,0,1.25)
def i_p_brasa(c):gota(c,58,58,1.2);prego(c,42,40,.7,1.05,'#ffb14a')
def i_p_coice(c):[prego(c,52+math.cos(a)*14,50+math.sin(a)*30,a,.82) for a in(-.7,-.35,0,.35,.7)];forma(c,ret(4,38,22,24,4),'#ffb02a',4.6,(4,4),(3,3))
def i_p_ima(c):fase3.i_ima(c);prego(c,74,20,2.4,.6);prego(c,84,42,2.7,.5)
def i_d_guerra(c):
    risco(c,[(6,60),(40,52),(90,34)],INK+(1,),13);risco(c,[(6,60),(40,52),(90,34)],'#c9a26a',7);ventosa(c,54,48,-.35,.95)
def i_d_ploc(c):onda(c,60,62,30,2.4,6.9,'#ffd24a');ventosa(c,54,46,1.1,.95);txt(c,'PLOC',46,24,20,'#d9463a')
def i_d_dupla(c):ventosa(c,46,30,-.15,.8);ventosa(c,50,68,.15,.8)
def i_d_corda(c):
    p=[(8,20),(22,34),(12,46),(30,54),(22,68),(42,70)];risco(c,p,INK+(1,),12);risco(c,p,'#ff9a3a',6);ventosa(c,62,60,.4,.85)
def i_bonus_melhoria(c):
    forma(c,pol((14,34),(34,12),(62,12),(82,34),(82,88),(14,88)),'#e3b876',5,(5,6),(4,4));forma(c,oval(48,29,6),'#d92b3a',3.4,(0,0));marteleta(c,48,54,0,.82)
def i_bonus_coracao(c):
    c.save();c.translate(48,50);c.scale(1.75,1.75);c.translate(-24,-23);forma(c,cam,'#ee2f4d',4,(4,5),(3,3));c.restore();txt(c,'+1',48,60,26,'#fff4da')
cam=lambda k:(k.move_to(24,43),k.curve_to(-6,24,2,2,15,5),k.curve_to(20,6,23,9,24,13),k.curve_to(25,9,28,6,33,5),k.curve_to(46,2,54,24,24,43),k.close_path())
def i_bonus_vales(c):
    for r,x,y,k in((-.25,40,42,'#4fa07a'),(.1,52,58,'#63c08e')):c.save();c.translate(x,y);c.rotate(r);forma(c,ret(-34,-20,68,40,5),k,5,(4,5),(3,3));[forma(c,oval(q,0,6),'#fff4da',3.4,(0,0)) for q in(-34,34)];txt(c,'VR',0,9,24,'#1f3a2c');c.restore()
def i_sala_copa(c):forma(c,ret(22,8,52,80,6),'#d8323f',5,(6,5),(4,4));forma(c,ret(29,16,28,36,3),'#2a1d33',3.4,(0,0));[forma(c,ret(32+i*12,20+j*16,9,11,2),['#ffd24a','#4fa0d0','#7cc53a','#f08a2e'][i+j*2],2.4,(1,1)) for i in range(2) for j in range(2)];forma(c,ret(62,18,8,14,2),'#f3ead4',2.4,(0,0));forma(c,ret(30,62,36,14,3),'#1c1424',3,(0,0))
def i_sala_enfermaria(c):gt=lambda k:(k.move_to(48,6),k.curve_to(58,30,82,44,80,62),k.curve_to(78,96,18,96,16,62),k.curve_to(14,44,38,30,48,6),k.close_path());forma(c,gt,'#4fb4e0',5.4,(6,6),(4,4));forma(c,ret(41,44,14,38,2),'#ffffff',0,(0,0));forma(c,ret(29,56,38,14,2),'#ffffff',0,(0,0))
def i_sala_ocorrencia(c):c.save();c.translate(48,50);c.rotate(-.08);forma(c,ret(-29,-38,58,76,3),'#f7f0de',5,(5,5),(3,3));[risco(c,[(-20,y),(w,y)],(.3,.25,.35,.7),3.4,False) for y,w in((-24,18),(-12,20))];txt(c,'?',0,30,44,'#d92b3a');c.restore()
def i_sala_escada(c):[forma(c,ret(12+i*18,70-i*17,74-i*18,18,2),['#8a6494','#9a74a4','#aa84b4','#ba94c4'][i],4.4,(3,4),(3,3)) for i in range(4)];seta(c,[(20,56),(48,20)],'#ffd24a',6)
novos={k[2:]:v for k,v in list(globals().items()) if k.startswith('i_') and getattr(v,'__module__','')=='__main__'}
for n,f in novos.items():
    s_,c=tela(96*S,96*S);c.scale(S,S);f(c);salva(f'{O}/icone_{n}.png',aplica_grao(reto(s_),gp))
o=np.full((192*3,192*8,3),(200,220,232),np.float32)
for i,n in enumerate(novos):
    a=cv2.imread(f'{O}/icone_{n}.png',-1).astype(np.float32);y,x=i//8*192,i%8*192;k=a[:,:,3:]/255;o[y:y+192,x:x+192]=o[y:y+192,x:x+192]*(1-k)+a[:,:,:3]*k
cv2.imwrite('/tmp/ic.png',cv2.resize(o,None,fx=.7,fy=.7,interpolation=cv2.INTER_AREA));print(len(novos))
