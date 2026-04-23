# 웹 취약점 테스트 사이트 재구축 실행 계획

> 작성일: 2026-04-23
> 기준 문서: `PLAN.md`
> 목적: 재구축 작업을 실제 구현 단위로 분해하고, 순서/테스트/커밋 기준을 명확히 정의

---

## 1. 전제 및 작업 원칙

- 현재 저장소 기준 확인 가능한 문서는 `PLAN.md`뿐이며, 실제 JSP 소스는 아직 반영되지 않은 상태로 간주한다.
- 본 문서는 `PLAN.md`의 재구축 방향을 실제 실행 가능한 작업 단위로 전환한 문서다.
- 목표는 **취약점 실습 구조는 유지**하면서 **UTF-8 통일, 구조 정리, 실습 문서화**를 완료하는 것이다.
- 운영 환경 전제는 Windows이며, 배포 기준 경로와 테스트 시나리오도 Windows 기준으로 검토한다.
- 교육용 취약 환경이므로, 보안 취약점은 제거 대상이 아니라 **명시적 유지 대상**과 **의도적 노출 범위 관리 대상**으로 구분한다.

---

## 2. 목표 산출물

- JSP 기반 웹 애플리케이션 전체 소스
- 공통 DB 연결 파일
- `web.xml` 포함 웹 설정 파일
- 게시판/공지/회원/관리자 기능 JSP 일체
- 업로드 디렉토리 및 정적 리소스 디렉토리
- DB 초기화 SQL 스크립트
- 실습 가이드 문서
- 취약점 위치 주석이 포함된 교육용 코드

---

## 3. 권장 파일 구조

`PLAN.md` 기준 권장 구조는 아래와 같다.

```text
/test/
├── include/
│   └── dbconn.jsp
├── Webcontent/
│   ├── css/
│   │   └── style.css
│   ├── js/
│   │   └── common.js
│   ├── upload/
│   ├── login.jsp
│   ├── login_proc.jsp
│   ├── logout.jsp
│   ├── home.jsp
│   ├── join.jsp
│   ├── join_proc.jsp
│   ├── join_check.jsp
│   ├── join_del.jsp
│   ├── id_check.jsp
│   ├── list.jsp
│   ├── view.jsp
│   ├── write.jsp
│   ├── write_ok.jsp
│   ├── edit.jsp
│   ├── edit_ok.jsp
│   ├── delete_ok.jsp
│   ├── download.jsp
│   ├── notice.jsp
│   ├── view_notice.jsp
│   ├── write_notice.jsp
│   ├── write_notice_ok.jsp
│   ├── edit_notice.jsp
│   ├── edit_notice_ok.jsp
│   ├── delete_notice_ok.jsp
│   ├── user_page.jsp
│   ├── user_proc.jsp
│   ├── user_view.jsp
│   ├── user_del.jsp
│   ├── admin_page.jsp
│   ├── admin_proc.jsp
│   ├── check_proc.jsp
│   ├── getCookie.jsp
│   ├── custom_error.jsp
│   ├── 400error.jsp
│   └── web.xml
└── docs/
    ├── 취약점_목록.md
    ├── SQL_Injection_실습.md
    ├── 파일업로드_실습.md
    └── Path_Traversal_실습.md
```

보조 파일도 함께 관리한다.

- `sql/init_testdb.sql`: DB 생성 및 초기 데이터 적재
- `sql/sample_data.sql`: 더미 게시글/공지사항 데이터
- `README.md`: 실행 방법, 환경 전제, 주의사항

---

## 4. 구현 순서

구현은 반드시 공통 기반부터 시작한다. 인증/게시판을 먼저 열고, 이후 관리자/문서화로 확장한다.

### Phase 0. 초기 세팅

목표:
- 디렉토리 뼈대 생성
- 개발/배포 기준 경로 정리
- DB 스크립트 초안 작성

작업:
- `include/`, `Webcontent/`, `docs/`, `sql/` 디렉토리 생성
- `upload/`, `css/`, `js/` 하위 디렉토리 생성
- `README.md`에 실행 환경과 격리 운영 원칙 명시
- `sql/init_testdb.sql` 초안 작성

