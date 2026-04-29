<?php
header("Access-Control-Allow-Origin: *");
include 'condb.php';

$id = $_POST['id'];

// ดึงชื่อไฟล์รูปภาพมาลบออกจาก Folder ด้วย
$stmt = $conn->prepare("SELECT image FROM rooms WHERE id = ?");
$stmt->execute([$id]);
$row = $stmt->fetch();
if ($row['image'] != "" && file_exists("images/" . $row['image'])) {
    unlink("images/" . $row['image']);
}

// ลบข้อมูลในฐานข้อมูล
$sql = "DELETE FROM rooms WHERE id = ?";
$stmt = $conn->prepare($sql);

if ($stmt->execute([$id])) {
    echo json_encode(["status" => "success"]);
} else {
    echo json_encode(["status" => "error"]);
}
?>