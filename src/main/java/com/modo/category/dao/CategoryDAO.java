package com.modo.category.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import com.modo.category.dto.CategoryDTO;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.YnType;

// 현호작성
public class CategoryDAO {
	
	// 초->중->고 순으로 정렬
	private static final String ORDER_BY =
			" ORDER BY FIELD(SCHOOL_LEVEL, 'ELEM', 'MIDDLE', 'HIGH'), GRADE, SUBJECT_NAME";
	
	// 전체 카테고리 조회
	public List<CategoryDTO> findAll(Connection conn) throws SQLException {

		String sql = "SELECT * FROM CATEGORY WHERE DEL_YN = 'N'" + ORDER_BY;
		List<CategoryDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {

			while (rs.next()) {
				list.add(categoryDtoMapper(rs));
			}
		}
		return list;
	}
	
	// 학교 조건으로 조회
	public List<CategoryDTO> findByLevel(Connection conn, SchoolLevel schoolLevel) throws SQLException {

		String sql = "SELECT * FROM CATEGORY WHERE SCHOOL_LEVEL = ? AND DEL_YN = 'N'" + ORDER_BY;
		List<CategoryDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, schoolLevel.name());     // ENUM -> 문자열
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(categoryDtoMapper(rs));
				}
			}
		}
		return list;
	}
	
	// 학교 + 학년 조건으로 조회
	public List<CategoryDTO> findByLevelAndGrade(Connection conn, SchoolLevel schoolLevel, int grade) throws SQLException {

		String sql = "SELECT * FROM CATEGORY WHERE SCHOOL_LEVEL = ? AND GRADE = ? AND DEL_YN = 'N'" + ORDER_BY;
		List<CategoryDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, schoolLevel.name());
			ps.setInt(2, grade);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(categoryDtoMapper(rs));
				}
			}
		}
		return list;
	}
	
	// CategoryId로 조회
	public CategoryDTO findById(Connection conn, int catId) throws SQLException {

		String sql = "SELECT * FROM CATEGORY WHERE CAT_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, catId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return categoryDtoMapper(rs);
				}
				return null;
			}
		}
	}
	
	// 과목명 중복 제거 조회
	public List<String> findSubjects(Connection conn) throws SQLException {

		// 과목 null(전체 과목)은 목록에서 빼기
		String sql = "SELECT DISTINCT SUBJECT_NAME FROM CATEGORY "
				+ "WHERE DEL_YN = 'N' AND SUBJECT_NAME IS NOT NULL ORDER BY SUBJECT_NAME";
		List<String> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {

			while (rs.next()) {
				list.add(rs.getString("SUBJECT_NAME"));
			}
		}
		return list;
	}
	
	// 학교+학년+과목 조건으로 조회
	public CategoryDTO findByKey(Connection conn, SchoolLevel schoolLevel, Integer grade, String subjectName) throws SQLException {

		String sql = "SELECT * FROM CATEGORY WHERE SCHOOL_LEVEL <=> ? AND GRADE <=> ? AND SUBJECT_NAME <=> ?";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			setKey(ps, 1, schoolLevel, grade, subjectName);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return categoryDtoMapper(rs);
				}
				return null;
			}
		}
	}
	
	
	// Category 등록
	public int insert(Connection conn, CategoryDTO dto) throws SQLException {

		String sql = "INSERT INTO CATEGORY (SCHOOL_LEVEL, GRADE, SUBJECT_NAME) VALUES (?, ?, ?)";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			setKey(ps, 1, dto.getSchoolLevel(), dto.getGrade(), dto.getSubjectName());

			return ps.executeUpdate();
		}
	}
		
	
	// Category 수정
	public int update(Connection conn, CategoryDTO dto) throws SQLException {

		String sql = "UPDATE CATEGORY SET SCHOOL_LEVEL = ?, GRADE = ?, SUBJECT_NAME = ? WHERE CAT_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			setKey(ps, 1, dto.getSchoolLevel(), dto.getGrade(), dto.getSubjectName());
			ps.setInt(4, dto.getCatId());

			return ps.executeUpdate();
		}
	}
		
	// Category 소프트 삭제
	public int delete(Connection conn, int catId) throws SQLException {

		String sql = "UPDATE CATEGORY SET DEL_YN = 'Y' WHERE CAT_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, catId);
			return ps.executeUpdate();
		}
	}
	
	// Category 삭제 -> 활성화로 바꾸기
	public int restore(Connection conn, int catId) throws SQLException {

		String sql = "UPDATE CATEGORY SET DEL_YN = 'N' WHERE CAT_ID = ? AND DEL_YN = 'Y'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, catId);
			return ps.executeUpdate();
		}
	}

	// null이면 setNull
	private void setKey(PreparedStatement ps, int idx, SchoolLevel schoolLevel,
			Integer grade, String subjectName) throws SQLException {

		if (schoolLevel == null) ps.setNull(idx, Types.VARCHAR);
		else ps.setString(idx, schoolLevel.name());

		if (grade == null) ps.setNull(idx + 1, Types.INTEGER);
		else ps.setInt(idx + 1, grade);

		if (subjectName == null) ps.setNull(idx + 2, Types.VARCHAR);
		else ps.setString(idx + 2, subjectName);
	}


	// CategoryDTO 변환 매퍼
	private CategoryDTO categoryDtoMapper(ResultSet rs) throws SQLException {

		CategoryDTO dto = new CategoryDTO();

		dto.setCatId(rs.getInt("CAT_ID"));
		// GRADE가 null일 수 있어서 Integer로 받기
		dto.setGrade(rs.getObject("GRADE", Integer.class));
		dto.setSubjectName(rs.getString("SUBJECT_NAME"));

		// 학교급 null(전체)이면 valueOf 안 하기
		// 문자열 -> ENUM값으로 변환
		String level = rs.getString("SCHOOL_LEVEL");
		dto.setSchoolLevel(level == null ? null : SchoolLevel.valueOf(level));
		dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));

		// DATETIME -> LocalDateTime으로 변환
		dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));

		return dto;
	}


}
