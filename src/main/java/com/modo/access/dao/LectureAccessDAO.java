package com.modo.access.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import com.modo.access.dto.AccessLang;
import com.modo.access.dto.AccessSummaryDTO;
import com.modo.access.dto.AccessType;
import com.modo.access.dto.CaptionKind;
import com.modo.access.dto.LectureAccessDTO;
import com.modo.common.enums.YnType;
import com.modo.lecture.dao.LectureDAO;

// 현호작성
public class LectureAccessDAO {

	// 접근성 정보 공통 SELECT (강의명 포함)
	private static final String ACCESS_SELECT =
			"SELECT A.*, L.TITLE AS LECTURE_TITLE FROM LECTURE_ACCESS A"
			+ " JOIN LECTURE L ON L.LEC_ID = A.LEC_ID";

	// 자막·수어 강의 목록 공통 FROM (뱃지 하나라도 있는 강의, 숨김 강의 제외)
	private static final String ACCESS_LECTURE_FROM =
			" FROM LECTURE_SUMMARY L JOIN LECTURE_ACCESS_SUMMARY S ON S.LEC_ID = L.LEC_ID"
			+ " WHERE L.HIDE_YN = 'N' AND (S.CAPTION_YN = 'Y' OR S.SIGN_YN = 'Y' OR S.AUDIO_DESC_YN = 'Y')";


