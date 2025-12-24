import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/exceptions.dart';
import '../models/post_model.dart';

abstract class PostLocalDataSource {
  Future<List<PostModel>> getCachedPosts();
  Future<void> cachePosts(List<PostModel> posts);
}

class PostLocalDataSourceImpl implements PostLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const cachedPostsKey = 'CACHED_POSTS';

  PostLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<PostModel>> getCachedPosts() {
    final jsonString = sharedPreferences.getString(cachedPostsKey);
    if (jsonString != null) {
      final List<dynamic> jsonList = json.decode(jsonString);
      return Future.value(
        jsonList.map((json) => PostModel.fromJson(json)).toList(),
      );
    } else {
      throw CacheException('No cached posts found');
    }
  }

  @override
  Future<void> cachePosts(List<PostModel> posts) {
    final jsonString = json.encode(
      posts.map((post) => post.toJson()).toList(),
    );
    return sharedPreferences.setString(cachedPostsKey, jsonString);
  }
}
