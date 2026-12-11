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
- Previsualización ampliada de fotografías con zoom.
- Comparación de la imagen original y editada.
- Almacenamiento local de fotografías editadas.
- Generación y almacenamiento de miniaturas.
- Navegación entre pantallas mediante GoRouter.
- Gestión de estado mediante Provider y ChangeNotifier.
- Tema claro y oscuro.
- Procesamiento de imágenes mediante Isolate.
- Comparación de rendimiento entre hilo principal e Isolate.
- Indicador visual del tiempo de procesamiento.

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
git clone https://github.com/axeloxar13/fotolab.git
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

Se realizaron pruebas para comparar el procesamiento de fotografías utilizando dos modalidades:

- **Hilo principal (Main):** ejecuta el procesamiento directamente en el hilo principal de la aplicación.
- **Isolate:** ejecuta el procesamiento en un isolate independiente del hilo principal.

### Configuración de la prueba comparativa

| Parámetro | Valor |
|---|---|
| Dispositivo | iPhone físico |
| Resolución de imagen | 4644 × 8256 píxeles |
| Tamaño en megapíxeles | Aproximadamente 38.3 MP |
| Intensidad de filtros | 100 % |
| Modo de ejecución | Debug |
| Filtros evaluados | Blanco y negro, Sepia, Desenfoque y Brillo |

### Resultados obtenidos

Los siguientes resultados corresponden a las mediciones realizadas durante la comparación de los cuatro filtros:

| Filtro | Hilo principal | Isolate |
|---|---:|---:|
| Blanco y negro | 3.52 s | 3.71 s |
| Sepia | 4.56 s | 4.90 s |
| Desenfoque | 7.41 s | 7.96 s |
| Brillo | 3.13 s | 3.35 s |

### Análisis de resultados

En las pruebas realizadas, el hilo principal obtuvo menores tiempos de procesamiento en los cuatro filtros.

La diferencia registrada fue:

| Filtro | Diferencia |
|---|---:|
| Blanco y negro | 0.19 s |
| Sepia | 0.34 s |
| Desenfoque | 0.55 s |
| Brillo | 0.22 s |

El filtro Desenfoque presentó el mayor tiempo de procesamiento en ambos modos, mientras que Brillo obtuvo el menor tiempo.

Aunque Isolate presentó tiempos ligeramente superiores en estas mediciones, su principal ventaja es que permite ejecutar operaciones intensivas sin bloquear directamente el hilo principal. Esto ayuda a mantener la interfaz más receptiva durante el procesamiento.

Por otro lado, cuando el procesamiento se ejecuta en el hilo principal, las operaciones intensivas pueden provocar que la interfaz deje de responder temporalmente.

Los resultados pueden variar dependiendo del dispositivo, la resolución de la fotografía y las operaciones realizadas por cada filtro.

### Medición inicial independiente

En una prueba inicial de Sepia realizada anteriormente se registraron los siguientes resultados:

| Método | Tiempo |
|---|---:|
| Hilo principal (Main) | 5439 ms |
| Isolate | 4774 ms |

Esta medición se conserva como referencia histórica y no se combina con la tabla de la comparación posterior, ya que corresponde a una ejecución independiente.

## 📌 Objetivos del proyecto

- Aplicar conceptos de desarrollo móvil con Flutter.
- Implementar navegación entre diferentes pantallas.
- Administrar el estado de la aplicación.
- Procesar imágenes utilizando la biblioteca `image`.
- Implementar procesamiento paralelo mediante Isolate.
- Comparar tiempos de ejecución.
- Optimizar la visualización de fotografías mediante miniaturas.
- Gestionar archivos y datos localmente.
- Evaluar el comportamiento de la interfaz durante operaciones intensivas.

---

**FotoLab — Edición y gestión de fotografías.**
