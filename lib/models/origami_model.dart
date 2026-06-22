// lib/models/origami_model.dart
class OrigamiGuide {
  String id;
  String name;
  String difficulty;
  String imagePath;
  List<String> steps;

  OrigamiGuide({
    required this.id,
    required this.name,
    required this.difficulty,
    required this.imagePath,
    required this.steps,
  });
}