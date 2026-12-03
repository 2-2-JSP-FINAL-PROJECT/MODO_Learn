# 📚 MODO_Learn (모두의 강의실)

> **"돈이 없어도, 누구나 좋은 수업을"**
> 흩어진 무료 강의를 초·중·고 학년별로 한곳에 모은 **SDG 4(양질의 교육) 무료 강의 큐레이션 플랫폼**

## 🔗 GitHub Repository
https://github.com/HyeonHo41/MODO_Learn

---

## 📌 프로젝트 소개
모두의 강의실은 EBS · 유튜브 · K-MOOC 등에 흩어진 무료 강의를 **학교급 → 학년 → 과목** 기준으로 한곳에 모으고,
별점·리뷰와 뱃지로 좋은 강의를 쉽게 고를 수 있게 만든 **JSP 기반 강의 큐레이션 웹 서비스**입니다.
사용자가 좋은 강의를 직접 추천하면 관리자가 승인해 게시하고, 부족한 부분은 팀이 만든 자체제작 강의로 채웁니다.

강의를 "모아서 보여 주는" 데서 끝나지 않도록, 장애가 있는 학생도 같은 강의를 볼 수 있게 하는 **접근성 기능 2가지**를 더했습니다.

- 👀 **시각장애인 접근성** : 글자 크기 · 고대비 · 움직임 끄기를 회원별로 저장해 모든 화면에 적용하고, KWCAG 2.2 점검 항목과 화면별 점검 결과를 DB로 관리합니다.
- 👂 **청각장애인 자막 · 수어 뱃지** : 강의별 자막(언어 · 사람/자동) · 수어 · 음성해설 정보를 뱃지와 목록으로 보여 주고, 자막이 있는 유튜브 강의는 자막을 켠 채로 재생합니다.

화면은 JSP, 요청 흐름은 Servlet, 업무 규칙과 DB는 Service · DAO가 담당하는 **MVC(Model 2) 구조**를 기능(패키지)마다 나눠 구현했습니다.

### 🌏 SDG 4 연계
| 세부 목표 | 내용 | 모두의 강의실의 기여 |
|---|---|---|
| 4.1 | 모든 아동의 무상 · 공평 · 양질의 초 · 중등 교육 | 초 · 중 · 고 교과에 맞춘 무료 강의를 학년 · 과목별로 제공 |
| 4.5 | 교육 격차 해소, 취약계층의 동등한 교육 접근 | 비용 없이 누구나 같은 강의에 접근 + 시각 · 청각장애 학생, 다문화 학생(다국어 자막)까지 포함 |

---

## 🗓 개발 기간
- 2026.10.27 ~ 2026.12.14 (7주)

---

## 👥 개발 인원
총 3명 (팀 프로젝트)

- 김현호 : 강의 탐색 · 찜 · 리뷰 · 강의 추천 · 메인 · 접근성 · 자막/수어 · 강의 관리(관리자) · 공통 모듈
- 김재관 : 회원가입 · 로그인 · 로그인 필터
- 김성환 : Q&A · 고객센터(공지사항 · 링크 오류 신고)

---

## 🛠 사용 기술

### Backend
- Java 21
- Jakarta Servlet 6.0 / JSP (어노테이션 `@WebServlet` · `@WebFilter`)
- JDBC (MySQL Connector/J 8.4)
- Apache Tomcat 10.1

### Database
- MySQL 8.0 (테이블 31개 · 뷰 5개 · 인덱스 20개, 수정일은 `ON UPDATE CURRENT_TIMESTAMP`로 자동 갱신)

### Frontend
- HTML5 / CSS3 / JavaScript (프레임워크 없이 직접 작성)
- JSP (스크립틀릿 + 표현식, 공통 `h()` 이스케이프)
- YouTube 임베드 (`youtube-nocookie.com`, 자막 자동 켜기 파라미터)
- localStorage (글자 크기 · 고대비 · 최근 본 강의)

### Tools
- GitHub
- Eclipse (Dynamic Web Project)
- MySQL Workbench / DBeaver

---

## ✨ 주요 기능

