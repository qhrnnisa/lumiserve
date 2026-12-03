import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../utils/service_icons.dart';

/// One document in the Firestore `services` collection.
///
/// services/{serviceId}
///   ownerId     : string  (uid of the logged-in user)
///   title       : string
///   description : string
///   iconKey     : string  (key from [ServiceIcons], e.g. "design")
///   colorValue  : int     (ARGB accent colour)
///   createdAt   : timestamp
///   updatedAt   : timestamp
class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.iconKey,
    required this.colorValue,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String title;
  final String description;
  final String iconKey;
  final int colorValue;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory ServiceItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return ServiceItem(
      id: doc.id,
      ownerId: data['ownerId'] as String? ?? '',
      title: data['title'] as String? ?? 'Untitled service',
      description: data['description'] as String? ?? '',
      iconKey: data['iconKey'] as String? ?? ServiceIcons.fallbackKey,
      colorValue: (data['colorValue'] as num?)?.toInt() ??
          ServicePalette.colors.first.toARGB32(),
      createdAt: _toDate(data['createdAt']),
      updatedAt: _toDate(data['updatedAt']),
    );
  }

  static DateTime? _toDate(Object? value) =>
      value is Timestamp ? value.toDate() : null;

  /// Newly added items have no server timestamp yet, so they sort to the top.
  DateTime get sortDate => createdAt ?? DateTime.now();

  Color get color => Color(colorValue);

  IconData get icon => ServiceIcons.iconFor(iconKey);
}
