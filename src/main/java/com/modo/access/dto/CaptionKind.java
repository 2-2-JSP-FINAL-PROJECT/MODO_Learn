package com.modo.access.dto;

// 현호작성
public enum CaptionKind {

	HUMAN("사람이 단 자막"),
	AUTO("자동 생성 자막");

	private final String label;

	private CaptionKind(String label) {
		this.label = label;
	}

	public String getLabel() {
		return label;
	}

}
