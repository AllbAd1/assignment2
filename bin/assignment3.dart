//import 'dart:html_common';
import 'dart:io';
//import 'dart:vmservice_io';

void main() {
  List<Map<String, int>> students = loadStudentData('students.txt');

  stdout.write('어떤 학생의 통계를 확인 하시겠습니까? ');
  String? input = stdin.readLineSync();

  print('입력한 이름: $input');
  print(students);
  

}

//학생 정보 로드
List<Map<String, int>> loadStudentData(String filePath) {
  List<Map<String, int>> students = [];
  try {
    final file = File(filePath);
    final lines = file.readAsLinesSync();

    for (var line in lines) {
      final parts = line.split(',');
      if (parts.length != 2) throw FormatException('잘못된 데이터 형식: $line');

      String name = parts[0];
      int score = int.parse(parts[1]);
      students.add({name: score}); //파일에서 불러온 값을 students 변수에 추가 하기
    }
  } catch (e) {
    print("학생 데이터를 불러오는 데 실패했습니다: $e");
    exit(1);
  }
  return students;
}

//학생 정보 저장
void saveResults(String filePath, String content) {
  try {
    final file = File(filePath);
    file.writeAsStringSync(content);
    print("저장이 완료되었습니다.");
  } catch (e) {
    print("저장에 실패했습니다: $e");
  }
}
