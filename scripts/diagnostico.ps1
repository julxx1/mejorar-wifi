<#
.SYNOPSIS
  Diagnostico de Wi-Fi para Windows 10 y 11.

.DESCRIPTION
  Solo lectura: no cambia ninguna configuracion y no requiere administrador.
  Mide senal, banda, canal, latencia, velocidad y DNS, y termina con una lista de hallazgos.
  Los codigos de los hallazgos se explican en references/ajustes.md.

  Privacidad: el archivo de -Guardar contiene solo cifras, sin nombres de redes ni direcciones.
  La prueba de velocidad usa servidores publicos de CacheFly y Cloudflare.

.PARAMETER Guardar
  Ruta de un archivo JSON donde guardar las cifras de esta medicion.
.PARAMETER Comparar
  Ruta de un JSON guardado antes. Muestra una tabla de antes y ahora.
.PARAMETER SinVelocidad
  Omite la prueba de velocidad (no gasta datos).
.PARAMETER ForzarVelocidad
  Hace la prueba aunque Windows marque la conexion como de uso medido.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File scripts\diagnostico.ps1 -Guardar "$env:TEMP\wifi-antes.json"
#>
[CmdletBinding()]
param(
  [string]$Guardar,
  [string]$Comparar,
  [switch]$SinVelocidad,
  [switch]$ForzarVelocidad
)

# Texto sin tildes a proposito: PowerShell 5.1 lee mal los .ps1 UTF-8 sin BOM.
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'

