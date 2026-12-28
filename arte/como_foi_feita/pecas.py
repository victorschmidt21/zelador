"""Pinta as peças da masmorra, com cor e relevo, num atlas só."""
from boneco import *
SAIDA_=SAIDA
PD,PD2,FE,MA='#cfc6b4','#a99f8f','#7c8698','#a3663d'
def tri(p,pts,cor='#5c5366'):p.li(pts,cor,1.,False)
A=[]
def N(n,piv=(0,0)):q=Parte(n,piv);A.append(q);return q
# pilar
p=N('pilar');p.sh(suave((-27,8),(27,8),(28,14),(26,23),(-26,23),(-28,14),t=.25),PD2,s=(2,4),R=6);p.sh(ret(-22,1,44,9,3),PD,s=(2,3));cam=lambda c:(c.move_to(-17,3),c.curve_to(-19,-14,-18,-34,-16,-46),c.line_to(16,-46),c.curve_to(18,-34,19,-14,17,3),c.close_path());p.sh(cam,PD,s=(5,1),R=17,kl=.4)
p.clip=mascara(cam);[p.li([(x,-47),(x*1.12,-20),(x*1.05,4)],'#8f8576',1.5) for x in(-10,-3.4,3.4,10)];p.clip=None
p.sh(ret(-20,-52,40,8,3),PD2,s=(2,3));p.sh(suave((-27,-65),(0,-67),(27,-65),(28,-58),(24,-51),(-24,-51),(-28,-58),t=.25),'#e2dac8',s=(2.4,4),R=7,kl=.5);p.sh(suave((-24,-58),(-19,-61),(-15,-57),(-19,-53)),PD,.8,R=3);p.sh(suave((24,-58),(19,-61),(15,-57),(19,-53)),PD,.8,R=3)
tri(p,[(8,-40),(4,-33),(9,-27),(6,-21)]);tri(p,[(-24,15),(-18,18),(-19,22)]);p.sh(suave((-28,18),(-21,14),(-14,19),(-17,24),(-27,24)),'#5f8f5a',.7,R=3);[p.ch(oval(x,y,1.3),'#86b56a') for x,y in((-24,18),(-19,17.6))];p.fecha(1.6)
# caldeirão
p=N('caldeirao',(0,8));[p.sh(suave((x-4,14),(x+4,14),(x+3,24),(x-3,24)),'#2f2a3c',R=3) for x in(-15,0,15)]
p.sh(suave((-24,-20),(-31,-6),(-27,10),(-12,20),(12,20),(27,10),(31,-6),(24,-20),t=.5),'#554d68',s=(6,5),R=17,kl=.4);p.sh(suave((-28,-26),(0,-31),(28,-26),(29,-20),(0,-14),(-29,-20),t=.45),'#6d6484',s=(2,3),R=5,kl=.45);p.ch(oval(0,-23,24,6.4),'#1c1424')
for sx in(-1,1):p.li([(sx*27,-12),(sx*36,-9),(sx*33,0),(sx*28,-1)],INK,6);p.li([(sx*27,-12),(sx*36,-9),(sx*33,0),(sx*28,-1)],'#8f97a8',2.8)
p.sh(suave((-9,-6),(0,-9),(9,-6),(7,5),(0,10),(-7,5)),'#7a7092',.8,R=4);[p.ch(oval(x,-2,1.9,2.4),'#1c1424') for x in(-3.4,3.4)];p.li([(-3,4),(3,4)],'#1c1424',1.2,False);p.li([(-22,-4),(-19,5)],'#8f86a8',2.);p.fecha(1.6)
p=N('caldo',(0,8));p.sh(oval(0,-23,23,6),'#ff7a1a',.8,s=(0,-1.6),R=3,relevo=.4);p.ch(oval(-3,-24,14,3.2),'#ffb03a');[p.sh(oval(x,y,r),'#ffd24a',.7,R=2) for x,y,r in((-9,-25,3.4),(8,-23,2.6),(1,-21.6,1.8))];p.fecha(0)
# sino
p=N('sino_base');[p.sh(pol((x-5,24),(x+5,24),(x+3.6,-58),(x-3.6,-58)),MA,s=(2.4,1),R=5) for x in(-28,28)];[p.sh(ret(x-9,18,18,7,2),'#7d4a2e') for x in(-28,28)];[p.li([(x,-50),(x+.6,-20),(x,14)],'#6e3f25',.9) for x in(-29,-26,27,30)];p.sh(suave((-40,-68),(0,-73),(40,-68),(41,-60),(37,-55),(-37,-55),(-41,-60),t=.25),'#b8784a',s=(2,4),R=6,kl=.4);[p.ch(oval(x,-62,1.7),'#4a2c1f') for x in(-28,28)];p.li([(-14,-64),(12,-66)],'#7d4a2e',1.)
[p.sh(pol((x,-55),(x+sx*13,-55),(x,-42)),'#8f5736',R=3) for x,sx in((-24,1),(24,-1))];p.fecha(1.5)
p=N('badalo',(0,-54));p.li([(0,-50),(0,-10)],INK,2.4,False);p.sh(oval(0,-9,5),'#59606e',R=4,kl=.5);p.fecha(1.3)
p=N('sino',(0,-54));p.sh(oval(0,-51,4.4),'#c98f1e',R=3);p.sh(suave((-7,-49),(7,-49),(13,-38),(15,-24),(23,-14),(-23,-14),(-15,-24),(-13,-38),t=.45),'#ffc93a',s=(4.4,2.6),R=13,kl=.6);p.sh(suave((-24,-17),(0,-13),(24,-17),(25,-12),(0,-8),(-25,-12),t=.4),'#e8a82a',s=(1,2.4),R=3,kl=.5);p.li([(-13,-30),(0,-27.6),(13,-30)],'#a87212',1.2);p.li([(-7,-44),(-9,-34)],'#fff0b0',2.2);p.fecha(1.5)
# portal
p=N('portal');cam=oval(0,-8,35,31);p.sh(cam,'#6b5a80',s=(4,5),R=9,kl=.4);
for k in range(10):
    a=k*math.pi/5;p.li([(math.cos(a)*24,-8+math.sin(a)*21),(math.cos(a)*35,-8+math.sin(a)*31)],'#372a48',1.5,False)
