package com.modo.tag.dto;

import java.time.LocalDateTime;

import com.modo.common.enums.YnType;

// 현호작성
public class TagDTO {

	private int tagId;
	private String tagName;              // 태그명 (# 없이 저장)
	private YnType delYn;
	private LocalDateTime regDate;
	private LocalDateTime modDate;

	private int lectureCount;            // 태그가 붙은 강의 수 (관리자 목록에서만 채움)

	public TagDTO() {
	}

	public int getTagId() {
		return tagId;
	}

	public void setTagId(int tagId) {
		this.tagId = tagId;
	}

	public String getTagName() {
		return tagName;
	}

	public void setTagName(String tagName) {
		this.tagName = tagName;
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

	public int getLectureCount() {
		return lectureCount;
	}

	public void setLectureCount(int lectureCount) {
		this.lectureCount = lectureCount;
	}


	@Override
	public String toString() {
		return "TagDTO [tagId=" + tagId + ", tagName=" + tagName + ", delYn=" + delYn
				+ ", lectureCount=" + lectureCount + ", regDate=" + regDate + "]";
	}
}
