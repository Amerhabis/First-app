import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'section.g.dart';

@HiveType(typeId: 3)
class Section extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  int colorValue;

  @HiveField(4)
  String iconName;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime updatedAt;

  @HiveField(7)
  int sortOrder;

  @HiveField(8)
  bool isDefault;

  Section({
    String? id,
    required this.name,
    this.description = '',
    required this.colorValue,
    this.iconName = 'folder',
    DateTime? createdAt,
    DateTime? updatedAt,
    this.sortOrder = 0,
    this.isDefault = false,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Get color from colorValue
  Color get color => Color(colorValue);

  // Set color and update colorValue
  set color(Color newColor) {
    colorValue = newColor.value;
    updatedAt = DateTime.now();
  }

  // Copy with method
  Section copyWith({
    String? id,
    String? name,
    String? description,
    int? colorValue,
    String? iconName,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? sortOrder,
    bool? isDefault,
  }) {
    return Section(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorValue: colorValue ?? this.colorValue,
      iconName: iconName ?? this.iconName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      sortOrder: sortOrder ?? this.sortOrder,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'colorValue': colorValue,
      'iconName': iconName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'sortOrder': sortOrder,
      'isDefault': isDefault,
    };
  }

  // Create from JSON
  factory Section.fromJson(Map<String, dynamic> json) {
    return Section(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      colorValue: json['colorValue'],
      iconName: json['iconName'] ?? 'folder',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      sortOrder: json['sortOrder'] ?? 0,
      isDefault: json['isDefault'] ?? false,
    );
  }

  // Get icon data
  IconData get iconData {
    switch (iconName) {
      case 'work':
        return Icons.work;
      case 'school':
        return Icons.school;
      case 'person':
        return Icons.person;
      case 'health':
        return Icons.health_and_safety;
      case 'shopping':
        return Icons.shopping_cart;
      case 'home':
        return Icons.home;
      case 'favorite':
        return Icons.favorite;
      case 'star':
        return Icons.star;
      case 'bookmark':
        return Icons.bookmark;
      case 'folder':
      default:
        return Icons.folder;
    }
  }

  // Set icon by name
  void setIcon(String newIconName) {
    iconName = newIconName;
    updatedAt = DateTime.now();
  }

  @override
  String toString() {
    return 'Section(id: $id, name: $name, color: ${color.toString()})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Section && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  // Predefined sections
  static List<Section> getDefaultSections() {
    return [
      Section(
        id: 'work',
        name: 'عمل',
        description: 'مهام وتذكيرات متعلقة بالعمل',
        colorValue: Colors.blue.value,
        iconName: 'work',
        isDefault: true,
        sortOrder: 1,
      ),
      Section(
        id: 'study',
        name: 'دراسة',
        description: 'مهام وملاحظات دراسية',
        colorValue: Colors.green.value,
        iconName: 'school',
        isDefault: true,
        sortOrder: 2,
      ),
      Section(
        id: 'personal',
        name: 'شخصي',
        description: 'أمور شخصية ومهام يومية',
        colorValue: Colors.purple.value,
        iconName: 'person',
        isDefault: true,
        sortOrder: 3,
      ),
      Section(
        id: 'health',
        name: 'صحة',
        description: 'تذكيرات صحية وطبية',
        colorValue: Colors.red.value,
        iconName: 'health',
        isDefault: true,
        sortOrder: 4,
      ),
      Section(
        id: 'shopping',
        name: 'تسوق',
        description: 'قوائم التسوق والمشتريات',
        colorValue: Colors.orange.value,
        iconName: 'shopping',
        isDefault: true,
        sortOrder: 5,
      ),
    ];
  }

  // Available colors for sections
  static List<Color> getAvailableColors() {
    return [
      Colors.blue,
      Colors.green,
      Colors.purple,
      Colors.red,
      Colors.orange,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
      Colors.amber,
      Colors.cyan,
      Colors.lime,
      Colors.deepOrange,
      Colors.deepPurple,
      Colors.lightBlue,
      Colors.lightGreen,
      Colors.brown,
    ];
  }

  // Available icons for sections
  static List<Map<String, dynamic>> getAvailableIcons() {
    return [
      {'name': 'folder', 'icon': Icons.folder, 'label': 'مجلد'},
      {'name': 'work', 'icon': Icons.work, 'label': 'عمل'},
      {'name': 'school', 'icon': Icons.school, 'label': 'دراسة'},
      {'name': 'person', 'icon': Icons.person, 'label': 'شخصي'},
      {'name': 'health', 'icon': Icons.health_and_safety, 'label': 'صحة'},
      {'name': 'shopping', 'icon': Icons.shopping_cart, 'label': 'تسوق'},
      {'name': 'home', 'icon': Icons.home, 'label': 'منزل'},
      {'name': 'favorite', 'icon': Icons.favorite, 'label': 'مفضل'},
      {'name': 'star', 'icon': Icons.star, 'label': 'نجمة'},
      {'name': 'bookmark', 'icon': Icons.bookmark, 'label': 'إشارة مرجعية'},
    ];
  }
}