### 🔍 강의 탐색
- 3단계 분류 목록 (학교급 초 · 중 · 고 → 학년 → 과목) + 페이징
- 정렬 : 최신순 · 조회수순 · 별점순
- 통합검색 : **전체 / 강의명 / 태그** 범위 선택
- 강의 상세 : 설명 · 출처 · 원본 링크 · 태그 · 자막/수어 정보 · 별점 · 리뷰를 한 화면에, 유튜브 강의는 사이트 안에서 바로 재생
- 조회수 : 강의 상세에 들어갈 때마다 1 증가 (숨김 · 삭제 강의는 증가하지 않고 404)
- 뱃지 자동 표시 : **인기**(조회수 100 이상 + 평균 별점 4.0 이상) · **NEW**(등록 7일 이내) · **자체제작**
- 자체제작 강의 메뉴
- 최근 본 강의 : 오른쪽 바로가기에 마우스를 올리거나 Tab으로 들어가면 위아래로 펼쳐지고, 강의 제목 박스 3개를 ▲▼로 넘겨 보기
  (브라우저에 최대 10개 저장 · 로그인 회원은 아이디별로 따로 저장 · 긴 제목은 "…"으로 줄임)

### 👤 회원 · 마이페이지
- 회원가입 (학교급 · 학년 입력, 아이디 · 이메일 중복 확인) / 로그인 / 로그아웃
- 이용 제한(BLOCKED) 회원 로그인 차단
- **찜(폴더 정리)** : 강의 상세에서 ♡를 누르면 아래에서 올라오는 창에서 담을 폴더 선택 (새 폴더를 만들며 바로 담기 가능)
  - 마이페이지 : 폴더별 찜 목록, 폴더 추가 · 이름 바꾸기 · 삭제, 여러 강의 골라서 폴더 이동, 폴더 전체 비우기
  - 회원마다 기본 폴더 1개 자동 생성 (이름 변경 · 삭제 불가), 폴더는 최대 20개
- 별점(1~5) · 리뷰 (1인 1강의 1리뷰, 수정 · 삭제), 리뷰 정렬(최신순 · 도움순)
- 리뷰 "도움돼요" (1인 1회, 다시 누르면 취소)
- 마이페이지 메뉴 : 찜한 강의 · 내 리뷰 · 내 강의 추천 · 접근성 설정

### 💡 강의 추천 · Q&A · 고객센터
- 강의 추천함 : 링크 · 분류 · 추천 사유 · 자막 정보 제출 → 관리자 승인 시 강의 목록에 게시
- 중복 링크 검사 (이미 등록된 강의 + 대기 중 추천, 유튜브는 영상 ID로 비교)
- 추천 처리 상태 (대기 / 승인 / 반려 + 반려 사유), 검토 대기 중인 추천만 수정 · 삭제 가능
- Q&A 게시판 : 질문 작성 · 수정 · 삭제, 답변 작성 · 삭제 (답변이 달리면 '답변 완료', 모두 지워지면 다시 '답변 대기')
- 공지사항 · 이벤트 (목록 · 상세)
- 링크 오류 신고 (삭제 · 비공개 · 분류 오류 등)

### 🏠 메인 화면
- 과목 바로가기 (좌우로 넘기기)
- 맞춤형 강의검색 (학교급 → 학년 → 과목 · 강의명)
- 강의 탭 : 로그인 시 **내 학년 인기 강의**(학부모 · 교사는 추천 강의) **/ 찜한 강의 / 전체 인기 강의**, 비로그인 시 인기 강의 TOP
- 강의 카드 좌우 넘기기

### 👀 시각장애인 접근성
- 접근성 설정 : 글자 크기(보통 · 크게 · 아주 크게) · 고대비 · 움직임 끄기 · 자막 자동 켜기(먼저 켤 자막 언어)
- 상단 바의 글자 크기 · 고대비 버튼 : 비회원은 브라우저에, 회원은 DB에도 저장 → 다른 기기에서도 같은 설정
- `A11yFilter`가 회원 설정을 세션에 올려 두고 모든 화면(`<html>` 클래스)에 자동 적용
- 키보드만으로 모든 기능 사용 (선택 창 안 Tab 순환 · Esc 닫기 · 닫은 뒤 원래 버튼으로 초점 복귀), 운영체제의 "동작 줄이기" 설정도 따름
- 관리자 접근성 점검 : KWCAG 2.2 점검 항목 33개를 DB로 관리하고 화면별 점검 결과(통과 · 미흡 · 해당 없음)와 원칙별 통계를 기록 (접근성을 "했다"가 아니라 "증명")

### 👂 청각장애인 자막 · 수어 뱃지
- 강의별 자막(한국어 · 영어 · 베트남어 · 중국어 · 일본어 / 사람 · 자동) · 수어 · 음성해설 정보
- CC · 수어 · 음성해설 뱃지, 자막 · 수어 강의만 모아 보는 목록
- 자막 자동 켜기를 설정하면 자막이 켜진 채로 재생 (`cc_load_policy`, 선택한 자막 언어)
- 추천할 때 자막 정보 입력 → 관리자가 확인(검증)한 정보만 뱃지로 표시

