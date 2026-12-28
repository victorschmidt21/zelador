from base import *
random.seed(5);rng=np.random.default_rng(5);O=os.environ.get('SAIDA','saida')+'/ui';S=2
mad=grao('weathered_brown_planks_diff_1k.jpg',1.2,30,1.);pap=grao('Paper003_1K-JPG_Color.jpg',.8,60,1.);papel2=grao('Cardboard004_1K-JPG_Color.jpg',.8,40,1.);gp=grao('concrete_floor_worn_001_diff_1k.jpg',.6,30,1.4)
def tabua(nome,w,h,cor,borda=INK,desce=0):
    s_,c=tela(w*S,h*S);c.scale(S,S)
    if not desce:c.set_source_rgba(.07,.04,.1,.55);c.new_path();ret(5,9,w-8,h-10,10)(c);c.fill()
    y=3+desce;forma(c,pol((6,y+6),(13,y),(w-12,y+1),(w-5,y+8),(w-7,y+h*.42),(w-4,y+h-15),(w-13,y+h-9),(12,y+h-10),(4,y+h-17),(7,y+h*.5)),cor,5,(0,7),(0,4),.38,.35,borda)
    for x in(19,w-19):forma(c,oval(x,y+(h-9)/2,4.2),'#aab3c2',2.4,(1.4,1.4))
    salva(f'{O}/{nome}.png',aplica_grao(reto(s_),mad,int(rng.integers(300)),int(rng.integers(300))))
tabua('botao',280,58,'#a3663d');tabua('botao_foco',280,58,'#f08a2c');tabua('botao_aperta',280,58,'#c9671c',INK,4);tabua('botao_morto',280,58,'#6b5560');tabua('faixa',420,46,'#7d4d33')
# folha de papel
def folha(nome,w,h,cor,fita=False):
    s_,c=tela(w*S,h*S);c.scale(S,S);c.set_source_rgba(.07,.04,.1,.5);c.new_path();ret(9,12,w-14,h-16,5)(c);c.fill()
    p=[];n=14
    for k in range(n):p.append((7+(w-16)*k/n,6+rng.uniform(-1.3,1.3)))
    for k in range(n):p.append((w-9+rng.uniform(-1.3,1.3),6+(h-18)*k/n))
    for k in range(n):p.append((w-9-(w-16)*k/n,h-12+rng.uniform(-1.3,1.3)))
    for k in range(n):p.append((7+rng.uniform(-1.3,1.3),h-12-(h-18)*k/n))
    forma(c,pol(*p),cor,4.5,(3,5),None,.16);d=aplica_grao(reto(s_),pap)
    yy,xx=np.mgrid[0:h*S,0:w*S];b=np.minimum(np.minimum(xx,w*S-xx),np.minimum(yy,h*S-yy))/S;d[:,:,:3]*=(1-.16*np.exp(-np.clip(b-8,0,None)/16))[:,:,None]*np.array([.93,.985,1.]);salva(f'{O}/{nome}.png',d)
folha('papel_preparo',950,130,'#f3ead4');folha('papel_folha',700,470,'#f3ead4')
# etiqueta dos achados e perdidos
s_,c=tela(300*S,350*S);c.scale(S,S);et=pol((12,64),(74,16),(226,16),(288,64),(288,334),(12,334))
c.save();c.translate(4,8);c.set_source_rgba(.07,.04,.1,.5);c.new_path();et(c);c.fill();c.restore();forma(c,et,'#e3b876',5.5,(5,7),(4,4),.22,.4)
c.set_source_rgba(*hx('#a8763c'));c.set_line_width(2.4);c.set_dash([9,6]);c.new_path();pol((23,70),(79,27),(221,27),(277,70),(277,322),(23,322))(c);c.stroke();c.set_dash([])
forma(c,oval(150,46,15),'#d92b3a',4.5,(3,3),(2,2));c.new_path();oval(150,46,7)(c);c.set_source_rgba(*INK,1);c.fill();risco(c,[(150,46),(140,20),(160,2),(150,-10)],INK+(1,),6);risco(c,[(150,46),(140,20),(160,2),(150,-10)],'#efe9da',2.6)
forma(c,oval(150,124,50),'#fff4da',4.5,(5,5));salva(f'{O}/etiqueta.png',aplica_grao(reto(s_),papel2))
# selo do cartão-postal
s_,c=tela(92*S,92*S);c.scale(S,S);c.translate(46,46);c.rotate(.08);c.translate(-46,-46);z=[]
c.new_path();ret(10,10,72,72)(c);c.set_source_rgba(*INK,1);c.set_line_width(7);c.stroke_preserve();c.set_source_rgba(*hx('#f7f4ec'));c.fill()
for k in range(9):
    q=10+k*9
    for x,y in((q,10),(q,82),(10,q),(82,q)):c.set_operator(C.OPERATOR_DEST_OUT);c.new_path();c.arc(x,y,2.7,0,7);c.fill()
