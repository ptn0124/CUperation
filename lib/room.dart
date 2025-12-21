import 'package:flutter/foundation.dart';

@immutable
class Room {
  final String title;
  final String identity;
  final String person;

  const Room({
    required this.title,
    required this.identity,
    required this.person,
  });
}
