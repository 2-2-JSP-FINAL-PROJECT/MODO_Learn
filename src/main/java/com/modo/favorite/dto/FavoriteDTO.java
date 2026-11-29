package com.modo.favorite.dto;

import java.time.LocalDateTime;

import com.modo.common.enums.YnType;
import com.modo.lecture.dto.LectureDTO;

// 현호작성
public class FavoriteDTO {

	private String memberId;
	private int lecId;
	private int folderId;                 // 찜 폴더
	private YnType delYn;                 // Y = 찜 해제
	private LocalDateTime regDate;        // 찜한 날
	private LocalDateTime modDate;

	private LectureDTO lecture;           // 찜한 강의 정보 (목록에서만 채움)

	public FavoriteDTO() {
	}

	public String getMemberId() {
		return memberId;
	}

	public void setMemberId(String memberId) {
		this.memberId = memberId;
	}

	public int getLecId() {
		return lecId;
	}

	public void setLecId(int lecId) {
		this.lecId = lecId;
	}

	public int getFolderId() {
		return folderId;
	}

	public void setFolderId(int folderId) {
		this.folderId = folderId;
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

	public LectureDTO getLecture() {
		return lecture;
	}

	public void setLecture(LectureDTO lecture) {
		this.lecture = lecture;
	}


	@Override
	public String toString() {
		return "FavoriteDTO [memberId=" + memberId + ", lecId=" + lecId + ", folderId=" + folderId
				+ ", delYn=" + delYn + ", regDate=" + regDate + "]";
	}
}
