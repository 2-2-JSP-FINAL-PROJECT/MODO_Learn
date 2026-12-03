package com.modo.suggestion.dto;

// 현호작성
// 강의 추천 처리 상태 (suggestion.sug_status / DB는 check)
public enum SuggestionStatus {

	WAIT("검토 대기"),
	APPROVED("승인"),
	REJECTED("반려");

	private final String label;

	private SuggestionStatus(String label) {
		this.label = label;
	}

	public String getLabel() {
		return label;
	}

}
