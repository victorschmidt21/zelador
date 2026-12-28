from base import *
random.seed(3);rng=np.random.default_rng(3);S=2;W,H=1200*S,700*S;O=os.environ.get('SAIDA','saida')
gp=grao('concrete_floor_worn_001_diff_1k.jpg',.6,30,1.6);ped=grao('stone_brick_wall_001_diff_1k.jpg',.8,80,1.6);mad=grao('weathered_brown_planks_diff_1k.jpg',1.1,30,1.2);tec=grao('fabric_leather_01_diff_1k.jpg',.5,30,1.4)
bgr=lambda s:np.array([int(s[i:i+2],16) for i in(5,3,1)],np.float32)
def membro(c,pts,w,cor,linha=7):
    risco(c,pts,INK+(1,),w+linha*2);risco(c,pts,som(hx(cor)),w);c.save();c.translate(-w*.09,-w*.07);risco(c,pts,cor,w*.76);c.restore()
# ================= fundo
s_,c=tela(W,H);c.scale(S,S);c.set_source_rgba(*hx('#2b1d3b'));c.paint()
CX,PISO=655,486
y=-10;f=0
while y<PISO:
    h=[52,46,56,48][f%4];x=-rng.integers(10,80)
    while x<1200:
        w=int(rng.integers(74,132));k=mist(hx('#6d4a86'),hx('#4d3566'),rng.random()*.9);forma(c,ret(x+2,y+2,w-4,h-4,7),k,0,(4,5),(2.5,2.5),.45,.12);x+=w
    y+=h;f+=1
# colunas e vigas
for x in(410,900,1168):
    forma(c,ret(x-26,-10,52,500,4),'#59407a',5,(12,0),(5,0));forma(c,ret(x-38,452,76,40,6),'#6a4d8c',5,(8,8),(4,4));forma(c,ret(x-34,20,68,30,6),'#6a4d8c',5,(8,8),(4,4))
forma(c,ret(-10,-6,1220,34,0),'#7a4c33',5,(0,8),(0,4))
# arco com clarão
arco=lambda r,b=PISO+4:(lambda k:(k.move_to(CX-r,b),k.line_to(CX-r,250),k.arc(CX,250,r,math.pi,2*math.pi),k.line_to(CX+r,b),k.close_path()))
forma(c,arco(158),'#8f7299',6,(9,9),(5,5))
for a in np.linspace(math.pi*1.0,math.pi*2,12):risco(c,[(CX+math.cos(a)*126,250+math.sin(a)*126),(CX+math.cos(a)*156,250+math.sin(a)*156)],'#1f1726',4,False)
for y in range(290,486,44):[risco(c,[(CX+sx*126,y),(CX+sx*156,y)],'#1f1726',4,False) for sx in(-1,1)]
c.new_path();arco(124)(c);g=C.RadialGradient(CX,400,10,CX,380,260);[g.add_color_stop_rgba(p,*hx(k)) for p,k in((0,'#fff0b8'),(.3,'#ffc05a'),(.62,'#e8702f'),(1,'#7c2a3c'))];c.set_source(g);c.fill_preserve();c.set_source_rgba(*INK,1);c.set_line_width(7);c.stroke()
# folhas abertas
for sx in(-1,1):
    p=[(CX+sx*124,250-40),(CX+sx*190,205),(CX+sx*190,512),(CX+sx*124,490)];forma(c,pol(*p),'#8a5232',6,(5,4),(3,3))
    for q in(.33,.66):risco(c,[(CX+sx*(124+66*q),210-5*q),(CX+sx*(124+66*q),490+22*q)],'#4a2a24',3,False)
    for y in(270,430):risco(c,[(CX+sx*127,y),(CX+sx*187,y+(-4 if y<300 else 6))],'#1f1726',15,False);risco(c,[(CX+sx*127,y),(CX+sx*187,y+(-4 if y<300 else 6))],'#7a8494',9,False)
