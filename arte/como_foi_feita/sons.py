"""Monta os efeitos do jogo em camadas: estalo, corpo e peso. As gravações são
CC0 (Kenney e OpenGameArt/Freesound, reunidas no pacote npm game-sound-effects)."""
import numpy as np,soundfile as sf,subprocess,glob,os,sys
F=os.environ.get('SONS','/tmp/npa/package/public/sounds');O=os.environ.get('SAIDA','saida')+'/sons';os.makedirs(O,exist_ok=True);R=44100
for f in glob.glob(O+'/*.ogg'):os.remove(f)
cache={}
def le(f):
    if f not in cache:
        x=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f,'-ac','1','-ar',str(R),'-f','f32le','-'],capture_output=True).stdout,np.float32).copy();a=np.abs(x)
        if a.max()>0:i=int(np.argmax(a>a.max()*.04));x=x[max(0,i-60):]/a.max()
        cache[f]=x
    return cache[f]
def tom(x,p):n=int(len(x)/p);return np.interp(np.arange(n)*p,np.arange(len(x)),x).astype(np.float32)
def sub(f0,f1,d,forma=2.2):
    n=int(d*R);k=np.linspace(0,1,n);fase=2*np.pi*np.cumsum(f0*(f1/f0)**k)/R;return (np.sin(fase)*(1-k)**forma).astype(np.float32)
def corta(x,d,some=.35):
    n=min(len(x),int(d*R));x=x[:n].copy();m=int(n*some);x[n-m:]*=np.linspace(1,0,m)**1.5;return x
def baixo(x,fc):
    X=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/R);return np.fft.irfft(X/np.sqrt(1+(f/fc)**4),len(x)).astype(np.float32)
def alto(x,fc):
    X=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/R);return np.fft.irfft(X*(f/fc)**2/np.sqrt(1+(f/fc)**4),len(x)).astype(np.float32)
def som(nome,n,camadas,pico=.8,sat=1.4):
    """camada: (padrão ou vetor, ganho, tom, duração, atraso em segundos)"""
    for v in range(n):
        partes=[]
        for c in camadas:
            q,g,t,d,at=(list(c)+[1,1,9,0][len(c)-1:])[:5]
            if isinstance(q,str):
                L=sorted(glob.glob(f'{F}/{q}.mp3'));assert L,q;x=le(L[(v*3+len(partes))%len(L)])
            else:x=q
            x=corta(tom(x,t*(1+.035*((v*2)%n-(n-1)/2)/max(1,n))),d)*g;partes.append(np.concatenate([np.zeros(int(at*R),np.float32),x]))
        y=np.zeros(max(map(len,partes)),np.float32)
        for x in partes:y[:len(x)]+=x
        y=np.tanh(y/np.abs(y).max()*sat);y=y/np.abs(y).max()*pico;y[-200:]*=np.linspace(1,0,200);sf.write(f'{O}/{nome}_{v}.ogg',y,R,format='OGG',subtype='VORBIS')
