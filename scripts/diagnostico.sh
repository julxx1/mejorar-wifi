#!/usr/bin/env bash
# Diagnóstico de Wi-Fi para macOS y Linux.
# Solo lectura: no cambia ninguna configuración y no requiere administrador.
# La prueba de velocidad usa servidores públicos de CacheFly y Cloudflare.
#
# Uso: bash scripts/diagnostico.sh [--sin-velocidad]

VELOCIDAD=1
for a in "$@"; do
  case "$a" in
    --sin-velocidad) VELOCIDAD=0 ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "Opción desconocida: $a" >&2; exit 2 ;;
  esac
done

SO="$(uname -s)"
tiene() { command -v "$1" >/dev/null 2>&1; }

# --- Wi-Fi -------------------------------------------------------------------
echo "=== CONEXIÓN ==="
if [ "$SO" = "Darwin" ]; then
  IFACE="$(networksetup -listallhardwareports | awk '/Wi-Fi|AirPort/{getline; print $2; exit}')"
  GW="$(route -n get default 2>/dev/null | awk '/gateway/{print $2}')"
  # Solo la red actual. macOS puede ocultar los nombres por privacidad.
  system_profiler SPAirPortDataType 2>/dev/null |
    awk '/Current Network Information/{f=1} /Other Local Wi-Fi Networks/{f=0} f' | LC_ALL=C tr -d '\000-\010\013-\037'
  echo
  echo "=== REDES VECINAS POR CANAL (sin nombres) ==="
  system_profiler SPAirPortDataType 2>/dev/null |
    awk '/Other Local Wi-Fi Networks/{f=1} f && /Channel:/{sub(/^ *Channel: */,""); print}' | sort | uniq -c
else
  IFACE="$(for d in /sys/class/net/*/wireless; do [ -e "$d" ] && basename "$(dirname "$d")" && break; done)"
  GW="$(ip route 2>/dev/null | awk '/^default/{print $3; exit}')"
  if [ -z "$IFACE" ]; then
    echo "No se encontró tarjeta Wi-Fi. Los datos de abajo miden la conexión que esté en uso."
  elif tiene nmcli; then
    LISTA="$(nmcli -t --escape no -f IN-USE,FREQ,CHAN,RATE,SIGNAL,SECURITY,SSID dev wifi list ifname "$IFACE" --rescan yes 2>/dev/null | LC_ALL=C tr -d '\000-\010\013-\037')"
    echo "Red actual (frecuencia : canal : velocidad máxima : señal % : seguridad : nombre)"
    echo "$LISTA" | sed -n 's/^\*:/  /p'
    ACTUAL="$(echo "$LISTA" | sed -n 's/^\*:\([^:]*:\)\{5\}//p' | head -1)"
    BASE="$(echo "$ACTUAL" | sed -E 's/[ _.-]*(2[.,]?4|5|6)[ _-]*([Gg]([Hh][Zz])?)?$//')"
    echo
    echo "=== OTRAS REDES CON NOMBRE PARECIDO (confirmar con el usuario) ==="
    if [ -n "$BASE" ]; then echo "$LISTA" | grep -v '^\*' | grep -iF -- ":$BASE" | sed 's/^ */  /' ; fi
    echo
    echo "=== REDES VISIBLES POR CANAL (sin nombres) ==="
    echo "$LISTA" | awk -F: '{print $2 ", canal " $3}' | sort | uniq -c
    if tiene iw; then
      echo
      iw dev "$IFACE" link 2>/dev/null | grep -E 'signal|bitrate|freq'
      iw dev "$IFACE" get power_save 2>/dev/null
    fi
  elif tiene iw; then
    iw dev "$IFACE" link
    iw dev "$IFACE" get power_save
  else
    echo "Faltan nmcli e iw para leer los datos del Wi-Fi."
  fi
fi
echo
echo "Router: ${GW:-sin dato}"
echo

