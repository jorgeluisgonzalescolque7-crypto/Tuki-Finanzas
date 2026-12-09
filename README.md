# Tuki - Finanzas Personales (Offline-First)

Proyecto Incremental de Fin de Curso para la asignatura **Aplicaciones Móviles I (SIS-0180)**.

**Integrantes:**

- Jorge Luis Gonzales Colque
- [Nombre de tu compañero 1]
- [Nombre de tu compañero 2]

## Descripción del Problema

En Tarija, muchas personas manejan múltiples cuentas y no tienen conectividad estable. Tuki es una aplicación móvil diseñada para registrar gastos e ingresos de forma local, funcionando 100% offline. Utiliza una arquitectura Offline-First con SQLite para asegurar que los datos nunca se pierdan por falta de señal.

## Arquitectura Implementada

- **Base de Datos Local:** SQLite (`sqflite`) para persistencia en el dispositivo.
- **Gestión de Estado (UDF):** BLoC / Cubit para un flujo unidireccional de datos (Evento -> Lógica -> Estado -> UI).
- **UI Declarativa:** Flutter construye la interfaz basándose en el estado (`UI = f(Estado)`).
- **Módulo Active Recall:** Pantalla de educación financiera para reforzar el conocimiento del usuario.

## Esquema de Base de Datos Local (SQLite)

Se implementaron las tablas esenciales del dominio:

1.  `cuentas` (id, nombre, saldo, estadoSync, fechaActualizacion)
2.  `movimientos` (id, descripcion, monto, tipo, cuentaId, estadoSync, fechaActualizacion)
3.  `categorias` (id, nombre, tipo, estadoSync, fechaActualizacion)
4.  `sync_queue` (cola de operaciones pendientes)
5.  `flashcards` (preguntas para el Active Recall)

_(Nota: Las tablas del lado del servidor como `tenants`, `plans`, `tokens`, etc., se omiten en esta versión local por seguridad, según lo planificado en la arquitectura)._

## Instrucciones de Ejecución

1. Clonar el repositorio.
2. Ejecutar `flutter pub get` para instalar dependencias.
3. Ejecutar `flutter run` en un emulador o dispositivo físico Android.