# piso em perspectiva
c.new_path();c.rectangle(0,PISO,1200,300);c.clip();c.set_source_rgba(*hx('#1d2a2f'));c.paint()
ys=[PISO+ (k/6.)**1.55*230 for k in range(8)];VY=250
for j in range(7):
    for i in range(-14,15):
        def X(i,y):return CX+i*74*((y-VY)/(PISO-VY))**1.0
        a,b=ys[j]+1.5+j*.5,ys[j+1]-1;m=2+j*.7;p=[(X(i,a)+m,a),(X(i+1,a)-m,a),(X(i+1,b)-m,b),(X(i,b)+m,b)]
        if p[1][0]<-60 and p[2][0]<-60 or p[0][0]>1260 and p[3][0]>1260:continue
        k=mist(hx('#3f7a70') if (i+j)%2 else hx('#5b9a8a'),hx('#2c4f5a'),rng.random()*.35);forma(c,pol(*p),k,0,(3+j,3+j),(2,2),.3,.16)
c.reset_clip()
# rodapé
risco(c,[(0,PISO),(1200,PISO)],'#1f1726',7,False)
# clarão no chão
c.save();c.new_path();pol((CX-120,PISO),(CX+120,PISO),(CX+330,720),(CX-330,720))(c);g=C.LinearGradient(0,PISO,0,710);g.add_color_stop_rgba(0,1,.78,.38,.62);g.add_color_stop_rgba(1,1,.55,.25,0);c.set_source(g);c.fill();c.restore()
# coisas na parede
def placa(x,y,w,h,a,b,rot):
    c.save();c.translate(x,y);c.rotate(rot);forma(c,ret(-w/2,0,w,h,9),'#efe9da',5,(5,6));c.set_source_rgba(*hx('#d92b3a'));c.set_line_width(3);c.new_path();ret(-w/2+9,9,w-18,h-18,5)(c);c.stroke();[forma(c,oval(q*(w/2-15),15,4),'#8d97a5',2,(1,1)) for q in(-1,1)];txt(c,a,0,h*.52,22.5,'#1f1726');txt(c,b,0,h*.78,18,'#5a4660','Rubik Light');c.restore()
placa(1032,92,222,82,'Proibido heróis','sujeito a martelada',.03)
d=reto(s_);d=aplica_grao(aplica_grao(d,ped**.8),gp)[:,:,:3]
# luz pintada: quente na porta e tochas, frio e escuro nos cantos
yy,xx=np.mgrid[0:H,0:W].astype(np.float32);yy/=S;xx/=S
def foco(x,y,r):return np.exp(-(((xx-x)**2+(yy-y)**2)/(2*r*r)))
q=np.clip(foco(CX,400,210)*1.05+foco(482,190,115)*.75+foco(830,190,115)*.75+foco(CX,620,240)*.45+foco(1010,430,260)*.28,0,1.35)[:,:,None]
frio=np.array([.62,.40,.44],np.float32);quente=np.array([.74,.98,1.22],np.float32);d=d*(frio*(1-np.clip(q,0,1))+quente*q)
d*=np.clip(1.06-(((xx-640)/900)**2+((yy-380)/640)**2)*.75,.25,1.1)[:,:,None]
salva(f'{O}/menu_fundo.webp',d,92)
# ================= silhuetas dos heróis
s_,c=tela(260*S,250*S);c.scale(S,S);E='#3a1730'
def vulto(x,b,e,tipo):
    c.save();c.translate(x,b);c.scale(e,e);c.set_source_rgba(*hx(E))
    def F(p):c.new_path();p(c);c.fill()
    def F(p):
        c.new_path();p(c);c.set_source_rgba(*hx('#8a3040'));c.set_line_width(5/e);c.stroke_preserve();c.set_source_rgba(*hx(E));c.fill()
    F(suave((-30,0),(-34,-50),(-20,-78),(20,-78),(34,-50),(30,0)));F(oval(0,-98,27))
    if tipo=='g':F(pol((-28,-98),(-26,-124),(0,-134),(26,-124),(28,-98)));F(suave((-4,-128),(-14,-160),(-40,-158),(-30,-142),(4,-126)));F(ret(30,-150,7,110,3));F(pol((29,-148),(33.5,-168),(38,-148)));F(ret(-50,-78,26,56,8))
    if tipo=='l':F(suave((-33,-80),(-32,-122),(4,-142),(30,-118),(34,-78)))
    if tipo=='c':F(pol((-26,-104),(-22,-134),(0,-164),(22,-134),(26,-104)));F(ret(34,-150,5,150,2));F(oval(36.5,-156,11))
    if tipo=='a':F(suave((14,-116),(44,-112),(56,-78),(40,-84)));c.set_line_width(6);c.new_path();c.arc(-30,-60,50,2.1,4.2);c.stroke()
    for ex in(-10,10):c.set_source_rgba(*hx('#fff3c2'));c.new_path();oval(ex,-98,4.6,6.4)(c);c.fill()
    c.restore()
