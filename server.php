<?php
$folder = "logs";
if (!is_dir($folder)) {
    mkdir($folder, 0777, true);
}

$data = json_decode(file_get_contents("php://input"), true);

if (isset($data['image'])) {
    $image = $data['image'];

    $rawName = isset($data['name']) ? (string)$data['name'] : 'unknown';
    $safeName = preg_replace('/[^A-Za-z0-9_-]/', '_', trim($rawName));
    $safeName = trim($safeName, '_');
    if ($safeName === '') {
        $safeName = 'unknown';
    }
    $safeName = substr($safeName, 0, 50);

    $image = str_replace('data:image/png;base64,', '', $image);
    $image = str_replace(' ', '+', $image);
    $decodedImage = base64_decode($image);

    $timestamp = date("Y-m-d_H-i-s");
    $uniq = substr(bin2hex(random_bytes(3)), 0, 6);
    $filename = $folder . "/" . $safeName . "_" . $timestamp . "_" . $uniq . ".png";

    if (file_put_contents($filename, $decodedImage)) {
        echo json_encode(["status" => "success", "message" => "Image saved", "file" => $filename]);
    } else {
        echo json_encode(["status" => "error", "message" => "Failed to save image"]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "No image data"]);
}
?>