if (-not ('WifiNative' -as [type])) {
Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;

public class WifiBss {
  public string Ssid; public string Bssid; public int Rssi; public double FreqMHz;
  public int LoadPct = -1; public int Stations = -1;
}
public class WifiConn {
  public Guid Interface; public bool Connected; public string Ssid; public string Bssid;
  public int Quality; public double RxMbps; public double TxMbps; public int Auth; public int Cipher;
}

// API nativa de Windows: a diferencia de netsh, no depende del idioma del sistema.
public static class WifiNative {
  [DllImport("wlanapi.dll")] static extern int WlanOpenHandle(uint v, IntPtr r, out uint n, out IntPtr h);
  [DllImport("wlanapi.dll")] static extern int WlanCloseHandle(IntPtr h, IntPtr r);
  [DllImport("wlanapi.dll")] static extern int WlanEnumInterfaces(IntPtr h, IntPtr r, out IntPtr list);
  [DllImport("wlanapi.dll")] static extern int WlanScan(IntPtr h, ref Guid g, IntPtr s, IntPtr ie, IntPtr r);
  [DllImport("wlanapi.dll")] static extern int WlanQueryInterface(IntPtr h, ref Guid g, int op, IntPtr r, out int size, out IntPtr data, IntPtr type);
  [DllImport("wlanapi.dll")] static extern int WlanGetNetworkBssList(IntPtr h, ref Guid g, IntPtr ssid, int bssType, bool sec, IntPtr r, out IntPtr list);
  [DllImport("wlanapi.dll")] static extern void WlanFreeMemory(IntPtr p);

  static string ReadSsid(IntPtr p) {
    int len = Math.Max(0, Math.Min(32, Marshal.ReadInt32(p)));
    byte[] b = new byte[len];
    Marshal.Copy(IntPtr.Add(p, 4), b, 0, len);
    StringBuilder sb = new StringBuilder();
    foreach (char c in Encoding.UTF8.GetString(b)) if (!char.IsControl(c)) sb.Append(c);
    return sb.ToString();
  }
  static string ReadMac(IntPtr p) {
    byte[] b = new byte[6]; Marshal.Copy(p, b, 0, 6);
    return BitConverter.ToString(b);
  }

  public static List<WifiConn> Connections() {
    List<WifiConn> res = new List<WifiConn>();
    uint n; IntPtr h, list;
    if (WlanOpenHandle(2, IntPtr.Zero, out n, out h) != 0) return res;
    try {
      if (WlanEnumInterfaces(h, IntPtr.Zero, out list) != 0) return res;
      int count = Marshal.ReadInt32(list);
      for (int i = 0; i < count; i++) {
        IntPtr item = IntPtr.Add(list, 8 + i * 532);
        WifiConn c = new WifiConn();
        c.Interface = (Guid)Marshal.PtrToStructure(item, typeof(Guid));
        Guid g = c.Interface; int size; IntPtr d;
        if (WlanQueryInterface(h, ref g, 7, IntPtr.Zero, out size, out d, IntPtr.Zero) == 0) {
          c.Connected = Marshal.ReadInt32(d) == 1;
          c.Ssid = ReadSsid(IntPtr.Add(d, 520));
          c.Bssid = ReadMac(IntPtr.Add(d, 560));
          c.Quality = Marshal.ReadInt32(d, 576);
          c.RxMbps = Marshal.ReadInt32(d, 580) / 1000.0;
          c.TxMbps = Marshal.ReadInt32(d, 584) / 1000.0;
          c.Auth = Marshal.ReadInt32(d, 596);
          c.Cipher = Marshal.ReadInt32(d, 600);
          WlanFreeMemory(d);
        }
        res.Add(c);
      }
      WlanFreeMemory(list);
    } finally { WlanCloseHandle(h, IntPtr.Zero); }
    return res;
  }

  public static int LastError;
  public static List<WifiBss> Scan(Guid g, int waitMs) {
    List<WifiBss> res = new List<WifiBss>();
    uint n; IntPtr h, list;
    LastError = WlanOpenHandle(2, IntPtr.Zero, out n, out h);
    if (LastError != 0) return res;
    try {
      WlanScan(h, ref g, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero);
      System.Threading.Thread.Sleep(waitMs);
      LastError = WlanGetNetworkBssList(h, ref g, IntPtr.Zero, 3, false, IntPtr.Zero, out list);
      if (LastError != 0) return res;
      int count = Marshal.ReadInt32(list, 4);
      for (int i = 0; i < count; i++) {
        IntPtr e = IntPtr.Add(list, 8 + i * 360);
        WifiBss b = new WifiBss();
        b.Ssid = ReadSsid(e);
        b.Bssid = ReadMac(IntPtr.Add(e, 40));
        b.Rssi = Marshal.ReadInt32(e, 56);
        b.FreqMHz = (uint)Marshal.ReadInt32(e, 92) / 1000.0;
        int off = Marshal.ReadInt32(e, 352), len = Marshal.ReadInt32(e, 356), p = 0;
        while (p + 2 <= len) {
          int id = Marshal.ReadByte(e, off + p), l = Marshal.ReadByte(e, off + p + 1);
          if (p + 2 + l > len) break;
          if (id == 11 && l >= 5) { // BSS Load: equipos conectados y ocupacion del canal
            b.Stations = Marshal.ReadByte(e, off + p + 2) + 256 * Marshal.ReadByte(e, off + p + 3);
            b.LoadPct = (int)Math.Round(Marshal.ReadByte(e, off + p + 4) * 100.0 / 255.0);
          }
          p += 2 + l;
        }
        res.Add(b);
      }
      WlanFreeMemory(list);
    } finally { WlanCloseHandle(h, IntPtr.Zero); }
    return res;
  }
}
'@
}

function Get-Banda([double]$f) { if ($f -le 0) { $null } elseif ($f -lt 3000) { '2.4' } elseif ($f -lt 5925) { '5' } else { '6' } }
function Get-Canal([double]$f) {
  if ($f -le 0) { $null } elseif ($f -eq 2484) { 14 } elseif ($f -lt 3000) { [int](($f - 2407) / 5) }
  elseif ($f -lt 5925) { [int](($f - 5000) / 5) } else { [int](($f - 5950) / 5) }
}
function Get-Mediana($v) { $o = @($v | Sort-Object); if ($o.Count) { $o[[int][math]::Floor(($o.Count - 1) / 2)] } else { $null } }
# Las redes de un mismo router suelen compartir casi toda la direccion fisica.
function Get-Raiz([string]$mac) {
  $p = $mac -split '-'; if ($p.Count -ne 6) { return '' }
  '{0:X2}-{1}' -f ([Convert]::ToInt32($p[0], 16) -band 0xFD), ($p[1..4] -join '-')
}
function Get-NombreBase([string]$s) { ($s -replace '(?i)[\s_\-\.]*(2[\.,]?4|5|6)[\s_\-]*(g|ghz)?$', '').Trim().ToLowerInvariant() }

