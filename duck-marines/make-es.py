import os,shutil,re,json,zipfile,hashlib
base=os.path.expanduser('~/workspace/duckmarines')
es=os.path.join(base,'port-es')
if os.path.exists(es): shutil.rmtree(es)
shutil.copytree(os.path.join(base,'port'),es)
os.rename(os.path.join(es,'duckmarines'),os.path.join(es,'duckmarines-es'))
os.rename(os.path.join(es,'DuckMarines.sh'),os.path.join(es,'DuckMarinesES.sh'))
# launcher paths
p=os.path.join(es,'DuckMarinesES.sh'); t=open(p).read().replace('duckmarines','duckmarines-es').replace('Duck Marines PortMaster (Smok) v1','Duck Marines ES PortMaster (Smok) v1')
open(p,'w').write(t)
tr={
'"START GAME"':'"JUGAR"','"OPTIONS"':'"OPCIONES"','"QUIT"':'"SALIR"','"BACK"':'"VOLVER"',
'"CONTINUE"':'"SEGUIR"','"LEAVE"':'"FUERA"','"SELECT A LEVEL"':'"ELIGE UN MAPA"',
'"ADVANCED SETTINGS"':'"AJUSTES AVANZADOS"','"PAUSE"':'"PAUSA"','"RESTART"':'"REINICIAR"',
'"SELECT LEVEL"':'"ELIGE MAPA"','"REMATCH"':'"REVANCHA"','"EXIT"':'"SALIR"',
'"SHOW GRAPH"':'"VER GRAFICA"','"SHOW BARS"':'"VER BARRAS"','"DEFAULTS"':'"DEFECTO"',
'"ROUND TIME"':'"TIEMPO DE RONDA"','"DUCKS PER MINUTE"':'"PATOS POR MINUTO"',
'"PREDATOR PCT."':'"% DEPREDADORES"','"GOLD DUCK PCT."':'"% PATOS DORADOS"',
'"PINK DUCK PCT."':'"% PATOS ROSAS"','"ARROWS PER PLAYER"':'"FLECHAS POR JUGADOR"',
'"PREDATORS EAT DUCKS"':'"DEPREDADORES COMEN PATOS"','"MINI GAMES ENABLED"':'"MINIJUEGOS"',
'"CANCEL"':'"CANCELAR"','"LOAD"':'"CARGAR"','"DELETE"':'"BORRAR"','"SAVE"':'"GUARDAR"',
'"OKAY"':'"VALE"','"DUCK RUSH"':'"ESTAMPIDA DE PATOS"','"PREDATOR RUSH"':'"ESTAMPIDA DEPREDADORA"',
'"FREEZE TIME"':'"CONGELACION"','"SWITCH"':'"INTERCAMBIO"','"PREDATORS"':'"DEPREDADORES"',
'"VACUUM"':'"ASPIRADORA"','"SPEED UP"':'"ACELERA"','"SLOW DOWN"':'"FRENA"',
'"DUCK DASH"':'"CARRERA DE PATOS"','"ESCAPE"':'"ESCAPA"','"DUCK BEAT"':'"RITMO DE PATOS"',
'"TIME UP"':'"FIN DEL TIEMPO"',
'"YOU + 3 CPU BOTS - A: CONTINUE (click stars = AI level)"':'"TU + 3 BOTS CPU - A: SEGUIR (estrellas = nivel IA)"',
'"PLAYER "':'"JUGADOR "','"AI "':'"IA "','"CUSTOM: "':'"PROPIO: "',
'"MUSIC VOLUME: "':'"VOLUMEN MUSICA: "','"SOUND VOLUME: "':'"VOLUMEN EFECTOS: "',
'"Stick/D-pad cursor - A confirm - Start pause - Select+Start exit"':'"Stick/cruceta cursor - A confirmar - Start pausa - Select+Start salir"',
'"MUSIC: UncleBibby':'"MUSICA: UncleBibby',
}
# accents: joystix has glyphs, use proper accents in a few
tr['"VER GRAFICA"']='"VER GRÁFICA"'; tr['"CONGELACION"']='"CONGELACIÓN"'
tr['"TU + 3 BOTS CPU - A: SEGUIR (estrellas = nivel IA)"']='"TÚ + 3 BOTS CPU - A: SEGUIR (estrellas = nivel IA)"'
tr['"VOLUMEN MUSICA: "']='"VOLUMEN MÚSICA: "'; tr['"MUSICA: UncleBibby']='"MÚSICA: UncleBibby'
count=0
for root,dirs,files in os.walk(os.path.join(es,'duckmarines-es','gamedata')):
    for f in files:
        if not f.endswith('.lua'): continue
        fp=os.path.join(root,f); t=open(fp,encoding='utf-8',errors='ignore').read(); o=t
        for a,b in tr.items():
            if a in t: count+=t.count(a); t=t.replace(a,b)
        if t!=o: open(fp,'w',encoding='utf-8').write(t)
