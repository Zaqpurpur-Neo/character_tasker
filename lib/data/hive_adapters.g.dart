// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hive_adapters.dart';

// **************************************************************************
// AdaptersGenerator
// **************************************************************************

class CategoryTypeAdapter extends TypeAdapter<CategoryType> {
  @override
  final typeId = 0;

  @override
  CategoryType read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0, field1, field2;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        case 2:
          field2 = reader.read();
        default:
          reader.read();
      }
    }
    return CategoryType(
      id: field0 as String,
      name: field1 as String,
      isDefault: field2 as bool,
    );
  }

  @override
  void write(BinaryWriter writer, CategoryType obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.isDefault);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CategoryAdapter extends TypeAdapter<Category> {
  @override
  final typeId = 1;

  @override
  Category read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0, field1, field2, field3, field4, field5;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        case 2:
          field2 = reader.read();
        case 3:
          field3 = reader.read();
        case 4:
          field4 = reader.read();
        case 5:
          field5 = reader.read();
        default:
          reader.read();
      }
    }
    return Category(
      id: field0 as String,
      name: field1 as String,
      categoryTypeId: field2 as String,
      imagePath: field3 as String?,
      bannerImagePath: field4 as String?,
      createdAt: field5 as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Category obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.categoryTypeId)
      ..writeByte(3)
      ..write(obj.imagePath)
      ..writeByte(4)
      ..write(obj.bannerImagePath)
      ..writeByte(5)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CharacterStateAdapter extends TypeAdapter<CharacterState> {
  @override
  final typeId = 2;

  @override
  CharacterState read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CharacterState.todo;
      case 1:
        return CharacterState.progress;
      case 2:
        return CharacterState.done;
      default:
        return CharacterState.todo;
    }
  }

  @override
  void write(BinaryWriter writer, CharacterState obj) {
    switch (obj) {
      case CharacterState.todo:
        writer.writeByte(0);
      case CharacterState.progress:
        writer.writeByte(1);
      case CharacterState.done:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CharacterStateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CharacterAdapter extends TypeAdapter<Character> {
  @override
  final typeId = 3;

  @override
  Character read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0,
        field1,
        field2,
        field3,
        field4,
        field5,
        field6,
        field7,
        field8,
        field9,
        field10;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        case 2:
          field2 = reader.read();
        case 3:
          field3 = reader.read();
        case 4:
          field4 = reader.read();
        case 5:
          field5 = reader.read();
        case 6:
          field6 = reader.read();
        case 7:
          field7 = reader.read();
        case 8:
          field8 = reader.read();
        case 9:
          field9 = reader.read();
        case 10:
          field10 = reader.read();
        default:
          reader.read();
      }
    }
    return Character(
      id: field0 as String,
      name: field1 as String,
      categoryId: field2 as String,
      imagePath: field3 as String,
      description: field4 == null ? '' : field4 as String,
      state: field5 == null ? CharacterState.todo : field5 as CharacterState,
      createdAt: field6 as DateTime,
      updatedAt: field7 as DateTime,
      startedAt: field8 as DateTime?,
      totalWorkedSeconds: field9 == null ? 0 : (field9 as num).toInt(),
      completedAt: field10 as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Character obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.categoryId)
      ..writeByte(3)
      ..write(obj.imagePath)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.state)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.updatedAt)
      ..writeByte(8)
      ..write(obj.startedAt)
      ..writeByte(9)
      ..write(obj.totalWorkedSeconds)
      ..writeByte(10)
      ..write(obj.completedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CharacterAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class HistoryTypeAdapter extends TypeAdapter<HistoryType> {
  @override
  final typeId = 4;

  @override
  HistoryType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return HistoryType.created;
      case 1:
        return HistoryType.edited;
      case 2:
        return HistoryType.deleted;
      case 3:
        return HistoryType.started;
      case 4:
        return HistoryType.cancelled;
      case 5:
        return HistoryType.done;
      case 6:
        return HistoryType.undone;
      default:
        return HistoryType.created;
    }
  }

  @override
  void write(BinaryWriter writer, HistoryType obj) {
    switch (obj) {
      case HistoryType.created:
        writer.writeByte(0);
      case HistoryType.edited:
        writer.writeByte(1);
      case HistoryType.deleted:
        writer.writeByte(2);
      case HistoryType.started:
        writer.writeByte(3);
      case HistoryType.cancelled:
        writer.writeByte(4);
      case HistoryType.done:
        writer.writeByte(5);
      case HistoryType.undone:
        writer.writeByte(6);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HistoryTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TargetKindAdapter extends TypeAdapter<TargetKind> {
  @override
  final typeId = 5;

  @override
  TargetKind read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TargetKind.type;
      case 1:
        return TargetKind.category;
      case 2:
        return TargetKind.character;
      default:
        return TargetKind.type;
    }
  }

  @override
  void write(BinaryWriter writer, TargetKind obj) {
    switch (obj) {
      case TargetKind.type:
        writer.writeByte(0);
      case TargetKind.category:
        writer.writeByte(1);
      case TargetKind.character:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TargetKindAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class HistoryEventAdapter extends TypeAdapter<HistoryEvent> {
  @override
  final typeId = 6;

  @override
  HistoryEvent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0, field1, field2, field3, field4, field5;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        case 2:
          field2 = reader.read();
        case 3:
          field3 = reader.read();
        case 4:
          field4 = reader.read();
        case 5:
          field5 = reader.read();
        default:
          reader.read();
      }
    }
    return HistoryEvent(
      id: field0 as String,
      type: field1 as HistoryType,
      kind: field2 as TargetKind,
      targetId: field3 as String,
      targetName: field4 as String,
      timestamp: field5 as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, HistoryEvent obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.kind)
      ..writeByte(3)
      ..write(obj.targetId)
      ..writeByte(4)
      ..write(obj.targetName)
      ..writeByte(5)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HistoryEventAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