vulto(222,250,.86,'a');vulto(86,250,1.12,'c');vulto(146,250,1.22,'g');vulto(38,250,.84,'l')
salva(f'{O}/menu_herois.png',reto(s_))
# ================= zelador
LW,LH=560,640;s_,c=tela(LW*S,LH*S);c.scale(S,S);c.translate(270,612)
AZ,PE='#3556c4','#b48be8'
c.set_source_rgba(.07,.04,.1,.5);c.new_path();oval(10,2,190,24)(c);c.fill()
# martelo, atrás da mão
def cabo():
    membro(c,[(180,-398),(180,-112)],19,'#b5793f',6)
    for y in(-392,-380,-368):risco(c,[(172,y),(188,y-4)],'#5a3420',3,False)
forma(c,ret(92,-112,176,108,14),'#ff7a1a',9,(12,14),(7,7),.38,.45)
for x in(92,238):forma(c,ret(x,-117,30,118,8),'#8d97a5',8,(6,12),(5,5))
risco(c,[(134,-92),(214,-92)],(1,1,1,.55),7,False)
c.save();c.translate(180,-44);txt(c,'USO EXCLUSIVO',0,0,14,'#8a3a08');txt(c,'DA LIMPEZA',0,17,14,'#8a3a08');c.restore()
# pernas e botas
for x in(-84,16):forma(c,ret(x,-112,70,90,16),'#2a4299',8,(12,6))
for x in(-52,52):forma(c,suave((x-46,-2),(x-46,-30),(x-26,-46),(x+22,-46),(x+44,-26),(x+50,-2),(x,2)),'#3a2a45',8,(6,9),(5,5));risco(c,[(x-42,-10),(x+46,-10)],'#1f1726',5,False)
# corpo
forma(c,suave((-128,-248),(-140,-168),(-112,-92),(0,-72),(112,-92),(140,-168),(128,-248),(70,-306),(-70,-306)),AZ,9,(22,14),(8,8),.4,.2)
risco(c,[(4,-300),(8,-220),(4,-132)],(.1,.08,.25,.75),4)
for y in(-268,-226,-184):forma(c,oval(18,y,6),'#efe9da',3,(1.5,1.5))
forma(c,ret(-92,-246,64,50,7),'#2f4db0',6,(4,6));forma(c,suave((-84,-246),(-78,-264),(-60,-254),(-50,-268),(-38,-246)),'#ffd24a',4.5,(4,4))
forma(c,ret(38,-250,76,34,6),'#f7f4ec',5,(3,4));txt(c,'ZÉ',76,-226,23,'#1f1726')
# cinto e chaves
forma(c,suave((-128,-148),(-60,-126),(0,-122),(60,-126),(128,-148),(124,-116),(60,-95),(0,-91),(-60,-95),(-124,-116),t=.45),'#6b3f2a',7,(0,8),(0,5));forma(c,ret(-24,-130,48,44,7),'#ffd24a',7,(6,7),(4,4));forma(c,ret(-11,-118,22,20,3),'#6b3f2a',4.5,(0,0))
c.new_path();c.arc(-92,-94,19,0,7);c.set_source_rgba(*INK,1);c.set_line_width(12);c.stroke();c.arc(-92,-94,19,0,7);c.set_source_rgba(*hx('#cfd6e2'));c.set_line_width(5);c.stroke()
for a,k in((2.2,'#ffd24a'),(1.6,'#8d97a5'),(1.0,'#ffb14a')):
    c.save();c.translate(-92+math.cos(a)*19,-94+math.sin(a)*19);c.rotate(a-1.57)
    for q,l in((INK+(1,),13),(hx(k),6)):risco(c,[(0,3),(0,38)],q,l,False);risco(c,[(0,36),(10,36)],q,l,False);risco(c,[(0,26),(8,26)],q,l,False)
    c.restore()