완료 기준:
- 프로젝트가 빈 골격이라도 배포 가능한 구조를 갖춤
- DB 초기화 절차가 문서화됨

### Phase 1. 공통 기반

목표:
- 전체 인코딩 정책 통일
- 공통 DB 연결과 에러 처리 기반 완성

작업:
- `include/dbconn.jsp` 작성
- JDBC 드라이버 문자열을 `com.mysql.cj.jdbc.Driver`로 반영
- DB URL에 UTF-8/타임존 파라미터 반영
- `Webcontent/web.xml` 작성
- 인코딩 필터 추가
- `custom_error.jsp`, `400error.jsp` 작성

완료 기준:
- 공통 include 및 웹 설정이 유효
- 모든 신규 JSP가 동일한 인코딩 정책을 따를 수 있는 상태

### Phase 2. 인증/회원가입

목표:
- 로그인, 로그아웃, 회원가입 흐름 구현
- 의도된 SQL Injection 포인트 유지

작업:
- `login.jsp`, `login_proc.jsp`, `logout.jsp`
- `join.jsp`, `join_proc.jsp`, `join_check.jsp`, `id_check.jsp`, `join_del.jsp`
- `home.jsp` 최소 진입 화면 작성
- 취약점 유지 파일에는 주석 추가

완료 기준:
- 일반 사용자/관리자 로그인 흐름 동작
- 회원가입 신청 및 중복 확인 동작

### Phase 3. 게시판

목표:
- 게시글 CRUD와 첨부파일/다운로드 흐름 구현
- SQL Injection, 파일 업로드, Path Traversal, Response Splitting 실습 포인트 배치

작업:
- `list.jsp`, `view.jsp`, `write.jsp`, `write_ok.jsp`
- `edit.jsp`, `edit_ok.jsp`, `delete_ok.jsp`, `download.jsp`
- 파일 업로드 경로 및 접근 방식 정리
- 취약 포인트 주석 추가

완료 기준:
- 게시글 작성/조회/수정/삭제/다운로드 전 과정 동작
- 실습용 공격 포인트가 재현 가능

### Phase 4. 공지사항/관리자

목표:
- 공지사항 관리 기능과 관리자 페이지 구현
- 관리자 기능의 의도된 취약 동작 유지

작업:
- `notice.jsp`, `view_notice.jsp`, `write_notice.jsp`, `write_notice_ok.jsp`
- `edit_notice.jsp`, `edit_notice_ok.jsp`, `delete_notice_ok.jsp`
- `admin_page.jsp`, `admin_proc.jsp`, `check_proc.jsp`

완료 기준:
- 공지사항 CRUD 동작
- 관리자 페이지 접근 및 사용자 관리 흐름 동작

### Phase 5. 마이페이지/회원정보

목표:
- 회원 정보 조회/수정/탈퇴 기능 완성

작업:
- `user_page.jsp`, `user_proc.jsp`, `user_view.jsp`, `user_del.jsp`
- 세션 연계 화면 흐름 정리

완료 기준:
- 로그인 사용자 기준 회원정보 흐름 동작
- 의도된 취약 쿼리 위치 유지

### Phase 6. 정적 리소스 및 사용성 정리

목표:
- 화면 공통 스타일과 스크립트 분리
- 실습자가 구조를 읽기 쉬운 상태로 정리

작업:
- `css/style.css`, `js/common.js` 작성
- 공통 UI 요소 정리
- 폼/테이블/버튼 스타일 통일

완료 기준:
- 모든 화면이 깨지지 않고 탐색 가능
- 실습 및 데모 진행이 가능한 수준의 UI 확보

### Phase 7. 문서화 및 최종 점검

목표:
- 실습 가이드와 운영 주의사항 완성

작업:
- `docs/취약점_목록.md`
- `docs/SQL_Injection_실습.md`
- `docs/파일업로드_실습.md`
- `docs/Path_Traversal_실습.md`
- 배포 전 정리 항목 점검

완료 기준:
- 실습자가 문서만 보고 공격 포인트를 따라갈 수 있음
- 운영자가 격리 환경 주의사항을 확인할 수 있음

