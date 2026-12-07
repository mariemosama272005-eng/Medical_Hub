import 'package:flutter/material.dart';

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.route,
  });

  final String id;
  final String title;
  final String subtitle;
  final DateTime time;
  final IconData icon;
  final String route;
}