// lib/screens/room_creating_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class RoomCreatingPage extends StatefulWidget {
  // [수정] 단순 제목이 아니라, 메인에서 넘어온 방의 '정보(Map)' 리스트를 받음
  final List<Map<String, dynamic>> joinedRoomsData;

  const RoomCreatingPage({
    super.key,
    required this.joinedRoomsData,
  });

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
      "time": "18:00",
      "isJoined": false,
    },
    {
      "title": "편의점 도시락 2+1 나누실 분",
      "price": "4,500원",
      "currentMember": 2,
      "totalMember": 2,
      "time": "19:30",
      "isJoined": false,
    },
  ];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _memberController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // [핵심 로직] 메인 페이지에서 가져온 정보를 현재 리스트에 반영
    _syncJoinedRooms();
  }

  void _syncJoinedRooms() {
    for (var joinedData in widget.joinedRoomsData) {
      String title = joinedData['title'];

      // 안전한 파싱 (이전 답변과 동일)
      int currentFromMain = 1;
      if (joinedData['currentMember'] is int) {
        currentFromMain = joinedData['currentMember'];
      } else if (joinedData['currentMember'] is String) {
        currentFromMain = int.tryParse(joinedData['currentMember']) ?? 1;
      }

      dynamic totalRaw = joinedData['totalMember'];
      int totalFromMain = 4;
      if (totalRaw is int) {
        totalFromMain = totalRaw;
      } else {
        totalFromMain = int.tryParse(totalRaw.toString()) ?? 4;
      }

      // [추가] 메인에서 받아온 시간 정보 (없으면 기본값)
      String timeFromMain = joinedData['time'] ?? '시간 미정';

      int index = _dummyRooms.indexWhere((room) => room['title'] == title);

      if (index != -1) {
        // 기존 방 업데이트
        _dummyRooms[index]['isJoined'] = true;
        _dummyRooms[index]['currentMember'] = currentFromMain;
        _dummyRooms[index]['totalMember'] = totalFromMain;
        // 더미 데이터의 시간은 고정되어 있으므로 굳이 덮어쓰지 않아도 되지만,
        // 확실히 하려면 아래 주석 해제
        // _dummyRooms[index]['time'] = timeFromMain;
      } else {
        // 커스텀 방 복구
        _dummyRooms.insert(0, {
          "title": title,
          "price": "${joinedData['price']}원",
          "currentMember": currentFromMain,
          "totalMember": totalFromMain,
          "time": timeFromMain, // [중요] 저장된 시간 복구
          "isJoined": true,
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _memberController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  // 뒤로 가기 시 호출되는 함수
  void _onWillPop() {
    List<Map<String, dynamic>> joinedRooms = _dummyRooms
        .where((room) => room['isJoined'] == true)
        .map(
          (room) => {
            'title': room['title'],
            'price': _parsePrice(room['price'].toString()),
            'currentMember': room['currentMember'],
            'totalMember': room['totalMember'].toString(),
            'time': room['time'], // [중요] 시간 정보 추가
          },
        )
        .toList();

    Navigator.pop(context, joinedRooms);
  }

  int _parsePrice(String priceStr) {
    String cleanStr = priceStr.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(cleanStr) ?? 0;
  }

  void _toggleJoin(int index) {
    setState(() {
      bool currentStatus = _dummyRooms[index]['isJoined'];
      if (currentStatus) {
        // 참여 취소
        _dummyRooms[index]['isJoined'] = false;
        if (_dummyRooms[index]['currentMember'] > 0) {
          _dummyRooms[index]['currentMember']--;
        }
      } else {
        // 참여 하기
        if (_dummyRooms[index]['currentMember'] <
            _dummyRooms[index]['totalMember']) {
          _dummyRooms[index]['isJoined'] = true;
          _dummyRooms[index]['currentMember']++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("인원이 마감되었습니다.")),
          );
        }
      }
    });
  }

  // [수정] 방 생성 로직: 화면 닫지 않고(Pop 제거), 리스트에 추가만 함
  void _addNewRoomLocally() {
    setState(() {
      // 1. 새 방 객체 생성
      Map<String, dynamic> newRoom = {
        "title": _titleController.text,
        "price": "${_priceController.text}원", // "3000원" 형식
        "currentMember": 1,
        "totalMember": int.tryParse(_memberController.text) ?? 4,
        "time": _timeController.text.isEmpty ? "지금" : _timeController.text,
        "isJoined": true, // 생성 즉시 참여 상태
      };

      // 2. 리스트 최상단에 추가
      _dummyRooms.insert(0, newRoom);
    });

    // 3. 안내 메시지 (선택)
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("새로운 방이 생성되었습니다."),
        duration: Durations.extralong1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _onWillPop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "새로운 방 만들기",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          elevation: 1,
          centerTitle: false,
          titleTextStyle: const TextStyle(color: Colors.black, fontSize: 20),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: _onWillPop,
          ),
        ),
        backgroundColor: Colors.grey[100],
        body: ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: _dummyRooms.length,
          itemBuilder: (context, index) {
            return _buildRoomCard(index);
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showCreateRoomDialog,
          backgroundColor: Colors.white,
          shape: const CircleBorder(),
          child: SvgPicture.asset('assets/icons/AddRoom.svg'),
        ),
      ),
    );
  }

  void _showCreateRoomDialog() {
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
                  decoration: const InputDecoration(labelText: "가격 (숫자만 입력)"),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: _memberController,
                  decoration: const InputDecoration(labelText: "모집 인원"),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: _timeController,
                  decoration: const InputDecoration(
                    labelText: "시간 (HH:MM)",
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("취소", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (_titleController.text.isEmpty ||
                    _priceController.text.isEmpty)
                  return;

                Navigator.pop(context); // 다이얼로그 닫기

                // [수정] 메인으로 나가지 않고 내부 리스트에 추가
                _addNewRoomLocally();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text("만들기", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // _buildRoomCard, _buildInfoRow는 이전과 동일하므로 생략 가능하나 전체 코드 요청 시 포함
  Widget _buildRoomCard(int index) {
    final room = _dummyRooms[index];
    final bool isJoined = room['isJoined'] ?? false;
    final bool isFull =
        (room['currentMember'] ?? 0) >= (room['totalMember'] ?? 10);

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
                _buildInfoRow(
                  Icons.people,
                  "인원: ${room['currentMember']}/${room['totalMember']}",
                ),
                const SizedBox(height: 4),
                _buildInfoRow(Icons.access_time, "시간: ${room['time']}"),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () => _toggleJoin(index),
            style: ElevatedButton.styleFrom(
              backgroundColor: isJoined
                  ? Colors.grey
                  : (isFull ? Colors.red : Colors.blue),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: Text(
              isJoined ? "참여중" : (isFull ? "마감" : "참여"),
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
        Text(text, style: TextStyle(fontSize: 13, color: Colors.grey[800])),
      ],
    );
  }
}