### 🛠 관리자
- 강의 관리 (등록 · 수정 · 삭제 · 숨김, 출처 · 난이도 지정, 출처를 '자체제작'으로 고르면 자체제작 뱃지, 유튜브 영상 ID 자동 추출)
- 분류 관리 (학교급 · 학년 · 과목, 학교급 · 학년 없이 과목만 있는 분류도 가능)
- 태그 관리 (태그 등록 · 수정 · 삭제, 강의별 태그 지정)
- 강의 추천 검토 : 승인 / 반려 (승인은 트랜잭션 : 강의 등록 + 태그 + 자막 정보 + 추천 상태 변경)
- 자막 · 수어 정보 확인
- 접근성 점검 (KWCAG 2.2)
- 공지사항 관리 (등록 · 수정 · 삭제)
- 링크 오류 신고 처리

---

## 💡 핵심 구현 포인트

- **기능별 MVC 패키지** : `com.modo.<기능>.{controller, dao, dto, service}` — 기능 하나를 고칠 때 그 패키지만 보면 됨
- **Controller** : `@WebServlet("/기능/*")` 하나가 `getPathInfo()` switch로 목록 · 상세 · 등록 · 수정 · 삭제를 나눠 처리 (GET → forward, POST → redirect)
- **Service가 Connection 관리** : Service에서 `try-with-resources`로 연결을 열고 DAO 메서드에 `conn`을 넘겨 줌 → 여러 DAO 작업을 한 트랜잭션으로 묶기 쉬움
- **트랜잭션** : `setAutoCommit(false)` → 작업 → `commit()`, 실패하면 `DBUtil.rollback()` (추천 승인, 찜 폴더 삭제 · 이동, 리뷰 작성, 태그 지정, Q&A 답변, 신고 접수 등)
  - 다른 Service의 작업도 같은 `conn`을 받아 한 트랜잭션에 참여 (`TagService.saveLectureTags`, `LectureAccessService.saveFromSuggestion`)
- **예외 처리** : 업무 규칙 위반은 `ModoException`(화면 안내 문구), 없는 주소 · 볼 수 없는 강의는 공통 404 화면
- **PRG 패턴** : POST 처리 후 항상 redirect (`?done=` 안내 문구) → 새로고침해도 중복 저장되지 않음
- **이중 안전장치** : Java 검증 + DB 제약조건 (CHECK · UNIQUE · FK)
- **소프트 삭제** : 모든 테이블에 `del_yn` · `reg_date` · `mod_date`, 지웠던 찜 · 태그 · 리뷰를 다시 추가하면 새로 만들지 않고 되살림 (`ON DUPLICATE KEY UPDATE`)
- **Enum으로 코드값 관리** : 학교급 · 출처 · 난이도 · 검색 범위 · 자막 언어 · 신고 사유 등을 Enum으로 두어 오타 · 잘못된 값 차단
- **보안**
  - SHA-256 비밀번호, PreparedStatement(SQL 인젝션 방지), 출력 이스케이프 `h()`(XSS 방지)
  - 로그인 성공 시 세션 ID 교체(`changeSessionId`, 세션 고정 방지), 로그아웃은 POST
  - JSP는 `WEB-INF/views` 아래에 두어 주소로 직접 접근 차단
  - `LoginFilter`가 `/mypage/*`는 로그인, `/admin/*`는 관리자 권한까지 확인

### 요청 처리 흐름
```
브라우저 ─(GET/POST)─▶ [필터 3개] ─▶ Controller ─▶ Service ─▶ DAO ─▶ MySQL
                       ① EncodingFilter (요청 · 응답 UTF-8)
                       ② A11yFilter     (회원 접근성 설정을 세션에 올림)
                       ③ LoginFilter    (/mypage/* 로그인, /admin/* 관리자)
```

---

## 🧩 팀원별 담당 기능

### 🔐 김재관 — 회원가입 · 로그인
- 회원가입 (학교급 · 학년, 아이디 · 이메일 중복 확인), 로그인 / 로그아웃
- 이용 제한(BLOCKED) 회원 로그인 차단
- 공통 : LoginFilter, LoginUser(로그인 세션 정보)

