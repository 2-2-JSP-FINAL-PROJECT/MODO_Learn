package com.modo.access.dto;

import java.util.ArrayList;
import java.util.List;

import com.modo.common.enums.YnType;
import com.modo.lecture.dto.LectureDTO;

// 현호작성
public class AccessSummaryDTO {

	private int lecId;
	private YnType captionYn;             // 자막 있음
	private YnType captionKoYn;           // 한국어 자막 있음
	private YnType humanCaptionYn;        // 사람이 단 자막 있음
	private YnType signYn;                // 수어 있음
	private YnType audioDescYn;           // 음성해설 있음
	private String captionLangs;          // 자막 언어 (없으면 null)

	private LectureDTO lecture;           // 강의 정보 (자막·수어 강의 목록에서만 채움)

	public AccessSummaryDTO() {
	}

	public int getLecId() {
		return lecId;
	}

	public void setLecId(int lecId) {
		this.lecId = lecId;
	}

	public YnType getCaptionYn() {
		return captionYn;
	}

	public void setCaptionYn(YnType captionYn) {
		this.captionYn = captionYn;
	}

	public YnType getCaptionKoYn() {
		return captionKoYn;
	}

	public void setCaptionKoYn(YnType captionKoYn) {
		this.captionKoYn = captionKoYn;
	}

	public YnType getHumanCaptionYn() {
		return humanCaptionYn;
	}

	public void setHumanCaptionYn(YnType humanCaptionYn) {
		this.humanCaptionYn = humanCaptionYn;
	}

	public YnType getSignYn() {
		return signYn;
	}

	public void setSignYn(YnType signYn) {
		this.signYn = signYn;
	}

	public YnType getAudioDescYn() {
		return audioDescYn;
	}

	public void setAudioDescYn(YnType audioDescYn) {
		this.audioDescYn = audioDescYn;
	}

	public String getCaptionLangs() {
		return captionLangs;
	}

	public void setCaptionLangs(String captionLangs) {
		this.captionLangs = captionLangs;
	}

	public LectureDTO getLecture() {
		return lecture;
	}

	public void setLecture(LectureDTO lecture) {
		this.lecture = lecture;
	}

	// 뱃지가 하나라도 있는지
	public boolean hasAny() {
		return captionYn == YnType.Y || signYn == YnType.Y || audioDescYn == YnType.Y;
	}

	// 자막 언어 이름 (예 : en,ko -> [영어, 한국어])
	public List<String> getCaptionLangLabels() {
		List<String> list = new ArrayList<>();
		if (captionLangs == null) return list;

		for (String code : captionLangs.split(",")) {
			AccessLang lang = AccessLang.fromCode(code);
			if (lang != null) list.add(lang.getLabel());
		}
		return list;
	}


	@Override
	public String toString() {
		return "AccessSummaryDTO [lecId=" + lecId + ", captionYn=" + captionYn + ", signYn=" + signYn
				+ ", audioDescYn=" + audioDescYn + ", captionLangs=" + captionLangs + "]";
	}
}
