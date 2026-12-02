-- =====================================================================
-- MODO_Learn (모두의 강의실) : 테이블 구조 스크립트 (MySQL 8.0)       2026.11.27
--   MODO_Learn1125.sql (Oracle) 과 같은 구조를 MySQL 문법으로 옮긴 파일
--
--  내용 : 테이블 31개 · 인덱스 20개 · 뷰 5개 · 제약조건(PK·FK·UK·CHECK) · 설명(COMMENT)
--         데이터(INSERT)는 하나도 넣지 않는다. 빈 테이블만 만든다
--         (분류 · 관리자 계정 · 강의 · 접근성 항목 등은 MODO_Learn더미데이터.sql 에서 넣는다)
--    PART 1 : 기본 테이블 15개 (회원 · 강의 · 찜 폴더 · 리뷰 · 추천 · 신고 · Q&A · 공지)
--    PART 2 : 창의성 테이블 16개 (마스코트 성장 · 퀴즈/오답노트 · 접근성 · 자막/수어) + suggestion 컬럼 3개
--
--  실행 순서 : root 계정으로 접속해서
--            ① 이 파일 전체 실행  -> modo_learn DB 를 지우고 다시 만든 뒤 테이블 · 뷰 생성
--            ② MODO_Learn더미데이터.sql 전체 실행 -> 화면 확인용 데이터 (넣지 않으면 빈 DB)
--            (Workbench : 번개 아이콘 / DBeaver : 스크립트 실행 Alt+X)
--  주의    : 맨 앞에서 modo_learn DB 를 통째로 지우고 새로 만든다 (넣어 둔 데이터가 모두 사라진다)
--            DB 이름은 DBUtil.java 의 접속 주소(jdbc:mysql://localhost:3306/modo_learn)와 같아야 한다
--            CHECK 제약조건은 MySQL 8.0.16 이상에서만 실제로 검사한다
--
--  오라클 버전과 다른 점
--   · 시퀀스(seq_) 대신 번호 컬럼에 AUTO_INCREMENT, 트리거(trg_) 대신 mod_date 에 ON UPDATE CURRENT_TIMESTAMP
--   · VARCHAR2(n) · VARCHAR2(n CHAR) → VARCHAR(n) (MySQL 은 항상 글자 수로 센다)
--   · NUMBER(n) → INT, NUMBER(2,1) → DECIMAL(2,1), DATE → DATETIME (날짜만 쓰는 *_day · last_study_date 는 DATE)
--   · COMMENT ON 대신 컬럼 옆 COMMENT '…' 와 테이블 COMMENT=
--   · 뷰 : NVL → IFNULL, LISTAGG → GROUP_CONCAT, || → CONCAT, SYSDATE - 7 → NOW() - INTERVAL 7 DAY
--
--  공통 규칙
--   · ENUM 대신 CHECK 제약조건(ck_), 공통 컬럼 del_yn · reg_date · mod_date
--   · 이름 규칙 : pk_ · uk_ · fk_ · ck_ · idx_
-- =====================================================================
SET NAMES utf8mb4;

-- =====================================================================
-- 처음부터 다시 : DB 를 지우고 새로 만든 뒤 그 DB 를 사용한다
-- =====================================================================
DROP DATABASE IF EXISTS modo_learn;
CREATE DATABASE modo_learn DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE modo_learn;

-- #####################################################################
-- PART 1 : 기본 테이블 15개
-- #####################################################################
-- =====================================================================
-- [0] 다시 실행할 때를 위해 기존 뷰·테이블 삭제 (없으면 건너뛴다)
-- =====================================================================
SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW IF EXISTS lecture_access_summary, quiz_summary, growth_summary, question_summary, lecture_summary;
DROP TABLE IF EXISTS
  lecture_access, a11y_check, a11y_guide, a11y_setting, wrong_note, quiz_answer,
  quiz_result, quiz_item, quiz, level_history, watch_log, exp_log,
  exp_rule, member_growth, mascot_costume, mascot_level, notice, answer,
  question, report, suggestion, review_like, review, favorite, favorite_folder,
  lecture_file, lecture_tag, tag, lecture, category, member,
  user_growth, users;
  -- user_growth, users : 2026.11.25 이전 이름 (예전 스크립트로 만든 DB도 깨끗이 지운다)
SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================================
-- [1] 테이블 (15개)
--     · 모든 테이블 공통 컬럼 : del_yn, reg_date, mod_date
--     · 실제 삭제(DELETE)는 하지 않으므로 FOREIGN KEY에 ON DELETE CASCADE를 두지 않는다
-- =====================================================================
-- 1. 회원 (USER 는 오라클 예약어라 쓰지 않고 member 로 한다)
CREATE TABLE member (
  member_id        VARCHAR(20)    NOT NULL COMMENT '아이디',
  member_pw        CHAR(64)       NOT NULL COMMENT '비밀번호 (SHA-256 해시)',
  member_name      VARCHAR(30)    NOT NULL COMMENT '이름',
  email          VARCHAR(100)   NOT NULL COMMENT '이메일',
  school_level   VARCHAR(6)     NOT NULL DEFAULT 'NONE' COMMENT '학교급 (NONE = 학부모·교사)',
  grade          INT            NULL COMMENT '학년 (초등 1~6, 중·고등 1~3, NONE이면 NULL)',
  member_role      VARCHAR(5)     NOT NULL DEFAULT 'USER' COMMENT '권한',
  member_status    VARCHAR(7)     NOT NULL DEFAULT 'ACTIVE' COMMENT '상태 (BLOCKED = 이용 제한)',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_member PRIMARY KEY (member_id),
  CONSTRAINT uk_member_email UNIQUE (email),
  -- 학교급별 학년 : 초등 1~6, 중·고등 1~3, 학부모·교사(NONE)는 학년 없음
  CONSTRAINT ck_member_grade CHECK ((school_level = 'NONE' AND grade IS NULL)
                                OR (school_level = 'ELEM' AND grade IS NOT NULL AND grade BETWEEN 1 AND 6)
                                OR (school_level IN ('MIDDLE', 'HIGH') AND grade IS NOT NULL AND grade BETWEEN 1 AND 3)),
  CONSTRAINT ck_member_school_level CHECK (school_level IN ('ELEM', 'MIDDLE', 'HIGH', 'NONE')),
  CONSTRAINT ck_member_role CHECK (member_role IN ('USER', 'ADMIN')),
  CONSTRAINT ck_member_status CHECK (member_status IN ('ACTIVE', 'BLOCKED')),
  CONSTRAINT ck_member_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='회원';

-- 2. 카테고리 (학교급·학년·과목)
CREATE TABLE category (
  cat_id         INT            NOT NULL AUTO_INCREMENT COMMENT '분류 번호',
  -- 학교급·학년·과목 NULL 허용 (NULL = 전체, 학교급이 없으면 학년도 NULL, 과목은 자유)
  school_level   VARCHAR(6)     NULL COMMENT '학교급 (NULL = 전체 학교급)',
  grade          INT            NULL COMMENT '학년 (NULL = 전체 학년, 학교급이 있을 때만 / 초등 1~6, 중·고등 1~3)',
  subject_name   VARCHAR(20)    NULL COMMENT '과목명 (NULL = 전체 과목)',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_category PRIMARY KEY (cat_id),
  CONSTRAINT uk_category UNIQUE (school_level, grade, subject_name),
  -- UNIQUE는 NULL끼리 중복으로 안 봐서 중복확인은 CategoryDAO.findByKey(<=>)에서 한다
  -- 학교급별 학년 : 초등 1~6, 중·고등 1~3 (NULL = 전체 학년)
  CONSTRAINT ck_category_grade CHECK (grade IS NULL
                                   OR (school_level = 'ELEM' AND grade BETWEEN 1 AND 6)
                                   OR (school_level IN ('MIDDLE', 'HIGH') AND grade BETWEEN 1 AND 3)),
  -- 학교급이 없으면 학년도 없어야 함 (과목은 상관없음)
  CONSTRAINT ck_category_grade_level CHECK (school_level IS NOT NULL OR grade IS NULL),
  CONSTRAINT ck_category_school_level CHECK (school_level IS NULL OR school_level IN ('ELEM', 'MIDDLE', 'HIGH')),
  CONSTRAINT ck_category_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='학교급·학년·과목 분류';

-- 3. 강의
CREATE TABLE lecture (
  lec_id         INT            NOT NULL AUTO_INCREMENT COMMENT '강의 번호',
  cat_id         INT            NOT NULL COMMENT '분류',
  title          VARCHAR(200)   NOT NULL COMMENT '강의명',
  teacher        VARCHAR(50)    NULL COMMENT '강사명',
  source_type    VARCHAR(7)     NOT NULL COMMENT '출처 (OWN = 자체제작)',
  lec_url        VARCHAR(500)   NOT NULL COMMENT '원본 강의 링크',
  video_id       VARCHAR(20)    NULL COMMENT '유튜브 영상 ID (사이트 안 재생용)',
  intro          VARCHAR(4000)  NULL COMMENT '강의 소개 (최대 4000자)',
  difficulty     VARCHAR(8)     NOT NULL DEFAULT 'BASIC' COMMENT '난이도',
  own_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '자체제작 여부',
  hide_yn        CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '숨김 여부 (신고 처리로 숨김)',
  view_count     INT            NOT NULL DEFAULT 0 COMMENT '조회수',
  reg_user       VARCHAR(20)    NULL COMMENT '등록한 회원',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_lecture PRIMARY KEY (lec_id),
  CONSTRAINT uk_lecture_url UNIQUE (lec_url),
  CONSTRAINT fk_lecture_category FOREIGN KEY (cat_id)   REFERENCES category (cat_id),
  CONSTRAINT fk_lecture_member    FOREIGN KEY (reg_user) REFERENCES member (member_id),
  CONSTRAINT ck_lecture_source_type CHECK (source_type IN ('EBS', 'YOUTUBE', 'KMOOC', 'OWN', 'ETC')),
  CONSTRAINT ck_lecture_difficulty CHECK (difficulty IN ('BASIC', 'NORMAL', 'ADVANCED')),
  CONSTRAINT ck_lecture_own CHECK (own_yn IN ('Y', 'N')),
  CONSTRAINT ck_lecture_hide CHECK (hide_yn IN ('Y', 'N')),
  CONSTRAINT ck_lecture_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='강의';

-- 4. 태그
CREATE TABLE tag (
  tag_id         INT            NOT NULL AUTO_INCREMENT COMMENT '태그 번호',
  tag_name       VARCHAR(20)    NOT NULL COMMENT '태그명',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_tag PRIMARY KEY (tag_id),
  CONSTRAINT uk_tag_name UNIQUE (tag_name),
  CONSTRAINT ck_tag_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='태그';

-- 5. 강의-태그 연결
CREATE TABLE lecture_tag (
  lec_id         INT            NOT NULL COMMENT '강의',
  tag_id         INT            NOT NULL COMMENT '태그',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_lecture_tag PRIMARY KEY (lec_id, tag_id),
  CONSTRAINT fk_lecture_tag_lecture FOREIGN KEY (lec_id) REFERENCES lecture (lec_id),
  CONSTRAINT fk_lecture_tag_tag     FOREIGN KEY (tag_id) REFERENCES tag (tag_id),
  CONSTRAINT ck_lecture_tag_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='강의-태그 연결';

-- 6. 학습 자료 (PDF)
CREATE TABLE lecture_file (
  file_id        INT            NOT NULL AUTO_INCREMENT COMMENT '파일 번호',
  lec_id         INT            NOT NULL COMMENT '강의',
  origin_name    VARCHAR(200)   NOT NULL COMMENT '올린 파일 이름',
  save_name      VARCHAR(200)   NOT NULL COMMENT '서버 저장 이름 (UUID)',
  file_size      INT            NOT NULL COMMENT '크기 (byte)',
  download_count INT            NOT NULL DEFAULT 0 COMMENT '다운로드 수',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_lecture_file PRIMARY KEY (file_id),
  CONSTRAINT uk_lecture_file_save UNIQUE (save_name),
  CONSTRAINT fk_lecture_file_lecture FOREIGN KEY (lec_id) REFERENCES lecture (lec_id),
  CONSTRAINT ck_lecture_file_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='학습 자료';

-- 7-1. 찜 폴더 (회원별 찜 강의 정리용, 기본 폴더 1개는 이름 변경·삭제 불가)
--      기본 폴더 1개 · 남의 폴더 사용 금지는 Service에서 확인
CREATE TABLE favorite_folder (
  folder_id      INT            NOT NULL AUTO_INCREMENT COMMENT '폴더 번호',
  member_id      VARCHAR(20)    NOT NULL COMMENT '회원',
  folder_name    VARCHAR(30)    NOT NULL COMMENT '폴더명',
  default_yn     CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '기본 폴더 여부 (회원당 1개, 이름 변경·삭제 불가)',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_favorite_folder PRIMARY KEY (folder_id),
  CONSTRAINT uk_favorite_folder_name UNIQUE (member_id, folder_name),
  CONSTRAINT fk_favorite_folder_member FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT ck_favorite_folder_default CHECK (default_yn IN ('Y', 'N')),
  CONSTRAINT ck_favorite_folder_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='찜 폴더';

-- 7. 즐겨찾기
CREATE TABLE favorite (
  member_id        VARCHAR(20)    NOT NULL COMMENT '회원',
  lec_id         INT            NOT NULL COMMENT '강의',
  -- 찜 폴더 컬럼 추가 (강의 하나는 폴더 하나에만 -> PK (member_id, lec_id) 그대로)
  folder_id      INT            NOT NULL COMMENT '찜 폴더 (favorite_folder)',
  del_yn        CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_favorite PRIMARY KEY (member_id, lec_id),
  CONSTRAINT fk_favorite_member   FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT fk_favorite_lecture FOREIGN KEY (lec_id)  REFERENCES lecture (lec_id),
  CONSTRAINT fk_favorite_folder  FOREIGN KEY (folder_id) REFERENCES favorite_folder (folder_id),
  CONSTRAINT ck_favorite_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='즐겨찾기 (해제 = del_yn Y)';

-- 8. 별점·리뷰 (1인 1강의 1리뷰)
CREATE TABLE review (
  review_id      INT            NOT NULL AUTO_INCREMENT COMMENT '리뷰 번호',
  lec_id         INT            NOT NULL COMMENT '강의',
  member_id        VARCHAR(20)    NOT NULL COMMENT '작성자',
  rating         INT            NOT NULL COMMENT '별점 1~5',
  content        VARCHAR(500)   NOT NULL COMMENT '리뷰 내용',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_review PRIMARY KEY (review_id),
  CONSTRAINT uk_review UNIQUE (lec_id, member_id),
  CONSTRAINT ck_review_rating CHECK (rating BETWEEN 1 AND 5),
  CONSTRAINT fk_review_lecture FOREIGN KEY (lec_id)  REFERENCES lecture (lec_id),
  CONSTRAINT fk_review_member   FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT ck_review_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='별점·리뷰';

-- 9. 리뷰 도움돼요 (1인 1회)
CREATE TABLE review_like (
  review_id      INT            NOT NULL COMMENT '리뷰',
  member_id        VARCHAR(20)    NOT NULL COMMENT '누른 회원',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_review_like PRIMARY KEY (review_id, member_id),
  CONSTRAINT fk_review_like_review FOREIGN KEY (review_id) REFERENCES review (review_id),
  CONSTRAINT fk_review_like_member  FOREIGN KEY (member_id)   REFERENCES member (member_id),
  CONSTRAINT ck_review_like_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='리뷰 도움돼요 (취소 = del_yn Y)';

-- 10. 강의 추천
CREATE TABLE suggestion (
  sug_id         INT            NOT NULL AUTO_INCREMENT COMMENT '추천 번호',
  member_id        VARCHAR(20)    NOT NULL COMMENT '추천한 회원',
  cat_id         INT            NOT NULL COMMENT '분류',
  title          VARCHAR(200)   NOT NULL COMMENT '강의명',
  sug_url        VARCHAR(500)   NOT NULL COMMENT '추천 링크',
  difficulty     VARCHAR(8)     NOT NULL DEFAULT 'BASIC' COMMENT '난이도',
  tags           VARCHAR(100)   NULL COMMENT '태그 (쉼표 구분, 예: 개념,내신)',
  reason         VARCHAR(500)   NOT NULL COMMENT '추천 사유',
  sug_status     VARCHAR(8)     NOT NULL DEFAULT 'WAIT' COMMENT '처리 상태',
  reject_reason  VARCHAR(300)   NULL COMMENT '반려 사유',
  lec_id         INT            NULL COMMENT '승인 후 등록된 강의',
  proc_date      DATETIME       NULL COMMENT '처리일',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_suggestion PRIMARY KEY (sug_id),
  CONSTRAINT fk_suggestion_member    FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT fk_suggestion_category FOREIGN KEY (cat_id)  REFERENCES category (cat_id),
  CONSTRAINT fk_suggestion_lecture  FOREIGN KEY (lec_id)  REFERENCES lecture (lec_id),
  CONSTRAINT ck_suggestion_difficulty CHECK (difficulty IN ('BASIC', 'NORMAL', 'ADVANCED')),
  CONSTRAINT ck_suggestion_sug_status CHECK (sug_status IN ('WAIT', 'APPROVED', 'REJECTED')),
  CONSTRAINT ck_suggestion_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='강의 추천';

-- 11. 링크 오류 신고
CREATE TABLE report (
  report_id      INT            NOT NULL AUTO_INCREMENT COMMENT '신고 번호',
  lec_id         INT            NOT NULL COMMENT '강의',
  member_id        VARCHAR(20)    NOT NULL COMMENT '신고한 회원',
  reason_type    VARCHAR(14)    NOT NULL COMMENT '신고 사유',
  content        VARCHAR(300)   NULL COMMENT '상세 내용',
  report_status  VARCHAR(4)     NOT NULL DEFAULT 'WAIT' COMMENT '처리 상태',
  result         VARCHAR(10)    NULL COMMENT '처리 결과 (FIXED, HIDDEN, NO_PROBLEM). 대기 중이면 NULL',
  proc_date      DATETIME       NULL COMMENT '처리일. 대기 중이면 NULL',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_report PRIMARY KEY (report_id),
  CONSTRAINT fk_report_lecture FOREIGN KEY (lec_id)  REFERENCES lecture (lec_id),
  CONSTRAINT fk_report_member   FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT ck_report_reason_type CHECK (reason_type IN ('DELETED', 'PRIVATE', 'WRONG_CATEGORY', 'ETC')),
  CONSTRAINT ck_report_report_status CHECK (report_status IN ('WAIT', 'DONE')),
  -- 대기(WAIT)면 결과·처리일이 비어 있고, 처리 완료(DONE)면 둘 다 반드시 있다
  CONSTRAINT ck_report_result CHECK ((report_status = 'WAIT' AND result IS NULL AND proc_date IS NULL)
                                 OR (report_status = 'DONE' AND result IS NOT NULL AND result IN ('FIXED', 'HIDDEN', 'NO_PROBLEM') AND proc_date IS NOT NULL)),
  CONSTRAINT ck_report_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='링크 오류 신고';

-- 12. Q&A 질문
CREATE TABLE question (
  q_id           INT            NOT NULL AUTO_INCREMENT COMMENT '질문 번호',
  member_id        VARCHAR(20)    NOT NULL COMMENT '작성자',
  cat_id         INT            NULL COMMENT '학년·과목 (선택)',
  lec_id         INT            NULL COMMENT '관련 강의 (선택)',
  q_type         VARCHAR(5)     NOT NULL DEFAULT 'STUDY' COMMENT '학습 질문 / 이용 문의',
  title          VARCHAR(200)   NOT NULL COMMENT '제목',
  content        VARCHAR(4000)  NOT NULL COMMENT '내용 (최대 4000자)',
  view_count     INT            NOT NULL DEFAULT 0 COMMENT '조회수',
  q_status       VARCHAR(8)     NOT NULL DEFAULT 'WAIT' COMMENT '답변 상태 (답변이 하나라도 달리면 ANSWERED)',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_question PRIMARY KEY (q_id),
  CONSTRAINT fk_question_member    FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT fk_question_category FOREIGN KEY (cat_id)  REFERENCES category (cat_id),
  CONSTRAINT fk_question_lecture  FOREIGN KEY (lec_id)  REFERENCES lecture (lec_id),
  CONSTRAINT ck_question_q_type CHECK (q_type IN ('STUDY', 'SITE')),
  CONSTRAINT ck_question_q_status CHECK (q_status IN ('WAIT', 'ANSWERED')),
  CONSTRAINT ck_question_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Q&A 질문';

-- 13. Q&A 답변
CREATE TABLE answer (
  a_id           INT            NOT NULL AUTO_INCREMENT COMMENT '답변 번호',
  q_id           INT            NOT NULL COMMENT '질문',
  member_id        VARCHAR(20)    NOT NULL COMMENT '작성자',
  content        VARCHAR(4000)  NOT NULL COMMENT '내용 (최대 4000자)',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_answer PRIMARY KEY (a_id),
  CONSTRAINT fk_answer_question FOREIGN KEY (q_id)    REFERENCES question (q_id),
  CONSTRAINT fk_answer_member    FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT ck_answer_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Q&A 답변';

-- 14. 공지사항 (메인 배너 겸용)
CREATE TABLE notice (
  notice_id      INT            NOT NULL AUTO_INCREMENT COMMENT '공지 번호',
  writer         VARCHAR(20)    NOT NULL COMMENT '작성자 (관리자)',
  n_type         VARCHAR(6)     NOT NULL DEFAULT 'NOTICE' COMMENT '구분',
  title          VARCHAR(200)   NOT NULL COMMENT '제목',
  content        VARCHAR(4000)  NOT NULL COMMENT '내용 (최대 4000자)',
  pin_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '목록 상단 고정',
  banner_yn      CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '메인 배너 표시',
  view_count     INT            NOT NULL DEFAULT 0 COMMENT '조회수',
  del_yn         CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_notice PRIMARY KEY (notice_id),
  CONSTRAINT fk_notice_member FOREIGN KEY (writer) REFERENCES member (member_id),
  CONSTRAINT ck_notice_n_type CHECK (n_type IN ('NOTICE', 'EVENT', 'INFO')),
  CONSTRAINT ck_notice_pin CHECK (pin_yn IN ('Y', 'N')),
  CONSTRAINT ck_notice_banner CHECK (banner_yn IN ('Y', 'N')),
  CONSTRAINT ck_notice_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='공지사항';

-- =====================================================================
-- [2] 번호 자동 증가 · 수정일 자동 갱신
--     · 오라클의 시퀀스 대신 번호 컬럼에 AUTO_INCREMENT 를 붙였다 (INSERT 때 번호를 빼면 자동으로 들어간다)
--     · 오라클의 mod_date 트리거 대신 mod_date 에 ON UPDATE CURRENT_TIMESTAMP 를 붙였다
-- =====================================================================

-- =====================================================================
-- [3] 인덱스 : 목록·검색·관리자 화면에서 자주 거르는 조건
--     (PRIMARY KEY·UNIQUE·FOREIGN KEY 에는 MySQL 이 자동으로 인덱스를 만든다.
--      아래처럼 같은 컬럼에 인덱스를 직접 만들면 MySQL 은 자동 인덱스 대신 이것을 쓴다)
-- =====================================================================
-- 공개 강의 최신순
CREATE INDEX idx_lecture_list      ON lecture (del_yn, hide_yn, reg_date);
-- 조회수순, 인기 강의
CREATE INDEX idx_lecture_view      ON lecture (view_count);
-- 자체제작 목록
CREATE INDEX idx_lecture_own       ON lecture (own_yn);
-- 관리자 추천 승인 목록
CREATE INDEX idx_suggestion_status ON suggestion (sug_status, reg_date);
-- 관리자 신고 목록
CREATE INDEX idx_report_status     ON report (report_status, reg_date);
-- Q&A 답변 상태 탭
CREATE INDEX idx_question_status   ON question (q_status, reg_date);
-- 공지 목록 (상단 고정 먼저)
CREATE INDEX idx_notice_list       ON notice (pin_yn, reg_date);
-- 대시보드 오늘 신규 회원
CREATE INDEX idx_member_reg         ON member (reg_date);
-- FOREIGN KEY 컬럼 중 조인이 잦은 곳 (이름을 정해 두려고 직접 만든다)
-- 학년·과목별 강의 목록
CREATE INDEX idx_lecture_cat         ON lecture (cat_id);
-- 태그 필터
CREATE INDEX idx_lecture_tag_tag     ON lecture_tag (tag_id);
-- 찜 폴더 안의 강의 목록 (마이페이지 찜)
CREATE INDEX idx_favorite_folder     ON favorite (folder_id, del_yn);
-- 질문별 답변
CREATE INDEX idx_answer_q            ON answer (q_id);

-- =====================================================================
-- [4] 뷰 : 삭제된 데이터(del_yn = 'Y')는 처음부터 빼고 보여준다
-- =====================================================================
-- 4-1. lecture_summary : 강의 + 분류 + 평균 별점 + 인기·NEW 뱃지 (목록·상세·메인에서 사용)
--      리뷰를 먼저 강의별로 모은 뒤 붙인다 (GROUP BY 에 없는 컬럼을 SELECT 하지 않기 위해)
CREATE OR REPLACE VIEW lecture_summary AS
SELECT l.*,
       c.school_level, c.grade, c.subject_name,
       IFNULL(r.avg_rating, 0)                                                    AS avg_rating,
       IFNULL(r.review_count, 0)                                                  AS review_count,
       CASE WHEN l.view_count >= 100 AND IFNULL(r.avg_raw, 0) >= 4.0 THEN 'Y' ELSE 'N' END AS hot_yn,
       CASE WHEN l.reg_date >= NOW() - INTERVAL 7 DAY THEN 'Y' ELSE 'N' END                AS new_yn
FROM lecture l
JOIN category c ON c.cat_id = l.cat_id
LEFT JOIN (SELECT lec_id,
                  ROUND(AVG(rating), 1) AS avg_rating,
                  AVG(rating)           AS avg_raw,
                  COUNT(*)              AS review_count
           FROM review
           WHERE del_yn = 'N'
           GROUP BY lec_id) r ON r.lec_id = l.lec_id
WHERE l.del_yn = 'N';

-- 4-2. question_summary : 질문 + 작성자 이름 + 학년·과목 + 답변 수 (Q&A 목록·상세에서 사용)
CREATE OR REPLACE VIEW question_summary AS
SELECT q.*,
       u.member_name AS writer_name,
       c.school_level, c.grade, c.subject_name,
       (SELECT COUNT(*) FROM answer a WHERE a.q_id = q.q_id AND a.del_yn = 'N') AS answer_count
FROM question q
JOIN member u         ON u.member_id = q.member_id
LEFT JOIN category c ON c.cat_id  = q.cat_id
WHERE q.del_yn = 'N';


-- #####################################################################
-- PART 2 : 창의성 추가 테이블 16개
-- #####################################################################
-- =====================================================================
-- [1] 기존 테이블(suggestion)에 컬럼 추가
-- =====================================================================
ALTER TABLE suggestion
  ADD COLUMN caption_yn CHAR(1) NOT NULL DEFAULT 'N' COMMENT '추천할 때 ''자막 있음'' 체크. 승인할 때 관리자가 확인해 lecture_access로 옮긴다',
  ADD COLUMN sign_yn CHAR(1) NOT NULL DEFAULT 'N' COMMENT '추천할 때 ''수어 있음'' 체크',
  ADD COLUMN audio_desc_yn CHAR(1) NOT NULL DEFAULT 'N' COMMENT '추천할 때 ''음성해설 있음'' 체크',
  ADD CONSTRAINT ck_suggestion_caption CHECK (caption_yn IN ('Y', 'N')),
  ADD CONSTRAINT ck_suggestion_sign CHECK (sign_yn IN ('Y', 'N')),
  ADD CONSTRAINT ck_suggestion_audio CHECK (audio_desc_yn IN ('Y', 'N'));

-- =====================================================================
-- [2] 새 테이블 (16개)
--     · 부모 테이블을 먼저 만든다 (mascot_level → member_growth, quiz → quiz_item …)
--     · 실제 삭제(DELETE) 대신 del_yn = 'Y' 로 바꾸므로 ON DELETE CASCADE를 두지 않는다
-- =====================================================================
-- ---------- 1-1. 마스코트 성장 ----------
-- 1. 마스코트 레벨 : 레벨별 이름, 필요한 누적 경험치, 이미지와 대체 텍스트. 레벨 기준을 바꿀 때 이 표만 고치면 된다.
CREATE TABLE mascot_level (
  level_no         INT            NOT NULL COMMENT '레벨 (1 = 알)',
  level_name       VARCHAR(20)    NOT NULL COMMENT '레벨 이름 (알·아기·학생·졸업생)',
  need_exp         INT            NOT NULL COMMENT '이 레벨이 되는 누적 경험치',
  img_path         VARCHAR(200)   NOT NULL COMMENT '기본 이미지 경로',
  alt_text         VARCHAR(200)   NOT NULL COMMENT '이미지 대체 텍스트 (스크린리더가 읽는 문장)',
  level_desc       VARCHAR(300)   NULL COMMENT '레벨업 알림 문구',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_mascot_level PRIMARY KEY (level_no),
  CONSTRAINT uk_mascot_level_exp UNIQUE (need_exp),
  CONSTRAINT ck_mascot_level_exp CHECK (need_exp >= 0),
  CONSTRAINT ck_mascot_level_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='마스코트 레벨';

-- 2. 과목별 마스코트 꾸미기 : 가장 많이 들은 과목에 따라 마스코트에 덧씌우는 소품. 같은 레벨이어도 사람마다 모습이 달라진다.
CREATE TABLE mascot_costume (
  costume_id       INT            NOT NULL AUTO_INCREMENT COMMENT '꾸미기 번호',
  subject_name     VARCHAR(20)    NOT NULL COMMENT '과목명 (category.subject_name과 같은 글자)',
  costume_name     VARCHAR(30)    NOT NULL COMMENT '소품 이름 (예: 계산기)',
  img_path         VARCHAR(200)   NOT NULL COMMENT '소품 이미지 경로 (기본 이미지 위에 겹쳐 표시)',
  alt_text         VARCHAR(200)   NOT NULL COMMENT '소품 대체 텍스트',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_mascot_costume PRIMARY KEY (costume_id),
  CONSTRAINT uk_mascot_costume_subject UNIQUE (subject_name),
  CONSTRAINT ck_mascot_costume_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='과목별 마스코트 꾸미기';

-- 3. 회원 성장 정보 : 회원 한 명당 한 줄. 누적 경험치, 현재 레벨, 꾸미기, 연속 학습 일수를 가진다.
CREATE TABLE member_growth (
  member_id          VARCHAR(20)    NOT NULL COMMENT '회원 (member)',
  mascot_name      VARCHAR(20)    NOT NULL DEFAULT '모두' COMMENT '회원이 지어 준 마스코트 이름',
  total_exp        INT            NOT NULL DEFAULT 0 COMMENT '누적 경험치 (exp_log 합계와 같아야 한다)',
  level_no         INT            NOT NULL DEFAULT 1 COMMENT '현재 레벨 (mascot_level)',
  costume_id       INT            NULL COMMENT '현재 꾸미기 = 가장 많이 들은 과목 (mascot_costume)',
  streak_days      INT            NOT NULL DEFAULT 0 COMMENT '연속 학습 일수',
  last_study_date  DATE           NULL COMMENT '마지막 학습일 (연속 학습 계산용)',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_member_growth PRIMARY KEY (member_id),
  CONSTRAINT fk_member_growth_member FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT fk_member_growth_level FOREIGN KEY (level_no) REFERENCES mascot_level (level_no),
  CONSTRAINT fk_member_growth_costume FOREIGN KEY (costume_id) REFERENCES mascot_costume (costume_id),
  CONSTRAINT ck_member_growth_exp CHECK (total_exp >= 0),
  CONSTRAINT ck_member_growth_streak CHECK (streak_days >= 0),
  CONSTRAINT ck_member_growth_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='회원 성장 정보';

-- 4. 경험치 규칙 : 어떤 행동에 경험치를 몇 점 주는지 정한다. 코드에 숫자를 박지 않으므로 발표 전에 값만 바꿔 조정할 수 있다.
CREATE TABLE exp_rule (
  action_code      VARCHAR(20)    NOT NULL COMMENT '행동 코드 (WATCH, QUIZ_PASS, REVIEW, STREAK_3)',
  action_name      VARCHAR(50)    NOT NULL COMMENT '행동 이름',
  exp_point        INT            NOT NULL COMMENT '주는 경험치',
  daily_limit      INT            NULL COMMENT '하루 최대 인정 횟수 (NULL = 제한 없음)',
  rule_desc        VARCHAR(300)   NULL COMMENT '인정 조건 설명',
  use_yn           CHAR(1)        NOT NULL DEFAULT 'Y' COMMENT '사용 여부 (N이면 지급 중지)',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_exp_rule PRIMARY KEY (action_code),
  CONSTRAINT ck_exp_rule_point CHECK (exp_point > 0),
  CONSTRAINT ck_exp_rule_limit CHECK (daily_limit IS NULL OR daily_limit > 0),
  CONSTRAINT ck_exp_rule_use CHECK (use_yn IN ('Y', 'N')),
  CONSTRAINT ck_exp_rule_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='경험치 규칙';

-- 5. 경험치 기록 : 경험치를 받을 때마다 한 줄. UNIQUE 제약조건이 같은 날 같은 대상으로 두 번 받는 것을 DB에서 막는다.
CREATE TABLE exp_log (
  log_id           INT            NOT NULL AUTO_INCREMENT COMMENT '기록 번호 (AUTO_INCREMENT)',
  member_id          VARCHAR(20)    NOT NULL COMMENT '회원 (member)',
  action_code      VARCHAR(20)    NOT NULL COMMENT '행동 (exp_rule)',
  ref_type         VARCHAR(10)    NOT NULL DEFAULT 'NONE' COMMENT '대상 종류 (LECTURE, QUIZ, REVIEW, NONE)',
  ref_id           INT            NULL COMMENT '대상 번호 (강의·퀴즈·리뷰 번호, 연속 학습은 NULL)',
  exp_point        INT            NOT NULL COMMENT '받은 경험치 (규칙이 바뀌어도 받은 값은 남는다)',
  log_day          DATE           NOT NULL DEFAULT (CURRENT_DATE) COMMENT '받은 날 (시각 없이 날짜만)',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_exp_log PRIMARY KEY (log_id),
  CONSTRAINT uk_exp_log UNIQUE (member_id, action_code, ref_type, ref_id, log_day),
  CONSTRAINT fk_exp_log_member FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT fk_exp_log_rule FOREIGN KEY (action_code) REFERENCES exp_rule (action_code),
  CONSTRAINT ck_exp_log_ref CHECK (ref_type IN ('LECTURE', 'QUIZ', 'REVIEW', 'NONE')),
  CONSTRAINT ck_exp_log_point CHECK (exp_point > 0),
  CONSTRAINT ck_exp_log_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='경험치 기록';

-- 6. 강의 시청 기록 : 강의 상세에서 '다 봤어요'를 체크한 기록. 같은 강의는 하루에 한 줄만 남는다 (UNIQUE).
CREATE TABLE watch_log (
  watch_id         INT            NOT NULL AUTO_INCREMENT COMMENT '시청 번호 (AUTO_INCREMENT)',
  member_id          VARCHAR(20)    NOT NULL COMMENT '회원 (member)',
  lec_id           INT            NOT NULL COMMENT '강의 (lecture)',
  watch_day        DATE           NOT NULL DEFAULT (CURRENT_DATE) COMMENT '다 봤다고 체크한 날 (시각 없이 날짜만, 같은 강의는 하루 1번)',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일 (체크한 시각)',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_watch_log PRIMARY KEY (watch_id),
  CONSTRAINT uk_watch_log UNIQUE (member_id, lec_id, watch_day),
  CONSTRAINT fk_watch_log_member FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT fk_watch_log_lecture FOREIGN KEY (lec_id) REFERENCES lecture (lec_id),
  CONSTRAINT ck_watch_log_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='강의 시청 기록';

-- 7. 레벨업 기록 : 레벨이 오를 때마다 한 줄. 마이페이지의 성장 타임라인과 레벨업 알림에 쓴다.
CREATE TABLE level_history (
  hist_id          INT            NOT NULL AUTO_INCREMENT COMMENT '기록 번호 (AUTO_INCREMENT)',
  member_id          VARCHAR(20)    NOT NULL COMMENT '회원 (member)',
  from_level       INT            NOT NULL COMMENT '이전 레벨',
  to_level         INT            NOT NULL COMMENT '오른 레벨 (mascot_level)',
  total_exp        INT            NOT NULL COMMENT '레벨업 당시 누적 경험치',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_level_history PRIMARY KEY (hist_id),
  CONSTRAINT fk_level_history_member FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT fk_level_history_level FOREIGN KEY (to_level) REFERENCES mascot_level (level_no),
  CONSTRAINT ck_level_history_up CHECK (to_level > from_level),
  CONSTRAINT ck_level_history_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='레벨업 기록';

-- ---------- 1-2. 자체제작 퀴즈와 오답노트 ----------
-- 8. 자체제작 퀴즈 : 학년·과목·단원별로 팀이 만든 퀴즈. 관리자가 공개(open_yn = Y)해야 학생에게 보인다.
CREATE TABLE quiz (
  quiz_id          INT            NOT NULL AUTO_INCREMENT COMMENT '퀴즈 번호 (AUTO_INCREMENT)',
  cat_id           INT            NOT NULL COMMENT '학교급·학년·과목 (category)',
  lec_id           INT            NULL COMMENT '먼저 볼 대표 강의 (lecture)',
  unit_name        VARCHAR(100)   NOT NULL COMMENT '단원명',
  title            VARCHAR(200)   NOT NULL COMMENT '퀴즈 제목',
  pass_score       INT            NOT NULL DEFAULT 70 COMMENT '통과 점수 (100점 만점)',
  time_limit_min   INT            NULL COMMENT '제한 시간(분). NULL = 제한 없음 (접근성 권장)',
  reg_user         VARCHAR(20)    NOT NULL COMMENT '만든 관리자 (member)',
  open_yn          CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '공개 여부',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_quiz PRIMARY KEY (quiz_id),
  CONSTRAINT fk_quiz_category FOREIGN KEY (cat_id) REFERENCES category (cat_id),
  CONSTRAINT fk_quiz_lecture FOREIGN KEY (lec_id) REFERENCES lecture (lec_id),
  CONSTRAINT fk_quiz_member FOREIGN KEY (reg_user) REFERENCES member (member_id),
  CONSTRAINT ck_quiz_pass CHECK (pass_score BETWEEN 0 AND 100),
  CONSTRAINT ck_quiz_time CHECK (time_limit_min IS NULL OR time_limit_min > 0),
  CONSTRAINT ck_quiz_open CHECK (open_yn IN ('Y', 'N')),
  CONSTRAINT ck_quiz_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='자체제작 퀴즈';

-- 9. 퀴즈 문항 : 4지선다 문항. 정답은 서버에서만 비교하고 화면 HTML에는 넣지 않는다. 틀리면 퀴즈의 대표 강의(quiz.lec_id)를 다시 보게 한다.
CREATE TABLE quiz_item (
  item_id          INT            NOT NULL AUTO_INCREMENT COMMENT '문항 번호 (AUTO_INCREMENT)',
  quiz_id          INT            NOT NULL COMMENT '퀴즈 (quiz)',
  item_no          INT            NOT NULL COMMENT '문항 순서',
  question         VARCHAR(1000)  NOT NULL COMMENT '문제',
  choice1          VARCHAR(300)   NOT NULL COMMENT '보기 1',
  choice2          VARCHAR(300)   NOT NULL COMMENT '보기 2',
  choice3          VARCHAR(300)   NOT NULL COMMENT '보기 3',
  choice4          VARCHAR(300)   NOT NULL COMMENT '보기 4',
  answer_no        INT            NOT NULL COMMENT '정답 보기 번호 (1~4)',
  explanation      VARCHAR(1000)  NULL COMMENT '해설',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_quiz_item PRIMARY KEY (item_id),
  CONSTRAINT uk_quiz_item_no UNIQUE (quiz_id, item_no),
  CONSTRAINT fk_quiz_item_quiz FOREIGN KEY (quiz_id) REFERENCES quiz (quiz_id),
  CONSTRAINT ck_quiz_item_answer CHECK (answer_no BETWEEN 1 AND 4),
  CONSTRAINT ck_quiz_item_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='퀴즈 문항';

-- 10. 퀴즈 응시 결과 : 응시할 때마다 한 줄. 점수와 통과 여부를 남기고, 처음 통과할 때 경험치를 준다.
CREATE TABLE quiz_result (
  result_id        INT            NOT NULL AUTO_INCREMENT COMMENT '응시 번호 (AUTO_INCREMENT)',
  quiz_id          INT            NOT NULL COMMENT '퀴즈 (quiz)',
  member_id          VARCHAR(20)    NOT NULL COMMENT '응시한 회원 (member)',
  score            INT            NOT NULL COMMENT '점수 (맞힌 수 ÷ 문항 수 × 100, 반올림)',
  correct_count    INT            NOT NULL COMMENT '맞힌 문항 수',
  total_count      INT            NOT NULL COMMENT '전체 문항 수',
  pass_yn          CHAR(1)        NOT NULL COMMENT '통과 여부 (score ≥ pass_score)',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_quiz_result PRIMARY KEY (result_id),
  CONSTRAINT fk_quiz_result_quiz FOREIGN KEY (quiz_id) REFERENCES quiz (quiz_id),
  CONSTRAINT fk_quiz_result_member FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT ck_quiz_result_score CHECK (score BETWEEN 0 AND 100),
  CONSTRAINT ck_quiz_result_count CHECK (correct_count BETWEEN 0 AND total_count),
  CONSTRAINT ck_quiz_result_pass CHECK (pass_yn IN ('Y', 'N')),
  CONSTRAINT ck_quiz_result_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='퀴즈 응시 결과';

-- 11. 응시 답안 : 응시 한 번의 문항별 답. 결과 화면에서 문항마다 ○·× 와 해설을 보여 줄 때 쓴다.
CREATE TABLE quiz_answer (
  result_id        INT            NOT NULL COMMENT '응시 (quiz_result)',
  item_id          INT            NOT NULL COMMENT '문항 (quiz_item)',
  choice_no        INT            NULL COMMENT '고른 보기 (NULL = 풀지 않음)',
  correct_yn       CHAR(1)        NOT NULL COMMENT '맞혔는지',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_quiz_answer PRIMARY KEY (result_id, item_id),
  CONSTRAINT fk_quiz_answer_result FOREIGN KEY (result_id) REFERENCES quiz_result (result_id),
  CONSTRAINT fk_quiz_answer_item FOREIGN KEY (item_id) REFERENCES quiz_item (item_id),
  CONSTRAINT ck_quiz_answer_choice CHECK (choice_no IS NULL OR choice_no BETWEEN 1 AND 4),
  CONSTRAINT ck_quiz_answer_correct CHECK (correct_yn IN ('Y', 'N')),
  CONSTRAINT ck_quiz_answer_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='응시 답안';

-- 12. 오답노트 : 회원·문항당 한 줄. 또 틀리면 횟수가 늘고, 다시 풀어 맞히면 해결(solved_yn = Y)로 바뀐다.
CREATE TABLE wrong_note (
  member_id          VARCHAR(20)    NOT NULL COMMENT '회원 (member)',
  item_id          INT            NOT NULL COMMENT '틀린 문항 (quiz_item)',
  first_result_id  INT            NOT NULL COMMENT '처음 틀린 응시 (quiz_result)',
  wrong_count      INT            NOT NULL DEFAULT 1 COMMENT '틀린 횟수',
  memo             VARCHAR(500)   NULL COMMENT '내 메모',
  solved_yn        CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '다시 풀어서 맞혔는지',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_wrong_note PRIMARY KEY (member_id, item_id),
  CONSTRAINT fk_wrong_note_member FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT fk_wrong_note_item FOREIGN KEY (item_id) REFERENCES quiz_item (item_id),
  CONSTRAINT fk_wrong_note_result FOREIGN KEY (first_result_id) REFERENCES quiz_result (result_id),
  CONSTRAINT ck_wrong_note_count CHECK (wrong_count >= 1),
  CONSTRAINT ck_wrong_note_solved CHECK (solved_yn IN ('Y', 'N')),
  CONSTRAINT ck_wrong_note_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='오답노트';

-- ---------- 2. 시각장애인 접근성 (스크린리더 지원) ----------
-- 13. 회원 접근성 설정 : 로그인하면 세션에 올려 모든 화면에 적용한다. 비회원은 같은 값을 쿠키로 기억한다. 줄이 없으면 기본값으로 본다.
CREATE TABLE a11y_setting (
  member_id          VARCHAR(20)    NOT NULL COMMENT '회원 (member)',
  font_size        VARCHAR(10)    NOT NULL DEFAULT 'NORMAL' COMMENT '글자 크기 (NORMAL 100%, LARGE 125%, XLARGE 150%)',
  contrast_yn      CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '고대비 모드',
  tts_yn           CHAR(1)        NOT NULL DEFAULT 'Y' COMMENT '읽어주기 버튼 표시',
  tts_rate         DECIMAL(2,1)   NOT NULL DEFAULT 1.0 COMMENT '읽기 속도 (0.5 ~ 2.0배)',
  stop_motion_yn   CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '배너 자동 넘김·움직이는 효과 끄기',
  caption_auto_yn  CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '자막이 있는 강의는 자막을 켠 채로 재생',
  caption_lang     VARCHAR(10)    NOT NULL DEFAULT 'ko' COMMENT '먼저 켤 자막 언어',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_a11y_setting PRIMARY KEY (member_id),
  CONSTRAINT fk_a11y_setting_member FOREIGN KEY (member_id) REFERENCES member (member_id),
  CONSTRAINT ck_a11y_setting_font CHECK (font_size IN ('NORMAL', 'LARGE', 'XLARGE')),
  CONSTRAINT ck_a11y_setting_rate CHECK (tts_rate BETWEEN 0.5 AND 2.0),
  CONSTRAINT ck_a11y_setting_lang CHECK (caption_lang IN ('ko', 'en', 'vi', 'zh', 'ja')),
  CONSTRAINT ck_a11y_setting_contrast CHECK (contrast_yn IN ('Y', 'N')),
  CONSTRAINT ck_a11y_setting_tts CHECK (tts_yn IN ('Y', 'N')),
  CONSTRAINT ck_a11y_setting_stop_motion CHECK (stop_motion_yn IN ('Y', 'N')),
  CONSTRAINT ck_a11y_setting_caption_auto CHECK (caption_auto_yn IN ('Y', 'N')),
  CONSTRAINT ck_a11y_setting_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='회원 접근성 설정';

-- 14. KWCAG 2.2 점검 항목 : 한국형 웹 콘텐츠 접근성 지침 2.2의 33개 검사 항목과 모두의 강의실 적용 방법. 기본 데이터로 33줄을 넣는다.
CREATE TABLE a11y_guide (
  item_code        VARCHAR(10)    NOT NULL COMMENT '항목 번호 (예: 1.1.1)',
  principle        VARCHAR(20)    NOT NULL COMMENT '원칙 (인식·운용·이해의 용이성, 견고성)',
  item_name        VARCHAR(50)    NOT NULL COMMENT '검사 항목 이름',
  apply_method     VARCHAR(500)   NOT NULL COMMENT '모두의 강의실 적용 방법',
  page_ids         VARCHAR(100)   NULL COMMENT '주로 해당하는 화면 ID',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_a11y_guide PRIMARY KEY (item_code),
  CONSTRAINT ck_a11y_guide_principle CHECK (principle IN ('인식의 용이성', '운용의 용이성', '이해의 용이성', '견고성')),
  CONSTRAINT ck_a11y_guide_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='KWCAG 2.2 점검 항목';

-- 15. 접근성 점검 기록 : 화면별로 항목을 점검한 결과. 관리자 화면에서 원칙별 통과율을 보여 주고, 발표 자료의 근거로 쓴다.
CREATE TABLE a11y_check (
  check_id         INT            NOT NULL AUTO_INCREMENT COMMENT '점검 번호 (AUTO_INCREMENT)',
  item_code        VARCHAR(10)    NOT NULL COMMENT '점검 항목 (a11y_guide)',
  page_id          VARCHAR(10)    NOT NULL COMMENT '점검한 화면 ID (UI-01 등)',
  check_result     VARCHAR(10)    NOT NULL COMMENT '결과 (PASS 통과, FAIL 미흡, NA 해당 없음)',
  tool_name        VARCHAR(30)    NOT NULL COMMENT '점검 방법 (NVDA, 내레이터, 키보드, Lighthouse, 눈으로 확인)',
  memo             VARCHAR(500)   NULL COMMENT '미흡한 내용과 고친 내용',
  check_user       VARCHAR(20)    NOT NULL COMMENT '점검한 사람 (member)',
  check_day        DATE           NOT NULL DEFAULT (CURRENT_DATE) COMMENT '점검한 날',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_a11y_check PRIMARY KEY (check_id),
  CONSTRAINT fk_a11y_check_guide FOREIGN KEY (item_code) REFERENCES a11y_guide (item_code),
  CONSTRAINT fk_a11y_check_member FOREIGN KEY (check_user) REFERENCES member (member_id),
  CONSTRAINT ck_a11y_check_result CHECK (check_result IN ('PASS', 'FAIL', 'NA')),
  CONSTRAINT ck_a11y_check_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='접근성 점검 기록';

-- ---------- 3. 청각장애인 자막·수어 뱃지 ----------
-- 16. 강의 접근성 정보 (자막·수어·음성해설) : 강의 하나에 여러 줄 (예: 한국어 자막 + 영어 자막 + 수어). 관리자가 확인한(verify_yn = Y) 줄만 뱃지로 보인다.
CREATE TABLE lecture_access (
  acc_id           INT            NOT NULL AUTO_INCREMENT COMMENT '번호 (AUTO_INCREMENT)',
  lec_id           INT            NOT NULL COMMENT '강의 (lecture)',
  acc_type         VARCHAR(10)    NOT NULL COMMENT '종류 (CAPTION 자막, SIGN 수어, AUDIO_DESC 음성해설)',
  lang_code        VARCHAR(10)    NOT NULL COMMENT '언어 (자막 ko·en·vi·zh·ja, 수어 ksl, 음성해설 ko)',
  caption_kind     VARCHAR(10)    NULL COMMENT '자막 종류 (HUMAN 사람이 단 자막, AUTO 자동 생성). 자막일 때만',
  verify_yn        CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '관리자 확인 여부 (Y만 뱃지 표시)',
  verify_user      VARCHAR(20)    NULL COMMENT '확인한 관리자 (member)',
  verify_date      DATETIME       NULL COMMENT '확인한 날',
  del_yn           CHAR(1)        NOT NULL DEFAULT 'N' COMMENT '삭제 여부 (Y = 삭제)',
  reg_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  mod_date         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일 (UPDATE 때 자동 갱신)',
  CONSTRAINT pk_lecture_access PRIMARY KEY (acc_id),
  CONSTRAINT uk_lecture_access UNIQUE (lec_id, acc_type, lang_code),
  CONSTRAINT fk_lecture_access_lecture FOREIGN KEY (lec_id) REFERENCES lecture (lec_id),
  CONSTRAINT fk_lecture_access_member FOREIGN KEY (verify_user) REFERENCES member (member_id),
  CONSTRAINT ck_lec_access_type CHECK (acc_type IN ('CAPTION', 'SIGN', 'AUDIO_DESC')),
  CONSTRAINT ck_lec_access_lang CHECK (lang_code IN ('ko', 'en', 'vi', 'zh', 'ja', 'ksl')),
  CONSTRAINT ck_lec_access_sign CHECK ((acc_type = 'SIGN' AND lang_code = 'ksl') OR (acc_type <> 'SIGN' AND lang_code <> 'ksl')),
  -- 자막(CAPTION)은 종류(HUMAN·AUTO)가 반드시 있고, 수어·음성해설은 비워 둔다 (NULL 이 CHECK 를 빠져나가지 않게 IS NOT NULL 을 함께 쓴다)
  CONSTRAINT ck_lec_access_kind CHECK ((acc_type = 'CAPTION' AND caption_kind IS NOT NULL AND caption_kind IN ('HUMAN', 'AUTO')) OR (acc_type <> 'CAPTION' AND caption_kind IS NULL)),
  CONSTRAINT ck_lec_access_verifier CHECK (verify_yn = 'N' OR verify_user IS NOT NULL),
  CONSTRAINT ck_lec_access_verify CHECK (verify_yn IN ('Y', 'N')),
  CONSTRAINT ck_lec_access_del CHECK (del_yn IN ('Y', 'N'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='강의 접근성 정보 (자막·수어·음성해설)';

-- =====================================================================
-- [3] 번호 자동 증가 · 수정일 자동 갱신
--     · 오라클의 시퀀스 대신 번호 컬럼에 AUTO_INCREMENT 를 붙였다 (INSERT 때 번호를 빼면 자동으로 들어간다)
--     · 오라클의 mod_date 트리거 대신 mod_date 에 ON UPDATE CURRENT_TIMESTAMP 를 붙였다
-- =====================================================================

-- =====================================================================
-- [4] 인덱스 (자주 거르는 조건)
-- =====================================================================
-- 오늘 받은 경험치 횟수 (하루 한도), 마이페이지 경험치 내역
CREATE INDEX idx_exp_log_member         ON exp_log (member_id, log_day);
-- (watch_log 는 uk_watch_log (member_id, lec_id, watch_day) 인덱스로 오늘 체크 여부·많이 들은 과목을 찾는다)
-- 성장 타임라인
CREATE INDEX idx_level_history_member   ON level_history (member_id, reg_date);
-- 학년·과목별 퀴즈 목록
CREATE INDEX idx_quiz_cat             ON quiz (cat_id, open_yn);
-- 내 응시 기록, 처음 통과 여부
CREATE INDEX idx_quiz_result_member     ON quiz_result (member_id, quiz_id);
-- 문항별 정답률 (관리자)
CREATE INDEX idx_quiz_answer_item     ON quiz_answer (item_id);
-- 오답노트 '아직 못 푼 문제' 탭
CREATE INDEX idx_wrong_note_solved    ON wrong_note (member_id, solved_yn);
-- 원칙별 통과율
CREATE INDEX idx_a11y_check_item      ON a11y_check (item_code, check_result);
-- '자막 있는 강의만' 필터, 뱃지
CREATE INDEX idx_lecture_access_type  ON lecture_access (acc_type, verify_yn, lec_id);

-- =====================================================================
-- [5] 뷰 : 삭제된 데이터(del_yn = 'Y')는 빼고 보여준다
-- =====================================================================
-- 5-1. growth_summary : 마스코트 카드 (레벨·이미지·대체 텍스트·다음 레벨까지 남은 경험치)
CREATE OR REPLACE VIEW growth_summary AS
SELECT g.member_id, u.member_name, g.mascot_name,
       g.total_exp, g.level_no, cur.level_name,
       cur.img_path                                              AS level_img,
       mc.subject_name                                           AS main_subject,
       mc.img_path                                               AS costume_img,
       CONCAT(cur.alt_text, IF(mc.costume_id IS NULL, '', CONCAT(' ', mc.alt_text))) AS mascot_alt,
       nx.need_exp                                               AS next_exp,
       CASE WHEN nx.level_no IS NULL THEN 0
            ELSE nx.need_exp - g.total_exp END                  AS remain_exp,
       CASE WHEN nx.level_no IS NULL THEN 100
            ELSE ROUND((g.total_exp - cur.need_exp) * 100 / (nx.need_exp - cur.need_exp)) END AS progress_pct,
       g.streak_days, g.last_study_date
FROM member_growth g
JOIN member u               ON u.member_id   = g.member_id
JOIN mascot_level cur      ON cur.level_no = g.level_no
LEFT JOIN mascot_level nx  ON nx.level_no  = g.level_no + 1 AND nx.del_yn = 'N'
LEFT JOIN mascot_costume mc ON mc.costume_id = g.costume_id AND mc.del_yn = 'N'
WHERE g.del_yn = 'N';

-- 5-2. quiz_summary : 퀴즈 목록 (학년·과목, 문항 수, 응시 수, 통과한 사람 수)
CREATE OR REPLACE VIEW quiz_summary AS
SELECT q.quiz_id, q.cat_id, c.school_level, c.grade, c.subject_name,
       q.lec_id, q.unit_name, q.title, q.pass_score, q.time_limit_min, q.open_yn, q.reg_date,
       (SELECT COUNT(*) FROM quiz_item i
        WHERE i.quiz_id = q.quiz_id AND i.del_yn = 'N')                       AS item_count,
       (SELECT COUNT(*) FROM quiz_result r
        WHERE r.quiz_id = q.quiz_id AND r.del_yn = 'N')                       AS try_count,
       (SELECT COUNT(DISTINCT r.member_id) FROM quiz_result r
        WHERE r.quiz_id = q.quiz_id AND r.pass_yn = 'Y' AND r.del_yn = 'N')   AS pass_user_count
FROM quiz q
JOIN category c ON c.cat_id = q.cat_id
WHERE q.del_yn = 'N';

-- 5-3. lecture_access_summary : 강의별 자막·수어·음성해설 뱃지 (관리자가 확인한 것만)
CREATE OR REPLACE VIEW lecture_access_summary AS
SELECT l.lec_id,
       IFNULL(MAX(CASE WHEN a.acc_type = 'CAPTION' THEN 'Y' END), 'N')                          AS caption_yn,
       IFNULL(MAX(CASE WHEN a.acc_type = 'CAPTION' AND a.lang_code = 'ko' THEN 'Y' END), 'N')   AS caption_ko_yn,
       IFNULL(MAX(CASE WHEN a.acc_type = 'CAPTION' AND a.caption_kind = 'HUMAN' THEN 'Y' END), 'N') AS human_caption_yn,
       IFNULL(MAX(CASE WHEN a.acc_type = 'SIGN' THEN 'Y' END), 'N')                             AS sign_yn,
       IFNULL(MAX(CASE WHEN a.acc_type = 'AUDIO_DESC' THEN 'Y' END), 'N')                       AS audio_desc_yn,
       GROUP_CONCAT(CASE WHEN a.acc_type = 'CAPTION' THEN a.lang_code END ORDER BY a.lang_code SEPARATOR ',')                                                  AS caption_langs
FROM lecture l
LEFT JOIN lecture_access a ON a.lec_id = l.lec_id AND a.verify_yn = 'Y' AND a.del_yn = 'N'
WHERE l.del_yn = 'N'
GROUP BY l.lec_id;
