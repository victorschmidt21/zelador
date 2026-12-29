import cv2,numpy as np,glob
O='/root/arte/saida/';b=cv2.imread(O+'menu_fundo.webp').astype(np.float32)
def cola(b,a,x,y,e=1.):
    a=a.astype(np.float32)
    if e!=1:a=cv2.resize(a,None,fx=e,fy=e,interpolation=cv2.INTER_AREA)
    x,y=int(x),int(y);h,w=a.shape[:2];x0,y0=max(x,0),max(y,0);x1,y1=min(x+w,b.shape[1]),min(y+h,b.shape[0]);s=a[y0-y:y1-y,x0-x:x1-x];k=s[:,:,3:]/255;b[y0:y1,x0:x1]=b[y0:y1,x0:x1]*(1-k)+s[:,:,:3]*k
R=lambda n:cv2.imread(O+n,-1)
cola(b,R('menu_herois.png'),2*535,2*240);cola(b,R('menu_zelador.png'),2*684,2*92,.95);cola(b,R('menu_frente.png'),-80,2*290);cola(b,R('menu_letreiro.png'),2*14,-6,.94)
for i in range(4):cola(b,R('ui/botao_foco.png' if i==0 else 'ui/botao.png'),2*60,2*(300+i*64))
cv2.imwrite('/tmp/m.png',cv2.resize(b,(1300,758),interpolation=cv2.INTER_AREA))
f=np.full((760,1300,3),(95,75,85),np.float32);x=8
for i,n in enumerate(sorted(glob.glob(O+'ui/icone_*.png'))):cola(f,cv2.imread(n,-1),8+i%7*184,8+i//7*190,.9)
cola(f,R('ui/etiqueta.png'),10,390,.52);cola(f,R('ui/papel.png'),330,400,.5);cola(f,R('ui/selo.png'),830,400,.8);cola(f,R('ui/coracao.png'),1000,400);cola(f,R('ui/coracao_vazio.png'),1100,400);cola(f,R('ui/mira.png'),1000,520);cola(f,R('ui/cursor.png'),1080,520);cola(f,R('tocha.png'),1200,400);cola(f,R('ui/faixa.png'),330,660);cola(f,R('ui/botao_morto.png'),830,600,.7)
cv2.imwrite('/tmp/u.png',f)
