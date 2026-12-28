from base import *
os.environ.setdefault('SAIDA','saida')
import importlib.util,sys
# reaproveita as ferramentas de ui.py
import ui
from ui import *
def vassourinha(c,x,y,rot=0,e=1.):
    c.save();c.translate(x,y);c.rotate(rot);c.scale(e,e);forma(c,ret(-3.5,-40,7,44,3),'#b5793f',4,(2,0));forma(c,pol((-12,4),(12,4),(18,30),(-18,30)),'#f2c14e',4.4,(4,3));c.restore()
def i_carimbada(c):forma(c,ret(20,74,56,12,3),'#d92b3a',4.4,(3,3));marteleta(c,48,34,0,1.15,'#ff7a1a');risco(c,[(14,66),(22,58)],INK+(1,),4,False);risco(c,[(82,66),(74,58)],INK+(1,),4,False)
def i_ima(c):
    c.save();c.translate(48,50);c.rotate(-.5)
    f=lambda k:(k.move_to(-30,30),k.line_to(-30,-4),k.curve_to(-30,-46,30,-46,30,-4),k.line_to(30,30),k.line_to(12,30),k.line_to(12,-2),k.curve_to(12,-20,-12,-20,-12,-2),k.line_to(-12,30),k.close_path())
    forma(c,f,'#d92b3a',5,(5,5),(3,3));[forma(c,ret(x,18,18,13,1),'#efe9da',4,(3,3)) for x in(-30,12)];c.restore()
def i_tremor(c):
    for r_ in(40,27):
        c.save();c.translate(48,70);c.scale(1,.42);c.new_path();c.arc(0,0,r_,0,7);c.restore();c.set_source_rgba(*INK,1);c.set_line_width(9);c.stroke_preserve();c.set_source_rgba(*hx('#ffd24a'));c.set_line_width(4);c.stroke()
    marteleta(c,48,34,math.pi,.95)
def i_embalo(c):marteleta(c,54,40,.6,1.1);[risco(c,[(8+k*6,34+k*16),(30+k*5,30+k*15)],INK+(1,),9,False) or risco(c,[(8+k*6,34+k*16),(30+k*5,30+k*15)],'#ffd24a',4,False) for k in range(3)]
def i_primeira(c):forma(c,ret(12,46,72,36,5),'#7a4c33',4.8,(5,5),(3,3));txt(c,'OI!',48,72,24,'#fff4da');marteleta(c,48,26,-.3,.85)
def i_rodo(c):
    c.save();c.translate(44,44);c.rotate(.7);forma(c,ret(-4,-38,8,58,3),'#b5793f',4.4,(2,0));forma(c,ret(-28,18,56,11,3),'#2f8fa8',4.4,(3,3));forma(c,ret(-28,28,56,7,1),'#2a2433',3,(0,0));c.restore()
    for y in(66,78):risco(c,[(50,y+6),(74,y+4),(88,y-6)],'#7fd6e8',4)
def i_furia(c):forma(c,ret(16,18,64,64,5),'#efe9da',5,(5,5));forma(c,ret(16,18,64,18,5),'#d92b3a',4.5,(3,3));txt(c,'31',48,71,31,'#1f1726');gota(c,76,28,.62)
def i_devolucao(c):forma(c,ret(12,36,56,38,4),'#fff4da',4.8,(5,5));risco(c,[(14,40),(40,58),(66,40)],INK+(1,),4,False);seta(c,[(52,20),(78,18),(84,42),(70,52)],'#ff7a1a',6)
def moeda(c,x,y,r=14):forma(c,oval(x,y,r),'#ffd24a',4.4,(r*.22,r*.22),(2,2));forma(c,oval(x,y,r*.5),'#f2a92e',2.4,(0,0))
def i_pote(c):moeda(c,36,20,12);moeda(c,60,16,12);forma(c,lambda k:(k.move_to(24,34),k.line_to(72,34),k.curve_to(88,50,84,86,70,86),k.line_to(26,86),k.curve_to(12,86,8,50,24,34),k.close_path()),'#9fd8e6',5,(6,6),(4,4));[moeda(c,x,y,11) for x,y in((34,70),(58,72),(47,54))]
def i_colecao(c):forma(c,pol((48,10),(86,34),(10,34)),'#cfd6e2',5,(4,4),(3,3));[forma(c,ret(x,36,14,34,2),'#efe9da',4.4,(4,2)) for x in(17,41,65)];forma(c,ret(9,70,78,15,3),'#cfd6e2',5,(4,4))
def i_coro(c):i_volta(c);marteleta(c,22,34,-.4,.6,'#bfe9ff','#cfe0ea');marteleta(c,80,68,.8,.55,'#bfe9ff','#cfe0ea')
def i_curto(c):[forma(c,ret(60+x*17-(y%2)*7,14+y*23,15,20,2),'#8a6494',3,(2,3)) for y in range(3) for x in range(2)];raio(c,42,46,1.15)
def i_churrasco(c):gota(c,24,72,.7);gota(c,48,76,.8);gota(c,72,72,.7);risco(c,[(10,34),(88,28)],INK+(1,),9,False);risco(c,[(10,34),(88,28)],'#cfd6e2',4,False);[forma(c,ret(x,20,18,24,5),k,4.4,(3,3)) for x,k in((22,'#b5532f'),(42,'#e8b83a'),(61,'#b5532f'))]
def i_boliche(c):[forma(c,lambda k,x=x:(k.move_to(x-6,18),k.curve_to(x-6,8,x+6,8,x+6,18),k.curve_to(x+5,32,x+14,40,x+10,66),k.line_to(x-10,66),k.curve_to(x-14,40,x-5,32,x-6,18),k.close_path()),'#efe9da',4.4,(4,3)) for x in(28,68)];forma(c,oval(48,64,22),'#5a4fc0',5,(5,5),(3,3));[forma(c,oval(x,y,3),'#1f1726',0,(0,0)) for x,y in((44,56),(52,55),(49,63))]
def i_redemoinho(c):
    for r_,a in((38,.2),(27,2.2)):
        for q,l in((INK+(1,),11),(hx('#7fd6e8'),5)):c.new_path();c.arc(48,48,r_,a,a+4.2);c.set_source_rgba(*q);c.set_line_width(l);c.set_line_cap(C.LINE_CAP_ROUND);c.stroke()
    vassourinha(c,48,50,.6,.72)
