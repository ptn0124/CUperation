// lib/screens/main_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import '../room.dart';
import '../widgets/room_card.dart';
import 'room_creating_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // 1. 기존 더미 데이터를 모두 지우고 빈 리스트로 시작
  final List<Room> rooms = [];

  // 2. 가격 정보도 빈 상태로 시작
  final Map<String, int> roomDebts = {};

  // 3. 가격 분담 방식도 빈 리스트
  final Map<String, String> roomPaymentMethods = {};

  // 총 합계 계산
  int get totalDebt {
    if (roomDebts.isEmpty) return 0;
    return roomDebts.values.fold(0, (prev, element) => prev + element);
  }

  // 숫자 포맷터
  String formatCurrency(int amount) {
    return NumberFormat('#,###').format(amount);
  }

  // [중요] 방 만들기 페이지로 갔다가 데이터를 받아오는 함수
  Future<void> _goCreateRoom() async {
    // 1. [보낼 때] Room 객체의 identity(시간)를 맵에 담아 보냄
    List<Map<String, dynamic>> currentJoinedRooms = rooms.map((r) {
      int current = 1;
      String total = '4';

      try {
        if (r.person.contains('/')) {
          List<String> parts = r.person.split('/');
          current = int.tryParse(parts[0]) ?? 1;
          total = parts.length > 1 ? parts[1] : '4';
        }
      } catch (e) {
        print('Error parsing: $e');
      }

      return {
        'title': r.title,
        'price': roomDebts[r.title] ?? 0,
        'currentMember': current,
        'totalMember': total,
        'time': r.identity, // [수정] identity에 저장된 시간 정보를 보냄
      };
    }).toList();

    // 2. 페이지 이동
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoomCreatingPage(
          joinedRoomsData: currentJoinedRooms,
        ),
      ),
    );

    // 3. [받을 때] 받아온 시간 정보를 identity 필드에 저장
    if (result != null && result is List) {
      setState(() {
        rooms.clear();
        roomDebts.clear();

        for (var item in result) {
          String title = item['title'] ?? '제목 없음';
          int price = item['price'] ?? 0;
          int current = item['currentMember'] ?? 1;
          String total = item['totalMember']?.toString() ?? '4';

          // [추가] 시간 정보 가져오기
          String time = item['time'] ?? '시간 미정';

          rooms.add(
            Room(
              title: title,
              identity: time, // [핵심] 'participant' 대신 시간을 저장
              person: '$current/$total',
            ),
          );

          roomDebts[title] = price;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: _goCreateRoom,
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          _buildHeader(),
          const Divider(height: 1, color: Colors.grey),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '현재 총 금액',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  _buildPaymentSummaryCard(),

                  const SizedBox(height: 30),

                  const Text(
                    '참여 중인 방 목록',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  // 방이 없을 때 안내 문구 표시
                  if (rooms.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 50),
                      child: Center(
                        child: Text(
                          "참여 중인 방이 없습니다.\n+ 버튼을 눌러 방을 추가해보세요!",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    _buildRoomGrid(context),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 120,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 로고 이미지
            SvgPicture.asset(
              'assets/icons/CUperation.svg',
              width: 100,
            ),
            const SizedBox(width: 20),
            // 로고 텍스트
            const Text(
              'CUperation',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 40,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSummaryCard() {
  // Container 대신 Card를 사용합니다. <<< 이거 개빡돌아서 Card로 바꿈
  return Card(
    color: Colors.white,
    surfaceTintColor: Colors.white, // 색상 왜곡 방지
    elevation: 2, // 아래쪽 RoomCard와 똑같은 높이값 부여
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.all(20), // Card 내부 여백
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '총액',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 5),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₩ ${formatCurrency(totalDebt)}',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 169, 205, 56),
                ),
              ),
            ],
          ),
          if (rooms.isNotEmpty) ...[
            const SizedBox(height: 15),
            Divider(color: Colors.grey[300], thickness: 1),
            const SizedBox(height: 10),
            ...rooms.map((room) {
              int debt = roomDebts[room.title] ?? 0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        room.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '₩ ${formatCurrency(debt)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    ),
  );
}

  Widget _buildRoomGrid(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double w = constraints.maxWidth;
        int crossAxisCount = 1;
        if (w >= 1200)
          crossAxisCount = 4;
        else if (w >= 900)
          crossAxisCount = 3;
        else if (w >= 600)
          crossAxisCount = 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rooms.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 300 / 250,
          ),
          itemBuilder: (context, index) {
            return Theme(
              data: Theme.of(context).copyWith(
                // [수정] CardTheme -> CardThemeData 로 변경
                cardTheme: CardThemeData(
                  color: Colors.white,
                  surfaceTintColor: Colors.white, // 푸른빛을 만드는 범인을 흰색으로 덮어버림
                  elevation: 2, // 그림자 농도 조절 (필요시)
                ),
              ),
              child: RoomCard(room: rooms[index]),
            );
          },
        );
      },
    );
  }
}