"""Emblemas dos setores, da oficina e ícones das melhorias da etapa 7."""
import ui,fase3,fase4
from ronda import *
from fase3 import *
from fase4 import *
O=os.environ.get('SAIDA','saida')+'/ui'
COR=dict(eletrica='#ffd83d',caldeira='#ff6a2a',frio='#6fd3f5',faxina='#7ed08a',obras='#c9a27a')
def floco(c,x,y,r,cor='#ffffff',w=5):
    for q,l in((INK+(1,),w+5),(hx(cor),w)):
        for k in range(3):
            a=math.pi/6+k*math.pi/3
            for s in(-1,1):
                ex,ey=x+math.cos(a)*r*s,y+math.sin(a)*r*s
                c.new_path();c.move_to(x,y);c.line_to(ex,ey);mx,my=x+math.cos(a)*r*.6*s,y+math.sin(a)*r*.6*s
                for d in(-.7,.7):c.move_to(mx,my);c.line_to(mx+math.cos(a+d)*r*.36*s,my+math.sin(a+d)*r*.36*s)
                c.set_source_rgba(*q);c.set_line_width(l);c.set_line_cap(C.LINE_CAP_ROUND);c.stroke()
def bolhas(c,l):[forma(c,oval(x,y,r),'#dff4ff',3.6,(r*.2,r*.2),(2,2)) for x,y,r in l]
def picareta(c,x,y,rot,e=1.):
    c.save();c.translate(x,y);c.rotate(rot);c.scale(e,e);forma(c,ret(-4,-20,8,58,3),'#b5793f',4.4,(3,0));forma(c,suave((-36,-8),(-18,-24),(0,-28),(18,-24),(36,-8),(18,-14),(0,-16),(-18,-14)),'#aab3c2',4.8,(2,4),(2,2));c.restore()
def balde(c,x,y,e=1.,cor='#4fa0d0'):
    c.save();c.translate(x,y);c.scale(e,e);c.new_path();c.arc(0,-16,24,math.pi,0);c.set_source_rgba(*INK,1);c.set_line_width(9);c.stroke();c.arc(0,-16,24,math.pi,0);c.set_source_rgba(*hx('#cfd6e2'));c.set_line_width(4);c.stroke()
    forma(c,pol((-28,-16),(28,-16),(21,28),(-21,28)),cor,5,(6,5),(4,4));forma(c,oval(0,-16,28,8),'#bfe9ff',4.4,(0,0));c.restore()
def bota(c,x,y,e=1.):
    c.save();c.translate(x,y);c.scale(e,e);forma(c,suave((-16,-30),(8,-30),(8,-4),(26,2),(28,16),(-18,16),t=.3),'#83603f',5,(5,5),(3,3));forma(c,ret(-20,14,50,8,3),'#3a2430',4,(0,0));c.restore()
def corpo(c,x,y,e=1.,cor='#8fb6cf'):
    c.save();c.translate(x,y);c.scale(e,e);forma(c,suave((-20,34),(-18,6),(0,-2),(18,6),(20,34)),cor,5,(5,4),(3,3));forma(c,oval(0,-14,15),luz(hx(cor),.25),5,(4,4),(3,3));[forma(c,oval(q,-14,2.6),'#1f1726',0,(0,0)) for q in(-5,6)];c.restore()
def parede(c,x,y,w=36,h=84):[forma(c,ret(x+q*w/2-(j%2)*6,y+j*h/4,w/2,h/4,2),'#8a6494',3.4,(2,3)) for j in range(4) for q in range(2)]
def tomada(c,x,y,e=1.):
    c.save();c.translate(x,y);c.scale(e,e);forma(c,ret(-24,-28,48,56,8),'#f3ead4',5,(5,5),(3,3));[forma(c,oval(q,-4,4.6),'#1f1726',0,(0,0)) for q in(-9,9)];forma(c,oval(0,12,4.6),'#1f1726',0,(0,0));c.restore()