function Measure-Ping([string]$Destino, [int]$Veces = 15, [int]$PausaMs = 100) {
  $p = New-Object System.Net.NetworkInformation.Ping; $t = @(); $mal = 0
  for ($i = 0; $i -lt $Veces; $i++) {
    try { $r = $p.Send($Destino, 1000); if ($r.Status -eq 'Success') { $t += [double]$r.RoundtripTime } else { $mal++ } } catch { $mal++ }
    Start-Sleep -Milliseconds $PausaMs
  }
  [pscustomobject]@{
    Mediana = Get-Mediana $t
    Peor    = if ($t.Count) { ($t | Measure-Object -Maximum).Maximum } else { $null }
    Perdida = [math]::Round(100 * $mal / $Veces)
  }
}
# Consulta DNS directa por UDP; devuelve milisegundos o nada si no hay respuesta.
# Resolve-DnsName no sirve para comparar: Windows recuerda la primera respuesta y los demas servidores parecen rapidos.
function Measure-Dns([string]$Servidor, [string]$Nombre, [int]$EsperaMs = 1000) {
  $id = Get-Random -Minimum 1 -Maximum 65535
  $q = New-Object Collections.Generic.List[byte]
  $q.AddRange([byte[]]@(($id -shr 8), ($id -band 255), 1, 0, 0, 1, 0, 0, 0, 0, 0, 0))
  foreach ($l in $Nombre.Split('.')) { $q.Add([byte]$l.Length); $q.AddRange([Text.Encoding]::ASCII.GetBytes($l)) }
  $q.AddRange([byte[]]@(0, 0, 1, 0, 1))
  $u = New-Object Net.Sockets.UdpClient; $u.Client.ReceiveTimeout = $EsperaMs
  try {
    $u.Connect($Servidor, 53); $ep = New-Object Net.IPEndPoint ([Net.IPAddress]::Any), 0
    $w = [Diagnostics.Stopwatch]::StartNew(); [void]$u.Send($q.ToArray(), $q.Count)
    do { $r = $u.Receive([ref]$ep) } while (($r[0] * 256 + $r[1]) -ne $id)
    $w.Elapsed.TotalMilliseconds
  } catch { } finally { $u.Close() }
}
function Show-Num($v, [string]$u) { if ($null -eq $v) { 'sin dato' } else { "$v $u" } }

$hallazgos = New-Object System.Collections.ArrayList
function Add-Hallazgo([string]$c, [string]$t) { [void]$hallazgos.Add([pscustomobject]@{ Codigo = $c; Detalle = $t }) }

# --- Wi-Fi -------------------------------------------------------------------
$con = [WifiNative]::Connections()
if (-not $con.Count) { 'No se encontro tarjeta Wi-Fi activa. Revisa que el Wi-Fi este encendido.'; exit 1 }
$c = $con | Where-Object Connected | Select-Object -First 1
if (-not $c) { 'El Wi-Fi no esta conectado a ninguna red. Conectate y repite (si usas cable, este diagnostico no aplica).'; exit 1 }

$ad = Get-NetAdapter | Where-Object { [guid]$_.InterfaceGuid -eq $c.Interface } | Select-Object -First 1
$gw = (Get-NetRoute -InterfaceIndex $ad.ifIndex -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1).NextHop

$redes = [WifiNative]::Scan($c.Interface, 4500)
$scanError = [WifiNative]::LastError
$actual = $redes | Where-Object Bssid -eq $c.Bssid | Select-Object -First 1
$banda = if ($actual) { Get-Banda $actual.FreqMHz }
$canal = if ($actual) { Get-Canal $actual.FreqMHz }
$rssi = if ($actual) { $actual.Rssi } else { [int]($c.Quality / 2 - 100) }

