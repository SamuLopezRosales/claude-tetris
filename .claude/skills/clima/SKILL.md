---
name: clima
description: Consulta el clima actual y el pronóstico de 3 días de la ubicación del usuario o de una ciudad concreta. Úsala cuando pregunten por el clima, el tiempo, la temperatura, si va a llover o el pronóstico.
argument-hint: "[ciudad]"
---

# Clima local

Obtén los datos con el script `clima.ps1` de esta skill. No inventes ni estimes datos del clima.

## Ejecución

Ciudad pedida como argumento: `$ARGUMENTS`

Sin ciudad (detecta la ubicación por IP):

```powershell
& "${CLAUDE_SKILL_DIR}/clima.ps1"
```

Con ciudad (del argumento o mencionada en la conversación):

```powershell
& "${CLAUDE_SKILL_DIR}/clima.ps1" "Monterrey"
```

Pasa solo el nombre de la ciudad, sin estado ni país: el buscador no reconoce "Monterrey, México".

## Respuesta

- Responde en español, breve: lugar, estado actual, temperatura y sensación, y el pronóstico.
- Añade un consejo práctico solo si los datos lo justifican (lluvia probable, calor o frío extremos).
- Si la ubicación salió por IP, dilo y ofrece consultar otra ciudad: una VPN o el proveedor de internet pueden situarla mal.
- Si el lugar devuelto no es el que pidió el usuario (hay ciudades homónimas), acláralo.
- Si el script devuelve `ERROR:`, muestra el motivo. No sustituyas los datos por suposiciones.

## Fuentes

- Clima y búsqueda de ciudades: [Open-Meteo](https://open-meteo.com/) (sin API key).
- Ubicación por IP: [ipwho.is](https://ipwho.is/). Solo se usa cuando no se indica ciudad, y recibe la IP pública del equipo.
