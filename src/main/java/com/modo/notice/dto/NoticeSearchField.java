package com.modo.notice.dto;

// 성환작성
// 공지 목록 검색 대상 (화면 select 값 -> DAO가 이 값에 따라 정해진 SQL 조각만 붙임)
public enum NoticeSearchField {

	TITLE("제목"),
	CONTENT("내용"),
	TITLE_CONTENT("제목+내용");

	private final String label;

	private NoticeSearchField(String label) {
		this.label = label;
	}

	public String getLabel() {
		return label;
	}

}
