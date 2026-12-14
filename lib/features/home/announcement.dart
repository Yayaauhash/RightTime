import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

@immutable
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.details,
    required this.category,
    required this.publishedAt,
    required this.icon,
    this.isImportant = false,
  });

  final String id;
  final String title;
  final String details;
  final String category;
  final String publishedAt;
  final IconData icon;
  final bool isImportant;

  factory Announcement.fromMap(String id, Map<String, dynamic> data) {
    final category = data['category'] as String? ?? 'Komunitas';
    return Announcement(
      id: id,
      title: data['title'] as String? ?? '',
      details: data['details'] as String? ?? '',
      category: category,
      publishedAt: _relativeTime(data['createdAt']),
      icon: _iconForCategory(category),
      isImportant: data['isImportant'] as bool? ?? false,
    );
  }

  static IconData _iconForCategory(String category) => switch (category) {
        'Kampus' => Icons.campaign_outlined,
        'Pendidikan' => Icons.menu_book_outlined,
        _ => Icons.volunteer_activism_outlined,
      };

  static String _relativeTime(Object? value) {
    final date = switch (value) {
      Timestamp value => value.toDate(),
      DateTime value => value,
      String value => DateTime.tryParse(value),
      _ => null,
    };
    if (date == null) return 'Baru saja';

    final difference = DateTime.now().difference(date);
    if (difference.isNegative || difference.inMinutes < 1) return 'Baru saja';
    if (difference.inMinutes < 60) return '${difference.inMinutes} menit lalu';
    if (difference.inHours < 24) return '${difference.inHours} jam lalu';
    if (difference.inDays == 1) return 'Kemarin';
    return '${date.day}/${date.month}/${date.year}';
  }
}

@immutable
class AnnouncementDraft {
  const AnnouncementDraft({required this.title, required this.details});

  final String title;
  final String details;
}
