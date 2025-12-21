import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    home: RoomCreatingPage(),
    debugShowCheckedModeBanner: false,
  ));
}

class RoomCreatingPage extends StatefulWidget {
  const RoomCreatingPage({super.key});

  @override
  _RoomCreatingPageState createState() => _RoomCreatingPageState();
}

class _RoomCreatingPageState extends State<RoomCreatingPage> {
  // 더미 데이터 리스트
  final List<Map<String, dynamic>> _dummyRooms = [
    {
      "title": "아이스크림 같이 사실 분 구함",
      "price": "2,500원",
      "currentMember": 2,
      "totalMember": 3,
      "time": "6:00 PM",
      "isJoined": false,
    },
    {
      "title": "편의점 도시락 2+1 나누실 분",
      "price": "4,500원",
      "currentMember": 1,
      "totalMember": 2,
      "time": "7:30 PM",
      "isJoined": true, // 이미 참여중인 상태
    },
    // 스크롤 테스트를 위한 추가 더미 데이터
    ...List.generate(
      10,
      (index) => {
        "title": "공동 구매 방 ${index + 1}",
        "price": "${(index + 1) * 1000}원",
        "currentMember": 1,
        "totalMember": 4,
        "time": "${(index % 12) + 1}:00 PM",
        "isJoined": false,
      },
    ),
  ];

  // 방 생성 입력 컨트롤러
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _memberController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  @override
  void dispose() {
    // 컨트롤러 메모리 해제
    _titleController.dispose();
    _priceController.dispose();
    _memberController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "CUperation",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: false,
        titleTextStyle: const TextStyle(color: Colors.black, fontSize: 20),
      ),
      backgroundColor: Colors.grey[100],
      
      // 리스트뷰
      body: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: _dummyRooms.length,
        itemBuilder: (context, index) {
          return _buildRoomCard(index);
        },
      ),

      // 우측 하단 플러스 버튼 (모달 창 연결)
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateRoomDialog, // 버튼 클릭 시 모달 함수 호출
        backgroundColor: Colors.blue,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // 방 추가 모달 창 (Dialog)
  void _showCreateRoomDialog() {
    // 입력 필드 초기화
    _titleController.clear();
    _priceController.clear();
    _memberController.clear();
    _timeController.clear();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("새로운 방 만들기"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: "방 제목"),
                ),
                TextField(
                  controller: _priceController,
                  decoration: const InputDecoration(labelText: "가격 (예: 3000원)"),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: _memberController,
                  decoration: const InputDecoration(labelText: "모집 인원 (숫자만)"),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: _timeController,
                  decoration: const InputDecoration(labelText: "시간 (예: 6:00 PM)"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // 취소
              child: const Text("취소", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                // 간단한 유효성 검사
                if (_titleController.text.isEmpty || _memberController.text.isEmpty) {
                  return;
                }
                _addNewRoom();
                Navigator.pop(context); // 모달 닫기
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text("만들기", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // 입력된 데이터로 새 방 추가 로직
  void _addNewRoom() {
    setState(() {
      _dummyRooms.insert(0, {
        "title": _titleController.text,
        "price": _priceController.text,
        "currentMember": 1, // 방장은 자동 참여로 간주하여 1명부터 시작
        "totalMember": int.tryParse(_memberController.text) ?? 2,
        "time": _timeController.text,
        "isJoined": true, // 내가 만든 방이니 자동 참여 상태
      });
    });
  }

  // 참여 / 참여 취소 로직 처리
  void _toggleJoin(int index) {
    setState(() {
      bool isCurrentlyJoined = _dummyRooms[index]['isJoined'];
      int current = _dummyRooms[index]['currentMember'];
      int total = _dummyRooms[index]['totalMember'];

      if (isCurrentlyJoined) {
        // 이미 참여중이면 -> 참여 취소
        _dummyRooms[index]['isJoined'] = false;
        if (current > 0) _dummyRooms[index]['currentMember'] = current - 1;
      } else {
        // 참여 안 한 상태면 -> 참여 하기
        if (current < total) {
          _dummyRooms[index]['isJoined'] = true;
          _dummyRooms[index]['currentMember'] = current + 1;
        } else {
          // (선택사항) 인원이 꽉 찼을 때 스낵바 알림 등 처리 가능
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("모집 인원이 마감되었습니다.")),
          );
        }
      }
    });
  }

  // 개별 방 카드 위젯
  Widget _buildRoomCard(int index) {
    final room = _dummyRooms[index];
    final bool isJoined = room['isJoined'];
    final bool isFull = room['currentMember'] >= room['totalMember'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 좌측 정보 영역
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room['title'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                _buildInfoRow(Icons.attach_money, "가격: ${room['price']}"),
                const SizedBox(height: 4),
                _buildInfoRow(Icons.people,
                    "인원: ${room['currentMember']}/${room['totalMember']}"),
                const SizedBox(height: 4),
                _buildInfoRow(Icons.access_time, "시간: ${room['time']}"),
              ],
            ),
          ),
          
          const SizedBox(width: 10),

          // 우측 참여 버튼
          ElevatedButton(
            onPressed: () => _toggleJoin(index), // 버튼 클릭 시 토글 함수 호출
            style: ElevatedButton.styleFrom(
              // 참여중이면 회색, 참여 가능하면 파란색
              backgroundColor: isJoined ? Colors.grey : Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: Text(
              isJoined ? "참여중" : "참여",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }
}
