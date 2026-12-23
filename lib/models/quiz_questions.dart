import 'question.dart';

/// Набір питань вікторини - константа в окремому файлі.
const List<Question> quizQuestions = <Question>[
  Question(
    text: 'Який клас дає змогу віджету змінювати стан і перебудовувати себе?',
    options: <String>[
      'StatelessWidget',
      'StatefulWidget',
      'SizedBox',
      'Scaffold',
    ],
    correctIndex: 1,
    explanation:
        'StatefulWidget має пов\'язаний об\'єкт State, у якому живуть змінні дані.',
  ),
  Question(
    text: 'Який метод повідомляє Flutter, що стан змінився й потрібна перебудова?',
    options: <String>[
      'setState()',
      'rebuild()',
      'refresh()',
      'notify()',
    ],
    correctIndex: 0,
    explanation:
        'setState() виконує колбек зі змінами та позначає віджет «брудним» для наступного кадру.',
  ),
  Question(
    text: 'Де слід звільняти TextEditingController?',
    options: <String>[
      'У build()',
      'В initState()',
      'У dispose()',
      'У didUpdateWidget()',
    ],
    correctIndex: 2,
    explanation:
        'Контролер створюють в initState() і обов\'язково звільняють у dispose(), інакше буде витік пам\'яті.',
  ),
  Question(
    text: 'Що таке ефемерний (локальний) стан?',
    options: <String>[
      'Дані, спільні для кількох екранів',
      'Дані, що зберігаються на сервері',
      'Кеш зображень',
      'Стан, який стосується лише одного віджета',
    ],
    correctIndex: 3,
    explanation:
        'Приклади: обраний фільтр, текст у полі введення, розгорнута картка. Його зручно тримати в setState.',
  ),
  Question(
    text: 'Який клас зазвичай стає джерелом змін для InheritedNotifier?',
    options: <String>[
      'StatelessWidget',
      'ChangeNotifier',
      'GlobalKey',
      'Navigator',
    ],
    correctIndex: 1,
    explanation:
        'InheritedNotifier слухає Listenable (наприклад, ChangeNotifier) і перебудовує залежні віджети.',
  ),
  Question(
    text: 'Який статичний метод зазвичай використовують, щоб дістати дані з InheritedWidget?',
    options: <String>[
      'find(context)',
      'get(context)',
      'of(context)',
      'read(context)',
    ],
    correctIndex: 2,
    explanation:
        'Загальноприйняте ім\'я - of(context), усередині він викликає dependOnInheritedWidgetOfExactType.',
  ),
  Question(
    text: 'Що означає «підняти стан» (lifting state up)?',
    options: <String>[
      'Перенести стан до найближчого спільного предка віджетів, які його використовують',
      'Зберегти стан у файл',
      'Зробити стан глобальною змінною',
      'Скопіювати стан у кожен дочірній віджет',
    ],
    correctIndex: 0,
    explanation:
        'Тоді предок володіє даними й передає їх вниз, а діти повідомляють про зміни через колбеки.',
  ),
  Question(
    text: 'Який віджет будує довгий список ліниво, лише для видимих елементів?',
    options: <String>[
      'Column',
      'Row',
      'Stack',
      'ListView.builder',
    ],
    correctIndex: 3,
    explanation:
        'ListView.builder створює елементи за потребою під час прокручування.',
  ),
  Question(
    text: 'Яке ключове слово дає змогу створити віджет як константу й не перебудовувати його без потреби?',
    options: <String>[
      'static',
      'late',
      'const',
      'dynamic',
    ],
    correctIndex: 2,
    explanation:
        'Той самий const-екземпляр віджета Flutter не перебудовує, бо порівнює його за ідентичністю.',
  ),
  Question(
    text: 'Що станеться, якщо викликати setState() після dispose() віджета?',
    options: <String>[
      'Нічого, виклик буде проігноровано',
      'Flutter викине помилку «setState() called after dispose()»',
      'Застосунок перезапуститься',
      'Стан збережеться на диск',
    ],
    correctIndex: 1,
    explanation:
        'Тому в асинхронному коді перед setState() перевіряють mounted.',
  ),
];