# emblemas: a forma também muda, para não depender só da cor
def i_setor_eletrica(c):raio(c,47,48,1.32)
def i_setor_caldeira(c):gota(c,48,54,1.55)
def i_setor_frio(c):floco(c,48,48,36,'#7fdcff',8)
def i_setor_faxina(c):fase3.vassourinha(c,50,42,.4,1.15);bolhas(c,[(24,72,11),(76,22,8),(80,70,7)])
def i_setor_obras(c):picareta(c,44,44,.55,1.1)
def i_bonus_oficina(c):
    forma(c,ret(10,40,76,42,6),'#d8323f',5,(6,6),(4,4));forma(c,ret(10,34,76,14,4),'#e8505a',5,(5,3),(3,3));c.new_path();c.arc(48,34,16,math.pi,0);c.set_source_rgba(*INK,1);c.set_line_width(11);c.stroke();c.arc(48,34,16,math.pi,0);c.set_source_rgba(*hx('#cfd6e2'));c.set_line_width(5);c.stroke();forma(c,ret(40,44,16,14,2),'#ffd24a',4,(2,2))
def i_bonus_inicio(c):
    for x,y,k in((26,60,'#ffd83d'),(70,60,'#6fd3f5'),(48,34,'#ff6a2a')):forma(c,oval(x,y,21),k,5,(4,5),(3,3))
    txt(c,'1',48,44,28,'#1f1726')
# principais
def i_e_estatica(c):corpo(c,44,50,.95,'#3a62cf');raio(c,78,34,.62);raio(c,14,60,.55)
def i_e_tomada(c):tomada(c,36,50,1.05);raio(c,76,52,.8)
def i_c_ferro(c):
    gota(c,26,24,.6);gota(c,54,18,.55);forma(c,suave((8,76),(14,56),(40,44),(74,44),(84,76),t=.3),'#aab3c2',5,(6,6),(4,4));forma(c,ret(6,74,80,9,3),'#ff6a2a',4.4,(0,0));c.new_path();c.move_to(34,46);c.curve_to(34,28,74,28,72,46);c.set_source_rgba(*INK,1);c.set_line_width(12);c.stroke_preserve();c.set_source_rgba(*hx('#3a62cf'));c.set_line_width(6);c.stroke()
