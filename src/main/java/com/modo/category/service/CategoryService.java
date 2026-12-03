package com.modo.category.service;

import java.sql.Connection;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.List;

import com.modo.category.dao.CategoryDAO;
import com.modo.category.dto.CategoryDTO;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.common.util.DBUtil;

//현호작성
// CUD = 관리자 , R = ALL
public class CategoryService {
	
	private final CategoryDAO categoryDAO = new CategoryDAO();
	
	// 전체 조회
	public List<CategoryDTO> getAll() {

		try (Connection conn = DBUtil.getConnection()) {
			return categoryDAO.findAll(conn);

		} catch (SQLException e) {
			throw new ModoException("분류 조회 중 오류가 발생했습니다.", e);
		}
	}
	
	
	// 학교 조건으로 조회
	public List<CategoryDTO> getByLevel(SchoolLevel schoolLevel) {
		checkLevel(schoolLevel);

		try (Connection conn = DBUtil.getConnection()) {
			return categoryDAO.findByLevel(conn, schoolLevel);

		} catch (SQLException e) {
			throw new ModoException("분류 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 학교급 + 학년 조건으로 조회
	public List<CategoryDTO> getByLevelAndGrade(SchoolLevel schoolLevel, int grade) {
		checkLevel(schoolLevel);
		checkGrade(schoolLevel, grade);

		try (Connection conn = DBUtil.getConnection()) {
			return categoryDAO.findByLevelAndGrade(conn, schoolLevel, grade);

		} catch (SQLException e) {
			throw new ModoException("분류 조회 중 오류가 발생했습니다.", e);
		}
	}


	// CategoryId로 조회
	public CategoryDTO getById(int catId) {

		try (Connection conn = DBUtil.getConnection()) {
			CategoryDTO dto = categoryDAO.findById(conn, catId);

			if (dto == null) {
				throw new ModoException("존재하지 않는 분류입니다.");
			}
			return dto;

		} catch (SQLException e) {
			throw new ModoException("분류 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 과목명 조건으로 조회
	public List<String> getSubjects() {

		try (Connection conn = DBUtil.getConnection()) {
			return categoryDAO.findSubjects(conn);

		} catch (SQLException e) {
			throw new ModoException("과목 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Category 생성 (관리자만 가능)
	public void add(CategoryDTO dto) {
		validate(dto);

		try (Connection conn = DBUtil.getConnection()) {

			CategoryDTO same = categoryDAO.findByKey(conn,
					dto.getSchoolLevel(), dto.getGrade(), dto.getSubjectName());

			// 같은 분류가 없으면 새로 등록
			if (same == null) {
				categoryDAO.insert(conn, dto);
				return;
			}

			// 이미 사용 중인 분류
			if (same.getDelYn() == YnType.N) {
				throw new ModoException("이미 등록된 분류입니다. (" + same.getFullName() + ")");
			}

			// 삭제된 같은 Category가 있으면 되살리기 
			categoryDAO.restore(conn, same.getCatId());

		} catch (SQLIntegrityConstraintViolationException e) {
			throw new ModoException("이미 등록된 분류입니다.");
		} catch (SQLException e) {
			throw new ModoException("분류 등록 중 오류가 발생했습니다.", e);
		}
	}


	// Category 수정 (관리자만 가능)
	public void modify(CategoryDTO dto) {
		validate(dto);

		try (Connection conn = DBUtil.getConnection()) {

			if (categoryDAO.findById(conn, dto.getCatId()) == null) {
				throw new ModoException("존재하지 않는 분류입니다.");
			}

			// 바꾸려는 값과 같은 Category가 다른 번호로 있으면 X (삭제된 것 포함)
			CategoryDTO same = categoryDAO.findByKey(conn,
					dto.getSchoolLevel(), dto.getGrade(), dto.getSubjectName());

			if (same != null && same.getCatId() != dto.getCatId()) {
				if (same.getDelYn() == YnType.Y) {
					throw new ModoException("삭제된 같은 분류가 있습니다. 새로 등록하면 되살아납니다.");
				}
				throw new ModoException("이미 등록된 분류입니다. (" + same.getFullName() + ")");
			}

			categoryDAO.update(conn, dto);

		} catch (SQLIntegrityConstraintViolationException e) {
			throw new ModoException("이미 등록된 분류입니다.");
		} catch (SQLException e) {
			throw new ModoException("분류 수정 중 오류가 발생했습니다.", e);
		}
	}


	// Category 소프트삭제 (관리자만가능, DEL_YN = 'Y')
	public void remove(int catId) {

		try (Connection conn = DBUtil.getConnection()) {

			if (categoryDAO.delete(conn, catId) == 0) {
				throw new ModoException("이미 삭제되었거나 존재하지 않는 분류입니다.");
			}

		} catch (SQLException e) {
			throw new ModoException("분류 삭제 중 오류가 발생했습니다.", e);
		}
	}


	// Validation
	private void validate(CategoryDTO dto) {
		SchoolLevel school = dto.getSchoolLevel();
		Integer grade      = dto.getGrade();
		String subject     = dto.getSubjectName();

		if (school == SchoolLevel.NONE) {
			throw new ModoException("학교급을 다시 선택해주세요.");
		}

		// 학년은 학교급이 있을 때만
		if (grade != null) {
			if (school == null) {
				throw new ModoException("학년을 고르려면 학교급을 먼저 선택해주세요.");
			}
			checkGrade(school, grade);
		}

		if (subject != null && subject.length() > 20) {
			throw new ModoException("과목명은 20자 이내로 입력해주세요.");
		}
	}

	// 학교급 확인 (category는 NONE 사용 안 함)
	private void checkLevel(SchoolLevel schoolLevel) {
		if (schoolLevel == null || schoolLevel == SchoolLevel.NONE) {
			throw new ModoException("학교급을 선택해주세요.");
		}
	}

	// 학교급별 학년 범위 확인 
	private void checkGrade(SchoolLevel schoolLevel, int grade) {
		if (!schoolLevel.isValidGrade(grade)) {
			throw new ModoException(schoolLevel.getLabel() + "는 1~" + schoolLevel.getMaxGrade() + "학년 중에서 선택해주세요.");
		}
	}
	
}
