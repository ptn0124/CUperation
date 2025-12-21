import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class RoomCreatingPage extends StatefulWidget {
  final List<Map<String, dynamic>> joinedRoomsData;

  const RoomCreatingPage({
    super.key,
    required this.joinedRoomsData,
  });

  @override
  _RoomCreatingPageState createState() => _RoomCreatingPageState();
}

class _RoomCreatingPageState extends State<RoomCreatingPage> {
  final List<Map<String, dynamic>> _dummyRooms = [
    {
      "title": "아이스크림 같이 사실 분 구함",
      "price": "2,500원",
      "currentMember": 2,
      "totalMember": 3,
      "time": "18:00",
      "isJoined": false,
      "paymentMethod": "N빵",
    },
    {
      "title": "편의점 도시락 2+1 나누실 분",
      "price": "4,500원",
      "currentMember": 2,
      "totalMember": 2,
      "time": "19:30",
      "isJoined": false,
      "paymentMethod": "N빵",
    },
  ];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _memberController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  String _selectedPaymentMethod = "N빵";
  final List<String> _paymentMethods = ["N빵", "가위바위보"];

  @override
  void initState() {
    super.initState();
    _syncJoinedRooms();
  }

  void _syncJoinedRooms() {
    for (var joinedData in widget.joinedRoomsData) {
      String title = joinedData['title'];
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

      String timeFromMain = joinedData['time'] ?? '시간 미정';
      String methodFromMain = joinedData['paymentMethod'] ?? 'N빵';

      int index = _dummyRooms.indexWhere((room) => room['title'] == title);

      if (index != -1) {
        _dummyRooms[index]['isJoined'] = true;
        _dummyRooms[index]['currentMember'] = currentFromMain;
        _dummyRooms[index]['totalMember'] = totalFromMain;
        _dummyRooms[index]['paymentMethod'] = methodFromMain;
      } else {
        _dummyRooms.insert(0, {
          "title": title,
          "price": "${joinedData['price']}원",
          "currentMember": currentFromMain,
          "totalMember": totalFromMain,
          "time": timeFromMain,
          "isJoined": true,
          "paymentMethod": methodFromMain,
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

  void _onWillPop() {
    List<Map<String, dynamic>> joinedRooms = _dummyRooms
        .where((room) => room['isJoined'] == true)
        .map(
          (room) => {
            'title': room['title'],
            'price': _parsePrice(room['price'].toString()),
            'currentMember': room['currentMember'],
            'totalMember': room['totalMember'].toString(),
            'time': room['time'],
            'paymentMethod': room['paymentMethod'],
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
        _dummyRooms[index]['isJoined'] = false;
        if (_dummyRooms[index]['currentMember'] > 0) {
          _dummyRooms[index]['currentMember']--;
        }
      } else {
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

  void _addNewRoomLocally() {
    final newRoom = {
      'title': _titleController.text,
      'price': "${_priceController.text}원",
      'currentMember': 1,
      'totalMember': int.tryParse(_memberController.text) ?? 4,
      'time': _timeController.text.isEmpty ? "지금" : _timeController.text,
      'paymentMethod': _selectedPaymentMethod,
      'isJoined': true,
    };

    setState(() {
      _dummyRooms.insert(0, newRoom);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("새로운 방이 생성되었습니다."),
        duration: Durations.long2,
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
    _selectedPaymentMethod = "N빵";

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("새로운 방 만들기"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: "방 제목"),
                    ),
                    TextField(
                      controller: _priceController,
                      decoration: const InputDecoration(
                        labelText: "가격 (숫자만 입력)",
                      ),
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
                    const SizedBox(height: 20),
                    const Text(
                      "지불 방식",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8.0,
                      children: _paymentMethods.map((method) {
                        final bool isSelected =
                            _selectedPaymentMethod == method;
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
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          backgroundColor: Colors.grey[200],
                          side: isSelected
                              ? const BorderSide(color: Colors.blue)
                              : BorderSide.none,
                          showCheckmark: false,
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
                        _priceController.text.isEmpty ||
                        _memberController.text.isEmpty) {
                      return;
                    }
                    Navigator.pop(context);
                    _addNewRoomLocally();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                  child: const Text(
                    "만들기",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // [수정] 카드 UI 업데이트: 결제 방식 표시 추가
  Widget _buildRoomCard(int index) {
    final room = _dummyRooms[index];
    final bool isJoined = room['isJoined'] ?? false;
    final int current = room['currentMember'] ?? 0;
    final int total = room['totalMember'] ?? 10;
    final bool isFull = current >= total;

    // 결제 방식 가져오기 (없으면 N빵)
    final String paymentMethod = room['paymentMethod'] ?? "N빵";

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
                  "인원: $current/$total",
                ),
                const SizedBox(height: 4),

                // [수정] 시간과 결제 방식 뱃지를 한 줄에 표시
                Row(
                  children: [
                    _buildInfoRow(Icons.access_time, "시간: ${room['time']}"),
                    const SizedBox(width: 8),
                    // 결제 방식 뱃지
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.blue[100]!),
                      ),
                      child: Text(
                        paymentMethod,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.blue[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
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
