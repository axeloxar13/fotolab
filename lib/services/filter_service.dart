import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

class FilterService {
  /// Procesa la fotografía en un isolate independiente.
  static Future<Uint8List> applyFilter({
    required Uint8List imageBytes,
    required String filterName,
    double intensity = 1.0,
  }) {
    return Isolate.run(
      () => processImage(
        imageBytes,
        filterName,
        intensity,
      ),
    );
  }

  /// Procesa la fotografía directamente en el hilo principal.
  static Future<Uint8List> applyFilterOnMain({
    required Uint8List imageBytes,
    required String filterName,
    double intensity = 1.0,
  }) async {
    return processImage(
      imageBytes,
      filterName,
      intensity,
    );
  }

  /// Procesamiento de imagen.
  static Uint8List processImage(
    Uint8List imageBytes,
    String filterName, [
    double intensity = 1.0,
  ]) {
    final amount = intensity.clamp(0.0, 1.0);

    if (filterName == 'original' || amount == 0) {
      return imageBytes;
    }

    final decodedImage = img.decodeImage(imageBytes);

    if (decodedImage == null) {
      throw Exception('No se pudo leer la fotografía.');
    }

    switch (filterName) {
      case 'grayscale':
        _applyGrayscale(decodedImage, amount);
        break;

      case 'sepia':
        _applySepia(decodedImage, amount);
        break;

      case 'blur':
        _applyBlur(decodedImage, amount);
        break;

      case 'brightness':
        _applyBrightness(decodedImage, amount);
        break;

      default:
        throw Exception('Filtro no reconocido: $filterName');
    }

    return Uint8List.fromList(
      img.encodeJpg(decodedImage, quality: 95),
    );
  }

  /// Blanco y negro con luminancia perceptual, contraste progresivo
  /// y mezcla gradual entre color original y resultado.
  static void _applyGrayscale(
    img.Image image,
    double intensity,
  ) {
    for (final pixel in image) {
      final red = pixel.r.toDouble();
      final green = pixel.g.toDouble();
      final blue = pixel.b.toDouble();

      // Conversión perceptual a escala de grises.
      final luminance = (
        red * 0.2126 +
        green * 0.7152 +
        blue * 0.0722
      );

      // Contraste progresivo según la intensidad.
      final contrast = 1.0 + (0.30 * intensity);

      final enhancedGray = (
        (luminance - 128) * contrast + 128
      ).clamp(0.0, 255.0);

      // Mezcla gradual entre color original y blanco y negro.
      final result = (
        luminance * (1.0 - intensity) +
        enhancedGray * intensity
      ).round().clamp(0, 255);

      // La intensidad 0 conserva los colores originales.
      pixel
        ..r = (
          red * (1.0 - intensity) +
          result * intensity
        ).round().clamp(0, 255)
        ..g = (
          green * (1.0 - intensity) +
          result * intensity
        ).round().clamp(0, 255)
        ..b = (
          blue * (1.0 - intensity) +
          result * intensity
        ).round().clamp(0, 255);
    }
  }

  /// Sepia con mezcla gradual y tonos cálidos.
  static void _applySepia(
    img.Image image,
    double intensity,
  ) {
    for (final pixel in image) {
      final red = pixel.r.toDouble();
      final green = pixel.g.toDouble();
      final blue = pixel.b.toDouble();

      final sepiaRed = (
        red * 0.393 +
        green * 0.769 +
        blue * 0.189
      ).clamp(0.0, 255.0);

      final sepiaGreen = (
        red * 0.349 +
        green * 0.686 +
        blue * 0.168
      ).clamp(0.0, 255.0);

      final sepiaBlue = (
        red * 0.272 +
        green * 0.534 +
        blue * 0.131
      ).clamp(0.0, 255.0);

      pixel
        ..r = (red + (sepiaRed - red) * intensity)
            .round()
            .clamp(0, 255)
        ..g = (green + (sepiaGreen - green) * intensity)
            .round()
            .clamp(0, 255)
        ..b = (blue + (sepiaBlue - blue) * intensity)
            .round()
            .clamp(0, 255);
    }
  }

  /// Desenfoque gaussiano con intensidad configurable.
  static void _applyBlur(
    img.Image image,
    double intensity,
  ) {
    final radius = (1 + intensity * 11).round();

    img.gaussianBlur(
      image,
      radius: radius,
    );
  }

  /// Mejora de exposición y contraste.
  static void _applyBrightness(
    img.Image image,
    double intensity,
  ) {
    final exposure = _pow2(0.45 * intensity);
    final contrast = 1.0 + (0.08 * intensity);

    for (final pixel in image) {
      final red = pixel.r.toDouble();
      final green = pixel.g.toDouble();
      final blue = pixel.b.toDouble();

      pixel
        ..r = _enhanceChannel(red, exposure, contrast)
        ..g = _enhanceChannel(green, exposure, contrast)
        ..b = _enhanceChannel(blue, exposure, contrast);
    }
  }

  static int _enhanceChannel(
    double value,
    double exposure,
    double contrast,
  ) {
    final exposed = value * exposure;

    final adjusted = (
      (exposed - 128) * contrast + 128
    );

    return adjusted.round().clamp(0, 255);
  }

  static double _pow2(double exponent) {
    return 2.0 * _exp(exponent * 0.6931471805599453);
  }

  static double _exp(double value) {
    // Aproximación exponencial para el ajuste de exposición.
    var result = 1.0;
    var term = 1.0;

    for (var i = 1; i <= 12; i++) {
      term *= value / i;
      result += term;
    }

    return result;
  }
}