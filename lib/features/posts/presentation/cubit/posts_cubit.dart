import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_posts.dart';
import 'posts_state.dart';

class PostsCubit extends Cubit<PostsState> {
  final GetPosts getPosts;

  PostsCubit({required this.getPosts}) : super(PostsInitial());

  Future<void> loadPosts() async {
    emit(PostsLoading());

    final result = await getPosts(NoParams());

    result.fold(
      (failure) => emit(PostsError(message: failure.message)),
      (posts) => emit(PostsLoaded(posts: posts)),
    );
  }

  void refresh() {
    loadPosts();
  }
}
