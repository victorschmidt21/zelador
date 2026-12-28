"""Pinta os personagens em partes separadas, com cor e relevo, e monta um atlas
por personagem. As medidas são em unidades do jogo; o pé fica em y=23."""
from base import *
import sys
S=4;OX,OY=75,100;W,H=190,160   # quadro de cada parte, em unidades
SAIDA=os.environ.get('SAIDA','saida')+'/personagens'
_pap=grao('concrete_floor_worn_001_diff_1k.jpg',.75,24,1.6);_tec=grao('fabric_leather_01_diff_1k.jpg',.6,18,1.0) if os.path.exists(TX+'textures/polyhaven/fabric_leather_01_diff_1k.jpg') else _pap
def rgb(s):return np.array(hx(s)[:3],np.float32) if isinstance(s,str) else np.array(s[:3],np.float32)
def desl(m,x,y):return cv2.warpAffine(m,np.float32([[1,0,x*S],[0,1,y*S]]),(m.shape[1],m.shape[0]))
def mascara(cam,traco=0):
    s,c=tela(W*S,H*S);c.scale(S,S);c.translate(OX,OY);c.new_path();cam(c);c.set_source_rgba(1,1,1,1)
    if traco:c.set_line_width(traco);c.set_line_join(C.LINE_JOIN_ROUND);c.set_line_cap(C.LINE_CAP_ROUND);c.stroke()
    else:c.fill()
    return arr(s)[:,:,3].astype(np.float32)/255
class Parte:
    def __init__(p,nome,pivo=(0,0)):
        p.nome,p.pivo=nome,pivo;p.c=np.zeros((H*S,W*S,3),np.float32);p.a=np.zeros((H*S,W*S),np.float32);p.n=np.zeros((H*S,W*S,3),np.float32);p.n[:,:,2]=1;p.clip=None
    def poe(p,cor,m):
        m3=m[:,:,None];na=m+p.a*(1-m);p.c=np.where(na[:,:,None]>1e-4,(cor*m3+p.c*(p.a*(1-m))[:,:,None])/np.maximum(na,1e-4)[:,:,None],p.c).astype(np.float32);p.a=na
    def sh(p,cam,cor,l=.9,s=(2.4,2.8),R=7,kl=.24,ks=.34,relevo=1.,b=.55,linha=None):
        """forma pintada: sombra macia embaixo à direita, luz em cima à esquerda, contorno da própria cor"""
        m=mascara(cam)
        if p.clip is not None:m=m*p.clip
        k=rgb(cor);esc=rgb(som(tuple(k)+(1,),ks));cla=rgb(luz(tuple(k)+(1,),kl))
        lit=cv2.GaussianBlur(desl(m,-s[0],-s[1]),(0,0),b*S);ds=np.clip(lit,0,1)[:,:,None];t=esc*(1-ds)+k*ds
        hl=np.clip(cv2.GaussianBlur(m-desl(m,1.5,1.8),(0,0),.5*S),0,1)*m;t=t*(1-hl[:,:,None])+cla*hl[:,:,None]
        p.poe(t.astype(np.float32),m)
        if l:
            q=mascara(cam,l)
            if p.clip is not None:q=q*p.clip
            p.poe(rgb(linha) if linha else k*.3+np.array(INK,np.float32)*.55,np.minimum(q,p.a))
        if relevo:
            d=cv2.distanceTransform((m>.5).astype(np.uint8),cv2.DIST_L2,5);r=min(R*S,max(2.,d.max()));x=np.minimum(d,r)/r;h=cv2.GaussianBlur((r*np.sqrt(np.clip(1-(1-x)**2,0,1))).astype(np.float32),(0,0),.9*S)
            gx=cv2.Sobel(h,cv2.CV_32F,1,0,ksize=3)/8;gy=cv2.Sobel(h,cv2.CV_32F,0,1,ksize=3)/8;n=np.dstack([-gx*relevo,gy*relevo,np.ones_like(gx)]);n/=np.linalg.norm(n,axis=2,keepdims=True);p.n=p.n*(1-m[:,:,None])+n*m[:,:,None]
        return m
    def li(p,pts,cor=INK,w=1.,curvo=True):
        cam=(suave(*pts,fecha=False) if curvo and len(pts)>2 else (lambda k:(k.move_to(*pts[0]),[k.line_to(*q) for q in pts[1:]])));q=mascara(cam,w)
        if p.clip is not None:q=q*p.clip
        p.poe(rgb(cor),q)
    def ch(p,cam,cor,a=1.):
        m=mascara(cam)*a
        if p.clip is not None:m=m*p.clip
        p.poe(rgb(cor),m);return m
    def tx(p,s,x,y,tam,cor):
        sf,c=tela(W*S,H*S);c.scale(S,S);c.translate(OX,OY);txt(c,s,x,y,tam,'#ffffff');p.poe(rgb(cor),arr(sf)[:,:,3].astype(np.float32)/255)
    def fecha(p,contorno=1.45,tecido=.5):
        """grão, escurecimento de ambiente e contorno de peso variável"""
        g=_pap[:H*S,:W*S] if _pap.shape[0]>=H*S else np.tile(_pap,(2,2))[:H*S,:W*S];p.c*=(g[:,:,None]*.6+.4)
        yy=(np.mgrid[0:H*S,0:W*S][0]/S-OY).astype(np.float32);k=np.clip((yy+12)/40,0,1)[:,:,None]*.2;p.c=p.c*(1-k)+p.c*np.array([.66,.52,.9],np.float32)*k
        if contorno:
            o=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(int(contorno*2*S)|1,)*2);d=cv2.dilate(p.a,o);d=np.maximum(d,cv2.dilate(desl(p.a,.5,.7),o));d=cv2.GaussianBlur(d,(0,0),.8)
            na=np.maximum(d,p.a);p.c=np.where(na[:,:,None]>1e-4,(p.c*p.a[:,:,None]+np.array(INK,np.float32)*(na-p.a)[:,:,None])/np.maximum(na,1e-4)[:,:,None],0).astype(np.float32);p.a=na
        p.c=np.clip(p.c,0,1);return p