# braço direito dele no cabo
membro(c,[(116,-262),(188,-226),(186,-286)],46,AZ);cabo();forma(c,ret(156,-296,60,20,8),'#2f4db0',6,(4,4))
forma(c,suave((148,-306),(150,-344),(178,-358),(208,-344),(210,-306),(180,-294)),PE,8,(8,8),(5,5));[risco(c,[(152,y),(178,y+2)],'#1f1726',4.5) for y in(-336,-322,-308)]
# braço esquerdo dele com a caneca
membro(c,[(-116,-262),(-196,-196),(-150,-196)],46,AZ)
def caneca():
    c.new_path();c.arc(-176,-262,20,1.4,4.9);c.set_source_rgba(*INK,1);c.set_line_width(20);c.stroke();c.new_path();c.arc(-176,-262,20,1.4,4.9);c.set_source_rgba(*hx('#efe9da'));c.set_line_width(9);c.stroke()
    forma(c,ret(-174,-296,62,68,9),'#efe9da',8,(9,7),(4,4));forma(c,oval(-143,-295,31,9),'#4a2c1b',6,(0,0));c.save();c.translate(-143,-252);txt(c,'CHEFE',0,-4,13,'#d92b3a');txt(c,'Nº 2',0,12,14,'#d92b3a');c.restore()
caneca();forma(c,ret(-172,-222,20,52,8),'#2f4db0',6,(4,4))
forma(c,suave((-156,-176),(-162,-210),(-146,-232),(-108,-230),(-98,-204),(-110,-174)),PE,8,(8,8),(5,5));[risco(c,[(-126,y),(-102,y-1)],'#1f1726',4.5) for y in(-216,-202,-188)]
# cabeça
for sx in(-1,1):forma(c,suave((sx*84,-372),(sx*142,-404),(sx*152,-380),(sx*120,-340),(sx*84,-330)),PE,8,(5,6));forma(c,suave((sx*96,-366),(sx*134,-388),(sx*122,-358),(sx*98,-346)),'#8b5fc4',0,(0,0))
forma(c,suave((-100,-392),(-108,-340),(-84,-296),(0,-276),(84,-296),(108,-340),(100,-392),(0,-440)),PE,9,(18,12),(8,8),.32,.3)
for sx in(-1,1): # chifres
    forma(c,suave((sx*66,-430),(sx*104,-470),(sx*112,-528),(sx*132,-476),(sx*112,-416),t=.5),'#fff1c9',8,(9,6),(4,4))
    for k in(0,1,2):risco(c,[(sx*(84+k*9),-440-k*22),(sx*(118+k*3),-436-k*22)],(.45,.3,.35,.55),3.5)
