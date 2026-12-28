from base import *
random.seed(7);rng=np.random.default_rng(7);S=2;W,H=1200*S,700*S
X0,Y0,X1,Y1=50*S,120*S,1150*S,660*S
alt=np.zeros((H,W),np.float32) # altura para o mapa de normais
img=np.zeros((H,W,3),np.float32)
bgr=lambda s:np.array([int(s[i:i+2],16) for i in(5,3,1)],np.float32)
# --- piso
TW,TH=58*S,60*S
gp=grao('concrete_floor_worn_001_diff_1k.jpg',.55,30,1.6);gm=grao('floor_tiles_06_diff_1k.jpg',.5,60,2.5);gm2=cv2.GaussianBlur(cv2.cvtColor(tex('concrete_wall_003_diff_1k.jpg'),cv2.COLOR_BGR2GRAY).astype(np.float32),(0,0),14);gm2=1+(gm2-gm2.mean())/gm2.std()*.035
A,B=bgr('#4f8a7c'),bgr('#63a08e')
img[:]=bgr('#1d1626')
yy,xx=np.mgrid[0:TH,0:TW]
def bisel(w,h,b):
    y,x=np.mgrid[0:h,0:w];d=np.minimum(np.minimum(x,w-1-x),np.minimum(y,h-1-y)).astype(np.float32);return np.clip(d/b,0,1)
