package com.modo.a11y.dto;

import java.time.LocalDateTime;

import com.modo.access.dto.AccessLang;
import com.modo.common.enums.YnType;

// 현호작성
public class A11ySettingDTO {

	private String memberId;
	private FontSize fontSize;            // NORMAL / LARGE / XLARGE
	private YnType contrastYn;            // 고대비 모드
	private YnType ttsYn;                 // 읽어주기 버튼 표시
	private double ttsRate;               // 읽기 속도 (0.5 ~ 2.0배)
	private YnType stopMotionYn;          // 배너 자동 넘김·움직이는 효과 끄기
	private YnType captionAutoYn;         // 자막 있는 강의는 자막 켠 채로 재생
	private AccessLang captionLang;       // 먼저 켤 자막 언어
	private YnType delYn;
	private LocalDateTime regDate;
	private LocalDateTime modDate;

	public A11ySettingDTO() {
	}

	// 기본값 (DB DEFAULT와 같게, 설정한 적 없는 회원)
	public static A11ySettingDTO defaults(String memberId) {
		A11ySettingDTO dto = new A11ySettingDTO();
		dto.setMemberId(memberId);
		dto.setFontSize(FontSize.NORMAL);
		dto.setContrastYn(YnType.N);
		dto.setTtsYn(YnType.Y);
		dto.setTtsRate(1.0);
		dto.setStopMotionYn(YnType.N);
		dto.setCaptionAutoYn(YnType.N);
		dto.setCaptionLang(AccessLang.KO);
		dto.setDelYn(YnType.N);
		return dto;
	}

	public String getMemberId() {
		return memberId;
	}

	public void setMemberId(String memberId) {
		this.memberId = memberId;
	}

	public FontSize getFontSize() {
		return fontSize;
	}

	public void setFontSize(FontSize fontSize) {
		this.fontSize = fontSize;
	}

	public YnType getContrastYn() {
		return contrastYn;
	}

	public void setContrastYn(YnType contrastYn) {
		this.contrastYn = contrastYn;
	}

	public YnType getTtsYn() {
		return ttsYn;
	}

	public void setTtsYn(YnType ttsYn) {
		this.ttsYn = ttsYn;
	}

	public double getTtsRate() {
		return ttsRate;
	}

	public void setTtsRate(double ttsRate) {
		this.ttsRate = ttsRate;
	}

	public YnType getStopMotionYn() {
		return stopMotionYn;
	}

	public void setStopMotionYn(YnType stopMotionYn) {
		this.stopMotionYn = stopMotionYn;
	}

	public YnType getCaptionAutoYn() {
		return captionAutoYn;
	}

	public void setCaptionAutoYn(YnType captionAutoYn) {
		this.captionAutoYn = captionAutoYn;
	}

	public AccessLang getCaptionLang() {
		return captionLang;
	}

	public void setCaptionLang(AccessLang captionLang) {
		this.captionLang = captionLang;
	}

	public YnType getDelYn() {
		return delYn;
	}

	public void setDelYn(YnType delYn) {
		this.delYn = delYn;
	}

	public LocalDateTime getRegDate() {
		return regDate;
	}

	public void setRegDate(LocalDateTime regDate) {
		this.regDate = regDate;
	}

	public LocalDateTime getModDate() {
		return modDate;
	}

	public void setModDate(LocalDateTime modDate) {
		this.modDate = modDate;
	}

	// 헤더 <html class="..."> 에 넣을 값 (common.css : font-large, font-xlarge, high-contrast, stop-motion)
	public String getHtmlClass() {
		StringBuilder sb = new StringBuilder();

		if (fontSize != null && fontSize != FontSize.NORMAL) sb.append("font-").append(fontSize.getCssName());
		if (contrastYn == YnType.Y) sb.append(sb.length() > 0 ? " " : "").append("high-contrast");
		if (stopMotionYn == YnType.Y) sb.append(sb.length() > 0 ? " " : "").append("stop-motion");

		return sb.toString();
	}


	@Override
	public String toString() {
		return "A11ySettingDTO [memberId=" + memberId + ", fontSize=" + fontSize + ", contrastYn=" + contrastYn
				+ ", ttsYn=" + ttsYn + ", ttsRate=" + ttsRate + ", stopMotionYn=" + stopMotionYn
				+ ", captionAutoYn=" + captionAutoYn + ", captionLang=" + captionLang + "]";
	}
}
