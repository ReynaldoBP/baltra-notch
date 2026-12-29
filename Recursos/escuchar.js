// Revisa cada segundo lo que suena y escribe una línea solo si algo cambió. Termina solo si la isla se cierra.
// Uso: osascript -l JavaScript escuchar.js <vueltas> <ruta de Puente.framework>
ObjC.import('Foundation');
ObjC.bindFunction('getppid', ['int', []]);
function run(args) {
  const vueltas = Number(args[0]);
  $.NSBundle.bundleWithPath('/System/Library/PrivateFrameworks/MediaRemote.framework/').load;
  const R = $.NSClassFromString('MRNowPlayingRequest');
  const salida = $.NSFileHandle.fileHandleWithStandardOutput;
  const escribir = o => salida.writeData($(JSON.stringify(o) + '\n').dataUsingEncoding(4));
  const texto = v => v && !v.isNil() ? ObjC.unwrap(v) : null;
  let conArte = false;
  try { ObjC.import(args[1]); conArte = true; } catch (e) { }

  // La carátula se pide aparte y llega después, por eso va en su propia línea.
  function pedirCaratula(titulo) {
    if (!conArte) return;
    try {
      const p = $.NSClassFromString('MRPlaybackQueueRequest').alloc.initWithRange($.NSMakeRange(0, 1));
      p.artworkWidth = 600; p.artworkHeight = 600;
      $.MRMediaRemoteRequestNowPlayingPlaybackQueueForPlayer(p, R.localNowPlayingPlayerPath, $.NSOperationQueue.mainQueue.underlyingQueue, (cola, error) => {
        try {
          const d = cola.contentItems.objectAtIndex(0).artwork.imageData;
          const n = Number(d.length);
          if (titulo !== actual || !(n > tamano)) return;
          tamano = n;
          escribir({ caratulaDe: titulo, imagen: ObjC.unwrap(d.base64EncodedStringWithOptions(0)) });
        } catch (e) { }
      });
    } catch (e) { conArte = false; }
  }

  let antes = null, actual = null, arte = null, tamano = 0, desde = 0;
  for (let n = 0; n < vueltas && $.getppid() !== 1; n++) {
    const o = {};
    let id = null;
    try {
      const i = R.localNowPlayingItem.nowPlayingInfo;
      const v = k => i.valueForKey('kMRMediaRemoteNowPlayingInfo' + k);
      o.titulo = texto(v('Title'));
      if (o.titulo) {
        o.artista = texto(v('Artist')) || '';
        o.duracion = Number(texto(v('Duration')) || 0);
        o.segundos = Number(texto(v('ElapsedTime')) || 0);
        const f = v('Timestamp');
        o.fecha = f && !f.isNil() ? Number(f.timeIntervalSince1970) : 0;
        o.sonando = !!R.localIsPlaying;
        try {
          const c = R.localSupportedCommands, l = [];
          for (let j = 0; j < Number(c.count); j++) { const x = c.objectAtIndex(j); if (x.isEnabled !== false) l.push(Number(x.command)); }
          if (l.length) o.comandos = l.sort((a, b) => a - b);
        } catch (e) { }
        o.app = texto(R.localNowPlayingPlayerPath.client.bundleIdentifier) || '';
        id = o.titulo + '|' + (texto(v('ArtworkIdentifier')) || '');
      }
    } catch (e) { }
    const clave = JSON.stringify(o);
    if (clave !== antes) { antes = clave; escribir(o); }
    if (id !== arte) { arte = id; actual = o.titulo; tamano = 0; desde = n; }
    // Se repite un par de veces porque algunos reproductores mandan primero una miniatura.
    if (id && [0, 2, 6].includes(n - desde)) pedirCaratula(o.titulo);
    const fin = $.NSDate.dateWithTimeIntervalSinceNow(antes === '{}' ? 2 : 1);
    $.NSRunLoop.currentRunLoop.runUntilDate(fin);
    const falta = Number(fin.timeIntervalSinceNow);
    if (falta > 0) $.NSThread.sleepForTimeInterval(falta);
  }
}
