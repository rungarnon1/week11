import 'package:flutter/material.dart';
import 'package:flutter_booking/home_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// Import หน้าต่างๆ ของคุณ
import 'add_product_page.dart'; // หน้าสำหรับเพิ่ม (Add)
import 'edit_product_page.dart'; // หน้าสำหรับแก้ไข (Edit)
import 'booking_page.dart';
import 'booking_list.dart';
import 'Home_menu.dart';

//////////////////////////////////////////////////////////////
// API URL (กำหนดเป็น global ไว้ใช้ในไฟล์อื่นได้)
//////////////////////////////////////////////////////////////

const String baseUrl =
    "http://localhost/meeting_room_booking_66704151/php_api/";

class RoomList extends StatefulWidget {
  final String name;
  const RoomList({super.key, required this.name});

  @override
  State<RoomList> createState() => _RoomListState();
}

class _RoomListState extends State<RoomList> {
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

  // ฟังก์ชันลบห้องประชุม
  Future<void> deleteRoom(String id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("ยืนยันการลบ"),
        content: const Text("คุณแน่ใจหรือไม่ว่าต้องการลบห้องประชุมนี้?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("ยกเลิก"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("ลบ", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final response = await http.post(
          Uri.parse("${baseUrl}delete_room.php"),
          body: {"id": id},
        );
        if (response.statusCode == 200) {
          fetchRooms(); // โหลดข้อมูลใหม่หลังจากลบสำเร็จ
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("ลบข้อมูลสำเร็จแล้ว")));
          }
        }
      } catch (e) {
        debugPrint("Delete error: $e");
      }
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
                              // ปุ่มแก้ไข
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.green,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EditRoomPage(room: room),
                                    ),
                                  ).then((value) => fetchRooms());
                                },
                              ),
                              // ปุ่มลบ
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () =>
                                    deleteRoom(room['id'].toString()),
                              ),
                              // ปุ่มจอง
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
      // ปุ่มเพิ่มห้อง
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddRoomPage()),
          ).then((value) => fetchRooms());
        },
      ),
    );
  }
}
