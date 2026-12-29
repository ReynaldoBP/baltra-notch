<div align="center">

<img src="docs/icono.png" width="128" alt="Ícono de Baltra Notch">

# Baltra Notch

**Aterriza en tu notch.**

Una isla dinámica gratis y de código abierto para el notch de tu MacBook: música, calendario, temporizador y archivos, a un movimiento del mouse.

[English](README.md) · **Español**

https://github.com/user-attachments/assets/f6fbf129-c1a7-4190-877a-37c8cf2c700c

</div>

## Qué puedes hacer

- **Música de cualquier app o página**, incluido YouTube Music en el navegador: carátula, barra para adelantar y controles.
- **Calendario** con aviso 10 minutos antes de cada evento y al empezar.
- **Temporizador** con pausa y sonido.
- **Bandeja de archivos:** suéltalos en el notch y arrástralos luego a otra app. Nunca los mueve ni los borra.
- **Hora, fecha y batería** de un vistazo.
- **Privada:** sin internet, sin cuentas y sin rastreo.

| Música | Calendario |
|---|---|
| ![Música](docs/imagenes/es/musica.png) | ![Calendario](docs/imagenes/es/calendario.png) |

![Baltra Notch en acción](docs/imagenes/es/demo.gif)

Las imágenes usan datos de ejemplo. La app está en español e inglés, según el idioma de tu Mac.

## Requisitos

Una MacBook con notch y chip Apple (MacBook Pro de 14" o 16" de 2021 en adelante, o MacBook Air M2 en adelante), con **macOS 15 o superior**. Hasta ahora probada en una MacBook Pro con macOS 27.

No funciona en Mac sin notch, Mac con Intel, Windows ni Linux.

## Instalación

1. Descarga el `.dmg` desde [Releases](../../releases/latest).

   <img src="docs/imagenes/es/paso-1.png" width="420" alt="Paso 1">

2. Ábrelo y arrastra **Baltra Notch** a **Aplicaciones**.

   <img src="docs/imagenes/es/paso-2.png" width="420" alt="Paso 2">

3. Abre la app desde **Aplicaciones**. macOS dirá *No se abrió «Baltra Notch»* porque Apple no la ha verificado. Pulsa **Listo** (no *Mover al basurero*).

   <img src="docs/imagenes/es/paso-3.png" width="420" alt="Paso 3">

4. Ve a **Ajustes del Sistema → Privacidad y seguridad** y baja hasta **Seguridad**.
5. Junto al mensaje sobre Baltra Notch, pulsa **Abrir de todos modos** y confirma con Touch ID o tu contraseña. Si sale otra ventana, vuelve a confirmar.

   <img src="docs/imagenes/es/paso-4.png" width="640" alt="Paso 4">

   **Este es el paso más importante:** sin él, la app no abre.


Solo se hace la primera vez. Las imágenes son ilustraciones; en tu Mac pueden verse un poco distintas.

Pasa el mouse por el notch o pulsa `⌃⌥I`. Las opciones y Salir están en los tres puntos. El permiso del calendario solo se pide si quieres ver tus eventos.

## Compilar desde el código

Solo hacen falta las herramientas de línea de comandos de Apple (`xcode-select --install`), no Xcode.

```bash
./scripts/compilar.sh --instalar   # probar, compilar e instalar
./scripts/probar.sh                # solo las pruebas
./scripts/empaquetar.sh            # crear el .dmg
```

Estructura: `Fuentes/App` (arranque y control), `Fuentes/Modelos` (datos), `Fuentes/Servicios` (conexión con macOS), `Fuentes/Vistas` (una pantalla por archivo), `Pruebas` (pruebas).

### Para tener en cuenta

- La música usa **MediaRemote**, una interfaz privada de macOS a la que se llega con `osascript`. Una actualización podría romperla; el resto seguiría funcionando. También impide publicarla en la Mac App Store.
- **Sin Xcode no existe `@State`:** el estado de las vistas vive en `Estado` o en el servicio que corresponda.
- La firma es temporal, así que macOS puede volver a pedir el permiso del calendario tras actualizar.

## Licencia

[GPL-3.0](LICENSE) © 2026 ReynaldoBP

Baltra Notch es un proyecto independiente, sin relación con Apple. *Dynamic Island* y *MacBook* son marcas de Apple Inc.
