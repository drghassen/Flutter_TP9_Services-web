# Flutter_TP9_Services-web

Application Flutter de consommation de services Web REST (`GET` et `POST`) selon l'architecture **Model – View – Service**, réalisée dans le cadre du TP 9.

## Structure du dépôt

- `api_posts_app/` : Application Flutter (`http: ^1.6.0`) consommant `https://jsonplaceholder.typicode.com/posts`
  - `lib/models/post.dart` : Modèle `Post` (`fromJson`, `toJson`)
  - `lib/services/http_service.dart` : Client HTTP REST (`getPosts`, `storePost`)
  - `lib/pages/` : `posts_page.dart`, `post_detail.dart`, `create_post.dart`
  - `lib/widgets/post_card.dart` & `lib/theme/app_theme.dart` : Composants UI Material 3
  - `test/widget_test.dart` : Tests unitaires et widgets (`MockClient`)
- `api_flutter/` : Configuration optionnelle d'une API REST locale avec `json-server` (`db.json`, port `3000`)

## Lancement

```bash
cd api_posts_app
flutter pub get
flutter run -d chrome
```

### Serveur local optionnel (`json-server`)

```bash
cd api_flutter
npm install
npx json-server db.json --host 0.0.0.0 --port 3000
```
