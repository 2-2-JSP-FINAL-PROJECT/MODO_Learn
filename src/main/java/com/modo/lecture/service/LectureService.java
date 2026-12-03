package com.modo.lecture.service;

import java.sql.Connection;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.List;
import java.util.Map;

import com.modo.access.dto.AccessType;
import com.modo.category.dao.CategoryDAO;
import com.modo.common.enums.Difficulty;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.SourceType;
import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.common.util.DBUtil;
import com.modo.common.util.YoutubeUtil;
import com.modo.lecture.dao.LectureDAO;
import com.modo.lecture.dto.LectureDTO;
import com.modo.lecture.dto.SearchScope;

// 현호작성
// CUD = 관리자 , R = ALL
public class LectureService {

	public static final int PAGE_SIZE = 12;          // 한 페이지 강의 수 상수 선언


	private final LectureDAO lectureDAO = new LectureDAO();
	private final CategoryDAO categoryDAO = new CategoryDAO();


	// Lecture List
	public List<LectureDTO> getList(SchoolLevel level, Integer grade, String subject,
			String keyword, SearchScope scope, boolean ownOnly, List<AccessType> accessTypes,
			List<Difficulty> difficulties, List<SourceType> sources, String sort, int page) {

		grade   = cleanGrade(level, grade);   // 목록은 level NONE = 공통 강의라서 cleanLevel 안 함
		keyword = cleanKeyword(keyword);

		try (Connection conn = DBUtil.getConnection()) {
			return lectureDAO.findList(conn, level, grade, subject, keyword, scope, ownOnly, accessTypes,
					difficulties, sources, sort, offset(page), PAGE_SIZE);

		} catch (SQLException e) {
			throw new ModoException("강의 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Lecture All Count
	public int getCount(SchoolLevel level, Integer grade, String subject,
			String keyword, SearchScope scope, boolean ownOnly, List<AccessType> accessTypes,
			List<Difficulty> difficulties, List<SourceType> sources) {

		grade   = cleanGrade(level, grade);   // 목록은 level NONE = 공통 강의라서 cleanLevel 안 함
		keyword = cleanKeyword(keyword);

		try (Connection conn = DBUtil.getConnection()) {
			return lectureDAO.count(conn, level, grade, subject, keyword, scope, ownOnly, accessTypes, difficulties, sources);

		} catch (SQLException e) {
			throw new ModoException("강의 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Popular Lecture
	public List<LectureDTO> getPopular(int size) {

		try (Connection conn = DBUtil.getConnection()) {
			return lectureDAO.findList(conn, null, null, null, null, null, false, null, null, null, "popular", 0, size);

		} catch (SQLException e) {
			throw new ModoException("인기 강의 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Member 나 자신에 맞는 강의 찾기
	public List<LectureDTO> getForMember(SchoolLevel level, Integer grade, int size) {

		level = cleanLevel(level);
		grade = cleanGrade(level, grade);

		try (Connection conn = DBUtil.getConnection()) {
			return lectureDAO.findList(conn, level, grade, null, null, null, false, null, null, null, "popular", 0, size);

		} catch (SQLException e) {
			throw new ModoException("맞춤 강의 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Lecture Detail
	public LectureDTO getDetail(int lecId) {

		try (Connection conn = DBUtil.getConnection()) {

			// 숨김·삭제 강의는 0건 수정 -> 없는 강의로 처리
			if (lectureDAO.increaseViewCount(conn, lecId) == 0) {
				throw new ModoException("존재하지 않거나 볼 수 없는 강의입니다.");
			}
			return lectureDAO.findById(conn, lecId);

		} catch (SQLException e) {
			throw new ModoException("강의 조회 중 오류가 발생했습니다.", e);
		}
	}


	// LectureId 조회
	public LectureDTO getById(int lecId) {

		try (Connection conn = DBUtil.getConnection()) {
			LectureDTO dto = lectureDAO.findById(conn, lecId);

			if (dto == null) {
				throw new ModoException("존재하지 않는 강의입니다.");
			}
			return dto;

		} catch (SQLException e) {
			throw new ModoException("강의 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Admin Lecture List (숨김 보여짐)
	public List<LectureDTO> getAdminList(String keyword, int page) {

		try (Connection conn = DBUtil.getConnection()) {
			return lectureDAO.findAdminList(conn, cleanKeyword(keyword), offset(page), PAGE_SIZE);

		} catch (SQLException e) {
			throw new ModoException("강의 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Admin Lecture All Count
	public int getAdminCount(String keyword) {

		try (Connection conn = DBUtil.getConnection()) {
			return lectureDAO.countAdmin(conn, cleanKeyword(keyword));

		} catch (SQLException e) {
			throw new ModoException("강의 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 관리자 대시보드 : 학교급별 강의 수 (ELEM, MIDDLE, HIGH, COMMON)
	public Map<String, Integer> getLevelCounts() {

		try (Connection conn = DBUtil.getConnection()) {
			return lectureDAO.countByLevel(conn);

		} catch (SQLException e) {
			throw new ModoException("학교급별 강의 수 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Lecture Create
	public int add(LectureDTO dto) {
		prepare(dto);

		try (Connection conn = DBUtil.getConnection()) {

			checkCategory(conn, dto.getCatId());

			if (lectureDAO.existsUrl(conn, dto.getLecUrl(), 0)) {
				throw new ModoException("이미 등록된 강의 링크입니다.");
			}
			return lectureDAO.insert(conn, dto);

		} catch (SQLIntegrityConstraintViolationException e) {
			throw new ModoException("이미 등록된 강의 링크입니다.");
		} catch (SQLException e) {
			throw new ModoException("강의 등록 중 오류가 발생했습니다.", e);
		}
	}


	// Lecture Update
	public void modify(LectureDTO dto) {
		prepare(dto);

		try (Connection conn = DBUtil.getConnection()) {

			if (lectureDAO.findById(conn, dto.getLecId()) == null) {
				throw new ModoException("존재하지 않는 강의입니다.");
			}

			checkCategory(conn, dto.getCatId());

			// 자기 자신 빼고 같은 링크가 있으면 X
			if (lectureDAO.existsUrl(conn, dto.getLecUrl(), dto.getLecId())) {
				throw new ModoException("이미 등록된 강의 링크입니다.");
			}
			lectureDAO.update(conn, dto);

		} catch (SQLIntegrityConstraintViolationException e) {
			throw new ModoException("이미 등록된 강의 링크입니다.");
		} catch (SQLException e) {
			throw new ModoException("강의 수정 중 오류가 발생했습니다.", e);
		}
	}


	// Lecture 소프트 삭제
	public void remove(int lecId) {

		try (Connection conn = DBUtil.getConnection()) {

			if (lectureDAO.delete(conn, lecId) == 0) {
				throw new ModoException("이미 삭제되었거나 존재하지 않는 강의입니다.");
			}

		} catch (SQLException e) {
			throw new ModoException("강의 삭제 중 오류가 발생했습니다.", e);
		}
	}


	// Lecture 숨김 처리 Update
	public void changeHide(int lecId, YnType hideYn) {

		if (hideYn == null) {
			throw new ModoException("숨김 여부를 선택해주세요.");
		}

		try (Connection conn = DBUtil.getConnection()) {

			if (lectureDAO.updateHide(conn, lecId, hideYn) == 0) {
				throw new ModoException("존재하지 않는 강의입니다.");
			}

		} catch (SQLException e) {
			throw new ModoException("강의 숨김 처리 중 오류가 발생했습니다.", e);
		}
	}


	// 총 페이지 수 (강의가 없어도 1페이지)
	public static int getTotalPage(int count) {
		return Math.max(1, (count + PAGE_SIZE - 1) / PAGE_SIZE);
	}


	// 등록,수정 값 확인 + 기본값 채우기 
	private void prepare(LectureDTO dto) {
		String title  = dto.getTitle();
		String url    = dto.getLecUrl();

		if (dto.getCatId() <= 0) {
			throw new ModoException("분류를 선택해주세요.");
		}
		if (title == null || title.isBlank() || title.length() > 200) {
			throw new ModoException("강의명을 입력해주세요. (200자 이내)");
		}
		if (dto.getTeacher() != null && dto.getTeacher().length() > 50) {
			throw new ModoException("강사명은 50자 이내로 입력해주세요.");
		}
		if (dto.getSourceType() == null) {
			throw new ModoException("강의 출처를 선택해주세요.");
		}
		if (url == null || url.length() > 500 || !url.matches("https?://.+")) {
			throw new ModoException("강의 링크를 http:// 또는 https:// 로 시작하게 입력해주세요. (500자 이내)");
		}
		if (dto.getIntro() != null && dto.getIntro().length() > 4000) {
			throw new ModoException("강의 소개는 4000자 이내로 입력해주세요.");
		}

		// 난이도 선택 X -> default 기초
		if (dto.getDifficulty() == null) {
			dto.setDifficulty(Difficulty.BASIC);
		}

		// 자체제작 여부는 출처로 결정
		dto.setOwnYn(dto.getSourceType() == SourceType.OWN ? YnType.Y : YnType.N);

		// 유튜브 강의면 링크에서 영상 ID 꺼내기 (사이트 안 재생, 썸네일용)
		dto.setVideoId(null);
		if (dto.getSourceType() == SourceType.YOUTUBE) {
			String videoId = YoutubeUtil.findVideoId(url);
			if (videoId == null) {
				throw new ModoException("유튜브 영상 링크가 올바르지 않습니다.");
			}
			dto.setVideoId(videoId);
		}
	}

	// 분류가 있는지 확인 (삭제된 분류 X)
	private void checkCategory(Connection conn, int catId) throws SQLException {
		if (categoryDAO.findById(conn, catId) == null) {
			throw new ModoException("존재하지 않는 분류입니다.");
		}
	}

	// 검색용 학교급
	private SchoolLevel cleanLevel(SchoolLevel level) {
		return (level == SchoolLevel.NONE) ? null : level;
	}

	// 검색용 학년 (학교급이 없거나 범위 밖이면 전체로 / 0 = 그 학교급의 공통 강의)
	private Integer cleanGrade(SchoolLevel level, Integer grade) {
		if (level == null || level == SchoolLevel.NONE || grade == null) return null;
		if (grade == 0) return 0;
		return level.isValidGrade(grade) ? grade : null;
	}

	// 검색어 (최대 50자, 빈 값이면 null)
	private String cleanKeyword(String keyword) {
		if (keyword == null) return null;
		keyword = keyword.trim();
		while (keyword.startsWith("#")) keyword = keyword.substring(1).trim();

		if (keyword.isEmpty()) return null;
		return keyword.length() > 50 ? keyword.substring(0, 50) : keyword;
	}

	// 페이지 -> 건너뛸 개수 (1페이지 = 0)
	private int offset(int page) {
		return (Math.max(page, 1) - 1) * PAGE_SIZE;
	}
}