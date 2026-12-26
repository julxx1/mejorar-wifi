# Modo máximo

Para quien ya corrigió su Wi-Fi y quiere exprimir todo lo demás. Úsalo cuando el usuario pida "lo más rápido posible" o cuando el único hallazgo que quede sea `TOPE_INTERNET`.

Haz antes los pasos 1 a 4 de [SKILL.md](../SKILL.md). Si la banda, la señal o el canal siguen mal, esto no lo compensa.

## Qué es posible y qué no

El proveedor aplica el límite de megas en sus propios equipos. Ningún ajuste en la casa lo cambia. Explícalo al inicio, en una frase, para que el usuario decida con información real.

Quedan dos caminos legítimos:

- **A. Que se sienta más rápido:** gastar menos megas y repartirlos mejor. Es gratis.
- **B. Tener más megas de verdad:** sumar otra conexión o cambiar de plan. Suele costar dinero.

No ayudes a manipular el módem o la línea, clonar equipos, usar redes ajenas ni aplicar trucos de "internet gratis". Es fraude y puede dejar al usuario sin servicio.

## Cómo proceder

1. Muestra el menú con lo que aplique a su caso y deja que elija. Un solo "sí" puede cubrir varias medidas si las nombraste una por una.
2. Aplícalas de una en una y comprueba cada una.
3. Cierra con una tabla que muestre solo lo que mediste.

| | Medida | Qué mejora | Costo |
|---|---|---|---|
| A1 | Bloquear anuncios y rastreadores | Las páginas cargan antes | Gratis |
| A2 | Pausar o limitar descargas de fondo | Libera megas al instante | Gratis |
| A3 | Dar prioridad a videollamadas y juegos | Menos cortes con la red ocupada | Gratis |
| A4 | Ajustar la calidad de video | Más megas para los demás | Gratis |
| A5 | Compartir descargas dentro de la casa | No bajar dos veces lo mismo | Gratis |
| B1 | Sumar los datos del celular | Más megas y respaldo | Datos y suscripción |
| B2 | Comparar planes | Más megas permanentes | Según la oferta |

## A1. Bloquear anuncios y rastreadores

Muchas páginas descargan más publicidad que contenido. Hay dos formas:

**En el navegador (recomendada).** El usuario instala la extensión desde la tienda oficial: uBlock Origin en Firefox, o uBlock Origin Lite en Chrome y Edge. Que confirme el nombre exacto y el autor (Raymond Hill): abundan las copias. Si una página falla, se apaga solo para ese sitio. Sugiere permitir los sitios que quiera apoyar.

**En todo el equipo, con un DNS que filtra.** Por ejemplo AdGuard DNS: `94.140.14.14` y `94.140.15.15`. Antes:

