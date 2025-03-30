# Melegush

### Development Environment

* Dart Sdk: >= 3.7.0
* Flutter Sdk: >= 3.29.0

### Prerequisite for running app

For generating Execute required json serialization, database & dependency injection files, run below command in root
directory of project:

```shell
dart run build_runner build -d
``` 

For generating localization files run below commands in root directory of project:

```shell
flutter pub global activate intl_utils
flutter pub global run intl_utils:generate
``` 

### Building app for release

#### Apk:

```shell
flutter build apk --no-shrink --dart-define-from-file="config/development.json"
open build/app/outputs/flutter-apk/
```

#### AppBundle:

```shell
flutter build appbundle --no-shrink --dart-define-from-file="config/development.json"
open build/app/outputs/bundle/release
```