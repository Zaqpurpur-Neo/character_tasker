// Enums are supported natively by the generator.
enum CharacterState { todo, progress, done }

class Character {
  final String id;
  final String name;
  final String categoryId;
  final String imagePath;
  final String description;
  final CharacterState state;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? startedAt;
  final int totalWorkedSeconds;
  final DateTime? completedAt;

  Character({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.imagePath,
    this.description = '',
    this.state = CharacterState.todo,
    required this.createdAt,
    required this.updatedAt,
    this.startedAt,
    this.totalWorkedSeconds = 0,
    this.completedAt,
  });
}
