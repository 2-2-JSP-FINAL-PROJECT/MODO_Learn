package com.modo.lecture.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import com.modo.common.enums.Difficulty;
import com.modo.access.dto.AccessType;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.SourceType;
import com.modo.common.enums.YnType;
import com.modo.lecture.dto.LectureDTO;
import com.modo.lecture.dto.SearchScope;

// 현호작성
public class LectureDAO {

	// 태그로 찾기 (해제된 연결, 삭제된 태그 제외)
	private static final String TAG_EXISTS =
			"EXISTS (SELECT 1 FROM LECTURE_TAG LT JOIN TAG T ON T.TAG_ID = LT.TAG_ID"
			+ " WHERE LT.LEC_ID = LECTURE_SUMMARY.LEC_ID AND LT.DEL_YN = 'N' AND T.DEL_YN = 'N'"
			+ " AND T.TAG_NAME LIKE ?)";

	// 자막·수어 있는 강의만 (관리자가 확인한 것만, 삭제 제외)
	private static final String ACCESS_EXISTS =
			"EXISTS (SELECT 1 FROM LECTURE_ACCESS A WHERE A.LEC_ID = LECTURE_SUMMARY.LEC_ID"
			+ " AND A.ACC_TYPE = ? AND A.VERIFY_YN = 'Y' AND A.DEL_YN = 'N')";

