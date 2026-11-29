package com.modo.a11y.dao;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import com.modo.a11y.dto.A11yCheckDTO;
import com.modo.a11y.dto.A11yGuideDTO;
import com.modo.a11y.dto.CheckResult;
import com.modo.a11y.dto.Principle;
import com.modo.a11y.dto.PrincipleStatDTO;
import com.modo.common.enums.YnType;

// 현호작성
// a11y_guide + a11y_check
public class A11yCheckDAO {

	// 원칙 정렬 (인식 -> 운용 -> 이해 -> 견고성)
	private static final String PRINCIPLE_ORDER =
			"FIELD(G.PRINCIPLE, '인식의 용이성', '운용의 용이성', '이해의 용이성', '견고성')";

	// 점검 기록 공통 SELECT (항목 이름·원칙, 점검한 사람 이름)
	private static final String CHECK_SELECT =
			"SELECT C.*, G.ITEM_NAME, G.PRINCIPLE, M.MEMBER_NAME AS CHECK_USER_NAME FROM A11Y_CHECK C"
			+ " JOIN A11Y_GUIDE G ON G.ITEM_CODE = C.ITEM_CODE"
			+ " JOIN MEMBER M ON M.MEMBER_ID = C.CHECK_USER";


	// Guide List (항목별 통과·미흡·해당 없음 수, 마지막 점검일 / principle = null 이면 전체)
	public List<A11yGuideDTO> findGuides(Connection conn, Principle principle) throws SQLException {

		String sql = "SELECT G.*,"
				+ " IFNULL(SUM(C.CHECK_RESULT = 'PASS'), 0) AS PASS_COUNT,"
				+ " IFNULL(SUM(C.CHECK_RESULT = 'FAIL'), 0) AS FAIL_COUNT,"
				+ " IFNULL(SUM(C.CHECK_RESULT = 'NA'), 0) AS NA_COUNT,"
				+ " MAX(C.CHECK_DAY) AS LAST_CHECK_DAY"
				+ " FROM A11Y_GUIDE G LEFT JOIN A11Y_CHECK C ON C.ITEM_CODE = G.ITEM_CODE AND C.DEL_YN = 'N'"
				+ " WHERE G.DEL_YN = 'N'" + (principle == null ? "" : " AND G.PRINCIPLE = ?")
				+ " GROUP BY G.ITEM_CODE ORDER BY " + PRINCIPLE_ORDER + ", G.ITEM_CODE";
		List<A11yGuideDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			if (principle != null) ps.setString(1, principle.getLabel());
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					A11yGuideDTO dto = guideDtoMapper(rs);
					dto.setPassCount(rs.getInt("PASS_COUNT"));
					dto.setFailCount(rs.getInt("FAIL_COUNT"));
					dto.setNaCount(rs.getInt("NA_COUNT"));
					dto.setLastCheckDay(rs.getObject("LAST_CHECK_DAY", LocalDate.class));
					list.add(dto);
				}
			}
		}
		return list;
	}


	// ItemCode 조회
	public A11yGuideDTO findGuide(Connection conn, String itemCode) throws SQLException {

		String sql = "SELECT * FROM A11Y_GUIDE G WHERE G.ITEM_CODE = ? AND G.DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, itemCode);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return guideDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// Guide Update (적용 방법, 해당 화면 / 항목 번호·이름·원칙은 지침 그대로라 X)
	public int updateGuide(Connection conn, A11yGuideDTO dto) throws SQLException {

		String sql = "UPDATE A11Y_GUIDE SET APPLY_METHOD = ?, PAGE_IDS = ? WHERE ITEM_CODE = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, dto.getApplyMethod());
			ps.setString(2, dto.getPageIds());           // null이면 NULL로 들어감
			ps.setString(3, dto.getItemCode());
			return ps.executeUpdate();
		}
	}


	// 원칙별 통계 (항목 수, 점검한 항목 수, 통과·미흡·해당 없음 수)
	public List<PrincipleStatDTO> findStats(Connection conn) throws SQLException {

		String sql = "SELECT G.PRINCIPLE,"
				+ " COUNT(DISTINCT G.ITEM_CODE) AS ITEM_COUNT,"
				+ " COUNT(DISTINCT C.ITEM_CODE) AS CHECKED_ITEM_COUNT,"
				+ " IFNULL(SUM(C.CHECK_RESULT = 'PASS'), 0) AS PASS_COUNT,"
				+ " IFNULL(SUM(C.CHECK_RESULT = 'FAIL'), 0) AS FAIL_COUNT,"
				+ " IFNULL(SUM(C.CHECK_RESULT = 'NA'), 0) AS NA_COUNT"
				+ " FROM A11Y_GUIDE G LEFT JOIN A11Y_CHECK C ON C.ITEM_CODE = G.ITEM_CODE AND C.DEL_YN = 'N'"
				+ " WHERE G.DEL_YN = 'N'"
				+ " GROUP BY G.PRINCIPLE ORDER BY " + PRINCIPLE_ORDER;
		List<PrincipleStatDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {

			while (rs.next()) {
				PrincipleStatDTO dto = new PrincipleStatDTO();
				dto.setPrinciple(Principle.fromLabel(rs.getString("PRINCIPLE")));
				dto.setItemCount(rs.getInt("ITEM_COUNT"));
				dto.setCheckedItemCount(rs.getInt("CHECKED_ITEM_COUNT"));
				dto.setPassCount(rs.getInt("PASS_COUNT"));
				dto.setFailCount(rs.getInt("FAIL_COUNT"));
				dto.setNaCount(rs.getInt("NA_COUNT"));
				list.add(dto);
			}
		}
		return list;
	}


	// Check List (항목·화면·결과 조건 전부 선택, 최근 점검 순)
	public List<A11yCheckDTO> findChecks(Connection conn, String itemCode, String pageId,
			CheckResult result, int offset, int size) throws SQLException {

		List<Object> params = new ArrayList<>();
		String sql = CHECK_SELECT
				+ where(params, itemCode, pageId, result)
				+ " ORDER BY C.CHECK_DAY DESC, C.CHECK_ID DESC LIMIT ? OFFSET ?";
		params.add(size);
		params.add(offset);

		List<A11yCheckDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			setParams(ps, params);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(checkDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// Check Count (findChecks와 같은 조건)
	public int countChecks(Connection conn, String itemCode, String pageId, CheckResult result) throws SQLException {

		List<Object> params = new ArrayList<>();
		String sql = "SELECT COUNT(*) FROM A11Y_CHECK C JOIN A11Y_GUIDE G ON G.ITEM_CODE = C.ITEM_CODE"
				+ where(params, itemCode, pageId, result);

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			setParams(ps, params);
			try (ResultSet rs = ps.executeQuery()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// CheckId 조회
	public A11yCheckDTO findCheckById(Connection conn, int checkId) throws SQLException {

		String sql = CHECK_SELECT + " WHERE C.CHECK_ID = ? AND C.DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, checkId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return checkDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// Check 등록 -> 새 번호 반환 (점검일 안 넣으면 오늘)
	public int insertCheck(Connection conn, A11yCheckDTO dto) throws SQLException {

		String sql = "INSERT INTO A11Y_CHECK (ITEM_CODE, PAGE_ID, CHECK_RESULT, TOOL_NAME, MEMO, CHECK_USER, CHECK_DAY)"
				+ " VALUES (?, ?, ?, ?, ?, ?, IFNULL(?, CURRENT_DATE))";

		try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setString(1, dto.getItemCode());
			ps.setString(2, dto.getPageId());
			ps.setString(3, dto.getCheckResult().name());
			ps.setString(4, dto.getToolName());
			ps.setString(5, dto.getMemo());
			ps.setString(6, dto.getCheckUser());
			setDay(ps, 7, dto.getCheckDay());
			ps.executeUpdate();

			try (ResultSet rs = ps.getGeneratedKeys()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// Check Update (점검한 사람은 그대로)
	public int updateCheck(Connection conn, A11yCheckDTO dto) throws SQLException {

		String sql = "UPDATE A11Y_CHECK SET ITEM_CODE = ?, PAGE_ID = ?, CHECK_RESULT = ?, TOOL_NAME = ?, MEMO = ?,"
				+ " CHECK_DAY = IFNULL(?, CHECK_DAY) WHERE CHECK_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, dto.getItemCode());
			ps.setString(2, dto.getPageId());
			ps.setString(3, dto.getCheckResult().name());
			ps.setString(4, dto.getToolName());
			ps.setString(5, dto.getMemo());
			setDay(ps, 6, dto.getCheckDay());
			ps.setInt(7, dto.getCheckId());
			return ps.executeUpdate();
		}
	}


	// Check 소프트삭제
	public int deleteCheck(Connection conn, int checkId) throws SQLException {

		String sql = "UPDATE A11Y_CHECK SET DEL_YN = 'Y' WHERE CHECK_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, checkId);
			return ps.executeUpdate();
		}
	}


	// 점검 기록 검색 조건 (findChecks, countChecks 같이 사용)
	private String where(List<Object> params, String itemCode, String pageId, CheckResult result) {
		StringBuilder sql = new StringBuilder(" WHERE C.DEL_YN = 'N'");

		if (itemCode != null) {
			sql.append(" AND C.ITEM_CODE = ?");
			params.add(itemCode);
		}
		if (pageId != null) {
			sql.append(" AND C.PAGE_ID = ?");
			params.add(pageId);
		}
		if (result != null) {
			sql.append(" AND C.CHECK_RESULT = ?");
			params.add(result.name());
		}
		return sql.toString();
	}

	// 넣은 조건 개수만큼 ? 채우기
	private void setParams(PreparedStatement ps, List<Object> params) throws SQLException {
		for (int i = 0; i < params.size(); i++) {
			ps.setObject(i + 1, params.get(i));
		}
	}

	// 날짜 ? 채우기 (null이면 setNull)
	private void setDay(PreparedStatement ps, int idx, LocalDate day) throws SQLException {
		if (day == null) ps.setNull(idx, Types.DATE);
		else ps.setDate(idx, Date.valueOf(day));
	}


	// A11yGuideDTO 변환 매퍼
	private A11yGuideDTO guideDtoMapper(ResultSet rs) throws SQLException {

		A11yGuideDTO dto = new A11yGuideDTO();

		dto.setItemCode(rs.getString("ITEM_CODE"));
		dto.setItemName(rs.getString("ITEM_NAME"));
		dto.setApplyMethod(rs.getString("APPLY_METHOD"));
		dto.setPageIds(rs.getString("PAGE_IDS"));

		// 문자열 -> ENUM값으로 변환 (원칙은 한글이라 fromLabel)
		dto.setPrinciple(Principle.fromLabel(rs.getString("PRINCIPLE")));
		dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));

		// DATETIME -> LocalDateTime으로 변환
		dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));

		return dto;
	}


	// A11yCheckDTO 변환 매퍼 (CHECK_SELECT 기준)
	private A11yCheckDTO checkDtoMapper(ResultSet rs) throws SQLException {

		A11yCheckDTO dto = new A11yCheckDTO();

		dto.setCheckId(rs.getInt("CHECK_ID"));
		dto.setItemCode(rs.getString("ITEM_CODE"));
		dto.setPageId(rs.getString("PAGE_ID"));
		dto.setToolName(rs.getString("TOOL_NAME"));
		dto.setMemo(rs.getString("MEMO"));
		dto.setCheckUser(rs.getString("CHECK_USER"));
		dto.setItemName(rs.getString("ITEM_NAME"));
		dto.setCheckUserName(rs.getString("CHECK_USER_NAME"));

		// 문자열 -> ENUM값으로 변환
		dto.setCheckResult(CheckResult.valueOf(rs.getString("CHECK_RESULT")));
		dto.setPrinciple(Principle.fromLabel(rs.getString("PRINCIPLE")));
		dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));

		// DATE -> LocalDate, DATETIME -> LocalDateTime으로 변환
		dto.setCheckDay(rs.getObject("CHECK_DAY", LocalDate.class));
		dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));

		return dto;
	}
}
