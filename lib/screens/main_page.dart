// lib/screens/main_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../room.dart';
import '../widgets/room_card.dart';
import 'room_creating_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final List<Room> rooms = [
    const Room(title: 'test', identity: 'sans', person: 'juni'),
    const Room(title: 'test2', identity: 'papyrus', person: 'taehwan'),
    const Room(title: 'test2', identity: 'papyrus', person: 'taehwan'),
    const Room(title: 'test2', identity: 'papyrus', person: 'taehwan'),
    const Room(title: 'test2', identity: 'papyrus', person: 'taehwan'),
  ];

  Future<void> _goCreateRoom() async {
    final Room? newRoom = await Navigator.push<Room>(
      context,
      MaterialPageRoute(builder: (_) => const RoomCreatingPage()),
    );

    if (newRoom != null) {
      setState(() {
        rooms.add(newRoom);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: _goCreateRoom,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 120,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset('assets/icons/CUperation.svg'),
                  const SizedBox(width: 30),
                  const Text(
                    'CUperation',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 60,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            // "그리드처럼 깔끔하게" = GridView 권장
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // 화면 폭에 따라 컬럼 수 자동 조절 (데스크톱/창 크기 대응)
                  final double w = constraints.maxWidth;
                  int crossAxisCount = 1;
                  if (w >= 1200) {
                    crossAxisCount = 4;
                  } else if (w >= 900) {
                    crossAxisCount = 3;
                  } else if (w >= 600) {
                    crossAxisCount = 2;
                  }

                  return ScrollConfiguration(
                    behavior: NoScrollbarBehavior(),
                    child: GridView.builder(
                      itemCount: rooms.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 300 / 250, // 기존 카드 비율 유지
                      ),
                      itemBuilder: (context, index) {
                        return RoomCard(room: rooms[index]);
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NoScrollbarBehavior extends ScrollBehavior {
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child; // Scrollbar를 만들지 않음
  }
}