I='impact-sounds/';G='opengameart/';K='rpg-audio/'
som('pancada',5,[(I+'impactPunch_heavy_*',1.,1.0,.3),(I+'impactWood_heavy_*',.55,.9,.22),(I+'impactGeneric_light_*',.3,1.3,.1),(sub(150,48,.16),.95)],.85,1.9)
som('pancada_forte',5,[(I+'impactPunch_heavy_*',1.,.82,.42),(I+'impactMetal_heavy_*',.35,.7,.4),(I+'impactPlank_medium_*',.6,.75,.3),(sub(130,36,.32),1.25)],.95,2.4)
som('bloqueio',4,[(I+'impactPlate_heavy_*',.9,1.15,.4),(I+'impactMetal_medium_*',.7,1.1,.35),(sub(200,120,.08),.4)],.7)
som('parede',4,[(I+'impactMining_*',.9,.95,.3),(I+'impactSoft_heavy_*',.6,.9,.25),(sub(110,55,.12),.6)],.65)
som('arremesso',3,[(G+'whoosh-*',1.,1.25,.35),(sub(170,90,.1),.3)],.55)
som('chamar',3,[(G+'whoosh-*',.8,1.6,.3),('interface-sounds/pluck_00*',.4,1.4,.25)],.5)
som('pegar',3,[(I+'impactWood_medium_*',.9,1.05,.18),(K+'handleSmallLeather*',.6,1.1,.2),(sub(190,95,.09),.6)],.7)
som('vassoura',4,[(G+'whoosh-*',.8,1.05,.28),(G+'leaves-*',.5,1.5,.22)],.5)
som('esquiva',3,[(K+'cloth*',.9,1.2,.25),(G+'whoosh-*',.45,1.7,.22)],.42)
som('golpe',3,[(K+'knifeSlice*',.8,1.,.3),(G+'whoosh-*',.5,1.2,.25)],.5)
som('dano',3,[(I+'impactPunch_medium_*',1.,.8,.35),(I+'impactGlass_medium_*',.28,.7,.3),(sub(200,48,.3),1.)],.85,1.8)
som('expulso',4,[(G+'pop-*',.9,.95,.25),(G+'whoosh-*',.55,.8,.45),(I+'impactSoft_medium_*',.6,.9,.25)],.65)
som('ricochete',4,[(I+'impactMining_*',.7,1.25,.2),(I+'impactPlate_light_*',.7,1.1,.35),(sub(240,130,.08),.4)],.62)
som('portal',3,[(G+'portal-*',.8,1.3,.6),('digital-audio/phaseJump*',.25,1.,.3)],.5)
som('fogo',3,[(G+'campfire-*',.9,.9,1.1),('freesound/matchstick-*',.7,.7,.5),(G+'whoosh-*',.6,.6,.6),(sub(90,45,.3),.6)],.7)
som('sino',3,[(I+'impactBell_heavy_*',1.,.72,1.8),(I+'impactBell_heavy_*',.35,1.44,1.2)],.75,1.2)
som('estatua',3,[(G+'ground_slam-*',1.,.9,.8),(I+'impactMining_*',.7,.7,.5),(sub(90,30,.45),1.1)],.92,2.)
som('raio',3,[(G+'electric-1',.9,1.2,.3),('digital-audio/zap*',.35,.9,.25),(I+'impactMetal_light_*',.4,1.6,.15)],.55)
som('desarme',2,[(K+'metalLatch',.9,.8,.35),(G+'wrench-*',.6,.8,.35)],.6)
som('conserto',2,[(G+'hammer-*',.8,1.1,.35),('interface-sounds/confirmation_00*',.35,1.,.5)],.6)
som('flecha',3,[(G+'arrow-*',1.,1.,.4),(G+'whoosh-*',.35,1.8,.2)],.55)
som('luz',3,[('interface-sounds/glass_00*',.6,.8,.35),(G+'magic-*',.5,1.4,.4)],.42)
som('melhoria',1,[(K+'bookFlip2',.5,1.,.4),(G+'chime-1',.8,1.,1.2),('interface-sounds/confirmation_001',.4,1.,.6)],.6,1.2)
som('pousar',3,[(I+'impactWood_heavy_*',.9,.85,.2),(I+'impactSoft_medium_*',.6,.9,.2)],.55)
som('fuga',2,[(G+'whoosh-*',.6,.8,.5),('digital-audio/lowDown',.35,1.2,.5)],.5)
som('foco',3,[('ui-audio/rollover*',.8,1.,.1),(I+'impactWood_light_*',.35,1.3,.08)],.24,1.1)
som('porta',2,[(K+'doorOpen_*',1.,.8,.9),(K+'creak*',.5,.8,.8),(I+'impactWood_heavy_*',.8,.6,.4),(sub(80,40,.3),.7)],.8)
som('moeda',4,[(I+'impactMetal_light_*',.45,1.9,.15),(K+'handleCoins*',.7,1.4,.22)],.36)
som('compra',2,[(G+'cash-1',.8,1.,.9),(K+'handleCoins*',.5,1.,.4)],.6)
som('magia',3,[(G+'magic-*',.9,1.05,.8)],.5)
som('bolha',3,[(G+'bubbles-*',.5,1.4,.35),(G+'pop-*',.8,1.5,.2)],.55)
som('ralo',2,[(G+'toilet_flush-*',.8,1.1,1.5),(G+'water_flow-*',.4,.8,1.2)],.6)
som('mola',3,[(G+'spring-*',1.,1.05,.6),(sub(160,320,.1),.4)],.6)
som('carimbo',3,[('freesound/gavel-1',.7,.9,.3),(I+'impactPlank_medium_*',.8,.8,.25),(K+'bookClose',.6,.8,.3),(sub(110,48,.18),.9)],.8,1.8)
som('miau',2,[(G+'cat-*',1.,1.,1.2)],.6,1.1)
som('passo',5,[(I+'footstep_concrete_*',1.,1.,.14)],.2,1.)
som('quebra',4,[(I+'impactWood_heavy_*',1.,1.15,.3),(I+'impactPlank_medium_*',.8,1.3,.25),(I+'impactGlass_light_*',.3,.9,.3)],.65,1.6)
som('explosao',3,[(G+'ground_slam-*',1.,.7,1.1),(G+'campfire-*',.6,.6,.8),(G+'whoosh-*',.5,.5,.6),(sub(120,26,.6),1.5)],.95,2.6)
som('espinho',3,[(K+'knifeSlice*',.8,1.5,.18),(I+'impactMetal_light_*',.6,1.5,.18),(I+'impactPlate_light_*',.4,1.3,.2)],.45)
som('corte',4,[(G+'whoosh-*',1.,1.45,.26),(K+'knifeSlice*',.55,1.15,.22),(sub(210,110,.08),.25)],.52)
som('rodo',3,[(G+'whoosh-*',.9,.85,.5),(K+'cloth*',.6,.8,.35),(G+'water_flow-*',.35,1.4,.45),(sub(140,60,.2),.5)],.65)
som('prego',5,[(I+'impactMetal_medium_*',.7,1.7,.09),(G+'pop-*',.6,1.8,.09),(I+'impactPunch_medium_*',.6,1.6,.09),(sub(240,90,.06),.7)],.5,1.8)
som('ima',3,[('interface-sounds/pluck_00*',.4,.7,.3),(G+'whoosh-*',.7,1.7,.35),('digital-audio/phaseJump*',.3,.8,.35),(sub(80,200,.25),.4)],.55)
som('ploc',4,[(G+'pop-*',1.,.62,.25),(G+'bubbles-*',.3,.8,.2),(sub(260,90,.1),.8)],.72,1.6)
som('grito',3,[(G+'roar-*',1.,.95,1.2),(G+'ground_slam-*',.5,.8,1.),(K+'creak*',.7,.42,.9),(I+'impactBell_heavy_*',.35,.4,1.2),(sub(150,40,.8),1.1)],.9,2.4)
print(len(glob.glob(O+'/*.ogg')),'arquivos');T=0
for f in sorted(glob.glob(O+'/*_0.ogg')):
    x,_=sf.read(f);T+=1;S=np.abs(np.fft.rfft(x))**2;fr=np.fft.rfftfreq(len(x),1/R);print(os.path.basename(f)[:-6],'%.2fs'%(len(x)/R),'ataque %dms'%(np.argmax(np.abs(x))/R*1000),'grave %.0f%%'%(100*S[fr<150].sum()/S.sum()),end=' | ')
