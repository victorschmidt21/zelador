"""O quartinho do Zé: fundo, móveis, gato, placas e os postais do chefe."""
from base import *
random.seed(8);rng=np.random.default_rng(8);S=2;W,H=1200*S,700*S;O=os.environ.get('SAIDA','saida')+'/quarto';OU=os.environ.get('SAIDA','saida')+'/ui'
gp=grao('concrete_floor_worn_001_diff_1k.jpg',.6,30,1.6);ped=grao('stone_brick_wall_001_diff_1k.jpg',.8,80,1.6);mad=grao('weathered_brown_planks_diff_1k.jpg',1.1,30,1.2);pap=grao('Paper003_1K-JPG_Color.jpg',.7,60,1.);tec=grao('fabric_leather_01_diff_1k.jpg',.5,30,1.4)
def F(c,p,cor,a=1.):c.new_path();p(c);c.set_source_rgba(*(hx(cor)[:3]+(a,)));c.fill()
# ================= fundo
s_,c=tela(W,H);c.scale(S,S);c.set_source_rgba(*hx('#241733'));c.paint();PISO=410
y=-12;f=0
while y<PISO:
    h=[44,50,42,48][f%4];x=-rng.integers(10,80)
    while x<1200:
        w=int(rng.integers(70,126));forma(c,ret(x+2,y+2,w-4,h-4,7),mist(hx('#7a5590'),hx('#573c70'),rng.random()*.9),0,(4,5),(2.5,2.5),.45,.12);x+=w
    y+=h;f+=1
# lambri de madeira embaixo da parede
for x in range(-4,1210,46):forma(c,ret(x,318,44,96,2),mist(hx('#8a5638'),hx('#6e4230'),rng.random()),0,(4,0),(2.5,0),.35,.25)
forma(c,ret(-10,306,1220,18,3),'#a56a42',5,(0,6),(0,3));forma(c,ret(-10,396,1220,18,2),'#7a4a34',5,(0,6),(0,3))
for x in(492,968):forma(c,ret(x-15,-10,30,420,3),'#8a5638',5,(9,0),(4,0))
forma(c,ret(-10,-10,1220,34,0),'#7a4c33',5,(0,9),(0,5))
# tábuas do chão em perspectiva
c.save();c.new_path();c.rectangle(0,PISO+4,1200,300);c.clip();c.set_source_rgba(*hx('#2a1a24'));c.paint()
for i in range(-16,17):
    X=lambda i,y:600+i*62*(y+140)/(PISO+140);k=mist(hx('#a56e48'),hx('#7d4e38'),rng.random());forma(c,pol((X(i,PISO+4)+1,PISO+4),(X(i+1,PISO+4)-1,PISO+4),(X(i+1,720)-2,720),(X(i,720)+2,720)),k,0,(4,0),(2,0),.32,.2)
    for q in range(2):
        yy=rng.uniform(PISO+20,690);risco(c,[(X(i,yy)+2,yy),(X(i+1,yy)-2,yy)],'#2a1a24',3,False);[F(c,oval(X(i,yy)+(X(i+1,yy)-X(i,yy))*t,yy-6,1.8),'#3a2230') for t in(.2,.8)]
c.restore()
# tapete
c.save();c.translate(560,508);c.scale(1,.36);forma(c,oval(0,0,205),'#8c2f4a',5,(0,14),(0,6));c.set_source_rgba(*hx('#e8b83a'));c.set_line_width(7);c.new_path();oval(0,0,180)(c);c.stroke();forma(c,oval(0,0,150),'#a83c56',0,(0,0));[F(c,oval(math.cos(a)*165,math.sin(a)*165,8),'#f2d9a0') for a in np.arange(0,6.28,.392)]
c.restore()
# painel dos martelos
c.save();c.translate(5,8);F(c,ret(48,58,420,214,8),'#0e0716',.45);c.restore();forma(c,ret(48,56,420,214,8),'#b98350',7,(0,10),(6,6));[F(c,oval(x,y,2.2),'#7a4f2c') for x in range(66,460,17) for y in range(76,262,17)]
for x in(62,454):
    for y in(70,256):forma(c,oval(x,y,5),'#c5ccd8',3,(1.5,1.5))
