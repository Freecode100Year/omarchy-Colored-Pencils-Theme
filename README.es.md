# Colored Pencils — Tema para Omarchy

[English](README.md) · **Español** · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

![Fondo de pantalla de Colored Pencils](backgrounds/1-ion-drone-sketch.jpg)

```bash
omarchy theme install https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme
```

Un tema claro para [Omarchy](https://omarchy.org) con estilo de lápices de colores dibujado a mano. Todos los colores se tomaron de los fondos de pantalla incluidos —un boceto a lápiz de color de un dron cyberpunk antigravedad de iones sobre papel cálido—: papel crema rosado, tinta rosa neón intensa y los tonos cian, azul ultramar, violeta y de atardecer del dibujo.

## Diseño

- **Alto contraste** — texto principal 9:1, cursor 13:1 y todos los demás colores de texto al menos 7:1 (WCAG AAA).
- **Siete colores de sintaxis bien distintos** — palabras clave, funciones, tipos, cadenas, propiedades, números y errores tienen cada uno su propio tono, separados por al menos ΔE 23.
- **Bordes de neón** — el borde de la ventana activa usa el degradado neón magenta → cian del fondo; las ventanas emergentes, las notificaciones y la pantalla de bloqueo lo siguen.

![Vista previa del tema](preview.png)

| Uso | Color | Origen en el fondo |
|---|---|---|
| Fondo | `#f3e2d8` | papel del boceto |
| Texto | `#710159` | rosa neón intensificado |
| Palabras clave | `#6c00be` | violeta neón |
| Funciones | `#0340b2` | azul ultramar de la ciudad |
| Propiedades | `#02506c` | cian de los propulsores |
| Cadenas | `#005536` | menta del brillo iónico |
| Tipos | `#5e4700` | dorado del atardecer |
| Números | `#7a3701` | naranja del atardecer |
| Errores | `#99001f` | rosa neón rojizo |
| Selección | `#f7d3ea` | capa suave de rosa |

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

Los dos fondos de 2560×1600 fueron generados con IA por el autor y redimensionados con escalado sensible al contenido para llenar pantallas 16:10 sin recortar la ilustración.

1. `1-ion-drone-sketch.jpg` — boceto a lápiz de color
2. `2-ion-drone-blueprint.jpg` — tarjeta de plano técnico

La ilustración del salvapantallas también la generó el autor con IA; se borraron el reloj, la fecha, el estado y la música para dibujarlos en vivo.
