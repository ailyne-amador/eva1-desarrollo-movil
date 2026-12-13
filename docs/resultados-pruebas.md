# Resultados de pruebas — Fase 4

## Entorno

- Fecha de ejecución: 2026-12-12.
- Commit fijado para el reporte: `834745b` (`test(e2e): exporta JUnit y capturas de éxito`).
- APK: build de prueba tipo release, paquete `com.eva1.todolist`; SHA-256 `033D8DBC3752E768DADA909562106413949129A9CCB9C369F27684ABE68B235F`.
- AVD: `Pixel_7`, Android 17 / API 37. Maestro CLI `2.13.0`.
- Node.js `v26.15.0`, npm `11.21.3`.
- Backend de prueba: `server/.env.test`, API en `http://localhost:3001` (`/health` respondió `{"status":"ok"}`), PostgreSQL de prueba `tasks_test` en el puerto 5434, volumen `eva1_test_pgdata` (contenedor saludable). `AUTH_RATE_LIMIT_MAX=100`; el access token dura 5 segundos para el escenario 6. El APK apunta a `http://10.0.2.2:3001`.
- No se reconstruyó el APK: durante esta fase solo cambió el runner Maestro para exportar JUnit y capturas; no cambió el código ni la configuración nativa de la app.

## Resumen

| Grupo | Pasaron | Fallaron |
|---|---:|---:|
| Escenarios completos Maestro | 14/14 (7 escenarios × 2 ejecuciones) | 0 |
| Invocaciones/etapas JUnit Maestro | 20/20 | 0 |
| Checks automáticos | 5/5 | 0 |

No se observó inestabilidad entre las dos ejecuciones de ningún escenario. Maestro generó 20 reportes JUnit; cada uno contiene una prueba pasada y cero fallos. Se guardó una captura de pantalla por invocación.

## Escenarios E2E

Las duraciones son las registradas en los casos JUnit. En el escenario 5 se suman sus tres etapas y no se incluye el tiempo de detener/reiniciar la API. En el escenario 6 se incluye la espera planificada de 7 segundos para expirar el access token.

| Escenario | Resultado | Ejecuciones | Duración (1 / 2) | Evidencia |
|---|---:|---:|---:|---|
| 1. Registro, sesión y aislamiento | Pasó | 2 | 89.87 s / 89.93 s | [JUnit y capturas](evidencia/maestro/01-registro-run-1.xml) · [r1 captura](evidencia/maestro/01-registro-run-1.png) · [r2 JUnit](evidencia/maestro/01-registro-run-2.xml) · [r2 captura](evidencia/maestro/01-registro-run-2.png) |
| 2. CRUD y validaciones | Pasó | 2 | 92.31 s / 93.29 s | [r1 JUnit](evidencia/maestro/02-crud-run-1.xml) · [r1 captura](evidencia/maestro/02-crud-run-1.png) · [r2 JUnit](evidencia/maestro/02-crud-run-2.xml) · [r2 captura](evidencia/maestro/02-crud-run-2.png) |
| 3. Permisos, ubicación y foto | Pasó | 2 | 75.72 s / 75.24 s | [r1 JUnit](evidencia/maestro/03-permisos-run-1.xml) · [r1 captura](evidencia/maestro/03-permisos-run-1.png) · [r2 JUnit](evidencia/maestro/03-permisos-run-2.xml) · [r2 captura](evidencia/maestro/03-permisos-run-2.png) |
| 4. Offline y sincronización | Pasó | 2 | 88.61 s / 88.06 s | [r1 JUnit](evidencia/maestro/04-offline-run-1.xml) · [r1 captura](evidencia/maestro/04-offline-run-1.png) · [r2 JUnit](evidencia/maestro/04-offline-run-2.xml) · [r2 captura](evidencia/maestro/04-offline-run-2.png) |
| 5. API caída, reintento y recuperación | Pasó | 2 | 48.94 s / 50.96 s | [Reportes y capturas de las tres etapas](evidencia/maestro/etapas.md) |
| 6. Refresco de token expirado | Pasó | 2 | 40.21 s / 40.57 s | [Reportes y capturas de preparación y expiración](evidencia/maestro/etapas.md) |
| 7. Teclado y retroceso | Pasó | 2 | 40.04 s / 40.46 s | [r1 JUnit](evidencia/maestro/07-teclado-run-1.xml) · [r1 captura](evidencia/maestro/07-teclado-run-1.png) · [r2 JUnit](evidencia/maestro/07-teclado-run-2.xml) · [r2 captura](evidencia/maestro/07-teclado-run-2.png) |

Los reportes JUnit se generaron con `maestro test --format=JUNIT --output=...` a través de `mobile/.maestro/run-flow.ps1`. El runner conserva el reset aislado de la base, la salida de Maestro y la captura ADB al terminar cada etapa exitosa. Los escenarios 5 y 6 conservaron sesión y datos con `-SkipDbReset` en sus etapas de continuación.

## Checks automáticos

| Área | Comando | Resultado | Salida |
|---|---|---|---|
| Mobile | `npx tsc --noEmit` | Pasó (exit code 0) | [log](evidencia/checks/mobile-tsc.log) |
| Mobile | `npm run lint` | Pasó (exit code 0) | [log](evidencia/checks/mobile-lint.log) |
| Mobile | `npm test` | 13 suites, 69 pruebas pasadas | [log](evidencia/checks/mobile-jest.log) |
| Server | `npm run typecheck` | Pasó (exit code 0) | [log](evidencia/checks/server-typecheck.log) |
| Server | `npm test` | 3 archivos de prueba, 29 pruebas pasadas | [log](evidencia/checks/server-vitest.log) |

## Verificaciones manuales

| Verificación | Estado | Alcance |
|---|---|---|
| Cámara real: tomar foto, miniatura en lista y detalle, eliminarla | Pendiente | Maestro comprobó el control **Tomar foto**; no se verificó la cámara física. |
| Teléfono físico con Expo Go | Pendiente | No se ejecutó esta prueba manual. |

## Fallos e inestabilidad

No hubo fallos ni inestabilidad en las ejecuciones de Fase 4. Los fallos reales de ejecuciones anteriores, sus causas y correcciones están en [`docs/depuracion.md`](depuracion.md); no se contaron como fallos de esta fase.

## Limitaciones

- Un solo AVD (`Pixel_7`, API 37); sin matriz de versiones/tamaños ni iOS.
- Cámara real y teléfono físico pendientes de verificación manual.
- La geocodificación pública puede devolver una ciudad distinta o ninguna; el flujo no valida un nombre de ciudad concreto.
