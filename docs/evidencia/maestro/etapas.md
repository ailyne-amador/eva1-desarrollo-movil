# Evidencia de escenarios por etapas

Los tiempos son los atributos `time` de los casos JUnit. La duración del escenario 5 suma las tres ejecuciones Maestro y excluye la parada/reanudación manual de la API. La duración del escenario 6 suma los casos JUnit y la espera de 7 segundos.

## Escenario 5: API caída, reintento y recuperación

| Ejecución | Preparar | API caída y reintento | Recuperar API |
|---|---|---|---|
| 1 | [JUnit, 27.74 s](05-api-preparar-run-1.xml) · [captura](05-api-preparar-run-1.png) | [JUnit, 14.89 s](05-api-caida-run-1.xml) · [captura](05-api-caida-run-1.png) | [JUnit, 6.31 s](05-api-recuperar-run-1.xml) · [captura](05-api-recuperar-run-1.png) |
| 2 | [JUnit, 28.81 s](05-api-preparar-run-2.xml) · [captura](05-api-preparar-run-2.png) | [JUnit, 15.69 s](05-api-caida-run-2.xml) · [captura](05-api-caida-run-2.png) | [JUnit, 6.46 s](05-api-recuperar-run-2.xml) · [captura](05-api-recuperar-run-2.png) |

## Escenario 6: refresco de token expirado

| Ejecución | Preparar sesión | Esperar expiración y verificar refresco |
|---|---|---|
| 1 | [JUnit, 26.91 s](06-token-preparar-run-1.xml) · [captura](06-token-preparar-run-1.png) | [JUnit, 6.30 s](06-token-expirado-run-1.xml) · [captura](06-token-expirado-run-1.png) · espera adicional de 7 s |
| 2 | [JUnit, 27.39 s](06-token-preparar-run-2.xml) · [captura](06-token-preparar-run-2.png) | [JUnit, 6.18 s](06-token-expirado-run-2.xml) · [captura](06-token-expirado-run-2.png) · espera adicional de 7 s |
