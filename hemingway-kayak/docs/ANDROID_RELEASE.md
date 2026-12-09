# Android release / Play Store — Hemingway Kayak

Estado actual: `versionCode 12` / `versionName 1.8.2`, URL pública
`https://posmaster.tail6521a6.ts.net:8443/`.

El build de release ya compila y se genera como `app-release-unsigned.apk`.
Faltan dos cosas para subirlo a Play: un **upload keystore** y la firma.

## 1. Generar el upload keystore (una sola vez)

En el machine donde vayas a firmar:

```bash
mkdir -p ~/keys && chmod 700 ~/keys
keytool -genkeypair -v \
  -keystore ~/keys/hemingway-upload.jks \
  -alias hemingway \
  -keyalg RSA -keysize 2048 -validity 10000
```

Guarda el keystore y las contraseñas en tu gestor de contraseñas / un backup
fuera del repo. **No los commitees.** El repo ya ignora `*.jks`, `*.keystore`
y `local.properties`.

> Si ya distribuiste el APK debug actual, una build release firmada con una
> key distinta **no actualiza** los dispositivos que tienen el APK debug:
> tendrán que desinstalar/reinstalar una vez (se pierden datos locales) o
> instalarla desde Play con una cuenta nueva. Para una migración limpia, lo
> más seguro es lanzar Play desde cero y no insistir en la actualización directa.

## 2. Configurar la firma

Puedes usar `local.properties` (no se commitea) o variables de entorno con
prefijo `ORG_GRADLE_PROJECT_`. Ejemplo en `local.properties`:

```properties
RELEASE_STORE_FILE=/home/peter/keys/hemingway-upload.jks
RELEASE_STORE_PASSWORD=...
RELEASE_KEY_ALIAS=hemingway
RELEASE_KEY_PASSWORD=...
```

`app/build.gradle` ya tiene un `signingConfigs.release` opcional: si
`RELEASE_STORE_FILE` existe, el release se firma; si no, sigue generando un
APK sin firmar (útil para compilaciones).

Para Builds/CI, mejor variables de entorno que archivos:

```bash
export ORG_GRADLE_PROJECT_RELEASE_STORE_FILE=/home/peter/keys/hemingway-upload.jks
export ORG_GRADLE_PROJECT_RELEASE_STORE_PASSWORD=...
export ORG_GRADLE_PROJECT_RELEASE_KEY_ALIAS=hemingway
export ORG_GRADLE_PROJECT_RELEASE_KEY_PASSWORD=...
./gradlew assembleRelease
```

## 3. Generar y verificar

```bash
./gradlew assembleRelease
ls -l app/build/outputs/apk/release/
```

Con firma debería salir `app-release.apk`. Verifica:

```bash
/home/peter/android-sdk/build-tools/34.0.0/apksigner verify \
  --print-certs app/build/outputs/apk/release/app-release.apk
```

Debe mostrar el certificado del keystore de subida (no `Android Debug`) y
`Verifies`. También revisa que `versionCode` sea el nuevo y que la URL
`API_BASE_URL` sea la pública.

## 4. Google Play

1. Crea la app en Play Console ($25 pago único).
2. Habilita **Play App Signing**: Google administra la clave de app; tú
   conservas la clave de subida.
3. Sube el AAB (o APK de prueba) primero en **pruebas internas/cerradas**.
   Las cuentas personales nuevas suelen requerir un número mínimo de testers
   durante un tiempo antes de pasar a producción; revisa la consola actual.
4. Completa: lista de texto, corta descripción, gráficos de función, capturas,
   correos de privacidad/términos, data safety, contenido/clasificación, URL
   de soporte.
5. La app pide ubicación (preciso/coarse) y usa SMS opcional para avisos de
   emergencia. Explicarlo en la lista de privacidad y en la política.
6. Push: el backend necesita `FCM_SERVICE_ACCOUNT_PATH` apuntando a la service
   account de Firebase. Sin eso, las notificaciones no se envían.

## 5. Antes de producción

- Backup y monitoreo de la base de datos.
- política de privacidad y términos publicados con URL pública.
- versión/cambios trazables; `versionCode` subido en cada publicación.
- No mezclar APK debug y release en la misma cadena de actualización.