for k in(0,3,5,8):
    a=k*math.pi/5+.31;x,y=math.cos(a)*29.6,-8+math.sin(a)*26;p.li([(x-2,y-2),(x+2,y+1),(x-1,y+2.6)],'#c9b0f0',1.2,False)
p.ch(oval(0,-8,24,21),'#1a1226');p.fecha(1.6)
p=N('vortice',(0,0));
for k in range(3):
    pts=[(math.cos(t+k*2.094)*(3+t*4.6),math.sin(t+k*2.094)*(3+t*4.6)) for t in np.linspace(0,4.1,12)];p.li(pts,'#ffffff',4.4);
p.c[:]=1;p.a=cv2.GaussianBlur(p.a,(0,0),2.2)
# estátua: gárgula de braços cruzados
p=N('estatua_base');p.sh(suave((-28,2),(28,2),(29,12),(26,23),(-26,23),(-29,12),t=.25),'#8b93a0',s=(2.4,4),R=6);p.sh(ret(-13,8,26,9,1.4),'#c98f1e',.8,R=2);p.tx('GERÊNCIA',0,14.8,4.6,INK) if False else [p.li([(x,12.5),(x+5,12.5)],'#6e4a08',1.4,False) for x in(-9.5,-2.5,4.5)];tri(p,[(20,3),(17,8),(22,13)]);p.fecha(1.6)
p=N('estatua',(0,4));AZ='#a3acba'
for sx in(-1,1):p.sh(suave((sx*10,-30),(sx*26,-50),(sx*35,-44),(sx*31,-33),(sx*33,-22),(sx*25,-20),(sx*22,-10),(sx*10,-14)),'#8b93a0',s=(2,3),R=6);p.li([(sx*13,-27),(sx*28,-42)],'#5f6776',1.1,False)
p.sh(suave((-15,5),(-18,-14),(-12,-32),(12,-32),(18,-14),(15,5),t=.45),AZ,s=(4.4,3),R=13);p.sh(suave((-18,-18),(-4,-14),(13,-19),(17,-12),(4,-7),(-15,-9),t=.45),'#b7bfcb',s=(1.4,3),R=5);p.li([(-4,-14),(2,-8)],'#5f6776',1.1,False);[p.li([(x,-1),(x,4)],'#5f6776',1.2,False) for x in(-9,-4,4,9)]
for sx in(-1,1):p.sh(suave((sx*7,-52),(sx*13,-60),(sx*14,-74),(sx*20,-62),(sx*16,-48)),'#b7bfcb',R=4)
p.sh(suave((-15,-42),(-14,-54),(0,-60),(14,-54),(15,-42),(9,-32),(0,-29),(-9,-32),t=.5),'#b2bac7',s=(3.4,3),R=11,kl=.4);p.sh(suave((-14,-49),(-4,-46),(0,-44),(4,-46),(14,-49),(11,-53),(0,-50),(-11,-53)),'#8b93a0',.8,R=3);[p.ch(oval(x,-43.6,2.5,2),'#3a2440') for x in(-6,6)];p.li([(-6,-36),(0,-38),(6,-36)],'#3a2440',1.6);[p.sh(pol((x-1.4,-36.6),(x+1.4,-36.6),(x,-40)),'#e6ebf2',.6,R=1) for x in(-4,4)];tri(p,[(8,-24),(4,-19),(9,-14)]);p.fecha(1.6)
# ralo
p=N('ralo');p.sh(oval(0,0,37,29),FE,s=(1.6,3.4),R=6,kl=.45);p.sh(oval(0,0,28,21),'#3f4654',1.2,s=(-2,-3),R=3);[p.ch(oval(math.cos(a)*32.4,math.sin(a)*25,1.9),'#3f4654') for a in np.arange(.4,6.5,1.047)];p.fecha(1.5)
p=N('buraco');p.ch(oval(0,0,24,17.6),'#120c1a');p.fecha(0)
p=N('grade');cl=mascara(oval(0,0,25,18.6));p.clip=cl;[p.sh(ret(x-2.4,-20,4.8,40,1),'#9aa5b5',s=(1,.6),R=2.4,kl=.5) for x in(-18,-9,0,9,18)];p.sh(ret(-27,-2.4,54,4.8,1),'#8792a3',s=(.4,1.4),R=2.4,kl=.5);p.clip=None;p.fecha(0)
# mola
p=N('mola_base');p.sh(suave((-28,8),(28,8),(29,14),(26,22),(-26,22),(-29,14),t=.25),'#59606e',s=(2,4),R=5,kl=.4);[p.sh(oval(x,15,2.6),'#aab3c2',.8,R=2) for x in(-20,20)];p.li([(-10,15),(10,15)],'#ffd24a',2.6,False);p.fecha(1.6)
p=N('mola_volta');p.sh(suave((-17,-3),(0,-6),(17,-3),(18,1),(0,5),(-18,1),t=.5),'#c5ccd8',s=(1,2.2),R=3,kl=.6);p.ch(oval(0,-1.8,11,1.9),'#59606e');p.fecha(1.2)
p=N('mola_topo');p.sh(suave((-27,-7),(0,-10),(27,-7),(29,0),(26,7),(-26,7),(-29,0),t=.3),'#d8323f',s=(2,4),R=6,kl=.45);p.sh(suave((-15,-5),(0,-6.6),(15,-5),(14,-1),(-14,-1)),'#f7f0dc',.7,R=2,relevo=.4);p.li([(-4,-1.6),(0,-5),(4,-1.6)],'#d8323f',1.6,False);p.fecha(1.6)
prev=monta('pecas',A,[],{})
T={q.nome:q for q in A}
def junta_(*it):
    pr=np.zeros((H*S,W*S,4),np.float32)
    for n,dx,dy,*c in it:
        q=T[n];cor=q.c*np.array(rgb(c[0]) if c else (1,1,1),np.float32);M=np.float32([[1,0,dx*S],[0,1,dy*S]]);w=cv2.warpAffine(np.dstack([cor*q.a[:,:,None],q.a]),M,(W*S,H*S));pr=w+pr*(1-w[:,:,3:])
    return pr
