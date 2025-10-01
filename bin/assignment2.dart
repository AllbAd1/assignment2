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
    // TODO: 프로그램 구현
    print('===== 도서 관리 프로그램 =====');
    print('1. 전체 도서 목록 조회');
    print('2. 도서 추가');
    print('3. 대여 가능한 도서 개수 확인');
    print('0. 저장 및 종료');
    stdout.write('입력 : ');

    String? input = stdin.readLineSync();

    print(input);

    if (input == '1') {
      showAllBooks(books);
    } else if (input == '3') {
      countAvailableBooks(books);
    } else if (input == '2') {
      addBook(books);
    } else if (input == '0') {
      saveBookData('books.txt', books);
      break;
    } else {
      print('*잘못된 입력 입니다*');
    }
    //break; //종료기능 구현 후 제거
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
      bool available = parts[1] == 'true';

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
