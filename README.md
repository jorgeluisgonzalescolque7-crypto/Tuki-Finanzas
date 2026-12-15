# Tuki Finanzas · Actividad 06

Rama local `feat/flutter-concurrencia-errores`. Base de la actividad 5: de18bb4.
Abrir en VS Code la carpeta que contiene pubspec.yaml. Usar Flutter con Dart 3.14 compatible.

## Arranque desde PowerShell

```powershell
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d emulator-5554
```

Sustituir el ID por el de Android disponible. Para el teléfono físico usar
`flutter run --profile -d ID_DEL_TELEFONO`. El modo debug del emulador sirve
para verificar el flujo. Indicar el dispositivo y el modo al informar los tiempos.

## Cómo probar

1. En Finanzas registrar un movimiento de prueba y comprobar su aparición. La base
SQLite notifica las escrituras realizadas mediante DatabaseHelper al MovimientoCubit.
2. En Lotes, pulsar Simular procesamiento masivo de lotes. Isolate.run genera y
valida JSON con 5000 ventas agrícolas. Cada 100 filas se descartan un importe
negativo y un concepto vacío. El Cubit emite 49 bloques de 100 válidos con esperas
simuladas de 120 ms. Se esperan 4900 válidos, 100 descartes y Bs 61250.00.
Los datos de Lotes son temporales y no afectan las finanzas. Una nueva corrida sustituye la anterior.
3. Durante la carga tocar Probar respuesta varias veces y desplazar la lista.
Grabar la pestaña Performance de DevTools desde antes de comenzar. Registrar
tiempos de UI y rasterización y cuadros superiores a 16 ms. Guardar captura.
4. Simular fallo de red espera 2,5 s con límite de 2 s. Pulsar Reintentar y
verificar recuperación. Esta prueba no envía datos al servidor.
5. Iniciar otra carga, cambiar a Aprender y regresar a Lotes. Revisar en consola
el desmontaje y comprobar que el avance continúa sin errores. El proveedor raíz
cierra los Cubits al destruirse. La suscripción de SQLite se cancela en close.
6. Antes de publicar, revisar git status y git remote -v. En la copia de trabajo
con permisos ejecutar git push -u origin feat/flutter-concurrencia-errores y abrir
un PR hacia main. Adjuntar el enlace verdadero al informe.

## Referencia anterior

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
