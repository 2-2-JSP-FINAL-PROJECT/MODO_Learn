package com.modo.suggestion.dto;

import java.time.LocalDateTime;

import com.modo.category.dto.CategoryDTO;
import com.modo.common.enums.Difficulty;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.YnType;

// 현호작성
public class SuggestionDTO {

	private int sugId;
	private String memberId;              // 추천한 회원
	private int catId;
	private String title;                 // 강의명
	private String sugUrl;                // 추천 링크
	private Difficulty difficulty;        // BASIC / NORMAL / ADVANCED
	private String tags;                  // 태그 (쉼표 구분, 예 : 개념,내신)
	private String reason;                // 추천 사유
	private SuggestionStatus sugStatus;   // WAIT / APPROVED / REJECTED
	private String rejectReason;          // 반려 사유
	private Integer lecId;                // 승인 후 등록된 강의 (null 가능)
	private LocalDateTime procDate;       // 처리일 (null 가능)
	private YnType captionYn;             // 자막 있음
	private YnType signYn;                // 수어 있음
	private YnType audioDescYn;           // 음성해설 있음
	private YnType delYn;
	private LocalDateTime regDate;
	private LocalDateTime modDate;

	private String writerName;            // 추천한 회원 이름
	private SchoolLevel schoolLevel;      // 분류 학교급 (null = 전체)
	private Integer grade;                // 분류 학년   (null = 전체)
	private String subjectName;           // 분류 과목   (null = 전체)

	public SuggestionDTO() {
	}

	public int getSugId() {
		return sugId;
	}

	public void setSugId(int sugId) {
		this.sugId = sugId;
	}

	public String getMemberId() {
		return memberId;
	}

	public void setMemberId(String memberId) {
		this.memberId = memberId;
	}

	public int getCatId() {
		return catId;
	}

	public void setCatId(int catId) {
		this.catId = catId;
	}

	public String getTitle() {
		return title;
	}

	public void setTitle(String title) {
		this.title = title;
	}

	public String getSugUrl() {
		return sugUrl;
	}

	public void setSugUrl(String sugUrl) {
		this.sugUrl = sugUrl;
	}

	public Difficulty getDifficulty() {
		return difficulty;
	}

	public void setDifficulty(Difficulty difficulty) {
		this.difficulty = difficulty;
	}

	public String getTags() {
		return tags;
	}

	public void setTags(String tags) {
		this.tags = tags;
	}

	public String getReason() {
		return reason;
	}

	public void setReason(String reason) {
		this.reason = reason;
	}

	public SuggestionStatus getSugStatus() {
		return sugStatus;
	}

	public void setSugStatus(SuggestionStatus sugStatus) {
		this.sugStatus = sugStatus;
	}

	public String getRejectReason() {
		return rejectReason;
	}

	public void setRejectReason(String rejectReason) {
		this.rejectReason = rejectReason;
	}

	public Integer getLecId() {
		return lecId;
	}

	public void setLecId(Integer lecId) {
		this.lecId = lecId;
	}

	public LocalDateTime getProcDate() {
		return procDate;
	}

	public void setProcDate(LocalDateTime procDate) {
		this.procDate = procDate;
	}

	public YnType getCaptionYn() {
		return captionYn;
	}

	public void setCaptionYn(YnType captionYn) {
		this.captionYn = captionYn;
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

	public String getWriterName() {
		return writerName;
	}

	public void setWriterName(String writerName) {
		this.writerName = writerName;
	}

	public SchoolLevel getSchoolLevel() {
		return schoolLevel;
	}

	public void setSchoolLevel(SchoolLevel schoolLevel) {
		this.schoolLevel = schoolLevel;
	}

	public Integer getGrade() {
		return grade;
	}

	public void setGrade(Integer grade) {
		this.grade = grade;
	}

	public String getSubjectName() {
		return subjectName;
	}

	public void setSubjectName(String subjectName) {
		this.subjectName = subjectName;
	}

	// 검토 대기 중인지 (대기일 때만 수정·삭제·승인·반려 가능)
	public boolean isWaiting() {
		return sugStatus == SuggestionStatus.WAIT;
	}

	// 표시용
	public String getCategoryName() {
		return CategoryDTO.toFullName(schoolLevel, grade, subjectName);
	}


	@Override
	public String toString() {
		return "SuggestionDTO [sugId=" + sugId + ", memberId=" + memberId + ", catId=" + catId
				+ ", title=" + title + ", sugStatus=" + sugStatus + ", lecId=" + lecId
				+ ", delYn=" + delYn + ", regDate=" + regDate + "]";
	}
}
