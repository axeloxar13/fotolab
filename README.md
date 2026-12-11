# FotoLab 📸

Aplicación móvil desarrollada con Flutter para gestionar, visualizar y editar fotografías mediante filtros digitales. El proyecto implementa navegación entre pantallas, almacenamiento local, gestión de estado y procesamiento de imágenes utilizando Isolates para comparar el rendimiento.

## 📱 Capturas de pantalla

En esta sección se muestran las cinco pantallas principales de FotoLab.

### 1. Galería

Pantalla principal donde aparecen las fotografías guardadas, organizadas en una cuadrícula.

![Galería](screenshots/galeria.png)

### 2. Ajustes

Pantalla de configuración donde se muestran las opciones de tema y modo de procesamiento (Hilo principal / Isolate).

![Ajustes](screenshots/ajustes.png)

### 3. Seleccionar fotografía

Pantalla donde se muestran las imágenes disponibles para seleccionar una fotografía y comenzar a editarla.

![Seleccionar fotografía](screenshots/seleccionar.png)

### 4. Editor de fotografías

Pantalla del editor mostrando una fotografía, los filtros disponibles y el indicador del tiempo de procesamiento.

![Editor](screenshots/editor.png)

### 5. Detalle de fotografía

Pantalla donde se visualiza una fotografía guardada con sus opciones de consulta o eliminación.

![Detalle de fotografía](screenshots/detalle.png)

---

## 🚀 Funcionalidades

- Visualización de fotografías en una galería.
- Selección de imágenes desde el dispositivo.
- Edición de fotografías mediante filtros:
  - Original.
  - Blanco y negro.
  - Sepia.
  - Desenfoque.
  - Brillo.
- Control de intensidad de los filtros.
- Comparación entre la fotografía original y la editada.
- Vista ampliada de fotografías con zoom.
- Almacenamiento local de imágenes editadas.
- Generación de miniaturas para optimizar la galería.
- Navegación entre pantallas mediante GoRouter.
- Administración del estado mediante Provider.
- Modo claro y oscuro.
- Comparación del procesamiento en el hilo principal y mediante Isolates.
- Medición del tiempo de procesamiento de cada filtro.

## 🛠️ Tecnologías utilizadas

| Tecnología | Uso |
|---|---|
| Flutter | Desarrollo de la aplicación móvil |
| Dart | Lenguaje de programación |
| Provider | Gestión del estado |
| GoRouter | Navegación |
| SharedPreferences | Persistencia de preferencias y datos |
| Image Picker | Selección de fotografías |
| Image | Procesamiento de imágenes |
| Isolates | Procesamiento independiente del hilo principal |
| Path Provider | Acceso al almacenamiento local |

## 📂 Estructura del proyecto

```text
lib/
├── models/
├── providers/
├── screens/
├── services/
├── widgets/
└── main.dart

assets/
└── images/

screenshots/
├── galeria.png
├── ajustes.png
├── seleccionar.png
├── editor.png
└── detalle.png
```

## ⚙️ Instalación y ejecución

### Requisitos

- Flutter SDK.
- Dart SDK.
- Android Studio o Xcode.
- Dispositivo físico o emulador.

### Clonar el repositorio

```bash
git clone https://github.com/axeloxar13/fotolab.git
```

### Entrar al proyecto

```bash
cd fotolab
```

### Instalar dependencias

```bash
flutter pub get
```

### Ejecutar la aplicación

```bash
flutter run
```

## ⚡ Pruebas de rendimiento

Se realizaron pruebas utilizando una fotografía de alta resolución en un dispositivo iPhone físico.

**Características de la imagen:**

- Resolución: 4644 × 8256 píxeles.
- Tamaño aproximado: 38.3 megapíxeles.
- Intensidad de los filtros: 100 %.
- Modos evaluados: Hilo principal e Isolate.
- Filtros evaluados: Blanco y negro, Sepia, Desenfoque y Brillo.

### Resultados

| Filtro | Hilo principal | Isolate |
|---|---:|---:|
| Blanco y negro | 3.52 s | 3.71 s |
| Sepia | 4.56 s | 4.90 s |
| Desenfoque | 7.41 s | 7.96 s |
| Brillo | 3.13 s | 3.35 s |

### Análisis de resultados

Durante las pruebas, el hilo principal presentó tiempos de procesamiento ligeramente menores en los cuatro filtros evaluados.

Sin embargo, el uso de Isolates permite ejecutar las operaciones de procesamiento fuera del hilo principal de la interfaz, manteniendo una mejor capacidad de respuesta mientras se realizan tareas de alto consumo computacional.

Esto demuestra que un menor tiempo de procesamiento no siempre significa una mejor experiencia de usuario, ya que también es importante mantener la interfaz fluida.

### Prueba inicial adicional: filtro Sepia

En una prueba inicial independiente se obtuvieron los siguientes resultados:

| Modo | Tiempo |
|---|---:|
| Hilo principal | 5439 ms |
| Isolate | 4774 ms |

Esta medición corresponde a una ejecución diferente y no forma parte de la tabla comparativa de los cuatro filtros.

## 🎯 Objetivos del proyecto

- Aplicar los fundamentos de desarrollo móvil con Flutter.
- Implementar una arquitectura organizada y reutilizable.
- Administrar el estado de la aplicación.
- Implementar navegación entre pantallas.
- Procesar imágenes mediante filtros.
- Utilizar Isolates para ejecutar operaciones de alto consumo computacional.
- Comparar el rendimiento de diferentes estrategias de procesamiento.
- Evaluar el comportamiento de la aplicación en un dispositivo físico.

## 👨‍💻 Autor

**Axel Carrillo**

Proyecto de práctica — Desarrollo Móvil con Flutter.
