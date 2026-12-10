import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:user_api_provider/models/post.dart';
import 'package:user_api_provider/providers/post_provider.dart';
import 'package:user_api_provider/screens/post_list_screen.dart';
import 'package:user_api_provider/services/api_service.dart';

void main() {
  group('Latihan 1 - Endpoint /posts', () {
    final samplePostJson = {
      'userId': 1,
      'id': 1,
      'title': 'sunt aut facere repellat provident occaecati',
      'body': 'quia et suscipit suscipit recusandae consequuntur',
    };

    test('Post.fromJson and toJson work properly', () {
      final post = Post.fromJson(samplePostJson);
      expect(post.userId, 1);
      expect(post.id, 1);
      expect(post.title, samplePostJson['title']);
      expect(post.body, samplePostJson['body']);
      expect(post.toJson(), samplePostJson);
    });

    test('ApiService.getPosts returns list of posts on 200', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/posts');
        return http.Response(jsonEncode([samplePostJson]), 200);
      });

      final api = ApiService(client: mockClient);
      final posts = await api.getPosts();
      expect(posts, hasLength(1));
      expect(posts.first.title, samplePostJson['title']);
    });

    test('ApiService.getPosts throws exception on non-200 status', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Server Error', 500);
      });

      final api = ApiService(client: mockClient);
      expect(
        () => api.getPosts(),
        throwsA(isA<Exception>()),
      );
    });

    test('PostProvider fetches posts and updates state', () async {
      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode([samplePostJson]), 200);
      });

      final provider = PostProvider(apiService: ApiService(client: mockClient));
      expect(provider.isEmpty, isTrue);

      await provider.fetchPosts();
      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.posts, hasLength(1));
      expect(provider.posts.first.id, 1);
    });

    testWidgets('PostListScreen displays loaded posts', (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode([samplePostJson]), 200);
      });

      final provider = PostProvider(apiService: ApiService(client: mockClient));

      await tester.pumpWidget(
        ChangeNotifierProvider<PostProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: PostListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Daftar Post'), findsOneWidget);
      expect(find.text(samplePostJson['title'] as String), findsOneWidget);
      expect(find.text('User #1'), findsOneWidget);
    });
  });
}