# boné
forma(c,suave((-108,-396),(-104,-440),(-62,-478),(0,-488),(62,-478),(104,-440),(108,-396),(0,-384),t=.5),AZ,9,(18,10),(8,8),.4,.2);risco(c,[(0,-486),(-6,-440),(0,-392)],(.1,.08,.25,.5),3.5)
forma(c,suave((-116,-400),(-60,-412),(10,-412),(60,-404),(150,-396),(154,-382),(60,-372),(-50,-376),(-116,-384),t=.45),'#263f96',8,(4,8),(4,4))
forma(c,oval(-8,-442,27),'#ffd24a',6.5,(5,5),(3,3));txt(c,'Z',-8,-430,34,'#1f1726')
# rosto: olha de lado, para a porta
for x in(-44,30):
    forma(c,oval(x,-346,25,23),'#fffdf5',6.5,(4,4));c.set_source_rgba(*INK,1);c.new_path();oval(x-10,-343,9.5,11)(c);c.fill();c.set_source_rgba(1,1,1,1);c.new_path();oval(x-13,-347,3.2)(c);c.fill()
    c.save();c.new_path();oval(x,-346,25,23)(c);c.clip();c.set_source_rgba(*hx('#9d73d6'));c.rectangle(x-30,-376,60,24);c.fill();c.restore();risco(c,[(x-25,-352),(x+25,-353)],'#1f1726',6)
risco(c,[(-72,-368),(-22,-362)],'#4a2c1b',11);risco(c,[(8,-364),(58,-376)],'#4a2c1b',11)
forma(c,suave((-28,-318),(-20,-340),(0,-346),(18,-338),(24,-316),(0,-302)),'#c79bf5',7,(7,7),(4,4))
for sx in(-1,1):forma(c,suave((sx*30,-288),(sx*34,-306),(sx*44,-290)),'#fff6e0',4.5,(2,2))
forma(c,suave((0,-308),(28,-318),(66,-312),(96,-286),(108,-296),(98,-264),(62,-264),(24,-282),(0,-290),(-24,-282),(-62,-264),(-98,-264),(-108,-296),(-96,-286),(-66,-312),(-28,-318),t=.5),'#5a3420',8,(6,8),(4,4),.4,.3)
for sx in(-1,1):[risco(c,[(sx*(24+k*17),-305+k*2),(sx*(36+k*17),-289+k*5)],(.2,.1,.08,.6),3) for k in range(3)]
d=reto(s_);d=aplica_grao(aplica_grao(d,tec),gp**.5)
# luz quente vinda da porta (esquerda) e penumbra à direita
yy,xx=np.mgrid[0:LH*S,0:LW*S].astype(np.float32);k=np.clip((xx/S-90)/400,0,1)[:,:,None];d[:,:,:3]*=np.array([.9,1.04,1.16])*(1-k)+np.array([.86,.72,.76])*k
al=d[:,:,3]/255;m=np.float32([[1,0,9],[0,1,2]]);borda=np.clip(al-cv2.warpAffine(al,m,(al.shape[1],al.shape[0])),0,1);borda=cv2.GaussianBlur(borda,(0,0),1.6)
ext=cv2.GaussianBlur(al,(0,0),2)
rim=np.clip(borda*1.1,0,1)[:,:,None]*al[:,:,None];d[:,:,:3]=d[:,:,:3]*(1-rim)+np.array([90,190,255])*rim
salva(f'{O}/menu_zelador.png',np.clip(d,0,255))
# ================= frente
s_,c=tela(1280*S,420*S);c.scale(S,S);k='#1a1124'
def F(p,cor=k):c.new_path();p(c);c.set_source_rgba(*hx(cor));c.fill()
# placa de piso molhado
c.save();c.translate(548,338);c.rotate(-.05);forma(c,pol((-46,70),(-30,-86),(30,-86),(46,70)),'#ffd24a',7,(9,6),(5,5));c.save();txt(c,'PISO',0,-40,20,'#1f1726');txt(c,'LIMPO',0,-18,18.5,'#1f1726');c.restore();forma(c,oval(-2,16,9),'#1f1726',0,(0,0));risco(c,[(-2,26),(10,44)],'#1f1726',9,False);risco(c,[(10,44),(-8,58)],'#1f1726',8,False);risco(c,[(10,44),(26,54)],'#1f1726',8,False);risco(c,[(-2,28),(-20,36)],'#1f1726',7,False);risco(c,[(0,28),(18,20)],'#1f1726',7,False);c.restore()
c.save();c.translate(-520,74);c.scale(.82,.82);c.translate(0,0)
# balde e esfregão
risco(c,[(1190,300),(1238,60)],INK+(1,),22,False);risco(c,[(1190,300),(1238,60)],'#a87c48',12,False)
forma(c,pol((1128,268),(1244,268),(1228,372),(1144,372)),'#3f88ad',8,(14,6),(8,0));forma(c,oval(1186,268,58,14),'#bfe3ea',7,(0,0));forma(c,suave((1140,262),(1152,236),(1176,248),(1204,232),(1232,258),(1210,276),(1164,276)),'#e9e2d0',6,(6,6))
c.restore()
salva(f'{O}/menu_frente.png',aplica_grao(reto(s_),gp))
# ================= letreiro
s_,c=tela(560*S,300*S);c.scale(S,S)
for x in(110,450):
    for i in range(5):
        q=-6+i*19;forma(c,oval(x,q,6.5 if i%2 else 3.5,11),(0,0,0,0),0);c.new_path();oval(x,q,6 if i%2 else 3,11)(c);c.set_source_rgba(*INK,1);c.set_line_width(8);c.stroke();c.new_path();oval(x,q,6 if i%2 else 3,11)(c);c.set_source_rgba(*hx('#9aa3b2'));c.set_line_width(3.4);c.stroke()
