-- =====================================================================
-- MODO_Learn (모두의 강의실) : 더미 데이터 (MySQL 8.0)                    2026.11.30
--   화면 확인 · 발표 시연용 가짜 데이터. 1~20번 강의 링크(lec_url)는 실제로 없는 예시 주소다
--   (유튜브 영상 ID 가 없다 -> 강의 상세에서는 "원본 사이트에서 보기"로 나온다)
--   21~108번은 실제 유튜브 교육 영상 (video_id 가 있어서 썸네일이 보이고 사이트 안에서 재생된다)
--
--  실행 순서 : ① MODO_Learn최종.sql 전체 실행 (modo_learn DB 를 지우고 테이블을 새로 만든다)
--              ② 이 파일 전체 실행
--  주의 : 번호(cat_id · lec_id 등)를 직접 넣으므로 ①을 실행한 빈 DB 에서 한 번만 실행한다
--         (두 번 실행하면 PK 중복 오류가 난다 -> ①부터 다시)
--
--  테스트 계정 (비밀번호는 모두 test1234a)
--    admin      관리자
--    minji2026  중학교 2학년 · 찜 폴더 3개 · 접근성 글자 크게
--    jiho01     초등학교 3학년
--    seoyeon    고등학교 1학년 · 자막 영어 우선
--    parent01   학부모 (학교급 없음) · 고대비 · 움직임 끄기
--    blocked01  이용 제한 회원 (로그인 차단 확인용)
--
--  넣는 데이터 : 회원 6 · 찜 폴더 9 · 분류 15 · 강의 20 (숨김 1) · 태그 12 · 강의 태그 30
--               찜 13 · 리뷰 12 · 도움돼요 8 · 강의 추천 5 · 신고 4 · 질문 5 · 답변 3 · 공지 5
--               접근성 설정 3 · KWCAG 점검 항목 33 · 점검 기록 6 · 자막/수어 정보 11
--  넣지 않는 테이블 : 마스코트 · 퀴즈 · 경험치 · 시청 기록 · 강의 파일 (이번 범위에서 구현하지 않음)
-- =====================================================================
SET NAMES utf8mb4;
USE modo_learn;

-- =====================================================================
-- 1. 회원 (비밀번호 : SHA-256 해시, 모두 test1234a)
-- =====================================================================
INSERT INTO member (member_id, member_pw, member_name, email, school_level, grade, member_role, member_status, reg_date) VALUES
 ('admin',     SHA2('test1234a', 256), '관리자', 'admin@modo.example',   'NONE',   NULL, 'ADMIN', 'ACTIVE',  NOW() - INTERVAL 60 DAY),
 ('minji2026', SHA2('test1234a', 256), '김민지', 'minji@modo.example',   'MIDDLE', 2,    'USER',  'ACTIVE',  NOW() - INTERVAL 45 DAY),
 ('jiho01',    SHA2('test1234a', 256), '이지호', 'jiho@modo.example',    'ELEM',   3,    'USER',  'ACTIVE',  NOW() - INTERVAL 40 DAY),
 ('seoyeon',   SHA2('test1234a', 256), '박서연', 'seoyeon@modo.example', 'HIGH',   1,    'USER',  'ACTIVE',  NOW() - INTERVAL 30 DAY),
 ('parent01',  SHA2('test1234a', 256), '정은정', 'parent@modo.example',  'NONE',   NULL, 'USER',  'ACTIVE',  NOW() - INTERVAL 20 DAY),
 ('blocked01', SHA2('test1234a', 256), '한제한', 'blocked@modo.example', 'ELEM',   5,    'USER',  'BLOCKED', NOW() - INTERVAL 15 DAY);

-- =====================================================================
-- 2. 찜 폴더 (회원마다 기본 폴더 1개 + 직접 만든 폴더)
-- =====================================================================
INSERT INTO favorite_folder (folder_id, member_id, folder_name, default_yn) VALUES
 (1, 'admin',     '기본 폴더', 'Y'),
 (2, 'minji2026', '기본 폴더', 'Y'),
 (3, 'minji2026', '수학 복습', 'N'),
 (4, 'minji2026', '시험 대비', 'N'),
 (5, 'jiho01',    '기본 폴더', 'Y'),
 (6, 'seoyeon',   '기본 폴더', 'Y'),
 (7, 'seoyeon',   '국어 공부', 'N'),
 (8, 'parent01',  '기본 폴더', 'Y'),
 (9, 'blocked01', '기본 폴더', 'Y');

-- =====================================================================
-- 3. 분류 (학교급 · 학년 · 과목, 비어 있으면 "전체")
-- =====================================================================
INSERT INTO category (cat_id, school_level, grade, subject_name) VALUES
 (1,  'ELEM',   3,    '수학'),
 (2,  'ELEM',   5,    '과학'),
 (3,  'ELEM',   NULL, '국어'),
 (4,  'MIDDLE', 1,    '영어'),
 (5,  'MIDDLE', 2,    '수학'),
 (6,  'HIGH',   1,    '국어'),
 (7,  'HIGH',   2,    '한국사'),
 (8,  NULL,     NULL, '정보'),
 (9,  NULL,     NULL, NULL),
 (10, 'ELEM',   4,    '사회'),
 (11, 'ELEM',   6,    '영어'),
 (12, 'MIDDLE', 3,    '과학'),
 (13, 'HIGH',   3,    '수학'),
 (14, 'HIGH',   1,    '영어'),
 (15, 'MIDDLE', NULL, '음악');

-- =====================================================================
-- 4. 강의 20개
--    · 출처가 OWN(자체제작)이면 own_yn = 'Y'
--    · 19번은 신고 처리로 숨김(hide_yn = 'Y') -> 목록에 안 나오고 상세는 404
--    · 18번은 강의 추천(1번)을 승인해서 등록된 강의 (reg_user = 추천한 회원)
--    · 등록일 7일 이내 = NEW 뱃지, 조회수 100 이상 + 평균 별점 4.0 이상 = 인기 뱃지
-- =====================================================================
INSERT INTO lecture (lec_id, cat_id, title, teacher, source_type, lec_url, intro, difficulty, own_yn, hide_yn, view_count, reg_user, reg_date) VALUES
 (1,  1,  '분수의 덧셈과 뺄셈 한 번에 정리', '김수연', 'EBS',
      'https://primary.ebs.co.kr/dummy/math-3-1', '분모가 같은 분수의 덧셈과 뺄셈을 그림으로 차근차근 알아봐요.', 'BASIC', 'N', 'N', 320, NULL, NOW() - INTERVAL 40 DAY),
 (2,  1,  '곱셈구구 노래로 외우기', '박하늘', 'ETC',
      'https://modo.example/dummy/times-table', '노래와 손뼉 놀이로 2단부터 9단까지 익혀요.', 'BASIC', 'N', 'N', 145, NULL, NOW() - INTERVAL 3 DAY),
 (3,  2,  '용해와 용액 실험 따라 하기', '이도윤', 'EBS',
      'https://primary.ebs.co.kr/dummy/science-5-2', '설탕과 소금이 물에 녹는 모습을 실험으로 관찰해요.', 'NORMAL', 'N', 'N', 88, NULL, NOW() - INTERVAL 12 DAY),
 (4,  3,  '초등 맞춤법 헷갈리는 말 30개', '정하린', 'ETC',
      'https://modo.example/dummy/spelling', '되/돼, 안/않처럼 자주 틀리는 말을 예문으로 정리했어요.', 'BASIC', 'N', 'N', 210, NULL, NOW() - INTERVAL 25 DAY),
 (5,  4,  '중1 be동사와 일반동사 완벽 정리', '최유진', 'EBS',
      'https://mid.ebs.co.kr/dummy/eng-1-1', '현재형 문장의 부정문과 의문문 만드는 법을 비교해요.', 'BASIC', 'N', 'N', 176, NULL, NOW() - INTERVAL 5 DAY),
 (6,  5,  '일차함수 그래프 그리기', '한지민', 'KMOOC',
      'https://www.kmooc.kr/dummy/linear-function', '기울기와 y절편으로 일차함수 그래프를 그려 봐요.', 'NORMAL', 'N', 'N', 64, NULL, NOW() - INTERVAL 18 DAY),
 (7,  6,  '고1 문학 현대시 감상법', '오세훈', 'EBS',
      'https://www.ebsi.co.kr/dummy/poem-1', '화자·정서·표현법을 중심으로 현대시를 읽는 방법을 익혀요.', 'NORMAL', 'N', 'N', 132, NULL, NOW() - INTERVAL 30 DAY),
 (8,  7,  '조선 후기 사회 변화 한눈에 보기', '윤서진', 'KMOOC',
      'https://www.kmooc.kr/dummy/korean-history', '농업·상업의 변화와 신분제 동요를 흐름으로 정리해요.', 'ADVANCED', 'N', 'N', 47, NULL, NOW() - INTERVAL 2 DAY),
 (9,  8,  '엔트리로 시작하는 첫 코딩', '모두의 강의실', 'OWN',
      'https://modo.example/own/entry-coding', '블록 코딩으로 순차·반복·조건을 직접 만들어 봐요.', 'BASIC', 'Y', 'N', 98, NULL, NOW() - INTERVAL 6 DAY),
 (10, 9,  '공부 계획 세우는 법', '모두의 강의실', 'OWN',
      'https://modo.example/own/study-plan', '하루·일주일 공부 계획을 세우고 지키는 방법을 알려 줘요.', 'BASIC', 'Y', 'N', 250, NULL, NOW() - INTERVAL 1 DAY),
 (11, 10, '우리 지역의 문화유산 탐방', '강민서', 'EBS',
      'https://primary.ebs.co.kr/dummy/heritage-4', '우리 고장의 문화유산을 찾아보고 소개하는 방법을 배워요.', 'BASIC', 'N', 'N', 76, NULL, NOW() - INTERVAL 9 DAY),
 (12, 11, '초등 6학년 영어 과거형 말하기', '로라 김', 'EBS',
      'https://primary.ebs.co.kr/dummy/eng-6-past', '어제 한 일을 영어 과거형으로 말해 봐요.', 'BASIC', 'N', 'N', 133, NULL, NOW() - INTERVAL 4 DAY),
 (13, 12, '화학 반응의 규칙과 에너지', '서지훈', 'EBS',
      'https://mid.ebs.co.kr/dummy/science-3-chem', '질량 보존 법칙과 일정 성분비 법칙을 실험으로 확인해요.', 'NORMAL', 'N', 'N', 59, NULL, NOW() - INTERVAL 15 DAY),
 (14, 13, '수능 대비 미적분 핵심 개념', '조현우', 'KMOOC',
      'https://www.kmooc.kr/dummy/calculus', '극한·미분·적분의 핵심 개념과 자주 나오는 유형을 정리해요.', 'ADVANCED', 'N', 'N', 402, NULL, NOW() - INTERVAL 60 DAY),
 (15, 14, '고1 영어 독해 주제 찾기', '문하은', 'EBS',
      'https://www.ebsi.co.kr/dummy/reading-topic', '글의 주제와 요지를 빠르게 찾는 방법을 연습해요.', 'NORMAL', 'N', 'N', 118, NULL, NOW() - INTERVAL 20 DAY),
 (16, 15, '리코더로 배우는 음악 기초', '배유나', 'ETC',
      'https://modo.example/dummy/recorder', '리코더 운지법과 쉬운 곡 연주로 악보 읽기를 익혀요.', 'BASIC', 'N', 'N', 41, NULL, NOW()),
 (17, 8,  '스크래치로 만드는 미로 게임', '모두의 강의실', 'OWN',
      'https://modo.example/own/scratch-maze', '스프라이트와 조건문으로 나만의 미로 게임을 만들어요.', 'NORMAL', 'Y', 'N', 67, NULL, NOW() - INTERVAL 8 DAY),
 (18, 2,  '태양계 행성 이야기', '임태양', 'EBS',
      'https://primary.ebs.co.kr/dummy/solar-system', '태양계 여덟 행성의 크기와 특징을 비교해 봐요.', 'BASIC', 'N', 'N', 35, 'jiho01', NOW() - INTERVAL 7 DAY),
 (19, 4,  '영어 발음 기초 파닉스', '제니 박', 'ETC',
      'https://modo.example/dummy/phonics', '알파벳 소리와 파닉스 규칙으로 영어 단어를 읽어요.', 'BASIC', 'N', 'Y', 30, NULL, NOW() - INTERVAL 35 DAY),
 (20, 7,  '근현대사 연표 한 장 정리', '윤서진', 'EBS',
      'https://www.ebsi.co.kr/dummy/modern-history', '개항부터 광복까지 중요한 사건을 연표 한 장으로 정리해요.', 'NORMAL', 'N', 'N', 90, NULL, NOW() - INTERVAL 11 DAY);

