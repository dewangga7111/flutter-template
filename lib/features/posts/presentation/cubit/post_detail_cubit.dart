import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_post.dart';
import 'post_detail_state.dart';

class PostDetailCubit extends Cubit<PostDetailState> {
  final GetPost getPost;

  PostDetailCubit({required this.getPost}) : super(PostDetailInitial());

  Future<void> loadPostDetail(int postId) async {
    emit(PostDetailLoading());

    final result = await getPost(PostParams(id: postId));

    result.fold(
      (failure) => emit(PostDetailError(message: failure.message)),
      (post) => emit(PostDetailLoaded(post: post)),
    );
  }
}