for i,(y,x0,x1) in enumerate(((78,26,532),(140,18,540),(202,30,528))):
    forma(c,pol((x0,y+4),(x0+9,y),(x1-6,y+2),(x1,y+16),(x1-9,y+34),(x1+2,y+60),(x0+12,y+61),(x0-4,y+44),(x0+6,y+24)),['#9c5f38','#8f5533','#a3663d'][i],7,(0,9),(0,5))
for x,y in((44,96),(516,96),(44,246),(514,246)):forma(c,oval(x,y,6.5),'#aab3c2',4,(2,2))
d=aplica_grao(reto(s_),mad);s2,c=tela(560*S,300*S);c.scale(S,S);c.select_font_face('Titan One')
def let(s,x,y,t):
    c.set_font_size(t);L=t*.19;c.set_line_join(C.LINE_JOIN_ROUND)
    for dx,dy,k,l in((0,7,'#1f1726',L+3),(0,0,'#1f1726',L)):c.move_to(x+dx,y+dy);c.text_path(s);c.set_source_rgba(*hx(k));c.set_line_width(l);c.stroke()
    c.move_to(x,y);c.text_path(s);g=C.LinearGradient(0,y-t*.75,0,y+4);g.add_color_stop_rgba(0,*hx('#ffe08a'));g.add_color_stop_rgba(.5,*hx('#ff9a35'));g.add_color_stop_rgba(1,*hx('#f0601a'));c.set_source(g);c.fill()
    c.save();c.move_to(x,y);c.text_path(s);c.clip();c.move_to(x+2.5,y+3.5);c.text_path(s);c.restore();c.new_path()
let('O',58,134,66);let('Zelador',58,232,106)
txt(c,'gerência em férias',318,122,25,'#f3d9b4','Titan One')
b=reto(s2);al=b[:,:,3:]/255;d[:,:,:3]=d[:,:,:3]*(1-al)+b[:,:,:3]*al;d[:,:,3:]=np.maximum(d[:,:,3:],b[:,:,3:]);salva(f'{O}/menu_letreiro.png',d)