### 💬 김성환 — Q&A · 고객센터
- Q&A 목록 · 상세 · 질문 작성 · 수정 · 삭제
- 답변 작성 · 삭제 (답변이 달리면 질문 상태를 '답변 완료'로)
- 공지사항 · 이벤트 목록 · 상세, 공지사항 관리(관리자)
- 링크 오류 신고 접수, 신고 처리(관리자)

### 📚 김현호 — 강의 · 회원 참여 · 메인 · 접근성 · 공통
- 3단계 분류 목록, 강의 상세 · 영상 재생, 정렬, 통합검색, 뱃지, 자체제작 메뉴, 최근 본 강의
- 찜(폴더 정리), 별점 · 리뷰 · 도움돼요, 마이페이지 (찜 · 내 리뷰 · 내 강의 추천 · 접근성 설정)
- 강의 추천함, 중복 링크 검사, 추천 승인 · 반려(관리자)
- 메인 화면 (과목 바로가기 · 맞춤형 강의검색 · 강의 탭)
- 시각장애인 접근성 (설정 · A11yFilter · KWCAG 점검), 청각장애인 자막 · 수어 뱃지
- 관리자 : 강의 · 분류 · 태그 관리, 자막 · 수어 확인
- 공통 : DBUtil, YoutubeUtil, EncodingFilter, Enum, header · footer, 404 화면, CSS · JS, DB 스크립트

---

## 🗂 프로젝트 구조
```
MODO_Learn/
├─ src/main/java/com/modo/
│   ├─ common/      공통 : util(DBUtil · PasswordUtil · YoutubeUtil), filter(Encoding · A11y · Login),
│   │               exception(ModoException), enums(SchoolLevel · SourceType · Difficulty · YnType)
│   ├─ main/        메인 화면
│   ├─ member/      회원가입 · 로그인                                   (김재관)
│   ├─ lecture/     강의 목록 · 상세 · 검색 · 강의 관리(관리자)
│   ├─ category/    분류 관리(관리자)
│   ├─ tag/         태그 관리(관리자)
│   ├─ favorite/    찜 · 찜 폴더
│   ├─ review/      별점 · 리뷰 · 도움돼요
│   ├─ suggestion/  강의 추천 · 추천 검토(관리자)
│   ├─ a11y/        접근성 설정 · KWCAG 점검(관리자)
│   ├─ access/      자막 · 수어 · 음성해설 (목록 · 관리자 확인)
│   ├─ qna/         Q&A                                                 (김성환)
│   ├─ notice/      공지사항 · 공지 관리(관리자)                         (김성환)
│   └─ report/      링크 오류 신고 · 신고 처리(관리자)                    (김성환)
│        └─ 각 기능 폴더 안 : controller / dao / dto / service
└─ src/main/webapp/
    ├─ index.jsp                 /main 으로 이동
    ├─ css/  common.css          공통 (헤더 · 푸터 · 버튼 · 선택 창 · 고대비 · 글자 크기 · 움직임 끄기)
    │        main.css · lecture.css · page.css   메인 / 강의 / 마이페이지 · 관리자 · 회원 화면
    ├─ js/   common.js           전체 메뉴 · 글자 크기 · 고대비 · 맨 위로 · 최근 본 강의
    │        main.js · favorite.js              메인 화면 / 찜 폴더 · 선택 창
    └─ WEB-INF/
        ├─ web.xml               404 오류 화면 연결 (서블릿 · 필터는 어노테이션으로 등록)
        ├─ lib/                  mysql-connector-j-8.4.0.jar
        └─ views/                JSP (컨트롤러를 거쳐서만 접근)
            ├─ common/  header · footer · paging (.jspf)
            ├─ main.jsp  lecture/  member/  mypage/  suggest/  qna/  error/
            └─ admin/   lecture · category · tag · suggest · access · a11y · notice · report
```

---

## 🏗 아키텍처

```mermaid
flowchart LR
    B["🌐 Browser<br/>JSP + common.js"] -->|GET / POST| F

    subgraph F["Filter Chain"]
        direction TB
        F1["① Encoding<br/>(UTF-8)"] --> F2["② A11y<br/>(접근성 설정)"] --> F3["③ Login<br/>(/mypage/* · /admin/*)"]
    end

    F --> C["Controller<br/>@WebServlet<br/>getPathInfo() switch"]
    C --> S["Service<br/>업무 규칙 검증<br/>Connection · 트랜잭션"]
    S --> D["DAO<br/>PreparedStatement"]
    D --> O[("MySQL 8.0<br/>31 tables · 5 views")]
    C -->|forward| V["JSP (WEB-INF/views)<br/>h() escape"]
```