for j in range(9):
    for i in range(19):
        x,y=X0+i*TW,Y0+j*TH;w,h=min(TW,X1-x),min(TH,Y1-y);g=4
        cor=(A if (i+j)%2 else B)*(1+rng.normal(0,.045))+rng.normal(0,2.2,3)
        ox,oy=rng.integers(0,900,2);G=np.tile(gp,(2,2))[oy:oy+h,ox:ox+w]*np.tile(gm2,(2,2))[oy:oy+h,ox:ox+w]
        t=cor[None,None]*G[:,:,None]
        # canto lascado
        m=np.zeros((h,w),np.float32);r=9;cv2.rectangle(m,(g//2+r,g//2),(w-g//2-r,h-g//2),1,-1);cv2.rectangle(m,(g//2,g//2+r),(w-g//2,h-g//2-r),1,-1)
        for cx,cy in((r+2,r+2),(w-r-2,r+2),(r+2,h-r-2),(w-r-2,h-r-2)):cv2.circle(m,(cx,cy),r,1,-1)
        if rng.random()<.13:
            k=rng.integers(16,34);c0=[(0,0),(w,0),(0,h),(w,h)][rng.integers(4)];cv2.fillPoly(m,[np.array([(c0[0],c0[1]),(c0[0]+(k if c0[0]==0 else -k),c0[1]),(c0[0]+(k//3 if c0[0]==0 else -k//3),c0[1]+(k//2 if c0[1]==0 else -k//2)),(c0[0],c0[1]+(k if c0[1]==0 else -k))],np.int32)],0)
        # luz nas bordas de cima e esquerda, sombra nas outras
        yy,xx=np.mgrid[0:h,0:w];t=t*(1+.16*np.clip(1-(yy-g)/7,0,1)+.09*np.clip(1-(xx-g)/7,0,1)-.2*np.clip(1-(h-g-yy)/9,0,1)-.13*np.clip(1-(w-g-xx)/8,0,1))[:,:,None]
        m=cv2.GaussianBlur(m,(0,0),.9)[:,:,None];sub=img[y:y+h,x:x+w];sub[:]=bgr('#27343a')*(1-m)+t*m
        alt[y:y+h,x:x+w]=m[:,:,0]*(6*bisel(w,h,12))+(G-1)*10+rng.normal(0,.6)
# rachaduras
def racha(x,y,n,a):
    p=[(x,y)]
    for _ in range(n):a+=rng.normal(0,.5);x+=math.cos(a)*rng.uniform(10,26);y+=math.sin(a)*rng.uniform(10,26);p.append((x,y))
    q=np.array(p,np.int32);cv2.polylines(img,[q+2],False,(150,178,160),2,cv2.LINE_AA);cv2.polylines(img,[q],False,(44,52,38),3,cv2.LINE_AA);cv2.polylines(alt,[q],False,-6.,4)
    if n>4 and rng.random()<.8:racha(*p[n//2],n//2,a+rng.choice([-1,1])*.9)
for _ in range(7):racha(rng.uniform(X0+80,X1-80),rng.uniform(Y0+120,Y1-60),int(rng.integers(4,9)),rng.uniform(0,6.3))
# musgo nos cantos e manchas de umidade
def mancha(cx,cy,tam,cor,k,nome,rot=0):
    s=tex(nome,256)[:,:,3].astype(np.float32)/255;M=cv2.getRotationMatrix2D((128,128),rot,tam/256);M[:,2]+=np.array([cx-128,cy-128]);z=cv2.warpAffine(s,M,(W,H))
    z=cv2.GaussianBlur(z,(0,0),max(1.,tam/60))*k;z[:Y0]=0;img[:]=img*(1-z[:,:,None])+cor*z[:,:,None]
for _ in range(16):
    lado=rng.integers(3);x,y=(rng.uniform(X0,X1),Y0+rng.uniform(0,30)) if lado==0 else (X0+rng.uniform(0,26),rng.uniform(Y0,Y1)) if lado==1 else (X1-rng.uniform(0,26),rng.uniform(Y0,Y1))
    mancha(x,y,rng.uniform(60,190),bgr('#3f6b3a'),.55,f'splat-{rng.integers(0,36):02d}.png',rng.uniform(0,360))
for _ in range(9):mancha(rng.uniform(X0,X1),rng.uniform(Y0+80,Y1),rng.uniform(160,420),bgr('#2f4f52'),.20,f'splat-{rng.integers(0,24):02d}.png',rng.uniform(0,360))
for _ in range(5):mancha(rng.uniform(X0+100,X1-100),rng.uniform(Y0+160,Y1-60),rng.uniform(90,170),bgr('#241c26'),.28,f'scorch-0{rng.integers(1,4)}.png',rng.uniform(0,360))
# --- moldura de pedra (topo das paredes) e parede do fundo
ped=grao('stone_brick_wall_001_diff_1k.jpg',.7,80,1.4)
masc=np.ones((H,W),bool);masc[Y0:Y1,X0:X1]=False
P=bgr('#40314f')[None,None]*np.tile(gp,(2,3))[:H,:W,None]*np.tile(gm2,(2,3))[:H,:W,None]
img[masc]=P[masc]
def bloco(x,y,w,h,cor,ag=1.,r=7):
    x,y,w,h=map(int,(x,y,w,h));xa,ya,xb,yb=max(x,0),max(y,0),min(x+w,W),min(y+h,H)
    if xb-xa<4 or yb-ya<4:return
    ox,oy=rng.integers(0,500,2);t=np.tile(gp,(3,3))[oy:oy+h,ox:ox+w]*np.tile(ped,(3,3))[oy:oy+h,ox:ox+w]**.6
    yy,xx=np.mgrid[0:h,0:w];t=t*(1+.24*np.clip(1-yy/8,0,1)+.1*np.clip(1-xx/7,0,1)-.3*np.clip(1-(h-1-yy)/10,0,1)-.16*np.clip(1-(w-1-xx)/8,0,1))
    m=np.zeros((h,w),np.float32);cv2.rectangle(m,(3+r,3),(w-4-r,h-4),1,-1);cv2.rectangle(m,(3,3+r),(w-4,h-4-r),1,-1)
    for cx,cy in((r+3,r+3),(w-r-4,r+3),(r+3,h-r-4),(w-r-4,h-r-4)):cv2.circle(m,(cx,cy),r,1,-1)
    m=cv2.GaussianBlur(m,(0,0),.9)[:,:,None];t=(cor*ag)[None,None]*t[:,:,None];a,b,c0,d=ya-y,yb-y,xa-x,xb-x
    img[ya:yb,xa:xb]=img[ya:yb,xa:xb]*(1-m[a:b,c0:d])+t[a:b,c0:d]*m[a:b,c0:d];alt[ya:yb,xa:xb]=(m[:,:,0]*7*bisel(w,h,10)+(t.mean(2)/max(1,cor.mean())-1)*6)[a:b,c0:d]
# topo lateral: blocos escuros
for lado in(0,1):
    y=0
    while y<H:
        h=rng.integers(64,120);x=0 if lado==0 else X1+6;bloco(x-10 if lado==0 else x,y,X0+4 if lado==0 else W-X1+10,h,bgr('#4b3a5e'),rng.uniform(.85,1.1));y+=h
x=0
while x<W:
    w=rng.integers(90,170);bloco(x,Y1+6,w,H-Y1+20,bgr('#4b3a5e'),rng.uniform(.85,1.1));x+=w
x=0
while x<W:
    w=rng.integers(90,170);bloco(x,-14,w,28*S+14,bgr('#4b3a5e'),rng.uniform(.8,1.05));x+=w
# face da parede
img[28*S:Y0,X0:X1]=bgr('#2b1f38');f=0;y=28*S
for h in(46,44,46,48):
    x=X0-(f%2)*50
    while x<X1:
        w=int(rng.integers(80,140));xa=max(x,X0);wb=min(x+w,X1)-xa
        if wb>12:bloco(xa,y,wb,h,bgr('#8a6494') if rng.random()>.12 else bgr('#76577f'),rng.uniform(.86,1.1),6)
        x+=w
    y+=h;f+=1
# rodapé escuro e sombra da parede no chão
g=np.ones((H,W),np.float32)
yy=np.arange(H)[:,None].astype(np.float32);xx=np.arange(W)[None].astype(np.float32)
dentro=~masc
s=.5*np.exp(-np.clip(yy-Y0,0,None)/26)+.2*np.exp(-np.clip(yy-Y0,0,None)/110)
s=s+.34*np.exp(-np.clip(xx-X0,0,None)/28)+.34*np.exp(-np.clip(X1-xx,0,None)/28)+.22*np.exp(-np.clip(Y1-yy,0,None)/22)
g=np.where(dentro,np.clip(1-s,.3,1),1)
fp=np.zeros((H,W),bool);fp[28*S:Y0,X0:X1]=True
g=np.where(fp,np.clip(1-.42*np.exp(-(yy-28*S)/20)-.25*np.exp(-(Y0-yy)/34),.4,1),g);img*=g[:,:,None]
for a,b in(((X0,28*S),(X1,28*S)),((X0,Y0),(X1,Y0)),((X0,28*S),(X0,Y1)),((X1,28*S),(X1,Y1)),((X0,Y1),(X1,Y1))):cv2.line(img,a,b,tuple(int(v*255) for v in INK[::-1]),10,cv2.LINE_AA)
# --- decoração desenhada
s_,c=tela(W,H);c.scale(S,S);ma=grao('weathered_brown_planks_diff_1k.jpg',.9,30,1.2)
# vigas
for x in(150,430,770,1050):
    forma(c,ret(x-9,24,18,98,2),'#7a4c33',3,(4,2),(3,0));forma(c,ret(x-14,20,28,12,2),'#8d5a3b',3,(3,3));forma(c,ret(x-13,108,26,14,2),'#6b4230',3,(3,3))
# placas esmaltadas
def placa(x,y,w,a,b,rot=0):
    c.save();c.translate(x+w/2,y);c.rotate(rot);forma(c,ret(-w/2,0,w,50,6),'#efe9da',3,(3,3));c.set_source_rgba(*hx('#d92b3a'));c.set_line_width(2);c.new_path();ret(-w/2+5,5,w-10,40,3)(c);c.stroke()
    for sx in(-1,1):forma(c,oval(sx*(w/2-9),9,2.6),'#8d97a5',1.2,(1,1))
    txt(c,a,0,24,14,'#1f1726');txt(c,b,0,39,11.5,'#5a4660','Rubik Light');c.restore()
placa(258,50,150,'Proibido heróis','sujeito a martelada',-.015);placa(804,49,166,'0 dias sem invasão','recorde: 0',.012)
# quadro do chefe
forma(c,ret(456,42,56,62,3),'#b98a3a',3,(4,4),(2,2));forma(c,ret(463,49,42,48,1),'#3a2440',2.5,(0,0));forma(c,suave((470,97),(472,80),(484,74),(496,80),(499,97)),'#1f1726',0,(0,0));forma(c,oval(484,68,9,10),'#7f3650',2,(3,3));forma(c,pol((476,63),(468,51),(481,59)),'#efe9da',1.5,(1,1));forma(c,pol((492,63),(500,51),(487,59)),'#efe9da',1.5,(1,1));c.set_source_rgba(*hx('#ffd24a'));[ (c.arc(q,68,1.8,0,7),c.fill()) for q in(480,488)]
# relógio de ponto
forma(c,ret(692,46,44,60,4),'#5c7a8c',3,(4,4),(2,2));forma(c,oval(714,64,13),'#efe9da',2.5,(2,2));risco(c,[(714,64),(714,56)],'#1f1726',2,False);risco(c,[(714,64),(720,67)],'#1f1726',2,False);forma(c,ret(701,83,26,5,1),'#1f1726',0,(0,0));forma(c,ret(704,78,16,9,1),'#efe9da',1.5,(1,1));
# quadro de chaves
forma(c,ret(84,50,48,46,3),'#9a5b33',3,(3,3),(2,2))
for i in range(6):
    kx,ky=93+i%3*15,58+i//3*19;risco(c,[(kx,ky),(kx,ky+4)],'#1f1726',1.6,False)
    if i!=4:
        for cc,l in(('#1f1726',4),('#ffd24a',1.9)):
            c.set_source_rgba(*hx(cc));c.set_line_width(l);c.new_path();c.arc(kx,ky+6,2.6,0,7);c.stroke();risco(c,[(kx,ky+9),(kx,ky+15),(kx+3,ky+15)],cc,l,False)
# cano
risco(c,[(1010,28),(1010,70),(1010,122)],'#1f1726',13,False);risco(c,[(1010,28),(1010,122)],'#5f8f7b',8,False);risco(c,[(1008,28),(1008,122)],'#8fc0a8',2,False);forma(c,ret(1001,76,18,8,2),'#4d7766',2.5,(2,2))
# capacho
forma(c,ret(528,136,144,40,5),'#8a3b4a',3,(3,4));c.set_source_rgba(*hx('#c96a72'));c.set_line_width(2);c.new_path();ret(534,142,132,28,3)(c);c.stroke();txt(c,'VOLTE NUNCA',600,162,17,'#f3d9c4')
for i in range(24):risco(c,[(531+i*6,177),(531+i*6,181)],'#6b2b3a',2,False)
# balde, esfregão, planta, caixotes nos cantos
def sombra(x,y,rx,ry=None):
    c.save();c.set_source_rgba(.08,.05,.12,.45);c.new_path();oval(x,y,rx,ry or rx*.38)(c);c.fill();c.restore()
sombra(148,152,34);risco(c,[(142,140),(174,44)],'#1f1726',9,False);risco(c,[(142,140),(174,44)],'#c99a5b',5,False)
forma(c,pol((116,116),(170,116),(163,152),(123,152)),'#4d9fc4',3.5,(7,3),(4,0));forma(c,oval(143,116,27,7),'#bfe3ea',3,(0,0));forma(c,suave((122,113),(130,104),(143,109),(156,103),(165,113),(150,119),(134,119)),'#e9e2d0',2.5,(3,3));c.new_path();c.arc(143,120,24,.35,2.8);c.set_source_rgba(*hx('#8d97a5'));c.set_line_width(2.5);c.stroke()
sombra(1088,154,36);risco(c,[(1086,124),(1076,104),(1082,86),(1094,74)],'#1f1726',13);risco(c,[(1086,124),(1076,104),(1082,86),(1094,74)],'#4b8a42',8)
for sx in(-1,1):forma(c,suave((1084,112),(1084+sx*20,98),(1084+sx*34,108),(1084+sx*18,116)),'#5fa152',2.5,(3,3))
forma(c,lambda k:(k.move_to(1096,66),k.arc(1096,66,23,.55,5.55),k.close_path()),'#d8476a',3.5,(6,5),(3,3))
for a in(.7,.95,1.2):pass
for i in range(4):
    for sg in(-1,1):
        x=1101+i*5;y=66+sg*(3+i*4.1);forma(c,pol((x,y),(x+5,y+sg*3.4),(x+3.5,y-sg*3)),'#fff6e0',1.1,(0,0))
forma(c,oval(1090,56,3.4),'#fff6e0',1.6,(0,0));c.set_source_rgba(*INK,1);c.arc(1091,56,1.5,0,7);c.fill()
forma(c,pol((1060,122),(1114,122),(1106,156),(1068,156)),'#b9512f',3.5,(7,3),(4,0));forma(c,ret(1056,116,62,11,3),'#cc6238',3.5,(3,3),(2,2))
def caixote(x,y,t):
    sombra(x+t/2,y+t+2,t*.62,t*.2);forma(c,ret(x,y,t,t,3),'#9a6238',3.5,(6,6),(3,3));
    for q in(.33,.66):risco(c,[(x+4,y+t*q),(x+t-4,y+t*q)],(.2,.1,.15,.6),2,False)
    risco(c,[(x+6,y+t-6),(x+t-6,y+6)],'#1f1726',9,False);risco(c,[(x+6,y+t-6),(x+t-6,y+6)],'#b57a48',5.5,False)
caixote(5,604,38);caixote(10,570,28);c.save();c.translate(1174,648);c.scale(.82,.82);c.translate(-1126,-648);sombra(1126,646,24)
forma(c,suave((1106,642),(1103,622),(1108,602),(1127,598),(1144,602),(1148,622),(1145,642),(1126,647)),'#9a6238',3.5,(8,4),(4,0))
for y in(609,633):risco(c,[(1105,y),(1126,y+4),(1147,y)],'#1f1726',7);risco(c,[(1105,y),(1126,y+4),(1147,y)],'#8d97a5',3.5)
forma(c,oval(1127,600,17,5),'#7a4c2c',3,(0,2));c.restore()
d=reto(s_);al=d[:,:,3:]/255;d=aplica_grao(d,cv2.resize(ma,(700,700)));img=img*(1-al)+d[:,:,:3]*al
alt=np.where(al[:,:,0]>.5,8+d[:,:,:3].mean(2)/255*3,alt)
# vão da porta: escuro com luz lá no fundo
s_,c=tela(W,H);c.scale(S,S);arco=lambda e:(lambda k:(k.move_to(600-62+e,121),k.line_to(600-62+e,88),k.curve_to(600-62+e,50+e,600-34,32+e,600,32+e),k.curve_to(600+34,32+e,600+62-e,50+e,600+62-e,88),k.line_to(600+62-e,121),k.close_path()))
forma(c,arco(-13),'#a98a9c',4,(5,5),(3,3))
for a in np.linspace(math.pi*1.03,math.pi*1.97,9):risco(c,[(600+math.cos(a)*60,86+math.sin(a)*50),(600+math.cos(a)*76,86+math.sin(a)*66)],'#1f1726',2.5,False)
for y in(92,106):[risco(c,[(600+sx*62,y),(600+sx*75,y)],'#1f1726',2.5,False) for sx in(-1,1)]
g_=C.LinearGradient(0,32,0,121);g_.add_color_stop_rgba(0,*hx('#120b1a'));g_.add_color_stop_rgba(.55,*hx('#3a1f3c'));g_.add_color_stop_rgba(1,*hx('#e0803a'));c.new_path();arco(0)(c);c.set_source(g_);c.fill_preserve();c.set_source_rgba(*INK,1);c.set_line_width(5);c.stroke()
d=reto(s_);al=d[:,:,3:]/255;d=aplica_grao(d,gp);img=img*(1-al)+d[:,:,:3]*al
O=os.environ.get('SAIDA','saida')
salva(f'{O}/sala.webp',img,93)
al2=cv2.GaussianBlur(cv2.resize(alt,(W//2,H//2),interpolation=cv2.INTER_AREA),(0,0),.8);dx=cv2.Sobel(al2,cv2.CV_32F,1,0,ksize=3)/8;dy=cv2.Sobel(al2,cv2.CV_32F,0,1,ksize=3)/8
n=np.dstack([-dx*.55,dy*.55,np.ones_like(dx)]);n/=np.linalg.norm(n,axis=2,keepdims=True);n=(n*.5+.5)*255;salva(f'{O}/sala_normal.png',n[:,:,::-1])
# folhas da porta
for lado in(0,1):
    s_,c=tela(62*4,90*4);c.scale(4,4);c.translate(-538 if lado==0 else -600,-32)
    c.new_path();arco(1)(c);c.clip();c.new_path();ret(538+62*lado,30,62,94)(c);c.clip()
    c.set_source_rgba(*hx('#8a5232'));c.paint()
    for i in range(5):
        x=538+62*lado+i*12.4;c.set_source_rgba(*hx('#a3663f' if i%2 else '#935936'));c.rectangle(x,30,11,94);c.fill();risco(c,[(x,30),(x,124)],(.12,.07,.12,.9),1.8,False);risco(c,[(x+1.8,30),(x+1.8,124)],(1,.85,.6,.25),1.2,False)
    for y in(62,104):forma(c,ret(536+62*lado,y,66,9,1),'#59606e',2,(0,2.5),(0,2));[forma(c,oval(546+62*lado+k*15,y+4.5,2),'#a9b2c2',1,(1,1)) for k in range(4)]
    c.new_path();c.arc(592 if lado==0 else 608,86,5,0,7);c.set_source_rgba(*INK,1);c.set_line_width(5);c.stroke();c.arc(592 if lado==0 else 608,86,5,0,7);c.set_source_rgba(*hx('#ffd24a'));c.set_line_width(2.3);c.stroke()
    c.new_path();arco(1)(c);c.set_source_rgba(*INK,1);c.set_line_width(7);c.stroke();risco(c,[(600,30),(600,124)],'#1f1726',3.4,False)
    d=aplica_grao(reto(s_),cv2.resize(ma,(512,512)));salva(f'{O}/porta_{"esq" if lado==0 else "dir"}.png',cv2.resize(d,(124,180),interpolation=cv2.INTER_AREA))
