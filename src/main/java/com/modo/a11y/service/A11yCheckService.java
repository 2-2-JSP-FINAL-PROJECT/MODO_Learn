package com.modo.a11y.service;

import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

import com.modo.a11y.dao.A11yCheckDAO;
import com.modo.a11y.dto.A11yCheckDTO;
import com.modo.a11y.dto.A11yGuideDTO;
import com.modo.a11y.dto.CheckResult;
import com.modo.a11y.dto.Principle;
import com.modo.a11y.dto.PrincipleStatDTO;
import com.modo.common.exception.ModoException;
import com.modo.common.util.DBUtil;

// 현호작성
// 관리자 전용 (KWCAG 2.2 항목 + 화면별 점검 기록)
public class A11yCheckService {

	public static final int PAGE_SIZE = 20;          // 한 페이지 점검 기록 수

	private final A11yCheckDAO checkDAO = new A11yCheckDAO();


	// Guide List (principle = null 이면 33개 전체)
	public List<A11yGuideDTO> getGuides(Principle principle) {

		try (Connection conn = DBUtil.getConnection()) {
			return checkDAO.findGuides(conn, principle);

		} catch (SQLException e) {
			throw new ModoException("점검 항목 조회 중 오류가 발생했습니다.", e);
		}
	}


	// ItemCode로 조회
	public A11yGuideDTO getGuide(String itemCode) {

		try (Connection conn = DBUtil.getConnection()) {
			return checkGuide(conn, itemCode);

		} catch (SQLException e) {
			throw new ModoException("점검 항목 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 원칙별 통계
	public List<PrincipleStatDTO> getStats() {

		try (Connection conn = DBUtil.getConnection()) {
			return checkDAO.findStats(conn);

		} catch (SQLException e) {
			throw new ModoException("점검 통계 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Check List (조건 전부 선택)
	public List<A11yCheckDTO> getChecks(String itemCode, String pageId, CheckResult result, int page) {

		try (Connection conn = DBUtil.getConnection()) {
			return checkDAO.findChecks(conn, itemCode, cleanPageId(pageId), result, offset(page), PAGE_SIZE);

		} catch (SQLException e) {
			throw new ModoException("점검 기록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Check Count
	public int getCheckCount(String itemCode, String pageId, CheckResult result) {

		try (Connection conn = DBUtil.getConnection()) {
			return checkDAO.countChecks(conn, itemCode, cleanPageId(pageId), result);

		} catch (SQLException e) {
			throw new ModoException("점검 기록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// CheckId로 조회
	public A11yCheckDTO getCheck(int checkId) {

		try (Connection conn = DBUtil.getConnection()) {
			A11yCheckDTO dto = checkDAO.findCheckById(conn, checkId);

			if (dto == null) {
				throw new ModoException("존재하지 않는 점검 기록입니다.");
			}
			return dto;

		} catch (SQLException e) {
			throw new ModoException("점검 기록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Guide Update (적용 방법, 해당 화면)
	public void modifyGuide(A11yGuideDTO dto) {
		String method = dto.getApplyMethod();
		String pageIds = dto.getPageIds();

		if (method == null || method.isBlank() || method.length() > 500) {
			throw new ModoException("적용 방법을 입력해주세요. (500자 이내)");
		}
		if (pageIds != null && pageIds.length() > 100) {
			throw new ModoException("해당 화면 ID는 100자 이내로 입력해주세요.");
		}

		try (Connection conn = DBUtil.getConnection()) {

			checkGuide(conn, dto.getItemCode());
			checkDAO.updateGuide(conn, dto);

		} catch (SQLException e) {
			throw new ModoException("점검 항목 수정 중 오류가 발생했습니다.", e);
		}
	}


	// Check Create -> 새 번호 반환
	public int addCheck(A11yCheckDTO dto) {
		validate(dto);

		try (Connection conn = DBUtil.getConnection()) {

			checkGuide(conn, dto.getItemCode());
			return checkDAO.insertCheck(conn, dto);

		} catch (SQLException e) {
			throw new ModoException("점검 기록 등록 중 오류가 발생했습니다.", e);
		}
	}


	// Check Update
	public void modifyCheck(A11yCheckDTO dto) {
		validate(dto);

		try (Connection conn = DBUtil.getConnection()) {

			if (checkDAO.findCheckById(conn, dto.getCheckId()) == null) {
				throw new ModoException("존재하지 않는 점검 기록입니다.");
			}
			checkGuide(conn, dto.getItemCode());
			checkDAO.updateCheck(conn, dto);

		} catch (SQLException e) {
			throw new ModoException("점검 기록 수정 중 오류가 발생했습니다.", e);
		}
	}


	// Check 소프트삭제
	public void removeCheck(int checkId) {

		try (Connection conn = DBUtil.getConnection()) {

			if (checkDAO.deleteCheck(conn, checkId) == 0) {
				throw new ModoException("이미 삭제되었거나 존재하지 않는 점검 기록입니다.");
			}

		} catch (SQLException e) {
			throw new ModoException("점검 기록 삭제 중 오류가 발생했습니다.", e);
		}
	}


	// 총 페이지 수 (기록이 없어도 1페이지)
	public static int getTotalPage(int count) {
		return Math.max(1, (count + PAGE_SIZE - 1) / PAGE_SIZE);
	}


	// Validation (DB check, 컬럼 길이와 같은 규칙)
	private void validate(A11yCheckDTO dto) {
		dto.setPageId(cleanPageId(dto.getPageId()));
		String tool = dto.getToolName();
		String memo = dto.getMemo();

		if (dto.getItemCode() == null) {
			throw new ModoException("점검 항목을 선택해주세요.");
		}
		if (dto.getPageId() == null || dto.getPageId().length() > 10) {
			throw new ModoException("점검한 화면 ID를 입력해주세요. (예 : UI-01, 10자 이내)");
		}
		if (dto.getCheckResult() == null) {
			throw new ModoException("점검 결과를 선택해주세요.");
		}
		if (tool == null || tool.isBlank() || tool.length() > 30) {
			throw new ModoException("점검 방법을 입력해주세요. (예 : NVDA, 키보드, 30자 이내)");
		}
		if (memo != null && memo.length() > 500) {
			throw new ModoException("메모는 500자 이내로 입력해주세요.");
		}

		// 미흡이면 무엇이 문제였는지 꼭 남기기 (발표 자료 근거)
		if (dto.getCheckResult() == CheckResult.FAIL && (memo == null || memo.isBlank())) {
			throw new ModoException("미흡이면 미흡한 내용과 고친 내용을 메모에 적어주세요.");
		}
		if (dto.getCheckDay() != null && dto.getCheckDay().isAfter(LocalDate.now())) {
			throw new ModoException("점검일은 오늘 이후로 선택할 수 없습니다.");
		}
	}

	// 점검 항목이 있는지 확인
	private A11yGuideDTO checkGuide(Connection conn, String itemCode) throws SQLException {
		A11yGuideDTO guide = (itemCode == null) ? null : checkDAO.findGuide(conn, itemCode);

		if (guide == null) {
			throw new ModoException("존재하지 않는 점검 항목입니다.");
		}
		return guide;
	}

	// 화면 ID 정리 (공백 제거, 대문자 / 빈 값이면 null)
	private String cleanPageId(String pageId) {
		if (pageId == null || pageId.isBlank()) return null;
		return pageId.trim().toUpperCase();
	}

	// 페이지 -> 건너뛸 개수 (1페이지 = 0)
	private int offset(int page) {
		return (Math.max(page, 1) - 1) * PAGE_SIZE;
	}
}