$raiz = Get-Raiz $c.Bssid; $base = Get-NombreBase $c.Ssid
$propias = @($redes | Where-Object { $_.Bssid -ne $c.Bssid -and $_.Ssid -and ((Get-Raiz $_.Bssid) -eq $raiz -or ($base -and (Get-NombreBase $_.Ssid) -eq $base)) })
$vecinas = @($redes | Where-Object { $_.Bssid -ne $c.Bssid -and (Get-Raiz $_.Bssid) -ne $raiz -and $propias -notcontains $_ })

$cifrado = switch ($c.Cipher) { 0 { 'ninguno' } 1 { 'WEP' } 2 { 'TKIP' } 4 { 'AES' } 5 { 'WEP' } 257 { 'WEP' } 8 { 'AES-GCM' } 9 { 'AES-GCM' } default { "codigo $_" } }

'=== CONEXION ==='
"Red actual:        $($c.Ssid)"
"Banda y canal:     $(if ($banda) { "$banda GHz, canal $canal" } else { 'sin dato' })"
"Senal:             $rssi dBm"
"Enlace con router: $([math]::Round($c.RxMbps)) Mbps bajada / $([math]::Round($c.TxMbps)) Mbps subida"
"Cifrado:           $cifrado"
if ($actual -and $actual.LoadPct -ge 0) { "Ocupacion canal:   $($actual.LoadPct) %   Equipos conectados a esta red: $($actual.Stations)" }
"Tarjeta:           $($ad.InterfaceDescription)  (controlador del $($ad.DriverDate))"
"Router:            $gw"
''
'=== OTRAS REDES QUE PARECEN DEL MISMO ROUTER (confirmar con el usuario) ==='
if ($propias.Count) {
  foreach ($r in $propias | Sort-Object Rssi -Descending) { "  '$($r.Ssid)'  $(Get-Banda $r.FreqMHz) GHz, canal $(Get-Canal $r.FreqMHz), $($r.Rssi) dBm$(if ($r.LoadPct -ge 0) { ", ocupacion $($r.LoadPct) %" })" }
} else { '  Ninguna' }
''
'=== REDES VECINAS POR CANAL (sin nombres) ==='
if ($vecinas.Count) {
  $vecinas | Group-Object { "$(Get-Banda $_.FreqMHz) GHz canal $(Get-Canal $_.FreqMHz)" } | Sort-Object Name | ForEach-Object { "  $($_.Name): $($_.Count) red(es), la mas fuerte $(($_.Group | Measure-Object Rssi -Maximum).Maximum) dBm" }
} else { '  Ninguna visible' }
if ($scanError -eq 5) { '  AVISO: Windows bloqueo la lista de redes. Activar: Configuracion > Privacidad y seguridad > Ubicacion > permitir a aplicaciones de escritorio.' }
''

# --- Equipo ------------------------------------------------------------------
$pw = (powercfg /q SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a) -join "`n"
$pwVals = @([regex]::Matches($pw, '0x([0-9a-fA-F]{8})') | ForEach-Object { [Convert]::ToInt32($_.Groups[1].Value, 16) })
$ahorroAC = if ($pwVals.Count -ge 2) { $pwVals[-2] }; $ahorroDC = if ($pwVals.Count -ge 2) { $pwVals[-1] }
$tcp = try { [string](Get-NetTCPSetting -SettingName Internet -ErrorAction Stop).AutoTuningLevelLocal } catch { $null }
$proxy = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' -ErrorAction SilentlyContinue).ProxyEnable -eq 1
$vpn = @(Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -match 'VPN|WireGuard|Wintun|TAP-|OpenVPN|Tailscale|AnyConnect|Fortinet|GlobalProtect|WARP' }).Count -gt 0
if (-not $vpn) { $vpn = @(Get-VpnConnection -ErrorAction SilentlyContinue | Where-Object ConnectionStatus -eq 'Connected').Count -gt 0 }
$medida = try { [void][Windows.Networking.Connectivity.NetworkInformation, Windows.Networking.Connectivity, ContentType = WindowsRuntime]; [string][Windows.Networking.Connectivity.NetworkInformation]::GetInternetConnectionProfile().GetConnectionCost().NetworkCostType -ne 'Unrestricted' } catch { $false }

