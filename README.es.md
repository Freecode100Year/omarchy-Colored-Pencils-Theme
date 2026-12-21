# Colored Pencils — Tema para Omarchy

[English](README.md) · **Español** · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

![Fondo de pantalla de Colored Pencils](backgrounds/1-ion-drone-sketch.jpg)

```bash
omarchy theme install https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme
```

Un tema claro para [Omarchy](https://omarchy.org) con estilo de lápices de colores dibujado a mano. Todos los colores se tomaron del primer fondo de pantalla —un boceto a lápiz de color de un dron cyberpunk antigravedad de iones sobre papel cálido—: papel crema rosado, tinta rosa neón intensa y los tonos cian, azul ultramar, violeta y de atardecer del dibujo.

## Diseño

- **Alto contraste** — texto principal 9:1, cursor 13:1 y todos los demás colores de texto al menos 7:1 (WCAG AAA), no solo sobre el papel sino sobre cada fondo que lleva texto: la línea del cursor, los bloques de código y barras de estado, y la selección rosa.
- **Siete colores de sintaxis bien distintos** — palabras clave, funciones, tipos, cadenas, propiedades, números y errores tienen cada uno su propio tono, separados por al menos ΔE 24.
- **Dieciséis colores de terminal, no ocho** — cada color brillante es el lápiz vecino del dibujo (rosa neón, oro oliva, verde hoja, verde azulado, índigo, ciruela), así el texto en negrita y brillante se distingue.
- **Bordes de neón** — el borde de la ventana activa usa el degradado neón magenta → cian del fondo; las ventanas emergentes, las notificaciones, los tooltips y la pantalla de bloqueo lo siguen.
- **Menús sombreados a lápiz** — el menú de Omarchy y el lanzador de aplicaciones marcan la fila elegida con una capa de lápiz rosa en cian de propulsor, y tiñen de rosa el escritorio detrás; la ventana de contraseña (polkit) recibe el mismo velo rosa y borde neón (`shell.*.toml`).

![Vista previa del tema](preview.png)

| Uso | Color | Origen en el fondo |
|---|---|---|
| Fondo | `#f3e2d8` | papel del boceto |
| Texto | `#670151` | rosa neón intensificado |
| Palabras clave | `#6401b0` | violeta neón |
| Funciones | `#013aa8` | azul ultramar de la ciudad |
| Propiedades | `#024a65` | cian de los propulsores |
| Cadenas | `#004f32` | menta del brillo iónico |
| Tipos | `#574103` | dorado del atardecer |
| Números | `#782d00` | naranja del atardecer |
| Errores | `#8e021c` | rosa neón rojizo |
| Selección | `#fed0eb` | capa suave de rosa |

## Salvapantallas

![Salvapantallas](screensaver/preview.jpg)

Un salvapantallas a juego: la ilustración del dron de la pantalla de bloqueo con reloj, fecha, batería, Wi-Fi, clima y tarjeta de reproducción en vivo. Sustituye al salvapantallas ASCII de Omarchy y conserva su tiempo de inactividad, espera mientras se reproduce un vídeo y no toca la pantalla de bloqueo de Omarchy.

```bash
~/.config/omarchy/themes/colored-pencils-theme/screensaver/install.sh
```

- Vista previa (cualquier entrada la cierra): `CP_SCREENSAVER_PREVIEW=1 qs -p ~/.local/share/colored-pencils-screensaver/shell.qml`
- Desinstalar: `~/.config/omarchy/themes/colored-pencils-theme/screensaver/uninstall.sh`
- El clima viene de wttr.in para la ubicación configurada en el clima de Omarchy.
- Dibujado como la ilustración: dígitos del reloj a lápiz de color (`screensaver/tools/render-clock.py`), los propios iconos a lápiz de la ilustración y la letra manuscrita Kalam. Los títulos de canciones en chino o japonés usan la fuente Hei del sistema. Kalam y Tomorrow son fuentes SIL OFL incluidas en `screensaver/fonts/`.

## Complementos recomendados

**Fuente** — una sola tipografía sans serif (Hei) para texto latino y CJK:

```bash
omarchy font set "Noto Sans Mono CJK SC"
```

**Prompt de Starship** — usa nombres de colores de la terminal, así que sigue al tema:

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

## Fondos de pantalla

Los cuatro fondos de 2560×1600 fueron generados con IA por el autor y redimensionados con escalado sensible al contenido para llenar pantallas 16:10 sin recortar la ilustración.

1. `1-ion-drone-sketch.jpg` — boceto a lápiz de color
2. `2-ion-drone-blueprint.jpg` — tarjeta de plano técnico
3. `3-nuclear-submarine-blueprint.jpg` — plano a lápiz de color de un submarino nuclear
4. `4-anti-gravity-drone-concept.jpg` — hoja conceptual a lápiz de color de un dron antigravedad

La ilustración del salvapantallas también la generó el autor con IA; se borraron el reloj, la fecha, el estado y la música para dibujarlos en vivo.