- Si el diagnóstico muestra `DNS_INTERCEPTADO`, un DNS común no filtrará nada. Hace falta DNS cifrado: ver [ajustes.md](ajustes.md#dns_interceptado).
- Si el DNS actual cumple otra función (seguridad, control parental, trabajo), no lo reemplaces. Usa la extensión.

**Comprobar el DNS:** en Windows, `Clear-DnsClientCache` y luego `Resolve-DnsName doubleclick.net -Type A`; en macOS y Linux, `nslookup doubleclick.net`. Debe devolver `0.0.0.0`. Si devuelve otra dirección, no está bloqueando: revierte.

**Comprobar la mejora:** abre la misma página de noticias tres veces antes y tres después, con F12 > Red > "Desactivar caché". Compara los MB transferidos y el tiempo de carga. No lo midas con una prueba de velocidad: no cambia.

## A2. Pausar o limitar descargas de fondo

Primero identifica quién consume, con la sección `TRAFICO_FONDO` de [ajustes.md](ajustes.md#trafico_fondo). Los menús cambian según la versión.

| Programa | Dónde |
|---|---|
| Windows Update | Configuración > Windows Update > Opciones avanzadas > Optimización de distribución: fijar un límite de ancho de banda |
| OneDrive | Ícono de la nube > Pausar sincronización, o limitar velocidad en su configuración |
| Google Drive y Dropbox | Preferencias > Ancho de banda |
| Steam y otras tiendas de juegos | Configuración > Descargas: limitar velocidad o programar horario |
| Fotos del celular | iCloud o Google Fotos: dejar la copia para la noche. Llena la subida y traba las videollamadas |

Limita o programa; no desactives las actualizaciones de forma permanente, porque protegen el equipo.

**Comprobar:** repite el diagnóstico con `-SinVelocidad` y compara "Tráfico de fondo".
**Revertir:** quitar el límite o reanudar.

## A3. Prioridad para videollamadas y juegos

Se configura en el router: ver "Control de cola" en [router.md](router.md). Vale la pena si la latencia sube al descargar (`LATENCIA_CARGA`) o si varias personas comparten la conexión.

**Comprobar:** latencia mientras descarga, antes y después. La descarga máxima puede bajar un poco: es el precio de la estabilidad, y hay que decirlo.

## A4. Calidad de video

Un video 4K usa unos 25 Mbps; uno en 1080p, entre 5 y 8. En pantallas pequeñas la diferencia casi no se ve. Con un plan de 50 Mbps, dos televisores en 4K ya ocupan la conexión completa. Baja la calidad en celulares y en pantallas secundarias.

## A5. Compartir dentro de la casa

- **Windows Update:** Optimización de distribución > permitir descargas de "dispositivos de mi red local". Elige solo red local, no internet, para no gastar subida.
- **Steam:** la transferencia por red local copia un juego de un PC a otro sin volver a descargarlo.
- **Archivos grandes entre equipos:** pásalos por la red de la casa en lugar de subirlos y bajarlos de la nube.

La red interna suele ser varias veces más rápida que el plan.

## B1. Sumar los datos del celular

Aplicaciones como Speedify unen dos conexiones. Windows y macOS no suman por sí solos dos redes en una misma descarga. Antes de proponerlo, explica:

- **En el celular** funciona sin cables: usa Wi-Fi y datos a la vez.
- **En la computadora** hace falta una segunda entrada: el celular por USB o un segundo adaptador Wi-Fi conectado al punto de acceso del celular. Si el usuario no quiere cables, solo sirve la segunda opción.
- Gasta datos del plan móvil, a veces muy rápido. Confirma si es ilimitado de verdad.
- Es de pago, con una versión gratuita limitada, y todo el tráfico pasa por los servidores de esa empresa. No lo uses en un equipo del trabajo sin autorización.
- La suma real es menor que el total de ambas. Si la señal móvil es mala, no ayuda.

El usuario crea la cuenta, paga e instala. Recomienda empezar por la versión gratuita y medir.

Para toda la casa existe el router de doble conexión (*dual WAN*), que reparte equipos entre dos proveedores. Se justifica cuando quedarse sin internet cuesta dinero.

## B2. Comparar planes

1. **Pregunta** ciudad, proveedor, megas, precio actual y cuántas personas usan la red a la vez. No necesitas la dirección ni el documento.
2. **Calcula lo que necesita.** Suma los usos simultáneos: 25 Mbps por televisor 4K, 5 a 8 por video en 1080p, 5 por videollamada, y un margen del 50 %. Si su plan ya lo cubre, dilo: su problema no son los megas.
3. **Calcula lo que su equipo aprovecha:** la mitad del enlace que mostró el diagnóstico. Con un enlace de 1.200 Mbps, un plan de más de 600 no se nota en ese equipo por Wi-Fi.
4. **Empieza por su proveedor actual.** Muchas veces ofrece más megas por el mismo precio a quien lo pide.
5. **Busca las ofertas vigentes** en las páginas oficiales y anota la fecha y el enlace. Si no puedes buscar, dile al usuario qué preguntar. No completes precios de memoria.

| Proveedor | Tecnología | Bajada / subida | Precio | Precio tras la promoción | Permanencia | Instalación |
|---|---|---|---|---|---|---|

Fíjate en la **subida**: importa para videollamadas y copias, y suele ser mucho menor en cable que en fibra. A igual precio, prefiere fibra.

No contrates, no llenes formularios ni entregues datos del usuario. Presenta la comparación con una recomendación y deja que decida.

## Informe

Usa la estructura del paso 5 de [SKILL.md](../SKILL.md) e incluye solo las filas que mediste:

| | Antes | Ahora |
|---|---|---|
| Peso de una página de prueba (MB) | | |
| Tiempo de carga (s) | | |
| Tráfico de fondo (Mbps) | | |
| Latencia mientras descarga (ms) | | |
| Descarga (Mbps) | | |

Separa con claridad lo que **se siente** más rápido de lo que **es** más rápido.
