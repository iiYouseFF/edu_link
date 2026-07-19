# CI/CD Setup

## GitHub Actions Workflows

### `.github/workflows/flutter-ci.yml`
Main pipeline with 4 jobs:

| Job | Trigger | Description |
|-----|---------|-------------|
| `analyze` | Push/PR | `flutter analyze`, `dart format`, `flutter test` |
| `build-web` | After analyze | Builds web release artifact |
| `build-android` | After analyze | Builds Android APK |
| `deploy-preview` | PR only | Deploys web to Firebase Preview channel |
| `deploy-production` | Push to main | Deploys to Firebase production + creates GH Release |

## Required Secrets

Add these in **GitHub → Settings → Secrets → Actions**:

| Secret | Description |
|--------|-------------|
| `FIREBASE_SERVICE_ACCOUNT` | JSON from Firebase Console → Project Settings → Service Accounts → Generate Private Key |
| `FIREBASE_PROJECT_ID` | Your Firebase project ID (e.g., `edu-link-xyz`) |

## Local Development

```bash
# Run full CI checks locally
flutter analyze --no-fatal-infos
dart format --output=none --set-exit-if-changed .
flutter test --coverage
flutter build web --release
flutter build apk --release
```

## Dependabot

Weekly dependency updates (Mondays 09:00 UTC) configured in `.github/dependabot.yml`.

## Preview Deployments

Every PR gets a unique preview URL:
```
https://preview-<PR_NUMBER>--<FIREBASE_PROJECT_ID>.web.app
```

## Production Deployment

Automatic on push to `main`:
1. Web → Firebase Hosting (production)
2. Android APK → GitHub Release (when tagged)

## Badge

Add to README:
```markdown
![CI](https://github.com/<OWNER>/<REPO>/actions/workflows/flutter-ci.yml/badge.svg)
```