/*import 'dart:io';

void main(List<String> arguments) {
  stdout.write('어떤 학생의 통계를 확인하시겠습니까? : ');
  String? input = stdin.readLineSync();
  print('입력한 텍스트: $input');

  print('---------------------------');

  print('파일 읽기');

  loadStudentData('students.txt');

  saveResults('result.txt', '저장할 내용\n');
}

void loadStudentData(String filePath) {
  try {
    final file = File(filePath);
    final lines = file.readAsLinesSync();

    for (var line in lines) {
      final parts = line.split(',');
      if (parts.length != 2) throw FormatException('잘못된 데이터 형식: $line');

      String name = parts[0];
      int score = int.parse(parts[1]);

      print('name: $name, score: $score');
    }
  } catch (e) {
    print("학생 데이터를 불러오는 데 실패했습니다: $e");
    exit(1);
  }
  return;
}

void saveResults(String filePath, String content) {
  try {
    final file = File(filePath);
    file.writeAsStringSync(content, mode: FileMode.append);
    print("저장이 완료되었습니다.");
  } catch (e) {
    print("저장에 실패했습니다: $e");
  }
}*/

// 예시 답안 (solution.dart)
import 'dart:io';

void main(List<String> arguments) {
  // 도서 데이터를 저장할 리스트
  List<Map<String, dynamic>> books = [];
  // 프로그램 시작 시 파일에서 데이터 로드
  print('프로그램을 시작합니다...');
  books = loadBookData('books.txt');
  // 메뉴 반복
  while (true) {
    print('===== 도서 관리 프로그램 =====');
    print('1. 전체 도서 목록 조회');
    print('2. 도서 추가');
    print('3. 대여 가능한 도서 개수 확인');
    print('4. 도서 삭제');
    print('5. 도서 대여');
    print('6. 도서 반납');
    print('0. 저장 및 종료');
    stdout.write('입력 : ');
    String? input = stdin.readLineSync();
    switch (input) {
      case '1':
        showAllBooks(books);
        break;
      case '2':
        addBook(books);
        break;
      case '3':
        countAvailableBooks(books);
        break;
      case '4':
        deleteBook(books);
        break;
      case '5':
        borrowBook(books);
        break;
      case '6':
        returnBook(books);
        break;
      case '0':
        saveBookData('books.txt', books);
        return;
    }
  }
}

// 파일에서 도서 데이터 불러오기
List<Map<String, dynamic>> loadBookData(String filePath) {
  List<Map<String, dynamic>> books = [];
  try {
    final file = File(filePath);
    final lines = file.readAsLinesSync();
    for (var line in lines) {
      final parts = line.split(',');
      if (parts.length != 2) throw FormatException('잘못된 데이터 형식: $line');
      String title = parts[0];
      bool available = parts[1].trim() == 'true';
      books.add({'title': title, 'available': available});
    }
    print('${books.length}권의 도서 데이터를 불러왔습니다.');
  } catch (e) {
    print("도서 데이터를 불러오는 데 실패했습니다: $e");
  }
  return books;
}

// 파일에 도서 데이터 저장하기
void saveBookData(String filePath, List<Map<String, dynamic>> books) {
  try {
    final file = File(filePath);
    String content = '';
    for (var book in books) {
      content += '${book['title']},${book['available']}\n';
    }
    file.writeAsStringSync(content);
    print('변경사항이 저장되었습니다.');
  } catch (e) {
    print("저장에 실패했습니다: $e");
  }
}

// 전체 도서 목록 조회
void showAllBooks(List<Map<String, dynamic>> books) {
  if (books.isEmpty) {
    print('등록된 도서가 없습니다.');
    return;
  }
  print('\n----- 전체 도서 목록 -----');
  for (var book in books) {
    String status = book['available'] ? '대여 가능' : '대여중';
    print('제목: ${book['title']}, 상태: $status');
  }
}

// 도서 추가
void addBook(List<Map<String, dynamic>> books) {
  stdout.write('도서 제목: ');
  String? title = stdin.readLineSync();

  if (title == null || title.isEmpty) {
    print('제목을 입력해주세요.');
    return;
  }

  stdout.write('대여 가능 여부 (true/false): ');
  String? availableInput = stdin.readLineSync();

  if (availableInput == 'true' || availableInput == 'false') {
    bool available = availableInput == 'true';
    books.add({'title': title, 'available': available});
    print('「$title」 도서가 추가되었습니다.');
  } else {
    print('대여 가능 여부는 true 또는 false로 입력해주세요.');
  }
}

// 도서 삭제
void deleteBook(List<Map<String, dynamic>> books) {
  stdout.write('삭제할 도서 제목: ');
  String? title = stdin.readLineSync();
  // 방법 1

  int index = books.indexWhere((book) {
    return book['title'] == title;
  });
  
  if (index == -1) {
    print('도서를 찾을 수 없습니다.');
  } else {
    books.removeAt(index);
    print('「$title」도서가 삭제되었습니다.');
  }

  // 방법 2
  /*
  int initialLength = books.length;

  books.removeWhere((item) {
    return item['title'] == title;
  });


  if (books.length < initialLength) {
    print('「$title」 도서가 삭제되었습니다.');
  } else {
    print('「$title」 도서가 없습니다.');
  }
  */
}

// 도서 대여
void borrowBook(List<Map<String, dynamic>> books) {
  stdout.write('대여할 도서 제목: ');
  String? title = stdin.readLineSync();

  var targetBook = books.firstWhere(
    (book) {
      return book['title'] == title;
    },
    orElse: () {
      return {};
    },
  );

  if (targetBook.isEmpty) {
    print('도서를 찾을 수 없습니다.');
  } else if (targetBook['available'] == false) {
    print('도서 대여 중입니다.');
  } else {
    targetBook['available'] = false;
    print('도서를 대여하였습니다.');
  }
}

// 도서 반납
void returnBook(List<Map<String, dynamic>> books) {
  stdout.write('반납할 도서 제목: ');
  String? title = stdin.readLineSync();

  var targetBook = books.firstWhere(
    (book) {
      return book['title'] == title;
    },
    orElse: () {
      return {};
    },
  );

  if (targetBook.isEmpty) {
    print('도서를 찾을 수 없습니다.');
  } else if (targetBook['available'] == true) {
    print('도서를 이미 반납했습니다.');
  } else {
    targetBook['available'] = true;
    print('도서를 반납하였습니다.');
  }
}

// 대여 가능한 도서 개수 확인
void countAvailableBooks(List<Map<String, dynamic>> books) {
  if (books.isEmpty) {
    print('등록된 도서가 없습니다.');
    return;
  }
  int count = 0;
  for (var book in books) {
    if (book['available'] == true) {
      count++;
    }
  }
  print('현재 대여 가능한 도서: $count권');
}
