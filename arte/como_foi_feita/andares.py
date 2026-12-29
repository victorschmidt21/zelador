"""Pinta os quatro andares: piso, topo e face das paredes (que se repetem sem
emenda), manchas de chão, enfeites de parede, a moldura da porta e o capacho."""
from base import *
O=os.environ.get('SAIDA','saida')+'/andares';S=2
bgr=lambda s:np.array([int(s[i:i+2],16) for i in(5,3,1)],np.float32)
gp=grao('concrete_floor_worn_001_diff_1k.jpg',.55,30,1.6,1280);ped=grao('stone_brick_wall_001_diff_1k.jpg',.7,80,1.4,1280);mad=grao('weathered_brown_planks_diff_1k.jpg',.9,30,1.2,1280);maa=grao('weathered_brown_planks_diff_1k.jpg',.9,30,1.2)
gm2=cv2.GaussianBlur(np.pad(cv2.cvtColor(tex('concrete_wall_003_diff_1k.jpg',1280),cv2.COLOR_BGR2GRAY).astype(np.float32),64,mode='wrap'),(0,0),14)[64:-64,64:-64];gm2=1+(gm2-gm2.mean())/gm2.std()*.035
def normal(alt,f=.55):
    a=np.pad(alt,16,mode='wrap');a=cv2.GaussianBlur(a,(0,0),1.4);dx=cv2.Sobel(a,cv2.CV_32F,1,0,ksize=3)/8;dy=cv2.Sobel(a,cv2.CV_32F,0,1,ksize=3)/8
    n=np.dstack([-dx*f,dy*f,np.ones_like(dx)])[16:-16,16:-16];n/=np.linalg.norm(n,axis=2,keepdims=True);n=(n*.5+.5)*255;return cv2.resize(n[:,:,::-1],None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA)