def i_c_sola(c):bota(c,46,38,1.05);[gota(c,x,78,.5) for x in(22,46,70)]
def i_c_fogo(c):forma(c,suave((18,44),(78,44),(72,80),(48,88),(24,80),t=.4),'#3a4152',5,(6,5),(4,4));forma(c,ret(12,38,72,11,4),'#59606e',5,(4,3));gota(c,34,24,.6);gota(c,60,22,.72)
def i_g_dedo(c):forma(c,suave((30,88),(28,58),(16,48),(24,40),(36,48),(38,14),(50,14),(52,42),(76,48),(74,88),t=.35),'#8fdcf5',5,(6,5),(4,4));floco(c,74,22,15,'#ffffff',3.6)
def i_g_quebra(c):forma(c,pol((20,30),(50,14),(78,30),(74,70),(46,84),(22,68)),'#8fdcf5',5,(6,6),(4,4));risco(c,[(50,14),(42,40),(56,52),(46,84)],INK+(1,),4.4,False);risco(c,[(42,40),(22,48)],INK+(1,),4,False);risco(c,[(56,52),(76,46)],INK+(1,),4,False)
def i_g_porta(c):forma(c,ret(26,6,46,84,6),'#e6eef6',5,(6,5),(4,4));risco(c,[(28,36),(70,36)],INK+(1,),4,False);forma(c,ret(60,16,5,14,2),'#59606e',3,(0,0));forma(c,ret(60,46,5,22,2),'#59606e',3,(0,0));floco(c,42,62,13,'#6fd3f5',4);[risco(c,[(4,y),(20,y)],'#8fe3ff',5,False) for y in(30,50,70)]
def i_g_camara(c):forma(c,ret(10,8,76,80,7),'#8fdcf5',5,(6,5),(4,4));corpo(c,46,50,.85,'#3a62a8');[risco(c,[(18+q,74),(34+q,56)],'#ffffff',4,False) for q in(0,44)];floco(c,72,24,12,'#ffffff',3.4)
def i_f_sabao(c):forma(c,suave((30,36),(56,36),(66,56),(62,88),(24,88),(20,56),t=.3),'#7ed08a',5,(6,6),(4,4));forma(c,ret(36,18,14,18,3),'#f7f0dc',4.6,(3,2));forma(c,ret(30,62,28,16,2),'#fff4da',3,(0,0));bolhas(c,[(74,30,10),(84,48,7),(64,14,8)])
def i_f_rodada(c):corpo(c,56,42,.75,'#e2624c');seta(c,[(84,72),(52,86),(18,74),(12,46)],'#7ed08a',8)
def i_f_balde(c):balde(c,42,48,1.05);[onda(c,44,52,r,-.6,.5,'#7fd6e8',5) for r in(38,50)]
def i_o_trinca(c):corpo(c,48,46,1.1,'#c9a27a');risco(c,[(40,20),(52,34),(42,48),(56,62),(48,82)],INK+(1,),6,False);risco(c,[(40,20),(52,34),(42,48),(56,62),(48,82)],'#fff4da',2.2,False)
def i_o_estaca(c):forma(c,pol((34,34),(62,34),(62,66),(48,88),(34,66)),'#c0874c',5,(5,4),(3,3));forma(c,ret(22,14,52,22,5),'#7a8494',5,(5,5),(3,3));[risco(c,[(x,80),(x+d,72)],INK+(1,),5,False) for x,d in((16,-8),(80,8),(24,-4),(72,4))]
def i_o_capacete(c):forma(c,suave((12,62),(14,34),(48,14),(82,34),(84,62),t=.5),'#ffc23a',5,(6,6),(4,4));forma(c,ret(40,14,16,46,5),'#ffd97a',4,(3,0));forma(c,ret(4,60,88,13,6),'#ffc23a',5,(4,4),(3,3))
def i_r_radio(c):forma(c,ret(10,32,76,50,7),'#c8323c',5,(6,6),(4,4));forma(c,oval(32,58,16),'#2a1d33',4,(0,0));forma(c,oval(32,58,6),'#aab3c2',3,(0,0));forma(c,ret(56,42,22,10,2),'#ffe9b0',3,(0,0));[forma(c,oval(x,66,4),'#ffd24a',2.6,(0,0)) for x in(60,74)];risco(c,[(66,32),(80,8)],INK+(1,),7,False);risco(c,[(66,32),(80,8)],'#cfd6e2',3,False)
def i_p_quadro(c):forma(c,ret(12,24,72,60,3),'#b5793f',5,(5,5),(3,3));forma(c,ret(21,33,54,42,1),'#cfe4c8',4,(0,0));corpo(c,48,58,.5,'#e2624c');prego(c,48,14,1.57,.55)
# combinações: os dois emblemas e um traço que os une
def par(c,a,b):
    risco(c,[(28,34),(68,64)],INK+(1,),16,False);risco(c,[(28,34),(68,64)],'#fff4da',9,False)
    for (x,y),n in(((30,32),a),((66,64),b)):
        forma(c,oval(x,y,27),COR[n],5,(4,5),(3,3));c.save();c.translate(x-20,y-20);c.scale(.42,.42);globals()['i_setor_'+n](c);c.restore()
for n,a,b in(('x_gas','eletrica','caldeira'),('x_super','eletrica','frio'),('x_agua','eletrica','faxina'),('x_para','eletrica','obras'),('x_choque','caldeira','frio'),('x_alcool','caldeira','faxina'),('churrasco','caldeira','obras'),('x_pista','frio','faxina'),('x_bloco','frio','obras'),('boliche','faxina','obras')):
    globals()['i_'+n]=(lambda a,b:lambda c:par(c,a,b))(a,b)
lista='setor_eletrica setor_caldeira setor_frio setor_faxina setor_obras bonus_oficina bonus_inicio e_estatica e_tomada c_ferro c_sola c_fogo g_dedo g_quebra g_porta g_camara f_sabao f_rodada f_balde o_trinca o_estaca o_capacete r_radio p_quadro x_gas x_super x_agua x_para x_choque x_alcool churrasco x_pista x_bloco boliche'.split()
if __name__=='__main__':
    o=np.full((192*5,192*8,3),(200,220,232),np.float32)
    for i,n in enumerate(lista):
        s_,c=tela(96*S,96*S);c.scale(S,S);globals()['i_'+n](c);salva(f'{O}/icone_{n}.png',aplica_grao(reto(s_),gp))
        a=cv2.imread(f'{O}/icone_{n}.png',-1).astype(np.float32);y,x=i//8*192,i%8*192;k=a[:,:,3:]/255;o[y:y+192,x:x+192]=o[y:y+192,x:x+192]*(1-k)+a[:,:,:3]*k
    cv2.imwrite('/tmp/ic.png',cv2.resize(o,None,fx=.7,fy=.7,interpolation=cv2.INTER_AREA));print(len(lista))
