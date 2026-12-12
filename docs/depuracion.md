# Bitácora de depuración

## Entorno

- Ejecuciones: 12-12-2026.
- AVD: `Pixel_7`, Android 17 / API 37.
- App: APK de prueba tipo release, paquete `com.eva1.todolist`; las verificaciones posteriores se ejecutaron con el código de `2c26d9d`.
- Maestro CLI: `2.13.0`; Java: 17.0.21.
- API de prueba: `http://localhost:3001/health` respondió `{"status":"ok"}`. PostgreSQL de prueba aislado (`tasks_test`, puerto 5434, volumen `eva1_test_pgdata`). `run-flow.ps1` ejecuta `server/reset-test-db.ps1` antes de cada flujo, salvo `-SkipDbReset`.
- Las salidas originales de Maestro estaban en `mobile/.maestro/artifacts/` (ignorado por Git). Se copiaron a `docs/evidencia/depuracion/`; los valores de la prueba de login se redactaron. No se incluyen tokens ni datos personales.

## Incidente 1 — la lista local desaparecía al reabrir sin red

**Reproducción registrada antes de la corrección:** ejecutar `04-offline-sincronizacion.yaml`: registrar un usuario de prueba, activar modo avión, crear y editar una tarea, cerrar y reabrir la app. El registro del 12-12-2026 a las 19:40 falla justo después del relanzamiento, al comprobar que la tarea seguía visible.

- **Esperado:** SQLite conserva la tarea y la muestra tras reabrir; queda `Pendiente de subir` hasta recuperar la conexión.
- **Obtenido:** Maestro no encuentra la tarea después de `stopApp` / `launchApp` (`offline-antes.txt`). El runner guardó además captura y `adb logcat`.
- **Diagnóstico:** si `GET /auth/me` fallaba por estar offline, el código anterior de `AuthContext` solo comprobaba que existiera un access token y cambiaba `status` a `signedIn`; no restauraba `user`. `SyncListener` requiere usuario y `useTasks` deja deshabilitada la consulta local si no hay `user.id`. Los registros filtrados no muestran `FATAL EXCEPTION` ni una excepción de `ReactNativeJS`; la falla era de restauración del estado de autenticación, no un cierre nativo.
- **Corrección:** `authStorage` guarda también el id del usuario; `AuthContext` restaura un usuario offline solo si conserva token e id. La lista local vuelve a tener el `userId` requerido. Cambios en `mobile/src/services/authStorage.ts` y `mobile/src/context/AuthContext.tsx`.
- **Commit de la corrección:** `2e2f3f7` (`fix(mobile): restaura sesión offline y gestiona errores de sincronización`).
- **Verificación posterior:** el flujo 04 pasó en el AVD, incluida la reapertura offline, la persistencia de la tarea y la limpieza de `Pendiente de subir` al restaurar la red (95.76 s).
- **Evidencia:** [fallo Maestro](evidencia/depuracion/offline-antes.txt), [captura antes](evidencia/depuracion/offline-antes.png), [ejecución corregida](evidencia/depuracion/offline-despues.txt), [captura después](evidencia/depuracion/offline-despues.png).

## Incidente 2 — Maestro no encontraba el botón de inicio de sesión

**Reproducción registrada antes de la corrección:** ejecutar `smoke.yaml` con el teclado oculto y credenciales incorrectas. El registro del 12-12-2026 a las 18:50 falla al pulsar `id: auth-submit-login`, antes de validar el mensaje de credenciales.

- **Esperado:** el flujo puede pulsar el botón visible **Iniciar sesión** y comprobar el rechazo de las credenciales.
- **Obtenido:** `Element not found: Id matching regex: auth-submit-login`. La jerarquía capturada muestra un `android.widget.Button` con el texto `Iniciar sesión` y el identificador genérico `button`, pero no `auth-submit-login` ([extracto de jerarquía](evidencia/depuracion/login-antes-hierarchy.txt)).
- **Diagnóstico:** `AuthScreen` no exponía un `testID` para el botón; el texto visible no satisface el selector por id del flujo.
- **Corrección:** se añadió al botón de `mobile/src/components/AuthScreen.tsx` el `testID` `auth-submit-login` (y `auth-submit-register` para registro). El flujo Maestro usa ese id.
- **Commit que contiene la corrección:** `2c26d9d` (`test(e2e): completa fase 2 con flujos Maestro`).
- **Verificación posterior:** una ejecución fresca de `smoke.yaml` encontró el id, pulsó el botón y pasó la aserción `Credenciales inválidas` (34.07 s).
- **Evidencia:** [fallo Maestro](evidencia/depuracion/login-antes.txt), [captura antes](evidencia/depuracion/login-antes.png), [jerarquía antes](evidencia/depuracion/login-antes-hierarchy.txt), [ejecución corregida](evidencia/depuracion/login-despues.txt), [captura después](evidencia/depuracion/login-despues.png).

## Técnicas usadas y límites

- Maestro 2.13.0 ejecutó los flujos y guardó salida, captura y jerarquía ante fallos. `adb logcat` se filtró para descartar excepciones JavaScript/nativas en el caso offline.
- `setAirplaneMode` se usó en el flujo offline. También se reejecutó `03-permisos-ubicacion-foto.yaml`: `setPermissions` y `setLocation` completaron; [log](evidencia/depuracion/permisos-despues.txt) y [captura](evidencia/depuracion/permisos-despues.png).
- Metro / React Native DevTools no se usaron: ninguno de los dos fallos produjo una traza JavaScript que hubiera que inspeccionar. La cámara real y el teléfono físico siguen siendo verificaciones manuales pendientes.
- La evidencia pre-corrección no registra hash del APK. Se conservan los logs y sus horas originales; las correcciones se identifican por commit. Las pruebas posteriores se hicieron sobre el APK release instalado en el mismo AVD.

## Commits e historial

- `2e2f3f7`: restauración de la sesión offline y manejo de errores de sincronización.
- `2c26d9d`: incorpora el `testID` del botón como parte del cierre de los flujos Maestro.

Las correcciones ya estaban en el historial al iniciar esta fase; no se reescribieron commits. `2c26d9d` también agrupa otros cambios de la Fase 2, por lo que el criterio de separar cada corrección en commits independientes queda pendiente. Esta bitácora y sus evidencias se mantienen aparte de los commits de corrección. La Fase 4 (reporte completo, suite automática y verificaciones manuales) no se ejecutó aquí.