c.set_operator(C.OPERATOR_OVER);c.new_path();ret(18,18,56,56)(c);g=C.LinearGradient(0,18,0,74);g.add_color_stop_rgba(0,*hx('#ff9a35'));g.add_color_stop_rgba(.55,*hx('#ffd98a'));g.add_color_stop_rgba(.56,*hx('#3a8fb0'));g.add_color_stop_rgba(1,*hx('#2a6a90'));c.set_source(g);c.fill()
c.new_path();c.arc(46,49,11,math.pi,0);c.set_source_rgba(*hx('#d92b3a'));c.fill();forma(c,suave((18,74),(28,64),(48,66),(74,74)),'#ffe0a0',0,(0,0));risco(c,[(32,68),(35,54),(33,42)],'#5a3420',3.4)
for a in(-2.7,-2.1,-1.2,-.5):risco(c,[(33,42),(33+math.cos(a)*7,42+math.sin(a)*7),(33+math.cos(a)*15,45+math.sin(a)*8)],'#2f7a4a',3.4)
for k in range(3):c.new_path();c.arc(82,20,17+k*6,1.6,3.6);c.set_source_rgba(.15,.1,.2,.55);c.set_line_width(2);c.stroke()
salva(f'{O}/selo.png',reto(s_))
# corações
cam=lambda k:(k.move_to(24,43),k.curve_to(-6,24,2,2,15,5),k.curve_to(20,6,23,9,24,13),k.curve_to(25,9,28,6,33,5),k.curve_to(46,2,54,24,24,43),k.close_path())
for n,cor in(('coracao','#ee2f4d'),('coracao_vazio','#4a3558')):
    s_,c=tela(48*S,48*S);c.scale(S,S);forma(c,cam,cor,5,(4,5))
    if n=='coracao':c.new_path();oval(14,14,5,3.4,-.6)(c);c.set_source_rgba(1,1,1,.85);c.fill()
    salva(f'{O}/{n}.png',reto(s_))
# mira e cursor
s_,c=tela(48*S,48*S);c.scale(S,S)
for q,l in((INK+(1,),8),(hx('#fff4da'),3.6)):
    c.new_path();c.arc(24,24,12,0,7);c.set_source_rgba(*q);c.set_line_width(l);c.stroke()
    for a in range(4):risco(c,[(24+math.cos(a*math.pi/2)*9,24+math.sin(a*math.pi/2)*9),(24+math.cos(a*math.pi/2)*18,24+math.sin(a*math.pi/2)*18)],q,l,False)
c.new_path();c.arc(24,24,3,0,7);c.set_source_rgba(*hx('#ff7a1a'));c.fill();salva(f'{O}/mira.png',cv2.resize(reto(s_),(48,48),interpolation=cv2.INTER_AREA))
s_,c=tela(48*S,48*S);c.scale(S,S);forma(c,pol((5,4),(5,33),(13,26),(19,39),(26,36),(20,23),(31,22)),'#ff8a2a',4.5,(4,4),(3,3));salva(f'{O}/cursor.png',cv2.resize(reto(s_),(48,48),interpolation=cv2.INTER_AREA))
# ================= ícones das melhorias (96x96)
def marteleta(c,x,y,rot,e=1.,cab='#ff7a1a',cb='#b5793f'):
    c.save();c.translate(x,y);c.rotate(rot);c.scale(e,e);forma(c,ret(-4.5,-4,9,44,3),cb,4/e,(2,0));forma(c,ret(-23,-22,46,23,5),cab,4.5/e,(4,5),(3,3));c.restore()