-- 실제 유튜브 강의 8개 (2026.12.02 확인 : 공개 영상 + 다른 사이트에 넣어 재생 가능)
--   teacher 는 영상에 나온 선생님, 없으면 채널 이름
INSERT INTO lecture (lec_id, cat_id, title, teacher, source_type, lec_url, video_id, intro, difficulty, own_yn, hide_yn, view_count, reg_user, reg_date) VALUES
 (21, 1,  '초등 수학 개념잡기 - 분수의 덧셈과 뺄셈', 'EBS Learning', 'YOUTUBE',
      'https://www.youtube.com/watch?v=giF_f0AEgb8', 'giF_f0AEgb8', 'EBS 초등 수학 개념잡기 27강. 분수의 덧셈과 뺄셈을 개념부터 정리해요.', 'BASIC', 'N', 'N', 184, NULL, NOW() - INTERVAL 14 DAY),
 (22, 2,  '태양계에는 어떤 구성원이 있을까요?', '티사이언스TV', 'YOUTUBE',
      'https://www.youtube.com/watch?v=-wpLko6sApM', '-wpLko6sApM', '초등 과학 5-1 태양계와 별. 태양계 · 천체 · 행성 · 위성이 무엇인지 알아봐요.', 'BASIC', 'N', 'N', 97, NULL, NOW() - INTERVAL 6 DAY),
 (23, 4,  'be동사 20분만에 확실히 이해하기', '밀가루쌤영어', 'YOUTUBE',
      'https://www.youtube.com/watch?v=9mNZ4rofIAY', '9mNZ4rofIAY', 'be동사의 뜻과 쓰임을 예문과 문제로 짧게 정리해요.', 'BASIC', 'N', 'N', 152, NULL, NOW() - INTERVAL 9 DAY),
 (24, 5,  '일차함수 y=ax+b 그래프의 성질', '장계환', 'YOUTUBE',
      'https://www.youtube.com/watch?v=umvPRyBqa_U', 'umvPRyBqa_U', '비상교육 온리원 중2 수학. 기울기와 y절편에 따라 그래프가 어떻게 달라지는지 알아봐요.', 'NORMAL', 'N', 'N', 121, NULL, NOW() - INTERVAL 3 DAY),
 (25, 6,  '고1 현대시 - 자화상 (윤동주)', '솔빛국어', 'YOUTUBE',
      'https://www.youtube.com/watch?v=zcslierrY6c', 'zcslierrY6c', '윤동주의 「자화상」을 화자의 정서와 표현법 중심으로 감상해요.', 'NORMAL', 'N', 'N', 73, NULL, NOW() - INTERVAL 21 DAY),
 (26, 7,  '조선 후기 정치 - 탕평 정치', '최태성', 'YOUTUBE',
      'https://www.youtube.com/watch?v=pPUcqup2YZ8', 'pPUcqup2YZ8', '숙종 · 영조 · 정조 시대 탕평 정치의 흐름을 정리해요.', 'ADVANCED', 'N', 'N', 236, NULL, NOW() - INTERVAL 16 DAY),
 (27, 8,  '엔트리 학습하기 - 이상한 숲속의 엔트리봇', '알파쿠', 'YOUTUBE',
      'https://www.youtube.com/watch?v=rD3-MMFdepA', 'rD3-MMFdepA', '엔트리 학습하기로 순차 · 반복 · 선택 같은 코딩 기초를 익혀요.', 'BASIC', 'N', 'N', 58, NULL, NOW() - INTERVAL 2 DAY),
 (28, 12, '화학 반응의 규칙 - 질량 보존 법칙', '안현정', 'YOUTUBE',
      'https://www.youtube.com/watch?v=7iN6gGjHhrU', '7iN6gGjHhrU', '비상교육 온리원 중3 과학. 화학 반응 전후 질량이 같다는 질량 보존 법칙을 배워요.', 'NORMAL', 'N', 'N', 109, NULL, NOW() - INTERVAL 8 DAY);

