import 'package:dio/dio.dart';
import '../model/digimon.dart';

class DigimonApi {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://digimon-api.vercel.app',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  Future<List<Digimon>> fetchAllDigimons() async {
    try {
      final response = await _dio.get('/api/digimon');

      if (response.statusCode == 200) {
        final data = response.data as List<dynamic>;
        return data
            .map((e) => Digimon.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed with status code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<List<Digimon>> fetchDigimonsByName(String name) async {
    final safeName = name.trim().toLowerCase();
    if (safeName.isEmpty) return [];

    try {
      final response = await _dio.get('/api/digimon/name/$safeName');

      if (response.statusCode == 200) {
        final data = response.data as List<dynamic>;
        return data
            .map((e) => Digimon.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Name search failed: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return [];
      }
      throw Exception('Name search network error: ${e.message}');
    } catch (e) {
      throw Exception('Name search unexpected error: $e');
    }
  }
}