$x = (Get-NetAdapterStatistics -Name $ad.Name).ReceivedBytes; Start-Sleep 2
$fondo = [math]::Round(((Get-NetAdapterStatistics -Name $ad.Name).ReceivedBytes - $x) * 8 / 2e6, 1)

'=== EQUIPO ==='
"Ahorro de energia Wi-Fi (0 = rendimiento maximo): con corriente $ahorroAC, con bateria $ahorroDC"
"Ajuste automatico TCP: $tcp"
"VPN activa: $(if ($vpn) { 'si' } else { 'no' })   Proxy: $(if ($proxy) { 'si' } else { 'no' })   Conexion de uso medido: $(if ($medida) { 'si' } else { 'no' })"
"Trafico de fondo: $fondo Mbps"
''

# --- Latencia y DNS ----------------------------------------------------------
$pr = if ($gw) { Measure-Ping $gw }
$destino = '1.1.1.1'; $pi0 = Measure-Ping $destino 12
if ($pi0.Perdida -eq 100) { $destino = '8.8.8.8'; $pi0 = Measure-Ping $destino 12 }
# Una perdida aislada no prueba nada: se confirma con mas envios a otro destino.
$perdidaReal = if ($pi0.Perdida -gt 5) { (Measure-Ping $(if ($destino -eq '1.1.1.1') { '8.8.8.8' } else { '9.9.9.9' }) 40).Perdida } else { 0 }

$dnsActual = @((Get-DnsClientServerAddress -InterfaceIndex $ad.ifIndex -AddressFamily IPv4).ServerAddresses)
$dominios = 'wikipedia.org', 'mozilla.org', 'github.com', 'spotify.com', 'netflix.com', 'linkedin.com', 'youtube.com'
$dns = [ordered]@{}; $tiempos = @{}
$srvDns = @(@($dnsActual | Select-Object -First 1) + '1.1.1.1', '1.1.1.2', '9.9.9.9', '8.8.8.8' | Where-Object { $_ } | Select-Object -Unique)
foreach ($s in $srvDns) { $tiempos[$s] = @() }
# Se rota el orden para que ningun servidor tenga ventaja por ir despues de otro.
for ($v = 0; $v -lt 2 * $dominios.Count; $v++) {
  for ($k = 0; $k -lt $srvDns.Count; $k++) { $s = $srvDns[($k + $v) % $srvDns.Count]; $tiempos[$s] += Measure-Dns $s $dominios[$v % $dominios.Count] }
}
foreach ($s in $srvDns) { $ok = @($tiempos[$s] | Where-Object { $null -ne $_ }); $dns[$s] = if ($ok.Count -ge $dominios.Count) { [math]::Round((Get-Mediana $ok)) } else { $null } }

# Direcciones reservadas para documentacion (RFC 5737): ahi no hay servidores. Si algo contesta, alguien intercepta el DNS.
$dnsInterceptado = $false
foreach ($s in '192.0.2.1', '198.51.100.7', '203.0.113.9') { if ($null -ne (Measure-Dns $s 'wikipedia.org' 700)) { $dnsInterceptado = $true; break } }
$claveDoh = "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\InterfaceSpecificParameters\$($ad.InterfaceGuid)\DohInterfaceSettings\Doh\$($dnsActual | Select-Object -First 1)"
$dnsCifrado = $dnsActual.Count -gt 0 -and ((Test-Path $claveDoh) -or [bool](Get-DnsClientDohServerAddress -ServerAddress $dnsActual[0] -ErrorAction SilentlyContinue).AutoUpgrade)
$dnsMs = if ($dnsActual.Count) { $dns[[string]$dnsActual[0]] }