R_=dict(pilar=junta_(('pilar',0,0)),caldeirao=junta_(('caldeirao',0,0),('caldo',0,0)),sino=junta_(('badalo',0,0),('sino',0,0),('sino_base',0,0)),portal=junta_(('portal',0,0),('vortice',0,-8,'#6fe0ff')),estatua=junta_(('estatua_base',0,0),('estatua',0,0)),ralo=junta_(('ralo',0,0),('buraco',0,0),('grade',0,0)),mola=junta_(('mola_base',0,0),('mola_volta',0,5),('mola_volta',0,-3),('mola_volta',0,-11),('mola_volta',0,-19),('mola_topo',0,-29)))
o=np.zeros((560,7*400,3),np.float32);o[:]=(.42,.40,.30)
for i,(n,p) in enumerate(R_.items()):
    ys,xs=np.where(p[:,:,3]>.02);x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1;l=max(x1-x0,y1-y0);k=182/l;q=cv2.resize(p[y0:y1,x0:x1],None,fx=k,fy=k,interpolation=cv2.INTER_AREA);f=np.zeros((192,192,4),np.float32);a,b=(192-q.shape[0])//2,(192-q.shape[1])//2;f[a:a+q.shape[0],b:b+q.shape[1]]=q
    cor=f[:,:,:3]/np.maximum(f[:,:,3:],1e-3);cv2.imwrite(f'{SAIDA}/../ui/icone_peca_{n}.png',(np.clip(np.dstack([cor[:,:,::-1],f[:,:,3]]),0,1)*255).astype(np.uint8))
    v=p[60:60+480,100:500];o[40:520,i*400:i*400+400]=v[:,:,2::-1]+o[40:520,i*400:i*400+400]*(1-v[:,:,3:])
cv2.imwrite('/tmp/pecas.png',(np.clip(o,0,1)*255).astype(np.uint8)[:,:].copy())