def i_reserva(c):forma(c,ret(12,14,72,70,8),'#7a8494',5,(6,6),(4,4));forma(c,oval(48,49,24),'#aab3c2',4.6,(4,4));moeda(c,48,49,13);forma(c,ret(74,30,8,12,2),'#59606e',3,(2,2));forma(c,ret(74,56,8,12,2),'#59606e',3,(2,2))
def i_loja_cafe(c):
    forma(c,lambda k:(k.move_to(18,36),k.line_to(66,36),k.curve_to(66,70,60,84,50,84),k.line_to(34,84),k.curve_to(24,84,18,70,18,36),k.close_path()),'#efe9da',5,(6,5),(4,4));forma(c,oval(42,37,23,6),'#5a3420',4,(0,0));c.new_path();c.arc(68,54,11,-1.5,1.6);c.set_source_rgba(*INK,1);c.set_line_width(10);c.stroke();c.arc(68,54,11,-1.5,1.6);c.set_source_rgba(*hx('#efe9da'));c.set_line_width(4.5);c.stroke();[risco(c,[(q,24),(q-5,15),(q+3,7)],INK+(1,),4) for q in(34,50)]
def i_loja_surpresa(c):forma(c,pol((14,40),(38,14),(80,30),(70,84),(22,80)),'#e3b876',5,(5,6),(3,3));forma(c,oval(38,30,5),'#1f1726',0,(0,0));txt(c,'?',48,74,42,'#d92b3a')
def i_loja_reforma(c):i_manut(c)
def i_bonus_cafe(c):i_loja_cafe(c)
def i_bonus_reforma(c):i_manut(c)
def i_bonus_gorjeta(c):[moeda(c,x,y,17) for x,y in((30,62),(64,64),(48,38))]
def i_bonus_dupla(c):
    for x,y,k in((58,40,'#c99350'),(38,54,'#e3b876')):forma(c,pol((x-22,y-14),(x-10,y-30),(x+10,y-30),(x+22,y-14),(x+22,y+32),(x-22,y+32)),k,4.8,(4,5),(3,3));forma(c,oval(x,y-17,5),'#d92b3a',3,(0,0))
    txt(c,'+',38,78,36,'#d92b3a')
def i_bonus_peca(c):forma(c,ret(14,34,68,50,4),'#c98f52',5,(6,6),(4,4));forma(c,ret(40,34,16,50,0),'#efe0b8',0,(0,0));forma(c,ret(10,24,76,16,3),'#dba566',5,(5,4),(3,3));forma(c,ret(40,26,16,12,0),'#efe0b8',0,(0,0))
novos={k[2:]:v for k,v in list(globals().items()) if k.startswith('i_') and k[2:] not in ui.ic}
for n,f in novos.items():
    s_,c=tela(96*S,96*S);c.scale(S,S);f(c);salva(f'{O}/icone_{n}.png',aplica_grao(reto(s_),gp))
s_,c=tela(96,96);c.scale(2,2);moeda(c,23,23,19);salva(f'{O}/moeda.png',reto(s_))
# folha do mural, presa com tachinha
folha('aviso',300,350,'#f3ead4')
a=cv2.imread(f'{O}/aviso.png',cv2.IMREAD_UNCHANGED);s_,c=tela(600,700);c.scale(2,2)
for y in(188,257):
    c.set_dash([5,5]);c.set_source_rgba(*INK,.35);c.set_line_width(2);c.move_to(28,y+2);c.line_to(268,y+2);c.stroke()
c.set_dash([]);forma(c,oval(152,20,11),'#d92b3a',4.4,(3,3),(2,2));c.new_path();c.arc(148,16,3,0,7);c.set_source_rgba(1,1,1,.8);c.fill()
t=reto(s_);k=t[:,:,3:]/255;b=a.astype(np.float32);b[:,:,:3]=b[:,:,:3]*(1-k)+t[:,:,:3]*k;salva(f'{O}/aviso.png',b)
print(len(novos))
