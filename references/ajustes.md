# Catálogo de mejoras

Busca el código del hallazgo. Cada entrada dice qué hacer, quién lo hace, cómo se revierte y qué esperar.

Los comandos marcados **admin** necesitan PowerShell como administrador. Pide permiso antes de ejecutarlos y anota el valor anterior.

## Contenido

- [BANDA_24](#banda_24) · [BANDA_24_SIN_5G](#banda_24_sin_5g) · [SENAL_DEBIL](#senal_debil) · [CANAL_SATURADO y CANAL_SOLAPADO](#canal_saturado-y-canal_solapado)
- [CIFRADO_VIEJO y RED_ABIERTA](#cifrado_viejo-y-red_abierta) · [WIFI_INESTABLE](#wifi_inestable) · [PERDIDA_INTERNET](#perdida_internet) · [LATENCIA_CARGA](#latencia_carga)
- [TRAFICO_FONDO](#trafico_fondo) · [VPN_PROXY](#vpn_proxy) · [DNS_LENTO](#dns_lento) · [DNS_INTERCEPTADO](#dns_interceptado) · [AHORRO_ENERGIA](#ahorro_energia)
- [TCP_LIMITADO](#tcp_limitado) · [DRIVER_VIEJO](#driver_viejo) · [TOPE_INTERNET](#tope_internet)
- [Mitos](#mitos-lo-que-no-debes-hacer)

## BANDA_24

Suele ser la mejora más grande y es gratis. La banda de 2,4 GHz llega más lejos, pero es lenta y la comparten vecinos, Bluetooth y microondas. La de 5 GHz es mucho más rápida a corta y media distancia.

**La red de 5 GHz tiene otro nombre** (por ejemplo `MiCasa` y `MiCasa 5G`):

1. Confirma con el usuario que esa red es suya.
2. Pídele que se conecte desde el ícono de Wi-Fi, marque "Conectar automáticamente" y escriba la clave. Suele ser la misma de la otra red.
3. En Windows puedes abrirle la ventana: `Start-Process 'ms-settings:network-wifi'`.

**Ambas bandas comparten nombre:** el equipo elige solo y a veces elige mal.

1. Lo primero, sin riesgo: desconectar y volver a conectar el Wi-Fi cerca del router.
2. Si no cambia, en Windows se puede preferir 5 GHz en la tarjeta (**admin**, corta el Wi-Fi unos segundos). El nombre de la opción depende del fabricante, así que consúltalo antes:

   ```powershell
   Get-NetAdapterAdvancedProperty -Name 'Wi-Fi' | Where-Object DisplayName -match 'band|banda' | Format-List DisplayName,DisplayValue,ValidDisplayValues
   Set-NetAdapterAdvancedProperty -Name 'Wi-Fi' -DisplayName '<nombre exacto>' -DisplayValue '<valor de 5 GHz>'
   ```

   Usa "preferir 5 GHz", no "solo 5 GHz": con la segunda el equipo se queda sin red lejos del router.

**Que no vuelva a la red lenta.** Al despertar de la suspensión, Windows puede elegir la de 2,4 GHz porque aparece primero, y quedarse en ella. Revísalo si las redes tienen nombres distintos:

```powershell
netsh wlan show profile name="<red lenta>" | Select-String 'autom'        # anotar el valor actual
netsh wlan set profileparameter name="<red lenta>" autoSwitch=yes          # pasar a la preferida cuando este disponible
netsh wlan set profileorder name="<red rapida>" interface="Wi-Fi" priority=1
```

Comprueba suspendiendo el equipo un minuto y volviendo a mirar la banda. Si aún vuelve a la lenta, ponla en conexión manual con `connectionMode=manual`; en ese caso el usuario tendrá que elegirla a mano cuando esté lejos del router. Se revierte con `autoSwitch=no` y `connectionMode=auto`.

**Cuándo no conviene:** si la señal de 5 GHz es peor que -75 dBm, 2,4 GHz puede rendir más. Mide ambas y quédate con la mejor.

**Revertir:** conectarse de nuevo a la red anterior o restaurar el valor anotado.
**Esperar:** la velocidad del enlace suele multiplicarse por 3 a 8. La descarga sube solo hasta el tope del plan.

## BANDA_24_SIN_5G

El equipo no ve ninguna red propia de 5 GHz. Averigua cuál de estas causas aplica:

1. **Está apagada en el router.** Es lo más común y se activa gratis. Ver [router.md](router.md).
2. **El equipo no admite 5 GHz.** En Windows: `netsh wlan show drivers`. Si no aparece 802.11a, ac, ax ni be, hace falta un adaptador USB Wi-Fi 6, que es económico.
3. **El equipo está muy lejos.** Repite la medición junto al router.
4. **El router no la tiene.** Pide al proveedor un cambio de equipo; muchos lo hacen sin costo.

## SENAL_DEBIL

| Señal | Qué significa |
|---|---|
| -60 dBm o mejor | Excelente |
| -61 a -67 | Buena: videollamadas y video 4K |
| -68 a -72 | Justa |
| -73 a -80 | Débil: lentitud y cortes |
| Peor que -80 | Casi inutilizable |

En orden de costo:

1. **Mover el router** a un punto central, alto y despejado. Fuera de muebles, lejos del televisor, la nevera, el microondas, espejos y peceras. Ver [router.md](router.md).
2. **Mover el equipo** uno o dos metros, o girarlo. Un metal cercano basta para tapar la señal.
3. **Despejar el adaptador USB.** Un alargador lo aleja de la carcasa y de los puertos USB 3.0, que interfieren en 2,4 GHz.
4. **Sistema mesh** si la casa es grande o tiene varios pisos. Rinde mucho más que un repetidor barato, que suele perder cerca de la mitad de la velocidad.

**Esperar:** pasar de -78 a -60 dBm puede multiplicar la velocidad varias veces.

## CANAL_SATURADO y CANAL_SOLAPADO

Se cambia en el router. Ver [router.md](router.md), sección "Canal y ancho".

Si el usuario está en 2,4 GHz y tiene 5 GHz, resuelve primero la banda: es más efectivo que buscar el mejor canal de 2,4.

## CIFRADO_VIEJO y RED_ABIERTA

- **TKIP o WEP:** el estándar no permite velocidades de Wi-Fi 4 o superiores con estos cifrados, así que la red queda en 54 Mbps como máximo. Además son inseguros. En el router, elige **WPA2-AES** o **WPA2/WPA3**. Es de los pocos casos en que más seguridad también da más velocidad.
- **Red abierta:** cualquiera puede usar el internet del usuario. Recomienda WPA2-AES o WPA3 con una clave nueva.

Avisa que todos los equipos de la casa tendrán que conectarse otra vez si cambia la clave.

## WIFI_INESTABLE

El tramo entre el equipo y el router responde lento o pierde datos. Esto causa lag y cortes aunque la prueba de velocidad salga bien.

1. Revisa señal, banda y canal: son la causa más frecuente.
2. Reinicia el router: 30 segundos desconectado de la corriente. Avisa que la casa se queda sin internet unos minutos.
3. Apaga el Bluetooth un momento y mide. Interfiere en 2,4 GHz, no en 5 GHz.
4. Revisa el ahorro de energía y el controlador.
5. Compara con otro equipo en el mismo lugar. Si el otro va bien, el problema es del equipo; si ambos van mal, del router o de la señal.

## PERDIDA_INTERNET

El tramo hasta el router está sano, pero se pierden datos después de él. Causa cortes en llamadas y juegos aunque la velocidad sea buena, y ningún ajuste del Wi-Fi lo arregla.

1. Repite la medición dos o tres veces a horas distintas. Una pérdida aislada es normal.
2. Reinicia el router y revisa que el cable de fibra no esté doblado ni flojo. No lo desconectes ni mires su punta: la luz láser daña la vista.
3. Si continúa, repórtalo al proveedor con las cifras. Ver [proveedor.md](proveedor.md).

## LATENCIA_CARGA

Cuando alguien descarga, las videollamadas y juegos se traban. El router acumula datos en cola en lugar de repartir el turno. Se conoce como *bufferbloat*.

1. En el router, activa **SQM**, **Smart Queue** o **QoS** y fija el límite entre el 85 y el 95 % de la velocidad medida. Se sacrifica un poco de descarga máxima a cambio de estabilidad.
2. Si el router no lo ofrece, programa las descargas grandes y copias de seguridad para la noche.

**Revertir:** apagar la opción.

## TRAFICO_FONDO

Identifica quién consume antes de cerrar nada.

- **Windows:** Administrador de tareas > Procesos > ordenar por "Red". Para una vista más detallada, `resmon` > pestaña Red.
- **macOS:** Monitor de Actividad > Red. **Linux:** `nethogs` o `ss -tp`.

Culpables habituales: sincronización de nube, actualizaciones de juegos, copias de seguridad y torrents. Propón pausar o programar, no desinstalar.

En Windows, desactivar el envío de actualizaciones a otros equipos libera subida: Configuración > Windows Update > Opciones avanzadas > Optimización de distribución.

Si el tráfico no es de este equipo, mira la lista de dispositivos conectados en el router. Si hay desconocidos, cambia la clave del Wi-Fi.

## VPN_PROXY

Una VPN envía el tráfico por otro servidor, a veces en otro país.

- **Del trabajo o del colegio:** no la toques. Explica su efecto y sugiere hablar con soporte.
- **Personal:** pide al usuario que la pause y mida. Si la usa por privacidad, propón un servidor más cercano o el protocolo WireGuard.
- **Proxy que el usuario no reconoce:** puede ser software malicioso. Sugiere un análisis con su antivirus antes de cambiarlo.

## DNS_LENTO

El DNS traduce nombres de páginas a direcciones. Uno más rápido hace que las páginas **empiecen** a abrir antes. **No aumenta la velocidad de descarga**; acláralo siempre.

Antes de cambiarlo, mira qué hace el actual:

| DNS | Función |
|---|---|
| `9.9.9.9` Quad9 | Bloquea sitios maliciosos |
| `1.1.1.2` Cloudflare | Bloquea sitios maliciosos |
| `1.1.1.3` Cloudflare, `208.67.222.123` OpenDNS | Control parental |
| `94.140.14.14` AdGuard | Bloquea anuncios |
| `1.1.1.1` Cloudflare, `8.8.8.8` Google | Sin filtro |

Si el actual filtra, alguien lo eligió: propón uno que conserve esa función. Por ejemplo, de Quad9 a `1.1.1.2`, no a `1.1.1.1`. Si es del trabajo, no lo cambies.

**Windows (admin):**

```powershell
# Anotar el valor actual
(Get-DnsClientServerAddress -InterfaceAlias 'Wi-Fi' -AddressFamily IPv4).ServerAddresses
# Cambiar
Set-DnsClientServerAddress -InterfaceAlias 'Wi-Fi' -ServerAddresses 1.1.1.2,1.0.0.2
Clear-DnsClientCache
# Revertir si antes era automatico
Set-DnsClientServerAddress -InterfaceAlias 'Wi-Fi' -ResetServerAddresses
```

Si antes tenía direcciones propias, revierte escribiéndolas de nuevo: `-ResetServerAddresses` lo dejaría en automático.

**macOS:** `networksetup -setdnsservers Wi-Fi 1.1.1.2 1.0.0.2`. Para volver a automático: `networksetup -setdnsservers Wi-Fi empty`.

**Linux con NetworkManager:** `nmcli connection modify "<conexión>" ipv4.dns "1.1.1.2 1.0.0.2" ipv4.ignore-auto-dns yes` y luego `nmcli connection up "<conexión>"`.

Comprueba después que las páginas abran. Algunas redes de hotel u oficina exigen su propio DNS.

**Al medir, cuidado con la memoria de Windows.** `Resolve-DnsName` guarda la primera respuesta, así que el primer servidor consultado parece lento y los demás rápidos. El script consulta de forma directa y rota el orden para evitarlo.

## DNS_INTERCEPTADO

Alguien entre el equipo e internet, por lo general el proveedor y a veces el router, contesta las consultas DNS en lugar del servidor elegido. Consecuencias:

- Cambiar de DNS no acelera nada: siempre responde el mismo.
- **Los filtros no se aplican.** Si el usuario eligió un DNS que bloquea sitios maliciosos, anuncios o contenido para adultos, hoy no lo protege. Díselo con claridad, sobre todo si lo usa como control parental.

No es necesariamente un ataque: muchos proveedores lo hacen para ahorrar tráfico o cumplir bloqueos legales. En redes del trabajo o del colegio es normal; no intentes evitarlo ahí.

**Solución: DNS cifrado (DoH).** La consulta viaja protegida y nadie puede contestarla en su lugar. Lo activa el usuario:

- **Windows 11:** Configuración > Red e Internet > Wi-Fi > propiedades de la red > Asignación de servidor DNS > Editar > Manual > IPv4. Escribe el DNS y en "DNS sobre HTTPS" elige "Activado (plantilla automática)". Windows ya conoce Quad9, Cloudflare y Google. Para otros hay que escribir la plantilla que publica cada servicio.
- **Android:** Ajustes > Conexiones > Más ajustes > DNS privado.
- **Navegador:** Chrome, Edge y Firefox tienen "DNS seguro" en Privacidad y seguridad. Protege solo ese navegador.

**Comprobar que el filtro volvió:** con Quad9, `nslookup isitblocked.org` debe fallar; con AdGuard, `nslookup doubleclick.net` debe dar `0.0.0.0`. Nota: `nslookup` consulta sin cifrar, así que para probar DNS cifrado usa `Resolve-DnsName isitblocked.org` después de `Clear-DnsClientCache`, o abre el sitio en el navegador.

**Revertir:** volver a "Automático (DHCP)" o apagar "DNS sobre HTTPS".
**Esperar:** más privacidad y filtros que funcionan. No aumenta la velocidad; la primera consulta de cada sitio puede tardar un poco más.

## AHORRO_ENERGIA

La tarjeta se duerme entre envíos y añade latencia. En Windows el valor va de 0 (rendimiento máximo) a 3 (ahorro máximo), con uno para corriente y otro para batería.

```powershell
$sub = '19cbb8fa-5279-450e-9fac-8a3d5fedd0c1'; $opt = '12bbebe6-58d6-4636-95bb-3217ef867c1a'
powercfg /setacvalueindex SCHEME_CURRENT $sub $opt 0    # con corriente
powercfg /setdcvalueindex SCHEME_CURRENT $sub $opt 0    # con bateria (opcional)
powercfg /setactive SCHEME_CURRENT
```

Con corriente no tiene desventaja. Con batería reduce algo la autonomía: que decida el usuario. Si el equipo casi siempre está enchufado y ese valor ya es 0, no esperes mejora.

**Revertir:** los mismos comandos con el número anotado.
**Linux:** `iw dev <interfaz> set power_save off`. Dura hasta la siguiente conexión.

## TCP_LIMITADO

Windows ajusta solo cuántos datos recibe a la vez. Muchos "optimizadores" lo desactivan y frenan las descargas. Devuélvelo a su valor de fábrica (**admin**):

```powershell
netsh int tcp set global autotuninglevel=normal
```

**Esperar:** en conexiones rápidas o servidores lejanos, la mejora puede ser grande.

## DRIVER_VIEJO

1. Windows Update > Opciones avanzadas > Actualizaciones opcionales > Controladores.
2. Si no hay nada, la página de soporte del fabricante del equipo.

Descarga controladores solo del fabricante. Los sitios y programas de "actualizar drivers" suelen traer publicidad o malware.

**Revertir:** Administrador de dispositivos > tarjeta Wi-Fi > Propiedades > Controlador > Revertir.

Si el equipo funciona bien, un controlador antiguo no es motivo suficiente para actualizar.

## TOPE_INTERNET

El Wi-Fi ya no es el freno. Ver [proveedor.md](proveedor.md).

## Mitos: lo que no debes hacer

| Consejo popular | Por qué no |
|---|---|
| Liberar el "20 % de ancho de banda reservado" por QoS | Windows solo lo reserva para programas que lo pidan. No se gana nada |
| Desactivar el ajuste automático de TCP | Frena las conexiones rápidas |
| Desactivar IPv6 | No acelera y puede romper funciones |
| Programas "aceleradores" o "boosters" | Cambian ajustes al azar y algunos traen malware |
| Desactivar antivirus o firewall | Riesgo real a cambio de casi nada |
| Papel aluminio o latas en las antenas | Resultado impredecible |
| Subir la potencia del router al máximo siempre | El celular o el PC siguen respondiendo con la misma potencia |
| Usar 40 MHz en 2,4 GHz en un edificio | Aumenta la interferencia y suele empeorar |
| Limpiar DNS o reiniciar Winsock como rutina | Repara fallas concretas; no acelera una red sana |
