import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../env.dart';

class MagicSlidesException implements Exception {
  final String message;
  MagicSlidesException(this.message);

  @override
  String toString() => message;
}

class MagicSlidesConfig {
  final String topic;
  final String template;
  final String language;
  final int slideCount;
  final bool aiImages;
  final bool imageForEachSlide;
  final bool googleImage;
  final bool googleText;
  final String model;
  final String? presentationFor;
  final String? watermarkWidth;
  final String? watermarkHeight;
  final String? watermarkBrandUrl;
  final String? watermarkPosition;

  MagicSlidesConfig({
    required this.topic,
    required this.template,
    required this.language,
    required this.slideCount,
    required this.aiImages,
    required this.imageForEachSlide,
    required this.googleImage,
    required this.googleText,
    required this.model,
    this.presentationFor,
    this.watermarkWidth,
    this.watermarkHeight,
    this.watermarkBrandUrl,
    this.watermarkPosition,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'topic': topic,
      'email': Env.magicSlidesEmail,
      'accessId': Env.magicSlidesAccessId,
      'template': template,
      'language': language,
      'slideCount': slideCount,
      'aiImages': aiImages,
      'imageForEachSlide': imageForEachSlide,
      'googleImage': googleImage,
      'googleText': googleText,
      'model': model,
    };

    if (presentationFor != null && presentationFor!.isNotEmpty) {
      map['presentationFor'] = presentationFor;
    }

    if ((watermarkWidth ?? watermarkHeight ?? watermarkBrandUrl ?? watermarkPosition) != null) {
      map['watermark'] = {
        if (watermarkWidth != null && watermarkWidth!.isNotEmpty)
          'width': watermarkWidth,
        if (watermarkHeight != null && watermarkHeight!.isNotEmpty)
          'height': watermarkHeight,
        if (watermarkBrandUrl != null && watermarkBrandUrl!.isNotEmpty)
          'brandURL': watermarkBrandUrl,
        if (watermarkPosition != null && watermarkPosition!.isNotEmpty)
          'position': watermarkPosition,
      };
    }

    return map;
  }
}

class MagicSlidesApi {
  static const _baseUrl =
      'https://api.magicslides.app/public/api/ppt_from_topic';

  static Future<String> generatePresentation(MagicSlidesConfig config) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
        },
        body: jsonEncode(config.toJson()),
      );

      if (response.statusCode != 200) {
        throw MagicSlidesException(
          'API error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final success = data['success'] == true;

      if (!success) {
        throw MagicSlidesException(data['message']?.toString() ?? 'Unknown error');
      }

      final url = data['data']?['url']?.toString();
      if (url == null || url.isEmpty) {
        throw MagicSlidesException('No URL returned from API');
      }

      return url;
    } on SocketException {
      throw MagicSlidesException('No internet connection');
    } catch (e) {
      if (e is MagicSlidesException) rethrow;
      throw MagicSlidesException('Something went wrong');
    }
  }
}