print('replacements',count)

# acortar textos anchos para joystix
def _sub(f,a,b):
    p=os.path.join(es,'duckmarines-es','gamedata',f); s=open(p,encoding='utf-8').read()
    if a in s: open(p,'w',encoding='utf-8').write(s.replace(a,b))
_sub('mainMenuState.lua','MÚSICA: UncleBibby, RoccoW, Rolemusic, Multifaros, congusbongus (CC)','MÚSICA CC: UncleBibby, RoccoW, Rolemusic')
_sub('mainMenuState.lua','Stick/cruceta cursor - A confirmar - Start pausa - Select+Start salir','Stick cursor - A confirmar - Start pausa')
_sub('inputSelectState.lua','TÚ + 3 BOTS CPU - A: SEGUIR (estrellas = nivel IA)','TÚ + 3 BOTS (estrellas = nivel IA)')
_sub('optionsState.lua','VOLUMEN MÚSICA: ','MÚSICA: ')
_sub('optionsState.lua','VOLUMEN EFECTOS: ','EFECTOS: ')

# font: singleday has no latin accents -> joystix for all in ES
rp=os.path.join(es,'duckmarines-es','gamedata','resmgr.lua'); t=open(rp).read()
t=t.replace('res/fonts/singleday-regular/18938.ttf','res/images/fonts/joystix.ttf')
open(rp,'w').write(t)
# port.json
pj=os.path.join(es,'port.json'); d=json.load(open(pj))
d['name']='duckmarines-portmaster-v1-es.zip'; d['items']=['DuckMarinesES.sh','duckmarines-es']
d['attr']['title']='Duck Marines ES'
d['attr']['desc']='Remake libre de ChuChu Rocket de Tangram Games, en español: guía los patos a tu submarino con flechas y desvía a los depredadores. Tú contra 3 bots CPU (nivel de IA por hueco), 20 mapas, eventos y minijuegos. Fork libre de glitchapp (LÖVE 11) con música CC. Código zlib, assets CC BY-SA 4.0.'
d['attr']['inst']='Listo para jugar. Stick izquierdo/cruceta cursor, A confirmar, flechas por posición física: X arriba, A derecha, B abajo, Y izquierda. Start pausa, Select+Start salir. 700x442 encajado en 640x480. Sin conexión, solo contra bots.'
json.dump(d,open(pj,'w'),indent=2,ensure_ascii=False)
# README ES
readme=open(os.path.join(es,'README.md')).read() if os.path.exists(os.path.join(es,'README.md')) else ''
open(os.path.join(es,'README.md'),'w').write('# Duck Marines ES v1 para PortMaster\n\nVersión en español del port de Smok. Tú contra 3 bots CPU: guía los patos a tu submarino con flechas y desvía a los depredadores azules.\n\nControles: stick izquierdo/cruceta cursor · A confirmar · flechas por posición física X arriba, A derecha, B abajo, Y izquierda · Start pausa · Select+Start salir.\n\nInstalación: copia el zip en ports/autoinstall y abre PortMaster.\n\nLicencias: código zlib, assets CC BY-SA 4.0 © Tangram Games; fork libre LÖVE 11 de glitchapp con música CC de UncleBibby, RoccoW, Rolemusic, Multifaros y congusbongus. Juego original: https://tangramgames.dk/games/duckmarines/\n')
zpath=os.path.join(base,'duckmarines-portmaster-v1-es.zip')
with zipfile.ZipFile(zpath,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    for root,dirs,files in os.walk(es):
        dirs.sort()
        for f in sorted(files):
            fp=os.path.join(root,f); rel=os.path.relpath(fp,es)
            zi=zipfile.ZipInfo(rel,date_time=(2026,12,26,18,0,0)); zi.compress_type=zipfile.ZIP_DEFLATED
            zi.external_attr=((0o755 if rel.endswith('.sh') else 0o644)&0xFFFF)<<16
            z.writestr(zi,open(fp,'rb').read())
data=open(zpath,'rb').read(); print(len(data),hashlib.md5(data).hexdigest(),hashlib.sha256(data).hexdigest())
