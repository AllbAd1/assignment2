import 'dart:io';

void main(List<String> arguments) {
  final manager = LibraryManager(filePath: 'books.txt');
  manager.bootstrap();
}

class LibraryManager {
  LibraryManager({required this.filePath});

  final String filePath;
  final List<Book> _books = [];

  void bootstrap() {
    _loadBooks();
    _menuLoop();
  }

  void _loadBooks() {
    final file = File(filePath);

    if (!file.existsSync()) {
      print('도서 데이터 파일을 찾지 못했습니다. 새 파일을 생성합니다.');
      file.createSync(recursive: true);
      return;
    }

    try {
      final lines = file.readAsLinesSync();
      for (final rawLine in lines) {
        final line = rawLine.trim();
        if (line.isEmpty) {
          continue;
        }
        try {
          _books.add(Book.fromCsv(line));
        } on FormatException catch (e) {
          print('무시된 데이터: ${e.message}');
        }
      }

      _books.sort((a, b) => a.title.compareTo(b.title));

      print('${_books.length}권의 도서 데이터를 불러왔습니다.');
    } catch (e) {
      print('도서 데이터를 불러오는 데 실패했습니다: $e');
    }
  }

  void _saveBooks() {
    final file = File(filePath);

    try {
      final buffer = StringBuffer();
      for (final book in _books) {
        buffer.writeln(book.toCsv());
      }
      file.writeAsStringSync(buffer.toString());
      print('변경사항을 저장했습니다.');
    } catch (e) {
      print('저장에 실패했습니다: $e');
    }
  }

  void _menuLoop() {
    print('프로그램을 시작합니다...');

    while (true) {
      _printMenu();
      final input = _readLine('메뉴 선택: ');

      if (input == null) {
        print('\n입력이 종료되어 프로그램을 종료합니다.');
        _saveBooks();
        break;
      }

      switch (input) {
        case '1':
          _handleShowAll();
          break;
        case '2':
          _handleAddBook();
          break;
        case '3':
          _handleCountAvailable();
          break;
        case '0':
          _saveBooks();
          print('프로그램을 종료합니다. 이용해주셔서 감사합니다.');
          return;
        default:
          print('지원하지 않는 메뉴입니다. 다시 선택해주세요.');
      }
    }
  }

  void _printMenu() {
    final total = _books.length;
    final available = _books.where((book) => book.isAvailable).length;

    print('\n===== 도서 관리 프로그램 =====');
    print('총 도서: ${total}권 | 대여 가능: ${available}권');
    print('1. 전체 도서 목록 조회');
    print('2. 도서 추가');
    print('3. 대여 가능한 도서 개수 확인');
    print('0. 저장 및 종료');
  }

  void _handleShowAll() {
    if (_books.isEmpty) {
      print('\n등록된 도서가 없습니다.');
      return;
    }

    final maxTitleLength = _books
        .map((book) => book.title.length)
        .fold<int>(4, (max, length) => length > max ? length : max);

    final headerTitle = '제목'.padRight(maxTitleLength);
    final statusHeader = '상태'.padRight(6);
    final headerLine = '번호 | $headerTitle | $statusHeader | 최근 변경';
    final separator = '-' * headerLine.length;
    print('\n$separator');
    print(headerLine);
    print(separator);

    for (var index = 0; index < _books.length; index++) {
      final book = _books[index];
      final number = (index + 1).toString().padLeft(3);
      final titleColumn = book.title.padRight(maxTitleLength);
      final status = book.statusLabel.padRight(6);
      final updated = book.lastUpdated == null
          ? '-'
          : _formatTimestamp(book.lastUpdated!);

      print('$number | $titleColumn | $status | $updated');
    }

    print(separator);
    final availableCount = _books.where((book) => book.isAvailable).length;
    print('총 ${_books.length}권 중 대여 가능 ${availableCount}권\n');
  }

  void _handleAddBook() {
    final rawTitle = _readLine('도서 제목: ');
    if (rawTitle == null) {
      print('입력이 취소되었습니다.');
      return;
    }

    final title = rawTitle.trim();
    if (title.isEmpty) {
      print('제목을 입력해주세요.');
      return;
    }

    if (_books.any((book) => book.title == title)) {
      print('이미 등록된 도서입니다. 다른 제목을 입력해주세요.');
      return;
    }

    final availabilityInput = _readLine(
      '대여 가능 여부 (Y/N, 기본값: Y): ',
      allowEmpty: true,
    );
    if (availabilityInput == null) {
      print('입력이 취소되었습니다.');
      return;
    }

    final availability = _parseAvailability(availabilityInput);
    if (availability == null) {
      print('대여 가능 여부는 Y/N 또는 true/false로 입력해주세요.');
      return;
    }

    final newBook = Book(title, availability);
    _books.add(newBook);
    _books.sort((a, b) => a.title.compareTo(b.title));
    print('「$title」 도서를 추가했습니다.');
  }

  void _handleCountAvailable() {
    if (_books.isEmpty) {
      print('등록된 도서가 없습니다.');
      return;
    }

    final count = _books.where((book) => book.isAvailable).length;
    print('현재 대여 가능한 도서는 총 ${count}권입니다.');
  }

  String? _readLine(String prompt, {bool allowEmpty = false}) {
    while (true) {
      stdout.write(prompt);
      final input = stdin.readLineSync();

      if (input == null) {
        return null;
      }

      final value = input.trim();
      if (value.isEmpty && !allowEmpty) {
        print('값을 입력해주세요.');
        continue;
      }

      return value;
    }
  }

  bool? _parseAvailability(String value) {
    if (value.isEmpty) {
      return true;
    }

    switch (value.toLowerCase()) {
      case 'y':
      case 'yes':
      case 'true':
      case '1':
        return true;
      case 'n':
      case 'no':
      case 'false':
      case '0':
        return false;
      default:
        return null;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final twoDigits = (int value) => value.toString().padLeft(2, '0');
    final date =
        '${timestamp.year}-${twoDigits(timestamp.month)}-${twoDigits(timestamp.day)}';
    final time = '${twoDigits(timestamp.hour)}:${twoDigits(timestamp.minute)}';
    return '$date $time';
  }
}

class Book {
  Book(this.title, this.isAvailable) : lastUpdated = DateTime.now();

  factory Book.fromCsv(String line) {
    final parts = line.split(',');
    if (parts.length != 2) {
      throw FormatException('잘못된 데이터 형식: $line');
    }

    final title = parts[0].trim();
    if (title.isEmpty) {
      throw FormatException('제목이 비어 있습니다.');
    }

    final availableFlag = parts[1].trim().toLowerCase();
    final isAvailable = _parseAvailabilityFlag(availableFlag);

    final book = Book(title, isAvailable);
    book.lastUpdated = null;
    return book;
  }

  final String title;
  bool isAvailable;
  DateTime? lastUpdated;

  String get statusLabel => isAvailable ? '대여 가능' : '대여 중';

  String toCsv() => '$title,$isAvailable';

  static bool _parseAvailabilityFlag(String value) {
    switch (value) {
      case 'true':
      case '1':
      case 'y':
      case 'yes':
        return true;
      case 'false':
      case '0':
      case 'n':
      case 'no':
        return false;
      default:
        throw FormatException('잘못된 대여 상태 값: $value');
    }
  }
}
