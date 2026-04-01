import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import '../models/plant_model.dart';

class PlantClassifier {
  static const int inputSize = 224;
  static const int topK = 5;

  late Interpreter _interpreter;
  late List<String> _classNames;
  bool _isLoaded = false;

  Future<void> loadModel() async {
    if (_isLoaded) return;
    try {
      final options = InterpreterOptions()..threads = 4;
      _interpreter = await Interpreter.fromAsset(
        'assets/herbify_model.tflite',
        options: options,
      );
      final jsonStr = await rootBundle.loadString('assets/class_names.json');
      _classNames = List<String>.from(jsonDecode(jsonStr));
      _isLoaded = true;
      print('Model loaded! Classes: ${_classNames.length}');
      print('Input: ${_interpreter.getInputTensor(0).shape}');
      print('Output: ${_interpreter.getOutputTensor(0).shape}');
    } catch (e) {
      throw Exception('Failed to load model: $e');
    }
  }

  Future<List<PlantPrediction>> classify(img.Image image) async {
    if (!_isLoaded) await loadModel();

    // Step 1 — Resize to 224x224
    final resized = img.copyResize(
      image,
      width: inputSize,
      height: inputSize,
      interpolation: img.Interpolation.linear,
    );

    // Step 2 — Convert to Float32 with MobileNetV2 normalization [-1, 1]
    // This MUST match how the model was trained
    final inputBuffer = Float32List(1 * inputSize * inputSize * 3);
    int idx = 0;
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = resized.getPixel(x, y);
        // MobileNetV2 preprocess_input: (pixel / 127.5) - 1.0
        inputBuffer[idx++] = pixel.r.toDouble();
        inputBuffer[idx++] = pixel.g.toDouble();
        inputBuffer[idx++] = pixel.b.toDouble();
      }
    }

    // Step 3 — Reshape input to [1, 224, 224, 3]
    final input = inputBuffer.reshape([1, inputSize, inputSize, 3]);

    // Step 4 — Prepare output buffer [1, 91]
    final outputBuffer = List.generate(
      1,
          (_) => List.filled(_classNames.length, 0.0),
    );

    // Step 5 — Run inference
    _interpreter.run(input, outputBuffer);

    // Step 6 — Extract scores
    final scores = outputBuffer[0];

    // Debug — print top 3 scores
    final indexed = scores.asMap().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    print('Top 3 predictions:');
    for (int i = 0; i < 3; i++) {
      print('  ${_classNames[indexed[i].key]}: ${(indexed[i].value * 100).toStringAsFixed(1)}%');
    }

    // Step 7 — Build predictions list
    final predictions = <PlantPrediction>[];
    for (int i = 0; i < scores.length; i++) {
      predictions.add(PlantPrediction(
        className: _classNames[i],
        confidence: scores[i],
        index: i,
      ));
    }

    predictions.sort((a, b) => b.confidence.compareTo(a.confidence));
    return predictions.take(topK).toList();
  }

  bool get isLoaded => _isLoaded;

  void dispose() {
    if (_isLoaded) _interpreter.close();
  }
}