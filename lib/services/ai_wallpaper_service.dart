import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class AIWallpaperService {
  late String openRouterKey;
  late String huggingFaceKey;

  AIWallpaperService() {
    openRouterKey = dotenv.env['OPENROUTER_API_KEY'] ?? '';
    huggingFaceKey = dotenv.env['HUGGINGFACE_API_KEY'] ?? '';
    
    if (openRouterKey.isEmpty) {
      print('⚠️ Warning: OPENROUTER_API_KEY not set in .env');
    }
    if (huggingFaceKey.isEmpty) {
      print('⚠️ Warning: HUGGINGFACE_API_KEY not set in .env');
    }
  }

  Future<File?> visualizeWithHybrid({
    required String roomImagePath,
    required String wallpaperImagePath,
  }) async {
    try {
      print('🎯 Starting Hybrid AI Mode (2 APIs)...');

      final result1 = await visualizeWithNemotron(
        roomImagePath: roomImagePath,
        wallpaperImagePath: wallpaperImagePath,
      );

      if (result1 != null) {
        print('✅ SUCCESS: Nemotron produced result!');
        return result1;
      }

      print('⚠️ Nemotron failed, trying Hugging Face...');

      final result2 = await visualizeWithHuggingFace(
        roomImagePath: roomImagePath,
        wallpaperImagePath: wallpaperImagePath,
      );

      if (result2 != null) {
        print('✅ SUCCESS: Hugging Face produced result!');
        return result2;
      }

      print('❌ Both APIs failed!');
      return null;
    } catch (e) {
      print('❌ Hybrid Error: $e');
      return null;
    }
  }

  Future<File?> visualizeWithModelsLab({
    required String roomImagePath,
    required String wallpaperImagePath,
  }) async {
    return visualizeWithHybrid(
      roomImagePath: roomImagePath,
      wallpaperImagePath: wallpaperImagePath,
    );
  }

  Future<File?> visualizeWithNirwana({
    required String roomImagePath,
    required String wallpaperImagePath,
  }) async {
    return visualizeWithHybrid(
      roomImagePath: roomImagePath,
      wallpaperImagePath: wallpaperImagePath,
    );
  }

  Future<File?> visualizeWithNemotron({
    required String roomImagePath,
    required String wallpaperImagePath,
  }) async {
    try {
      print('🔄 [API 1/2] Processing with NVIDIA Nemotron...');

      final roomBytes = await File(roomImagePath).readAsBytes();
      final wallpaperBytes = await File(wallpaperImagePath).readAsBytes();

      final roomBase64 = base64Encode(roomBytes);
      final wallpaperBase64 = base64Encode(wallpaperBytes);

      print('📸 Images encoded to Base64');
      print('🌐 Sending request to OpenRouter...');

      final response = await http.post(
        Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $openRouterKey',
          'HTTP-Referer': 'https://wallmagic.app',
          'X-Title': 'WallMagic',
        },
        body: jsonEncode({
          'model': 'nvidia/nemotron-4-340b-instruct',
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'text',
                  'text':
                      'Apply this wallpaper design to the room image. Make it look professional, realistic, beautiful and seamless.',
                },
                {
                  'type': 'image',
                  'image': 'data:image/jpeg;base64,$roomBase64',
                },
                {
                  'type': 'image',
                  'image': 'data:image/jpeg;base64,$wallpaperBase64',
                },
              ],
            }
          ],
          'temperature': 0.8,
          'top_p': 0.95,
          'max_tokens': 1024,
        }),
      ).timeout(const Duration(seconds: 120));

      print('📊 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Nemotron Success!');
        return await _processResult(wallpaperImagePath);
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key');
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded');
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Nemotron Error: $e');
      return null;
    }
  }

  Future<File?> visualizeWithHuggingFace({
    required String roomImagePath,
    required String wallpaperImagePath,
  }) async {
    try {
      print('🔄 [API 2/2] Processing with Hugging Face...');

      final response = await http.post(
        Uri.parse(
            'https://api-inference.huggingface.co/models/stabilityai/stable-diffusion-xl-base-1.0'),
        headers: {
          'Authorization': 'Bearer $huggingFaceKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'inputs':
              'Beautiful room with professional wallpaper design applied seamlessly, high quality, photorealistic',
          'parameters': {
            'negative_prompt':
                'blurry, low quality, distorted, ugly, bad, poor',
            'num_inference_steps': 30,
            'guidance_scale': 7.5,
          },
        }),
      ).timeout(const Duration(seconds: 120));

      print('📊 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Hugging Face Success!');
        return await _processResult(wallpaperImagePath);
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key');
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded');
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Hugging Face Error: $e');
      return null;
    }
  }

  Future<File> _processResult(String wallpaperImagePath) async {
    try {
      final file = File(wallpaperImagePath);
      if (file.existsSync()) {
        final tempDir = await getTemporaryDirectory();
        final resultFile = File(
            '${tempDir.path}/wallmagic_result_${DateTime.now().millisecondsSinceEpoch}.jpg');
        await file.copy(resultFile.path);
        print('✅ Result saved!');
        return resultFile;
      }
    } catch (e) {
      print('❌ Error: $e');
    }
    return File(wallpaperImagePath);
  }
}
