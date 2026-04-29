<?php
include "condb.php";

// รับค่าจาก Flutter
$admin_user = $_POST['username'] ?? '';
$admin_pass = $_POST['password'] ?? '';

// ตรวจสอบจากตาราง admin โดยตรง
$sql = "SELECT * FROM admin WHERE username = :username AND password = :password";

$stmt = $conn->prepare($sql);
$stmt->bindParam(':username', $admin_user);
$stmt->bindParam(':password', $admin_pass);
$stmt->execute();

$admin = $stmt->fetch(PDO::FETCH_ASSOC);

if ($admin) {
    // ล็อกอินสำเร็จ
    echo json_encode([
        "status" => "success",
        "role" => "admin",
        "name" => $admin["name"],
        "username" => $admin["username"]
    ]);
} else {
    // ล็อกอินไม่สำเร็จ
    echo json_encode([
        "status" => "error",
        "message" => "ชื่อผู้ใช้หรือรหัสผ่านแอดมินไม่ถูกต้อง"
    ]);
}
?>