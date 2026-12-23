# Вікторина Flutter: базовий State Management

Практична робота 6.1 «Базовий State Management у Flutter».
**Варіант 4: Вікторина.** Виконав: Фінічук Григорій Леонідович, група АЛК-43.

Застосунок: 10 питань про керування станом у Flutter, у кожного 4 варіанти відповіді. Вибір підсвічується, але фіксується лише кнопкою «Підтвердити». Після підтвердження показується правильна відповідь і пояснення, далі наступне питання. У AppBar видно «Питання N з M» і поточний рахунок. Наприкінці екран результату: рахунок, відсоток, список помилок і кнопка «Пройти ще раз» (скидає стан без перезапуску застосунку).

Використано лише Flutter SDK. Пакетів `provider`, `flutter_bloc`, `flutter_riverpod`, `get` та подібних немає (`pubspec.yaml` містить тільки `flutter` і `flutter_lints`/`flutter_test` для розробки).

## Два етапи (git-теги)

| Тег | Що в ньому |
|---|---|
| `stage-1-lifting` | Стан піднято до спільного предка `QuizHost` (StatefulWidget), дані йдуть униз через конструктори, події вгору через колбеки, `setState`. |
| `stage-2-inherited` | `QuizModel extends ChangeNotifier` + `QuizScope extends InheritedNotifier<QuizModel>` зі статичним `QuizScope.of(context)`. Прокидання через конструктори прибрано. |

Перегляд етапу: `git checkout stage-1-lifting` або `git checkout stage-2-inherited`.
Перехід між етапами зроблено окремим комітом `refactor(stage 2)`: у ньому видно, як зникли параметри віджетів і `QuizHost`.

## Структура

```
lib/
  main.dart, app.dart
  models/    question.dart, quiz_questions.dart (константний набір), quiz_session.dart
  state/     quiz_model.dart, quiz_scope.dart   (на етапі 1 тут був quiz_host.dart)
  screens/   quiz_screen.dart, result_screen.dart
  widgets/   option_tile, question_panel, progress_title, score_badge, answer_feedback, result_summary, mistake_card
test/        модельні, state-, віджет-тести, тест журналу перебудов, скриншоти
```

Питання (`Question`) та сесія (`QuizSession`) незмінні (immutable): кожна дія повертає новий об'єкт. Результат (`score`, `percent`, `mistakes`) обчислюється з відповідей і окремим полем не зберігається.

## Таблиця станів

| Дані | Де живуть | Чому там |
|---|---|---|
| Набір питань | `const quizQuestions` (`models/quiz_questions.dart`) | Не змінюється під час роботи, стан не потрібен. |
| Підтверджені відповіді, номер поточного питання, ознака завершення | `QuizSession` у `QuizModel` (етап 2); у `QuizHost` (етап 1) | Це стан застосунку: його читають AppBar (рахунок, номер), панель питання та екран результату. |
| Рахунок, відсоток, список помилок | Обчислюється з відповідей (геттери `QuizSession`) | Похідні дані, окреме поле розсинхронізувалося б. |
| Вибраний, але ще не підтверджений варіант | `_selected` у `_QuestionPanelState` (`setState`) | Ефемерний стан: потрібен лише одному віджету, зникає після підтвердження. |
| Екземпляр `QuizModel` | `_QuizAppState` (створення в `initState`, `dispose()` у `dispose`) | Модель живе стільки, скільки застосунок, і закривається разом із ним. |

## Журнал перебудов (етап 2)

У `build()` ключових віджетів стоїть `debugPrint('build: <Widget>')`. Журнал нижче згенеровано тестом `test/rebuild_log_test.dart` у CI (файл `docs/rebuild-log.txt`).

```
Дія: запуск застосунку
  build: QuizApp
  build: QuizScreen
  build: QuestionPanel
  build: ProgressTitle
  build: ScoreBadge

Дія: вибір варіанта (ще без підтвердження)
  build: QuestionPanel

Дія: кнопка «Підтвердити» (спільний стан змінився)
  build: QuestionPanel
  build: ProgressTitle
  build: ScoreBadge

Дія: кнопка «Наступне питання»
  build: QuestionPanel
  build: ProgressTitle
  build: ScoreBadge

Дія: кнопка «Показати результат» (перехід на екран результату)
  build: ResultScreen
  build: QuestionPanel
  build: ProgressTitle
  build: ScoreBadge

Дія: кнопка «Пройти ще раз» (скидання без перезапуску)
  build: QuizScreen
  build: QuestionPanel
  build: ProgressTitle
  build: ScoreBadge
  build: ResultScreen
```

Висновки:
- Вибір варіанта перебудовує лише `QuestionPanel`, бо це ефемерний стан у `setState`. Рахунок і заголовок не чіпаються.
- Підтвердження змінює спільний стан: перебудовуються лише ті три віджети, що підписані на `QuizScope` (`ProgressTitle`, `ScoreBadge`, `QuestionPanel`). `QuizApp` і `QuizScreen` не перебудовуються.
- У рядках після переходів між екранами (`ResultScreen` після «Показати результат», `QuestionPanel`/`ResultScreen` після «Пройти ще раз») частина записів належить старому екрану, який ще перебудовується під час анімації переходу.

## Скриншоти

| Питання | Після підтвердження | Результат |
|---|---|---|
| ![Питання](docs/screenshots/1-question.png) | ![Відповідь](docs/screenshots/2-answer.png) | ![Результат](docs/screenshots/3-result.png) |

Скриншоти генеруються в CI тестом `test/screenshots/take_screenshots_test.dart` (golden-файли).

## Запуск

Потрібен Flutter 3.35 (на новішому stable `flutter analyze` показує deprecated-інфо про `material.dart`, тому CI закріплено на 3.35.x).

```bash
flutter create . --platforms=web,android,ios   # один раз: додає папки платформ
flutter pub get
flutter run                                    # або: flutter run -d chrome
flutter analyze                                # без попереджень
flutter test                                   # усі тести
```

CI (GitHub Actions, `.github/workflows/ci.yml`) на кожен push виконує `flutter analyze` і `flutter test`, а також генерує скриншоти й журнал перебудов.
