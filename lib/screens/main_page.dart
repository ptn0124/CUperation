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
    // [수정] 현재 메인 페이지에 있는 방들의 제목 리스트 생성
    List<String> currentJoinedTitles = rooms.map((r) => r.title).toList();

    // 생성자 인자로 제목 리스트 전달
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoomCreatingPage(
          joinedRoomTitles: currentJoinedTitles,
        ),
      ),
    );

    // 결과 처리 로직 (기존과 동일)
    if (result != null && result is List) {
      setState(() {
        rooms.clear();
        roomDebts.clear();

        for (var item in result) {
          String title = item['title'];
          int price = item['price'];
          String totalMember = item['totalMember'];

          rooms.add(
            Room(
              title: title,
              identity: 'participant',
              person: '1/$totalMember',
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
        child: Stack(
          alignment: Alignment.center, // 스택 내부 요소들을 기본적으로 중앙 정렬
          children: [
            // 2. 중앙 로고 및 텍스트 (기존 코드)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/CUperation.svg',
                  width: 100,
                ),
                const SizedBox(width: 20),
              ],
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