for i in range(5):forma(c,ret(48+42+i*84-7,96,14,9,2),'#7a8494',3.4,(2,3))
# varal de lâmpadas
p=[(500,40),(620,74),(740,50),(860,78),(965,44)];risco(c,p,'#1f1726',4)
for i,(x,y) in enumerate([(545,62),(600,74),(660,74),(720,58),(790,62),(850,78),(910,66)]):forma(c,ret(x-4,y-3,8,8,2),'#3a2a44',2.4,(1,1));F(c,oval(x,y+11,17),'#ffcf6a',.22);forma(c,oval(x,y+12,7,8),['#ffd98a','#ff9a6a','#ffe7a8'][i%3],3,(1.6,1.6),(1.6,1.6),.2,.6)
d=reto(s_);d=aplica_grao(aplica_grao(d,ped**.6),gp);d=d[:,:,:3]
g=np.tile(mad,(2,3))[:H-(PISO+4)*S,:W];d[(PISO+4)*S:]*=g[:,:,None]**.8
yy,xx=np.mgrid[0:H,0:W].astype(np.float32);yy/=S;xx/=S;foco=lambda x,y,r,ry=None:np.exp(-((xx-x)**2/(2*r*r)+(yy-y)**2/(2*(ry or r)**2)))
q=np.clip(foco(258,170,210)*.8+foco(730,130,230,120)*.85+foco(560,490,330,150)*.8+foco(1085,260,130)*.7,0,1.25)[:,:,None]
d=d*(np.array([.70,.50,.52],np.float32)*(1-np.clip(q,0,1))+np.array([.72,.96,1.2],np.float32)*q);d*=np.clip(1.08-(((xx-600)/820)**2+((yy-360)/560)**2)*.55,.3,1.1)[:,:,None]
salva(f'{O}/fundo.webp',d,92)
# ================= peças soltas
def peca(nome,w,h,f,sombra=True,quente=.0):
    s_,c=tela(w*S,h*S);c.scale(S,S);f(c);a=aplica_grao(reto(s_),gp);yy=np.mgrid[0:h*S,0:w*S][0]/(h*S);a[:,:,:3]*=(1-.22*np.clip(yy-.35,0,1))[:,:,None]
    salva(f'{O}/{nome}.png',a)