'=== LATENCIA ==='
"Hasta el router:   $(Show-Num $pr.Mediana 'ms') (peor $(Show-Num $pr.Peor 'ms'), perdida $($pr.Perdida) %)"
"Hasta internet:    $(Show-Num $pi0.Mediana 'ms') (peor $(Show-Num $pi0.Peor 'ms'), perdida $($pi0.Perdida) %)"
''
'=== DNS (mediana) ==='
foreach ($k in $dns.Keys) { "  $k$(if ($dnsActual -contains $k) { ' (actual)' }): $(if ($null -eq $dns[$k]) { 'no responde' } else { "$($dns[$k]) ms" })" }
"  DNS cifrado en Windows: $(if ($dnsCifrado) { 'si' } else { 'no' })   Consultas interceptadas: $(if ($dnsInterceptado) { 'si' } else { 'no' })"
''

# --- Velocidad ---------------------------------------------------------------
$bajada = $null; $subida = $null; $pingCarga = $null
$corta = $false; $servidor = $null
$antes = if ($Comparar -and (Test-Path $Comparar)) { Get-Content $Comparar -Raw | ConvertFrom-Json }
'=== VELOCIDAD ==='
if ($SinVelocidad) { 'Omitida a pedido.' }
elseif ($medida -and -not $ForzarVelocidad) { 'Omitida: Windows marca esta conexion como de uso medido. Con permiso del usuario, repetir con -ForzarVelocidad.' }
elseif (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) { 'Omitida: falta curl.exe (incluido en Windows 10 1803 o posterior).' }
else {
  # Dos servidores: al repetir la prueba, algunos bloquean por un rato. Al comparar se prefiere el de la medicion anterior.
  $servidores = [ordered]@{
    CacheFly   = 'https://cachefly.cachefly.net/200mb.test'
    Cloudflare = 'https://speed.cloudflare.com/__down?bytes=90000000'
  }
  $orden = @($antes.servidor) + @($servidores.Keys) | Where-Object { $_ -and $servidores.Contains($_) } | Select-Object -Unique
  foreach ($s in $orden) {
    if ((curl.exe -s -o NUL -r 0-0 --max-time 2 -w '%{http_code}' $servidores[$s]) -in '200', '206') { $servidor = $s; break }
  }
}
if ($servidor) {
  $procs = @(1..6 | ForEach-Object { $q = Start-Process curl.exe -ArgumentList '-s', '-f', '-o', 'NUL', '--max-time', '20', $servidores[$servidor] -WindowStyle Hidden -PassThru; $null = $q.Handle; $q })
  Start-Sleep 2
  $rx0 = (Get-NetAdapterStatistics -Name $ad.Name).ReceivedBytes; $reloj = [Diagnostics.Stopwatch]::StartNew()
  $pingCarga = Measure-Ping $destino 22 250
  $rx1 = (Get-NetAdapterStatistics -Name $ad.Name).ReceivedBytes; $reloj.Stop()
  $corta = @($procs | Where-Object { $_.HasExited -and $_.ExitCode -eq 0 }).Count -gt 0
  $rechazo = @($procs | Where-Object { $_.HasExited -and $_.ExitCode -ne 0 }).Count
  $procs | Where-Object { -not $_.HasExited } | Stop-Process -Force -ErrorAction SilentlyContinue
  if ($rechazo -ge 3) { "$servidor corto la medicion (suele pasar al repetirla muchas veces). Esperar unos minutos." }
  else {
    $bajada = [math]::Round(($rx1 - $rx0) * 8 / 1e6 / $reloj.Elapsed.TotalSeconds, 1)
    "Bajada: $bajada Mbps (servidor: $servidor)$(if ($corta) { '  (la prueba termino antes de tiempo: la velocidad real puede ser mayor)' })"
    "Latencia mientras descarga: $(Show-Num $pingCarga.Mediana 'ms') (peor $(Show-Num $pingCarga.Peor 'ms'))"
  }
  $tmp = Join-Path $env:TEMP ("wifi-subida-{0}.bin" -f [guid]::NewGuid())
  try {
    [IO.File]::WriteAllBytes($tmp, (New-Object byte[] 25000000))
    $u = (curl.exe -s -f -o NUL --max-time 6 -X POST --data-binary "@$tmp" -w '%{size_upload} %{time_total} %{time_pretransfer}' 'https://speed.cloudflare.com/__up') -split ' '
    $seg = [double]$u[1] - [double]$u[2]
    if ([double]$u[0] -gt 0 -and $seg -gt 0) { $subida = [math]::Round([double]$u[0] * 8 / 1e6 / $seg, 1); "Subida: $subida Mbps" }
  } finally { Remove-Item $tmp -ErrorAction SilentlyContinue }
}
elseif ($orden) { 'Ningun servidor de prueba acepto la medicion (suele pasar al repetirla muchas veces). Esperar unos minutos.' }
''

