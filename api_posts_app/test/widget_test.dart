import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:api_posts_app/models/post.dart';
import 'package:api_posts_app/pages/posts_page.dart';
import 'package:api_posts_app/services/http_service.dart';
import 'package:api_posts_app/theme/app_theme.dart';

void main() {
  group('Post model', () {
    test('fromJson and toJson round-trip values', () {
      final post = Post.fromJson({
        'userId': 1,
        'id': 42,
        'title': 'Titre test',
        'body': 'Contenu test',
      });

      expect(post.userId, 1);
      expect(post.id, 42);
      expect(post.title, 'Titre test');
      expect(post.body, 'Contenu test');
      expect(post.toJson(), {
        'userId': 1,
        'id': 42,
        'title': 'Titre test',
        'body': 'Contenu test',
      });
    });
  });

  group('HttpService', () {
    test('getPosts returns parsed list on HTTP 200', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        return http.Response(
          jsonEncode([
            {'userId': 1, 'id': 1, 'title': 'Premier post', 'body': 'Bonjour'},
          ]),
          200,
        );
      });

      final service = HttpService(client: client);
      final posts = await service.getPosts();

      expect(posts, hasLength(1));
      expect(posts.first.title, 'Premier post');
    });

    test('storePost sends JSON payload and parses HTTP 201 response', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.headers['Content-Type'], contains('application/json'));
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        expect(payload['title'], 'Nouveau');
        return http.Response(
          jsonEncode({
            'id': 101,
            'userId': 10,
            'title': 'Nouveau',
            'body': 'Corps',
          }),
          201,
        );
      });

      final service = HttpService(client: client);
      final created = await service.storePost({
        'title': 'Nouveau',
        'body': 'Corps',
        'userId': 10,
      });

      expect(created.id, 101);
      expect(created.title, 'Nouveau');
    });
  });

  group('PostsPage UI & flows', () {
    testWidgets(
      'renders feed, filters search, shows detail and adds created post',
      (WidgetTester tester) async {
        const jsonHeaders = {'content-type': 'application/json; charset=utf-8'};
        final client = MockClient((request) async {
          if (request.method == 'GET') {
            return http.Response(
              jsonEncode([
                {
                  'userId': 1,
                  'id': 1,
                  'title': 'Post Flutter',
                  'body': 'Description détaillée du post.',
                },
                {
                  'userId': 2,
                  'id': 2,
                  'title': 'Autre article',
                  'body': 'Contenu secondaire.',
                },
              ]),
              200,
              headers: jsonHeaders,
            );
          }
          return http.Response(
            jsonEncode({
              'id': 101,
              'userId': 10,
              'title': 'Post créé',
              'body': 'Contenu créé',
            }),
            201,
            headers: jsonHeaders,
          );
        });

        final service = HttpService(client: client);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: PostsPage(httpService: service),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Liste des Posts'), findsOneWidget);
        expect(find.text('Post Flutter'), findsOneWidget);
        expect(find.text('Autre article'), findsOneWidget);

        // Search filtering
        await tester.enterText(find.byType(TextField).first, 'Flutter');
        await tester.pumpAndSettle();
        expect(find.text('Post Flutter'), findsOneWidget);
        expect(find.text('Autre article'), findsNothing);

        // Clear search
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Autre article'), findsOneWidget);

        // Navigate to detail
        await tester.tap(find.text('Post Flutter'));
        await tester.pumpAndSettle();
        expect(find.text('Détail du post'), findsOneWidget);
        expect(find.text('Description détaillée du post.'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();

        // Create a new post and verify it appears in the feed
        await tester.tap(find.byIcon(Icons.add_rounded));
        await tester.pumpAndSettle();

        expect(find.text("Création d'un poste"), findsOneWidget);
        await tester.enterText(find.byType(TextFormField).at(0), 'Post créé');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'Contenu créé',
        );
        await tester.tap(find.text('Poster'));
        await tester.pumpAndSettle();

        expect(find.text('Poste ajoutée avec succès'), findsOneWidget);
        expect(find.text('Post créé'), findsOneWidget);
      },
    );
  });
}
