# Clima actual y pronostico de 3 dias. Sin API key.
# Uso: clima.ps1              -> ubicacion aproximada por IP
#      clima.ps1 "Monterrey"  -> ciudad indicada
# Este archivo es ASCII a proposito: Windows PowerShell 5.1 lee mal UTF-8 sin BOM.
param([string]$Ciudad)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

# Codigos meteorologicos WMO que devuelve Open-Meteo
$estados = @{
    0 = 'Despejado'; 1 = 'Mayormente despejado'; 2 = 'Parcialmente nublado'; 3 = 'Nublado'
    45 = 'Niebla'; 48 = 'Niebla con escarcha'
    51 = 'Llovizna ligera'; 53 = 'Llovizna'; 55 = 'Llovizna intensa'
    56 = 'Llovizna helada'; 57 = 'Llovizna helada intensa'
    61 = 'Lluvia ligera'; 63 = 'Lluvia'; 65 = 'Lluvia fuerte'
    66 = 'Lluvia helada'; 67 = 'Lluvia helada fuerte'
    71 = 'Nevada ligera'; 73 = 'Nevada'; 75 = 'Nevada fuerte'; 77 = 'Granos de nieve'
    80 = 'Chubascos ligeros'; 81 = 'Chubascos'; 82 = 'Chubascos fuertes'
    85 = 'Chubascos de nieve'; 86 = 'Chubascos de nieve fuertes'
    95 = 'Tormenta'; 96 = 'Tormenta con granizo'; 99 = 'Tormenta con granizo fuerte'
}

try {
    if ($Ciudad) {
        $q = [uri]::EscapeDataString($Ciudad)
        $geo = Invoke-RestMethod -TimeoutSec 15 -Uri "https://geocoding-api.open-meteo.com/v1/search?name=$q&count=1&language=es"
        if (-not $geo.results) { throw "No se encontro la ciudad '$Ciudad'." }
        $r = $geo.results[0]
        $lat = $r.latitude; $lon = $r.longitude
        $lugar = @($r.name, $r.admin1, $r.country) | Where-Object { $_ }
    } else {
        $ip = Invoke-RestMethod -TimeoutSec 15 -Uri 'https://ipwho.is/'
        if (-not $ip.success) { throw "No se pudo detectar la ubicacion: $($ip.message). Indica una ciudad." }
        $lat = $ip.latitude; $lon = $ip.longitude
        $lugar = @($ip.city, $ip.region, $ip.country) | Where-Object { $_ }
    }

    # Los decimales deben ir con punto aunque Windows use coma
    $inv = [Globalization.CultureInfo]::InvariantCulture
    $url = 'https://api.open-meteo.com/v1/forecast' +
        "?latitude=$($lat.ToString($inv))&longitude=$($lon.ToString($inv))" +
        '&current=temperature_2m,apparent_temperature,relative_humidity_2m,precipitation,weather_code,wind_speed_10m' +
        '&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max' +
        '&timezone=auto&forecast_days=3'
    $w = Invoke-RestMethod -TimeoutSec 15 -Uri $url
} catch {
    Write-Output "ERROR: $($_.Exception.Message)"
    exit 1
}

$c = $w.current
$origen = if ($Ciudad) { '' } else { ' (ubicacion aproximada por IP)' }

"Lugar: $($lugar -join ', ')$origen"
"Hora local de la medicion: $($c.time -replace 'T', ' ')"
"Estado: $($estados[[int]$c.weather_code])"
"Temperatura: $($c.temperature_2m) C (sensacion $($c.apparent_temperature) C)"
"Humedad: $($c.relative_humidity_2m) %"
"Viento: $($c.wind_speed_10m) km/h"
"Precipitacion: $($c.precipitation) mm"
''
'Pronostico:'
$d = $w.daily
for ($i = 0; $i -lt $d.time.Count; $i++) {
    "  $($d.time[$i]): $($estados[[int]$d.weather_code[$i]]), min $($d.temperature_2m_min[$i]) C, max $($d.temperature_2m_max[$i]) C, prob. de lluvia $($d.precipitation_probability_max[$i]) %"
}