---

## 5. 상세 작업 체크리스트

### 공통

- [ ] 모든 JSP 상단에 UTF-8 page directive 적용
- [ ] 공통 include 경로 규칙 통일
- [ ] DB 연결 예외 처리 방식 통일
- [ ] 한글 입력/출력/DB 저장 흐름 점검
- [ ] 취약점 주석 표기 규칙 통일

### 인증/회원

- [ ] 로그인/로그아웃 동작 확인
- [ ] 일반 사용자와 관리자 권한 분기 확인
- [ ] 회원가입 입력 필드와 DB 컬럼 매핑 확인
- [ ] 중복체크 흐름 확인

### 게시판/공지

- [ ] 목록 조회, 검색, 상세 조회 확인
- [ ] 작성/수정/삭제 흐름 확인
- [ ] 첨부파일 업로드/다운로드 확인
- [ ] 조회수 증가 로직 확인

### 관리자/마이페이지

- [ ] 관리자 사용자 목록 확인
- [ ] 회원정보 조회/수정/탈퇴 확인
- [ ] 세션 기반 사용자 식별 확인

### 문서/운영

- [ ] 실습 가이드 작성
- [ ] 초기 데이터 스크립트 작성
- [ ] 업로드 디렉토리 취급 정책 명시
- [ ] 인터넷 비공개 운영 경고 문구 반영

---

## 6. 테스트 포인트

테스트는 기능 검증과 실습 포인트 검증을 분리한다.

### 6-1. 환경/인코딩 테스트

- [ ] DB 생성 시 `utf8mb4`로 생성되는지 확인
- [ ] 한글 회원명/게시글 제목/본문이 깨지지 않는지 확인
- [ ] GET/POST 요청 모두 한글 파라미터가 정상 처리되는지 확인
- [ ] JSP 응답 헤더의 charset이 UTF-8인지 확인

### 6-2. 기능 테스트

- [ ] 로그인 성공/실패가 정상 분기되는지 확인
- [ ] 회원가입 신청 데이터가 저장되는지 확인
- [ ] 게시글 작성 후 목록/상세에 노출되는지 확인
- [ ] 게시글 수정/삭제 후 결과가 반영되는지 확인
- [ ] 공지사항 작성/수정/삭제가 동작하는지 확인
- [ ] 마이페이지에서 회원정보 조회/수정/탈퇴가 가능한지 확인
- [ ] 첨부파일 업로드 및 다운로드가 가능한지 확인

### 6-3. 취약점 재현 테스트

- [ ] `login_proc.jsp`에서 인증 우회 SQL Injection 재현 확인
- [ ] `list.jsp` 검색 파라미터 기반 SQL Injection 재현 확인
- [ ] `id_check.jsp`, `join_check.jsp`, `user_page.jsp`, `admin_page.jsp`, `notice.jsp`의 인젝션 포인트 확인
- [ ] `write_ok.jsp`, `edit_ok.jsp`, `write_notice_ok.jsp`에서 파일 업로드 제한 부재 확인
- [ ] `download.jsp`에서 상대경로 기반 다운로드 시도 확인
- [ ] `view.jsp`에서 헤더 인젝션 입력이 처리되는지 확인
- [ ] 게시글/검색 출력에서 XSS 가능성이 남아 있는지 확인

### 6-4. 운영 안전성 테스트

- [ ] 실습 환경 외부 노출 차단 여부 확인
- [ ] 업로드 디렉토리 초기화 절차 확인
- [ ] 기본 관리자 계정 및 더미 계정 생성 여부 확인
- [ ] 에러 페이지가 지정한 JSP로 연결되는지 확인

---

## 7. 커밋 단위

커밋은 기능 묶음보다 **검증 가능한 작업 단위**로 자른다. 너무 큰 커밋을 피하고, 취약점 유지 목적이 드러나도록 메시지를 작성한다.

### 권장 커밋 시퀀스

1. 프로젝트 골격 및 기본 문서
- 디렉토리 생성
- `README.md`
- `sql/init_testdb.sql`