	// Lecture List
	// accessTypes : 자막·수어 필터 (null 이거나 비어 있으면 전체 / 여러 개면 모두 있는 강의만)
	public List<LectureDTO> findList(Connection conn, SchoolLevel level, Integer grade, String subject,
			String keyword, SearchScope scope, boolean ownOnly, List<AccessType> accessTypes,
			List<Difficulty> difficulties, List<SourceType> sources, String sort, int offset, int size) throws SQLException {

		List<Object> params = new ArrayList<>();
		String sql = "SELECT * FROM LECTURE_SUMMARY"
				+ where(params, level, grade, subject, keyword, scope, ownOnly, accessTypes, difficulties, sources)
				+ orderBy(sort)
				+ " LIMIT ? OFFSET ?";
		params.add(size);
		params.add(offset);

		List<LectureDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			setParams(ps, params);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(lectureDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// Lecture All Count
	public int count(Connection conn, SchoolLevel level, Integer grade, String subject,
			String keyword, SearchScope scope, boolean ownOnly, List<AccessType> accessTypes,
			List<Difficulty> difficulties, List<SourceType> sources) throws SQLException {

		List<Object> params = new ArrayList<>();
		String sql = "SELECT COUNT(*) FROM LECTURE_SUMMARY"
				+ where(params, level, grade, subject, keyword, scope, ownOnly, accessTypes, difficulties, sources);

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			setParams(ps, params);
			try (ResultSet rs = ps.executeQuery()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// 관리자 Lecture All List (숨김도 보여짐)
	public List<LectureDTO> findAdminList(Connection conn, String keyword, int offset, int size) throws SQLException {

		String sql = "SELECT * FROM LECTURE_SUMMARY"
				+ (keyword == null ? "" : " WHERE TITLE LIKE ?")
				+ " ORDER BY LEC_ID DESC LIMIT ? OFFSET ?";
		List<LectureDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			int idx = 1;
			if (keyword != null) ps.setString(idx++, "%" + keyword + "%");
			ps.setInt(idx++, size);
			ps.setInt(idx, offset);

			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(lectureDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// 관리자 대시보드 : 학교급별 강의 수 (숨긴 강의 포함 / 학교급 없는 강의는 COMMON)
	// 강의가 없는 학교급도 0 으로 넣어서 ELEM, MIDDLE, HIGH, COMMON 순서로 돌려준다
	public Map<String, Integer> countByLevel(Connection conn) throws SQLException {

		String sql = "SELECT SCHOOL_LEVEL, COUNT(*) AS CNT FROM LECTURE_SUMMARY GROUP BY SCHOOL_LEVEL";
		Map<String, Integer> map = new LinkedHashMap<>();
		map.put(SchoolLevel.ELEM.name(), 0);
		map.put(SchoolLevel.MIDDLE.name(), 0);
		map.put(SchoolLevel.HIGH.name(), 0);
		map.put("COMMON", 0);

		try (PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {
			while (rs.next()) {
				String level = rs.getString("SCHOOL_LEVEL");
				String key = (level == null || SchoolLevel.NONE.name().equals(level)) ? "COMMON" : level;
				map.merge(key, rs.getInt("CNT"), Integer::sum);
			}
		}
		return map;
	}

	// 관리자 Lecture All Count
	public int countAdmin(Connection conn, String keyword) throws SQLException {

		String sql = "SELECT COUNT(*) FROM LECTURE_SUMMARY"
				+ (keyword == null ? "" : " WHERE TITLE LIKE ?");

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			if (keyword != null) ps.setString(1, "%" + keyword + "%");
			try (ResultSet rs = ps.executeQuery()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// LectureId 조회
	public LectureDTO findById(Connection conn, int lecId) throws SQLException {

		String sql = "SELECT * FROM LECTURE_SUMMARY WHERE LEC_ID = ?";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, lecId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return lectureDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// Lecture Link 중복확인
	public boolean existsUrl(Connection conn, String lecUrl, int exceptLecId) throws SQLException {

		String sql = "SELECT COUNT(*) FROM LECTURE WHERE LEC_URL = ? AND LEC_ID <> ?";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, lecUrl);
			ps.setInt(2, exceptLecId);
			try (ResultSet rs = ps.executeQuery()) {
				rs.next();
				return rs.getInt(1) > 0;
			}
		}
	}


	// ViewCount + 1
	public int increaseViewCount(Connection conn, int lecId) throws SQLException {

		String sql = "UPDATE LECTURE SET VIEW_COUNT = VIEW_COUNT + 1, MOD_DATE = MOD_DATE"
				+ " WHERE LEC_ID = ? AND DEL_YN = 'N' AND HIDE_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, lecId);
			return ps.executeUpdate();
		}
	}


	// 강의 등록 -> 새 강의 번호 반환 (태그·자료 등록에 사용)
	public int insert(Connection conn, LectureDTO dto) throws SQLException {

		String sql = "INSERT INTO LECTURE (CAT_ID, TITLE, TEACHER, SOURCE_TYPE, LEC_URL, VIDEO_ID,"
				+ " INTRO, DIFFICULTY, OWN_YN, REG_USER) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

		try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setInt(1, dto.getCatId());
			ps.setString(2, dto.getTitle());
			ps.setString(3, dto.getTeacher());              // null이면 NULL로 들어감
			ps.setString(4, dto.getSourceType().name());     // ENUM -> 문자열
			ps.setString(5, dto.getLecUrl());
			ps.setString(6, dto.getVideoId());
			ps.setString(7, dto.getIntro());
			ps.setString(8, dto.getDifficulty().name());
			ps.setString(9, dto.getOwnYn().name());
			ps.setString(10, dto.getRegUser());

			ps.executeUpdate();

			// AUTO_INCREMENT로 만들어진 LEC_ID 받기
			try (ResultSet rs = ps.getGeneratedKeys()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// Lecture Update
	public int update(Connection conn, LectureDTO dto) throws SQLException {

		String sql = "UPDATE LECTURE SET CAT_ID = ?, TITLE = ?, TEACHER = ?, SOURCE_TYPE = ?, LEC_URL = ?,"
				+ " VIDEO_ID = ?, INTRO = ?, DIFFICULTY = ?, OWN_YN = ? WHERE LEC_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, dto.getCatId());
			ps.setString(2, dto.getTitle());
			ps.setString(3, dto.getTeacher());
			ps.setString(4, dto.getSourceType().name());
			ps.setString(5, dto.getLecUrl());
			ps.setString(6, dto.getVideoId());
			ps.setString(7, dto.getIntro());
			ps.setString(8, dto.getDifficulty().name());
			ps.setString(9, dto.getOwnYn().name());
			ps.setInt(10, dto.getLecId());

			return ps.executeUpdate();
		}
	}


	// Lecture 숨김 Update
	public int updateHide(Connection conn, int lecId, YnType hideYn) throws SQLException {

		String sql = "UPDATE LECTURE SET HIDE_YN = ? WHERE LEC_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, hideYn.name());
			ps.setInt(2, lecId);
			return ps.executeUpdate();
		}
	}


	// Lecture 소프트삭제
	public int delete(Connection conn, int lecId) throws SQLException {

		String sql = "UPDATE LECTURE SET DEL_YN = 'Y' WHERE LEC_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, lecId);
			return ps.executeUpdate();
		}
	}


	// 사용자 목록 검색 조건
	// 조건 값이 null이면 그 조건은 전체검색
	// level NONE = 공통 강의 (학교급 없는 강의만) / grade 0 = 학교급 공통 (학년 없는 강의만)
	private String where(List<Object> params, SchoolLevel level, Integer grade,
			String subject, String keyword, SearchScope scope, boolean ownOnly, List<AccessType> accessTypes,
			List<Difficulty> difficulties, List<SourceType> sources) {

		StringBuilder sql = new StringBuilder(" WHERE HIDE_YN = 'N'");   // DEL_YN = 'N'은 뷰에서 처리

		if (level == SchoolLevel.NONE) {
			sql.append(" AND SCHOOL_LEVEL IS NULL");
		} else if (level != null) {
			sql.append(" AND SCHOOL_LEVEL = ?");
			params.add(level.name());
		}
		if (grade != null && grade == 0) {
			sql.append(" AND GRADE IS NULL");
		} else if (grade != null) {
			sql.append(" AND GRADE = ?");
			params.add(grade);
		}
		if (subject != null) {
			sql.append(" AND SUBJECT_NAME = ?");
			params.add(subject);
		}
		// 검색 범위별 조건 (scope = null 이면 전체)
		if (keyword != null) {
			String like = "%" + keyword + "%";

			if (scope == SearchScope.TITLE) {
				sql.append(" AND TITLE LIKE ?");
				params.add(like);
			} else if (scope == SearchScope.TAG) {
				sql.append(" AND ").append(TAG_EXISTS);
				params.add(like);
			} else {
				sql.append(" AND (TITLE LIKE ? OR ").append(TAG_EXISTS).append(")");
				params.add(like);
				params.add(like);
			}
		}
		if (ownOnly) {
			sql.append(" AND OWN_YN = 'Y'");
		}
		// 난이도 · 출처 (여러 개 고르면 그중 하나라도 맞으면)
		if (difficulties != null && !difficulties.isEmpty()) {
			sql.append(" AND DIFFICULTY IN (").append(marks(difficulties.size())).append(")");
			for (Difficulty d : difficulties) params.add(d.name());
		}
		if (sources != null && !sources.isEmpty()) {
			sql.append(" AND SOURCE_TYPE IN (").append(marks(sources.size())).append(")");
			for (SourceType s : sources) params.add(s.name());
		}
		// 자막·수어 (고른 것이 모두 있어야 함)
		if (accessTypes != null) {
			for (AccessType type : accessTypes) {
				sql.append(" AND ").append(ACCESS_EXISTS);
				params.add(type.name());
			}
		}
		return sql.toString();
	}

	// IN ( ) 안에 넣을 물음표 (예 : 3 -> "?, ?, ?")
	private String marks(int n) {
		StringBuilder sb = new StringBuilder();
		for (int i = 0; i < n; i++) {
			sb.append(i == 0 ? "?" : ", ?");
		}
		return sb.toString();
	}

	// 정렬 
	private String orderBy(String sort) {
		if (sort == null) sort = "latest";

		switch (sort) {
		case "popular":   // 조회수 많은 순
			return " ORDER BY VIEW_COUNT DESC, LEC_ID DESC";
		case "rating":    // 별점 높은 순
			return " ORDER BY AVG_RATING DESC, REVIEW_COUNT DESC, LEC_ID DESC";
		default:          // 최신순
			return " ORDER BY REG_DATE DESC, LEC_ID DESC";
		}
	}

	// 넣은 조건 개수만큼 ? 채우기
	private void setParams(PreparedStatement ps, List<Object> params) throws SQLException {
		for (int i = 0; i < params.size(); i++) {
			ps.setObject(i + 1, params.get(i));
		}
	}


	// LectureDTO로 변환 (LECTURE_SUMMARY 뷰 기준)
	public static LectureDTO lectureDtoMapper(ResultSet rs) throws SQLException {

		LectureDTO dto = new LectureDTO();

		dto.setLecId(rs.getInt("LEC_ID"));
		dto.setCatId(rs.getInt("CAT_ID"));
		dto.setTitle(rs.getString("TITLE"));
		dto.setTeacher(rs.getString("TEACHER"));
		dto.setLecUrl(rs.getString("LEC_URL"));
		dto.setVideoId(rs.getString("VIDEO_ID"));
		dto.setIntro(rs.getString("INTRO"));
		dto.setViewCount(rs.getInt("VIEW_COUNT"));
		dto.setRegUser(rs.getString("REG_USER"));

		// 문자열 -> ENUM값으로 변환
		dto.setSourceType(SourceType.valueOf(rs.getString("SOURCE_TYPE")));
		dto.setDifficulty(Difficulty.valueOf(rs.getString("DIFFICULTY")));
		dto.setOwnYn(YnType.valueOf(rs.getString("OWN_YN")));
		dto.setHideYn(YnType.valueOf(rs.getString("HIDE_YN")));
		dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));

		// DATETIME -> LocalDateTime으로 변환
		dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));

		// 뷰에서 붙는 분류 (null = 전체)
		String schoolLevel = rs.getString("SCHOOL_LEVEL");
		dto.setSchoolLevel(schoolLevel == null ? null : SchoolLevel.valueOf(schoolLevel));
		dto.setGrade(rs.getObject("GRADE", Integer.class));
		dto.setSubjectName(rs.getString("SUBJECT_NAME"));

		// 뷰에서 붙는 별점, 뱃지
		dto.setAvgRating(rs.getDouble("AVG_RATING"));
		dto.setReviewCount(rs.getInt("REVIEW_COUNT"));
		dto.setHotYn(YnType.valueOf(rs.getString("HOT_YN")));
		dto.setNewYn(YnType.valueOf(rs.getString("NEW_YN")));

		return dto;
	}
}
