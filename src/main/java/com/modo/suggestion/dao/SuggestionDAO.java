package com.modo.suggestion.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import com.modo.common.enums.Difficulty;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.YnType;
import com.modo.suggestion.dto.SuggestionDTO;
import com.modo.suggestion.dto.SuggestionStatus;

// 현호작성
public class SuggestionDAO {

	// 추천 목록 공통 SELECT (추천한 회원 이름 + 분류)
	private static final String SUGGESTION_SELECT =
			"SELECT S.*, M.MEMBER_NAME AS WRITER_NAME, C.SCHOOL_LEVEL, C.GRADE, C.SUBJECT_NAME"
			+ " FROM SUGGESTION S"
			+ " JOIN MEMBER M ON M.MEMBER_ID = S.MEMBER_ID"
			+ " JOIN CATEGORY C ON C.CAT_ID = S.CAT_ID";


	// 내 Suggestion List (최신순)
	public List<SuggestionDTO> findByMember(Connection conn, String memberId, int offset, int size) throws SQLException {

		String sql = SUGGESTION_SELECT
				+ " WHERE S.MEMBER_ID = ? AND S.DEL_YN = 'N'"
				+ " ORDER BY S.SUG_ID DESC LIMIT ? OFFSET ?";
		List<SuggestionDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			ps.setInt(2, size);
			ps.setInt(3, offset);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(suggestionDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// 내 Suggestion Count
	public int countByMember(Connection conn, String memberId) throws SQLException {

		String sql = "SELECT COUNT(*) FROM SUGGESTION WHERE MEMBER_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			try (ResultSet rs = ps.executeQuery()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// 관리자 Suggestion List (status = null 이면 전체, 대기 먼저 + 오래된 순)
	public List<SuggestionDTO> findAdminList(Connection conn, SuggestionStatus status, int offset, int size) throws SQLException {

		String sql = SUGGESTION_SELECT
				+ " WHERE S.DEL_YN = 'N'"
				+ (status == null ? "" : " AND S.SUG_STATUS = ?")
				+ " ORDER BY (S.SUG_STATUS = 'WAIT') DESC, S.SUG_ID ASC LIMIT ? OFFSET ?";
		List<SuggestionDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			int idx = 1;
			if (status != null) ps.setString(idx++, status.name());
			ps.setInt(idx++, size);
			ps.setInt(idx, offset);

			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(suggestionDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// 관리자 Suggestion Count
	public int countAdmin(Connection conn, SuggestionStatus status) throws SQLException {

		String sql = "SELECT COUNT(*) FROM SUGGESTION WHERE DEL_YN = 'N'"
				+ (status == null ? "" : " AND SUG_STATUS = ?");

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			if (status != null) ps.setString(1, status.name());
			try (ResultSet rs = ps.executeQuery()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// SugId 조회
	public SuggestionDTO findById(Connection conn, int sugId) throws SQLException {

		String sql = SUGGESTION_SELECT + " WHERE S.SUG_ID = ? AND S.DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, sugId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return suggestionDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// 검토 대기 중인 같은 링크 추천 확인 (자기 자신 제외)
	public boolean existsWaitUrl(Connection conn, String sugUrl, int exceptSugId) throws SQLException {

		String sql = "SELECT COUNT(*) FROM SUGGESTION"
				+ " WHERE SUG_URL = ? AND SUG_STATUS = 'WAIT' AND DEL_YN = 'N' AND SUG_ID <> ?";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, sugUrl);
			ps.setInt(2, exceptSugId);
			try (ResultSet rs = ps.executeQuery()) {
				rs.next();
				return rs.getInt(1) > 0;
			}
		}
	}


	// Suggestion 등록 -> 새 추천 번호 반환 (SUG_STATUS = WAIT, DEL_YN, REG_DATE는 DB 기본값)
	public int insert(Connection conn, SuggestionDTO dto) throws SQLException {

		String sql = "INSERT INTO SUGGESTION (MEMBER_ID, CAT_ID, TITLE, SUG_URL, DIFFICULTY, TAGS, REASON,"
				+ " CAPTION_YN, SIGN_YN, AUDIO_DESC_YN) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

		try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setString(1, dto.getMemberId());
			ps.setInt(2, dto.getCatId());
			ps.setString(3, dto.getTitle());
			ps.setString(4, dto.getSugUrl());
			ps.setString(5, dto.getDifficulty().name());
			ps.setString(6, dto.getTags());              // null이면 NULL로 들어감
			ps.setString(7, dto.getReason());
			ps.setString(8, dto.getCaptionYn().name());
			ps.setString(9, dto.getSignYn().name());
			ps.setString(10, dto.getAudioDescYn().name());
			ps.executeUpdate();

			try (ResultSet rs = ps.getGeneratedKeys()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// Suggestion Update (검토 대기일 때만)
	public int update(Connection conn, SuggestionDTO dto) throws SQLException {

		String sql = "UPDATE SUGGESTION SET CAT_ID = ?, TITLE = ?, SUG_URL = ?, DIFFICULTY = ?, TAGS = ?,"
				+ " REASON = ?, CAPTION_YN = ?, SIGN_YN = ?, AUDIO_DESC_YN = ?"
				+ " WHERE SUG_ID = ? AND SUG_STATUS = 'WAIT' AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, dto.getCatId());
			ps.setString(2, dto.getTitle());
			ps.setString(3, dto.getSugUrl());
			ps.setString(4, dto.getDifficulty().name());
			ps.setString(5, dto.getTags());
			ps.setString(6, dto.getReason());
			ps.setString(7, dto.getCaptionYn().name());
			ps.setString(8, dto.getSignYn().name());
			ps.setString(9, dto.getAudioDescYn().name());
			ps.setInt(10, dto.getSugId());
			return ps.executeUpdate();
		}
	}


	// Suggestion 승인 (등록된 강의 번호 저장)
	public int approve(Connection conn, int sugId, int lecId) throws SQLException {

		String sql = "UPDATE SUGGESTION SET SUG_STATUS = 'APPROVED', LEC_ID = ?, PROC_DATE = NOW()"
				+ " WHERE SUG_ID = ? AND SUG_STATUS = 'WAIT' AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, lecId);
			ps.setInt(2, sugId);
			return ps.executeUpdate();
		}
	}


	// Suggestion 반려
	public int reject(Connection conn, int sugId, String rejectReason) throws SQLException {

		String sql = "UPDATE SUGGESTION SET SUG_STATUS = 'REJECTED', REJECT_REASON = ?, PROC_DATE = NOW()"
				+ " WHERE SUG_ID = ? AND SUG_STATUS = 'WAIT' AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, rejectReason);
			ps.setInt(2, sugId);
			return ps.executeUpdate();
		}
	}


	// Suggestion 소프트삭제 (검토 대기일 때만)
	public int delete(Connection conn, int sugId) throws SQLException {

		String sql = "UPDATE SUGGESTION SET DEL_YN = 'Y' WHERE SUG_ID = ? AND SUG_STATUS = 'WAIT' AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, sugId);
			return ps.executeUpdate();
		}
	}


	// SuggestionDTO 변환 매퍼 (SUGGESTION_SELECT 기준)
	private SuggestionDTO suggestionDtoMapper(ResultSet rs) throws SQLException {

		SuggestionDTO dto = new SuggestionDTO();

		dto.setSugId(rs.getInt("SUG_ID"));
		dto.setMemberId(rs.getString("MEMBER_ID"));
		dto.setCatId(rs.getInt("CAT_ID"));
		dto.setTitle(rs.getString("TITLE"));
		dto.setSugUrl(rs.getString("SUG_URL"));
		dto.setTags(rs.getString("TAGS"));
		dto.setReason(rs.getString("REASON"));
		dto.setRejectReason(rs.getString("REJECT_REASON"));
		dto.setWriterName(rs.getString("WRITER_NAME"));

		// LEC_ID가 null일 수 있어서 Integer로 받기
		dto.setLecId(rs.getObject("LEC_ID", Integer.class));

		// 문자열 -> ENUM값으로 변환
		dto.setDifficulty(Difficulty.valueOf(rs.getString("DIFFICULTY")));
		dto.setSugStatus(SuggestionStatus.valueOf(rs.getString("SUG_STATUS")));
		dto.setCaptionYn(YnType.valueOf(rs.getString("CAPTION_YN")));
		dto.setSignYn(YnType.valueOf(rs.getString("SIGN_YN")));
		dto.setAudioDescYn(YnType.valueOf(rs.getString("AUDIO_DESC_YN")));
		dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));

		// 분류 (null = 전체)
		String level = rs.getString("SCHOOL_LEVEL");
		dto.setSchoolLevel(level == null ? null : SchoolLevel.valueOf(level));
		dto.setGrade(rs.getObject("GRADE", Integer.class));
		dto.setSubjectName(rs.getString("SUBJECT_NAME"));

		// DATETIME -> LocalDateTime으로 변환
		dto.setProcDate(rs.getObject("PROC_DATE", LocalDateTime.class));
		dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));

		return dto;
	}
}
