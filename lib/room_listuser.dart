import 'package:flutter/material.dart';
import 'package:flutter_booking/home_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// Import หน้าต่างๆ ของคุณ
import 'booking_page.dart';
import 'booking_list.dart';

//////////////////////////////////////////////////////////////
// API URL (กำหนดเป็น global ไว้ใช้ในไฟล์อื่นได้)
//////////////////////////////////////////////////////////////

const String baseUrl =
    "http://localhost/meeting_room_booking_66704151/php_api/";

class RoomList1 extends StatefulWidget {
  final String name;
  const RoomList1({super.key, required this.name});

  @override
  State<RoomList1> createState() => _RoomListState();
}

class _RoomListState extends State<RoomList1> {
  List rooms = [];
  List filteredRooms = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchRooms();
  }

  // ดึงข้อมูลห้องประชุม
  Future<void> fetchRooms() async {
    try {
      final response = await http.get(Uri.parse("${baseUrl}get_rooms.php"));
      if (response.statusCode == 200) {
        setState(() {
          rooms = json.decode(response.body);
          filteredRooms = rooms;
        });
      }
    } catch (e) {
      debugPrint("Error fetching rooms: $e");
    }
  }

  // ค้นหาห้อง
  void searchRoom(String keyword) {
    setState(() {
      filteredRooms = rooms.where((room) {
        final name = room['room_name'].toString().toLowerCase();
        return name.contains(keyword.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Meeting Room Booking"),
        // เพิ่มบรรทัดนี้เพื่อเอาปุ่มย้อนกลับออก
        automaticallyImplyLeading: false,

        actions: [
          Center(child: Text("คุณ: ${widget.name}  ")),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage2()),
            ),
          ),
        ],
      ),
      // ... ส่วน body อื่นๆ คงเดิม ...
      body: Column(
        children: [
          // ช่องค้นหา
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: "ค้นหาชื่อห้อง...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: searchRoom,
            ),
          ),
          // รายการห้อง
          Expanded(
            child: filteredRooms.isEmpty
                ? const Center(child: Text("ไม่มีข้อมูลห้องประชุม"))
                : ListView.builder(
                    itemCount: filteredRooms.length,
                    itemBuilder: (context, index) {
                      final room = filteredRooms[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: ListTile(
                          leading: Image.network(
                            "${baseUrl}images/${room['image']}",
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.image_not_supported),
                          ),
                          title: Text(
                            room['room_name'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "ความจุ: ${room['capacity']} คน\nที่ตั้ง: ${room['location']}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 1. ไอคอนสำหรับดูรายการจอง (เพิ่มเข้ามาใหม่)
                              IconButton(
                                icon: const Icon(
                                  Icons.assignment, // ไอคอนดูรายการจอง
                                  color: Colors.blue,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const BookingList(),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 5),
                              // 2. ปุ่มจอง (คงไว้เหมือนเดิม)
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BookingPage(
                                        room: room,
                                        userName: widget.name,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text("จอง"),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      // นำปุ่ม FloatingActionButton สำหรับเพิ่มห้องออก
    );
  }
}
