import 'dart:io';

void main(List<String> arguments) {
  stdout.write('입력 : ');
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
}