def cama(c):
    F(c,oval(135,176,132,14),'#0e0716',.45);[forma(c,ret(x,140,14,38,3),'#7a4a34',5,(4,2)) for x in(18,238)]
    forma(c,ret(10,30,22,130,8),'#8f5a3a',6,(6,3),(3,3));forma(c,ret(238,84,20,80,8),'#8f5a3a',6,(6,3),(3,3));forma(c,ret(26,118,216,34,5),'#a56a42',6,(0,8),(0,4))
    forma(c,suave((28,92),(60,84),(200,86),(242,96),(242,126),(28,126),t=.35),'#efe9da',6,(4,8),(4,4));forma(c,suave((34,86),(44,66),(84,62),(100,78),(96,96),(50,100)),'#fbf6ea',6,(6,7),(4,4));risco(c,[(52,78),(70,74),(86,80)],'#c9bfa8',3)
    cam=suave((104,90),(150,76),(210,82),(246,92),(248,140),(236,150),(190,142),(150,152),(112,144),t=.4);forma(c,cam,'#3f6fc4',6,(7,9),(5,5));c.save();c.new_path();cam(c);c.clip()
    for k,(x,y) in enumerate([(120,82),(160,82),(200,82),(120,116),(160,116),(200,116)]):F(c,ret(x,y,32,28,3),['#d9576f','#e8b83a','#63a08e'][(k*2+k//3)%3],.92)
    c.restore();c.new_path();cam(c);c.set_source_rgba(*INK,1);c.set_line_width(6);c.stroke()
def cafeteira(c):
    F(c,oval(66,172,60,10),'#0e0716',.45);[forma(c,ret(x,100,10,70,3),'#7a4a34',4.6,(3,2)) for x in(16,106)];forma(c,ret(6,88,120,18,4),'#a56a42',5.4,(0,6),(0,3))
    forma(c,ret(36,18,58,70,9),'#c8323c',5.6,(8,5),(4,4));forma(c,ret(32,8,66,16,6),'#8f2230',5,(6,4),(3,3));forma(c,ret(46,48,38,36,3),'#2a1d33',4,(0,0));forma(c,suave((50,60),(78,60),(82,72),(76,84),(52,84),(47,72),t=.5),'#bfe3ea',4,(3,3));c.save();c.new_path();ret(48,70,34,13,3)(c);c.set_source_rgba(*hx('#5a3420'));c.fill();c.restore();F(c,oval(56,34,3.6),'#8dff9d');F(c,oval(68,34,3.6),'#ffd24a')
    forma(c,ret(100,70,17,18,3),'#efe9da',4,(3,3))
def radio(c):
    forma(c,ret(4,70,112,12,3),'#a56a42',5,(0,5),(0,3));[risco(c,[(x,82),(x,94)],INK+(1,),9,False) for x in(18,102)];risco(c,[(88,22),(106,-2)],INK+(1,),7,False);risco(c,[(88,22),(106,-2)],'#c5ccd8',3,False)
    forma(c,ret(14,20,92,50,10),'#63a08e',5.6,(6,7),(4,4));forma(c,oval(42,45,17),'#efe9da',4.4,(3,3));[risco(c,[(31,y),(53,y)],'#8a7f70',2.6,False) for y in(38,45,52)];forma(c,ret(66,30,32,13,3),'#ffe7a8',3.6,(0,0));risco(c,[(80,31),(80,42)],'#d8323f',2.6,False);[forma(c,oval(x,56,6),'#d9576f',3.4,(2,2)) for x in(73,91)]
def caixa(c):
    F(c,oval(60,96,54,9),'#0e0716',.45);c.new_path();c.arc(60,38,22,math.pi,0);[(c.set_source_rgba(*q),c.set_line_width(w),c.stroke_preserve()) for q,w in((INK+(1,),13),(hx('#c5ccd8'),6))];c.new_path()
    risco(c,[(30,40),(18,10)],INK+(1,),13,False);risco(c,[(30,40),(18,10)],'#ffd24a',7,False);forma(c,ret(10,4,16,11,3),'#aab3c2',4,(3,2));forma(c,ret(8,46,104,48,6),'#d9442f',5.8,(7,8),(4,4));forma(c,ret(4,34,112,19,5),'#ee5a40',5.4,(5,6),(3,3));forma(c,ret(50,46,20,16,3),'#ffd24a',4,(3,3));risco(c,[(18,78),(44,78)],(1,1,1,.4),4,False)
def ideias(c):
    F(c,oval(66,206,56,8),'#0e0716',.45);[risco(c,q,INK+(1,),14,False) or risco(c,q,'#8f5a3a',7,False) for q in([(66,20),(20,204)],[(66,20),(112,204)],[(66,20),(66,190)])]
    forma(c,ret(6,34,120,104,5),'#8f5a3a',6,(5,6),(3,3));forma(c,ret(16,44,100,84,2),'#2f5a4c',4,(-3,-4));forma(c,ret(12,132,108,11,2),'#a56a42',4.6,(0,4));t='#f7f4ec'
    risco(c,[(36,104),(36,74)],t,4,False);risco(c,[(24,72),(48,72)],t,9,False);risco(c,[(56,88),(74,88)],t,3.4);risco(c,[(68,82),(75,88),(68,94)],t,3.4,False);risco(c,[(94,112),(94,74)],t,5,False);risco(c,[(80,68),(108,68)],t,15,False);risco(c,[(26,118),(60,118)],'#ffd24a',3,False);txt(c,'?!',70,62,14,'#ffd24a');forma(c,ret(84,128,16,6,2),'#fbf6ea',2.6,(0,0))
def gato(c):
    F(c,oval(66,84,62,10),'#0e0716',.45);forma(c,suave((6,74),(26,60),(66,56),(108,60),(126,74),(108,90),(66,94),(24,90)),'#d9576f',5.6,(5,8),(4,4));B='#4a3f58'
    risco(c,[(104,66),(120,56),(116,38),(104,36)],INK+(1,),18);risco(c,[(104,66),(120,56),(116,38),(104,36)],B,10)
    forma(c,suave((26,72),(30,46),(56,34),(88,38),(108,58),(104,76),(66,80)),B,5.6,(7,8),(5,5));[risco(c,q,'#362c42',4) for q in([(72,37),(74,50)],[(84,40),(87,52)],[(95,46),(98,57)])]
    forma(c,suave((12,54),(8,30),(14,16),(26,26),(42,26),(54,16),(59,32),(56,56),(34,66)),B,5.6,(6,7),(4,4));F(c,pol((14,24),(24,29),(16,34)),'#d98aa0');F(c,pol((53,24),(44,29),(52,34)),'#d98aa0')
    risco(c,[(18,42),(24,46),(30,42)],'#ffd24a',3.4);risco(c,[(40,42),(46,46),(52,42)],'#ffd24a',3.4);F(c,pol((32,50),(39,50),(35.5,54)),'#d98aa0');risco(c,[(28,58),(35.5,55),(43,58)],'#1f1726',2.4);[risco(c,[(x,52),(x+sx*15,50+k*5)],(1,1,1,.6),1.6,False) for x,sx in((24,-1),(47,1)) for k in(0,1)]
def porta(c):
    F(c,oval(92,330,92,10),'#0e0716',.5);forma(c,ret(6,14,172,314,8),'#8f7299',7,(10,8),(5,5));forma(c,ret(22,32,140,296,6),'#a3663d',6,(9,0),(5,5));[risco(c,[(x,36),(x,326)],'#5a3424',3.4,False) for x in(57,92,127)]
    for y in(74,262):forma(c,ret(18,y,148,16,3),'#7a8494',4.6,(0,5),(0,3));[F(c,oval(x,y+8,2.6),'#3f4654') for x in(30,66,118,154)]
    forma(c,oval(144,188,9),'#ffd24a',4.4,(3,3),(2,2));forma(c,ret(40,112,104,62,5),'#efe9da',5,(5,5),(3,3));txt(c,'BATER',92,139,22,'#1f1726');txt(c,'O PONTO',92,161,19,'#d92b3a')
def mural(c):
    c.save();c.translate(5,7);F(c,ret(4,4,220,168,6),'#0e0716',.45);c.restore();forma(c,ret(4,4,220,168,6),'#8f5a3a',6,(5,7),(4,4));forma(c,ret(16,16,196,144,3),'#c99350',4,(-4,-5));[F(c,oval(rng.uniform(20,208),rng.uniform(20,156),1.5),'#a5713a') for _ in range(90)]
    for i,(x,y,r,k) in enumerate([(56,56,-.1,'#7fc4e8'),(118,48,.06,'#f2b24a'),(174,62,-.05,'#d9576f'),(72,118,.08,'#63a08e'),(140,114,-.07,'#8a6fd0')]):
        c.save();c.translate(x,y);c.rotate(r);forma(c,ret(-28,-20,56,40,2),'#fbf6ea',4,(2,2));F(c,ret(-23,-15,46,30,1),k);F(c,ret(-23,3,46,12,0),'#2a2f4c',.35);F(c,oval(10,-5,5),'#fff4da');forma(c,oval(0,-19,4),'#d92b3a',2.4,(1,1));c.restore()
    forma(c,ret(66,146,96,26,4),'#efe9da',4.4,(3,3));txt(c,'POSTAIS',114,165,17,'#1f1726')
def perigo(c):
    c.save();c.translate(4,7);F(c,pol((85,2),(166,150),(4,150)),'#0e0716',.45);c.restore();risco(c,[(85,10),(85,-10)],INK+(1,),5);cam=suave((85,8),(94,14),(162,136),(156,148),(14,148),(8,136),(76,14),t=.25);forma(c,cam,'#ffd24a',7,(6,7),(4,4));c.new_path();suave((85,30),(140,130),(30,130),t=.12)(c);c.set_source_rgba(*INK,1);c.set_line_width(5);c.stroke()
def trofeu(c):
    F(c,oval(44,112,36,6),'#0e0716',.45)
    for sx in(-1,1):risco(c,[(44+sx*20,26),(44+sx*40,28),(44+sx*34,52),(44+sx*16,54)],INK+(1,),11);risco(c,[(44+sx*20,26),(44+sx*40,28),(44+sx*34,52),(44+sx*16,54)],'#e8b83a',5)
    forma(c,ret(37,64,14,24,2),'#e8b83a',4.6,(3,2));forma(c,suave((18,12),(70,12),(68,44),(44,70),(20,44),t=.4),'#ffd24a',5.6,(7,6),(4,4),.35,.6);forma(c,ret(20,86,48,22,4),'#7a4a34',5,(4,4),(3,3));txt(c,'Zé',44,46,20,'#8f5f18')
for n,w,h,f in(('cama',270,194,cama),('cafeteira',132,184,cafeteira),('radio',120,98,radio),('caixa',120,108,caixa),('ideias',132,216,ideias),('gato',134,98,gato),('porta',184,342,porta),('mural',232,184,mural),('perigo',170,160,perigo),('trofeu',88,120,trofeu)):peca(n,w,h,f)
# vale e balão
s_,c=tela(48*S,48*S);c.scale(S,S);c.translate(24,24);c.rotate(-.2);forma(c,ret(-20,-12,40,24,4),'#63c08e',4.4,(3,4),(3,3));[forma(c,oval(x,0,4),'#241733',3,(0,0)) for x in(-20,20)];txt(c,'VR',0,6,15,'#1f3a2c');salva(f'{OU}/vale.png',reto(s_))
# ================= postais (150x104)
def postal(nome,f):
    s_,c=tela(150*S,104*S);c.scale(S,S);F(c,ret(6,8,142,94,3),'#0e0716',.4);forma(c,ret(3,3,142,94,3),'#fbf6ea',4,(3,4));c.save();c.new_path();ret(10,10,128,80,1)(c);c.clip();c.translate(10,10);f(c);c.restore();c.new_path();ret(10,10,128,80,1)(c);c.set_source_rgba(*INK,1);c.set_line_width(2.6);c.stroke();salva(f'{O}/postal_{nome}.png',aplica_grao(reto(s_),pap))
def ceu(c,a,b,h=80):
    g=C.LinearGradient(0,0,0,h);g.add_color_stop_rgba(0,*hx(a));g.add_color_stop_rgba(1,*hx(b));c.set_source(g);c.rectangle(0,0,128,80);c.fill()
def chefe(c,x,y,e=1.):
    c.save();c.translate(x,y);c.scale(e,e);[forma(c,pol((sx*6,-16),(sx*16,-28),(sx*13,-10)),'#fff1c9',2.6,(1,1)) for sx in(-1,1)];forma(c,suave((-14,18),(-12,0),(0,-6),(12,0),(14,18)),'#3a2440',3,(3,3));forma(c,oval(0,-9,11,10.5),'#d8323f',3,(3,3),(2,2));[F(c,ret(x_-4,-13,8,4.6,1.6),'#1f1726') for x_ in(-4.6,4.6)];risco(c,[(-4,-4),(0,-2.4),(4,-4)],'#1f1726',1.8);c.restore()
def palmeira(c,x,y,e=1.):
    c.save();c.translate(x,y);c.scale(e,e);risco(c,[(0,0),(3,-18),(0,-34)],'#6b4226',5);[risco(c,[(0,-34),(math.cos(a)*12,-34+math.sin(a)*9-3),(math.cos(a)*22,-30+math.sin(a)*12)],'#2f8a4e',4.6) for a in(-3.0,-2.3,-.8,-.1,.5,2.7)];c.restore()
def p_primeiro(c):ceu(c,'#7fd0f0','#fbe6b0');F(c,ret(0,44,128,14),'#2f8fb0');F(c,suave((-5,60),(60,52),(135,58),(135,90),(-5,90)),'#f2d48a');palmeira(c,102,64);c.save();chefe(c,48,56);c.restore();forma(c,pol((28,60),(68,60),(64,78),(32,78)),'#4a8fd0',3,(3,3))
def p_norma(c):ceu(c,'#c8d4e8','#8fa3c8');[F(c,ret(x,12,24,26,2),'#e8f2fa') for x in(6,38,70,102)];F(c,ret(0,56,128,30),'#59606e');forma(c,suave((20,30),(70,18),(96,26),(70,32),(24,36)),'#fbf6ea',2.6,(2,3));forma(c,ret(60,50,36,24,2),'#7a4a34',3,(3,3));txt(c,'NÃO VI',78,66,9,'#ffd24a');chefe(c,30,62,.9)
def p_combo(c):ceu(c,'#ff9a6a','#ffd98a');F(c,ret(0,50,128,40),'#f2d48a');[forma(c,suave((x-4,60),(x-3,40),(x+3,40),(x+4,60)),'#fbf6ea',2.4,(1,1)) for x in(72,84,96,108)];forma(c,oval(48,58,10),'#5a4fc0',3,(3,3),(2,2));chefe(c,20,58,.9);palmeira(c,118,56,.8)
def p_gorjeta(c):ceu(c,'#6ac8b0','#e8f2c0');F(c,ret(0,54,128,40),'#c98f52');forma(c,oval(84,46,15),'#7a4a2c',3,(4,4));forma(c,oval(84,34,8,3),'#fbf6ea',2.4,(0,0));risco(c,[(84,34),(92,14)],'#d9576f',3.4,False);chefe(c,36,54);c.save();c.translate(60,40);forma(c,suave((-5,8),(-6,-4),(0,-9),(6,-4),(5,8),(2,5),(-2,5)),'#dff2ff',2.4,(1,1));c.restore()
def p_armadilha(c):ceu(c,'#5a3a6a','#c8708a');F(c,ret(0,50,128,40),'#8f2f4a');forma(c,ret(40,44,76,16,2),'#fbf6ea',3,(0,5));forma(c,suave((66,44),(68,26),(84,20),(98,28),(98,44)),'#e8b06a',3,(4,3));risco(c,[(60,6),(60,40)],'#1f1726',2,False);[risco(c,[(x,6),(x,18)],'#aab3c2',3.4,False) for x in range(62,112,8)];chefe(c,22,56,.9)
def p_vassoura(c):ceu(c,'#8fd8f0','#fbe6b0');F(c,ret(0,40,128,50),'#f2d48a');[F(c,oval(30+k*16,72-k*7,5,3),'#d9b060') for k in range(5)];risco(c,[(110,14),(92,52)],'#1f1726',6,False);risco(c,[(110,14),(92,52)],'#b5793f',3,False);forma(c,pol((86,50),(98,54),(92,72),(74,64)),'#f2c14e',2.8,(2,2));chefe(c,24,50,.9)
def p_combinacao(c):ceu(c,'#3a2a5a','#ff7a4a');F(c,pol((20,80),(52,18),(76,18),(108,80)),'#5a3a4a');F(c,pol((52,18),(76,18),(70,34),(64,26),(58,36)),'#ffb14a');forma(c,oval(64,68,46,12),'#4ab8d8',3,(0,4));chefe(c,64,62,.9);[risco(c,[(x,50),(x-4,40),(x+3,30)],(1,1,1,.7),3) for x in(34,94)]
def p_intacto(c):ceu(c,'#ffd98a','#ffb0a0');F(c,ret(0,58,128,30),'#63a08e');[risco(c,[(28,20),(22,72)],'#7a4a34',4,False),risco(c,[(104,20),(110,72)],'#7a4a34',4,False)];forma(c,suave((26,28),(64,62),(106,28),(66,50)),'#d9576f',3,(2,3));chefe(c,64,46,.9)
def p_galante(c):ceu(c,'#8ac8f0','#e8f2fa');F(c,ret(0,58,128,30),'#5a9a54');[(forma(c,ret(x-9,40,18,30,4),k,3,(3,3)),forma(c,oval(x,34,9),'#f0bd94',2.8,(2,2)),forma(c,suave((x-12,32),(x-10,14),(x+6,8),(x+15,18),(x+6,26),t=.5),'#ffdf6a',2.8,(3,2))) for x,k in((70,'#d8283a'),(98,'#3a86d0'))];chefe(c,30,56)
def p_risco(c):ceu(c,'#7fc0f0','#fbf0d0');F(c,suave((-5,66),(30,50),(70,62),(100,48),(135,64),(135,90),(-5,90)),'#4f8a5a');chefe(c,64,44,1.1);risco(c,[(30,14),(98,12)],'#1f1726',5,False);risco(c,[(64,14),(64,24)],'#1f1726',4,False)
def p_cem(c):F(c,ret(0,0,128,80),'#e8e2d0');txt(c,'A TREVA',64,17,15,'#1f1726');[risco(c,[(8,y),(56,y)],'#8a8478',2,False) for y in range(28,76,6)];forma(c,ret(66,26,52,34,1),'#b0a898',2.4,(0,0));forma(c,oval(92,44,10),'#8a80a0',2.4,(2,2));forma(c,suave((80,40),(82,30),(102,30),(106,40)),'#5a5a7a',2.4,(2,2));risco(c,[(84,48),(92,46),(101,48)],'#4a3a34',4);[risco(c,[(66,y),(118,y)],'#8a8478',2,False) for y in(67,73)]
def p_perigo(c):ceu(c,'#2a1a4a','#8a4a7a');[F(c,oval(rng.uniform(4,124),rng.uniform(4,40),1.1),'#ffe7a8') for _ in range(26)];F(c,oval(100,18,10),'#ffe7a8');F(c,ret(0,60,128,30),'#3a2a44');forma(c,ret(48,44,30,24,3),'#a3663d',3,(3,3));c.save();chefe(c,28,54);c.restore();risco(c,[(90,70),(112,70),(120,64)],'#1f1726',3)
for k,v in list(globals().items()):
    if k.startswith('p_'):postal(k[2:],v)
s_,c=tela(150*S,104*S);c.scale(S,S);F(c,ret(6,8,142,94,3),'#0e0716',.4);forma(c,ret(3,3,142,94,3),'#b99a72',4,(3,4));txt(c,'?',74,72,58,'#8a6a48');salva(f'{O}/postal_vazio.png',aplica_grao(reto(s_),pap))
