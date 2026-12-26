# Mejoras en el router

Estas mejoras benefician a todos los equipos de la casa.

## Antes de entrar

- **La sesión la inicia el usuario.** La dirección del panel es la puerta de enlace que muestra el diagnóstico, por ejemplo `192.168.1.1`. El usuario y la clave suelen estar en la etiqueta del router. No los pidas en el chat.
- **Anota o fotografía** la configuración antes de tocarla.
- **Avisa del corte.** Guardar cambios de Wi-Fi desconecta a todos por uno o dos minutos. Evita hacerlo durante una clase o reunión.
- **No toques** los apartados WAN, PPPoE, VLAN, GPON o TR-069. Un error ahí deja la casa sin internet y obliga a llamar al proveedor.
- Si el router es del proveedor y el panel está limitado, el soporte técnico puede hacer estos cambios por teléfono.

Los nombres de los menús varían. Busca "WLAN", "Wi-Fi", "Inalámbrico" o "Wireless", casi siempre dentro de "Avanzado".

## 1. Ubicación (gratis, sin configuración)

1. Lo más central posible respecto a donde se usa, no en una esquina ni junto a la calle.
2. Alto: sobre un mueble o en la pared, no en el piso.
3. A la vista: fuera de gabinetes y lejos de metal, espejos, agua, televisores y microondas.
4. Con antenas externas, una vertical y otra inclinada.

Si el cable de fibra no permite moverlo, pide al proveedor que reubique el punto o usa un sistema mesh.

## 2. Activar 5 GHz

Enciende la red de 5 GHz si está apagada. Sobre los nombres:

- **Nombres distintos** (`Casa` y `Casa 5G`): el usuario controla a cuál se conecta. Conviene cuando los equipos eligen mal.
- **Un solo nombre** (*band steering* o *Smart Connect*): más cómodo, y suele ser mejor con mesh.

Deja 2,4 GHz encendida: la necesitan cámaras, bombillos inteligentes y equipos lejanos.

## 3. Canal y ancho

Usa los datos de vecinos por canal del diagnóstico.

| Banda | Canal | Ancho |
|---|---|---|
| 2,4 GHz | Solo 1, 6 u 11: el menos ocupado de los tres | 20 MHz |
| 5 GHz | El menos usado. 36 a 48 funcionan en casi todo equipo. 149 a 161 suelen permitir más potencia, según el país | 80 MHz. En edificios muy saturados, 40 |
| 6 GHz | Automático | 160 MHz si los equipos lo admiten |

Los canales 52 a 144 de 5 GHz (DFS) suelen estar libres, pero el router debe abandonarlos si detecta un radar y algunos equipos no los ven. Úsalos solo si los demás están llenos.

160 MHz en 5 GHz duplica la velocidad del enlace a corta distancia, pero ocupa mucho espectro. Solo tiene sentido con un plan de más de 600 Mbps y pocos vecinos.

Si no hay un canal claramente mejor, deja "Automático" y reinicia el router: vuelve a elegir al encender.

## 4. Seguridad que también acelera

- **Cifrado:** WPA2-AES (CCMP) o WPA2/WPA3 mixto. Nunca TKIP, "WPA/WPA2 TKIP+AES" ni WEP.
- **Clave:** larga y propia. Revisa la lista de conectados y cambia la clave si hay desconocidos.
- **WPS:** apagado.
- **Red de invitados** para visitas y aparatos inteligentes.

## 5. Modo inalámbrico

- 2,4 GHz: `b/g/n/ax` o `g/n/ax`. Quitar el modo `b` ayuda si no hay equipos de más de 15 años.
- 5 GHz: `a/n/ac/ax`.
- Activa **OFDMA** y **MU-MIMO** si aparecen y hay muchos equipos.

## 6. Control de cola (videollamadas y juegos)

Activa **SQM**, **Smart Queue** o **QoS** y limita a entre el 85 y el 95 % de la velocidad medida, tanto de bajada como de subida. Mide la latencia con carga antes y después.

En routers sencillos, el QoS puede reducir la velocidad total porque exige procesador. Si la descarga cae mucho, apágalo.

## 7. Firmware

Actualízalo desde el propio panel. No lo apagues durante el proceso. En equipos del proveedor suele ser automático.

## 8. Cuándo comprar

Solo después de medir, y solo si el diagnóstico muestra que el router es el freno.

| Situación | Compra que resuelve |
|---|---|
| Casa pequeña, router solo de 2,4 GHz | Pedir cambio al proveedor antes de comprar |
| Zonas sin señal, varios pisos | Mesh Wi-Fi 6 de 2 o 3 nodos |
| Un solo equipo antiguo va lento | Adaptador USB Wi-Fi 6 |
| Plan de 1 Gbps y router Wi-Fi 5 | Router Wi-Fi 6 o superior |

En mesh, el nodo va a medio camino entre el router y la zona débil, donde todavía hay buena señal. Si se pone en la zona sin señal, repite una señal mala.

Un router caro no aumenta los megas del plan.
