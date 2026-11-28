import 'package:flutter/material.dart';

/// One medicine reminder: its name, an optional photo of the medicine,
/// and the daily time its alarm notification should fire.
class MedicineReminder {
  final int id;
  final String name;
  final String? photoPath;
  final TimeOfDay time;

  const MedicineReminder({
    required this.id,
    required this.name,
    required this.time,
    this.photoPath,
  });

  MedicineReminder copyWith({
    String? name,
    String? photoPath,
    TimeOfDay? time,
  }) {
    return MedicineReminder(
      id: id,
      name: name ?? this.name,
      photoPath: photoPath ?? this.photoPath,
      time: time ?? this.time,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'photoPath': photoPath,
        'hour': time.hour,
        'minute': time.minute,
      };

  factory MedicineReminder.fromJson(Map<String, dynamic> json) => MedicineReminder(
        id: json['id'] as int,
        name: json['name'] as String,
        photoPath: json['photoPath'] as String?,
        time: TimeOfDay(hour: json['hour'] as int, minute: json['minute'] as int),
      );
}