def gota(c,x,y,e=1.):
    f=lambda k:(k.move_to(x,y-30*e),k.curve_to(x+6*e,y-16*e,x+20*e,y-10*e,x+16*e,y+8*e),k.curve_to(x+12*e,y+20*e,x-12*e,y+20*e,x-16*e,y+8*e),k.curve_to(x-20*e,y-4*e,x-6*e,y-12*e,x,y-30*e),k.close_path());forma(c,f,'#ff6a1a',4.2,(3,3))
    g=lambda k:(k.move_to(x+1*e,y-10*e),k.curve_to(x+8*e,y,x+9*e,y+12*e,x,y+13*e),k.curve_to(x-9*e,y+12*e,x-7*e,y,x+1*e,y-10*e),k.close_path());forma(c,g,'#ffd24a',0,(0,0))
def seta(c,p,cor,w=7):
    risco(c,p,INK+(1,),w+6);risco(c,p,cor,w);a,b=p[-2],p[-1];an=math.atan2(b[1]-a[1],b[0]-a[0]);q=[(b[0]+math.cos(an+k)*r,b[1]+math.sin(an+k)*r) for k,r in((0,13),(2.3,13),(-2.3,13))];forma(c,pol(*q),cor,4,(0,0))
def raio(c,x,y,e=1.,cor='#ffe04a'):forma(c,pol(*[(x+a*e,y+b*e) for a,b in((6,-34),(-16,4),(-2,4),(-8,34),(18,-8),(3,-8),(12,-34))]),cor,4.4,(3,3))
def i_pesada(c):marteleta(c,48,40,0,1.25,'#8d97a5');txt(c,'100',48,36,13,'#1f1726');[risco(c,[(48+q*30,78),(48+q*38,70)],INK+(1,),4,False) for q in(-1,1)]
def i_eco(c):
    marteleta(c,26,40,-.35,.85,'#bfe9ff','#cfe0ea');marteleta(c,70,40,.35,.85,'#bfe9ff','#cfe0ea');marteleta(c,48,42,0,1.05)
def i_raio(c):marteleta(c,38,42,-.3,1.);raio(c,67,54,.92)
def i_volta(c):marteleta(c,56,34,.5,1.);seta(c,[(76,72),(52,84),(24,72),(18,48)],'#ffd24a')
def i_grande(c):marteleta(c,48,40,.0,1.65);
def i_brasa(c):gota(c,34,62,.95);gota(c,62,68,.7);marteleta(c,50,30,.6,1.)
def i_parede(c):
    for y in range(3):
        for x in range(2):forma(c,ret(62+x*17-(y%2)*7,14+y*23,15,20,2),'#8a6494',3,(2,3))
    marteleta(c,30,42,-.5,.95);seta(c,[(20,86),(50,74),(38,60)],'#ff7a1a',5)
def i_cera(c):
    forma(c,ret(12,58,72,26,4),'#63a08e',4.5,(4,4),(3,3));risco(c,[(20,65),(36,65)],(1,1,1,.8),4,False);risco(c,[(42,65),(48,65)],(1,1,1,.8),4,False);forma(c,ret(32,18,32,36,5),'#ffd24a',4.5,(5,4),(3,3));forma(c,ret(29,11,38,11,3),'#d92b3a',4,(3,3));txt(c,'CERA',48,41,11,'#1f1726')
def i_cafe(c):
    forma(c,ret(30,30,34,54,8),'#d92b3a',4.8,(7,4),(4,4));forma(c,ret(28,20,38,13,4),'#8d97a5',4.4,(4,3));forma(c,ret(30,50,34,12,0),'#efe9da',3,(0,0));c.new_path();c.arc(66,52,12,-1.5,1.5);c.set_source_rgba(*INK,1);c.set_line_width(9);c.stroke();c.arc(66,52,12,-1.5,1.5);c.set_source_rgba(*hx('#8d97a5'));c.set_line_width(4);c.stroke();[risco(c,[(q,15),(q-4,9),(q+2,3)],INK+(1,),3.4) for q in(40,52)]
