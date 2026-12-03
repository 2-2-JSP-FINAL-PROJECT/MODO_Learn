package com.modo.a11y.dto;

// 현호작성
// KWCAG 2.2 4대 원칙 (a11y_guide.principle / DB는 check)
// DB 값이 한글이라 valueOf 대신 fromLabel 사용
public enum Principle {

	PERCEIVABLE("인식의 용이성"),
	OPERABLE("운용의 용이성"),
	UNDERSTANDABLE("이해의 용이성"),
	ROBUST("견고성");

	private final String label;

	private Principle(String label) {
		this.label = label;
	}

	public String getLabel() {
		return label;
	}

	// DB 값(인식의 용이성) -> ENUM (없는 값이면 null)
	public static Principle fromLabel(String label) {
		for (Principle p : values()) {
			if (p.label.equals(label)) return p;
		}
		return null;
	}

}
