# Huancayoga App

Aplicación Flutter de Huancayoga, en desarrollo, con interfaces para clientes y administración.

## Ejecución

Versiones verificadas: Flutter 3.44.0 y Dart 3.12.0. Para ejecutar en Chrome:

```sh
flutter pub get
flutter run -d chrome --web-port 8080
```

API predeterminada: `https://huancayoga.dpdns.org/api/v1`. Para usar otro backend:

```sh
flutter run -d chrome --web-port 8080 --dart-define=API_BASE_URL=https://TU-BACKEND/api/v1
```

## Estado del proyecto

- Implementados: splash, bienvenida, navegación, identidad visual y pantallas de cliente.
- Código HTTP para login, perfil, productos, publicaciones, reservas y pedidos. La integración con el backend está pendiente de validación de extremo a extremo.
- Registro y recuperación de contraseña: interfaces sin operación en el servidor.
- Administración: pantallas con datos de ejemplo y acciones pendientes.
- Chatbot: respuestas locales; no guarda reservas.
- Tokens de sesión: únicamente en memoria.

## Backend: verificación del 4 de diciembre de 2026

- El sitio responde y `/auth/login` acepta POST; no se probó un login real.
- `/productos` y `/publicaciones` responden 401 sin token; la app todavía los consulta sin autenticación.
- `/servicios`, `/perfil`, `/reservas/mias`, `/pedidos/mios` y `/horarios/disponibles` responden 404 en las consultas sin autenticación realizadas.
- OPTIONS no devolvió cabeceras CORS para `http://localhost:8080`; revisar la configuración del backend para Flutter web.
- Los errores del servidor usan `error.message`; la app busca `message`.

Para continuar, revisar rutas y contratos del backend desplegado en Render y probar con una cuenta de desarrollo. No incluir credenciales ni tokens en el repositorio.

## Validación

```sh
flutter test
flutter analyze
```

La prueba de inicio pasó. El análisis encontró 28 observaciones informativas de estilo, sin errores ni advertencias.

## Trabajo en equipo

Después de clonar, ejecutar `flutter pub get`. Trabajar en ramas separadas y revisar los cambios mediante pull requests antes de integrarlos a `main`.
