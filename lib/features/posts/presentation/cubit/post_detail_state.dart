import 'package:equatable/equatable.dart';
import '../../domain/entities/post.dart';

abstract class PostDetailState extends Equatable {
  const PostDetailState();

  @override
  List<Object?> get props => [];
}

class PostDetailInitial extends PostDetailState {}

class PostDetailLoading extends PostDetailState {}

class PostDetailLoaded extends PostDetailState {
  final Post post;

  const PostDetailLoaded({required this.post});

  @override
  List<Object?> get props => [post];
}

class PostDetailError extends PostDetailState {
  final String message;

  const PostDetailError({required this.message});

  @override
  List<Object?> get props => [message];
}