예시:
`docs: 재구축용 프로젝트 골격과 초기 실행 문서 추가`

2. 공통 인코딩 및 DB 연결
- `dbconn.jsp`
- `web.xml`
- 에러 페이지

예시:
`feat: UTF-8 공통 설정과 DB 연결 기반 추가`

3. 인증 및 회원가입 화면/처리
- 로그인/로그아웃
- 회원가입 및 중복체크

예시:
`feat: 인증 및 회원가입 기능 초안 구현`

4. 인증 관련 취약점 주석 정리
- `login_proc.jsp`
- `join_check.jsp`
- `id_check.jsp`

예시:
`docs: 인증 영역 취약점 주석 및 실습 포인트 정리`

5. 게시판 기본 CRUD
- 목록/상세/작성/수정/삭제

예시:
`feat: 자유게시판 CRUD 흐름 구현`

6. 게시판 취약점 포인트 반영
- SQL Injection
- 파일 업로드
- Response Splitting
- Path Traversal

예시:
`feat: 게시판 실습용 취약 동작과 주석 반영`

7. 공지사항 및 관리자 기능

예시:
`feat: 공지사항 및 관리자 페이지 구현`

8. 마이페이지/회원정보 기능

예시:
`feat: 회원정보 조회 수정 탈퇴 기능 구현`

9. 정적 리소스 정리
- `css/style.css`
- `js/common.js`

예시:
`style: 공통 스타일과 스크립트 분리`

10. 실습 문서 및 최종 점검
- `docs/*.md`
- 샘플 데이터 보강

예시:
`docs: 취약점 실습 가이드와 최종 운영 문서 추가`

---

## 8. 작업 우선순위 판단 기준

다음 조건을 만족하는 순서로 작업한다.

1. 다른 파일의 기반이 되는 공통 요소를 먼저 구현한다.
2. 실습 시나리오의 핵심 흐름인 로그인과 게시판을 먼저 연다.
3. 재현 가능한 취약점 포인트는 기능 구현 직후 붙인다.
4. 문서화는 마지막이 아니라 각 Phase 완료 직후 초안을 병행한다.
5. 테스트는 Phase 종료 시점마다 수행하고, 마지막에 전체 회귀 점검을 한다.

---

## 9. 리스크 및 대응

### 리스크 1. 인코딩 문제 재발

원인:
- JSP page directive 누락
- JDBC URL 옵션 누락
- DB 문자셋 불일치

대응:
- JSP 템플릿 공통 헤더화
- DB 생성 스크립트에 문자셋 명시
- Phase 1 종료 시 한글 회귀 테스트 수행

### 리스크 2. 취약점이 의도보다 약하거나 과도하게 막힘

원인:
- 리팩터링 과정에서 입력 검증 또는 이스케이프가 우연히 추가됨

대응:
- 취약 파일 목록을 기준으로 재현 테스트 케이스를 따로 유지
- 각 취약 파일에 주석으로 실습 포인트 명시

### 리스크 3. 업로드/다운로드 경로가 Windows 환경과 어긋남

원인:
- 경로 구분자, 절대경로 가정 차이

대응:
- Windows 기준 경로 테스트 케이스 별도 점검
- 업로드 경로 문서화

### 리스크 4. 실습 환경이 외부에 노출될 가능성

원인:
- 배포 설정 누락
- 테스트 후 정리 미흡

대응:
- `README.md`와 실습 문서에 격리 환경 경고 반복 명시
- 최종 체크리스트에 운영 점검 항목 포함

---

## 10. 최종 완료 조건

아래 조건을 모두 만족하면 구현 완료로 본다.

- 파일 구조가 `PLAN.md`의 목표 구조와 대체로 일치한다.
- 모든 핵심 JSP가 UTF-8 기준으로 동작한다.
- `testdb` 생성 스크립트로 초기 환경 재현이 가능하다.
- 로그인, 회원가입, 게시판, 공지사항, 관리자, 마이페이지가 동작한다.
- 지정된 취약점이 각 파일에서 재현 가능하다.
- 실습 문서만으로 기본 실습 흐름을 따라갈 수 있다.
- 격리 운영 및 정리 절차가 문서화되어 있다.