	// 자막·수어 강의 List (type = null 이면 전체, 최신순)
	public List<AccessSummaryDTO> findAccessLectures(Connection conn, AccessType type, int offset, int size) throws SQLException {

		String sql = "SELECT L.*, S.CAPTION_YN, S.CAPTION_KO_YN, S.HUMAN_CAPTION_YN, S.SIGN_YN,"
				+ " S.AUDIO_DESC_YN, S.CAPTION_LANGS"
				+ ACCESS_LECTURE_FROM + typeCondition(type)
				+ " ORDER BY L.REG_DATE DESC, L.LEC_ID DESC LIMIT ? OFFSET ?";
		List<AccessSummaryDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, size);
			ps.setInt(2, offset);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					AccessSummaryDTO dto = summaryDtoMapper(rs);
					dto.setLecture(LectureDAO.lectureDtoMapper(rs));
					list.add(dto);
				}
			}
		}
		return list;
	}


	// 자막·수어 강의 Count
	public int countAccessLectures(Connection conn, AccessType type) throws SQLException {

		String sql = "SELECT COUNT(*)" + ACCESS_LECTURE_FROM + typeCondition(type);

		try (PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {

			rs.next();
			return rs.getInt(1);
		}
	}


	// 강의 1개 뱃지 (강의 상세, 삭제된 강의면 null)
	public AccessSummaryDTO findSummary(Connection conn, int lecId) throws SQLException {

		String sql = "SELECT * FROM LECTURE_ACCESS_SUMMARY WHERE LEC_ID = ?";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, lecId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return summaryDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// 강의 Access List (verifiedOnly = true 이면 관리자가 확인한 것만)
	public List<LectureAccessDTO> findByLecture(Connection conn, int lecId, boolean verifiedOnly) throws SQLException {

		String sql = ACCESS_SELECT
				+ " WHERE A.LEC_ID = ? AND A.DEL_YN = 'N'"
				+ (verifiedOnly ? " AND A.VERIFY_YN = 'Y'" : "")
				+ " ORDER BY FIELD(A.ACC_TYPE, 'CAPTION', 'SIGN', 'AUDIO_DESC'), A.LANG_CODE";
		List<LectureAccessDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, lecId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(accessDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// 관리자 확인 대기 List (오래된 순, 삭제된 강의 제외)
	public List<LectureAccessDTO> findWaitList(Connection conn, int offset, int size) throws SQLException {

		String sql = ACCESS_SELECT
				+ " WHERE A.VERIFY_YN = 'N' AND A.DEL_YN = 'N' AND L.DEL_YN = 'N'"
				+ " ORDER BY A.ACC_ID LIMIT ? OFFSET ?";
		List<LectureAccessDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, size);
			ps.setInt(2, offset);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(accessDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// 관리자 확인 대기 Count
	public int countWait(Connection conn) throws SQLException {

		String sql = "SELECT COUNT(*) FROM LECTURE_ACCESS A JOIN LECTURE L ON L.LEC_ID = A.LEC_ID"
				+ " WHERE A.VERIFY_YN = 'N' AND A.DEL_YN = 'N' AND L.DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {

			rs.next();
			return rs.getInt(1);
		}
	}


	// AccId 조회
	public LectureAccessDTO findById(Connection conn, int accId) throws SQLException {

		String sql = ACCESS_SELECT + " WHERE A.ACC_ID = ? AND A.DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, accId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return accessDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// 강의 + 종류 + 언어로 조회 (uk_lecture_access 중복확인용, 삭제된 것 포함)
	public LectureAccessDTO findByKey(Connection conn, int lecId, AccessType type, AccessLang lang) throws SQLException {

		String sql = ACCESS_SELECT + " WHERE A.LEC_ID = ? AND A.ACC_TYPE = ? AND A.LANG_CODE = ?";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, lecId);
			ps.setString(2, type.name());
			ps.setString(3, lang.getCode());
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return accessDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// Access 등록 -> 새 번호 반환 (확인(Y)이면 확인일 = 지금)
	public int insert(Connection conn, LectureAccessDTO dto) throws SQLException {

		String sql = "INSERT INTO LECTURE_ACCESS (LEC_ID, ACC_TYPE, LANG_CODE, CAPTION_KIND, VERIFY_YN, VERIFY_USER, VERIFY_DATE)"
				+ " VALUES (?, ?, ?, ?, ?, ?, IF(? = 'Y', NOW(), NULL))";

		try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setInt(1, dto.getLecId());
			ps.setString(2, dto.getAccType().name());
			ps.setString(3, dto.getLangCode().getCode());
			setKind(ps, 4, dto.getCaptionKind());
			ps.setString(5, dto.getVerifyYn().name());
			ps.setString(6, dto.getVerifyUser());
			ps.setString(7, dto.getVerifyYn().name());
			ps.executeUpdate();

			try (ResultSet rs = ps.getGeneratedKeys()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// Access 소프트삭제 -> 새 값으로 활성화 (같은 강의·종류·언어를 다시 등록)
	public int restore(Connection conn, LectureAccessDTO dto) throws SQLException {

		String sql = "UPDATE LECTURE_ACCESS SET CAPTION_KIND = ?, VERIFY_YN = ?, VERIFY_USER = ?,"
				+ " VERIFY_DATE = IF(? = 'Y', NOW(), NULL), DEL_YN = 'N'"
				+ " WHERE ACC_ID = ? AND DEL_YN = 'Y'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			setKind(ps, 1, dto.getCaptionKind());
			ps.setString(2, dto.getVerifyYn().name());
			ps.setString(3, dto.getVerifyUser());
			ps.setString(4, dto.getVerifyYn().name());
			ps.setInt(5, dto.getAccId());
			return ps.executeUpdate();
		}
	}


	// 관리자 확인 / 확인 취소 (취소하면 확인한 관리자·날짜 비우기)
	public int updateVerify(Connection conn, int accId, YnType verifyYn, String adminId) throws SQLException {

		String sql = "UPDATE LECTURE_ACCESS SET VERIFY_YN = ?, VERIFY_USER = ?, VERIFY_DATE = IF(? = 'Y', NOW(), NULL)"
				+ " WHERE ACC_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, verifyYn.name());
			ps.setString(2, verifyYn == YnType.Y ? adminId : null);
			ps.setString(3, verifyYn.name());
			ps.setInt(4, accId);
			return ps.executeUpdate();
		}
	}


	// Access 소프트삭제
	public int delete(Connection conn, int accId) throws SQLException {

		String sql = "UPDATE LECTURE_ACCESS SET DEL_YN = 'Y' WHERE ACC_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, accId);
			return ps.executeUpdate();
		}
	}


	// 종류별 조건 (정해진 컬럼만 SQL에 붙이기)
	private String typeCondition(AccessType type) {
		if (type == null) return "";

		switch (type) {
		case CAPTION:
			return " AND S.CAPTION_YN = 'Y'";
		case SIGN:
			return " AND S.SIGN_YN = 'Y'";
		default:
			return " AND S.AUDIO_DESC_YN = 'Y'";
		}
	}

	// 자막 종류 ? 채우기 (null이면 setNull)
	private void setKind(PreparedStatement ps, int idx, CaptionKind kind) throws SQLException {
		if (kind == null) ps.setNull(idx, Types.VARCHAR);
		else ps.setString(idx, kind.name());
	}


	// LectureAccessDTO 변환 매퍼 (ACCESS_SELECT 기준)
	private LectureAccessDTO accessDtoMapper(ResultSet rs) throws SQLException {

		LectureAccessDTO dto = new LectureAccessDTO();

		dto.setAccId(rs.getInt("ACC_ID"));
		dto.setLecId(rs.getInt("LEC_ID"));
		dto.setVerifyUser(rs.getString("VERIFY_USER"));
		dto.setLectureTitle(rs.getString("LECTURE_TITLE"));

		// 문자열 -> ENUM값으로 변환 (언어는 소문자라 fromCode, 자막 종류는 null 가능)
		dto.setAccType(AccessType.valueOf(rs.getString("ACC_TYPE")));
		dto.setLangCode(AccessLang.fromCode(rs.getString("LANG_CODE")));
		String kind = rs.getString("CAPTION_KIND");
		dto.setCaptionKind(kind == null ? null : CaptionKind.valueOf(kind));
		dto.setVerifyYn(YnType.valueOf(rs.getString("VERIFY_YN")));
		dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));

		// DATETIME -> LocalDateTime으로 변환
		dto.setVerifyDate(rs.getObject("VERIFY_DATE", LocalDateTime.class));
		dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));

		return dto;
	}


	// AccessSummaryDTO 변환 매퍼 (뷰 컬럼 기준)
	private AccessSummaryDTO summaryDtoMapper(ResultSet rs) throws SQLException {

		AccessSummaryDTO dto = new AccessSummaryDTO();

		dto.setLecId(rs.getInt("LEC_ID"));
		dto.setCaptionLangs(rs.getString("CAPTION_LANGS"));

		// 문자열 -> ENUM값으로 변환
		dto.setCaptionYn(YnType.valueOf(rs.getString("CAPTION_YN")));
		dto.setCaptionKoYn(YnType.valueOf(rs.getString("CAPTION_KO_YN")));
		dto.setHumanCaptionYn(YnType.valueOf(rs.getString("HUMAN_CAPTION_YN")));
		dto.setSignYn(YnType.valueOf(rs.getString("SIGN_YN")));
		dto.setAudioDescYn(YnType.valueOf(rs.getString("AUDIO_DESC_YN")));

		return dto;
	}
}
