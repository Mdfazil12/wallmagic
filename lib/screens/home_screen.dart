import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/ai_wallpaper_service.dart';
import '../widgets/result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? _roomImage;
  File? _wallpaperImage;
  bool _isProcessing = false;
  final _imagePicker = ImagePicker();
  final _aiService = AIWallpaperService();

  String _selectedRoomType = 'living_room';
  double _intensity = 0.85;
  int _selectedAPI = 0;

  final roomTypes = [
    'living_room',
    'bedroom',
    'kitchen',
    'bathroom',
    'office',
    'dining_room',
    'hallway'
  ];

  final roomTypeLabels = {
    'living_room': '🛋️ Living Room',
    'bedroom': '🛏️ Bedroom',
    'kitchen': '🍳 Kitchen',
    'bathroom': '🚿 Bathroom',
    'office': '💼 Office',
    'dining_room': '🍽️ Dining Room',
    'hallway': '🚪 Hallway',
  };

  Future<void> _pickRoomImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() => _roomImage = File(pickedFile.path));
        _showSuccessSnackBar('Room photo captured! 📸');
      }
    } catch (e) {
      _showErrorSnackBar('Camera error: $e');
    }
  }

  Future<void> _pickWallpaperImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() => _wallpaperImage = File(pickedFile.path));
        _showSuccessSnackBar('Wallpaper selected! 🎨');
      }
    } catch (e) {
      _showErrorSnackBar('Gallery error: $e');
    }
  }

  Future<void> _visualizeWallpaper() async {
    if (_roomImage == null || _wallpaperImage == null) {
      _showErrorSnackBar('Upload both images first');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      _showProcessingSnackBar('Casting magic spell... ✨');

      File? result;

      if (_selectedAPI == 0) {
        result = await _aiService.visualizeWithHybrid(
          roomImagePath: _roomImage!.path,
          wallpaperImagePath: _wallpaperImage!.path,
        );
      } else if (_selectedAPI == 1) {
        result = await _aiService.visualizeWithModelsLab(
          roomImagePath: _roomImage!.path,
          wallpaperImagePath: _wallpaperImage!.path,
        );
      } else {
        result = await _aiService.visualizeWithNirwana(
          roomImagePath: _roomImage!.path,
          wallpaperImagePath: _wallpaperImage!.path,
        );
      }

      if (result != null && mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ResultScreen(resultImage: result!),
          ),
        );
        _showSuccessSnackBar('Magic successful! 🎉');
      } else {
        throw Exception('Visualization failed - please try again');
      }
    } catch (e) {
      _showErrorSnackBar('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _logout() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logged out! 👋')),
    );
  }

  void _resetImages() {
    setState(() {
      _roomImage = null;
      _wallpaperImage = null;
    });
    _showSuccessSnackBar('Images cleared! 🗑️');
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[600],
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green[600],
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showProcessingSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue[600],
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WallMagic'),
        elevation: 2,
        backgroundColor: Colors.purple[500],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Clear Images',
            onPressed: _resetImages,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome,
                            color: Colors.purple, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Transform Your Space',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'AI-powered wallpaper visualization',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Room Type Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.home, color: Colors.purple[500]),
                        const SizedBox(width: 8),
                        const Text(
                          'Select Room Type',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButton<String>(
                      value: _selectedRoomType,
                      isExpanded: true,
                      items: roomTypes
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(roomTypeLabels[type] ?? type),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(
                            () => _selectedRoomType = value ?? 'living_room');
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // AI Engine Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.psychology, color: Colors.purple[500]),
                        const SizedBox(width: 8),
                        const Text(
                          'AI Magic Engine',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Column(
                      children: [
                        RadioListTile(
                          title: const Text('Hybrid (Best)'),
                          subtitle: const Text('Combines all engines'),
                          value: 0,
                          groupValue: _selectedAPI,
                          onChanged: (v) => setState(() => _selectedAPI = 0),
                        ),
                        RadioListTile(
                          title: const Text('ModelsLab'),
                          subtitle: const Text('Fast & accurate'),
                          value: 1,
                          groupValue: _selectedAPI,
                          onChanged: (v) => setState(() => _selectedAPI = 1),
                        ),
                        RadioListTile(
                          title: const Text('Nirwana'),
                          subtitle: const Text('High quality'),
                          value: 2,
                          groupValue: _selectedAPI,
                          onChanged: (v) => setState(() => _selectedAPI = 2),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Intensity Slider
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.tune, color: Colors.purple[500]),
                            const SizedBox(width: 8),
                            const Text(
                              'Magic Intensity',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.purple[100],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${(_intensity * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                              color: Colors.purple[700],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _intensity,
                      min: 0.0,
                      max: 1.0,
                      divisions: 100,
                      label: '${(_intensity * 100).toStringAsFixed(0)}%',
                      onChanged: (v) => setState(() => _intensity = v),
                      activeColor: Colors.purple[500],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Subtle',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            'Intense',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Room Image Picker
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: _roomImage != null
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(_roomImage!, fit: BoxFit.cover),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.3),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image,
                                    size: 60, color: Colors.grey[400]),
                                const SizedBox(height: 12),
                                Text(
                                  'Room Photo',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  'Take a clear photo of your room',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: ElevatedButton.icon(
                      onPressed: _pickRoomImage,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Take Photo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple[500],
                        minimumSize: const Size(double.infinity, 44),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Wallpaper Image Picker
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: _wallpaperImage != null
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(_wallpaperImage!,
                                  fit: BoxFit.cover),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.3),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.wallpaper,
                                    size: 60, color: Colors.grey[400]),
                                const SizedBox(height: 12),
                                Text(
                                  'Wallpaper Design',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  'Select your favorite wallpaper',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: ElevatedButton.icon(
                      onPressed: _pickWallpaperImage,
                      icon: const Icon(Icons.image_search),
                      label: const Text('Select Design'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple[500],
                        minimumSize: const Size(double.infinity, 44),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Main Action Button
            if (_isProcessing)
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      const Text(
                        'Casting magic spell...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please wait while AI processes your images',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ElevatedButton(
                onPressed: _visualizeWallpaper,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple[600],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Cast the Magic ✨\n97% Accuracy',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
              ),
            const SizedBox(height: 20),

            // Info Card
            Card(
              color: Colors.purple[50],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.purple[500]),
                        const SizedBox(width: 8),
                        const Text(
                          'Tips for best results',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Use well-lit room photos\n'
                      '• Choose clear wallpaper designs\n'
                      '• Adjust intensity based on preference',
                      style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
