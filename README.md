# Batch Provider

Windows용 배치 파일 및 커맨드 관리 애플리케이션

## 제작 의도

개발 환경에서 자주 사용하는 배치 파일(.bat, .cmd)과 커맨드 라인 명령어들을 한 곳에서 관리하고 실행하기 위해 제작되었습니다.

- 여러 프로젝트에 흩어져 있는 빌드 스크립트, 서버 실행 명령어 등을 중앙에서 관리
- 카테고리별 분류로 체계적인 명령어 관리
- 빠른 검색과 즐겨찾기로 자주 쓰는 명령어에 빠르게 접근
- macOS 터미널 스타일의 다크 테마로 개발자 친화적인 UI 제공

## 주요 기능

- **배치 파일 등록**: .bat, .cmd 파일을 등록하고 더블클릭으로 실행
- **커맨드 저장**: 자주 사용하는 명령어를 직접 입력하여 저장
- **카테고리 관리**: 커스텀 아이콘과 색상으로 카테고리 생성
- **아이콘 커스터마이징**: 각 항목별로 아이콘과 색상 지정 가능
- **검색 기능**: 이름과 설명으로 빠른 검색
- **즐겨찾기**: 자주 사용하는 항목 즐겨찾기 등록
- **드래그 앤 드롭**: 파일을 드래그하여 간편하게 등록
- **실행 이력**: 명령어 실행 기록 및 출력 결과 확인

## 기술 스택

### Framework
- **Flutter 3.10+** - 크로스 플랫폼 UI 프레임워크 (Windows Desktop)
- **Dart 3.10+** - 프로그래밍 언어

### 상태 관리
- **Provider 6.1** - Flutter 공식 권장 상태 관리 라이브러리

### 로컬 저장소
- **Hive 2.2** - 경량 NoSQL 데이터베이스
- **Hive Flutter** - Flutter 통합 지원

### 패키지
| 패키지 | 버전 | 용도 |
|--------|------|------|
| provider | ^6.1.2 | 상태 관리 |
| hive | ^2.2.3 | 로컬 데이터 저장 |
| hive_flutter | ^1.1.0 | Hive Flutter 통합 |
| file_picker | ^8.1.6 | 파일 선택 다이얼로그 |
| window_manager | ^0.4.3 | 윈도우 크기/위치 관리 |
| uuid | ^3.0.7 | 고유 ID 생성 |
| desktop_drop | ^0.5.0 | 드래그 앤 드롭 지원 |
| path | ^1.9.1 | 경로 유틸리티 |
| msix | ^3.16.8 | MSIX 패키징 |

### 디자인
- macOS 터미널 스타일 다크 테마
- Consolas 모노스페이스 폰트
- Material Design 3

## 프로젝트 구조

```
lib/
├── main.dart                 # 앱 진입점
├── models/
│   ├── batch_item.dart       # 배치 아이템 모델
│   ├── category.dart         # 카테고리 모델
│   └── execution_history.dart # 실행 이력 모델
├── providers/
│   └── batch_provider.dart   # 상태 관리
├── screens/
│   └── home_screen.dart      # 메인 화면
├── services/
│   ├── command_service.dart  # 명령어 실행 서비스
│   └── storage_service.dart  # 저장소 서비스
├── theme/
│   └── app_theme.dart        # 테마 정의
└── widgets/
    ├── add_item_dialog.dart  # 아이템 추가 다이얼로그
    ├── batch_item_card.dart  # 아이템 카드 위젯
    ├── category_dialog.dart  # 카테고리 관리 다이얼로그
    ├── execution_output_dialog.dart # 실행 결과 다이얼로그
    ├── icon_picker_dialog.dart # 아이콘 선택 다이얼로그
    └── sidebar.dart          # 사이드바 위젯
```

## 설치 및 실행

### 요구 사항
- Windows 10/11
- Flutter SDK 3.10 이상
- Visual Studio 2022 (C++ 데스크톱 개발 워크로드)

### 개발 환경 설정

```bash
# 의존성 설치
flutter pub get

# 개발 모드 실행
flutter run -d windows

# 릴리즈 빌드
flutter build windows --release
```

### MSIX 패키지 생성

```bash
# MSIX 패키지 빌드
dart run msix:create
```

생성된 MSIX 파일은 `build/windows/x64/runner/Release/` 폴더에 생성됩니다.

### 설치 방법

1. **개발자 모드 활성화** (MSIX 설치 시 필요)
   - 설정 > 개인 정보 및 보안 > 개발자용 > 개발자 모드 켜기

2. **MSIX 설치**
   - 생성된 `.msix` 파일을 더블클릭하여 설치

3. **또는 직접 실행**
   - `build/windows/x64/runner/Release/batch_provider.exe` 직접 실행

## 사용 방법

### 배치 파일 등록

1. 상단의 **+** 버튼 클릭
2. **Type**에서 "Batch File" 선택
3. 폴더 아이콘을 클릭하여 .bat 또는 .cmd 파일 선택
4. 이름과 설명 입력 (선택)
5. 아이콘과 카테고리 지정 (선택)
6. **Add** 버튼 클릭

### 커맨드 등록

1. 상단의 **+** 버튼 클릭
2. **Type**에서 "Command" 선택
3. 실행할 명령어 입력 (예: `npm start`, `python script.py`)
4. 이름과 설명 입력
5. **Add** 버튼 클릭

### 실행

- 등록된 항목을 **더블클릭**하여 실행
- 또는 항목 우클릭 > **Run** 선택
- 실행 결과는 별도 다이얼로그에서 확인 가능

### 카테고리 관리

1. 사이드바 상단의 **+** 버튼 클릭
2. 카테고리 이름 입력
3. 아이콘과 색상 선택
4. **Add** 버튼 클릭

### 드래그 앤 드롭

- .bat 또는 .cmd 파일을 앱 화면에 드래그하여 간편하게 등록

## 라이선스

MIT License

## 제작자

goochul-im