def i_aco(c):risco(c,[(74,14),(46,50)],INK+(1,),13,False);risco(c,[(74,14),(46,50)],'#aab3c2',7,False);forma(c,pol((36,42),(56,58),(40,88),(12,68)),'#cfd6e2',4.8,(6,6),(4,4));[risco(c,[(43-k*5+6,60+k*2),(33-k*7+6,76)],INK+(1,),2.6,False) for k in range(3)];forma(c,pol((34,42),(40,35),(60,52),(54,60)),'#d92b3a',4,(3,3))
def i_extra(c):forma(c,oval(48,50,33),'#efe9da',5.5,(5,6));risco(c,[(48,50),(48,30)],INK+(1,),5,False);risco(c,[(48,50),(62,56)],INK+(1,),5,False);c.save();c.translate(48,54);c.scale(.75,.75);cam(c) if 0 else None;c.translate(0,0);forma(c,cam,'#ee2f4d',6,(4,5));c.restore()
def i_manut(c):
    c.save();c.translate(48,48);c.rotate(.78);forma(c,lambda k:(k.move_to(-8,36),k.line_to(-8,-10),k.curve_to(-22,-18,-20,-36,-9,-40),k.line_to(-9,-26),k.line_to(9,-26),k.line_to(9,-40),k.curve_to(20,-36,22,-18,8,-10),k.line_to(8,36),k.curve_to(4,42,-4,42,-8,36),k.close_path()),'#aab3c2',5,(5,4),(3,3));c.restore();forma(c,oval(26,30,11),'#ffd24a',4.4,(3,3));forma(c,oval(26,30,4),'#1f1726',0,(0,0))
def i_marmita(c):forma(c,ret(12,40,72,40,8),'#8d97a5',5,(6,6),(4,4));forma(c,ret(9,32,78,13,5),'#cfd6e2',5,(5,4),(3,3));c.new_path();c.arc(48,32,18,math.pi,0);c.set_source_rgba(*INK,1);c.set_line_width(11);c.stroke();c.arc(48,32,18,math.pi,0);c.set_source_rgba(*hx('#d92b3a'));c.set_line_width(5);c.stroke();c.save();c.translate(33,47);c.scale(.63,.63);forma(c,cam,'#ee2f4d',6,(4,5));c.restore()
ic={k[2:]:v for k,v in list(globals().items()) if k.startswith('i_')}
for n,f in ic.items():
    s_,c=tela(96*S,96*S);c.scale(S,S);f(c);salva(f'{O}/icone_{n}.png',aplica_grao(reto(s_),gp))
# ================= luz e tocha
yy,xx=np.mgrid[0:256,0:256].astype(np.float32);r=np.hypot(xx-127.5,yy-127.5)/127.5;v=np.clip(1-r,0,1)**1.7*255;salva(f'{O}/../luz.png',np.dstack([v,v,v,np.full_like(v,255)]))
v=np.clip(1-r,0,1)**2.2*255;salva(f'{O}/../brilho.png',np.dstack([np.full_like(v,255)]*3+[v]))
yy,xx=np.mgrid[0:350,0:600].astype(np.float32);q=np.hypot((xx-300)/300,(yy-175)/175);v=np.clip((q-.62)/.75,0,1)**1.6*205;salva(f'{O}/../vinheta.png',np.dstack([np.full_like(v,30),np.full_like(v,10),np.full_like(v,18),v]))
s_,c=tela(40*4,56*4);c.scale(4,4);forma(c,pol((10,22),(30,22),(24,50),(16,50)),'#7a4c33',3.4,(4,2),(2,2));forma(c,ret(6,16,28,9,3),'#7a8494',3.4,(3,3),(2,2));forma(c,ret(14,46,12,7,2),'#59606e',3,(2,2));salva(f'{O}/../tocha.png',cv2.resize(aplica_grao(reto(s_),mad),(80,112),interpolation=cv2.INTER_AREA))
