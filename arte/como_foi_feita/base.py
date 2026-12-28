"""Ajudantes para pintar a arte: formas com sombra, luz e textura."""
import cairocffi as C,numpy as np,cv2,os,math,random
TX=os.environ.get('TEXTURAS','/tmp/npmx/_nice2dev_assets-2d/package/files/')
INK=(0x1f/255,0x17/255,0x26/255)
def hx(s,a=1.):
    s=s.lstrip('#');return tuple(int(s[i:i+2],16)/255 for i in(0,2,4))+(a,)
def mist(a,b,k): return tuple(x+(y-x)*k for x,y in zip(a[:3],b[:3]))+(1.,)
def som(c,k=.35): return mist(c,hx('#2a1540'),k)
def luz(c,k=.3): return mist(c,hx('#fff3d0'),k)
def tex(nome,tam=1024,cinza=True):
    p=[os.path.join(d,nome) for d in(TX+'textures/polyhaven',TX+'textures/ambientcg',TX+'kenney-particles',TX+'splats/kenney-splats') if os.path.exists(os.path.join(d,nome))][0]
    i=cv2.imread(p,cv2.IMREAD_UNCHANGED)
    if i.shape[0]!=tam:i=cv2.resize(i,(tam,tam),interpolation=cv2.INTER_AREA)
    if i.ndim==2:i=cv2.cvtColor(i,cv2.COLOR_GRAY2BGR)
    return i
def grao(nome,forca=1.,sigma=40,suave=1.2,tam=1024):
    """Textura -> variação de claridade em torno de 1, sem as manchas grandes."""
    g=cv2.cvtColor(tex(nome,tam)[:,:,:3],cv2.COLOR_BGR2GRAY).astype(np.float32)
    g=cv2.GaussianBlur(g,(0,0),suave,borderType=cv2.BORDER_REFLECT)
    b=cv2.GaussianBlur(g,(0,0),sigma,borderType=cv2.BORDER_REFLECT)
    r=(g-b)/max(1e-3,(g-b).std());return 1+np.clip(r,-3,3)*.05*forca
def tela(w,h): 
    s=C.ImageSurface(C.FORMAT_ARGB32,w,h);return s,C.Context(s)
def arr(s): # premultiplicado BGRA uint8
    s.flush();return np.ndarray((s.get_height(),s.get_width(),4),np.uint8,bytearray(s.get_data()),0,(s.get_stride(),4,1)).copy()
def reto(s): # BGRA não premultiplicado float
    a=arr(s).astype(np.float32);al=a[:,:,3:]/255;a[:,:,:3]=np.where(al>0,a[:,:,:3]/np.maximum(al,1e-4),0);return a
def aplica_grao(a,g,ox=0,oy=0):
    h,w=a.shape[:2];G=np.tile(g,(h//g.shape[0]+2,w//g.shape[1]+2))[oy:oy+h,ox:ox+w];a[:,:,:3]=np.clip(a[:,:,:3]*G[:,:,None],0,255);return a
def salva(nome,a,q=92):
    a=np.clip(a,0,255).astype(np.uint8);os.makedirs(os.path.dirname(nome) or '.',exist_ok=True)
    if nome.endswith('.webp'):cv2.imwrite(nome,a,[cv2.IMWRITE_WEBP_QUALITY,q])
    else:cv2.imwrite(nome,a)
# caminhos
def ret(x,y,w,h,r=0):
    def f(c):
        q=min(r,w/2,h/2);c.new_sub_path()
        if q<=0:c.rectangle(x,y,w,h);return
        c.arc(x+w-q,y+q,q,-math.pi/2,0);c.arc(x+w-q,y+h-q,q,0,math.pi/2);c.arc(x+q,y+h-q,q,math.pi/2,math.pi);c.arc(x+q,y+q,q,math.pi,1.5*math.pi);c.close_path()
    return f
def oval(x,y,rx,ry=None,rot=0):
    ry=ry or rx
    def f(c):
        c.save();c.translate(x,y);c.rotate(rot);c.scale(rx,ry);c.new_sub_path();c.arc(0,0,1,0,2*math.pi);c.close_path();c.restore()
    return f
def pol(*p):
    def f(c):
        c.move_to(*p[0]);[c.line_to(*q) for q in p[1:]];c.close_path()
    return f
def suave(*p,fecha=True,t=.5):
    """curva macia passando pelos pontos"""
    def f(c):
        n=len(p);c.move_to(*p[0])
        for i in range(n if fecha else n-1):
            a,b,d,e=p[(i-1)%n] if fecha or i else p[0],p[i],p[(i+1)%n],p[(i+2)%n] if fecha or i+2<n else p[-1]
            k=t/3*2;c.curve_to(b[0]+(d[0]-a[0])*k/2,b[1]+(d[1]-a[1])*k/2,d[0]-(e[0]-b[0])*k/2,d[1]-(e[1]-b[1])*k/2,*d)
        if fecha:c.close_path()
    return f
def forma(c,cam,cor,linha=6,o=(8,8),brilho=None,ks=.35,kl=.28,cont=INK):
    """base + faixa de sombra embaixo à direita + luz em cima à esquerda + contorno"""
    cor=hx(cor) if isinstance(cor,str) else cor;c.save();c.new_path();cam(c);c.clip()
    c.set_source_rgba(*som(cor,ks));c.paint()
    c.save();c.translate(-o[0],-o[1]);c.new_path();cam(c);c.restore();c.set_source_rgba(*cor);c.fill()
    if brilho:
        c.set_source_rgba(*luz(cor,kl));c.new_path();cam(c);c.save();c.translate(brilho[0],brilho[1]);cam(c);c.restore();c.set_fill_rule(C.FILL_RULE_EVEN_ODD);c.fill();c.set_fill_rule(C.FILL_RULE_WINDING)
        # sobra do lado direito/baixo volta a ser sombra
        c.save();c.translate(-o[0],-o[1]);c.new_path();c.restore()
    c.restore()
    if linha:c.new_path();cam(c);c.set_source_rgba(*cont,1);c.set_line_width(linha);c.set_line_join(C.LINE_JOIN_ROUND);c.stroke()
def risco(c,pts,cor,w,curvo=True):
    c.new_path();(suave(*pts,fecha=False) if curvo and len(pts)>2 else (lambda k:(k.move_to(*pts[0]),[k.line_to(*q) for q in pts[1:]])))(c);c.set_line_cap(C.LINE_CAP_ROUND);c.set_line_join(C.LINE_JOIN_ROUND);c.set_line_width(w);c.set_source_rgba(*(hx(cor) if isinstance(cor,str) else cor));c.stroke()
def txt(c,s,x,y,tam,cor,fonte='Titan One',al='c'):
    c.select_font_face(fonte);c.set_font_size(tam);e=c.text_extents(s);c.move_to(x-(e[4]/2 if al=='c' else 0),y);c.set_source_rgba(*(hx(cor) if isinstance(cor,str) else cor));c.show_text(s)