-- 실제 유튜브 강의 36개 더 (29~64번, 2026.12.02 확인 : 공개 영상 + 다른 사이트에 넣어 재생 가능)
INSERT INTO lecture (lec_id, cat_id, title, teacher, source_type, lec_url, video_id, intro, difficulty, own_yn, hide_yn, view_count, reg_user, reg_date) VALUES
 (29, 1 , '초등 수학 개념잡기 - 분수의 덧셈과 뺄셈 원리', 'EBS Learning', 'YOUTUBE',
      'https://www.youtube.com/watch?v=QpzG3mjVQZw', 'QpzG3mjVQZw', '분수끼리 더하고 뺄 때 왜 분모를 같게 해야 하는지 원리부터 알아봐요.', 'BASIC', 'N', 'N', 142, NULL, NOW() - INTERVAL 33 DAY),
 (30, 1 , '초등 수학 개념잡기 - 분수 이해하기', 'EBS Learning', 'YOUTUBE',
      'https://www.youtube.com/watch?v=WptGW1txi7g', 'WptGW1txi7g', '전체와 부분으로 분수의 뜻을 그림과 함께 이해해요.', 'BASIC', 'N', 'N', 205, NULL, NOW() - INTERVAL 47 DAY),
 (31, 1 , '초등 수학 개념잡기 - 덧셈과 뺄셈의 여러 가지 방법', 'EBS Learning', 'YOUTUBE',
      'https://www.youtube.com/watch?v=LU8uR_mJccE', 'LU8uR_mJccE', '세 자리 수의 덧셈과 뺄셈을 여러 가지 방법으로 계산해 봐요.', 'BASIC', 'N', 'N', 96, NULL, NOW() - INTERVAL 52 DAY),
 (32, 2 , '백점맞는과학 - 태양계와 별', '동아출판', 'YOUTUBE',
      'https://www.youtube.com/watch?v=9FezkFryUCw', '9FezkFryUCw', '초등 5학년 과학 태양계와 별 단원의 핵심 내용을 정리해요.', 'BASIC', 'N', 'N', 88, NULL, NOW() - INTERVAL 13 DAY),
 (33, 3 , '우리말 꽃이 피었습니다 - 되 vs 돼', '학교가는길TV', 'YOUTUBE',
      'https://www.youtube.com/watch?v=jaCCJKdznxM', 'jaCCJKdznxM', '헷갈리는 되와 돼를 구분하는 방법을 연습 문제로 익혀요.', 'BASIC', 'N', 'N', 167, NULL, NOW() - INTERVAL 19 DAY),
 (34, 3 , '1분 맞춤법 - 되와 돼를 구분하는 방법', '용툰과 교육영상', 'YOUTUBE',
      'https://www.youtube.com/watch?v=LLB_6H8QW3I', 'LLB_6H8QW3I', '짧은 애니메이션으로 되와 돼를 쉽게 구분해요.', 'BASIC', 'N', 'N', 121, NULL, NOW() - INTERVAL 4 DAY),
 (35, 3 , '노래 가사로 풀어보는 맞춤법 - 되와 돼의 차이', '서울시교육청TV', 'YOUTUBE',
      'https://www.youtube.com/watch?v=ESnh3CNYugM', 'ESnh3CNYugM', '노래 가사 속 되와 돼를 찾아보며 맞춤법을 익혀요.', 'BASIC', 'N', 'N', 74, NULL, NOW() - INTERVAL 27 DAY),
 (36, 4 , '중학 영문법 - be 동사', '빈이쌤영어', 'YOUTUBE',
      'https://www.youtube.com/watch?v=UPpLSg2eZBU', 'UPpLSg2eZBU', '영어 기초가 부족한 중학생을 위해 be동사의 뜻과 쓰임을 정리해요.', 'BASIC', 'N', 'N', 133, NULL, NOW() - INTERVAL 22 DAY),
 (37, 4 , '중1 영어 문법 - 일반동사의 기초', 'David 5분영어', 'YOUTUBE',
      'https://www.youtube.com/watch?v=pkKFSclGKZc', 'pkKFSclGKZc', '일반동사의 현재형과 3인칭 단수 규칙을 교과서 예문으로 익혀요.', 'BASIC', 'N', 'N', 81, NULL, NOW() - INTERVAL 38 DAY),
 (38, 5 , '일차함수의 그래프 - 절편과 기울기', '장계환', 'YOUTUBE',
      'https://www.youtube.com/watch?v=S3vDYWmbK9U', 'S3vDYWmbK9U', 'x절편 · y절편 · 기울기의 뜻을 알고 그래프를 그려 봐요.', 'NORMAL', 'N', 'N', 156, NULL, NOW() - INTERVAL 29 DAY),
 (39, 5 , '일차함수의 그래프 - 기울기와 y절편', '수학귀신', 'YOUTUBE',
      'https://www.youtube.com/watch?v=_pqQUWj6oIg', '_pqQUWj6oIg', '기울기와 y절편만으로 일차함수 그래프를 빠르게 그리는 방법이에요.', 'NORMAL', 'N', 'N', 92, NULL, NOW() - INTERVAL 9 DAY),
 (40, 5 , '일차함수의 뜻과 그래프', '수학 맛집', 'YOUTUBE',
      'https://www.youtube.com/watch?v=pax8nWEZJdE', 'pax8nWEZJdE', '함수와 일차함수의 뜻부터 그래프까지 차근차근 배워요.', 'BASIC', 'N', 'N', 118, NULL, NOW() - INTERVAL 41 DAY),
 (41, 5 , '일차함수와 일차방정식의 관계', '이승준', 'YOUTUBE',
      'https://www.youtube.com/watch?v=wnjeG3kmvc8', 'wnjeG3kmvc8', '미지수가 2개인 일차방정식의 그래프가 일차함수와 어떻게 이어지는지 알아봐요.', 'NORMAL', 'N', 'N', 77, NULL, NOW() - INTERVAL 17 DAY),
 (42, 6 , '현대시 - 또 다른 고향 (윤동주)', '조인수', 'YOUTUBE',
      'https://www.youtube.com/watch?v=xjT_JnmL7ro', 'xjT_JnmL7ro', '고1 올림포스 국어에 실린 윤동주의 「또 다른 고향」을 분석해요.', 'NORMAL', 'N', 'N', 64, NULL, NOW() - INTERVAL 24 DAY),
 (43, 6 , '고1 현대시 - 꽃덤불 (신석정)', '솔빛국어', 'YOUTUBE',
      'https://www.youtube.com/watch?v=x70m97JJtfQ', 'x70m97JJtfQ', '신석정의 「꽃덤불」을 시대 배경과 표현법 중심으로 감상해요.', 'NORMAL', 'N', 'N', 58, NULL, NOW() - INTERVAL 35 DAY),
 (44, 7 , '조선 후기 정치 - 조선의 대외 관계', '최태성', 'YOUTUBE',
      'https://www.youtube.com/watch?v=81bEM8DYYa4', '81bEM8DYYa4', '호란 이후 청 · 일본과의 관계 변화를 정리해요.', 'ADVANCED', 'N', 'N', 189, NULL, NOW() - INTERVAL 26 DAY),
 (45, 7 , '조선 후기 정치 한 번에 정리', '최태성', 'YOUTUBE',
      'https://www.youtube.com/watch?v=TyJ13yTpO1c', 'TyJ13yTpO1c', '붕당 정치부터 세도 정치까지 조선 후기 정치의 흐름을 한 강으로 정리해요.', 'NORMAL', 'N', 'N', 274, NULL, NOW() - INTERVAL 44 DAY),
 (46, 8 , '엔트리의 시작 - 블록 코딩 첫걸음', 'Aha', 'YOUTUBE',
      'https://www.youtube.com/watch?v=EA66I8PT7ZE', 'EA66I8PT7ZE', '엔트리 화면과 메뉴를 하나씩 익히며 블록 코딩을 시작해요.', 'BASIC', 'N', 'N', 63, NULL, NOW() - INTERVAL 12 DAY),
 (47, 8 , '엔트리 기초 - 엔트리 가입하기', '코알라 게임코딩', 'YOUTUBE',
      'https://www.youtube.com/watch?v=LPt-jyYHGK0', 'LPt-jyYHGK0', '엔트리에 가입하고 작품 만들기 화면을 처음 열어 봐요.', 'BASIC', 'N', 'N', 45, NULL, NOW() - INTERVAL 3 DAY),
 (48, 8 , '초등학생을 위한 엔트리 - 엔트리의 기초', '달세뇨필름', 'YOUTUBE',
      'https://www.youtube.com/watch?v=sivwnBw3oa8', 'sivwnBw3oa8', '오브젝트와 블록을 움직여 보며 엔트리의 기초를 익혀요.', 'BASIC', 'N', 'N', 52, NULL, NOW() - INTERVAL 31 DAY),
 (49, 9 , '나에게 딱 맞는 공부 계획 세우는 법', '경기도 지식 GSEEK', 'YOUTUBE',
      'https://www.youtube.com/watch?v=MVYteAzcN5s', 'MVYteAzcN5s', '혼자 공부할 때 지킬 수 있는 계획을 세우는 방법을 알려 줘요.', 'BASIC', 'N', 'N', 213, NULL, NOW() - INTERVAL 15 DAY),
 (50, 9 , '공부 습관 - 시간 관리와 노트 정리 요령', '앤디쌤', 'YOUTUBE',
      'https://www.youtube.com/watch?v=129rOs2h88Q', '129rOs2h88Q', '시간 관리와 노트 필기 요령으로 좋은 공부 습관을 만들어요.', 'BASIC', 'N', 'N', 98, NULL, NOW() - INTERVAL 58 DAY),
 (51, 10, '우리 지역의 문화유산 소개 자료 만들기', '나대유쌤', 'YOUTUBE',
      'https://www.youtube.com/watch?v=who2UTlXr6c', 'who2UTlXr6c', '초등 4학년 사회 2단원. 우리 지역 문화유산을 조사해 소개 자료를 만들어요.', 'BASIC', 'N', 'N', 57, NULL, NOW() - INTERVAL 21 DAY),
 (52, 10, '국가유산의 종류를 알아볼까요', '미래엔', 'YOUTUBE',
      'https://www.youtube.com/watch?v=PIT98wGSXg0', 'PIT98wGSXg0', '유형 · 무형 국가유산의 종류와 의미를 알아봐요.', 'BASIC', 'N', 'N', 69, NULL, NOW() - INTERVAL 6 DAY),
 (53, 10, '초등 4학년 사회 2단원 도입', '나대유쌤', 'YOUTUBE',
      'https://www.youtube.com/watch?v=Gq0k1gmWsSo', 'Gq0k1gmWsSo', '우리 지역의 역사를 배우는 2단원을 시작하며 전체 흐름을 살펴봐요.', 'BASIC', 'N', 'N', 38, NULL, NOW() - INTERVAL 36 DAY),
 (54, 11, '초등영어 기초문법 - 과거시제 쉽게 배우기', 'EBSlang', 'YOUTUBE',
      'https://www.youtube.com/watch?v=QcP62gXPIIU', 'QcP62gXPIIU', '이미 지난 일을 말할 때 쓰는 동사의 과거형을 쉽게 익혀요.', 'BASIC', 'N', 'N', 126, NULL, NOW() - INTERVAL 10 DAY),
 (55, 12, '질량 보존의 법칙', '안현정', 'YOUTUBE',
      'https://www.youtube.com/watch?v=ZR2Qp-Ja7FQ', 'ZR2Qp-Ja7FQ', '수박씨닷컴 중3 과학. 화학 반응 전후 질량이 보존되는 까닭을 알아봐요.', 'NORMAL', 'N', 'N', 84, NULL, NOW() - INTERVAL 28 DAY),
 (56, 12, '중3 화학 반응 - 질량보존법칙 개념부터', '은혜로운 과학생활', 'YOUTUBE',
      'https://www.youtube.com/watch?v=-GTcgFg-t4g', '-GTcgFg-t4g', '앙금 생성 · 기체 발생 반응으로 질량보존법칙을 개념부터 정리해요.', 'NORMAL', 'N', 'N', 71, NULL, NOW() - INTERVAL 18 DAY),
 (57, 12, '화학 반응의 규칙과 에너지 변화 - 질량보존법칙', '과학교사K', 'YOUTUBE',
      'https://www.youtube.com/watch?v=Bz5KofC7SW4', 'Bz5KofC7SW4', '현직 과학 선생님이 질량보존법칙을 실험 예시와 함께 설명해요.', 'NORMAL', 'N', 'N', 66, NULL, NOW() - INTERVAL 40 DAY),
 (58, 13, '고3 미적분 - 삼각함수의 극한과 미분', '수학쌤Zio', 'YOUTUBE',
      'https://www.youtube.com/watch?v=ubWkOxFYQjA', 'ubWkOxFYQjA', '삼각함수의 극한과 미분 공식을 유도하고 예제로 연습해요.', 'ADVANCED', 'N', 'N', 147, NULL, NOW() - INTERVAL 23 DAY),
 (59, 13, '개념원리 미적분 - 함수의 극한', '취미수학', 'YOUTUBE',
      'https://www.youtube.com/watch?v=YG2e3BCR88U', 'YG2e3BCR88U', '함수의 극한의 뜻과 계산법을 개념원리 교재로 정리해요.', 'ADVANCED', 'N', 'N', 103, NULL, NOW() - INTERVAL 50 DAY),
 (60, 13, '미적분 강의 - 극한과 미분', 'Edu4Equ', 'YOUTUBE',
      'https://www.youtube.com/watch?v=RHoxhBgB8jc', 'RHoxhBgB8jc', '극한에서 미분으로 이어지는 흐름을 그래프로 이해해요.', 'NORMAL', 'N', 'N', 49, NULL, NOW() - INTERVAL 66 DAY),
 (61, 14, '영어 독해 - 주제 찾기 문제풀이', '탑그레이드', 'YOUTUBE',
      'https://www.youtube.com/watch?v=p5T-HfJgjy4', 'p5T-HfJgjy4', '핵심어로 글의 주제를 빠르게 찾는 방법을 문제로 연습해요.', 'NORMAL', 'N', 'N', 94, NULL, NOW() - INTERVAL 14 DAY),
 (62, 14, '영어지문 첫 문장만 보고 주제 찾는 법', '최인호', 'YOUTUBE',
      'https://www.youtube.com/watch?v=GzkRkpdDaY8', 'GzkRkpdDaY8', '글의 첫 문장에서 주제를 예측하는 독해 요령을 알려 줘요.', 'NORMAL', 'N', 'N', 117, NULL, NOW() - INTERVAL 32 DAY),
 (63, 15, '악보 읽기가 처음이라면 - 음표와 쉼표부터', '말랑샘', 'YOUTUBE',
      'https://www.youtube.com/watch?v=gjqB-93sYK4', 'gjqB-93sYK4', '음표와 쉼표, 리듬 악보 읽기와 리듬치기 실습으로 악보와 친해져요.', 'BASIC', 'N', 'N', 72, NULL, NOW() - INTERVAL 16 DAY),
 (64, 15, '리코더의 음역별 연주법', '전북수업샘터', 'YOUTUBE',
      'https://www.youtube.com/watch?v=cQ-Uk0B6wfk', 'cQ-Uk0B6wfk', '낮은 음과 높은 음을 낼 때의 운지와 호흡을 2분 만에 익혀요.', 'BASIC', 'N', 'N', 41, NULL, NOW() - INTERVAL 5 DAY);

