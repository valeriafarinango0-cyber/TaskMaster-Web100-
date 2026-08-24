# flutter_application_1

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Ejecutar TaskMaster como aplicación web

Esta versión incluye compatibilidad web. La base SQLite se ejecuta en el navegador mediante `sqflite_common_ffi_web` y se persiste en IndexedDB.

1. Instala Flutter estable y habilita Chrome/Web.
2. Desde la raíz del proyecto ejecuta:

```bash
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d chrome --web-port 8080
```

Usar siempre el mismo puerto durante desarrollo permite conservar la misma base de datos del navegador.

Para compilar la versión publicable:

```bash
flutter build web --release
```

Los archivos listos para hosting se generan en `build/web/`.

### Nota sobre notificaciones

En Android se mantienen los recordatorios locales programados. En la versión web se desactivan de forma segura porque los navegadores no ofrecen el mismo soporte para notificaciones programadas/repetitivas. El resto de la gestión de tareas continúa funcionando.
