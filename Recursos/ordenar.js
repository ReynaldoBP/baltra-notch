// Envía una orden al reproductor.
// Uso: osascript -l JavaScript ordenar.js <código> [segundo]
function run(a) {
  ObjC.import('Foundation');
  $.NSBundle.bundleWithPath('/System/Library/PrivateFrameworks/MediaRemote.framework/').load;
  ObjC.bindFunction('MRMediaRemoteSendCommand', ['bool', ['int', 'id']]);
  ObjC.bindFunction('MRMediaRemoteSetElapsedTime', ['void', ['double']]);
  if (a[0] === '24') $.MRMediaRemoteSetElapsedTime(Number(a[1]));
  else $.MRMediaRemoteSendCommand(Number(a[0]), $());
  // La orden sale en segundo plano: si el proceso termina enseguida, se pierde.
  $.NSRunLoop.currentRunLoop.runUntilDate($.NSDate.dateWithTimeIntervalSinceNow(0.5));
}