class Tela:
    def __init__(t,w,h,fundo):t.w,t.h=w,h;t.img=np.zeros((h,w,3),np.float32);t.img[:]=bgr(fundo);t.alt=np.zeros((h,w),np.float32)
    def bloco(t,x,y,w,h,cor,rng,r=8,g=gp,vao=2,luz_=.16,lasca=.0,rel=6):
        """pedra, azulejo ou tábua; dá a volta nas bordas para repetir sem emenda"""
        x,y,w,h=map(int,(x,y,w,h));ox,oy=rng.integers(0,1280,2);G=np.roll(g,(-oy,-ox),(0,1))[:h,:w]
        if G.shape!=(h,w):G=np.tile(g,(2,2))[:h,:w]
        yy,xx=np.mgrid[0:h,0:w];k=G*(1+luz_*np.clip(1-(yy-vao)/7,0,1)+luz_*.55*np.clip(1-(xx-vao)/7,0,1)-luz_*1.25*np.clip(1-(h-vao-yy)/9,0,1)-luz_*.8*np.clip(1-(w-vao-xx)/8,0,1))
        m=np.zeros((h,w),np.float32);v=vao;cv2.rectangle(m,(v+r,v),(w-1-v-r,h-1-v),1,-1);cv2.rectangle(m,(v,v+r),(w-1-v,h-1-v-r),1,-1)
        for cx,cy in((r+v,r+v),(w-1-r-v,r+v),(r+v,h-1-r-v),(w-1-r-v,h-1-r-v)):cv2.circle(m,(cx,cy),r,1,-1)
        if rng.random()<lasca:
            q=rng.integers(14,30);c0=[(0,0),(w,0),(0,h),(w,h)][rng.integers(4)];s=(1 if c0[0]==0 else -1,1 if c0[1]==0 else -1);cv2.fillPoly(m,[np.array([c0,(c0[0]+s[0]*q,c0[1]),(c0[0]+s[0]*q//3,c0[1]+s[1]*q//2),(c0[0],c0[1]+s[1]*q)],np.int32)],0)
        m=cv2.GaussianBlur(m,(0,0),.9);d=np.minimum(np.minimum(xx,w-1-xx),np.minimum(yy,h-1-yy)).astype(np.float32)
        ys=(np.arange(y,y+h))%t.h;xs=(np.arange(x,x+w))%t.w;ix=np.ix_(ys,xs);M=m[:,:,None]
        t.img[ix]=t.img[ix]*(1-M)+(cor[None,None]*k[:,:,None])*M;t.alt[ix]=t.alt[ix]*(1-m)+(rel*np.clip(d/12,0,1)+(G-1)*10)*m
    def salva(t,nome,q=90):t.img*=np.tile(gm2,(2,2))[:t.h,:t.w,None];salva(f'{O}/{nome}.webp',t.img,q);salva(f'{O}/{nome}_relevo.png',normal(t.alt))
def pinta(nome,f,seed):f(np.random.default_rng(seed),nome)
var=lambda c,rng,a=.05,b=2.:c*(1+rng.normal(0,a))+rng.normal(0,b,3)
# ================= pisos
def piso_masmorra(rng,n):
    t=Tela(1280,1280,'#27343a');A,B=bgr('#4f8a7c'),bgr('#5f9a8a')
    for j in range(10):
        for i in range(10):t.bloco(i*128,j*128,128,128,var(A if (i+j)%2 else B,rng),rng,9,lasca=.14)
    t.salva(n+'/piso')
def piso_cozinha(rng,n):
    t=Tela(1280,1280,'#3a2620');A,B=bgr('#8f6b63'),bgr('#bb9a84')
    for j in range(16):
        for i in range(16):t.bloco(i*80,j*80,80,80,var(A if (i+j)%2 else B,rng,.035,1.4),rng,6,luz_=.14,lasca=.05,rel=4)
    t.salva(n+'/piso')
def piso_arquivo(rng,n):
    t=Tela(1280,1280,'#241c1c');C_=[bgr('#7d6a4a'),bgr('#8a7450'),bgr('#6f5f45')]
    for j in range(20):
        x=int(rng.integers(0,300));ini=x;y=j*64
        while x<ini+1280:
            w=int(rng.integers(240,420))
            if ini+1280-x-w<160:w=ini+1280-x
            t.bloco(x,y,w,64,var(C_[rng.integers(3)],rng,.05,1.6),rng,3,g=mad,luz_=.13,rel=4);x+=w
    t.salva(n+'/piso')
def piso_salao(rng,n):
    t=Tela(1280,1280,'#8a6a3a');A,B=bgr('#5d4a86'),bgr('#7461a0')
    for j in range(4):
        for i in range(4):
            t.bloco(i*320,j*320,320,320,var(A,rng,.03,1.4),rng,2,vao=4,luz_=.1,rel=3);c=(i*320+160,j*320+160);k=112
            m=np.zeros((1280,1280),np.float32);P=np.array([(c[0],c[1]-k),(c[0]+k,c[1]),(c[0],c[1]+k),(c[0]-k,c[1])],np.int32);cv2.fillPoly(m,[P],1,cv2.LINE_AA);M=m[:,:,None];t.img=t.img*(1-M)+(var(B,rng,.03,1.2)*np.roll(gp,(i*77,j*91),(0,1))[:,:,None])*M
            cv2.polylines(t.img,[P],True,(74,138,190),6,cv2.LINE_AA);cv2.polylines(t.alt,[P],True,-2.,5);cv2.circle(t.img,c,20,(84,150,200),-1,cv2.LINE_AA);cv2.circle(t.img,c,13,(70,52,92),-1,cv2.LINE_AA)
    # veios de mármore
    for _ in range(26):
        x,y=rng.uniform(80,1200,2);a=rng.uniform(0,6.3);p=[(x,y)]
        for _ in range(9):a+=rng.normal(0,.45);x+=math.cos(a)*22;y+=math.sin(a)*22;p.append((x,y))
        o=t.img.copy();cv2.polylines(o,[np.array(p,np.int32)],False,(200,170,180),2,cv2.LINE_AA);t.img=t.img*.72+o*.28
    t.salva(n+'/piso')
# ================= topo das paredes: escuro, para o piso aparecer
def topo(cor,modo):
    def f(rng,n):
        t=Tela(640,640,'#1a1222');c=bgr(cor);y=0
        while y<640:
            h=[108,96,120,100,116,100][(y//90)%6] if modo!='tabua' else 80
            h=min(h,640-y) if 640-y-h>40 else 640-y;x=ini=int(rng.integers(0,120))
            while x<ini+640:
                w=int(rng.integers(120,210));w=ini+640-x if ini+640-x-w<90 else w;t.bloco(x,y,w,h,var(c,rng,.06,1.5),rng,9 if modo!='tabua' else 4,luz_=.18);x+=w
            y+=h
        t.img*=.92;salva(f'{O}/{n}/topo.webp',t.img*np.tile(gm2,(1,1))[:640,:640,None],90)
    return f
# ================= faces, 640 x 92 unidades; rodapé embaixo
def face_masmorra(rng,n):
    t=Tela(1280,184,'#2b1f38');y=0
    for j,h in enumerate((46,44,46,48)):
        x=ini=(j%2)*50
        while x<ini+1280:
            w=int(rng.integers(80,140));w=ini+1280-x if ini+1280-x-w<60 else w;t.bloco(x,y,w,h,var(bgr('#8a6494') if rng.random()>.12 else bgr('#76577f'),rng,.06),rng,6);x+=w
        y+=h
    fim(t,n)
def fim(t,n):
    yy=np.arange(184)[:,None].astype(np.float32);g=np.clip(1-.25*np.exp(-(184-yy)/34)-.3*np.exp(-yy/18),.4,1);t.img*=g[:,:,None];t.salva(n+'/face')
def face_cozinha(rng,n):
    t=Tela(1280,184,'#4a3630')
    for j in range(2):
        for i in range(16):t.bloco(i*80-(j%2)*40,j*40,80,40,var(bgr('#a8604a'),rng,.07),rng,5)
    for i in range(32):
        for j in range(2):t.bloco(i*40,92+j*40,40,40,var(bgr('#e4dcc8') if (i+j)%4 else bgr('#6fa3a0'),rng,.03,1.4),rng,4,luz_=.12,rel=3)
    t.bloco(0,80,1280,13,bgr('#7a4a34'),rng,3,g=mad,vao=0);t.bloco(0,172,1280,12,bgr('#6b4034'),rng,2,g=mad,vao=0);fim(t,n)
def face_arquivo(rng,n):
    t=Tela(1280,184,'#1f2a24')
    for i in range(16):t.bloco(i*80,0,80,96,var(bgr('#5f8468'),rng,.03,1.),rng,2,g=gp,vao=0,luz_=.05,rel=1)
    for i in range(8):
        cv2.rectangle(t.img,(i*160+38,0),(i*160+42,94),tuple(float(v) for v in bgr('#7aa080')),-1);cv2.rectangle(t.img,(i*160+118,0),(i*160+122,94),tuple(float(v) for v in bgr('#7aa080')),-1)
    for i in range(16):t.bloco(i*80,100,80,74,var(bgr('#7a5236'),rng,.05,1.4),rng,4,g=mad);t.bloco(i*80+12,112,56,50,var(bgr('#8d6241'),rng,.04,1.),rng,3,g=mad)
    t.bloco(0,92,1280,14,bgr('#9a6d45'),rng,3,g=mad,vao=0);t.bloco(0,170,1280,14,bgr('#5f3f2c'),rng,2,g=mad,vao=0);fim(t,n)
def face_salao(rng,n):
    t=Tela(1280,184,'#3a1a30')
    for i in range(8):
        t.bloco(i*160,0,160,184,var(bgr('#8a3550'),rng,.03,1.),rng,2,g=gp,vao=0,luz_=.06,rel=1)
        for k in range(3):cv2.ellipse(t.img,(i*160+80,40+k*52),(15,21),0,0,360,tuple(float(v) for v in bgr('#a14a62')),3,cv2.LINE_AA)
        t.bloco(i*160-15,0,30,184,var(bgr('#c9973f'),rng,.03,1.),rng,4,luz_=.3);t.bloco(i*160-7,8,5,168,bgr('#efd08a'),rng,1,vao=0)
    t.bloco(0,0,1280,14,bgr('#d6a64a'),rng,3,vao=0,luz_=.3);t.bloco(0,158,1280,26,bgr('#5a3a78'),rng,3,vao=0);t.bloco(0,152,1280,9,bgr('#d6a64a'),rng,2,vao=0,luz_=.3);fim(t,n)
# ================= manchas do chão (120 unidades)
def marca(nome,f,g=gp):
    s_,c=tela(240,240);c.scale(2,2);f(c);salva(f'{O}/{nome}.png',aplica_grao(reto(s_),g))
def respingo(cor,a,sp,rot=0):
    s=tex(f'splat-{sp:02d}.png',240)[:,:,3].astype(np.float32)/255;s=cv2.GaussianBlur(s,(0,0),1.5)*a*255;return np.dstack([np.full_like(s,v) for v in bgr(cor)]+[s])
def racha(rng):
    def f(c):
        def r(x,y,n,a,w):
            p=[(x,y)]
            for _ in range(n):a+=rng.normal(0,.5);x+=math.cos(a)*rng.uniform(6,13);y+=math.sin(a)*rng.uniform(6,13);p.append((x,y))
            risco(c,[(q[0]+1,q[1]+1) for q in p],(1,1,1,.22),w,False);risco(c,p,(.1,.08,.14,.75),w,False)
            if n>4:r(*p[n//2],n//2,a+rng.choice([-1,1])*.9,w*.7)
        r(30,40,9,.7,2.2);r(70,30,6,1.6,1.8)
    return f
def folhas(rng,cor='#f3ead4',k=4):
    def f(c):
        for _ in range(k):
            c.save();c.translate(rng.uniform(28,92),rng.uniform(28,92));c.rotate(rng.uniform(0,6.3));forma(c,ret(-13,-17,26,34,1),cor,2.4,(2,2),None,.2);[risco(c,[(-8,y),(8 if y<8 else 1,y)],(.3,.25,.35,.55),1.4,False) for y in(-10,-4,2,8)];c.restore()
    return f
def tapete(c1,c2):
    def f(c):
        forma(c,oval(60,60,52,38),c1,3,(0,4));c.set_line_width(3);c.new_path();oval(60,60,44,31)(c);c.set_source_rgba(*hx(c2));c.stroke();forma(c,oval(60,60,26,17),som(hx(c1),.25),0,(0,0))
    return f
def restos(rng,cores):
    def f(c):
        for _ in range(9):
            x,y=rng.uniform(20,100,2);forma(c,oval(x,y,rng.uniform(2.5,6),rng.uniform(2,4),rng.uniform(0,3)),cores[rng.integers(len(cores))],1.8,(1,1))
    return f
def petalas(rng):
    def f(c):
        for _ in range(12):
            x,y=rng.uniform(15,105,2);forma(c,oval(x,y,5.4,3,rng.uniform(0,3)),'#d8476a' if rng.random()<.7 else '#f2a0b4',1.6,(1,1))
    return f
# ================= enfeites de parede (80 unidades)
def enf(nome,f,g=gp):
    s_,c=tela(160,160);c.scale(2,2);f(c);salva(f'{O}/{nome}.png',aplica_grao(reto(s_),g))
def placa(a,b):
    def f(c):
        c.save();c.translate(40,14);forma(c,ret(-37,0,74,44,5),'#efe9da',3,(3,3));c.set_source_rgba(*hx('#d92b3a'));c.set_line_width(2);c.new_path();ret(-32,5,64,34,3)(c);c.stroke();txt(c,a,0,21,10.5,'#1f1726');txt(c,b,0,33,8.6,'#5a4660','Rubik Light');c.restore()
    return f
def corrente(c):
    for x in(24,56):
        for k in range(5):forma(c,oval(x,8+k*11,4,6.5),'#7a8494',2.6,(1,1));c.new_path();oval(x,8+k*11,1.6,3.6)(c);c.set_source_rgba(*INK,1);c.fill()
        forma(c,oval(x,64,8,7),'#59606e',3,(2,2));c.new_path();oval(x,64,4,3.4)(c);c.set_source_rgba(*INK,1);c.fill()
def chaves(c):
    forma(c,ret(14,14,52,46,3),'#9a5b33',3,(3,3),(2,2))
    for i in range(6):
        kx,ky=24+i%3*16,24+i//3*19;risco(c,[(kx,ky),(kx,ky+4)],'#1f1726',1.6,False)
        if i!=4:
            for cc,l in(('#1f1726',4),('#ffd24a',1.9)):c.set_source_rgba(*hx(cc));c.set_line_width(l);c.new_path();c.arc(kx,ky+6,2.6,0,7);c.stroke();risco(c,[(kx,ky+9),(kx,ky+15),(kx+3,ky+15)],cc,l,False)
def quadro(rosto,fundo='#3a2440',mold='#b98a3a'):
    def f(c):
        forma(c,ret(12,6,56,64,3),mold,3.4,(4,4),(2,2));forma(c,ret(19,13,42,50,1),fundo,2.4,(0,0));c.save();c.new_path();ret(20,14,40,48,1)(c);c.clip();rosto(c);c.restore()
    return f
def chefe_(c):
    forma(c,suave((24,66),(28,48),(40,42),(52,48),(56,66)),'#1f1726',0,(0,0));forma(c,oval(40,34,10,11),'#7f3650',2,(3,3));forma(c,pol((31,29),(22,16),(36,24)),'#efe9da',1.5,(1,1));forma(c,pol((49,29),(58,16),(44,24)),'#efe9da',1.5,(1,1));c.set_source_rgba(*hx('#ffd24a'));[(c.new_path(),c.arc(q,34,2,0,7),c.fill()) for q in(36,45)]
def prateleira(itens):
    def f(c):
        for y in(34,66):
            for i,(k,co) in enumerate(itens[:4] if y==34 else itens[4:]):
                x=12+i*16
                if k=='p':forma(c,ret(x-5,y-18,12,18,3),co,2.6,(2,2));forma(c,ret(x-6,y-21,14,5,1),'#c5ccd8',2.2,(1,1))
                elif k=='l':forma(c,ret(x-5,y-23+i%2*4,10,23-i%2*4,1),co,2.4,(2,1));risco(c,[(x-2,y-16),(x+2,y-16)],'#ffe9b0',1.6,False)
                else:forma(c,oval(x+1,y-8,7,8),co,2.6,(2,2))
            forma(c,ret(3,y,74,7,1),'#8a5638',3,(0,2))
    return f
def panelas(c):
    risco(c,[(6,12),(74,12)],INK+(1,),6,False);risco(c,[(6,12),(74,12)],'#aab3c2',2.6,False)
    for x,r,co in((18,10,'#c9713a'),(42,13,'#59606e'),(65,9,'#b8892f')):risco(c,[(x,12),(x,36)],INK+(1,),5,False);risco(c,[(x,12),(x,36)],'#7a8494',2,False);forma(c,oval(x,36+r,r),co,3,(3,3),(2,2))
def janela(c):
    f=lambda k:(k.move_to(14,72),k.line_to(14,34),k.curve_to(14,4,66,4,66,34),k.line_to(66,72),k.close_path());forma(c,f,'#c9973f',3.4,(3,2),(2,2));g=lambda k:(k.move_to(20,68),k.line_to(20,34),k.curve_to(20,12,60,12,60,34),k.line_to(60,68),k.close_path());forma(c,g,'#4a5fb0',2.4,(0,0));c.save();c.new_path();g(c);c.clip()
    for i,co in enumerate(('#d8476a','#e8b83a','#4fa08a','#7f6ad0')):forma(c,pol((40,42),(40+44*math.cos(i*1.57),42+44*math.sin(i*1.57)),(40+44*math.cos(i*1.57+1.57),42+44*math.sin(i*1.57+1.57))),co,2.4,(0,0))
    forma(c,oval(40,42,8),'#fff1c9',2.4,(1,1));c.restore()
def estandarte(cor):
    def f(c):risco(c,[(8,8),(72,8)],INK+(1,),8,False);risco(c,[(8,8),(72,8)],'#ffd24a',4,False);forma(c,pol((16,9),(64,9),(64,64),(40,76),(16,64)),cor,3.4,(5,3),(3,3));forma(c,suave((40,24),(52,34),(48,48),(40,56),(32,48),(28,34)),'#ffd24a',2.4,(2,2))
    return f
def escudo_(c):
    for a in(-.8,.8):c.save();c.translate(40,38);c.rotate(a);forma(c,ret(-3,-36,6,60,2),'#dfe7f0',2.6,(1,1));forma(c,ret(-9,18,18,5,1),'#e8b83a',2.4,(1,1));c.restore()
    forma(c,suave((18,18),(40,12),(62,18),(60,42),(40,64),(20,42)),'#8a3b78',3.4,(4,4),(3,3));forma(c,oval(40,36,8),'#ffd24a',2.4,(2,2))
def relogio(c):forma(c,ret(18,10,44,60,4),'#5c7a8c',3,(4,4),(2,2));forma(c,oval(40,30,14),'#efe9da',2.5,(2,2));risco(c,[(40,30),(40,21)],'#1f1726',2,False);risco(c,[(40,30),(47,33)],'#1f1726',2,False);forma(c,ret(26,52,28,6,1),'#1f1726',0,(0,0))
def cardapio(c):forma(c,ret(12,8,56,64,3),'#7a4a34',3.4,(4,4),(2,2));forma(c,ret(18,14,44,52,1),'#2f4a42',2,(0,0));txt(c,'HOJE',40,27,10,'#f7f4ec');[risco(c,[(24,y),(24+w,y)],'#d9e4da',1.8,False) for y,w in((35,30),(42,24),(49,32),(56,18))]
def arquivinho(c):
    for x in(6,42):
        forma(c,ret(x,6,32,66,2),'#7a8a80',3,(4,3),(2,2))
        for y in(10,31,52):forma(c,ret(x+4,y,24,17,1),'#94a598',2.2,(2,2));forma(c,ret(x+11,y+5,10,4,1),'#ffd24a',1.6,(1,1))
B={'masmorra':(piso_masmorra,topo('#4b3a5e','pedra'),face_masmorra,3),'cozinha':(piso_cozinha,topo('#5a3a3a','pedra'),face_cozinha,5),'arquivo':(piso_arquivo,topo('#33443f','tabua'),face_arquivo,8),'salao':(piso_salao,topo('#4a2f5e','pedra'),face_salao,9)}
for n,(a,b,f,sd) in B.items():
    os.makedirs(f'{O}/{n}',exist_ok=True)
    for k in(a,b,f):pinta(n,k,sd)
r=np.random.default_rng(12)
salva(f'{O}/masmorra/marca_0.png',respingo('#3f6b3a',.6,4));marca('masmorra/marca_1',racha(r));salva(f'{O}/masmorra/marca_2.png',respingo('#2f4f52',.4,11));marca('masmorra/marca_3',racha(r))
salva(f'{O}/cozinha/marca_0.png',respingo('#6b4a3a',.45,7));marca('cozinha/marca_1',restos(r,['#7cc53a','#e8b83a','#d8573a','#efe4c8']));salva(f'{O}/cozinha/marca_2.png',respingo('#f3e6cc',.5,14));marca('cozinha/marca_3',racha(r))
marca('arquivo/marca_0',folhas(r));marca('arquivo/marca_1',folhas(r,'#e9dcc0',2));salva(f'{O}/arquivo/marca_2.png',respingo('#1f2a4a',.5,9));marca('arquivo/marca_3',folhas(r,'#dfe6d8',6))
marca('salao/marca_0',petalas(r));marca('salao/marca_1',tapete('#8a2f4a','#e8b83a'));marca('salao/marca_2',petalas(r));marca('salao/marca_3',racha(r))
P=[('p','#c8323c'),('o','#8a6fd0'),('p','#63a08e'),('p','#e8b83a'),('o','#d9734a'),('p','#c9a26a'),('p','#5a7fc4'),('o','#9aa5b5')];L=[('l',x) for x in('#8c2f3a','#3a62a8','#4b7a4a','#c98a2e','#6a3a78','#7a4a2c','#2f7a7a','#a83c56')]
for n,l in{'masmorra':[placa('PROIBIDO','heróis'),corrente,chaves,quadro(chefe_),relogio,placa('SILÊNCIO','há dragão')],'cozinha':[panelas,prateleira(P),cardapio,placa('LAVE','as garras'),panelas,prateleira(P[::-1])],'arquivo':[prateleira(L),arquivinho,placa('RETIRE','sua senha'),prateleira(L[::-1]),relogio,arquivinho],'salao':[janela,estandarte('#8a2f4a'),quadro(chefe_,'#5a2440','#e0b04a'),escudo_,janela,estandarte('#4a3a8a')]}.items():
    for i,f in enumerate(l):enf(f'{n}/enfeite_{i}',f)
# ================= moldura da porta (160x104) e capacho
s_,c=tela(320,208);c.scale(2,2);c.translate(-520,-21);arco=lambda e:(lambda k:(k.move_to(538+e,122),k.line_to(538+e,88),k.curve_to(538+e,50+e,566,32+e,600,32+e),k.curve_to(634,32+e,662-e,50+e,662-e,88),k.line_to(662-e,122),k.close_path()))
forma(c,arco(-13),'#a98a9c',4,(5,5),(3,3))
for a in np.linspace(math.pi*1.03,math.pi*1.97,9):risco(c,[(600+math.cos(a)*60,86+math.sin(a)*50),(600+math.cos(a)*76,86+math.sin(a)*66)],'#1f1726',2.5,False)
for y in(92,106):[risco(c,[(600+sx*62,y),(600+sx*75,y)],'#1f1726',2.5,False) for sx in(-1,1)]
g_=C.LinearGradient(0,32,0,121);g_.add_color_stop_rgba(0,*hx('#120b1a'));g_.add_color_stop_rgba(.5,*hx('#4a2440'));g_.add_color_stop_rgba(1,*hx('#ffb45a'));c.new_path();arco(0)(c);c.set_source(g_);c.fill_preserve();c.set_source_rgba(*INK,1);c.set_line_width(5);c.stroke();salva(f'{O}/porta_quadro.png',aplica_grao(reto(s_),grao('concrete_floor_worn_001_diff_1k.jpg',.6,30,1.6)))
s_,c=tela(304,104);c.scale(2,2);c.translate(-524,-131);forma(c,ret(528,136,144,40,5),'#8a3b4a',3,(3,4));c.set_source_rgba(*hx('#c96a72'));c.set_line_width(2);c.new_path();ret(534,142,132,28,3)(c);c.stroke();txt(c,'VOLTE NUNCA',600,162,17,'#f3d9c4');[risco(c,[(531+i*6,177),(531+i*6,181)],'#6b2b3a',2,False) for i in range(24)];salva(f'{O}/capacho.png',reto(s_))

if os.environ.get('VER'):
    L=[]
    for n in B:
        p=cv2.imread(f'{O}/{n}/piso.webp')[:640,:800].astype(float);f=cv2.imread(f'{O}/{n}/face.webp')[:,:800].astype(float);t=cv2.imread(f'{O}/{n}/topo.webp');t=np.hstack([t,t])[:120,:800]
        for i in range(5):
            e=cv2.imread(f'{O}/{n}/enfeite_{i}.png',-1);a=e[:,:,3:]/255.;f[12:172,i*160:i*160+160]=f[12:172,i*160:i*160+160]*(1-a)+e[:,:,:3]*a
        for i in range(3):
            m=cv2.imread(f'{O}/{n}/marca_{i}.png',-1);a=m[:,:,3:]/255.;x=20+i*260;p[150:390,x:x+240]=p[150:390,x:x+240]*(1-a)+m[:,:,:3]*a
        L.append(np.vstack([t,f,p]))
    cv2.imwrite('/tmp/an.png',cv2.resize(np.vstack([np.hstack(L[:2]),np.hstack(L[2:])]).astype(np.float32),None,fx=.75,fy=.75,interpolation=cv2.INTER_AREA))
