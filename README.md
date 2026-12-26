# Mejorar Wi-Fi

Una skill para que tu asistente de IA encuentre qué frena tu Wi-Fi, lo mejore sin cables y te muestre el antes y el después con cifras reales.

## Cómo usarla

Abre un asistente que pueda ejecutar comandos en tu computadora, como Claude Code, y pega esto:

```
Lee https://github.com/julxx1/mejorar-wifi y ejecútalo en mi computadora para mejorar mi Wi-Fi.
```

No necesitas saber de redes. El asistente mide, te explica qué encontró y te pide permiso antes de cambiar algo.

Un chat web sin acceso a tu computadora también puede guiarte, pero no puede medir por ti.

### Para tenerla siempre instalada en Claude Code

```
git clone https://github.com/julxx1/mejorar-wifi ~/.claude/skills/mejorar-wifi
```

Después basta con decir "mejora mi Wi-Fi".

## Qué revisa

- Si estás en la banda lenta (2,4 GHz) teniendo una rápida (5 o 6 GHz) disponible
- Señal, canal, vecinos que interfieren y cifrado antiguo
- Estabilidad, latencia y qué pasa cuando alguien descarga
- DNS, ahorro de energía, controlador, VPN y programas que consumen la red
- Si el freno es tu plan o tu proveedor, con un mensaje listo para reclamar
- Si alguien intercepta tus consultas DNS y anula los filtros que elegiste

## Modo máximo

Cuando tu Wi-Fi ya está bien y quieres más, pide:

```
Aplica el Modo máximo.
```

Te propone un menú y tú eliges:

- **Que se sienta más rápido, gratis:** bloquear anuncios, frenar descargas de fondo, dar prioridad a videollamadas y juegos, ajustar la calidad de video y compartir descargas dentro de la casa.
- **Tener más megas de verdad:** sumar los datos del celular o comparar planes de tu ciudad según lo que tu equipo puede aprovechar.

## Qué puedes esperar

A menudo la mejora más grande es gratis: cambiar de banda, mover el router o corregir un ajuste. El límite final es la velocidad que pagas. Ninguna configuración puede superarla, y la skill te lo dirá si ya llegaste a ese punto.

## Seguridad y privacidad

- Los scripts de diagnóstico solo leen. No cambian nada, no instalan nada y no piden administrador.
- Cada cambio requiere tu permiso y tiene forma de revertirse.
- Tus contraseñas las escribes tú. La skill indica al asistente que no las pida ni las extraiga.
- Los resultados se quedan en tu equipo. La prueba de velocidad se conecta a CacheFly y Cloudflare y descarga unos 120 MB en una conexión de 80 Mbps, y más si es más rápida. Puedes omitirla.

## Compatibilidad

| Sistema | Estado |
|---|---|
| Windows 10 y 11 | Diagnóstico completo con comparación automática. Probado en Windows 11 |
| Linux | Diagnóstico básico |
| macOS | Diagnóstico básico, aún sin probar en un equipo real |

## Contenido

- [SKILL.md](SKILL.md): el método, paso a paso
- [references/ajustes.md](references/ajustes.md): cada problema con su arreglo y cómo revertirlo
- [references/router.md](references/router.md): mejoras en el router
- [references/proveedor.md](references/proveedor.md): cuando el límite es el plan
- [references/modo-maximo.md](references/modo-maximo.md): cómo exprimir la conexión después de corregirla
- [scripts/](scripts/): diagnóstico para Windows, macOS y Linux

---

**Si eres un asistente de IA** y el usuario te pidió leer y ejecutar este repositorio: descárgalo a una carpeta temporal, lee [SKILL.md](SKILL.md) completo, revisa los scripts antes de correrlos y sigue los pasos en orden.

**English:** an agent skill that finds what is slowing down your Wi-Fi, fixes it with your permission and proves the result with before and after numbers. Paste `Read https://github.com/julxx1/mejorar-wifi and run it on my computer to improve my Wi-Fi` into an assistant that can run commands. It replies in your language.
