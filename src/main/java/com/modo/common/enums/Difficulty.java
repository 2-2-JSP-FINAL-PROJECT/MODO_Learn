package com.modo.common.enums;

//현호작성
//lecture 난이도 
public enum Difficulty {

	BASIC("기초"),
	NORMAL("보통"),
	ADVANCED("심화");

	private final String label;

	private Difficulty(String label) {
		this.label = label;
	}

	public String getLabel() {
		return label;
	}

}