# --- Hallazgos ---------------------------------------------------------------
$mejor5 = $propias | Where-Object { (Get-Banda $_.FreqMHz) -in '5', '6' } | Sort-Object Rssi -Descending | Select-Object -First 1
if ($banda -eq '2.4') {
  if ($mejor5 -and $mejor5.Rssi -ge -72) { Add-Hallazgo 'BANDA_24' "Conectado a 2.4 GHz; '$($mejor5.Ssid)' ofrece $(Get-Banda $mejor5.FreqMHz) GHz con $($mejor5.Rssi) dBm." }
  elseif ($mejor5) { Add-Hallazgo 'BANDA_24' "Hay 5 GHz propia pero llega debil ($($mejor5.Rssi) dBm). Acercarse o medir ambas antes de cambiar." }
  elseif ($scanError -eq 0) { Add-Hallazgo 'BANDA_24_SIN_5G' 'Conectado a 2.4 GHz y no se ve una red propia de 5 GHz.' }
}
if ($rssi -lt -70) { Add-Hallazgo 'SENAL_DEBIL' "$rssi dBm." }
if ($cifrado -in 'WEP', 'TKIP') { Add-Hallazgo 'CIFRADO_VIEJO' "$cifrado limita la red a 54 Mbps y es inseguro." }
if ($cifrado -eq 'ninguno') { Add-Hallazgo 'RED_ABIERTA' 'La red no tiene clave.' }
if ($canal) {
  $margen = if ($banda -eq '2.4') { 4 } else { 12 }
  $encima = @($vecinas | Where-Object { (Get-Banda $_.FreqMHz) -eq $banda -and [math]::Abs((Get-Canal $_.FreqMHz) - $canal) -le $margen -and $_.Rssi -ge -75 }).Count
  if ($actual.LoadPct -ge 50 -or $encima -ge 3) { Add-Hallazgo 'CANAL_SATURADO' "Ocupacion $(if ($actual.LoadPct -ge 0) { "$($actual.LoadPct) %" } else { 'sin dato' }), $encima vecina(s) fuerte(s) encima." }
  if ($banda -eq '2.4' -and $canal -notin 1, 6, 11) { Add-Hallazgo 'CANAL_SOLAPADO' "Canal $canal; conviene 1, 6 u 11." }
}
if ($pr -and $pr.Perdida -lt 100 -and ($pr.Mediana -gt 15 -or $pr.Perdida -gt 5)) { Add-Hallazgo 'WIFI_INESTABLE' "Router a $($pr.Mediana) ms con $($pr.Perdida) % de perdida." }
if ($pingCarga -and $null -ne $pingCarga.Mediana -and $null -ne $pi0.Mediana -and ($pingCarga.Mediana - $pi0.Mediana) -gt 60) { Add-Hallazgo 'LATENCIA_CARGA' "Sube de $($pi0.Mediana) a $($pingCarga.Mediana) ms al descargar." }
if ($perdidaReal -gt 5 -and $perdidaReal -lt 100 -and $pr.Perdida -le 5) { Add-Hallazgo 'PERDIDA_INTERNET' "Se pierde $perdidaReal % hacia internet y $($pr.Perdida) % hasta el router." }
if ($fondo -gt 5) { Add-Hallazgo 'TRAFICO_FONDO' "$fondo Mbps sin hacer nada." }
if ($vpn -or $proxy) { Add-Hallazgo 'VPN_PROXY' 'El trafico puede estar pasando por otro servidor.' }
$mejorDns = $dns.GetEnumerator() | Where-Object { $null -ne $_.Value } | Sort-Object Value | Select-Object -First 1
if ($dnsInterceptado -and -not $dnsCifrado) { Add-Hallazgo 'DNS_INTERCEPTADO' 'Alguien en el camino contesta las consultas DNS. Cambiar de DNS no tendra efecto y los filtros del DNS elegido no se aplican.' }
elseif (-not $dnsCifrado -and $null -ne $dnsMs -and $mejorDns -and ($dnsMs - $mejorDns.Value) -ge 20) { Add-Hallazgo 'DNS_LENTO' "Actual $dnsMs ms; $($mejorDns.Key) tarda $($mejorDns.Value) ms. No afecta la velocidad de descarga." }
if ($ahorroAC -gt 0 -or $ahorroDC -gt 0) { Add-Hallazgo 'AHORRO_ENERGIA' "Con corriente $ahorroAC, con bateria $ahorroDC.$(if ($ahorroAC -eq 0) { ' Solo influye con bateria.' })" }
if ($tcp -and $tcp -ne 'Normal') { Add-Hallazgo 'TCP_LIMITADO' "Valor actual: $tcp." }
$fechaDrv = try { [datetime]$ad.DriverDate } catch { $null }
if ($fechaDrv -and $fechaDrv -lt (Get-Date).AddYears(-3)) { Add-Hallazgo 'DRIVER_VIEJO' "Controlador del $($ad.DriverDate)." }
if ($bajada -and -not $corta -and $rssi -ge -70 -and $bajada -lt 0.4 * $c.RxMbps -and $pr.Mediana -le 10 -and $pr.Perdida -le 5) { Add-Hallazgo 'TOPE_INTERNET' "El enlace Wi-Fi da para mas que los $bajada Mbps medidos. Comparar con los megas del plan." }

