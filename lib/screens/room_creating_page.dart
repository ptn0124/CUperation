import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

void main() {
  runApp(const MaterialApp(
    // 앱 실행 시 바로 방 목록 페이지(MainPage)가 나타납니다.
    home: MainPage(), 
    debugShowCheckedModeBanner: false,
  ));
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // 방 목록 데이터 (유형 및 비율 필드 포함)
  final List<Map<String, dynamic>> _dummyRooms = [
    {
      "title": "아이스크림 같이 사실 분",
      "type": "N빵",
      "ratio": "",
      "price": "2,500원",
      "currentMember": 2,
      "totalMember": 3,
      "time": "6:00 PM",
      "isJoined": false,
    },
    {
      "title": "편의점 도시락 나누실 분",
      "type": "비율 설정",
      "ratio": "1:2",
      "price": "4,500원",
      "currentMember": 1,
      "totalMember": 2,
      "time": "7:30 PM",
      "isJoined": true,
    },
  ];

  // 텍스트 입력 컨트롤러들
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _memberController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _ratioController = TextEditingController();

  String _selectedType = "N빵"; // 모달 내 기본 선택값

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _memberController.dispose();
    _timeController.dispose();
    _ratioController.dispose();
    super.dispose();
  }

  // --- 방 만들기 모달 로직 ---
  void _showCreateRoomDialog() {
    // 입력창 초기화
    _titleController.clear();
    _priceController.clear();
    _memberController.clear();
    _timeController.clear();
    _ratioController.clear();
    _selectedType = "N빵";

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text("새로운 방 만들기"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: _titleController, decoration: const InputDecoration(labelText: "방 제목")),
                    const SizedBox(height: 15),
                    
                    // 유형 선택 드롭다운
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("결제 유형: "),
                        DropdownButton<String>(
                          value: _selectedType,
                          items: ["N빵", "가위바위보", "비율 설정"].map((String value) {
                            return DropdownMenuItem<String>(value: value, child: Text(value));
                          }).toList(),
                          onChanged: (newValue) {
                            setModalState(() {
                              _selectedType = newValue!;
                            });
                          },
                        ),
                      ],
                    ),

                    // '비율 설정'일 때만 나타나는 추가 입력창
                    if (_selectedType == "비율 설정")
                      TextField(
                        controller: _ratioController,
                        decoration: const InputDecoration(labelText: "비율 입력 (예: 1:1:2)", hintText: "1:2"),
                      ),

                    TextField(controller: _priceController, decoration: const InputDecoration(labelText: "가격")),
                    TextField(controller: _memberController, decoration: const InputDecoration(labelText: "모집 인원"), keyboardType: TextInputType.number),
                    TextField(controller: _timeController, decoration: const InputDecoration(labelText: "시간")),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("취소")),
                ElevatedButton(
                  onPressed: () {
                    if (_titleController.text.isNotEmpty) {
                      _addNewRoom();
                      Navigator.pop(context);
                    }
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

  // 새로운 방 리스트에 추가
  void _addNewRoom() {
    setState(() {
      _dummyRooms.insert(0, {
        "title": _titleController.text,
        "type": _selectedType,
        "ratio": _ratioController.text,
        "price": _priceController.text,
        "currentMember": 1,
        "totalMember": int.tryParse(_memberController.text) ?? 2,
        "time": _timeController.text,
        "isJoined": true,
      });
    });
  }

  // 참여 / 참여 취소 토글 로직
  void _toggleJoin(int index) {
    setState(() {
      if (_dummyRooms[index]['isJoined']) {
        _dummyRooms[index]['isJoined'] = false;
        _dummyRooms[index]['currentMember']--;
      } else {
        if (_dummyRooms[index]['currentMember'] < _dummyRooms[index]['totalMember']) {
          _dummyRooms[index]['isJoined'] = true;
          _dummyRooms[index]['currentMember']++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("모집 인원이 마감되었습니다.")),
          );
        }
      }
    });
  }

  // --- 메인 UI 빌드 ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CUperation", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: false,
      ),
      backgroundColor: Colors.grey[100],

      // 우측 하단 고정 플러스 버튼
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateRoomDialog,
        backgroundColor: Colors.blue,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: _dummyRooms.length,
        itemBuilder: (context, index) => _buildRoomCard(index),
      ),
    );
  }

  // 각 방을 보여주는 카드 위젯
  Widget _buildRoomCard(int index) {
    final room = _dummyRooms[index];
    final bool isJoined = room['isJoined'];
    
    // 유형 텍스트 포맷 (비율이 있으면 비율 표시)
    String typeTag = room['type'];
    if (room['type'] == "비율 설정" && room['ratio'].toString().isNotEmpty) {
      typeTag = "비율: ${room['ratio']}";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 왼쪽 정보 영역
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 제목 형식: [유형] 방제목
                Text(
                  "[$typeTag] ${room['title']}",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                _buildInfoRow(Icons.attach_money, "가격: ${room['price']}"),
                const SizedBox(height: 4),
                _buildInfoRow(Icons.people, "인원: ${room['currentMember']}/${room['totalMember']}"),
                const SizedBox(height: 4),
                _buildInfoRow(Icons.access_time, "시간: ${room['time']}"),
              ],
            ),
          ),
          
          const SizedBox(width: 10),

          // 오른쪽 참여/참여중 버튼
          ElevatedButton(
            onPressed: () => _toggleJoin(index),
            style: ElevatedButton.styleFrom(
              backgroundColor: isJoined ? Colors.grey : Colors.blue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: Text(
              isJoined ? "참여중" : "참여",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // 아이콘 + 텍스트 행 헬퍼 함수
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
