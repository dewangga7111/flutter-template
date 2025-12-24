import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../models/post_model.dart';

abstract class PostRemoteDataSource {
  Future<List<PostModel>> getPosts();
  Future<PostModel> getPost(int id);
}

class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final Dio dio;

  PostRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<PostModel>> getPosts() async {
    try {
      final response = await dio.get('/posts');

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = response.data;
        return jsonList.map((json) => PostModel.fromJson(json)).toList();
      } else {
        throw ServerException('Failed to fetch posts');
      }
    } catch (e) {
      throw ServerException('Failed to fetch posts: $e');
    }
  }

  @override
  Future<PostModel> getPost(int id) async {
    try {
      final response = await dio.get('/posts/$id');

      if (response.statusCode == 200) {
        return PostModel.fromJson(response.data);
      } else {
        throw ServerException('Failed to fetch post');
      }
    } catch (e) {
      throw ServerException('Failed to fetch post: $e');
    }
  }
}
