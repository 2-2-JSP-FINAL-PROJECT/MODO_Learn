package com.modo.favorite.dto;

import java.time.LocalDateTime;

import com.modo.common.enums.YnType;

// 현호작성
public class FavoriteFolderDTO {

	private int folderId;
	private String memberId;
	private String folderName;            // 폴더명
	private YnType defaultYn;             // 기본 폴더 여부 (회원당 1개, 이름 변경·삭제 불가)
	private YnType delYn;
	private LocalDateTime regDate;
	private LocalDateTime modDate;

	private int lectureCount;             // 폴더 안 찜 강의 수 (폴더 목록에서만 채움)

	public FavoriteFolderDTO() {
	}

	public int getFolderId() {
		return folderId;
	}

	public void setFolderId(int folderId) {
		this.folderId = folderId;
	}

	public String getMemberId() {
		return memberId;
	}

	public void setMemberId(String memberId) {
		this.memberId = memberId;
	}

	public String getFolderName() {
		return folderName;
	}

	public void setFolderName(String folderName) {
		this.folderName = folderName;
	}

	public YnType getDefaultYn() {
		return defaultYn;
	}

	public void setDefaultYn(YnType defaultYn) {
		this.defaultYn = defaultYn;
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

	// 기본 폴더인지
	public boolean isDefaultFolder() {
		return defaultYn == YnType.Y;
	}


	@Override
	public String toString() {
		return "FavoriteFolderDTO [folderId=" + folderId + ", memberId=" + memberId
				+ ", folderName=" + folderName + ", defaultYn=" + defaultYn
				+ ", lectureCount=" + lectureCount + ", delYn=" + delYn + "]";
	}
}
