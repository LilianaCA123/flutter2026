import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../services/camera_service.dart';
import '../services/location_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CameraService _cameraService = CameraService();
  final LocationService _locationService = LocationService();

  CameraController? _controller;
  Future<void>? _initializeControllerFuture;

  String direccion = 'Ubicación no obtenida';
  final List<XFile> fotosTomadas = [];

  @override
  void initState() {
    super.initState();
    _inicializarCamara();
  }

  Future<void> _inicializarCamara() async {
    final cameras = await _cameraService.obtenerCamaras();

    if (cameras.isEmpty) return;

    _controller = CameraController(
      cameras.first,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    _initializeControllerFuture = _controller!.initialize();
    setState(() {});
  }

  Future<void> _obtenerDireccion() async {
    final resultado = await _locationService.obtenerDireccion();

    setState(() {
      direccion = resultado;
    });
  }

  Future<void> _tomarFoto() async {
  if (_controller == null || _initializeControllerFuture == null) return;

  await _initializeControllerFuture;

  try {
    final image = await _cameraService.tomarFoto(_controller!);

    setState(() {
      fotosTomadas.add(image);
    });
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error al tomar foto: $e')),
    );
  }
}

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camaraLista =
        _controller != null && _initializeControllerFuture != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cámara y GPS'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
  children: [
    if (camaraLista)
      FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: CameraPreview(_controller!),
            );
          }

          return const SizedBox(
            height: 250,
            child: Center(child: CircularProgressIndicator()),
          );
        },
      )
    else
      const SizedBox(
        height: 250,
        child: Center(child: Text('No hay cámara disponible')),
      ),
    const SizedBox(height: 20),
    Text(
      direccion,
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 20),
    ElevatedButton(
      onPressed: _obtenerDireccion,
      child: const Text('Obtener dirección'),
    ),
    const SizedBox(height: 10),
    ElevatedButton(
      onPressed: _tomarFoto,
      child: const Text('Tomar foto'),
    ),
    const SizedBox(height: 20),
    if (fotosTomadas.isNotEmpty)
      SizedBox(
        height: 120,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: fotosTomadas.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(fotosTomadas[index].path),
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
        ),
      ),
  ],
),
        ),
      ),
    );
  }
}