---

## 11. 주차별 체크리스트

일정은 기본적으로 6주를 기준으로 잡는다. 실제 소스 유입 시점이나 인력 상황에 따라 조정할 수 있지만, 순서는 되도록 유지한다.

### 1주차. 기반 구조와 실행 환경 정리

목표:
- 프로젝트 골격 확보
- DB/인코딩/배포 전제 정리

체크리스트:
- [x] `include/`, `Webcontent/`, `docs/`, `sql/` 디렉토리 생성
- [x] `css/`, `js/`, `upload/` 하위 디렉토리 생성
- [x] `README.md` 초안 작성
- [x] `sql/init_testdb.sql` 초안 작성
- [x] Windows 기준 배포 경로와 Tomcat 배치 위치 정리 (README.md에 반영)
- [x] `dbconn.jsp` 설계안 확정
- [x] `web.xml` 기본 구조 초안 작성

주차 종료 산출물:
- 프로젝트 기본 디렉토리 구조
- 초기 실행 문서
- DB 초기화 초안

주차 종료 확인:
- [x] 로컬 또는 테스트 환경에 배포 가능한 최소 골격 확보
- [x] DB 생성 절차만으로 `testdb` 생성 가능

### 2주차. 공통 설정과 인증 기능 구현

목표:
- UTF-8 공통 기반 완료
- 로그인/회원가입 흐름 동작

체크리스트:
- [x] `include/dbconn.jsp` 작성
- [x] `Webcontent/web.xml` 작성 및 인코딩 필터 반영
- [x] `custom_error.jsp`, `400error.jsp` 작성
- [x] `login.jsp`, `login_proc.jsp`, `logout.jsp` 작성
- [x] `join.jsp`, `join_proc.jsp`, `join_check.jsp`, `id_check.jsp`, `join_del.jsp` 작성
- [x] `home.jsp` 최소 화면 작성
- [x] 인증 관련 취약점 주석 추가

주차 종료 산출물:
- 공통 설정 파일
- 인증/회원가입 기능 초안

주차 종료 확인:
- [ ] 한글 로그인/회원가입 입력이 깨지지 않음 (Tomcat 배포 후 확인 필요)
- [ ] 로그인 성공/실패 분기 확인 (Tomcat 배포 후 확인 필요)
- [ ] 관리자/일반 사용자 계정 테스트 가능 (Tomcat 배포 후 확인 필요)

### 3주차. 게시판 기본 기능 구현

목표:
- 게시판 CRUD 동작 확보
- 파일 첨부 흐름 연결

체크리스트:
- [x] `list.jsp`, `view.jsp` 작성
- [x] `write.jsp`, `write_ok.jsp` 작성
- [x] `edit.jsp`, `edit_ok.jsp` 작성
- [x] `delete_ok.jsp`, `download.jsp` 작성
- [ ] 게시판 목록/상세/작성/수정/삭제 흐름 점검 (Tomcat 배포 후 확인 필요)
- [ ] 첨부파일 저장 위치와 다운로드 흐름 점검 (Tomcat 배포 후 확인 필요)

주차 종료 산출물:
- 게시판 기능 전체 초안

주차 종료 확인:
- [ ] 게시글 등록 후 목록과 상세에서 조회 가능 (Tomcat 배포 후 확인 필요)
- [ ] 게시글 수정/삭제가 반영됨 (Tomcat 배포 후 확인 필요)
- [ ] 첨부파일 업로드 및 다운로드 기본 흐름 확인 (Tomcat 배포 후 확인 필요)

### 4주차. 취약점 포인트 반영 및 재현 점검

목표:
- 교육용 취약 동작을 명확히 배치
- 실습 시나리오 재현 가능 상태 확보

