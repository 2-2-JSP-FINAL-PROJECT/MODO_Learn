package com.modo.lecture.dto;

// 현호작성
// 강의 검색 범위 (헤더 통합검색 select)
public enum SearchScope {

	ALL("전체"),          // 강의명 또는 태그
	TITLE("강의명"),
	TAG("태그");

	private final String label;

	private SearchScope(String label) {
		this.label = label;
	}

	public String getLabel() {
		return label;
	}

}
