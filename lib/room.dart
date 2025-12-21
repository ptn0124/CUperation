import 'package:flutter/foundation.dart';

@immutable
class Room {
  final String title;
  final String identity; // 시간 정보
  final String person;   // "현재/총원"
  final String paymentMethod; // [추가] 결제 방식 (N빵, 가위바위보)

  const Room({
    required this.title,
    required this.identity,
    required this.person,
    required this.paymentMethod, // [추가] 필수 인자
  });
}