# Huancayoga App

Aplicación Flutter de Huancayoga conectada al sistema web en producción (`https://huancayoga.dpdns.org`) y a su API REST (`/api/v1`).

## Ejecución

Versiones verificadas: Flutter 3.44.0 y Dart 3.12.0.

```sh
flutter pub get
flutter test
flutter analyze
```

Para compilar el APK release en Windows (usando el JDK de Android Studio):

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
flutter build apk --release
```

## Integración implementada

- **Acceso unificado (`lib/screens/login_screen.dart`, `register_screen.dart`, `forgot_password_screen.dart`)**:
  - **Cliente**: flujo conectado mediante WebView integrado (`/cliente/login`, `/cliente/registro`, `/cliente/recuperar`) con soporte para Turnstile, validación RENIEC, verificación de correo y acceso social (Google).
  - **Administrador / Dueña**: autenticación nativa vía `POST /api/v1/auth/login` (`usuario` y `password`) con persistencia segura de sesión Bearer en `SharedPreferences`.
- **Panel de Cliente (`lib/cliente/`)**:
  - Reservas (`/reservar`), Mis citas (`/cliente/mis-citas`), Productos y compras (`/productos`), Mis pedidos (`/cliente/mis-pedidos`), Mi perfil (`/cliente/perfil`) y Cómo llegar (`/como-llegar`) conectados en tiempo real.
  - **Inspiración (`cliente_publicaciones.dart`)**: carga nativa de publicaciones públicas desde `/publicaciones`.
  - **Asistente (`cliente_chatbot.dart`)**: conectado en tiempo real a `POST /api/chatbot` con botones de acción directa hacia cada módulo.
- **Panel Administrativo (`lib/admin/`)**:
  - **Productos y Publicaciones**: CRUD nativo completo (`GET`, `POST`, `PATCH`, `DELETE`) conectado a `/api/v1/productos` y `/api/v1/publicaciones`.
  - **Inicio**: resumen en vivo de inventario y publicaciones desde la API REST.
  - **Reservas, Pedidos, Clientes, Google Calendar y Panel Web**: conectados en vivo mediante sesión web integrada.

## Validación

```sh
flutter analyze
flutter test
```
