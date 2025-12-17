import 'dart:typed_data';

class WorkEntity {
  final int? id;
  final Uint8List image;
  final String type;
  final String createdAt;
  final String? title;
  final String? tags;

  const WorkEntity({
    this.id,
    required this.image,
    required this.type,
    required this.createdAt,
    this.title,
    this.tags,
  });

  factory WorkEntity.fromMap(Map<String, dynamic> map) {
    return WorkEntity(
      id: map['id'] as int?,
      image: map['image'] as Uint8List,
      type: map['type'] as String,
      createdAt: map['created_at'] as String,
      title: map['title'] as String?,
      tags: map['tags'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'image': image,
      'type': type,
      'created_at': createdAt,
      'title': title,
      'tags': tags,
    };
  }
}

class TemplateEntity {
  final int? id;
  final String name;
  final String category;
  final String thumbnailUrl;
  final String templateData;
  final int usageCount;

  const TemplateEntity({
    this.id,
    required this.name,
    required this.category,
    required this.thumbnailUrl,
    required this.templateData,
    this.usageCount = 0,
  });

  factory TemplateEntity.fromMap(Map<String, dynamic> map) {
    return TemplateEntity(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      thumbnailUrl: map['thumbnail_url'] as String,
      templateData: map['template_data'] as String,
      usageCount: map['usage_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'category': category,
      'thumbnail_url': thumbnailUrl,
      'template_data': templateData,
      'usage_count': usageCount,
    };
  }
}

