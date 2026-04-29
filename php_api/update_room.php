<?php
header("Access-Control-Allow-Origin: *");
include 'condb.php'; 

$id = $_POST['id'];
$room_name = $_POST['room_name'];
$capacity = $_POST['capacity'];
$location = $_POST['location'];

try {
    if (isset($_FILES['image']) && $_FILES['image']['error'] == 0) {
        // กรณีมีการเปลี่ยนรูปใหม่
        $target_dir = "images/";
        $extension = pathinfo($_FILES["image"]["name"], PATHINFO_EXTENSION);
        $image_name = time() . "_" . uniqid() . "." . $extension;
        move_uploaded_file($_FILES["image"]["tmp_name"], $target_dir . $image_name);

        $sql = "UPDATE rooms SET room_name=?, capacity=?, location=?, image=? WHERE id=?";
        $stmt = $conn->prepare($sql);
        $stmt->execute([$room_name, $capacity, $location, $image_name, $id]);
    } else {
        // กรณีไม่เปลี่ยนรูป
        $sql = "UPDATE rooms SET room_name=?, capacity=?, location=? WHERE id=?";
        $stmt = $conn->prepare($sql);
        $stmt->execute([$room_name, $capacity, $location, $id]);
    }
    echo json_encode(["status" => "success"]);
} catch (Exception $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>