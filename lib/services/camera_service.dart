import 'package:camera/camera.dart';

class CameraService {
  Future<List<CameraDescription>> obtenerCamaras() async {
    return await availableCameras();
  }

  Future<XFile> tomarFoto(CameraController controller) async {
    return await controller.takePicture();
  }
}