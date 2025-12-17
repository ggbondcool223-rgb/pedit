import 'dart:io';
import 'package:flutter/material.dart';

class OverlayItem {
  final String id;
  final String type;
  final Offset position;
  final double scale;
  final String? emoji;
  final String? text;
  final File? imageFile;
  final Color? textColor;
  final double? textSize;

  OverlayItem({
    required this.id,
    required this.type,
    required this.position,
    this.scale = 1.0,
    this.emoji,
    this.text,
    this.imageFile,
    this.textColor,
    this.textSize,
  });

  OverlayItem copyWith({
    String? id,
    String? type,
    Offset? position,
    double? scale,
    String? emoji,
    String? text,
    File? imageFile,
    Color? textColor,
    double? textSize,
  }) {
    return OverlayItem(
      id: id ?? this.id,
      type: type ?? this.type,
      position: position ?? this.position,
      scale: scale ?? this.scale,
      emoji: emoji ?? this.emoji,
      text: text ?? this.text,
      imageFile: imageFile ?? this.imageFile,
      textColor: textColor ?? this.textColor,
      textSize: textSize ?? this.textSize,
    );
  }
}

