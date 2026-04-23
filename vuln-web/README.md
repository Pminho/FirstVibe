# 웹 취약점 실습 환경 (Intentionally Vulnerable Web Application)

> **경고**: 이 애플리케이션은 의도적으로 취약하게 제작된 교육용 환경입니다.
> 반드시 격리된 로컬 또는 사설 네트워크 환경에서만 운영하십시오.
> 인터넷에 공개하거나 외부에서 접근 가능한 환경에 절대 배포하지 마십시오.

---

## 프로젝트 개요

OWASP Top 10 기반 웹 취약점 실습용 JSP 애플리케이션입니다.
커뮤니티 게시판 형태로 구성되어 있으며, 다음 취약점을 실습할 수 있습니다.

- SQL Injection (인증 우회, 데이터 추출)
- 파일 업로드 취약점 (Unrestricted File Upload → RCE)
- Path Traversal (임의 파일 다운로드)
- HTTP Response Splitting (헤더 인젝션)
- XSS (저장형 / 반사형)
- 평문 비밀번호 저장
- 취약한 인증/세션 관리

---

## 실행 환경

| 항목 | 내용 |
|------|------|
| 운영체제 | Windows 10/11 |
| 웹 서버 | Apache Tomcat 8.5 또는 9.x |
| 언어 | Java (JSP) |
| 데이터베이스 | MySQL 5.7 이상 |
| DB 이름 | testdb |
| DB 계정 | root / root (실습 전용) |
| JDBC | com.mysql.cj.jdbc.Driver |
| 파일 업로드 | cos.jar (MultipartRequest) |

---

## 배포 경로 (Windows 기준)

```
C:\Program Files\Apache Software Foundation\Tomcat 8.5\webapps\test\
```

해당 위치에 이 저장소의 전체 파일을 복사하여 사용합니다.

접속 URL: `http://localhost:8080/test/Webcontent/login.jsp`

---

## 디렉토리 구조

```
/
├── include/
│   └── dbconn.jsp          # DB 연결 공통 파일
├── Webcontent/
│   ├── css/
│   │   └── style.css       # 공통 스타일
│   ├── js/
│   │   └── common.js       # 공통 스크립트
│   ├── upload/             # 파일 업로드 저장 디렉토리 (취약점 실습용)
│   ├── *.jsp               # 각 기능 JSP 파일
│   └── web.xml             # 웹 앱 설정
├── docs/
│   ├── 취약점_목록.md
│   ├── SQL_Injection_실습.md
│   ├── 파일업로드_실습.md
│   └── Path_Traversal_실습.md
├── sql/
│   ├── init_testdb.sql     # DB 생성 및 초기화 스크립트
│   └── sample_data.sql     # 더미 데이터 스크립트
└── README.md
```

---

## 초기 설정 절차

### 1. MySQL DB 초기화

MySQL에 접속하여 다음 스크립트를 실행합니다.

```bash
mysql -u root -p < sql/init_testdb.sql
mysql -u root -p < sql/sample_data.sql
```

또는 MySQL Workbench / HeidiSQL 등으로 파일을 열어 실행합니다.

### 2. Tomcat에 배포

이 저장소 전체를 Tomcat의 webapps 하위에 `test` 폴더로 복사합니다.

```
xcopy /E /I . "C:\Program Files\Apache Software Foundation\Tomcat 8.5\webapps\test"
```

### 3. JDBC 드라이버 확인

`mysql-connector-java-*.jar` 파일이 다음 경로 중 하나에 있어야 합니다.

- `C:\Program Files\Apache Software Foundation\Tomcat 8.5\lib\`
- 또는 `WEB-INF/lib/` (별도 구성 시)

cos.jar도 동일한 경로에 필요합니다.

### 4. Tomcat 시작 및 접속

Tomcat을 시작한 후 브라우저에서 접속합니다.

```
http://localhost:8080/test/Webcontent/login.jsp
```

기본 계정:
- 관리자: admin / admin1234
- 일반 사용자: user1 / user1234

---

## 업로드 디렉토리 관리

실습 후 `Webcontent/upload/` 디렉토리의 파일을 정리합니다.
특히 `.jsp` 확장자의 웹쉘 파일이 남아있지 않도록 주의합니다.

```bash
# upload 디렉토리 내 파일 목록 확인
dir "C:\Program Files\Apache Software Foundation\Tomcat 8.5\webapps\test\Webcontent\upload\"
```

---

## 실습 가이드

`docs/` 디렉토리의 문서를 참조하세요.

- [취약점 목록](docs/취약점_목록.md)
- [SQL Injection 실습](docs/SQL_Injection_실습.md)
- [파일 업로드 실습](docs/파일업로드_실습.md)
- [Path Traversal 실습](docs/Path_Traversal_실습.md)

---

## 격리 운영 원칙

1. 이 환경은 **절대 인터넷에 공개하지 않는다.**
2. 실습 후 업로드 디렉토리를 정리한다.
3. Tomcat 포트(8080)는 로컬 또는 실습용 사설 네트워크에서만 열려 있어야 한다.
4. DB 계정(root/root)은 실습 환경 전용이며, 운영 환경에 절대 사용하지 않는다.
5. 실습 VM 또는 로컬 PC 전용으로 운영하고, 사용 후 스냅샷으로 복구한다.