-- 실제 유튜브 강의 44개 더 (65~108번, 2026.12.02 확인 : 공개 영상 + 다른 사이트에 넣어 재생 가능, 제목은 영상 제목 그대로)
INSERT INTO lecture (lec_id, cat_id, title, teacher, source_type, lec_url, video_id, intro, difficulty, own_yn, hide_yn, view_count, reg_user, reg_date) VALUES
 (65, 1 , '초등 수학 개념잡기 - 28강 분수의 곱셈', 'EBS Learning', 'YOUTUBE',
      'https://www.youtube.com/watch?v=8wajwSXEfaM', '8wajwSXEfaM', '초등 수학 영상 강의예요. EBS Learning 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 67, NULL, NOW() - INTERVAL 13 DAY),
 (66, 1 , '초등 수학 개념잡기 - 29강 분수의 나눗셈', 'EBS Learning', 'YOUTUBE',
      'https://www.youtube.com/watch?v=8tAun8Bx8d4', '8tAun8Bx8d4', '초등 수학 영상 강의예요. EBS Learning 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 104, NULL, NOW() - INTERVAL 24 DAY),
 (67, 1 , '제33화 분수의 더하기, 분수의 빼기, 분수 계산의 기준 ''이것''만 기억하면 됩니다. l 분수 개념, 분수 사칙연산', '수학통역사_조안호', 'YOUTUBE',
      'https://www.youtube.com/watch?v=hwAdmQLR4rE', 'hwAdmQLR4rE', '초등 수학 영상 강의예요. 수학통역사_조안호 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 141, NULL, NOW() - INTERVAL 35 DAY),
 (68, 2 , '태양계 행성 이야기_초딩과 과학적으로 놀기', '과학기술정보통신부', 'YOUTUBE',
      'https://www.youtube.com/watch?v=tDlyUZZ9S1I', 'tDlyUZZ9S1I', '초등 과학 태양계와 별 영상 강의예요. 과학기술정보통신부 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 178, NULL, NOW() - INTERVAL 46 DAY),
 (69, 2 , '(초등 5학년 과학) 우주 교실 꾸미기: 태양계 모형 만들기', 'bbangsukchun', 'YOUTUBE',
      'https://www.youtube.com/watch?v=214dPPCP5ko', '214dPPCP5ko', '초등 과학 태양계와 별 영상 강의예요. bbangsukchun 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 215, NULL, NOW() - INTERVAL 57 DAY),
 (70, 2 , '[초등 5학년 | 과학] 태양계와 별 | 태양계 행성 | 행성의 크기 | 태양에서 행성까지의 거리', '밀크티타임', 'YOUTUBE',
      'https://www.youtube.com/watch?v=iEWRrjjShts', 'iEWRrjjShts', '초등 과학 태양계와 별 영상 강의예요. 밀크티타임 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 252, NULL, NOW() - INTERVAL 68 DAY),
 (71, 3 , '맞춤법 특강 1탄(되vs돼)', '앙리쌤', 'YOUTUBE',
      'https://www.youtube.com/watch?v=DSjIkfHcnMc', 'DSjIkfHcnMc', '초등 맞춤법 영상 강의예요. 앙리쌤 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 289, NULL, NOW() - INTERVAL 79 DAY),
 (72, 3 , '[ 1 ] 되와 돼(1), 하루 3분 맞춤법', '꽤노오력', 'YOUTUBE',
      'https://www.youtube.com/watch?v=KEs4WteJxpw', 'KEs4WteJxpw', '초등 맞춤법 영상 강의예요. 꽤노오력 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 66, NULL, NOW() - INTERVAL 10 DAY),
 (73, 3 , '되와 돼의 차이! 맞춤법 안 틀리는 방법! 노래 가사로 풀어보는 맞춤법 강의', '서울특별시교육청교육연구정보원', 'YOUTUBE',
      'https://www.youtube.com/watch?v=CZ8u22A5AL4', 'CZ8u22A5AL4', '초등 맞춤법 영상 강의예요. 서울특별시교육청교육연구정보원 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 103, NULL, NOW() - INTERVAL 21 DAY),
 (74, 3 , '맞춤법 퀴즈 1탄 / 초등 맞춤법 테스트', '한글하는당근쌤', 'YOUTUBE',
      'https://www.youtube.com/watch?v=cDvSzVpqQNo', 'cDvSzVpqQNo', '초등 맞춤법 영상 강의예요. 한글하는당근쌤 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 140, NULL, NOW() - INTERVAL 32 DAY),
 (75, 4 , '1시간만에 완벽하게 구분하는 Be동사 & 일반동사!! Are you ~? Do you ~? I''m not ~. I don''t ~. (부정문, 의문문) // 기초 영어 회화', '어션영어BasicEnglish', 'YOUTUBE',
      'https://www.youtube.com/watch?v=gN_FUd2I37c', 'gN_FUd2I37c', '중1 영어 문법 영상 강의예요. 어션영어BasicEnglish 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 177, NULL, NOW() - INTERVAL 43 DAY),
 (76, 4 , '[왕초보영어] be동사, 일반동사 과거 시제 완벽 정리ㅣ기초영어회화ㅣ기초영어문법', '할말하영 - 할 말은 하는 영어', 'YOUTUBE',
      'https://www.youtube.com/watch?v=ivfiLLYbFOE', 'ivfiLLYbFOE', '중1 영어 문법 영상 강의예요. 할말하영 - 할 말은 하는 영어 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 214, NULL, NOW() - INTERVAL 54 DAY),
 (77, 5 , '[중등인강/중2 수학] 일차함수와 그 그래프 - 수박씨닷컴 장계환 선생님', '비상교육 온리원 레슨', 'YOUTUBE',
      'https://www.youtube.com/watch?v=0f6P3bzIrjU', '0f6P3bzIrjU', '중2 수학 일차함수 영상 강의예요. 비상교육 온리원 레슨 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 251, NULL, NOW() - INTERVAL 65 DAY),
 (78, 5 , '중2(상) 일차함수와 그래프 [시험대비 문제풀이 part1] 잘 틀리는 유형 연습으로 실력을 올려보자!!!', '쪄니쌤의 수학교실', 'YOUTUBE',
      'https://www.youtube.com/watch?v=IxSfcxq_onc', 'IxSfcxq_onc', '중2 수학 일차함수 영상 강의예요. 쪄니쌤의 수학교실 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 288, NULL, NOW() - INTERVAL 76 DAY),
 (79, 5 , '[중2수학 이승준] 일차함수의 활용 - 온리원 중등', '비상교육 온리원 레슨', 'YOUTUBE',
      'https://www.youtube.com/watch?v=JvjL18a5H-M', 'JvjL18a5H-M', '중2 수학 일차함수 영상 강의예요. 비상교육 온리원 레슨 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 65, NULL, NOW() - INTERVAL 7 DAY),
 (80, 6 , '그 방을 생각하며 김수영 현대시 해설 강의', '박전현TV', 'YOUTUBE',
      'https://www.youtube.com/watch?v=DHhlABiDokQ', 'DHhlABiDokQ', '고1 국어 현대시 영상 강의예요. 박전현TV 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 102, NULL, NOW() - INTERVAL 18 DAY),
 (81, 6 , '풀꽃(나태주)현대시 감상일상적 존재.자세히 보아야.오래 보아야(국어개념 이서연)', '연튜브이서연', 'YOUTUBE',
      'https://www.youtube.com/watch?v=ejUkK2K4C54', 'ejUkK2K4C54', '고1 국어 현대시 영상 강의예요. 연튜브이서연 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 139, NULL, NOW() - INTERVAL 29 DAY),
 (82, 7 , '[기본별개념4] 18-1 실학의 등장 / 18강 조선(후기 문화) ｜ 한국사능력검정시험 기본 PT 분절', '최태성TV', 'YOUTUBE',
      'https://www.youtube.com/watch?v=AU_83zlwpgU', 'AU_83zlwpgU', '한국사 조선 후기 영상 강의예요. 최태성TV 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 176, NULL, NOW() - INTERVAL 40 DAY),
 (83, 7 , '[심화별개념3]_ 25강 조선 후기(사회) ｜한국사능력검정시험 심화', '최태성TV', 'YOUTUBE',
      'https://www.youtube.com/watch?v=EqVtuTEoErY', 'EqVtuTEoErY', '한국사 조선 후기 영상 강의예요. 최태성TV 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 213, NULL, NOW() - INTERVAL 51 DAY),
 (84, 7 , '조선 시대로 돌아간 큰별쌤', '최태성TV', 'YOUTUBE',
      'https://www.youtube.com/watch?v=9WojDydqNMg', '9WojDydqNMg', '한국사 조선 후기 영상 강의예요. 최태성TV 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 250, NULL, NOW() - INTERVAL 62 DAY),
 (85, 8 , '엔트리 사용법 - 초등 코딩교육', '럭키패밀리', 'YOUTUBE',
      'https://www.youtube.com/watch?v=F7vW8ZsCIs8', 'F7vW8ZsCIs8', '엔트리 코딩 영상 강의예요. 럭키패밀리 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 287, NULL, NOW() - INTERVAL 73 DAY),
 (86, 8 , '[HD]코딩교육의 시작 - 엔트리 기초 배우기', '아이티동스쿨', 'YOUTUBE',
      'https://www.youtube.com/watch?v=bw0QRv2kTxk', 'bw0QRv2kTxk', '엔트리 코딩 영상 강의예요. 아이티동스쿨 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 64, NULL, NOW() - INTERVAL 4 DAY),
 (87, 8 , '초등코딩교육 집에서 배우는 코딩~ 엔트리첫걸음배우기 - 이컴쌤', '이컴쌤', 'YOUTUBE',
      'https://www.youtube.com/watch?v=7cLIWmj42h0', '7cLIWmj42h0', '엔트리 코딩 영상 강의예요. 이컴쌤 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 101, NULL, NOW() - INTERVAL 15 DAY),
 (88, 9 , '공부법 베스트셀러 작가가 알려주는 공부 계획 짜는 법 / 중등 고등학생 공부 계획표', '대치동 진우쌤 / 정진우 수학', 'YOUTUBE',
      'https://www.youtube.com/watch?v=CRriem6WFRE', 'CRriem6WFRE', '공부법 영상 강의예요. 대치동 진우쌤 / 정진우 수학 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 138, NULL, NOW() - INTERVAL 26 DAY),
 (89, 9 , '대부분 이렇게 안 합니다. (ft. 공부 계획 세우는 법)', '성적PT : 가짜 공부 판별소', 'YOUTUBE',
      'https://www.youtube.com/watch?v=4OWR1L4Albw', '4OWR1L4Albw', '공부법 영상 강의예요. 성적PT : 가짜 공부 판별소 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 175, NULL, NOW() - INTERVAL 37 DAY),
 (90, 9 , '[공부다이어트_2] 실질적인 학습계획 다이어트 노하우 / 1등급 학생들은 이미 알고 있는 사실? ‘학’ 보다 ‘습’', '한금연TV', 'YOUTUBE',
      'https://www.youtube.com/watch?v=kWogfj0lAtk', 'kWogfj0lAtk', '공부법 영상 강의예요. 한금연TV 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 212, NULL, NOW() - INTERVAL 48 DAY),
 (91, 10, '4학년 사회.2단원.[5~6차시]우리 지역의 문화유산 소개 자료 만들어 보기(사67~71p)', '우인숙', 'YOUTUBE',
      'https://www.youtube.com/watch?v=ShpYWCQS7Pw', 'ShpYWCQS7Pw', '초등 4학년 사회 영상 강의예요. 우인숙 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 249, NULL, NOW() - INTERVAL 59 DAY),
 (92, 10, '우리지역 문화유산 소개자료 만들기(4학년 사회)', '임예은', 'YOUTUBE',
      'https://www.youtube.com/watch?v=OD6bkILiXxo', 'OD6bkILiXxo', '초등 4학년 사회 영상 강의예요. 임예은 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 286, NULL, NOW() - INTERVAL 70 DAY),
 (93, 10, '[나대유쌤]초등4학년 1학기 사회 2단원 (11~12차시 83쪽~86쪽) 우리지역의 역사적 인물 소개하는 자료 만들기 4가지 비법 공개 (원격수업영상)', '나대유쌤', 'YOUTUBE',
      'https://www.youtube.com/watch?v=4z46y9TcjWQ', '4z46y9TcjWQ', '초등 4학년 사회 영상 강의예요. 나대유쌤 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 63, NULL, NOW() - INTERVAL 81 DAY),
 (94, 11, '[영어에 반하다] 저 감기 걸렸어요 I 영어에 반하다 @초등6', 'EBS ENGLISH', 'YOUTUBE',
      'https://www.youtube.com/watch?v=MKhv_SaGvYA', 'MKhv_SaGvYA', '초등 6학년 영어 영상 강의예요. EBS ENGLISH 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 100, NULL, NOW() - INTERVAL 12 DAY),
 (95, 11, '대교 초등 6학년 Lesson1 18~21쪽 수업 동영상입니다.', '쉽!달!초!쉽고 달콤한 초등생활', 'YOUTUBE',
      'https://www.youtube.com/watch?v=t_6opWJado0', 't_6opWJado0', '초등 6학년 영어 영상 강의예요. 쉽!달!초!쉽고 달콤한 초등생활 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 137, NULL, NOW() - INTERVAL 23 DAY),
 (96, 11, '한 시간에 끝내는 초등 6학년 영어(핵심표현 정리)', '홀리데이 Holiday', 'YOUTUBE',
      'https://www.youtube.com/watch?v=phYy0l2QsL0', 'phYy0l2QsL0', '초등 6학년 영어 영상 강의예요. 홀리데이 Holiday 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 174, NULL, NOW() - INTERVAL 34 DAY),
 (97, 12, '화학반응의 규칙과 에너지변화 (통합본)｜중3과학｜1단원｜', '사이언스트롱', 'YOUTUBE',
      'https://www.youtube.com/watch?v=xGtjwbWkY7A', 'xGtjwbWkY7A', '중3 과학 화학 반응의 규칙 영상 강의예요. 사이언스트롱 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 211, NULL, NOW() - INTERVAL 45 DAY),
 (98, 12, '[중3과학]Ⅰ.화학 반응의 규칙과 에너지 변화 (과학교사K 통합본)', '과학교사K', 'YOUTUBE',
      'https://www.youtube.com/watch?v=mUapW54ODMc', 'mUapW54ODMc', '중3 과학 화학 반응의 규칙 영상 강의예요. 과학교사K 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 248, NULL, NOW() - INTERVAL 56 DAY),
 (99, 12, '질량 보존 법칙, 시험에 이렇게 나옵니다', '과학친구 재준쌤', 'YOUTUBE',
      'https://www.youtube.com/watch?v=2Z2xLZmtSTU', '2Z2xLZmtSTU', '중3 과학 화학 반응의 규칙 영상 강의예요. 과학친구 재준쌤 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 285, NULL, NOW() - INTERVAL 67 DAY),
 (100, 12, '[중3 과학] 질량 보존 법칙 l 앙금 생성 반응, 기체 발생 반응, 연소 반응', '과학강의맛집', 'YOUTUBE',
      'https://www.youtube.com/watch?v=ZxNW6lq4eXo', 'ZxNW6lq4eXo', '중3 과학 화학 반응의 규칙 영상 강의예요. 과학강의맛집 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 62, NULL, NOW() - INTERVAL 78 DAY),
 (101, 13, '[미적분] 3-1. 지수/로그의 극한과 자연상수 e', '남다른 이해', 'YOUTUBE',
      'https://www.youtube.com/watch?v=Z5WBklzQuBI', 'Z5WBklzQuBI', '고3 미적분 영상 강의예요. 남다른 이해 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'ADVANCED', 'N', 'N', 99, NULL, NOW() - INTERVAL 9 DAY),
 (102, 13, '[고3][미적분][개념][12][분수함수미분법]', '송도 IT센터 M동 3층 수학,날다 (도움에듀)', 'YOUTUBE',
      'https://www.youtube.com/watch?v=kj8DiLCxnDg', 'kj8DiLCxnDg', '고3 미적분 영상 강의예요. 송도 IT센터 M동 3층 수학,날다 (도움에듀) 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'ADVANCED', 'N', 'N', 136, NULL, NOW() - INTERVAL 20 DAY),
 (103, 13, '7. Steve - Calculus in Korean (미적분 강의): Limit 극한값 개념 설명', 'Edu4Equ', 'YOUTUBE',
      'https://www.youtube.com/watch?v=wf7cFpL9KyE', 'wf7cFpL9KyE', '고3 미적분 영상 강의예요. Edu4Equ 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'ADVANCED', 'N', 'N', 173, NULL, NOW() - INTERVAL 31 DAY),
 (104, 14, '국어 비문학 논리로 초간단 영어지문 주제 찾기', '메가스터디 최인호 국어 논술', 'YOUTUBE',
      'https://www.youtube.com/watch?v=z7UnQFCHuas', 'z7UnQFCHuas', '고1 영어 독해 영상 강의예요. 메가스터디 최인호 국어 논술 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 210, NULL, NOW() - INTERVAL 42 DAY),
 (105, 14, '고등학교 영어 부교재 같이 공부해요 ^^ 올림포스 독해의기본1 4강 (1) 수능', '영어학원 인 유튜브', 'YOUTUBE',
      'https://www.youtube.com/watch?v=_NVxMXOczW0', '_NVxMXOczW0', '고1 영어 독해 영상 강의예요. 영어학원 인 유튜브 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'NORMAL', 'N', 'N', 247, NULL, NOW() - INTERVAL 53 DAY),
 (106, 15, '독학러 90%가 모르는 악보 읽는 법 l 입문자 10분 완전 정복', '도쿄피아노', 'YOUTUBE',
      'https://www.youtube.com/watch?v=r_fCSOtqDTM', 'r_fCSOtqDTM', '음악 기초 영상 강의예요. 도쿄피아노 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 284, NULL, NOW() - INTERVAL 64 DAY),
 (107, 15, '[15개정] 리코더 노래 악보 (리코더 시작하는 학생 연습곡)', '리코더쌤', 'YOUTUBE',
      'https://www.youtube.com/watch?v=uX4Q3OzxSx0', 'uX4Q3OzxSx0', '음악 기초 영상 강의예요. 리코더쌤 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 61, NULL, NOW() - INTERVAL 75 DAY),
 (108, 15, '[리코더 악보]학교가는길', 'Recorder K _리코더K', 'YOUTUBE',
      'https://www.youtube.com/watch?v=DTyTEcDvptU', 'DTyTEcDvptU', '음악 기초 영상 강의예요. Recorder K _리코더K 채널의 영상을 사이트 안에서 바로 볼 수 있어요.', 'BASIC', 'N', 'N', 98, NULL, NOW() - INTERVAL 6 DAY);

-- =====================================================================
-- 5. 태그 · 강의 태그
-- =====================================================================
INSERT INTO tag (tag_id, tag_name) VALUES
 (1, '개념'), (2, '기초'), (3, '내신'), (4, '시험대비'), (5, '실험'), (6, '노래'),
 (7, '문법'), (8, '코딩'), (9, '독해'), (10, '역사'), (11, '공부법'), (12, '맞춤법');

INSERT INTO lecture_tag (lec_id, tag_id) VALUES
 (1, 1), (1, 2), (2, 6), (2, 2), (3, 5), (4, 12), (4, 7), (5, 7), (5, 3), (6, 1),
 (6, 3), (7, 3), (7, 9), (8, 10), (9, 8), (9, 2), (10, 11), (11, 10), (12, 7), (13, 5),
 (13, 1), (14, 4), (14, 1), (15, 9), (15, 4), (16, 2), (17, 8), (18, 1), (20, 10), (20, 4),
 (21, 1), (21, 2), (22, 1), (23, 7), (23, 2), (24, 1), (24, 3), (25, 3), (25, 9), (26, 10),
 (26, 4), (27, 8), (27, 2), (28, 5), (28, 3),
 (29, 1), (29, 2), (30, 1), (30, 2), (31, 1), (31, 2), (32, 1), (32, 3), (33, 12), (33, 2),
 (34, 12), (35, 12), (35, 6), (36, 7), (36, 2), (37, 7), (37, 3), (38, 1), (38, 3), (39, 1),
 (40, 1), (40, 2), (41, 1), (41, 3), (42, 3), (42, 9), (43, 3), (43, 9), (44, 10), (44, 4),
 (45, 10), (45, 4), (46, 8), (46, 2), (47, 8), (47, 2), (48, 8), (48, 2), (49, 11), (50, 11),
 (51, 10), (52, 10), (52, 1), (53, 10), (54, 7), (54, 2), (55, 1), (55, 5), (56, 1), (56, 5),
 (57, 1), (57, 3), (58, 1), (58, 4), (59, 1), (60, 1), (61, 9), (61, 4), (62, 9), (63, 2),
 (64, 2),
 (65, 1), (65, 2), (66, 1), (66, 2), (67, 1), (67, 2), (68, 1), (69, 1), (70, 1), (71, 12),
 (72, 12), (73, 12), (74, 12), (75, 7), (75, 2), (76, 7), (76, 2), (77, 1), (77, 3), (78, 1),
 (78, 3), (79, 1), (79, 3), (80, 3), (80, 9), (81, 3), (81, 9), (82, 10), (82, 4), (83, 10),
 (83, 4), (84, 10), (84, 4), (85, 8), (85, 2), (86, 8), (86, 2), (87, 8), (87, 2), (88, 11),
 (89, 11), (90, 11), (91, 10), (92, 10), (93, 10), (94, 2), (95, 2), (96, 2), (97, 1), (97, 5),
 (98, 1), (98, 5), (99, 1), (99, 5), (100, 1), (100, 5), (101, 1), (101, 4), (102, 1), (102, 4),
 (103, 1), (103, 4), (104, 9), (104, 4), (105, 9), (105, 4), (106, 2), (107, 2), (108, 2);

-- =====================================================================
-- 6. 찜 (강의 하나는 폴더 하나에만)
-- =====================================================================
INSERT INTO favorite (member_id, lec_id, folder_id, reg_date) VALUES
 ('minji2026', 5,  2, NOW() - INTERVAL 4 DAY),
 ('minji2026', 10, 2, NOW() - INTERVAL 1 DAY),
 ('minji2026', 6,  3, NOW() - INTERVAL 10 DAY),
 ('minji2026', 13, 4, NOW() - INTERVAL 7 DAY),
 ('minji2026', 1,  3, NOW() - INTERVAL 2 DAY),
 ('jiho01',    1,  5, NOW() - INTERVAL 20 DAY),
 ('jiho01',    2,  5, NOW() - INTERVAL 2 DAY),
 ('jiho01',    4,  5, NOW() - INTERVAL 6 DAY),
 ('seoyeon',   7,  7, NOW() - INTERVAL 12 DAY),
 ('seoyeon',   15, 6, NOW() - INTERVAL 9 DAY),
 ('seoyeon',   14, 6, NOW() - INTERVAL 3 DAY),
 ('parent01',  10, 8, NOW() - INTERVAL 1 DAY),
 ('parent01',  9,  8, NOW() - INTERVAL 5 DAY);

-- =====================================================================
-- 7. 리뷰 · 도움돼요 (1인 1강의 1리뷰)
-- =====================================================================
INSERT INTO review (review_id, lec_id, member_id, rating, content, reg_date) VALUES
 (1,  1,  'jiho01',    5, '그림으로 설명해 줘서 분수가 이해됐어요!',          NOW() - INTERVAL 19 DAY),
 (2,  1,  'minji2026', 4, '동생이랑 같이 봤는데 설명이 쉬워요.',              NOW() - INTERVAL 15 DAY),
 (3,  1,  'parent01',  5, '아이 숙제 도와줄 때 많이 참고했어요.',             NOW() - INTERVAL 10 DAY),
 (4,  2,  'jiho01',    5, '노래가 계속 생각나서 저절로 외워져요.',            NOW() - INTERVAL 2 DAY),
 (5,  5,  'minji2026', 5, '부정문이랑 의문문 정리가 깔끔해요.',               NOW() - INTERVAL 4 DAY),
 (6,  5,  'seoyeon',   4, '중학교 문법 복습용으로 좋아요.',                   NOW() - INTERVAL 3 DAY),
 (7,  6,  'minji2026', 4, '기울기 개념이 확실해졌어요.',                      NOW() - INTERVAL 9 DAY),
 (8,  7,  'seoyeon',   5, '시험 전에 한 번 보기 딱 좋아요.',                  NOW() - INTERVAL 11 DAY),
 (9,  10, 'parent01',  5, '아이와 같이 계획표를 만들어 봤어요.',              NOW() - INTERVAL 1 DAY),
 (10, 10, 'minji2026', 4, '계획 세우는 팁이 실용적이에요.',                   NOW() - INTERVAL 1 DAY),
 (11, 14, 'seoyeon',   3, '조금 어려웠지만 개념 정리에 도움이 됐어요.',       NOW() - INTERVAL 3 DAY),
 (12, 4,  'jiho01',    4, '되/돼가 이제 안 헷갈려요.',                        NOW() - INTERVAL 6 DAY);

INSERT INTO review_like (review_id, member_id) VALUES
 (1, 'minji2026'), (1, 'parent01'), (1, 'seoyeon'), (2, 'jiho01'),
 (3, 'jiho01'), (5, 'seoyeon'), (8, 'minji2026'), (9, 'minji2026');

-- =====================================================================
-- 8. 강의 추천 (대기 3 · 승인 1 · 반려 1)
--    1번 승인 -> 18번 강의로 등록됨, 자막 있음 체크 -> lecture_access 10번
-- =====================================================================
INSERT INTO suggestion (sug_id, member_id, cat_id, title, sug_url, difficulty, tags, reason,
                        sug_status, reject_reason, lec_id, proc_date, caption_yn, sign_yn, audio_desc_yn, reg_date) VALUES
 (1, 'jiho01',    2, '태양계 행성 이야기', 'https://primary.ebs.co.kr/dummy/solar-system', 'BASIC', '개념',
     '행성 크기를 공으로 비교해 줘서 재미있었어요.', 'APPROVED', NULL, 18, NOW() - INTERVAL 7 DAY, 'Y', 'N', 'N', NOW() - INTERVAL 9 DAY),
 (2, 'minji2026', 5, '연립방정식 문장제 풀이', 'https://mid.ebs.co.kr/dummy/simultaneous', 'NORMAL', '내신,문장제',
     '문장제를 식으로 바꾸는 방법을 단계별로 알려 줘요.', 'WAIT', NULL, NULL, NULL, 'N', 'N', 'N', NOW() - INTERVAL 2 DAY),
 (3, 'seoyeon',   6, '고전시가 쉽게 읽기', 'https://www.ebsi.co.kr/dummy/classic-poem', 'NORMAL', '내신',
     '어려운 옛말을 현대어로 풀어 줘서 이해가 잘 돼요.', 'WAIT', NULL, NULL, NULL, 'Y', 'N', 'N', NOW() - INTERVAL 1 DAY),
 (4, 'minji2026', 4, '영어 단어 외우는 게임', 'https://modo.example/dummy/word-game', 'BASIC', NULL,
     '게임처럼 단어를 외울 수 있어요.', 'REJECTED', '광고가 많아 학습용으로 알맞지 않아요.', NULL, NOW() - INTERVAL 5 DAY, 'N', 'N', 'N', NOW() - INTERVAL 8 DAY),
 (5, 'parent01',  9, '초등 독서 습관 기르기', 'https://modo.example/dummy/reading-habit', 'BASIC', '독해,공부법',
     '아이와 함께 보기 좋은 독서 지도 강의예요.', 'WAIT', NULL, NULL, NULL, 'N', 'N', 'N', NOW());

-- =====================================================================
-- 9. 링크 오류 신고 (처리 완료 2 · 대기 2)
--    1번 처리 결과 HIDDEN -> 19번 강의 숨김
-- =====================================================================
INSERT INTO report (report_id, lec_id, member_id, reason_type, content, report_status, result, proc_date, reg_date) VALUES
 (1, 19, 'minji2026', 'DELETED',        '영상이 삭제되었다고 나와요.',        'DONE', 'HIDDEN',     NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 4 DAY),
 (2, 6,  'seoyeon',   'WRONG_CATEGORY', '중2보다 중1 내용에 가까운 것 같아요.', 'DONE', 'NO_PROBLEM', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 6 DAY),
 (3, 11, 'jiho01',    'PRIVATE',        '비공개 영상이라고 떠요.',            'WAIT', NULL,         NULL,                   NOW() - INTERVAL 1 DAY),
 (4, 14, 'seoyeon',   'ETC',            '강의 소개와 실제 내용이 조금 달라요.', 'WAIT', NULL,         NULL,                   NOW());

-- =====================================================================
-- 10. Q&A (답변 완료 3 · 답변 대기 2, 답변은 관리자만)
-- =====================================================================
INSERT INTO question (q_id, member_id, cat_id, lec_id, q_type, title, content, view_count, q_status, reg_date) VALUES
 (1, 'jiho01',    1,    1,    'STUDY', '분모가 다른 분수는 어떻게 더하나요?',
     '강의에서는 분모가 같은 분수만 나왔는데, 분모가 다르면 어떻게 계산하는지 궁금해요.', 12, 'ANSWERED', NOW() - INTERVAL 10 DAY),
 (2, 'minji2026', 5,    6,    'STUDY', '기울기가 음수면 그래프가 어떻게 되나요?',
     '기울기가 -2인 일차함수 그래프는 어느 방향으로 그려야 하나요?', 8, 'ANSWERED', NOW() - INTERVAL 6 DAY),
 (3, 'parent01',  NULL, NULL, 'SITE',  '찜한 강의 폴더는 몇 개까지 만들 수 있나요?',
     '아이 학년별로 폴더를 나누고 싶은데 개수 제한이 있는지 알려 주세요.', 5, 'ANSWERED', NOW() - INTERVAL 3 DAY),
 (4, 'seoyeon',   6,    7,    'STUDY', '반어와 역설의 차이가 궁금해요',
     '현대시 감상법 강의에서 반어와 역설이 나왔는데 둘이 어떻게 다른가요?', 3, 'WAIT', NOW() - INTERVAL 1 DAY),
 (5, 'minji2026', NULL, NULL, 'SITE',  '자막이 있는 강의만 모아 볼 수 있나요?',
     '영어 자막이 있는 강의만 골라서 보고 싶어요.', 2, 'WAIT', NOW());

INSERT INTO answer (a_id, q_id, member_id, content, reg_date) VALUES
 (1, 1, 'admin', '분모를 같게 만드는 통분을 먼저 해요. 예를 들어 1/2 + 1/3 은 3/6 + 2/6 = 5/6 이에요.', NOW() - INTERVAL 9 DAY),
 (2, 2, 'admin', '기울기가 음수면 오른쪽으로 갈수록 내려가는 그래프가 돼요. -2 라면 오른쪽으로 1칸 갈 때 아래로 2칸 내려가요.', NOW() - INTERVAL 5 DAY),
 (3, 3, 'admin', '기본 폴더를 포함해 20개까지 만들 수 있어요. 마이페이지 > 찜한 강의에서 "+ 폴더 추가"를 눌러 보세요.', NOW() - INTERVAL 2 DAY);

-- =====================================================================
-- 11. 공지사항 (공지 3 · 이벤트 1 · 안내 1)
-- =====================================================================
INSERT INTO notice (notice_id, writer, n_type, title, content, pin_yn, banner_yn, view_count, reg_date) VALUES
 (1, 'admin', 'NOTICE', '모두의 강의실 서비스를 시작합니다',
     '흩어진 무료 강의를 학년·과목별로 한곳에 모았어요. 좋은 강의를 알고 있다면 강의 추천함으로 알려 주세요.', 'Y', 'Y', 150, NOW() - INTERVAL 30 DAY),
 (2, 'admin', 'NOTICE', '강의 링크가 열리지 않으면 신고해 주세요',
     '강의 상세 화면의 "링크 오류 신고" 버튼으로 알려 주시면 확인 후 고치거나 숨김 처리합니다.', 'Y', 'N', 80, NOW() - INTERVAL 20 DAY),
 (3, 'admin', 'EVENT',  '12월 강의 추천 이벤트',
     '12월 한 달 동안 강의를 추천해 승인되면 추천한 강의에 이름이 함께 표시됩니다.', 'N', 'Y', 64, NOW() - INTERVAL 5 DAY),
 (4, 'admin', 'INFO',   '접근성 설정 사용 방법 안내',
     '마이페이지 > 접근성 설정에서 글자 크기·고대비·움직임 끄기·자막 자동 켜기를 바꿀 수 있어요.', 'N', 'N', 40, NOW() - INTERVAL 10 DAY),
 (5, 'admin', 'NOTICE', '개인정보처리방침 변경 안내',
     '12월 1일부터 변경된 개인정보처리방침이 적용됩니다.', 'N', 'N', 12, NOW() - INTERVAL 1 DAY);

-- =====================================================================
-- 12. 접근성 설정 (설정을 저장한 회원만, 나머지는 기본값으로 동작)
-- =====================================================================
INSERT INTO a11y_setting (member_id, font_size, contrast_yn, tts_yn, tts_rate, stop_motion_yn, caption_auto_yn, caption_lang) VALUES
 ('minji2026', 'LARGE',  'N', 'Y', 1.0, 'N', 'Y', 'ko'),
 ('seoyeon',   'NORMAL', 'N', 'N', 1.0, 'N', 'Y', 'en'),
 ('parent01',  'XLARGE', 'Y', 'Y', 0.8, 'Y', 'N', 'ko');

-- =====================================================================
-- 13. KWCAG 2.2 점검 항목 33개 (4원칙 · 인식 9 · 운용 15 · 이해 7 · 견고성 2)
-- =====================================================================
INSERT INTO a11y_guide (item_code, principle, item_name, apply_method) VALUES
-- ---------- 1. 인식의 용이성 (9) ----------
('5.1.1', '인식의 용이성', '적절한 대체 텍스트 제공',
 '로고·강의 썸네일·마스코트 이미지 등 모든 img에 alt를 넣는다. 강의 썸네일은 "강의명 썸네일", 꾸밈용 아이콘은 alt="" 로 스크린리더가 건너뛰게 한다.'),
('5.2.1', '인식의 용이성', '자막 제공',
 '강의마다 자막·수어·음성해설 정보(lecture_access)를 관리자가 확인해 뱃지로 표시한다. 자막 있는 강의만 모은 "자막·수어 강의" 메뉴와 자막 자동 켜기 설정을 둔다.'),
('5.3.1', '인식의 용이성', '표의 구성',
 '관리자 목록·점검 기록 같은 데이터 표에 caption, th(scope="col"/"row")를 쓴다. 레이아웃용으로 table을 쓰지 않는다.'),
('5.3.2', '인식의 용이성', '콘텐츠의 선형구조',
 '헤더 → 본문(main) → 푸터 순서로 마크업하고, CSS로 위치를 바꿔도 읽는 순서가 화면 순서와 같게 한다. 제목은 h1 → h2 → h3 차례로 쓴다.'),
('5.3.3', '인식의 용이성', '명확한 지시사항 제공',
 '"오른쪽 초록 버튼을 누르세요"처럼 모양·위치·색으로만 안내하지 않고 "강의 찜하기 버튼"처럼 이름으로 안내한다.'),
('5.4.1', '인식의 용이성', '색에 무관한 콘텐츠 인식',
 '인기·NEW·자막 뱃지, 별점, 오류 메시지를 색만으로 구분하지 않고 글자(인기, NEW, 자막)와 아이콘을 함께 쓴다.'),
('5.4.2', '인식의 용이성', '자동 재생 금지',
 '강의 영상은 자동 재생하지 않고 사용자가 재생 버튼을 눌러야 시작한다. 소리가 나는 콘텐츠는 처음부터 재생하지 않는다.'),
('5.4.3', '인식의 용이성', '텍스트 콘텐츠의 명도 대비',
 '본문 글자와 배경의 명도 대비를 4.5:1 이상으로 맞추고(큰 글자 3:1), 헤더에 고대비 모드 버튼을 둔다. 회원은 접근성 설정(a11y_setting)에 저장된다.'),
('5.4.4', '인식의 용이성', '콘텐츠 간의 구분',
 '강의 카드·메뉴·본문 영역을 테두리, 간격, 배경색으로 구분해 이웃한 콘텐츠가 섞여 보이지 않게 한다.'),

-- ---------- 2. 운용의 용이성 (15) ----------
('6.1.1', '운용의 용이성', '키보드 사용 보장',
 '전체 메뉴(☰), 학년 펼침 메뉴, 찜 하트, 리뷰 작성, 퀴즈 선택 등 모든 기능을 마우스 없이 Tab·Enter·Space·Esc 로 쓸 수 있게 한다.'),
('6.1.2', '운용의 용이성', '초점 이동과 표시',
 'Tab 순서가 화면 순서와 같게 하고, 초점 테두리(outline)를 지우지 않는다. 메뉴를 닫으면 초점을 메뉴 버튼으로 되돌린다.'),
('6.1.3', '운용의 용이성', '조작 가능',
 '버튼·링크·체크박스의 누르는 영역을 충분히 크게(대략 가로·세로 24px 이상) 만들고 서로 붙여 놓지 않는다.'),
('6.1.4', '운용의 용이성', '문자 단축키',
 '한 글자만 눌러 실행되는 단축키를 만들지 않는다. 만들 경우 끄거나 바꿀 수 있게 한다.'),
('6.2.1', '운용의 용이성', '응답시간 조절',
 '로그인 세션이 끝나기 전에 알리고 연장할 수 있게 한다. 퀴즈 제한 시간은 기본 없음(NULL)으로 두고, 둘 때는 미리 알린다.'),
('6.2.2', '운용의 용이성', '정지 기능 제공',
 '메인 배너·강의 슬라이드처럼 자동으로 넘어가는 콘텐츠에 정지·이전·다음 버튼을 두고, 접근성 설정의 움직임 끄기를 켜면 자동 넘김을 멈춘다.'),
('6.3.1', '운용의 용이성', '깜빡임과 번쩍임 사용 제한',
 '초당 3~50회 깜빡이거나 번쩍이는 효과를 쓰지 않는다. 레벨업·정답 효과도 부드러운 애니메이션으로 만든다.'),
('6.4.1', '운용의 용이성', '반복 영역 건너뛰기',
 '페이지 맨 앞에 "본문 바로가기" 링크를 두어 헤더·메뉴를 건너뛰고 main 으로 바로 이동하게 한다.'),
('6.4.2', '운용의 용이성', '제목 제공',
 '모든 화면의 title을 "화면 이름 | 모두의 강의실"로 만들고(header.jspf pageTitle), 영역마다 h2 제목을 단다.'),
('6.4.3', '운용의 용이성', '적절한 링크 텍스트',
 '"더보기", "클릭" 대신 "초등학교 강의 더보기"처럼 링크만 읽어도 목적지를 알 수 있게 쓴다. 새 창으로 열리는 강의 원본 링크는 "새 창"을 알린다.'),
('6.4.4', '운용의 용이성', '고정된 참조 위치 정보',
 'PDF·전자책처럼 쪽 번호가 있는 자료를 올릴 때 원본과 같은 쪽 번호를 표시한다. 모두의 강의실은 PDF 자료가 없으면 해당 없음으로 기록한다.'),
('6.5.1', '운용의 용이성', '단일 포인터 입력 지원',
 '두 손가락 확대, 끌기(드래그) 같은 동작이 필요한 기능을 만들지 않고, 만들 경우 버튼 한 번으로도 할 수 있게 한다.'),
('6.5.2', '운용의 용이성', '포인터 입력 취소',
 '버튼은 누르는 순간이 아니라 손가락·마우스를 뗄 때(click) 실행되게 해서, 잘못 눌렀을 때 밖으로 빼면 취소되게 한다.'),
('6.5.3', '운용의 용이성', '레이블과 네임',
 '화면에 보이는 버튼 글자와 스크린리더가 읽는 이름(aria-label)을 같게 한다. 예 : 보이는 글자 "찜하기" = 이름 "찜하기".'),
('6.5.4', '운용의 용이성', '동작기반 작동',
 '기기를 흔들거나 기울여야 실행되는 기능을 만들지 않는다.'),

-- ---------- 3. 이해의 용이성 (7) ----------
('7.1.1', '이해의 용이성', '기본 언어 표시',
 '모든 화면의 html 태그에 lang="ko" 를 넣는다. 영어 자막 이름처럼 다른 언어가 섞인 부분은 lang="en" 으로 표시한다.'),
('7.2.1', '이해의 용이성', '사용자 요구에 따른 실행',
 '학교급·학년 select를 바꾸는 것만으로 화면이 이동하지 않고 검색 버튼을 눌러야 이동하게 한다. 새 창은 미리 알린 뒤 연다.'),
('7.2.2', '이해의 용이성', '찾기 쉬운 도움 정보',
 'Q&A, 공지사항, 접근성 안내 링크를 모든 화면의 같은 위치(상단 바·푸터)에 둔다.'),
('7.3.1', '이해의 용이성', '오류 정정',
 '회원가입·리뷰·강의 추천에서 입력이 잘못되면 무엇이 틀렸는지 글로 알리고, 입력한 값을 지우지 않고 그대로 돌려준다.'),
('7.3.2', '이해의 용이성', '레이블 제공',
 '모든 입력칸에 label for 를 연결하고, 필수 입력은 글자로 "(필수)"를 표시한다. 검색창처럼 label이 안 보이는 곳은 숨김 label을 둔다.'),
('7.3.3', '이해의 용이성', '접근 가능한 인증',
 '로그인에 그림 퍼즐·글자 입력 보안문자(CAPTCHA)를 쓰지 않고, 비밀번호 붙여넣기와 브라우저 자동 완성을 막지 않는다.'),
('7.3.4', '이해의 용이성', '반복 입력 정보',
 '같은 과정에서 이미 입력한 정보(학교급·학년 등)를 다시 묻지 않는다. 로그인하면 맞춤형 강의검색의 학교급·학년이 자동으로 선택된다.'),

-- ---------- 4. 견고성 (2) ----------
('8.1.1', '견고성', '마크업 오류 방지',
 '태그 열고 닫기, 중복 id, 속성 중복이 없도록 W3C 검사기로 주요 화면을 확인한다.'),
('8.2.1', '견고성', '웹 애플리케이션 접근성 준수',
 '탭·펼침 메뉴·알림처럼 스크립트로 바뀌는 부분에 role, aria-expanded, aria-selected, aria-live 를 넣어 스크린리더가 상태 변화를 읽게 한다.');

-- 점검 기록 (화면 ID 는 화면 설계서 기준)
INSERT INTO a11y_check (item_code, page_id, check_result, tool_name, memo, check_user, check_day) VALUES
 ('5.1.1', 'UI-01', 'PASS', 'NVDA',        '로고·과목 아이콘 대체 텍스트 확인',                       'admin', CURDATE() - INTERVAL 7 DAY),
 ('5.4.3', 'UI-01', 'PASS', 'Lighthouse',  '본문 글자 명도 대비 4.5:1 이상',                          'admin', CURDATE() - INTERVAL 7 DAY),
 ('6.1.1', 'UI-04', 'PASS', '키보드',      '찜 폴더 선택 창을 Tab·Esc 로만 사용 가능',                'admin', CURDATE() - INTERVAL 3 DAY),
 ('6.1.2', 'UI-04', 'FAIL', '키보드',      '선택 창을 닫은 뒤 초점이 사라짐 -> 찜 버튼으로 돌아가게 수정함', 'admin', CURDATE() - INTERVAL 3 DAY),
 ('5.4.1', 'UI-03', 'PASS', '눈으로 확인', '인기·NEW 뱃지에 글자를 함께 표시',                        'admin', CURDATE() - INTERVAL 2 DAY),
 ('5.2.1', 'UI-04', 'NA',   '눈으로 확인', '자막 정보가 없는 강의라 해당 없음',                       'admin', CURDATE() - INTERVAL 1 DAY);

-- =====================================================================
-- 14. 자막 · 수어 · 음성해설 (관리자가 확인한 것 = verify_yn 'Y' 만 뱃지 표시)
-- =====================================================================
INSERT INTO lecture_access (acc_id, lec_id, acc_type, lang_code, caption_kind, verify_yn, verify_user, verify_date) VALUES
 (1,  1,  'CAPTION',    'ko',  'HUMAN', 'Y', 'admin', NOW() - INTERVAL 30 DAY),
 (2,  1,  'SIGN',       'ksl', NULL,    'Y', 'admin', NOW() - INTERVAL 30 DAY),
 (3,  5,  'CAPTION',    'ko',  'AUTO',  'Y', 'admin', NOW() - INTERVAL 4 DAY),
 (4,  5,  'CAPTION',    'en',  'HUMAN', 'Y', 'admin', NOW() - INTERVAL 4 DAY),
 (5,  7,  'CAPTION',    'ko',  'HUMAN', 'Y', 'admin', NOW() - INTERVAL 20 DAY),
 (6,  7,  'AUDIO_DESC', 'ko',  NULL,    'Y', 'admin', NOW() - INTERVAL 20 DAY),
 (7,  10, 'CAPTION',    'ko',  'HUMAN', 'Y', 'admin', NOW() - INTERVAL 1 DAY),
 (8,  10, 'CAPTION',    'vi',  'AUTO',  'Y', 'admin', NOW() - INTERVAL 1 DAY),
 (9,  12, 'CAPTION',    'en',  'AUTO',  'N', NULL,    NULL),
 (10, 18, 'CAPTION',    'ko',  'HUMAN', 'Y', 'admin', NOW() - INTERVAL 7 DAY),
 (11, 3,  'SIGN',       'ksl', NULL,    'N', NULL,    NULL);