체크리스트:
- [x] `login_proc.jsp` SQL Injection 포인트 점검 (주석 및 취약 코드 반영 완료)
- [x] `list.jsp`, `edit.jsp`, `notice.jsp`, `user_page.jsp`, `admin_page.jsp` 쿼리 취약점 점검
- [x] `write_ok.jsp`, `edit_ok.jsp`, `write_notice_ok.jsp` 업로드 취약 동작 점검
- [x] `download.jsp` Path Traversal 포인트 점검
- [x] `view.jsp` Response Splitting 포인트 점검
- [x] 출력부 XSS 가능 지점 확인 (list.jsp, view.jsp, getCookie.jsp)
- [x] 각 파일에 취약점 주석 표기 통일

주차 종료 산출물:
- 취약점 주석이 정리된 실습용 코드
- 취약점 재현 체크 결과

주차 종료 확인:
- [ ] 계획된 취약점이 의도대로 재현됨 (Tomcat 배포 후 확인 필요)
- [x] 우연한 방어 코드가 들어가지 않았음

### 5주차. 공지사항, 관리자, 마이페이지 구현

목표:
- 주변 기능 완성
- 전체 사용자 흐름 연결

체크리스트:
- [x] `notice.jsp`, `view_notice.jsp`, `write_notice.jsp`, `write_notice_ok.jsp` 작성
- [x] `edit_notice.jsp`, `edit_notice_ok.jsp`, `delete_notice_ok.jsp` 작성
- [x] `admin_page.jsp`, `admin_proc.jsp`, `check_proc.jsp` 작성
- [x] `user_page.jsp`, `user_proc.jsp`, `user_view.jsp`, `user_del.jsp` 작성
- [ ] 세션 연동 화면 흐름 점검 (Tomcat 배포 후 확인 필요)
- [ ] 관리자 페이지 접근 흐름 점검 (Tomcat 배포 후 확인 필요)

주차 종료 산출물:
- 공지사항 기능
- 관리자 기능
- 마이페이지 기능

주차 종료 확인:
- [ ] 관리자 기능 접근과 사용자 목록 조회 가능 (Tomcat 배포 후 확인 필요)
- [ ] 회원정보 조회/수정/탈퇴 가능 (Tomcat 배포 후 확인 필요)
- [ ] 공지사항 CRUD 가능 (Tomcat 배포 후 확인 필요)

### 6주차. 문서화, UI 정리, 최종 점검

목표:
- 실습 문서 완성
- 전체 회귀 점검 완료

체크리스트:
- [x] `css/style.css`, `js/common.js` 정리
- [x] 공통 UI 및 화면 스타일 마감
- [ ] `docs/취약점_목록.md` 작성 (미완료)
- [ ] `docs/SQL_Injection_실습.md` 작성 (미완료)
- [ ] `docs/파일업로드_실습.md` 작성 (미완료)
- [ ] `docs/Path_Traversal_실습.md` 작성 (미완료)
- [x] `sql/sample_data.sql` 작성
- [ ] 기능 테스트 전체 재수행 (Tomcat 배포 후 확인 필요)
- [ ] 취약점 재현 테스트 전체 재수행 (Tomcat 배포 후 확인 필요)
- [ ] 운영 안전성 체크리스트 최종 점검 (Tomcat 배포 후 확인 필요)

주차 종료 산출물:
- 실습 가이드 문서 (docs/ 문서 작성 잔여)
- 샘플 데이터 ✅
- 최종 점검 결과 (배포 후 확인 필요)

주차 종료 확인:
- [ ] 실습 문서만으로 학습 진행 가능 (docs/ 문서 작성 후 확인)
- [ ] 전체 기능 회귀 테스트 통과 (Tomcat 배포 후 확인 필요)
- [ ] 격리 운영 주의사항 반영 완료 (README.md에 반영됨)

---

## 12. 주차 운영 규칙

- 각 주차 시작 전 해당 주차 목표와 완료 기준을 다시 확인한다.
- 각 주차 종료 시 구현 완료 여부와 별도로 테스트 완료 여부를 체크한다.
- 다음 주차로 넘어가기 전에 미완료 항목은 반드시 이월 목록으로 기록한다.
- 커밋은 주차 기준이 아니라 기능 검증 기준으로 자르되, 주차 종료 시점에는 작업 내역을 별도 정리한다.
- 4주차 이후에는 기능 추가보다 취약점 재현성과 문서 품질을 더 우선한다.
