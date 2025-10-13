import 'dart:io';
import 'assignment3.dart'; // assignment3 에서 클래스를 가져오기 위해 선언

void main() {
  while (true) {
    print('메뉴를 선택 하세요 : ');
    print('1. 우수생 출력');
    print('2. 전체 평균 점수 출력');
    print('3. 종료');
    stdout.write('입력 :');  //키보드 입력값 가져오기
    String? input = stdin.readLineSync();  //키보드 입력값 가져오기
    print('입력한 텍스트: $input');
    var students = loadStudentData('students.txt');  //텍스트 파일 읽어오기 기능
    switch (input) {
      case '1':
        int maxScore = 0; //비어있는 변수 선언
        String maxStudent = ''; //비어있는 변수 선언
        for (var higeStudent in students) {
          if (maxScore < higeStudent.score) { //만약 맥스스코어 보다 하이스튜던트의 값이 높을때
            maxScore = higeStudent.score; 
            maxStudent = higeStudent.name;
          }
        }
        print('우수생: $maxStudent, 점수: $maxScore');
        break;
      case '2':
        int total = 0; //비어있는 변수 선언
        for (var addStudents in students) { 
          total += addStudents.score; //토탈에 스튜던트의 값을 모두 더하기
        }
        double average = total / students.length; //토탈값에 더해진 값을 스튜던트의 개수 만큼 나누기
        print('전체 평균 점수: $average');
        break;
      case '3':
        print('프로그램을 종료 합니다.');
        return;
      default:
        print('잘못된 입력입니다.');
    }
  }
}

List<StudentSocre> loadStudentData(String filePath) {
  List<StudentSocre> students = [];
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
