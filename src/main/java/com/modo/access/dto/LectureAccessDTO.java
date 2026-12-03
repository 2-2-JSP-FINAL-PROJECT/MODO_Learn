package com.modo.access.dto;

import java.time.LocalDateTime;

import com.modo.common.enums.YnType;

// 현호작성
public class LectureAccessDTO {

	private int accId;
	private int lecId;
	private AccessType accType;           // CAPTION / SIGN / AUDIO_DESC
	private AccessLang langCode;          // ko·en·vi·zh·ja / 수어 ksl
	private CaptionKind captionKind;      // HUMAN / AUTO (자막일 때만, 나머지 null)
	private YnType verifyYn;              // 관리자 확인 여부 (Y만 뱃지 표시)
	private String verifyUser;            // 확인한 관리자 (null 가능)
	private LocalDateTime verifyDate;     // 확인한 날 (null 가능)
	private YnType delYn;
	private LocalDateTime regDate;
	private LocalDateTime modDate;

	private String lectureTitle;          // 강의명 (관리자 확인 대기 목록용)

	public LectureAccessDTO() {
	}

	public int getAccId() {
		return accId;
	}

	public void setAccId(int accId) {
		this.accId = accId;
	}

	public int getLecId() {
		return lecId;
	}

	public void setLecId(int lecId) {
		this.lecId = lecId;
	}

	public AccessType getAccType() {
		return accType;
	}

	public void setAccType(AccessType accType) {
		this.accType = accType;
	}

	public AccessLang getLangCode() {
		return langCode;
	}

	public void setLangCode(AccessLang langCode) {
		this.langCode = langCode;
	}

	public CaptionKind getCaptionKind() {
		return captionKind;
	}

	public void setCaptionKind(CaptionKind captionKind) {
		this.captionKind = captionKind;
	}

	public YnType getVerifyYn() {
		return verifyYn;
	}

	public void setVerifyYn(YnType verifyYn) {
		this.verifyYn = verifyYn;
	}

	public String getVerifyUser() {
		return verifyUser;
	}

	public void setVerifyUser(String verifyUser) {
		this.verifyUser = verifyUser;
	}

	public LocalDateTime getVerifyDate() {
		return verifyDate;
	}

	public void setVerifyDate(LocalDateTime verifyDate) {
		this.verifyDate = verifyDate;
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

	public String getLectureTitle() {
		return lectureTitle;
	}

	public void setLectureTitle(String lectureTitle) {
		this.lectureTitle = lectureTitle;
	}

	// 표시용 (예 : 한국어 자막 (사람이 단 자막) / 한국수어 / 한국어 음성해설)
	public String getDisplayName() {
		if (accType == AccessType.SIGN) return langCode.getLabel();

		String name = langCode.getLabel() + " " + accType.getLabel();
		if (captionKind != null) name += " (" + captionKind.getLabel() + ")";
		return name;
	}


	@Override
	public String toString() {
		return "LectureAccessDTO [accId=" + accId + ", lecId=" + lecId + ", accType=" + accType
				+ ", langCode=" + langCode + ", captionKind=" + captionKind + ", verifyYn=" + verifyYn
				+ ", delYn=" + delYn + "]";
	}
}
