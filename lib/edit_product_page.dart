import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // สำหรับ kIsWeb
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'room_list.dart'; // เพื่อดึง baseUrl

class EditRoomPage extends StatefulWidget {
  final Map room; // รับข้อมูลห้องที่จะแก้ไข

  const EditRoomPage({super.key, required this.room});

  @override
  State<EditRoomPage> createState() => _EditRoomPageState();
}

class _EditRoomPageState extends State<EditRoomPage> {
  late TextEditingController _nameController;
  late TextEditingController _capacityController;
  late TextEditingController _locationController;

  XFile? _pickedFile;
  Uint8List? _webImage;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // กำหนดค่าเริ่มต้นจากข้อมูลที่รับมา
    _nameController = TextEditingController(text: widget.room['room_name'].toString());
    _capacityController = TextEditingController(text: widget.room['capacity'].toString());
    _locationController = TextEditingController(text: widget.room['location'].toString());
  }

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

  Future<void> _updateRoom() async {
    if (_nameController.text.isEmpty || _capacityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณากรอกข้อมูลให้ครบถ้วน")),
      );
      return;
    }

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("${baseUrl}update_room.php"),
      );

      // ส่ง ID และข้อมูลที่แก้ไข
      request.fields['id'] = widget.room['id'].toString();
      request.fields['room_name'] = _nameController.text;
      request.fields['capacity'] = _capacityController.text;
      request.fields['location'] = _locationController.text;

      // ถ้ามีการเลือกรูปใหม่ ให้ส่งรูปไปด้วย
      if (_pickedFile != null) {
        if (kIsWeb) {
          request.files.add(http.MultipartFile.fromBytes(
            'image',
            _webImage!,
            filename: _pickedFile!.name,
          ));
        } else {
          request.files.add(await http.MultipartFile.fromPath('image', _pickedFile!.path));
        }
      }

      var response = await request.send();

      if (response.statusCode == 200) {
        if (mounted) {
          Navigator.pop(context, true); // กลับไปหน้าเดิมและสั่ง Refresh
        }
      }
    } catch (e) {
      debugPrint("Update error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("แก้ไขข้อมูลห้องประชุม")),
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
                child: _webImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(_webImage!, fit: BoxFit.cover),
                      )
                    : (widget.room['image'] != null && widget.room['image'] != ""
                        ? Image.network(
                            "${baseUrl}images/${widget.room['image']}",
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.add_a_photo, size: 50)),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "ชื่อห้อง", border: OutlineInputBorder()),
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
              decoration: const InputDecoration(labelText: "สถานที่", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                onPressed: _updateRoom,
                child: const Text("บันทึกการแก้ไข", style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}