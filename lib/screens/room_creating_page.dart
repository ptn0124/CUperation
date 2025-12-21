// lib/screens/room_creating_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class RoomCreatingPage extends StatefulWidget {
  // [수정 1] 외부에서 이미 참여 중인 방 제목 리스트를 받음
  final List<String> joinedRoomTitles;

  const RoomCreatingPage({
    super.key,
    required this.joinedRoomTitles, // 필수 인자로 변경
  });

  @override
  _RoomCreatingPageState createState() => _RoomCreatingPageState();
}

class _RoomCreatingPageState extends State<RoomCreatingPage> {
  // 더미 데이터 리스트 (초기값은 모두 미참여 상태)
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
      "currentMember": 2,
      "totalMember": 2,
      "time": "7:30 PM",
      "isJoined": false, // 초기값은 일단 false로 둠 (initState에서 덮어씌움)
    },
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

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _memberController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  // [추가] 결제 방식을 저장할 변수 (기본값: N빵)
  String _selectedPaymentMethod = "N빵";
  final List<String> _paymentMethods = ["N빵", "가위바위보", "비율"];

  // [수정 2] 페이지가 시작될 때, 받아온 리스트를 보고 상태 동기화
  @override
  void initState() {
    super.initState();

    for (var room in _dummyRooms) {
      // 만약 메인페이지에서 받아온 '참여중인 방 목록'에 이 방 제목이 있다면
      if (widget.joinedRoomTitles.contains(room['title'])) {
        room['isJoined'] = true;

        // 시각적으로 인원수도 +1 해줌 (이미 꽉 차지 않은 경우에만)
        if (room['currentMember'] < room['totalMember']) {
          room['currentMember'] = room['currentMember'] + 1;
        }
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

  void _onWillPop() {
    List<Map<String, dynamic>> joinedRooms = _dummyRooms
        .where((room) => room['isJoined'] == true)
        .map(
          (room) => {
            'title': room['title'],
            'price': _parsePrice(room['price'].toString()),
            'totalMember': room['totalMember'].toString(),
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

  // 직접 방 만들 때 로직 (수정 없음, 동일하게 유지)
  void _createNewRoomAndReturn() {
    final newRoom = {
      'title': _titleController.text,
      'price': int.tryParse(_priceController.text) ?? 0,
      'totalMember': _memberController.text,
      'paymentMethod': _selectedPaymentMethod, // [추가] 선택된 결제 방식 저장
    };

    List<Map<String, dynamic>> joinedRooms = _dummyRooms
        .where((room) => room['isJoined'] == true)
        .map(
          (room) => {
            'title': room['title'],
            'price': _parsePrice(room['price'].toString()),
            'totalMember': room['totalMember'].toString(),
          },
        )
        .toList();

    joinedRooms.add(newRoom);

    Navigator.pop(context, joinedRooms);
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

  // 다이얼로그 및 카드 UI (기존과 동일)
  void _showCreateRoomDialog() {
    _titleController.clear();
    _priceController.clear();
    _memberController.clear();
    _timeController.clear();
    _selectedPaymentMethod = "N빵"; // [추가] 다이얼로그 열 때 초기화

    showDialog(
      context: context,
      builder: (context) {
        // [추가] 다이얼로그 내부 상태 갱신을 위해 StatefulBuilder 사용
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("새로운 방 만들기"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start, // [추가] 정렬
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
                        labelText: "시간 (예: 6:00 PM)",
                      ),
                    ),
                    const SizedBox(height: 20), // [추가] 간격
                    const Text(
                      "지불 방식",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 10), // [추가] 간격
                    // [추가] 결제 방식 선택 버튼 (ChoiceChip)
                    Wrap(
                      spacing: 8.0,
                      children: _paymentMethods.map((method) {
                        final bool isSelected = _selectedPaymentMethod == method;
                        return ChoiceChip(
                          label: Text(method),
                          selected: isSelected,
                          onSelected: (bool selected) {
                            if (selected) {
                              setDialogState(() {
                                _selectedPaymentMethod = method;
                              });
                            }
                          },
                          selectedColor: Colors.blue.withOpacity(0.2),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.blue : Colors.black,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          backgroundColor: Colors.grey[200],
                          side: isSelected
                              ? const BorderSide(color: Colors.blue)
                              : BorderSide.none,
                        );
                      }).toList(),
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
                        _priceController.text.isEmpty) {
                      return;
                    }
                    Navigator.pop(context);
                    _createNewRoomAndReturn();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text("만들기", style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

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