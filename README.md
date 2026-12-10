# FotoLab 📸

Aplicación móvil desarrollada con **Flutter y Dart** para la gestión y edición de fotografías. Permite seleccionar imágenes, aplicar filtros, guardar fotografías editadas y comparar el rendimiento del procesamiento mediante el hilo principal y procesos aislados (*Isolates*).

## 🚀 Características

- Galería de fotografías con búsqueda y ordenamiento.
- Selección e importación de imágenes desde el dispositivo.
- Editor fotográfico con filtros:
  - Original.
  - Blanco y negro.
  - Sepia.
  - Desenfoque.
  - Brillo.
- Control de intensidad de los filtros.
- Almacenamiento local de fotografías editadas.
- Generación y almacenamiento de miniaturas.
- Navegación entre pantallas mediante GoRouter.
- Gestión de estado mediante Provider y ChangeNotifier.
- Tema claro y oscuro.
- Procesamiento de imágenes mediante Isolate.
- Comparación de rendimiento entre hilo principal e Isolate.

## 🛠️ Tecnologías utilizadas

| Tecnología | Uso |
|---|---|
| Flutter | Desarrollo de la aplicación |
| Dart | Lenguaje de programación |
| GoRouter | Navegación |
| Provider | Gestión de estado |
| image | Procesamiento de imágenes |
| image_picker | Selección de fotografías |
| SharedPreferences | Persistencia de configuraciones y datos |
| path_provider | Acceso al almacenamiento local |
| Isolate | Procesamiento independiente |

## 📂 Estructura del proyecto

```text
lib/
├── models/
├── providers/
├── screens/
├── services/
├── widgets/
└── main.dart
```

## ⚙️ Instalación y ejecución

### Requisitos

- Flutter SDK.
- Dart SDK.
- Xcode para ejecución en iOS.
- Un dispositivo físico o simulador compatible.

### Ejecutar el proyecto

Clonar el repositorio:

```bash
git https://github.com/axeloxar13/fotolab
```

Entrar al directorio:

```bash
cd fotolab
```

Instalar dependencias:

```bash
flutter pub get
```

Verificar el proyecto:

```bash
flutter analyze
```

Ejecutar la aplicación:

```bash
flutter run
```

## 🧪 Pruebas de rendimiento

Se realizó una comparación del procesamiento de imágenes utilizando el mismo filtro y la misma fotografía en dos modalidades:

- **Main:** procesamiento en el hilo principal.
- **Isolate:** procesamiento en un isolate independiente.

### Configuración de la prueba

| Parámetro | Valor |
|---|---|
| Dispositivo | iPhone Axel |
| Resolución de imagen | 4644 × 8256 píxeles |
| Tamaño en megapíxeles | Aproximadamente 38.3 MP |
| Filtro | Sepia |
| Intensidad | 100 % |
| Modo de ejecución | Debug |

### Resultados obtenidos

| Método | Tiempo |
|---|---:|
| Hilo principal (Main) | 5439 ms |
| Isolate | 4774 ms |

**Diferencia:** 665 ms a favor de Isolate.

En esta prueba, el procesamiento mediante Isolate fue aproximadamente un 12.2 % más rápido que el procesamiento en el hilo principal.

### Observaciones

El procesamiento en el hilo principal puede bloquear temporalmente la interfaz mientras se ejecutan operaciones intensivas.

Por otro lado, Isolate permite realizar el procesamiento de manera independiente, manteniendo la interfaz más receptiva durante la operación.

Los resultados corresponden a una prueba específica en un dispositivo y una imagen determinados. El rendimiento puede variar dependiendo de la resolución, el dispositivo y el filtro utilizado.

## 📌 Objetivos del proyecto

- Aplicar conceptos de desarrollo móvil con Flutter.
- Implementar navegación entre diferentes pantallas.
- Administrar el estado de la aplicación.
- Procesar imágenes utilizando la biblioteca `image`.
- Implementar procesamiento paralelo mediante Isolate.
- Comparar tiempos de ejecución.
- Optimizar la visualización de fotografías mediante miniaturas.
- Gestionar archivos y datos localmente.


---

**FotoLab — Edición y gestión de fotografías.**