'=== HALLAZGOS (ver references/ajustes.md) ==='
if ($hallazgos.Count) { $hallazgos | ForEach-Object { "  [$($_.Codigo)] $($_.Detalle)" } } else { '  Ninguno: el Wi-Fi esta en buen estado.' }

# --- Guardar y comparar ------------------------------------------------------
$m = [ordered]@{
  fecha = (Get-Date).ToString('s'); banda_ghz = $banda; canal = $canal; senal_dbm = $rssi
  enlace_mbps = [math]::Round($c.RxMbps); router_ms = $pr.Mediana; router_peor_ms = $pr.Peor; router_perdida_pct = $pr.Perdida
  internet_ms = $pi0.Mediana; internet_carga_ms = $pingCarga.Mediana; bajada_mbps = $bajada; subida_mbps = $subida; dns_ms = $dnsMs; servidor = $servidor
}
if ($Guardar) { $m | ConvertTo-Json | Out-File -FilePath $Guardar -Encoding utf8; ''; "Medicion guardada en $Guardar" }
if ($Comparar) {
  ''
  '=== ANTES Y AHORA ==='
  if (-not $antes) { "No existe o esta vacio: $Comparar"; exit 1 }
  $filas = [ordered]@{
    'Banda (GHz)' = 'banda_ghz'; 'Senal (dBm)' = 'senal_dbm'; 'Enlace con router (Mbps)' = 'enlace_mbps'; 'Router (ms)' = 'router_ms'
    'Router, peor caso (ms)' = 'router_peor_ms'; 'Internet (ms)' = 'internet_ms'; 'Internet con descarga (ms)' = 'internet_carga_ms'
    'Bajada (Mbps)' = 'bajada_mbps'; 'Subida (Mbps)' = 'subida_mbps'; 'DNS (ms)' = 'dns_ms'
  }
  $filas.GetEnumerator() | ForEach-Object { [pscustomobject]@{ Medida = $_.Key; Antes = $antes.($_.Value); Ahora = $m[$_.Value] } } | Format-Table -AutoSize | Out-String -Width 120
  'Diferencias de velocidad menores al 15 % son variacion normal, no mejora.'
  if ($servidor -and $antes.servidor -and $servidor -ne $antes.servidor) { "AVISO: antes se midio con $($antes.servidor) y ahora con $servidor. La bajada no es del todo comparable." }
}
