import 'package:flutter/material.dart';
import 'package:flutter_booking/room_list.dart';

// 🔹 import หน้าอื่น (ไฟล์ที่ใช้ในระบบ)
import 'login.dart';

// 🔹 หน้า HomePage (หน้าแรกของแอป)
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //////////////////////////////////////////////////////////
      // 🔸 AppBar = แถบด้านบนของแอป
      //////////////////////////////////////////////////////////
      appBar: AppBar(title: const Text('หน้าแรก')),

      //////////////////////////////////////////////////////////
      // 🔸 Drawer Menu = เมนูด้านซ้าย (Slide จากซ้าย)
      //////////////////////////////////////////////////////////
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero, // ลบช่องว่างด้านบน
          children: [
            ////////////////////////////////////////////////////
            // 🔹 Header (แสดงข้อมูลผู้ใช้)
            ////////////////////////////////////////////////////
            const UserAccountsDrawerHeader(
              accountName: Text('Aj YAO'), // ชื่อผู้ใช้
              accountEmail: Text('aj@example.com'), // อีเมล
              currentAccountPicture: CircleAvatar(
                child: Icon(Icons.person), // รูปโปรไฟล์
              ),
            ),

            ////////////////////////////////////////////////////
            // 🔹 เมนู: หน้าแรก
            ////////////////////////////////////////////////////
            ListTile(
              leading: const Icon(Icons.home), // ไอคอน
              title: const Text('หน้าแรก'), // ข้อความ
              onTap: () {
                Navigator.pop(context); // ปิด Drawer
                // 👉 ไม่ต้อง push เพราะอยู่หน้า Home อยู่แล้ว
              },
            ),

            ////////////////////////////////////////////////////
            // 🔹 เมนู: เข้าสู่ระบบ (Login Page)
            ////////////////////////////////////////////////////
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('เข้าสู่ระบบ'),
              onTap: () {
                Navigator.pop(context); // ปิด Drawer ก่อน

                // 🔸 ไปหน้า Login
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
            ),

            ////////////////////////////////////////////////////
            // 🔹 เมนู: รายการสินค้า
            ////////////////////////////////////////////////////
            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text('รายการห้องประชุม'),
              onTap: () {
                Navigator.pop(context); // ปิด Drawer ก่อน

                // 🔸 เปิดหน้า Product List แบบเต็มหน้า
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RoomList(
                      name: 'สินค้าทั้งหมด', // ส่งค่าไปแสดง
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),

      //////////////////////////////////////////////////////////
      // 🔥 Body = เนื้อหาหลักของหน้า
      // 👉 กำหนดให้แสดง "รายการสินค้า" ทันทีเมื่อเข้าแอป
      //////////////////////////////////////////////////////////
      body: const RoomList(
        name: 'สินค้าทั้งหมด', // ส่งค่าไปให้หน้า ProductList
      ),
    );
  }
}
