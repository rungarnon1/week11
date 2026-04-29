import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // สำหรับ kIsWeb
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'room_list.dart'; // เพื่อดึง baseUrl มาใช้

class AddRoomPage extends StatefulWidget {
  const AddRoomPage({super.key});

  @override
  State<AddRoomPage> createState() => _AddRoomPageState();
}

class _AddRoomPageState extends State<AddRoomPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  XFile? _pickedFile; 
  Uint8List? _webImage; // สำหรับแสดงผลบน Web
  final picker = ImagePicker();

  // ฟังก์ชันเลือกรูปภาพ
  Future<void> _pickImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      var f = await image.readAsBytes();
      setState(() {
        _webImage = f;
        _pickedFile = image;
      });
    }
  }

  // ฟังก์ชันส่งข้อมูล
  Future<void> _saveRoom() async {
    if (_nameController.text.isEmpty || _capacityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณากรอกข้อมูลให้ครบถ้วน")),
      );
      return;
    }

    try {
      // ใช้ baseUrl จาก room_list.dart
      var request = http.MultipartRequest('POST', Uri.parse("${baseUrl}add_room.php"));
      
      request.fields['room_name'] = _nameController.text;
      request.fields['capacity'] = _capacityController.text;
      request.fields['location'] = _locationController.text;

      if (_pickedFile != null) {
        if (kIsWeb) {
          // ถ้าเป็น Web ส่งแบบ Bytes
          request.files.add(http.MultipartFile.fromBytes(
            'image',
            _webImage!,
            filename: _pickedFile!.name,
          ));
        } else {
          // ถ้าเป็น Mobile ส่งแบบ Path
          request.files.add(await http.MultipartFile.fromPath('image', _pickedFile!.path));
        }
      }

      var response = await request.send();

      if (response.statusCode == 200) {
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        throw Exception("Failed to upload");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("เกิดข้อผิดพลาด: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("เพิ่มห้องประชุมใหม่")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey),
                ),
                child: _webImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo, size: 50),
                          Text("คลิกเพื่อเลือกรูปภาพห้อง"),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(_webImage!, fit: BoxFit.cover),
                      ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "ชื่อห้องประชุม", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _capacityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "ความจุ (คน)", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: "สถานที่/ชั้น", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                onPressed: _saveRoom,
                child: const Text("บันทึกข้อมูล", style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}