# --- Latencia ----------------------------------------------------------------
resumen_ping() { grep -E 'packet loss|min/avg'; }
echo "=== LATENCIA ==="
if [ -n "$GW" ]; then echo "Hasta el router:"; ping -c 15 -i 0.2 "$GW" 2>/dev/null | resumen_ping; fi
echo "Hasta internet:"; ping -c 12 -i 0.2 1.1.1.1 2>/dev/null | resumen_ping
echo

# --- DNS ---------------------------------------------------------------------
echo "=== DNS (mediana) ==="
if tiene dig; then
  if [ "$SO" = "Darwin" ]; then DNS="$(scutil --dns | awk '/nameserver\[0\]/{print $3; exit}')"
  else DNS="$(awk '/^nameserver/{print $2; exit}' /etc/resolv.conf)"; fi
  echo "Actual: ${DNS:-sin dato}"
  VISTOS=" "
  for s in $DNS 1.1.1.1 1.1.1.2 9.9.9.9 8.8.8.8; do
    case "$VISTOS" in *" $s "*) continue ;; esac
    VISTOS="$VISTOS$s "
    MS="$(for d in wikipedia.org mozilla.org github.com spotify.com netflix.com linkedin.com youtube.com; do
      dig +time=1 +tries=1 "@$s" "$d" A 2>/dev/null | awk '/Query time/{print $4}'
    done | sort -n | awk '{v[NR]=$1} END{if (NR>=4) print v[int((NR+1)/2)]}')"
    echo "  $s: ${MS:-no responde}${MS:+ ms}"
  done
  # Direcciones reservadas para documentación (RFC 5737): ahí no hay servidores. Si algo contesta, alguien intercepta el DNS.
  INTER=no
  for s in 192.0.2.1 198.51.100.7 203.0.113.9; do
    if dig +short +time=1 +tries=1 "@$s" wikipedia.org A 2>/dev/null | grep -qE '^[0-9]+(\.[0-9]+){3}$'; then INTER=sí; break; fi
  done
  echo "  Consultas interceptadas: $INTER"
else
  echo "Omitido: falta dig."
fi
echo

# --- Velocidad ---------------------------------------------------------------
echo "=== VELOCIDAD ==="
if [ "$VELOCIDAD" = 0 ]; then
  echo "Omitida a pedido."
elif ! tiene curl; then
  echo "Omitida: falta curl."
else
  TMP="$(mktemp -d)" || exit 1
  trap 'rm -rf "$TMP"' EXIT
  # Dos servidores: al repetir la prueba, algunos bloquean por un rato.
  URL=""
  for u in 'https://cachefly.cachefly.net/200mb.test' 'https://speed.cloudflare.com/__down?bytes=90000000'; do
    case "$(curl -s -o /dev/null -r 0-0 --max-time 3 -w '%{http_code}' "$u")" in 200|206) URL="$u"; break ;; esac
  done
  echo "Servidor: ${URL:-ninguno disponible}"
  [ -n "$URL" ] && for i in 1 2 3 4 5 6; do
    curl -s -f -o /dev/null --max-time 9 -w '%{size_download} %{time_total} %{time_starttransfer}\n' "$URL" > "$TMP/b$i" &
  done
  sleep 2
  ping -c 25 -i 0.2 1.1.1.1 > "$TMP/ping" 2>/dev/null
  wait
  cat "$TMP"/b? 2>/dev/null | LC_ALL=C awk '$1 > 0 && $2 > $3 {s += $1*8/1e6/($2-$3); n++}
    END {if (n >= 3) printf "Bajada: %.1f Mbps\n", s; else print "El servidor de prueba rechazó la medición. Esperar unos minutos."}'
  echo "Latencia mientras descarga:"; resumen_ping < "$TMP/ping"
  head -c 25000000 /dev/zero > "$TMP/subida"
  curl -s -f -o /dev/null --max-time 6 -X POST --data-binary "@$TMP/subida" \
    -w '%{size_upload} %{time_total} %{time_pretransfer}\n' 'https://speed.cloudflare.com/__up' |
    LC_ALL=C awk '$1 > 0 && $2 > $3 {printf "Subida: %.1f Mbps\n", $1*8/1e6/($2-$3)}'
fi
echo
echo "Interpretar con la tabla del paso 2 de SKILL.md."
