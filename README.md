# CHATU frontend

Flutter client for CHATU. The frontend is based on the [CHATU remake by 3antworten](https://gitlab.com/3antworten/chatu).

## Run locally

Use Flutter 3.47.4 and run `flutter pub get`. Point the client at a Rasa backend that serves the REST webhook and conversation tracker API.

```sh
flutter run -d chrome --dart-define=CHATU_BACKEND_URL=http://localhost:5005
```

For a web release, use `flutter build web`. The output is in `build/web`. By default, web builds use the page's origin for `/webhooks` and `/conversations`. Route those paths to the backend on your deployment. Set `CHATU_BACKEND_URL` for a separate backend origin or for native builds. A separate origin must allow requests from the web app.

Set `CHATU_STATS_URL`, `CHATU_IMPRINT_URL`, and `CHATU_PRIVACY_URL` with `--dart-define` to provide the deployment's statistics, imprint, and privacy links. These build settings are public. Keep credentials on the server.

For reproducible web builds, run `nix build .#client-web`. The included Go server can serve the compiled files. From the repository root, run:

```sh
cd server
go run ./cmd --path=../build/web
```

See the [deployment documentation](content/docs/server/usage.md) for additional options.
