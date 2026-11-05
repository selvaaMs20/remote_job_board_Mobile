# Remote Job Board Mobile

[![CI](https://github.com/selvaaMs20/remote_job_board_Mobile/actions/workflows/ci.yml/badge.svg)](https://github.com/selvaaMs20/remote_job_board_Mobile/actions/workflows/ci.yml)
[![Build APK](https://github.com/selvaaMs20/remote_job_board_Mobile/actions/workflows/build.yml/badge.svg)](https://github.com/selvaaMs20/remote_job_board_Mobile/actions/workflows/build.yml)

A mobile job platform, similar to Upwork and Fiverr. Job seekers can search for jobs, and recruiters can post jobs with the help of AI tools.

## Download

Get the latest APK from the [Releases page](https://github.com/selvaaMs20/remote_job_board_Mobile/releases).

> Note: The APK is for testing and demo use. Android may ask you to allow "Install unknown apps".

## Screenshots
## Screenshots

<div style="display: flex; gap: 10px; justify-content: space-between;">
  <img src="docs/screenshots/img2.jpeg" alt="Login screen" style="width: 32%;">
  <img src="docs/screenshots/img1.jpeg" alt="Sign up screen" style="width: 32%;">
</div>
<img src="docs/screenshots/crash_das.jpeg" alt="Crashlytics dashboard screen" width="550">




## Tech Stack

| Area | Technology |
|---|---|
| Mobile app | Flutter, Dart |
| State management | BLoC |
| Architecture | Clean Architecture |
| Backend | .NET Core Web API, CQRS with MediatR, EF Core, JWT authentication |
| Local storage | SQLite, SharedPreferences |
| CI/CD | GitHub Actions, Firebase App Distribution, GitHub Releases |
| Analytics - Events tracked (job_viewed, job_applied, search) | 
| Crashlytics monitors fatal and non-fatal errors |

The backend repository is here: [add your backend repo link]

## Getting Started

### Prerequisites
- Flutter SDK (stable channel)
- Android Studio or VS Code
- A running instance of the backend API

### Run locally
```bash
git clone https://github.com/selvaaMs20/remote_job_board_Mobile.git
cd remote_job_board_Mobile
flutter pub get
flutter run
```

### Run checks
```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

## CI/CD Pipeline

This project uses GitHub Actions with three workflows:

| Workflow | Trigger | What it does |
|---|---|---|
| **CI** (`ci.yml`) | Push to `main`, pull requests | Checks formatting, runs static analysis, and runs 39 tests |
| **Build APK** (`build.yml`) | Push to `main` | Builds a release APK with an automatic build number and sends it to testers through Firebase App Distribution |
| **Release** (`release.yml`) | Tags like `v1.0.0` | Builds the APK and publishes it to GitHub Releases with generated release notes |

### Create a new release
```bash
git tag v1.0.3
git push origin v1.0.3
```

## Project Structure

```
lib/
  [describe your main folders here, for example: core, features, data, domain, presentation]
test/
integration_test/
.github/workflows/
```

## Author

**Selvanayaki Muthusamy**
Flutter and .NET Core Developer
[Portfolio](https://selvaams20.github.io/portfolio) | [GitHub](https://github.com/selvaaMs20)
