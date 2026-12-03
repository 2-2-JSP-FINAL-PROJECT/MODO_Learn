package com.modo.access.dto;

// 현호작성
// 강의 접근성 종류 (lecture_access.acc_type / DB는 check)
public enum AccessType {

	CAPTION("자막"),
	SIGN("수어"),
	AUDIO_DESC("음성해설");

	private final String label;

	private AccessType(String label) {
		this.label = label;
	}

	public String getLabel() {
		return label;
	}

}
