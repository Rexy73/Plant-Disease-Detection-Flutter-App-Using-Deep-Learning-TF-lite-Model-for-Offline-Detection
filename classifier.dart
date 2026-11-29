import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class PlantClassifier {
  static const int _inputSize = 128;
  static const String _modelPath = 'assets/model/plant_disease_model.tflite';

  static const List<String> classNames = [
    'Apple — Apple Scab',
    'Apple — Black Rot',
    'Apple — Cedar Apple Rust',
    'Apple — Healthy',
    'Blueberry — Healthy',
    'Cherry — Powdery Mildew',
    'Cherry — Healthy',
    'Corn — Cercospora / Gray Leaf Spot',
    'Corn — Common Rust',
    'Corn — Northern Leaf Blight',
    'Corn — Healthy',
    'Grape — Black Rot',
    'Grape — Esca (Black Measles)',
    'Grape — Leaf Blight',
    'Grape — Healthy',
    'Orange — Huanglongbing (Citrus Greening)',
    'Peach — Bacterial Spot',
    'Peach — Healthy',
    'Pepper Bell — Bacterial Spot',
    'Pepper Bell — Healthy',
    'Potato — Early Blight',
    'Potato — Late Blight',
    'Potato — Healthy',
    'Raspberry — Healthy',
    'Soybean — Healthy',
    'Squash — Powdery Mildew',
    'Strawberry — Leaf Scorch',
    'Strawberry — Healthy',
    'Tomato — Bacterial Spot',
    'Tomato — Early Blight',
    'Tomato — Late Blight',
    'Tomato — Leaf Mold',
    'Tomato — Septoria Leaf Spot',
    'Tomato — Spider Mites',
    'Tomato — Target Spot',
    'Tomato — Yellow Leaf Curl Virus',
    'Tomato — Mosaic Virus',
    'Tomato — Healthy',
  ];

  Interpreter? _interpreter;

  Future<void> load() async {
    _interpreter = await Interpreter.fromAsset(_modelPath);
  }

  /// Returns {label, plant, disease, confidence, isHealthy}

  Future<Map<String, dynamic>> predict(img.Image rawImage) async {
    if (_interpreter == null) throw Exception('Model not loaded');

    // 1. Resize to 128×128
    final resized = img.copyResize(rawImage, width: _inputSize, height: _inputSize);

    // 2. Build float32 input [1, 128, 128, 3]
    final input = [
      List.generate(_inputSize, (y) =>
          List.generate(_inputSize, (x) {
            final pixel = resized.getPixel(x, y);
            return [
              pixel.r.toDouble(),
              pixel.g.toDouble(),
              pixel.b.toDouble(),
            ];
          }),
      )
    ];



    final output = {0: [List.filled(classNames.length, 0.0)]};

    _interpreter!.runForMultipleInputs([input], output);

    // Unwrap batch dimension: [1, 38] → index [0] → [38]
    final scores = (output[0] as List)[0] as List<double>;
    int bestIdx = 0;
    double bestScore = scores[0];
    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > bestScore) {
        bestScore = scores[i];
        bestIdx = i;
      }
    }

    final label     = classNames[bestIdx];
    final parts     = label.split(' — ');
    final plant     = parts.isNotEmpty ? parts[0] : label;
    final disease   = parts.length > 1 ? parts[1] : 'Unknown';
    final isHealthy = disease.toLowerCase() == 'healthy';

    return {
      'label':      label,
      'plant':      plant,
      'disease':    disease,
      'confidence': (bestScore * 100).clamp(0.0, 100.0),
      'isHealthy':  isHealthy,
    };
  }

  void dispose() {
    _interpreter?.close();
  }
}
