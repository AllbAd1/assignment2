import 'dart:io';

class Score { //studentscore 클래스 선언
  int score;

  Score(this.score);

  void showInfo() { 
    print('점수: $score');
  }
}

class StudentSocre extends Score {  
  String name;

  StudentSocre(this.name, int score) : super(score);

  @override //studentscore 클래스에 showinfo 상속 후에 기능으로 이름 출력 기능 상속
  void showInfo() {
    print('이름: $name, 점수: $score');
  }
}

void main() {
  var students = loadStudentData('students.txt');
  StudentSocre? selected;
  //학생 이름 및 반복 진행문
  while (selected == null) {
    stdout.write('어떤 학생의 통계를 확인 하시겠습니까? ');
    var input = stdin.readLineSync();

    if (input == null || input.isEmpty) {
      print('잘못된 학생 이름을 입력 하셨습니다. 다시 입력해주세요!');
      continue;
    }
    try { //input 에 들어온 값을 비교해서 selected 에 넘겨줌
      selected = students.firstWhere((s) => s.name == input);
    } catch (e) { //비교 해서 같은 값이 들어오 않았을 때 오류를 잡아주기 위해서 사용
      selected = null;
    }

    if (selected == null) {
      print('잘못된 학생 이름을 입력하셨습니다. 다시 입력해주세요!');
    }
  }
  selected.showInfo(); //오버라이드된 메서드로 출력
  var resultLine = '이름: ${selected.name}, 점수: ${selected.score}';
  saveResults('result.txt', resultLine);
}

//학생 정보 로드
List<StudentSocre> loadStudentData(String filePath) {
  var students = <StudentSocre>[];
  try {
    final file = File(filePath);
    final lines = file.readAsLinesSync();

    for (var line in lines) {
      final parts = line.split(',');
      if (parts.length != 2) throw FormatException('잘못된 데이터 형식: $line');

      String name = parts[0];
      int score = int.parse(parts[1]);
      students.add(StudentSocre(name, score)); //파일에서 불러온 값을 students 변수에 추가 하기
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