def monta(nome,partes,ordem,meta):
    os.makedirs(SAIDA,exist_ok=True);R=[];x=y=lin=0;L=1024
    for p in partes:
        ys,xs=np.where(p.a>.004);x0,x1,y0,y1=max(0,xs.min()-3),min(W*S,xs.max()+4),max(0,ys.min()-3),min(H*S,ys.max()+4);R.append([p,x0,y0,x1-x0,y1-y0])
    R.sort(key=lambda r:-r[4]);pos={}
    for r in R:
        if x+r[3]+4>L:x=0;y+=lin+4;lin=0
        pos[r[0].nome]=(x,y);x+=r[3]+4;lin=max(lin,r[4])
    HH=(y+lin+7)//4*4;A=np.zeros((HH,L,4),np.float32);N=np.zeros((HH,L,3),np.float32);N[:]=(.5,.5,1.);D=[]
    for p,x0,y0,w,h in R:
        a,b=pos[p.nome];sl=(slice(y0,y0+h),slice(x0,x0+w));A[b:b+h,a:a+w]=np.dstack([p.c[sl][:,:,::-1],p.a[sl]]);N[b:b+h,a:a+w]=p.n[sl]*.5+.5
        D.append('&"%s": [Rect2(%d, %d, %d, %d), Vector2(%.2f, %.2f), Vector2(%.2f, %.2f)]'%(p.nome,a,b,w,h,x0/S-OX,y0/S-OY,*p.pivo))
    # cor por baixo do transparente, para as bordas não escurecerem ao reduzir
    rgbk=A[:,:,:3].copy();rgbk[A[:,:,3]<.004]=np.array(INK)[::-1];A[:,:,:3]=rgbk
    cv2.imwrite(f'{SAIDA}/{nome}.png',(np.clip(A,0,1)*255+.5).astype(np.uint8));cv2.imwrite(f'{SAIDA}/{nome}_relevo.png',(np.clip(N[:,:,::-1],0,1)*255+.5).astype(np.uint8))
    open(f'{SAIDA}/{nome}.tres','w').write('[gd_resource type="Resource" script_class="DadosBoneco" format=3]\n\n[ext_resource type="Script" path="res://jogo/nucleo/dados_boneco.gd" id="1"]\n[ext_resource type="Texture2D" path="res://arte/personagens/%s.png" id="2"]\n[ext_resource type="Texture2D" path="res://arte/personagens/%s_relevo.png" id="3"]\n\n[sub_resource type="CanvasTexture" id="t"]\ndiffuse_texture = ExtResource("2")\nnormal_texture = ExtResource("3")\n\n[resource]\nscript = ExtResource("1")\ntextura = SubResource("t")\nescala = %d.0\npartes = {\n%s\n}\n%s\n'%(nome,nome,S,',\n'.join(D),'\n'.join('%s = Vector2(%.1f, %.1f)'%(k,*v) for k,v in meta.items())))
    # prévia da pose de descanso
    pr=np.zeros((H*S,W*S,4),np.float32);T={p.nome:p for p in partes}
    for n in ordem:
        ang=0;at=(0,0)
        if isinstance(n,tuple):n,at,ang=n
        p=T[n];M=cv2.getRotationMatrix2D(((OX+p.pivo[0])*S,(OY+p.pivo[1])*S),-math.degrees(ang),1);M[0,2]+=at[0]*S;M[1,2]+=at[1]*S
        q=cv2.warpAffine(np.dstack([p.c*p.a[:,:,None],p.a]),M,(W*S,H*S),flags=cv2.INTER_AREA);pr=q+pr*(1-q[:,:,3:])
    return pr
