from base import *
import ui
from ui import *
from fase3 import vassourinha,moeda
def i_bolada(c):[moeda(c,x,y,11) for x,y in((22,66),(40,48),(58,34))];risco(c,[(10,82),(18,74)],INK+(1,),4,False);forma(c,oval(76,24,13),'#8fa3bb',4.4,(3,3));risco(c,[(70,22),(82,22)],'#1f1726',5,False)
def i_vento(c):
    for q in([(40,30),(66,28),(82,20),(74,10),(66,17)],[(44,48),(74,48),(90,56),(82,68),(72,62)],[(38,64),(56,68),(64,80),(54,86)]):risco(c,q,INK+(1,),11);risco(c,q,'#bfe9ff',5)
    vassourinha(c,26,44,.5,.8)
def i_plantao(c):marteleta(c,70,34,.5,.8);seta(c,[(12,76),(34,70),(52,56)],'#7fd6e8',7);forma(c,oval(20,62,9),'#b98cf0',4,(3,3));forma(c,suave((9,58),(12,48),(28,48),(33,58)),'#3a62cf',4,(2,2))
def i_vela(c):forma(c,ret(32,44,32,42,4),'#efe0b8',5,(6,4),(3,3));risco(c,[(48,44),(48,36)],INK+(1,),4,False);gota(c,48,24,.8);forma(c,ret(22,80,52,9,3),'#e8b83a',4.4,(3,3))
def i_corrente(c):
    for x in(22,48,74):forma(c,oval(x,30,9),'#f0bd94',4,(3,3));forma(c,suave((x-12,64),(x-10,44),(x,40),(x+10,44),(x+12,64)),'#d9442f',4.4,(4,3))
    risco(c,[(12,56),(84,56)],INK+(1,),12,False);risco(c,[(12,56),(84,56)],'#f0bd94',5,False);forma(c,ret(18,68,60,20,3),'#efe9da',4.4,(3,3));txt(c,'JÁ!',48,84,16,'#d92b3a')
def i_energia(c):forma(c,suave((26,34),(48,10),(70,34),(60,56),(36,56)),'#5b5470',5,(5,5),(3,3));forma(c,ret(37,58,22,20,3),'#aab3c2',4.6,(4,3));[risco(c,[(38,y),(58,y)],INK+(1,),2.6,False) for y in(65,72)];risco(c,[(14,14),(82,84)],INK+(1,),13,False);risco(c,[(14,14),(82,84)],'#d92b3a',6,False)
def i_rush(c):i_extra_base(c);[risco(c,[(4+k*4,30+k*18),(18,30+k*18)],INK+(1,),5,False) for k in range(3)]
def i_extra_base(c):forma(c,ret(42,8,16,12,3),'#aab3c2',4.4,(3,2));forma(c,oval(52,54,33),'#efe9da',5.5,(5,6));risco(c,[(52,54),(52,32)],INK+(1,),5,False);risco(c,[(52,54),(70,44)],'#d92b3a',5,False)
def i_sabao(c):forma(c,ret(14,46,60,34,12),'#f2a0c0',5,(5,6),(4,4));txt(c,'ZÉ',44,70,17,'#c2507a');[forma(c,oval(x,y,r),'#dff4ff',3.4,(2,2)) for x,y,r in((72,34,12),(52,24,8),(84,56,7),(36,34,6))]
def i_estagiario(c):forma(c,ret(20,28,56,60,6),'#fbf6ea',5,(5,6),(3,3));forma(c,ret(38,18,20,13,3),'#aab3c2',4,(2,2));risco(c,[(48,20),(30,2)],'#3a62cf',5,False);risco(c,[(48,20),(66,2)],'#3a62cf',5,False);forma(c,oval(38,50,10),'#f0bd94',3.6,(2,2));[risco(c,[(54,y),(68,y)],'#8a8478',3.4,False) for y in(44,52)];txt(c,'NOVO',48,79,13,'#d92b3a')
def i_atacado(c):[forma(c,ret(x,y,32,28,3),k,4.6,(4,4),(3,3)) for x,y,k in((14,54,'#c98f52'),(50,54,'#dba566'),(32,24,'#e3b876'))];txt(c,'2x',48,45,15,'#d92b3a')
def i_vassoura(c):vassourinha(c,52,44,.4,1.25);risco(c,[(12,40),(22,30)],'#ffd24a',5,False);risco(c,[(8,60),(20,58)],'#ffd24a',5,False)
def i_goteira(c):forma(c,suave((14,34),(24,18),(44,14),(64,16),(82,28),(80,42),(20,44)),'#8a83a8',5,(5,5),(3,3));raio(c,38,62,.7);raio(c,66,66,.62)
def i_inquietas(c):forma(c,ret(10,34,20,44,3),'#cfc6b4',4.6,(4,3));forma(c,ret(66,34,20,44,3),'#cfc6b4',4.6,(4,3));seta(c,[(20,24),(48,8),(74,22)],'#b9a0ff',6);seta(c,[(76,86),(48,94),(24,88)],'#b9a0ff',6)
def i_estoque(c):forma(c,ret(20,14,56,74,6),'#c8323c',5,(6,5),(4,4));forma(c,ret(28,22,30,38,3),'#2a1d33',4,(0,0));risco(c,[(30,26),(56,56)],'#ffd24a',5,False);risco(c,[(56,26),(30,56)],'#ffd24a',5,False);forma(c,ret(28,68,30,10,2),'#1f1726',0,(0,0))
novos={k[2:]:v for k,v in list(globals().items()) if k.startswith('i_') and k[2:] not in ui.ic and k!='i_extra_base'}
for n,f in novos.items():
    if n in('bolada','vento','plantao','vela','corrente') or n in('energia','rush','sabao','estagiario','atacado','vassoura','goteira','inquietas','estoque'):
        s_,c=tela(96*S,96*S);c.scale(S,S);f(c);salva(f'{O}/icone_{"memo_" if n in("energia","rush","sabao","estagiario","atacado","vassoura","goteira","inquietas","estoque") else ""}{n}.png',aplica_grao(reto(s_),gp))

# folha de memorando: tachinha e uma linha só, separando o ruim do bom
ui.folha('memo',300,350,'#f3ead4')
a=cv2.imread(f'{O}/memo.png',cv2.IMREAD_UNCHANGED);s_,c=tela(600,700);c.scale(2,2);c.set_dash([5,5]);c.set_source_rgba(*INK,.35);c.set_line_width(2);c.move_to(40,233);c.line_to(256,233);c.stroke();c.set_dash([]);forma(c,oval(152,20,11),'#3a62cf',4.4,(3,3),(2,2))
t=reto(s_);k=t[:,:,3:]/255;b=a.astype(np.float32);b[:,:,:3]=b[:,:,:3]*(1-k)+t[:,:,:3]*k;salva(f'{O}/memo.png',b)
