# Colored Pencils — tema para Omarchy

[English](README.md) · **Español** · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

![Escritorio Colored Pencils](screenshots/light/desktop.jpg)

```bash
omarchy theme install https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme
```

Un tema claro de lápices de colores dibujado a mano para [Omarchy](https://omarchy.org). Cada color se tomó del primer fondo de pantalla, un boceto a lápiz de colores de un dron antigravedad iónico cyberpunk sobre papel cálido: papel rosa crema, tinta rosa neón profunda y los tonos cian, ultramar, violeta y de atardecer del dibujo.

Qué hay en este repositorio:

| Parte | Qué es | Dónde |
|---|---|---|
| **Colored Pencils** | El tema: paleta, ocho fondos con vídeos de introducción, estilo del shell | `colors.toml`, `backgrounds/`, `shell.*.toml` |
| **Colored Pencils Night** | Variante oscura: los mismos dibujos sobre papel índigo profundo | `variants/colored-pencils-night/` |
| **Salvapantallas** | El dibujo del dron con reloj, tiempo y controles de música | `screensaver/` |
| **Animación de apagado** | Un vórtice cuadrado de iones arrastra el fondo al logotipo de Omarchy al apagar o reiniciar | `shutdown/` |
| **Sonidos** | Un sonido de inicio al compás de la introducción y otro de apagado | `sounds/` |
| **Extras** | Colores a juego para fzf, lazygit, tmux y bat | `extras/` |

## Capturas

| | Colored Pencils | Colored Pencils Night |
|---|---|---|
| Escritorio | ![Escritorio](screenshots/light/desktop.jpg) | ![Escritorio, noche](screenshots/night/desktop.jpg) |
| Menú | ![Menú](screenshots/light/menu.jpg) | ![Menú, noche](screenshots/night/menu.jpg) |
| Lanzador de apps | ![Lanzador](screenshots/light/launcher.jpg) | ![Lanzador, noche](screenshots/night/launcher.jpg) |
| Notificaciones | ![Notificaciones](screenshots/light/notifications.jpg) | ![Notificaciones, noche](screenshots/night/notifications.jpg) |
| Pantalla de bloqueo | ![Bloqueo](screenshots/light/lock.jpg) | ![Bloqueo, noche](screenshots/night/lock.jpg) |
| Terminal con los extras | ![Terminal](screenshots/light/terminal.jpg) | ![Terminal, noche](screenshots/night/terminal.jpg) |
| Salvapantallas | ![Salvapantallas](screenshots/light/screensaver.jpg) | el mismo dibujo en ambas |

## Diseño

- **Alto contraste** — texto 9:1, cursor 13:1 y todos los demás colores de texto al menos 7:1 (WCAG AAA), sobre el papel y sobre cada superficie bajo el texto: la línea del cursor, bloques de código y barras de estado, y la selección rosa. Legible a 1,5 m.
- **Siete colores de sintaxis distintos** — palabras clave, funciones, tipos, cadenas, propiedades, números y errores tienen cada uno su propio tono, separados al menos ΔE 24.
- **Dieciséis colores de terminal, no ocho** — cada color brillante es el lápiz vecino del dibujo (rosa neón, oro oliva, verde hoja, verde azulado, índigo, ciruela), así el texto en negrita y brillante se distingue.
- **Sin negro** — lo que sería tinta negra es el rosa profundo del dibujo.
- **Bordes neón** — el borde de la ventana activa es el degradado neón magenta → cian del fondo; las ventanas emergentes, notificaciones, información sobre herramientas y la pantalla de bloqueo lo siguen.
- **Menús sombreados a lápiz** — el menú de Omarchy y el lanzador de apps marcan la fila elegida con un trazo de lápiz rosa en cian de propulsor y tiñen de rosa el escritorio detrás; la ventana de contraseña (polkit) recibe el mismo velo rosa y borde neón (`shell.*.toml`).
- **Una sola tipografía sin serifa** — el texto latino y el chino/japonés usan Noto Sans CJK SC (Hei). Solo el salvapantallas escribe con la letra manuscrita Kalam, a juego con su dibujo.

![Vista previa del tema](preview.png)

| Uso | Claro | Noche | Del fondo |
|---|---|---|---|
| Fondo | `#f3e2d8` | `#211a3c` | papel de boceto / papel índigo |
| Texto | `#670151` | `#f9cce9` | rosa neón |
| Palabras clave | `#6401b0` | `#d6a3f8` | violeta neón |
| Funciones | `#013aa8` | `#95b7f9` | ultramar de la ciudad |
| Propiedades | `#024a65` | `#25c7e7` | cian del propulsor |
| Cadenas | `#004f32` | `#2cce98` | menta del brillo iónico |
| Tipos | `#574103` | `#e7ad25` | oro del atardecer |
| Números | `#782d00` | `#f4a37a` | naranja del atardecer |
| Errores | `#8e021c` | `#f79eaa` | rosa neón |
| Selección | `#fed0eb` | `#3e1d4a` | velo rosa |

## Qué se colorea

Al cambiar de tema, Omarchy convierte `colors.toml` en los colores de cada aplicación; los extras cubren los programas que deja como están.

| Programa | Cómo | Deshacer |
|---|---|---|
| Bordes de Hyprland, barra, menú, lanzador de apps, notificaciones, OSD, pantalla de bloqueo, ventana de polkit, información sobre herramientas | Omarchy + los `shell.*.toml` de este tema | cambiar de tema |
| Terminales: foot, Alacritty, Kitty, Ghostty | Omarchy | cambiar de tema |
| Editores: Neovim, Helix, VS Code (y Cursor, VSCodium), Obsidian | Omarchy | cambiar de tema |
| Navegadores: Chrome, Chromium, Brave (color de la barra) | Omarchy | cambiar de tema |
| Apps GTK y Qt, btop, fcitx5, retroiluminación del teclado | Omarchy | cambiar de tema |
| Prompt de Starship, colores de `ls` | colores de la terminal, automáticamente | — |
| fzf, lazygit, barra de estado de tmux, bat | `extras/install.sh` | `extras/uninstall.sh` |

## Colored Pencils Night

La variante oscura no invierte el tema: conserva el rosa, el celeste y el azul violeta de los lápices como acentos. Los ocho fondos se redibujan como lápiz neón sobre papel índigo profundo (solo se invierte la luminosidad, así cada lápiz conserva su tono) y la paleta se volvió a calcular para los mismos objetivos de contraste sobre el papel oscuro.

```bash
~/.config/omarchy/themes/colored-pencils-theme/variants/install-night.sh            # instalar y cambiar a ella
~/.config/omarchy/themes/colored-pencils-theme/variants/install-night.sh --no-apply # solo instalar
```

Aparece en el selector de temas como **Colored Pencils Night**, junto a Colored Pencils. `variants/uninstall-night.sh` la quita (y vuelve antes a Colored Pencils si está en uso).

## Vídeos de introducción

![La introducción, clara y de noche](screenshots/intro.jpg)

Al iniciar sesión, y al elegir el tema o uno de sus fondos, el fondo se dibuja solo a partir del logotipo cuadrado de Omarchy: bloques de neón llegan volando y lo construyen en el centro del papel vacío, se enciende y lanza ondas de choque cuadradas con su propia forma, los contornos se esbozan tras ellas, el rayado a lápiz añade el color y un último destello cuadrado deja el fondo terminado. Cada fondo tiene el suyo en ambas variantes: 5,6 segundos a 60 fps, en `backgrounds/intros/`.

Vienen con el tema; no hay que instalar nada. `omarchy theme bg intro disable` desactiva las introducciones de todos los temas. `tools/render-intros.py` los genera a partir de los fondos.

## Animación de apagado

![La animación de apagado, clara y de noche](screenshots/shutdown.jpg)

No es la introducción al revés, sino un efecto propio: al apagar o reiniciar, un vórtice cuadrado de iones se abre alrededor del logotipo de Omarchy; el dibujo se desgarra, se rompe en los mismos bloques del logotipo y este se lo traga. Un destello, dos ondas de choque de neón con la forma del logotipo, y solo queda él. En ambas animaciones está exactamente donde lo muestra la pantalla de apagado de Omarchy, y con el mismo tamaño. Dura tres segundos; el equipo espera al último fotograma y luego se apaga.

```bash
~/.config/omarchy/themes/colored-pencils-theme/shutdown/install.sh

omarchy-shell colored-pencils-shutdown preview      # verla ahora, sin apagar
omarchy plugin disable colored-pencils.shutdown     # desactivarla (enable: activarla)
```

Es un complemento opcional del shell de Omarchy, dibujado en directo a partir del fondo actual en todos los monitores. Solo aparece con Colored Pencils o Colored Pencils Night, y no si las animaciones de Hyprland están desactivadas. Con los sonidos de abajo instalados, el de apagado suena a la vez. `shutdown/uninstall.sh` la elimina; `tools/build-shutdown.sh` compila su shader.

## Sonidos de inicio y apagado

Un par de sonidos opcionales, sintetizados para este tema por `tools/render-sounds.py`. El de inicio sigue la introducción al iniciar sesión: el soplo de los bloques de neón, notas pulsadas para los contornos, el roce del lápiz y campanas en el destello final. El de apagado sigue la animación de apagado: una succión que gira cada vez más rápido, el colapso y un acorde que se extingue. También funciona sin la animación, y suena al apagar o reiniciar, no al cerrar sesión.

```bash
~/.config/omarchy/themes/colored-pencils-theme/sounds/install.sh

colored-pencils-sounds play startup    # escucharlo ahora
colored-pencils-sounds play shutdown
colored-pencils-sounds volume 40       # de 0 a 100, por defecto 60
colored-pencils-sounds minimum 50      # sube hasta aquí una salida más baja mientras suenan (por defecto 50, 0: nunca)
colored-pencils-sounds always on       # también con otros temas
colored-pencils-sounds disable         # desactivar ambos
```

Solo suenan mientras se usa Colored Pencils o Colored Pencils Night, y un equipo silenciado sigue en silencio. Los altavoces y los auriculares guardan cada uno su volumen: una salida demasiado baja sube al mínimo mientras suena y luego vuelve a su valor. `sounds/uninstall.sh` los elimina.

## Extras: fzf, lazygit, tmux, bat

![Terminal con los extras](screenshots/light/terminal.jpg)

Omarchy no colorea estos cuatro. Sin los extras, lazygit marca la línea seleccionada en azul bajo el texto (1,3:1) y la línea actual de fzf es gris oscuro (1,1:1); con ellos cada línea queda en 7:1 o más.

```bash
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh             # todos los que estén instalados
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh fzf lazygit # solo estos
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh --list      # qué hay disponible
~/.config/omarchy/themes/colored-pencils-theme/extras/uninstall.sh           # deshacerlo todo
```

- Siguen al tema: colores claros con Colored Pencils, colores de noche con Colored Pencils Night y nada con cualquier otro tema (un hook de cambio de tema los cambia y recarga los servidores de tmux en marcha).
- Qué cambia: un bloque marcado en `~/.bashrc` y en tmux.conf, un archivo en `~/.config/uwsm/env.d/`, un hook en `~/.config/omarchy/hooks/theme-set.d/` y dos temas de bat. Antes se guarda una copia `.bak.<hora>` de cada archivo editado.
- Las terminales nuevas los usan al momento; los programas abiertos desde el menú, tras el próximo inicio de sesión.
- Los archivos de `extras/light/` y `extras/night/` se generan a partir de los dos `colors.toml` con `tools/make-extras.py`.

## Salvapantallas

![Salvapantallas](screensaver/preview.jpg)

Un salvapantallas a juego: el dibujo del dron con reloj, fecha, batería, Wi-Fi, tiempo y una tarjeta de lo que suena, todo en vivo. Sustituye al salvapantallas ASCII de Omarchy y conserva su tiempo de inactividad, espera mientras se reproduce un vídeo y no toca la pantalla de bloqueo de Omarchy.

```bash
~/.config/omarchy/themes/colored-pencils-theme/screensaver/install.sh
```

El instalador también añade el comando `colored-pencils-screensaver`:

```bash
colored-pencils-screensaver status             # ¿está en marcha? ¿con qué ajustes?
colored-pencils-screensaver preview            # mostrarlo ahora
colored-pencils-screensaver set clock 24h      # cambiar un ajuste, se aplica al momento
colored-pencils-screensaver set weather false  # no contactar nunca el servicio del tiempo
colored-pencils-screensaver keys               # todos los ajustes con su valor por defecto
colored-pencils-screensaver disable            # devolver a Omarchy su salvapantallas
colored-pencils-screensaver enable             # volver a activarlo
colored-pencils-screensaver uninstall          # quitarlo por completo
```

### Ajustes

Los ajustes están en `~/.config/colored-pencils-screensaver/config.json`. Todas las claves son opcionales; un cambio se aplica mientras está en marcha. Un ejemplo completo:

```json
{
  "timeout": 300,
  "clock": "24h",
  "showDate": true,
  "showBattery": true,
  "showNetwork": true,
  "weather": true,
  "weatherLocation": "Lisbon",
  "weatherUnits": "metric",
  "weatherRefreshMinutes": 30,
  "showMedia": true,
  "mediaControls": true,
  "wakeSeconds": 6
}
```

| Clave | Por defecto | Significado |
|---|---|---|
| `timeout` | el de Omarchy | Segundos de inactividad antes de aparecer |
| `clock` | `12h` | `12h` o `24h` |
| `showDate`, `showBattery`, `showNetwork` | `true` | Mostrar la fecha, el nivel de batería y el estado del Wi-Fi |
| `weather` | `true` | `false` no contacta nunca wttr.in y oculta el tiempo |
| `weatherLocation` | la ubicación del tiempo de Omarchy | Ciudad para el tiempo |
| `weatherUnits` | `metric` | `metric` o `imperial` |
| `weatherRefreshMinutes` | `30` | Minutos entre actualizaciones, como mínimo 10 |
| `showMedia` | `true` | Mostrar la tarjeta de lo que suena |
| `mediaControls` | `true` | Hacer que funcionen los botones de música (ver abajo) |
| `wakeSeconds` | `6` | Segundos sin actividad antes de retirarse tras despertarlo para los controles |

### Controles de música

Los botones de lápiz anterior / reproducir-pausa / siguiente controlan el reproductor que está sonando (cualquier reproductor MPRIS: Spotify, una pestaña del navegador, mpv…). Mientras suena música, el primer movimiento del ratón o clic no cierra el salvapantallas: aparece el puntero y se puede pulsar los botones. Se retira tras `wakeSeconds` sin actividad, con un clic en cualquier otro sitio o con cualquier tecla. Sin música, cualquier entrada lo cierra al instante. Con `mediaControls` en `false` los botones solo se dibujan y cualquier entrada lo cierra.

### Tiempo

El tiempo viene de wttr.in para `weatherLocation`, o para la ubicación que usa el tiempo de Omarchy; solo se envía el nombre de la ciudad. El último resultado se guarda en `~/.cache/colored-pencils-screensaver/weather.json`: sin conexión, el salvapantallas lo muestra atenuado, o "Weather offline" si aún no hay ninguno. Sin curl el tiempo simplemente no aparece; lo demás funciona igual.

## Instalación y desinstalación seguras

Cada script de instalación comprueba lo que necesita antes de cambiar nada, hace copia de cada archivo que edita y lo restaura todo si un paso falla a medias:

- `screensaver/install.sh` comprueba Quickshell (`qs`), jq y una sesión de usuario de systemd, y que `~/.config/omarchy/shell.json` sea válido. Si se vuelve a ejecutar, actualiza los archivos y deja el salvapantallas activado o desactivado como estaba (`--enable` lo activa, `--no-start` solo instala).
- `screensaver/uninstall.sh` enumera todo lo que va a quitar y pregunta antes (`-y` omite la pregunta), guarda copia de `~/.config/omarchy/shell.json` y devuelve a Omarchy su tiempo de salvapantallas.
- `extras/install.sh` y `extras/uninstall.sh` funcionan igual; desinstalar quita solo los bloques marcados y archivos que añadieron.
- `variants/install-night.sh` copia la variante de una sola vez; `variants/uninstall-night.sh` nunca deja el escritorio en un tema que ya no existe.

## Fondos de pantalla

Los ocho fondos de 2560×1600 los generó el autor con IA y se redimensionaron según el contenido para llenar pantallas 16:10 sin recortar ni aplastar el dibujo ni sus letras. El dron cyberpunk, `1-ion-drone-sketch.jpg`, es el predeterminado. Se cambian con Super + Ctrl + Espacio.

| | Colored Pencils | Colored Pencils Night | Ideal para |
|---|---|---|---|
| `1-ion-drone-sketch.jpg` — boceto a lápiz de colores | ![1](screenshots/wallpapers/light-1.jpg) | ![1, noche](screenshots/wallpapers/night-1.jpg) | Escritorio diario: la paleta sale de él, y con las ventanas a la izquierda el dron y la ciudad quedan a la vista |
| `2-ion-drone-blueprint.jpg` — tarjeta de plano | ![2](screenshots/wallpapers/light-2.jpg) | ![2, noche](screenshots/wallpapers/night-2.jpg) | Compartir pantalla y presentaciones: los contornos más marcados, legibles al reducirse |
| `3-nuclear-submarine-blueprint.jpg` — plano de submarino nuclear | ![3](screenshots/wallpapers/light-3.jpg) | ![3, noche](screenshots/wallpapers/night-3.jpg) | Sesiones largas de escritura y código: el más tranquilo, con más papel libre tras el texto |
| `4-anti-gravity-drone-concept.jpg` — hoja de concepto del dron antigravedad | ![4](screenshots/wallpapers/light-4.jpg) | ![4, noche](screenshots/wallpapers/night-4.jpg) | Escritorio despejado con ventanas flotantes: el más claro y abierto |
| `5-arleigh-burke-destroyer-blueprint.jpg` — póster de plano del destructor Aegis clase Arleigh Burke | ![5](screenshots/wallpapers/light-5.jpg) | ![5, noche](screenshots/wallpapers/night-5.jpg) | Ventanas en mosaico a la derecha: el barco, sus datos y la vista lateral siguen visibles a la izquierda |
| `6-f-16v-viper-blueprint.jpg` — plano técnico del F-16V Fighting Falcon | ![6](screenshots/wallpapers/light-6.jpg) | ![6, noche](screenshots/wallpapers/night-6.jpg) | Un escritorio lleno de detalle: el que más trazo tiene, con vistas, cotas y armamento |
| `7-b-52-stratofortress-blueprint.jpg` — póster de plano del B-52 Stratofortress | ![7](screenshots/wallpapers/light-7.jpg) | ![7, noche](screenshots/wallpapers/night-7.jpg) | Ventanas en la parte inferior: el bombardero llena la mitad superior y sigue a la vista |
| `8-maya-class-destroyer-blueprint.jpg` — póster de plano del destructor Aegis clase Maya | ![8](screenshots/wallpapers/light-8.jpg) | ![8, noche](screenshots/wallpapers/night-8.jpg) | Un escritorio lleno de color: atardecer, ciudad y mar alrededor del barco, con papel más tranquilo en la mitad inferior |

El dibujo del salvapantallas también lo generó el autor con IA; se borraron su reloj, fecha, estado y texto de música para dibujarlos en vivo.

## Solución de problemas

**"Quickshell not found" al instalar el salvapantallas** — el propio shell de Omarchy funciona con Quickshell, así que `qs` suele estar. Compruébalo con `command -v qs`; si falta, `omarchy pkg add quickshell`. El instalador se detiene antes de cambiar nada.

**El salvapantallas nunca aparece**
- `colored-pencils-screensaver status` muestra si el servicio está en marcha y qué tiempo de espera usa.
- El interruptor de salvapantallas de Omarchy (`omarchy toggle screensaver`) y el modo siempre despierto (`omarchy toggle idle`) lo frenan, igual que frenarían el de Omarchy.
- Un vídeo en reproducción, o cualquier programa que inhiba la inactividad, lo mantiene apartado a propósito.
- Una herramienta que desactiva la inactividad por completo (bloqueadores del bloqueo de pantalla, apps tipo caffeine) también lo detiene.
- `colored-pencils-screensaver preview` muestra si se dibuja; `journalctl --user -u colored-pencils-screensaver` muestra sus errores.

**El tiempo está vacío**
- No hay fila del tiempo: `weather` está en `false`, o curl no está instalado.
- "Weather offline": sin red y aún sin caché; se completa en la siguiente actualización.
- Tiempo atenuado: el último resultado de la caché, a la espera de la red.
- Ciudad equivocada: ajusta `weatherLocation`. Prueba el servicio con `curl "https://wttr.in/Lisbon?format=%t|%C"`.

**Cuadros vacíos o la tipografía equivocada** — el tema espera Noto Sans CJK SC: `fc-list | grep "Noto Sans CJK SC"`, y si no sale nada, `omarchy pkg add noto-fonts-cjk`. La tipografía de la terminal se elige con `omarchy font set "Noto Sans Mono CJK SC"`. El salvapantallas trae sus propias fuentes Kalam y Tomorrow (SIL OFL, en `screensaver/fonts/`); los títulos en chino o japonés usan Noto Sans CJK.

**Los extras no se ven** — abre una terminal nueva (o vuelve a iniciar sesión para las apps abiertas desde el menú). `ls -l ~/.local/share/colored-pencils-extras/current` muestra qué colores están activos: `light`, `night`, o `none` con otros temas.

## Prompt de Starship

Starship usa los nombres de color de la terminal, así que sigue al tema. Una configuración a juego:

```toml
[character]
success_symbol = "[❯](bold purple)"
error_symbol = "[✗](bold red)"

[directory]
style = "bold blue"
repo_root_style = "bold purple"

[git_branch]
style = "italic cyan"

[git_status]
style = "yellow"
```

## Comprobar cambios

`tools/check.sh` revisa el repositorio: todos los archivos TOML y JSON se leen, cada color de texto cumple su contraste sobre cada superficie, los fondos miden 2560×1600, existen todos los archivos que mencionan los README, los cuatro README mencionan los mismos archivos, los extras generados están al día y los scripts pasan `bash -n` y ShellCheck. GitHub lo ejecuta en cada push (`.github/workflows/check.yml`).
