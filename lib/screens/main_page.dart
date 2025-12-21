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
  final List<Room> rooms = [];
  // roomDebts는 항상 '전체 금액'을 저장합니다.
  final Map<String, int> roomDebts = {};

  // [추가] 실질적으로 내가 내야 할 금액 계산 함수
  int _calculateMyShare(Room room) {
    int totalPrice = roomDebts[room.title] ?? 0;

    if (room.paymentMethod == "N빵") {
      // "2/4" 형태에서 뒤의 총원(4)을 가져옴
      try {
        // person 문자열이 "현재/총원" 형식이므로 '/' 기준으로 자름
        int totalMembers = int.parse(room.person.split('/')[1]);
        if (totalMembers == 0) return totalPrice; // 0으로 나누기 방지

        // 반올림하여 계산 (소수점 제거)
        return (totalPrice / totalMembers).round();
      } catch (e) {
        return totalPrice; // 파싱 에러시 전체 금액 리턴
      }
    } else {
      // 가위바위보는 원래 가격 그대로 (내가 걸렸다고 가정하거나, 전체 판돈 표시)
      return totalPrice;
    }
  }

  // [수정] 총 합계 계산 (계산된 내 몫의 합)
  int get totalDebt {
    int sum = 0;
    for (var room in rooms) {
      sum += _calculateMyShare(room);
    }
    return sum;
  }

  String formatCurrency(int amount) {
    return NumberFormat('#,###').format(amount);
  }

  Future<void> _goCreateRoom() async {
    // 1. [보낼 때] paymentMethod 포함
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
        'time': r.identity,
        'paymentMethod': r.paymentMethod, // [추가] 결제 방식 전달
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

    // 3. [받을 때] paymentMethod 받아서 객체 생성
    if (result != null && result is List) {
      setState(() {
        rooms.clear();
        roomDebts.clear();

        for (var item in result) {
          String title = item['title'] ?? '제목 없음';
          int price = item['price'] ?? 0;
          int current = item['currentMember'] ?? 1;
          String total = item['totalMember']?.toString() ?? '4';
          String time = item['time'] ?? '시간 미정';
          String method = item['paymentMethod'] ?? 'N빵'; // [추가] 없으면 N빵

          rooms.add(
            Room(
              title: title,
              identity: time,
              person: '$current/$total',
              paymentMethod: method, // [추가] 저장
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
                    '내야 할 총 금액 (예상)', // 문구 수정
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
            SvgPicture.asset(
              'assets/icons/CUperation.svg',
              width: 100,
            ),
            const SizedBox(width: 20),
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
    return Card(
      color: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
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
                // [수정] 계산된 금액(_calculateMyShare)을 가져옴
                int displayDebt = _calculateMyShare(room);

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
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
                            const SizedBox(width: 5),
                            // [추가] 결제 방식 표시
                            Text(
                              "(${room.paymentMethod})",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₩ ${formatCurrency(displayDebt)}',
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
                cardTheme: const CardThemeData(
                  color: Colors.white,
                  surfaceTintColor: Colors.white,
                  elevation: 2,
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