| 계층 | 책임 | **하지 않는 것** |
|---|---|---|
| **JSP** (View) | 컨트롤러가 넘긴 request 속성 출력, 모든 값 `h()` 이스케이프 | DB 접근, 업무 판단 |
| **Controller** | 파라미터 · 형식 검사, GET → forward / POST → redirect | SQL, Connection, 트랜잭션 |
| **Service** (Model) | Connection 열기, 여러 SQL을 묶는 트랜잭션, 업무 규칙 (승인 · 폴더 규칙 · 중복 검사) | 화면 출력 |
| **DAO** (Model) | `?` 바인딩 SQL 실행, ResultSet → DTO 변환 | 업무 판단, 커밋 |

---

## ✨ ERD
시스템의 데이터베이스 구조를 나타낸 ERD입니다. (테이블 31개 = 기본 15개 + 창의성 16개, 뷰 5개)

(ERD 이미지 첨부)

| 담당 | 테이블 |
|---|---|
| 팀원 김재관 | member |
| 팀원 김성환 | question, answer, notice, report |
| 팀원 김현호 | category, lecture, tag, lecture_tag, favorite_folder, favorite, review, review_like, suggestion, a11y_setting, a11y_guide, a11y_check, lecture_access |
| 설계만 (이번 범위에서 구현하지 않음) | lecture_file, mascot_level, mascot_costume, member_growth, exp_rule, exp_log, watch_log, level_history, quiz, quiz_item, quiz_result, quiz_answer, wrong_note |

| 뷰 | 내용 | 사용 |
|---|---|---|
| lecture_summary | 강의 + 분류 + 평균 별점 · 리뷰 수 + 인기 · NEW 여부 | 강의 목록 · 상세 · 메인 |
| question_summary | 질문 + 작성자 이름 · 분류 · 답변 수 | Q&A |
| lecture_access_summary | 강의별 자막 · 수어 · 음성해설 뱃지 | 자막 · 수어 |
| growth_summary | 회원 경험치 · 레벨 · 진행률 | 설계만 |
| quiz_summary | 퀴즈 + 분류 · 통과 점수 · 문항 수 | 설계만 |

---

## ▶ 실행 방법

1. **DB 만들기** — MySQL Workbench / DBeaver에서 root 계정으로 접속해 DB를 만듭니다.
   ```sql
   CREATE DATABASE modo_learn DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
   ```
2. **테이블 만들기** — `modo_learn` DB를 선택한 상태에서 `MODO_Learn1125_mysql.sql` 전체를 실행합니다. (테이블 31개 · 뷰 5개, 데이터는 없음)
   - 다시 실행하면 기존 테이블과 데이터가 모두 지워지고 새로 만들어집니다.
3. **샘플 데이터 (선택)**
   - `MODO_Learn_dummy_lecture.sql` : 분류 9개 + 강의 10개 (한 번만 실행, 강의 링크는 예시 주소)
   - `MODO_Learn_a11y_guide_data.sql` : KWCAG 2.2 점검 항목 33개
4. **프로젝트 가져오기** — Eclipse에서 `File → Import → Existing Projects into Workspace`로 MODO_Learn을 가져옵니다. (Java 21, 대상 런타임 Apache Tomcat v10.1)
5. **서버 실행** — Servers 탭에서 Tomcat v10.1에 MODO_Learn을 추가(Add and Remove)하고 Start 합니다.
6. **접속** — 브라우저에서 `http://localhost:8080/MODO_Learn` 으로 접속합니다.

> DB 접속 정보가 다르면 `src/main/java/com/modo/common/util/DBUtil.java`의 `URL` · `USER` · `PASSWORD`를 수정합니다.

### 테스트 계정
샘플 회원은 넣어 두지 않았습니다. 화면에서 회원가입한 뒤 사용합니다.
관리자 화면(`/admin/...`)을 쓰려면 가입한 계정의 권한을 바꿉니다.
```sql
UPDATE member SET member_role = 'ADMIN' WHERE member_id = '가입한아이디';
```

---

## 📸 시연 화면
<img width="1831" height="1301" alt="image" src="https://github.com/user-attachments/assets/3257ee70-efe2-416c-a139-5d761ea7e867" />
<img width="1770" height="1304" alt="image" src="https://github.com/user-attachments/assets/2c72bd7d-05cf-4a65-9f7e-a03f792b782e" />

