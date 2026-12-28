"""Trilha original de O Zelador. As partituras estão aqui embaixo, em texto;
os instrumentos vêm do banco livre GeneralUser GS (variável SF2)."""
import numpy as np,tinysoundfont,soundfile as sf,os,re,random
SF2=os.environ.get('SF2','/tmp/sf/GeneralUser-GS.sf2');O=os.environ.get('SAIDA','saida')+'/musica';os.makedirs(O,exist_ok=True);R=44100;rnd=random.Random(4)
N={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
def nota(s):
    m=re.match(r'([A-G])([#b]?)(-?\d)$',s);return N[m[1]]+{'#':1,'b':-1,'':0}[m[2]]+12*(int(m[3])+1)
AC={'':(0,4,7),'m':(0,3,7),'7':(0,4,7,10),'m7':(0,3,7,10)}
def acorde(s):
    m=re.match(r'([A-G][#b]?)(m7|m|7|)$',s);r=nota(m[1]+'3')%12;return r,AC[m[2]]
def vozes(s,centro,n=3):
    """notas do acorde perto de um centro"""
    r,i=acorde(s);t=sorted({p for o in range(1,8) for p in (12*o+r+k for k in i)},key=lambda p:abs(p-centro));return sorted(t[:n])
class Faixa:
    """guarda eventos [batida, duração, nota, força] de um instrumento"""
    def __init__(s,prog,vol=1.,pan=0.,banco=0,rever=.18):s.p,s.v,s.pan,s.b,s.rv,s.e=prog,vol,pan,banco,rever,[]
    def t(s,b,d,n,v=90):s.e.append((b,d,n,v));return s
    def mel(s,ini,txt,v=92,oit=0,leg=.92):
        b=ini
        for x in txt.replace('|',' ').split():
            q,d=x.split(':');d=float(d)
            if q!='r':s.t(b,d*leg,nota(q)+12*oit,v+(6 if (b-ini)%4<.01 else 0))
            b+=d
        return b-ini
def toca(faixas,bpm,batidas,cauda=2.5,laco=True,humano=.006):
    spb=60/bpm*R;n=int(round(batidas*spb));tot=n+int(cauda*R);sai=np.zeros((tot,2),np.float32);seco=np.zeros((tot,2),np.float32)
    for f in faixas:
        sy=tinysoundfont.Synth(samplerate=R,gain=-6);sid=sy.sfload(SF2);ch=9 if f.b==128 else 0
        sy.program_select(ch,sid,f.b,f.p,f.b==128) if f.b==128 else sy.program_select(ch,sid,f.b,f.p)
        ev=[]
        for b,d,k,v in f.e:
            a=int(max(0,b*spb+rnd.gauss(0,humano)*R));ev.append((a,1,k,int(np.clip(v+rnd.uniform(-7,7),1,127))));ev.append((a+int(max(.05,d*spb/R)*R),0,k,0))
        ev.sort(key=lambda e:(e[0],e[1]));pos=0;bl=[]
        for a,on,k,v in ev:
            a=min(a,tot)
            if a>pos:bl.append(np.frombuffer(bytes(sy.generate(a-pos)),np.float32).reshape(-1,2).copy());pos=a
            sy.noteon(ch,k,v) if on else sy.noteoff(ch,k)
        if pos<tot:bl.append(np.frombuffer(bytes(sy.generate(tot-pos)),np.float32).reshape(-1,2).copy())
        x=np.concatenate(bl)[:tot]*f.v;x=x*np.array([min(1,1-f.pan),min(1,1+f.pan)],np.float32);seco+=x;sai+=x*f.rv
    # sala de pedra: reverberação curta
    ir=np.random.default_rng(1).normal(0,1,(int(1.5*R),2)).astype(np.float32)*np.exp(-np.arange(int(1.5*R))/R*4.2)[:,None].astype(np.float32);k=int(.012*R);ir[:k]=0
    ir=np.cumsum(ir,0)*.0+ir;w=np.ones(6)/6
    for c in(0,1):ir[:,c]=np.convolve(ir[:,c],w,'same')
    ir/=np.sqrt((ir**2).sum(0));F=1<<int(np.ceil(np.log2(tot+len(ir))));molhado=np.stack([np.fft.irfft(np.fft.rfft(sai[:,c],F)*np.fft.rfft(ir[:,c],F),F)[:tot] for c in(0,1)],1)
    x=seco+molhado.astype(np.float32)*1.1
    if laco:y=x[:n].copy();r=x[n:];y[:len(r)]+=r;return y   # a cauda entra no começo: laço sem emenda
    return x
def grava(nome,camadas,alvo=.8,ganhos=None):
    """as camadas de uma música dividem o mesmo ganho, para somarem certo"""
    pico=np.abs(sum(camadas.values())).max()
    for k,x in camadas.items():
        x=np.tanh(x/pico*alvo*1.25)*.86;sf.write(f'{O}/{nome}{"_"+k if k else ""}.ogg',x,R,format='OGG',subtype='VORBIS');print(nome,k,round(len(x)/R,2),'s rms',round(float(np.sqrt((x**2).mean())),3))
BU,CX,HH,HA,PR,TA,TB,CB,SK,PD=36,38,42,46,51,45,41,49,70,54
# ================= quartinho: valsa assobiada
def quartinho():
    A='F F Gm C7 F Dm G7 C7 F F7 Bb Bbm F C7 F C7 Dm Dm A7 A7 Dm Dm G7 C7 F A7 Dm Bb F C7 F F'.split()
    mel='''A4:1 C5:1 F5:1 | E5:1.5 D5:.5 C5:1 | Bb4:1 D5:1 G5:1 | F5:1.5 E5:.5 Bb4:1 | A4:1 C5:1 A5:1 | G5:1 F5:1 D5:1 | B4:1 D5:1 F5:1 | E5:3
    C5:.5 D5:.5 C5:.5 A4:.5 F4:1 | A4:1 C5:1 Eb5:1 | D5:2 F5:1 | Db5:2 F5:1 | C5:1 A5:1 G5:1 | E5:1 D5:1 E5:1 | F5:3 | r:3
    D5:1 A4:1 D5:1 | F5:1.5 E5:.5 D5:1 | C#5:1 A4:1 C#5:1 | E5:3 | D5:1 F5:1 A5:1 | G5:1 F5:1 D5:1 | B4:1 D5:1 G5:1 | E5:2 C5:1
    A5:1.5 G5:.5 F5:1 | E5:1 C#5:1 E5:1 | F5:1 D5:1 A4:1 | Bb4:1 D5:1 F5:1 | C5:1 F5:1 A5:1 | G5:1 E5:1 C5:1 | F5:3 | r:3'''
    bx=Faixa(32,.95,0);ac=Faixa(21,.36,-.3);pz=Faixa(45,.55,.3);cl=Faixa(71,.42,.25);as_=Faixa(78,.3,-.05,rever=.35);vb=Faixa(11,.4,.4,rever=.4);sh=Faixa(0,.22,.2,128)
    for i,a in enumerate(A):
        b=i*3;r,_=acorde(a);g=36+(r-0)%12;g=g if g>=38 else g+0;bx.t(b,1.1,g if g<48 else g-12,92)
        if i%2:bx.t(b+2,.7,vozes(a,g+7,1)[0],60)
        for q in(1,2):
            for k in vozes(a,60):ac.t(b+q,.42,k,58 if q==1 else 50)
        if i>=16:
            for q,k in enumerate(vozes(a,72,3)):pz.t(b+q,.4,k,62)
        sh.t(b+1,.2,SK,40);sh.t(b+2,.2,SK,34)
        if i%4==3:
            for q,k in enumerate(vozes(a,82,3)):vb.t(b+q*.5,1.6,k,52)
    as_.mel(0,mel,84,1);cl.mel(48,' | '.join(mel.replace('\n','|').split('|')[0:]) if False else 'F4:3 | D4:2 F4:1 | E4:3 | G4:2 E4:1 | F4:3 | D4:2 A4:1 | G4:3 | G4:2 E4:1 | F4:3 | G4:2 E4:1 | D4:3 | F4:2 D4:1 | A4:2 F4:1 | Bb4:2 G4:1 | A4:3 | r:3',70)
    grava('quartinho',{'':toca([bx,ac,pz,cl,as_,vb,sh],134,96)})
# ================= masmorra: a mesma música vai de calma a tensa
AH='Dm Dm Gm A Dm Bb Gm A Dm F C Gm Bb C A A7 Gm Gm Dm Dm Eb Eb A A7'.split()
def masmorra():
    pz=Faixa(45,.8,-.15);ma=Faixa(12,.6,.3,rever=.3);fg=Faixa(70,.55,-.25,rever=.25);sh=Faixa(0,.3,.3,128)
    for i,a in enumerate(AH):
        b=i*4;r,iv=acorde(a);g=38+(r-2)%12;g=g-12 if g>47 else g
        for q,k in((0,0),(1.5,0),(2,7),(3,0),(3.5,iv[1])):pz.t(b+q,.4,g+k,92 if q==0 else 74)
        v=vozes(a,69,3)
        for q,k in((.5,0),(1,1),(1.5,2),(2.5,1),(3,2),(3.5,1)):ma.t(b+q,.4,v[k],62+(q%1==0)*8)
        for q in range(8):sh.t(b+q*.5,.1,SK,30+(q%2)*16)
    fg.mel(0,'D3:.5 r:.5 F3:.5 r:.5 A3:.5 G#3:.5 A3:1 | r:4 | G3:.5 r:.5 Bb3:.5 r:.5 D4:1 r:1 | C#4:.5 r:.5 A3:.5 r:.5 E3:1 r:1 | D3:.5 r:.5 F3:.5 r:.5 A3:.5 G#3:.5 A3:1 | Bb3:1.5 A3:.5 F3:1 r:1 | G3:.5 F3:.5 E3:.5 D3:.5 Bb2:1 r:1 | A2:2 r:2 | D4:.5 r:.5 A3:.5 r:.5 F3:1 r:1 | C4:1 A3:1 F3:1 r:1 | E3:.5 r:.5 G3:.5 r:.5 C4:1 r:1 | Bb3:1 A3:1 G3:1 r:1 | D4:1 Bb3:1 F3:1 r:1 | E3:1 G3:1 C4:1 r:1 | C#4:2 A3:1 r:1 | G3:.5 r:.5 E3:.5 r:.5 C#3:1 r:1 | G3:2 D3:1 r:1 | Bb3:2 A3:1 r:1 | F3:2 D3:1 r:1 | A3:3 G#3:1 | Bb3:1 G3:1 Eb3:1 r:1 | Bb3:1.5 C4:.5 Bb3:1 r:1 | A3:1 C#4:1 E4:1 r:1 | A3:2 r:2',82)
    calma=toca([pz,ma,fg,sh],140,96)
    dr=Faixa(0,1.05,0,128,.12);vc=Faixa(48,.62,.2,rever=.2);tb=Faixa(58,.8,0,rever=.2);cr=Faixa(6,.34,-.35,rever=.2)
    for i,a in enumerate(AH):
        b=i*4;r,iv=acorde(a);g=38+(r-2)%12;g=g-12 if g>43 else g
        for q,p,v in((0,BU,112),(1.5,BU,84),(2.5,BU,92),(1,CX,98),(3,CX,104),(3.75,CX,46)):dr.t(b+q,.1,p,v)
        for q in range(8):dr.t(b+q*.5,.1,HH if q!=7 else HA,58+(q%2==0)*16)
        if i%8==7:
            for q,p in enumerate((TA,TA,43,43,TB,TB,TB,TB)):dr.t(b+2+q*.25,.1,p,80+q*5)
        if i%8==0:dr.t(b,.1,CB,96)
        for q in range(8):vc.t(b+q*.5,.36,g+12+(0,0,iv[1],0,iv[2],0,iv[1],0)[q],84+(q%4==0)*18)
        for q,k in((0,0),(1.5,0),(2,0),(3,-5 if g-5>=33 else 7)):tb.t(b+q,.55,g+k,96)
        for q in(.5,1.5,2.5,3.5):
            for k in vozes(a,64):cr.t(b+q,.3,k,64)
    luta=toca([dr,vc,tb,cr],140,96)
    tr=Faixa(56,1.15,-.2,rever=.3);tn=Faixa(57,.85,.25,rever=.3);co=Faixa(48,.75,0,rever=.4);dr2=Faixa(0,.8,.15,128,.12);xi=Faixa(13,.7,.4,rever=.25)
    M='''D5:.75 E5:.25 F5:1 A5:1 G#5:1 | A5:1.5 F5:.5 D5:2 | G5:.75 A5:.25 Bb5:1 D6:1 Bb5:1 | A5:1.5 G5:.5 E5:1 C#5:1 | D5:.75 E5:.25 F5:1 A5:1 D6:1 | Bb5:1.5 A5:.5 F5:2 | G5:.5 F5:.5 E5:.5 D5:.5 Bb4:1 G5:1 | A5:3 r:1
    D6:1 A5:1 F5:1 D5:1 | C6:1.5 A5:.5 F5:2 | E5:.75 F5:.25 G5:1 C6:1 G5:1 | Bb5:1.5 A5:.5 G5:2 | D6:.75 C6:.25 Bb5:1 F5:1 D5:1 | E5:1 G5:1 C6:1 E6:1 | C#6:2 A5:1 E5:1 | G5:1 F5:1 E5:1 C#5:1
    G5:2 D5:1 G5:1 | Bb5:2 A5:1 G5:1 | F5:2 D5:1 F5:1 | A5:3 G#5:1 | Bb5:1 G5:1 Eb5:1 G5:1 | Bb5:1.5 C6:.5 Bb5:2 | A5:1 C#6:1 E6:1 C#6:1 | A5:2 r:2'''
    tr.mel(0,M,100,0,.85);xi.mel(0,M,72,1,.4)
    for i,a in enumerate(AH):
        b=i*4
        for k in vozes(a,55):tn.t(b,.4,k,92);tn.t(b+2.5,.35,k,84)
        for k in vozes(a,67):co.t(b,3.8,k,66)
        for q in range(16):dr2.t(b+q*.25,.05,PD if q%4==2 else SK,40+(q%4==0)*26)
        if i%4==3:dr2.t(b+3.5,.1,CB,70)
    tensao=toca([tr,tn,co,dr2,xi],140,96)
    grava('masmorra',{'calma':calma,'luta':luta,'tensao':tensao},.95)
# ================= chefe
def chefe():
    A='Em Em C B Em G Am B Am Am Em Em F F B B7 Em D C B Em D C B7'.split()
    dr=Faixa(0,.9,0,128,.12);ob=Faixa(48,.9,.15,rever=.2);tb=Faixa(58,.6,-.1,rever=.2);cv=Faixa(6,.8,-.35,rever=.25);ti=Faixa(47,.55,.1,rever=.3);og=Faixa(19,.32,0,rever=.4)
    for i,a in enumerate(A):
        b=i*4;r,iv=acorde(a);g=40+(r-4)%12;g=g-12 if g>45 else g
        for q in range(8):dr.t(b+q*.5,.1,BU if q%2==0 else HH,104 if q%2==0 else 64)
        for q in(1,3):dr.t(b+q,.1,CX,108)
        dr.t(b+3.5,.1,CX,60)
        if i%4==0:dr.t(b,.1,CB,100)
        if i%8==7:
            for q in range(8):dr.t(b+2+q*.25,.1,(TA,43,TB)[q*3//8],84+q*5)
        for q in range(8):ob.t(b+q*.5,.34,g+12+(0,0,12,0,iv[2],0,iv[1],iv[2])[q],88+(q%4==0)*20)
        for q in(0,1,2,2.5,3):tb.t(b+q,.4,g,96)
        for q,k in enumerate(vozes(a,76,3)+vozes(a,76,3)[::-1][:1]):[cv.t(b+q+z*.5,.3,k,66) for z in(0,)];cv.t(b+q+.5,.3,k-12,54)
        ti.t(b,.8,g+12 if g+12<50 else g,100);i%2 and ti.t(b+3.5,.4,g+12 if g+12<50 else g,84)
        for k in vozes(a,60):og.t(b,3.9,k,60)
    base=toca([dr,ob,tb,cv,ti,og],156,96)
    tr=Faixa(56,1.5,-.2,rever=.3);hn=Faixa(60,1.4,.2,rever=.35);vl=Faixa(48,1.3,0,rever=.3);ch=Faixa(52,1.,0,rever=.5)
    M='''E5:1.5 B4:.5 E5:1 G5:1 | F#5:1 E5:1 B4:2 | C5:1.5 G4:.5 C5:1 E5:1 | D#5:2 F#5:2 | E5:1.5 B4:.5 E5:1 B5:1 | A5:1 G5:1 D5:2 | C6:1 B5:1 A5:1 E5:1 | F#5:3 r:1
    A5:2 E5:1 A5:1 | C6:2 B5:1 A5:1 | G5:2 E5:1 G5:1 | B5:4 | C6:1 A5:1 F5:1 A5:1 | C6:2 D6:2 | D#6:2 B5:2 | F#5:1 A5:1 B5:1 D#6:1
    E6:2 D6:1 B5:1 | D6:2 A5:2 | C6:2 G5:1 E5:1 | B5:2 D#6:2 | E6:1 D6:1 B5:1 G5:1 | A5:1 F#5:1 D5:2 | C5:1 E5:1 G5:1 C6:1 | B5:2 r:2'''
    tr.mel(0,M,100,0,.88);hn.mel(0,M,92,-1,.9)
    for i,a in enumerate(A):
        for q in range(16):vl.t(i*4+q*.25,.2,vozes(a,76,3)[(0,1,2,1)[q%4]],58+(q%4==0)*20)
        for k in vozes(a,64):ch.t(i*4,3.9,k,70)
    grava('chefe',{'base':base,'furia':toca([tr,hn,vl,ch],156,96)},.95)
# ================= vinhetas
def vinhetas():
    a=Faixa(56,.7,-.2,rever=.3);b=Faixa(57,.6,.2,rever=.3);d=Faixa(0,1,0,128);t=Faixa(58,.8)
    a.mel(0,'D5:.5 F5:.5 A5:.5 D6:1.5 C6:.5 D6:2.5',104);b.mel(0,'A4:.5 D5:.5 F5:.5 F#5:1.5 E5:.5 F#5:2.5',94);t.mel(0,'D3:1 A2:.5 D3:1.5 A2:.5 D2:2.5',100)
    [d.t(q,.1,CX,90) for q in(0,.5,1)];d.t(1.5,.1,CB,110);d.t(3.5,.1,CB,110);d.t(3.5,.1,BU,110);grava('vitoria',{'':toca([a,b,d,t],140,7,2.,False)},.85)
    a=Faixa(57,.8,0,rever=.35);t=Faixa(58,.8,rever=.3);a.mel(0,'D4:1 C#4:1 C4:1 B3:3.5',100);t.mel(0,'D3:1 C#3:1 C3:1 B2:3.5',96);grava('derrota',{'':toca([a,t],112,7,2.,False)},.8)
    v=Faixa(11,.8,rever=.4);g=Faixa(9,.5,rever=.4);v.mel(0,'A5:.33 D6:.33 F#6:.34 A6:1.5',96);g.mel(0,'A5:.33 D6:.33 F#6:.34 A6:1.5',70);grava('feito',{'':toca([v,g],130,3,1.6,False)},.7)
if __name__=='__main__':quartinho();masmorra();chefe();vinhetas()
