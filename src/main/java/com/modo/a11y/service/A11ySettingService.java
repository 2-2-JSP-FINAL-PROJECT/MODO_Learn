package com.modo.a11y.service;

import java.sql.Connection;
import java.sql.SQLException;

import com.modo.a11y.dao.A11ySettingDAO;
import com.modo.a11y.dto.A11ySettingDTO;
import com.modo.a11y.dto.FontSize;
import com.modo.access.dto.AccessLang;
import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.common.util.DBUtil;

// 현호작성
// 로그인 회원 본인 설정만 RU (비회원은 헤더 JS가 localStorage에 저장)
public class A11ySettingService {

	private final A11ySettingDAO settingDAO = new A11ySettingDAO();


	// 회원 Setting 조회 (설정한 적 없으면 기본값 -> null 아님)
	public A11ySettingDTO getSetting(String memberId) {

		try (Connection conn = DBUtil.getConnection()) {
			A11ySettingDTO dto = settingDAO.findByMember(conn, memberId);
			return (dto == null) ? A11ySettingDTO.defaults(memberId) : dto;

		} catch (SQLException e) {
			throw new ModoException("접근성 설정 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Setting 저장 -> 저장된 값 반환 (세션에 다시 올리기용)
	public A11ySettingDTO save(A11ySettingDTO dto) {
		prepare(dto);

		try (Connection conn = DBUtil.getConnection()) {
			settingDAO.save(conn, dto);
			return dto;

		} catch (SQLException e) {
			throw new ModoException("접근성 설정 저장 중 오류가 발생했습니다.", e);
		}
	}


	// 헤더 버튼(글자 크기·고대비)만 바꾸기 -> 나머지 설정은 그대로
	public A11ySettingDTO saveQuick(String memberId, FontSize fontSize, YnType contrastYn) {
		A11ySettingDTO dto = getSetting(memberId);

		if (fontSize != null) dto.setFontSize(fontSize);
		if (contrastYn != null) dto.setContrastYn(contrastYn);

		return save(dto);
	}


	// Setting 초기화 (기본값으로) -> 기본값 반환
	public A11ySettingDTO reset(String memberId) {

		try (Connection conn = DBUtil.getConnection()) {
			settingDAO.delete(conn, memberId);
			return A11ySettingDTO.defaults(memberId);

		} catch (SQLException e) {
			throw new ModoException("접근성 설정 초기화 중 오류가 발생했습니다.", e);
		}
	}


	// 저장 값 확인 + 빈 값은 기본값 (DB check와 같은 규칙)
	private void prepare(A11ySettingDTO dto) {
		A11ySettingDTO base = A11ySettingDTO.defaults(dto.getMemberId());

		if (dto.getFontSize() == null) dto.setFontSize(base.getFontSize());
		if (dto.getContrastYn() == null) dto.setContrastYn(base.getContrastYn());
		if (dto.getTtsYn() == null) dto.setTtsYn(base.getTtsYn());
		if (dto.getStopMotionYn() == null) dto.setStopMotionYn(base.getStopMotionYn());
		if (dto.getCaptionAutoYn() == null) dto.setCaptionAutoYn(base.getCaptionAutoYn());
		if (dto.getCaptionLang() == null) dto.setCaptionLang(base.getCaptionLang());

		// 읽기 속도 0.5 ~ 2.0배, 소수 한 자리 (DECIMAL(2,1))
		double rate = Math.round(dto.getTtsRate() * 10) / 10.0;
		if (rate < 0.5 || rate > 2.0) {
			throw new ModoException("읽기 속도는 0.5배 ~ 2.0배 사이로 선택해주세요.");
		}
		dto.setTtsRate(rate);

		// 수어(ksl)는 자막 언어가 아님
		if (dto.getCaptionLang() == AccessLang.KSL) {
			throw new ModoException("자막 언어를 다시 선택해주세요.");
		}
	}
}
