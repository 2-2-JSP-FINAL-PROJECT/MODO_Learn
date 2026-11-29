package com.modo.a11y.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;

import com.modo.a11y.dto.A11ySettingDTO;
import com.modo.a11y.dto.FontSize;
import com.modo.access.dto.AccessLang;
import com.modo.common.enums.YnType;

// 현호작성
public class A11ySettingDAO {

	// 회원 Setting 조회 (설정한 적 없거나 초기화했으면 null)
	public A11ySettingDTO findByMember(Connection conn, String memberId) throws SQLException {

		String sql = "SELECT * FROM A11Y_SETTING WHERE MEMBER_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return settingDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// Setting 저장 (처음이면 INSERT, 있으면 UPDATE / 초기화했던 줄이면 다시 살리기)
	public int save(Connection conn, A11ySettingDTO dto) throws SQLException {

		String sql = "INSERT INTO A11Y_SETTING (MEMBER_ID, FONT_SIZE, CONTRAST_YN, TTS_YN, TTS_RATE,"
				+ " STOP_MOTION_YN, CAPTION_AUTO_YN, CAPTION_LANG) VALUES (?, ?, ?, ?, ?, ?, ?, ?)"
				+ " ON DUPLICATE KEY UPDATE FONT_SIZE = ?, CONTRAST_YN = ?, TTS_YN = ?, TTS_RATE = ?,"
				+ " STOP_MOTION_YN = ?, CAPTION_AUTO_YN = ?, CAPTION_LANG = ?, DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, dto.getMemberId());
			setValues(ps, 2, dto);          // INSERT 값  (2 ~ 8)
			setValues(ps, 9, dto);          // UPDATE 값  (9 ~ 15)
			return ps.executeUpdate();
		}
	}


	// Setting 소프트삭제 (기본값으로 초기화)
	public int delete(Connection conn, String memberId) throws SQLException {

		String sql = "UPDATE A11Y_SETTING SET DEL_YN = 'Y' WHERE MEMBER_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			return ps.executeUpdate();
		}
	}


	// 설정 값 ? 7개 채우기 (INSERT, UPDATE 같은 순서)
	private void setValues(PreparedStatement ps, int idx, A11ySettingDTO dto) throws SQLException {
		ps.setString(idx, dto.getFontSize().name());
		ps.setString(idx + 1, dto.getContrastYn().name());
		ps.setString(idx + 2, dto.getTtsYn().name());
		ps.setDouble(idx + 3, dto.getTtsRate());
		ps.setString(idx + 4, dto.getStopMotionYn().name());
		ps.setString(idx + 5, dto.getCaptionAutoYn().name());
		ps.setString(idx + 6, dto.getCaptionLang().getCode());
	}


	// A11ySettingDTO 변환 매퍼
	private A11ySettingDTO settingDtoMapper(ResultSet rs) throws SQLException {

		A11ySettingDTO dto = new A11ySettingDTO();

		dto.setMemberId(rs.getString("MEMBER_ID"));
		dto.setTtsRate(rs.getDouble("TTS_RATE"));

		// 문자열 -> ENUM값으로 변환 (자막 언어는 소문자라 fromCode)
		dto.setFontSize(FontSize.valueOf(rs.getString("FONT_SIZE")));
		dto.setContrastYn(YnType.valueOf(rs.getString("CONTRAST_YN")));
		dto.setTtsYn(YnType.valueOf(rs.getString("TTS_YN")));
		dto.setStopMotionYn(YnType.valueOf(rs.getString("STOP_MOTION_YN")));
		dto.setCaptionAutoYn(YnType.valueOf(rs.getString("CAPTION_AUTO_YN")));
		dto.setCaptionLang(AccessLang.fromCode(rs.getString("CAPTION_LANG")));
		dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));

		// DATETIME -> LocalDateTime으로 변환
		dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));

		return dto;
	}
}
