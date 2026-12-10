import 'package:json_annotation/json_annotation.dart';

part 'post.g.dart';

/// Model data untuk post.
///
/// Class ini menggunakan json_serializable untuk generate
/// method fromJson dan toJson secara otomatis.
@JsonSerializable()
class Post {
  final int userId;
  final int id;
  final String title;
  final String body;

  Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  /// Membuat [Post] dari JSON.
  factory Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);

  /// Konversi [Post] ke JSON.
  Map<String, dynamic> toJson() => _$PostToJson(this);
}
