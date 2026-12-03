package com.modo.common.enums;

//현호작성
//lecture 출처 
public enum SourceType {

	EBS("EBS"),
	YOUTUBE("유튜브"),
	KMOOC("K-MOOC"),
	OWN("자체제작"),
	ETC("기타");

	private final String label;

	private SourceType(String label) {
		this.label = label;
	}

	public String getLabel() {
		return label;
	}

}
