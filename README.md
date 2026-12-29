# Baltra Notch 🏝️

**Aterriza en tu notch.** *Your notch, now an island.*

Una isla dinámica para el notch de la MacBook: tu música, calendario, temporizador y archivos, a un movimiento del mouse. No necesita internet: nada sale de tu Mac.

![Inicio](docs/imagenes/inicio.png)

## Qué puedes hacer

- **Controlar la música** de cualquier app o página, incluido YouTube Music en el navegador: carátula, barra para adelantar y botones.
- **Ver tu calendario** y recibir un aviso 10 minutos antes de cada evento y al empezar.
- **Usar un temporizador** con pausa y aviso sonoro.
- **Dejar archivos a mano** en la bandeja para arrastrarlos a otra app. Nunca los mueve ni los borra.
- **Mirar la hora, la fecha y la batería.**

| Música | Calendario |
|---|---|
| ![Música](docs/imagenes/musica.png) | ![Calendario](docs/imagenes/calendario.png) |

![Temporizador](docs/imagenes/tiempo-corriendo.png)

Las imágenes usan datos de ejemplo.

## ¿Funciona en mi Mac?

| Equipo | ¿Funciona? |
|---|---|
| MacBook Pro de 14" y 16" con chip Apple (2021 en adelante) | Sí |
| MacBook Air con notch (M2 en adelante) | Sí |
| MacBook sin notch, iMac, Mac mini y Mac Studio | No |
| Mac con procesador Intel | No |
| Windows y Linux | No |

Necesita **macOS 15 o superior**. Hasta ahora solo se ha probado en una MacBook Pro con macOS 27.

La interfaz está en español.

## Instalación

Por ahora se compila desde el código. Hacen falta las herramientas de línea de comandos de Apple (`xcode-select --install`); no hace falta Xcode.

```bash
./scripts/compilar.sh --instalar
```

Corre las pruebas, compila, reemplaza `/Applications/Baltra Notch.app` y la abre.

## Uso

| Acción | Cómo |
|---|---|
| Abrir | Pasar el mouse por el notch, o `⌃⌥I` |
| Guardar un archivo | Arrastrarlo hasta el notch |
| Opciones y salir | Los tres puntos de la isla abierta |
| Apertura al encender | En los tres puntos, o `BaltraNotch --inicio si\|no\|estado` |

En reposo muestra lo primero que haya: temporizador, evento cercano, música, o el día y la batería.

## Privacidad

No se conecta a internet. Solo guarda la preferencia «Mostrar siempre»; la bandeja se vacía al cerrar la app. El único permiso que pide es el calendario, y solo lo lee.

## Desarrollo

```bash
./scripts/probar.sh
```

Corre las pruebas con clics simulados y datos inventados. No toca la música ni el calendario reales.

Para guardar una imagen de cada estado de la isla y revisar cambios de diseño:

```bash
./scripts/compilar.sh && mkdir -p build/capturas && "build/Baltra Notch.app/Contents/MacOS/BaltraNotch" --captura build/capturas
```

### Estructura

```
Fuentes/
  App/        Arranque, ventana, estado y Controlador (une todo)
  Modelos/    Datos simples: Cancion, Evento, Bandeja, tipos
  Servicios/  Conexión con macOS: batería, música, calendario, temporizador, atajo
  Vistas/     Una pantalla por archivo, y los componentes comunes
Recursos/     Info.plist y los guiones que hablan con el reproductor
Pruebas/      Pruebas automáticas
scripts/      Compilar, instalar y probar
docs/         Imágenes de este README
```

Los servicios publican sus cambios, `Controlador` decide qué hacer y las vistas solo dibujan.

### Para tener en cuenta

- **Sin Xcode no existe `@State`.** El estado de las vistas vive en `Estado` o en el servicio que corresponda.
- **La música usa MediaRemote**, que no es una interfaz pública. Apple solo responde a sus propios programas, por eso se consulta con `osascript` (`escuchar.js` y `ordenar.js`). Una actualización de macOS podría cerrarla; el resto seguiría funcionando. También impide publicarla en la App Store.
- **`ordenar.js` espera medio segundo antes de terminar.** Si sale enseguida, la orden se pierde.
- **`Puente.framework` no tiene código:** solo describe a `osascript` la función que entrega la carátula.
- **La firma es temporal.** macOS puede volver a pedir el permiso del calendario después de cada compilación.

---

Baltra Notch es un proyecto independiente, sin relación con Apple. *Dynamic Island* y *MacBook* son marcas de Apple Inc.
