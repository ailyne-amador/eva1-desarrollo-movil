# To-Do List móvil — Evaluación Sumativa

**Asignatura:** Desarrollo Móvil  
**Estudiante:** Ailyne Amador

Aplicación móvil para crear, listar, consultar, editar y eliminar tareas. La app está desarrollada con Expo y React Native; una API REST en Express guarda los datos en PostgreSQL. Además del CRUD base, incluye autenticación de usuarios, fotos adjuntas, ubicación GPS, almacenamiento local SQLite y sincronización offline.

## Entrega actual: pruebas y evidencia

Esta entrega prioriza la validación reproducible de la app instalada en Android. El README conserva a continuación la documentación funcional y de instalación original; el runbook nativo completo está en [Android nativo de prueba y Maestro (Windows)](#android-nativo-de-prueba-y-maestro-windows).

| Grupo | Resultado de la ejecución final |
|---|---|
| Maestro E2E | 7 escenarios, 2 ejecuciones por escenario: 14/14 pasaron; 20 reportes JUnit por etapas, sin fallos. |
| Mobile | TypeScript y lint pasaron; Jest/RNTL: 13 suites y 69 pruebas. |
| Server | Typecheck pasó; Vitest: 3 archivos y 29 pruebas. |

- Reporte con entorno, commit, AVD, duraciones, tabla de escenarios, salidas automáticas y verificaciones manuales: [docs/resultados-pruebas.md](docs/resultados-pruebas.md).
- Bitácora de errores reales, diagnóstico, correcciones y evidencia anterior/posterior: [docs/depuracion.md](docs/depuracion.md).
- Los reportes JUnit y capturas por ejecución están en `docs/evidencia/maestro/`; las etapas 5 y 6 se indexan en [etapas.md](docs/evidencia/maestro/etapas.md). Las salidas de TypeScript, lint, Jest y Vitest están en `docs/evidencia/checks/` y enlazadas desde el reporte.
- Entorno E2E de referencia: APK release de prueba `com.eva1.todolist`, AVD `Pixel_7` (Android 17/API 37), Maestro `2.13.0`, backend de prueba aislado en el puerto `3001` y PostgreSQL `tasks_test` en `5434`.
- La cámara real y la prueba en teléfono físico con Expo Go siguen pendientes; se identifican explícitamente así en el reporte.

Para repetir los checks automáticos, ejecuta desde `mobile/` `npx tsc --noEmit`, `npm run lint` y `npm test`; desde `server/`, `npm run typecheck` y `npm test`. Para E2E, usa el runbook nativo enlazado arriba: el runner resetea la base aislada por defecto, y `-SkipDbReset` se reserva para continuar las etapas 5 y 6.

### Repetir los siete escenarios E2E en Windows

Prepara primero el backend aislado, el AVD `Pixel_7` y el APK release de prueba con el runbook nativo de abajo. Ejecuta las órdenes desde la raíz; cada llamada resetea la base de prueba y genera identidad nueva, salvo cuando se indica `-SkipDbReset`. Para reproducir la medición, ejecuta cada escenario dos veces y usa nombres distintos en `-JUnitReportPath` y `-ScreenshotPath`.

Escenarios independientes y de una sola etapa:

```powershell
.\mobile\.maestro\run-flow.ps1 '01-registro-sesion.yaml'
.\mobile\.maestro\run-flow.ps1 '02-crud-validaciones.yaml'
.\mobile\.maestro\run-flow.ps1 '03-permisos-ubicacion-foto.yaml'
.\mobile\.maestro\run-flow.ps1 '04-offline-sincronizacion.yaml'
.\mobile\.maestro\run-flow.ps1 '07-teclado-retroceso.yaml'
```

Escenario 5, API caída y recuperación: la primera etapa deja sesión y datos listos; detén y vuelve a arrancar la API de prueba manualmente entre etapas. No resetees la base en las dos continuaciones:

```powershell
.\mobile\.maestro\run-flow.ps1 '05-api-caida-preparar.yaml'
# Detén la API de prueba.
.\mobile\.maestro\run-flow.ps1 '05-api-caida.yaml' -SkipDbReset
# Reinicia la API de prueba.
.\mobile\.maestro\run-flow.ps1 '05-api-recuperar.yaml' -SkipDbReset
```

Escenario 6, refresco de token: el access token del entorno de prueba dura 5 segundos; espera 7 segundos antes de continuar y conserva la sesión:

```powershell
.\mobile\.maestro\run-flow.ps1 '06-token-refresco-preparar.yaml'
Start-Sleep -Seconds 7
.\mobile\.maestro\run-flow.ps1 '06-token-refresco-expirado.yaml' -SkipDbReset
```

Añade `-JUnitReportPath 'docs/evidencia/maestro/<escenario>-<ejecución>.xml'` y `-ScreenshotPath 'docs/evidencia/maestro/<escenario>-<ejecución>.png'` a cada llamada para guardar el reporte JUnit de Maestro y una captura ADB del resultado exitoso. El formato y el comportamiento del runner se describen en la sección **Reportes JUnit y capturas de éxito** del runbook.

## Resumen ejecutivo

Este proyecto entrega una aplicación de lista de tareas con las siguientes capacidades:

- **CRUD completo** de tareas con validación de formularios.
- **Autenticación segura** con registro/login, Argon2id, JWT access/refresh tokens y rotación de refresh tokens.
- **Fotos adjuntas** a cada tarea, guardadas localmente y sincronizadas con el servidor.
- **Ubicación GPS** opcional que resuelve la ciudad mediante BigDataCloud.
- **Modo offline** que persiste tareas en `expo-sqlite` y las sincroniza al recuperar la conexión.
- **Pruebas automatizadas** en cliente (`jest-expo` + RNTL) y servidor (`vitest` + Supertest).

## Tecnologías

| Área | Tecnología | Uso |
|---|---|---|
| App móvil | Expo SDK 57, React Native 0.86.3, React 19 y TypeScript estricto | Desarrollo de la interfaz para Android y web. |
| Navegación | Expo Router | Define las pantallas mediante archivos dentro de `mobile/app/`. |
| Componentes visuales | React Native Paper 5 | Campos, botones, diálogos, indicadores y tema de la interfaz. |
| Formularios | React Hook Form, Zod y `@hookform/resolvers` | Gestiona el formulario y valida título y descripción. |
| Datos locales | `expo-sqlite` | Guarda tareas, fotos y estado de sincronización en el teléfono. |
| Sincronización | TanStack Query 5 + cola manual | Lee/escribe primero en SQLite; sincroniza con la API cuando hay red. |
| Conexión | `@react-native-community/netinfo` | Dispara la sincronización al volver la red. |
| API | Node.js, Express 5 y TypeScript | Expone autenticación, CRUD y gestión de fotos. |
| Acceso a datos | Prisma 7 con `@prisma/adapter-pg` | Consulta PostgreSQL y aplica migraciones versionadas. |
| Base de datos | PostgreSQL 16 en Docker Compose | Persiste usuarios, refresh tokens y tareas en un volumen nombrado. |
| Autenticación | Argon2id + JWT | Hash de contraseñas en servidor; access token (15 min) y refresh token rotatorio (7 d). |
| Fotos | `expo-image-picker` + `expo-file-system` + `multer` | Toma fotos, las guarda localmente y las sincroniza con el servidor. |
| Ubicación | `expo-location` + BigDataCloud | Obtiene coordenadas y resuelve la ciudad sin clave de API. |
| Pruebas | `jest-expo` + RNTL en `mobile/`; `vitest` + Supertest en `server/` | Verifican componentes, hooks, servicios y endpoints. |
| Calidad | ESLint y Prettier | Revisa y mantiene el formato del código. |
| Control de versiones | Git | Registra los cambios del proyecto. |

Las versiones completas y los rangos de dependencias están en `mobile/package.json`, `mobile/package-lock.json`, `server/package.json` y `server/package-lock.json`.

## Requisitos previos

Versiones del entorno usadas durante el desarrollo; son una referencia reproducible, no una declaración de versiones mínimas:

| Herramienta | Versión usada |
|---|---:|
| Node.js | 24.20.0 |
| npm | 11.19.0 |
| Git | 2.53.0 |
| Docker Engine | 29.7.2 |
| Docker Compose | 5.5.1 |
| Expo Go | Versión compatible con Expo SDK 57 |

También se necesita un teléfono con Expo Go o un emulador Android. El computador y el teléfono deben estar en la misma red Wi-Fi cuando se pruebe por LAN. Para usar la versión web no hace falta Expo Go.

## Instalación y ejecución

Los siguientes pasos parten de una copia limpia del repositorio. No existe un paquete npm en la raíz: instala las dependencias por separado en `server/` y `mobile/`.

### 1. Obtener el proyecto y crear los archivos de entorno

Clona el repositorio o descomprime su ZIP y abre una terminal en la carpeta raíz, donde está `docker-compose.yml`.

En PowerShell, copia los ejemplos:

```powershell
Copy-Item server/.env.example server/.env
Copy-Item mobile/.env.example mobile/.env.local
```

En macOS, Linux o Git Bash, el equivalente es:

```bash
cp server/.env.example server/.env
cp mobile/.env.example mobile/.env.local
```

Los archivos `.env` y `.env.local` son locales y están excluidos de Git. No publiques contraseñas ni los archivos locales; conserva los `.env.example` como plantillas.

### 2. Configurar la URL que usará la app

Edita `mobile/.env.local`. El ejemplo trae una IP local de desarrollo. Usa la dirección según dónde abras la app:

| Destino de la app | Valor de `EXPO_PUBLIC_API_URL` |
|---|---|
| Teléfono físico con Expo Go | `http://<IPv4-del-computador>:3000` |
| Emulador Android | `http://10.0.2.2:3000` |
| Navegador web en el mismo computador | `http://localhost:3000` |

En Windows puedes encontrar la IPv4 con `ipconfig`; el teléfono y el computador deben estar en la misma Wi-Fi. Si el firewall de Windows pregunta, permite el acceso de Node.js en la red privada. `localhost` desde un teléfono apunta al propio teléfono, no al computador.

`EXPO_PUBLIC_API_URL` se incluye en el bundle de la app: solo debe contener la URL pública de la API, nunca credenciales. Si la cambias con Expo en ejecución, detén Metro con `Ctrl+C` y vuelve a iniciar Expo para cargarla.

### 3. Configurar variables de entorno del servidor

Copia `server/.env.example` a `server/.env` y completa al menos:

- `DATABASE_URL`: debe apuntar a la base PostgreSQL de Compose (por defecto `postgresql://eva1:eva1_dev@localhost:5433/tasks?schema=public`).
- `JWT_SECRET`: secreto aleatorio de **al menos 32 caracteres**. La API se niega a arrancar si falta o es corto.
- `JWT_ACCESS_EXPIRES_IN`: duración del access token (por ejemplo `15m`).
- `JWT_REFRESH_EXPIRES_IN`: duración del refresh token (por ejemplo `7d`).

Estos valores son solo para desarrollo local.

### 4. Permisos de la app

Los plugins de Expo solicitan permisos en tiempo de ejecución. En `app.json` ya están configurados los mensajes en español:

- **Cámara** (`expo-image-picker`): necesario para tomar fotos. En web la cámara puede no estar disponible; el teléfono físico es el mejor entorno para probar fotos.
- **Ubicación** (`expo-location`): necesario para añadir la ciudad a una tarea. El permiso solo se pide si el usuario activa **Añadir ubicación**; si se deniega, la tarea se guarda sin ubicación.

Para probar cámara y GPS se recomienda un teléfono físico con Expo Go; el emulador puede no tener cámara real y la ubicación simulada varía según el entorno.

### 5. Levantar PostgreSQL

Desde la raíz del proyecto:

```bash
docker compose up -d
docker compose ps
```

Espera a que el servicio `db` aparezca como `healthy`. La configuración está en `docker-compose.yml`:

- Imagen `postgres:16`.
- Base de datos `tasks`.
- Usuario `eva1` y contraseña de desarrollo `eva1_dev`.
- Puerto del contenedor `5432`, publicado solo en el computador como `127.0.0.1:5433`.
- Volumen nombrado `pgdata`, que conserva los datos al detener o recrear el contenedor.

El servidor usa la misma conexión por defecto en `server/.env.example`:

```text
postgresql://eva1:eva1_dev@localhost:5433/tasks?schema=public
```

Si el puerto local `5433` está ocupado, crea un archivo `.env` en la raíz con, por ejemplo, `POSTGRES_PORT=5434`; luego cambia `5433` por `5434` en `server/.env`. Si cambias el usuario, contraseña o nombre de la base en el `.env` raíz, actualiza también `DATABASE_URL` para que coincida. Estos valores son solo para desarrollo local.

### 6. Instalar y arrancar la API

Abre una terminal en `server/`:

```bash
npm ci
npx prisma generate
npx prisma migrate deploy
npm run dev
```

`npm ci` instala las versiones fijadas por el lockfile. `prisma generate` genera el cliente desde `prisma/schema.prisma`; `migrate deploy` aplica las migraciones pendientes. El proceso `npm run dev` deja la API escuchando en `http://localhost:3000` (puerto predeterminado).

Deja esa terminal abierta. En otra terminal, comprueba el estado del servidor desde el computador:

```text
http://localhost:3000/health
```

La respuesta esperada es `{"status":"ok"}`. La API también puede consultarse con `Invoke-RestMethod http://localhost:3000/health` en PowerShell.

### 7. Instalar y arrancar la app

Abre otra terminal en `mobile/`:

```bash
npm ci
npx expo start
```

Para abrirla en un teléfono, instala Expo Go compatible con SDK 57, escanea el QR que muestra Metro y permite que el teléfono acceda a la red local. Para abrirla en el navegador del computador, usa el script incluido:

```bash
npm run web
```

La app guarda las tareas primero en SQLite y las sincroniza con la API cuando hay red. Para comprobar el CRUD, crea una tarea, confirma que el formulario se vacía y la tarea aparece en la lista; edítala y elimínala. Prueba a desconectar la red, crear una tarea, cerrar la app y volver a abrirla: la tarea debe seguir ahí.

### 8. Detener los procesos

Detén Expo y la API con `Ctrl+C` en sus respectivas terminales. Para detener PostgreSQL sin borrar los datos:

```bash
docker compose stop
```

El volumen `pgdata` se conserva. No uses `docker compose down -v` si quieres mantener la base de datos.

## Android nativo de prueba y Maestro (Windows)

El flujo anterior con Expo Go se conserva. Para probar módulos nativos en una app instalada, usa este flujo paralelo. `mobile/android/` se genera con Expo Prebuild y se regenera; `mobile/.gitignore` ya lo excluye de Git.

**AVD de referencia verificado:** `Pixel_7`, Android 17 (API 37), imagen Google APIs x86_64, sin Play Store. `emulator -accel-check` confirmó que WHPX está disponible.

El build nativo de Expo SDK 57 usa Android SDK Platform 36, Build-Tools 36.0.0 y NDK (Side by side) 27.1.12297006. Instálalos en **Tools → SDK Manager**; el emulador de referencia puede seguir usando API 37.

**Windows/CMake:** si aparece `ninja: error: manifest 'build.ninja' still dirty after 100 tries`, la guía de Reanimated recomienda Ninja 1.12.0 o posterior, long paths de Windows habilitados y una ruta de proyecto físicamente corta. CMake puede canonicalizar un alias como `subst`; si persiste, usa un checkout físico más corto. Consulta la guía oficial al final.

### Backend de prueba aislado

Crea el entorno local y arranca solo la base de prueba desde la raíz:

```powershell
Copy-Item server/.env.test.example server/.env.test
docker compose -f docker-compose.test.yml up -d --wait
```

La base usa el puerto `5434` y el volumen `eva1_test_pgdata`; el backend de desarrollo sigue en `5433` y conserva `pgdata`. La URL `EXPO_PUBLIC_API_URL` del emulador apunta a `http://10.0.2.2:3001`.

Aplica las migraciones una vez, desde `server/`:

```powershell
$env:DOTENV_CONFIG_PATH = (Resolve-Path .env.test).Path
npx prisma migrate deploy
Remove-Item Env:DOTENV_CONFIG_PATH
```

Inicia la API de prueba en otra terminal de `server/`:

```powershell
$env:DOTENV_CONFIG_PATH = (Resolve-Path .env.test).Path
$env:AUTH_RATE_LIMIT_MAX = '100'
npm run dev
```

Comprueba `Invoke-RestMethod http://localhost:3001/health`; debe devolver `status: ok`. Antes de cada flujo, ejecuta desde la raíz `./server/reset-test-db.ps1`. El script solo trunca las tablas actuales de la base `db-test`; actualízalo si agregas modelos persistentes. Para detener la base sin borrar sus datos: `docker compose -f docker-compose.test.yml down`. Para borrar **solo** el volumen de prueba: `docker compose -f docker-compose.test.yml down -v`.

`server/.env.test` contiene credenciales locales de prueba y un access token de 5 segundos; no reutilices esos valores fuera de este entorno ni publiques el archivo.

### Build nativo de prueba

Desde `mobile/`, configura la URL de prueba y genera un Android nuevo antes de compilar:

```powershell
$env:APP_VARIANT = 'test'
$env:EXPO_PUBLIC_API_URL = 'http://10.0.2.2:3001'
$env:ORG_GRADLE_PROJECT_reactNativeArchitectures = 'x86_64'
npx expo prebuild --clean --platform android
npx expo run:android --variant release
Remove-Item Env:APP_VARIANT
Remove-Item Env:EXPO_PUBLIC_API_URL
Remove-Item Env:ORG_GRADLE_PROJECT_reactNativeArchitectures
```

El paquete de prueba es `com.eva1.todolist`. El APK local solo incluye x86_64 para este AVD; no es universal ni de distribución. `EXPO_PUBLIC_API_URL` se incorpora al bundle: si cambia, vuelve a compilar. El plugin `expo-build-properties` activa `usesCleartextTraffic` solo cuando `APP_VARIANT=test`. Antes de cualquier build de producción, elimina esa variable y regenera con `npx expo prebuild --clean --platform android`; no uses el directorio nativo generado para la prueba.

### Maestro en Windows

Maestro CLI `2.13.0` requiere Java 17+ y Android SDK Platform Tools. En PowerShell:
Al extraer el ZIP en `%LOCALAPPDATA%\Maestro`, el ejecutable queda en `%LOCALAPPDATA%\Maestro\maestro\bin`; esa carpeta y `platform-tools` deben estar en el `Path` de usuario.

```powershell
$maestroRoot = Join-Path $env:LOCALAPPDATA 'Maestro'
$zip = Join-Path $env:TEMP 'maestro-2.13.0.zip'
New-Item -ItemType Directory -Force $maestroRoot | Out-Null
Invoke-WebRequest -Uri 'https://github.com/mobile-dev-inc/Maestro/releases/download/cli-2.13.0/maestro.zip' -OutFile $zip
$expected = 'ccc536679ed35e3a84b7e9e5c364f2371204c291fb331fec8c00e3e496dda5ff'
if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant() -ne $expected) { throw 'Maestro checksum mismatch' }
Expand-Archive -LiteralPath $zip -DestinationPath $maestroRoot -Force
$javaExe = (Get-Command java.exe).Source
$env:JAVA_HOME = Split-Path (Split-Path $javaExe -Parent) -Parent
$env:ANDROID_HOME = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
$bin = Join-Path $maestroRoot 'maestro\bin'
$sdkTools = Join-Path $env:ANDROID_HOME 'platform-tools'
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$paths = @($userPath -split ';' | Where-Object { $_ })
foreach ($item in @($bin, $sdkTools)) { if ($paths -notcontains $item) { $paths += $item } }
[Environment]::SetEnvironmentVariable('JAVA_HOME', $env:JAVA_HOME, 'User')
[Environment]::SetEnvironmentVariable('ANDROID_HOME', $env:ANDROID_HOME, 'User')
[Environment]::SetEnvironmentVariable('Path', ($paths -join ';'), 'User')
[Environment]::SetEnvironmentVariable('MAESTRO_CLI_NO_ANALYTICS', '1', 'User')
[Environment]::SetEnvironmentVariable('MAESTRO_CLI_ANALYSIS_NOTIFICATION_DISABLED', 'true', 'User')
```

Cierra y vuelve a abrir la terminal o VS Code; `maestro --version` debe mostrar `2.13.0`. La guía oficial para Windows está enlazada abajo.

Con el AVD abierto y el build instalado, ejecuta los flujos desde la raíz con el runner. Resetea la base de prueba antes de cada escenario, guarda la salida de Maestro en `mobile/.maestro/artifacts/` y, si un flujo falla, captura la pantalla del emulador y los últimos 2.000 registros de `adb logcat`. Si PowerShell bloquea el script local, usa `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` solo en esa terminal; no cambies la política persistente.

```powershell
.\mobile\.maestro\run-flow.ps1 'smoke.yaml'
.\mobile\.maestro\run-flow.ps1 '01-registro-sesion.yaml'
.\mobile\.maestro\run-flow.ps1 '02-crud-validaciones.yaml'
.\mobile\.maestro\run-flow.ps1 '03-permisos-ubicacion-foto.yaml'
.\mobile\.maestro\run-flow.ps1 '04-offline-sincronizacion.yaml'
.\mobile\.maestro\run-flow.ps1 '07-teclado-retroceso.yaml'
```

Cada escenario genera un correo único y limpia el estado local al iniciar. El flujo de permisos fija coordenadas y no afirma una ciudad concreta: BigDataCloud puede devolver una ciudad o ninguna. La app solo ofrece **Tomar foto**, no adjuntar desde galería; el flujo prueba la denegación del permiso de ubicación y la cámara real se verifica manualmente.

La caída de API usa tres etapas para detener el servidor entre ellas. Ejecuta la preparación, detén la API con `Ctrl+C` en su terminal, ejecuta el flujo con la API caída, reinicia la API con el mismo entorno y ejecuta la recuperación. Las dos etapas posteriores conservan la base y la sesión:

```powershell
.\mobile\.maestro\run-flow.ps1 '05-api-caida-preparar.yaml'
# Detén la API de prueba en su terminal.
.\mobile\.maestro\run-flow.ps1 '05-api-caida.yaml' -SkipDbReset
# Reinicia la API de prueba.
.\mobile\.maestro\run-flow.ps1 '05-api-recuperar.yaml' -SkipDbReset
```

El refresco de token se divide para esperar de forma reproducible a que expire el access token de 5 segundos del entorno de prueba:

```powershell
.\mobile\.maestro\run-flow.ps1 '06-token-refresco-preparar.yaml'
Start-Sleep -Seconds 7
.\mobile\.maestro\run-flow.ps1 '06-token-refresco-expirado.yaml' -SkipDbReset
```

No ejecutes `run-flow.ps1` con `-SkipDbReset` en el primer paso de un escenario: se usa solo para continuar las etapas 5 y 6 sin borrar la sesión o los datos que ese escenario necesita.

### Reportes JUnit y capturas de éxito

`run-flow.ps1` permite añadir evidencia de una ejecución con dos parámetros opcionales:

- `-JUnitReportPath <ruta.xml>` genera el reporte JUnit propio de Maestro (`--format=JUNIT --output=...`).
- `-ScreenshotPath <ruta.png>` captura con `adb` la pantalla al terminar correctamente el flujo.

Ejemplo desde la raíz del repositorio:

```powershell
.\mobile\.maestro\run-flow.ps1 '01-registro-sesion.yaml' `
  -JUnitReportPath 'docs/evidencia/maestro/01-registro-local.xml' `
  -ScreenshotPath 'docs/evidencia/maestro/01-registro-local.png'
```

Usa nombres distintos por escenario y ejecución para no sobrescribir evidencia anterior. Si el flujo falla, el runner conserva la salida de Maestro y captura pantalla más los últimos 2.000 registros de `adb logcat` en `mobile/.maestro/artifacts/`. Los resultados de la entrega actual ya están archivados en `docs/evidencia/` y listados en [docs/resultados-pruebas.md](docs/resultados-pruebas.md).

Referencias oficiales: [Expo CLI y Prebuild](https://docs.expo.dev/more/expo-cli/), [Expo Build Properties SDK 57](https://docs.expo.dev/versions/v57.0.0/sdk/build-properties/), [guía de Reanimated para CMake en Windows](https://docs.swmansion.com/react-native-reanimated/docs/guides/building-on-windows), [long paths de Windows](https://learn.microsoft.com/en-us/windows/win32/fileio/maximum-file-path-limitation?tabs=registry#enable-long-paths-in-windows-10-version-1607-and-later), [instalación de Maestro en Windows](https://docs.maestro.dev/maestro-cli/how-to-install-maestro-cli) y [Maestro para Android](https://docs.maestro.dev/get-started/supported-platform/android).

## Estructura del proyecto

```text
.
├── docker-compose.yml               # PostgreSQL y volumen pgdata
├── README.md                         # Instrucciones de instalación y uso
├── docs/
│   └── images/                       # Capturas de la aplicación
├── mobile/                           # App Expo + React Native
│   ├── app/
│   │   ├── _layout.tsx               # Providers, navegación y listener de sync
│   │   ├── login.tsx                 # Inicio de sesión
│   │   ├── register.tsx              # Registro
│   │   ├── index.tsx                 # Lista de tareas
│   │   └── task/
│   │       ├── new.tsx               # Alta de tarea
│   │       └── view/[id].tsx         # Detalle y edición en línea
│   ├── src/
│   │   ├── components/               # TaskForm, TaskItem, TaskPhoto, AuthScreen...
│   │   ├── context/AuthContext.tsx   # Estado de sesión
│   │   ├── db/                       # SQLite local y repositorio de tareas
│   │   ├── hooks/useTasks.tsx        # Consultas y mutaciones local-first
│   │   ├── schemas/                  # Validación con Zod
│   │   ├── services/                 # API, sync, cámara, ubicación, fotos, uuid
│   │   ├── __mocks__/                # Mocks de librerías de Expo para tests
│   │   ├── theme.ts                  # Colores y tema de Paper
│   │   └── types/Task.ts             # Tipo de tarea de la app
│   ├── app.json                       # Configuración Expo y permisos
│   ├── .env.example                   # Plantilla de URL de la API
│   ├── package.json
│   └── package-lock.json
└── server/                            # API Express + Prisma
    ├── src/
    │   ├── index.ts                   # Arranque del servidor
    │   ├── app.ts                     # App Express sin listen (tests)
    │   ├── routes/                    # auth.ts, tasks.ts
    │   ├── controllers/               # authController.ts, tasksController.ts
    │   ├── schemas/                   # Validación Zod
    │   ├── services/                  # Password, tokens, fotos
    │   ├── middleware/requireAuth.ts  # Bearer token
    │   ├── db/prisma.ts               # Cliente Prisma con adapter pg
    │   └── generated/prisma/          # Cliente Prisma generado
    ├── prisma/
    │   ├── schema.prisma              # Modelos User, RefreshToken, Task
    │   └── migrations/                # Historial SQL versionado
    ├── prisma.config.ts               # Configuración de Prisma 7
    ├── .env.example                   # Plantillas de entorno
    ├── package.json
    └── package-lock.json
```

Los archivos `server/.env` y `mobile/.env.local` se crean localmente a partir de sus ejemplos y no se versionan.

## Decisiones de diseño

### Local-first y sincronización

- La app escribe siempre primero en SQLite local y muestra el cambio inmediatamente.
- Cada tarea local tiene un UUID (`clientId`) que el servidor usa para evitar duplicados en sincronización.
- Los estados `syncStatus` (`synced`, `pending_create`, `pending_update`, `pending_delete`) y `photoStatus` (`synced`, `pending_upload`, `pending_delete`) permiten reanudar la sincronización tras un cierre o fallo de red.
- La cola de sincronización sube cambios de tareas primero y fotos después, porque una foto necesita el `serverId` de la tarea.
- Al bajar, si la tarea local tiene cambios pendientes gana lo local; si está sincronizada, gana el servidor.

### Autenticación

- Argon2id hashea contraseñas en servidor; nunca viajan ni se almacenan en texto plano.
- Access token corto (15 min) y refresh token rotatorio (7 d) reducen la ventana de riesgo si un token se expone.
- El cliente intenta renovar el access token automáticamente ante un `401`; si falla, cierra sesión.

### Fotos y ubicación

- Las fotos se copian a un directorio persistente del teléfono con `expo-file-system`; esto evita perder la imagen si el URI temporal desaparece.
- La ubicación solo se pide si el usuario activa el switch; si el permiso es denegado o el GPS falla, la tarea se guarda sin ciudad.
- BigDataCloud resuelve la ciudad sin necesidad de clave de API.

### Seguridad y limitaciones de desarrollo

- CORS está abierto para desarrollo local; no es una configuración de producción.
- Tokens en web viven en `localStorage`; en nativos usan `expo-secure-store`.
- `express-rate-limit` usa memoria; no escala a múltiples réplicas.
- El primer login requiere conexión; después, la sesión guardada funciona offline mientras los tokens sean válidos.

## Componentes y flujo de datos

| Archivo o componente | Responsabilidad |
|---|---|
| `mobile/app/index.tsx` | Consulta y muestra tareas desde SQLite, estados de carga/error, estado vacío, indicadores de sync, acceso a crear y abrir detalle, confirmación de eliminación y *pull to refresh*. |
| `mobile/app/task/new.tsx` | Presenta el formulario para crear; al guardar con éxito vuelve a la lista. |
| `mobile/app/task/view/[id].tsx` | Consulta la tarea local, muestra la tarjeta y permite editar título/descripción en línea, gestionar foto o eliminar. |
| `TaskItem` | Muestra título, descripción, miniatura de foto e indicador de sincronización; al pulsarla abre el detalle. |
| `TaskForm` | Formulario de alta; título obligatorio y descripción opcional, con validación React Hook Form + Zod. Opciones de foto y ubicación. |
| `useTasks` / `useTask` | TanStack Query para lista, detalle y mutaciones local-first; invalida las consultas de tareas tras cada operación local. |
| `src/services/api.ts` | Centraliza las solicitudes HTTP, consulta tareas individuales, sube fotos y convierte el ID numérico a `string` en la app. |
| `server/src/routes/tasks.ts` | Asocia las rutas HTTP con el controlador. |
| `tasksController.ts` | Valida solicitudes, consulta Prisma y responde con los códigos HTTP. |
| `mobile/src/db/database.ts` | Crea y migra la base SQLite local con `PRAGMA user_version`. |
| `mobile/src/db/taskRepository.ts` | CRUD local filtrado por `user_id`, con estados `syncStatus` y `photoStatus`. |
| `mobile/src/services/sync.ts` | Cola de sincronización: sube cambios/fotos y baja tareas del servidor. |
| `server/prisma/schema.prisma` | Define `User`, `RefreshToken` y `Task` (título, descripción, ubicación, foto, `clientId`). |
| `server/prisma/migrations/` | Historial SQL versionado para el esquema y sus ampliaciones. |

### Reglas de las tareas

- `title`: obligatorio y con un máximo de 100 caracteres.
- `description`: opcional y sin máximo. La API normaliza el valor ausente, nulo o en blanco a `NULL`; PostgreSQL permite `NULL`.
- El formulario recorta los espacios de ambos campos. La API recorta la descripción, pero no el título; una solicitud directa con un título formado solo por espacios puede pasar la validación del servidor.
- La base usa `SERIAL` para el ID del servidor; el móvil genera un UUID local (`clientId`) para idempotencia offline.
- Las fotos se guardan primero en el almacenamiento local del teléfono y luego se sincronizan con el servidor.
- La ubicación solo se solicita si el usuario activa **Añadir ubicación**; si falla el GPS o la geocodificación, la tarea se guarda sin ciudad.
- La app implementa autenticación con JWT, almacenamiento local SQLite y sincronización offline.

## API REST

La base URL predeterminada es `http://localhost:3000`. CORS está habilitado para permitir las solicitudes de la app web. El servidor también expone errores de validación como JSON.

| Método | Ruta | Auth | Body | Respuesta esperada |
|---|---|---|---|---|
| `POST` | `/auth/register` | No | `{"email":"...","password":"..."}` | `201` `{ accessToken, refreshToken, user }`; `409` si el correo existe. |
| `POST` | `/auth/login` | No | `{"email":"...","password":"..."}` | `200` `{ accessToken, refreshToken, user }`; `401` credenciales inválidas. |
| `POST` | `/auth/logout` | No | `{"refreshToken":"..."}` | `204`; invalida el refresh token. |
| `POST` | `/auth/refresh` | No | `{"refreshToken":"..."}` | `200` con nuevos tokens; rota el refresh token. |
| `GET` | `/auth/me` | Sí | — | `200` `{ id, email }`. |
| `GET` | `/health` | No | — | `200`, `{"status":"ok"}` |
| `GET` | `/tasks` | Sí | — | `200`, arreglo ordenado de más reciente a más antigua; puede ser `[]`. |
| `GET` | `/tasks/:id` | Sí | — | `200` y la tarea; `400` si el ID no es un entero positivo; `404` si no existe o es de otro usuario. |
| `POST` | `/tasks` | Sí | `{"title":"...","description":"...","clientId":"..."}` (`description` y `clientId` opcionales) | `201` y la tarea creada; `400` si el body no valida. |
| `PUT` | `/tasks/:id` | Sí | Título obligatorio; descripción opcional | `200` y la tarea actualizada; `400` si el body no valida; `404` si no existe. La descripción omitida o en blanco se guarda como `null`. |
| `DELETE` | `/tasks/:id` | Sí | — | `204` sin body; `404` si no existe. |
| `POST` | `/tasks/:id/photo` | Sí | `multipart/form-data` campo `photo` | `200` tarea con `hasPhoto: true`; `400` tipo inválido; `413` > 5 MB. |
| `GET` | `/tasks/:id/photo` | Sí | — | Archivo de imagen; `404` si no hay foto. |
| `DELETE` | `/tasks/:id/photo` | Sí | — | `204`; `404` si no hay foto. |

Una tarea devuelta por la API incluye las coordenadas, ciudad, `clientId` y si tiene foto:

```json
{
  "id": 1,
  "title": "Preparar evaluación",
  "description": "Revisar los requisitos del proyecto",
  "latitude": 4.5,
  "longitude": -74.1,
  "locationName": "Bogotá",
  "clientId": "uuid-local",
  "hasPhoto": false,
  "createdAt": "2026-11-01T12:00:00.000Z",
  "updatedAt": "2026-11-01T12:00:00.000Z"
}
```
Cuando no se proporciona descripción, la respuesta de la API incluye `"description": null`. `clientId` es el UUID generado en el teléfono y hace idempotente el `POST /tasks`.

Los errores de validación responden con `400` y un objeto `errors` con los campos que fallaron. Si una tarea no existe, `GET`, `PUT` y `DELETE` responden `404` con `{"error":"Tarea no encontrada"}`; `GET` responde `400` para un ID inválido. Los errores internos responden `500` con `{"error":"Error interno del servidor"}`.

## Funcionalidades y capturas

### Autenticación

La app separa los datos por usuario mediante registro e inicio de sesión.

![Inicio de sesión](docs/images/iniciar-sesion.jpeg)

![Registro de cuenta](docs/images/crear-cuenta.jpeg)

### Lista vacía

La pantalla informa cuando todavía no hay tareas y permite iniciar el alta.

![Lista vacía de tareas](docs/images/lista-vacia.jpeg)

### Agregar tarea

El título es obligatorio y la descripción opcional. Se puede activar **Añadir ubicación** para guardar coordenadas y ciudad, y **Tomar foto** para adjuntar una imagen. Al guardar correctamente, la app vuelve a la lista y limpia el formulario.

![Formulario para agregar una tarea](docs/images/form-crear-tarea.jpeg)

![Formulario completo con ubicación y foto](docs/images/form-crear-tarea-completo.jpeg)

### Detalle de tarea

Al pulsar una fila se abre la tarjeta. Muestra el título, la descripción, la ciudad cuando existe y la foto adjunta. Desde aquí se puede editar en línea o eliminar la tarea.

![Tarjeta de tarea creada](docs/images/tarjeta-de-tarea-creada.jpeg)

### Modo sin conexión y sincronización

La app guarda primero en SQLite local. Cuando no hay red, las tareas muestran un indicador **Pendiente de subir**. Al volver la conexión (o al hacer *pull to refresh*), el motor de sincronización las envía al servidor y el indicador cambia.

![Tarea creada sin red - pendiente](docs/images/tarea-sin-red-pendiente-de-subir.jpeg)

![Tarea sincronizada tras recuperar conexión](docs/images/tarea-sin-red-sincronizada.jpeg)

## Verificación local

### Comandos automáticos

Ejecuta los comandos desde la carpeta correspondiente, después de completar la instalación:

```bash
# En mobile/
npx tsc --noEmit
npm run lint
npm test

# En server/
npm run typecheck
npm test
```

`npm test` en `mobile/` ejecuta `jest-expo` con React Native Testing Library; en `server/` ejecuta `vitest` con Supertest.

### Resultados de pruebas automatizadas

Última ejecución completa: Fase 4, 2026-12-12 (commit `834745b`).

- `mobile/`: **13 suites, 69 pruebas pasadas**; `npx tsc --noEmit` y `npm run lint` sin errores.
- `server/`: **3 archivos de prueba, 29 pruebas pasadas**; `npm run typecheck` sin errores.
- Maestro: **7 escenarios, dos ejecuciones cada uno**; 20/20 invocaciones por etapa pasaron. El APK release de prueba se validó en `Pixel_7` con Android 17/API 37.
- El reporte completo, las duraciones, reportes JUnit, capturas y salidas de checks están en [docs/resultados-pruebas.md](docs/resultados-pruebas.md). Las pruebas manuales de cámara real y teléfono físico siguen pendientes.

### Recorrido manual esperado

- Registro/login/logout: crear cuenta, comprobar que la lista es privada; cerrar sesión y volver a login.
- Aislamiento entre usuarios: una tarea creada por A no la ve B.
- Refresco de token: dejar pasar ~15 min (o reiniciar la app) y verificar que sigue autenticado sin volver a escribir credenciales.
- CRUD: crear, editar desde la tarjeta y eliminar tareas; validar título vacío y de más de 100 caracteres; dejar descripción vacía debe permitir guardar.
- Foto: tomar/adjuntar foto, ver miniatura en lista, ver foto en detalle, eliminar foto.
- Ubicación: crear tarea con ubicación y verificar que muestra la ciudad; crear sin ubicación y verificar que no pide permiso.
- Offline: desconectar la red, crear/editar/eliminar tareas, cerrar y reabrir la app; volver a conectar y comprobar que se sincronizan.
- Apagar la API temporalmente: la app debe mostrar el error y permitir reintentar sin cerrarse.
- Persistencia: detener/reiniciar la app y la API manteniendo `pgdata`.

## Problemas comunes

| Síntoma | Causa probable | Solución |
|---|---|---|
| El teléfono no conecta con la API | `localhost` apunta al teléfono, no al computador, o están en redes distintas. | Usa la IPv4 del computador en `mobile/.env.local`, conecta ambos a la misma Wi-Fi y revisa el firewall. Prueba `http://<IPv4-del-computador>:3000/health` desde el teléfono. |
| El emulador Android no conecta | Se configuró `localhost` para un emulador. | Usa `http://10.0.2.2:3000`. |
| La versión web muestra error de conexión | La API no está iniciada o la URL de Expo no corresponde al destino. | Comprueba `http://localhost:3000/health`, revisa `EXPO_PUBLIC_API_URL` y reinicia Metro después de editarla. CORS ya está habilitado en Express. |
| Expo Go no abre el proyecto | Expo Go no es compatible con el SDK del proyecto. | Usa Expo Go compatible con SDK 57 o prueba `npm run web`. |
| Metro informa que 8081 está ocupado | Otra instancia de Expo/Metro ya usa el puerto o la terminal no puede responder al diálogo interactivo. | Si identificas que la instancia es tuya, detenla y vuelve a ejecutar `npm run web`. Si no, conserva ese proceso y ejecuta Expo desde una terminal interactiva para aceptar el puerto alternativo que ofrece. |
| El puerto 5433 está ocupado | Otro servicio usa ese puerto. | Configura `POSTGRES_PORT=5434` en el `.env` raíz y cambia el puerto correspondiente en `server/.env`. |
| Prisma no alcanza PostgreSQL | El contenedor no está saludable o `DATABASE_URL` no coincide con Compose. | Revisa `docker compose ps`, el estado `healthy` y host, puerto, usuario, contraseña y base en ambos archivos de entorno. |
| La app muestra “No se pudo conectar con el servidor” | API apagada, URL incorrecta o acceso bloqueado por red/firewall. | Comprueba `/health` desde el mismo destino y usa **Reintentar** en la app. |

