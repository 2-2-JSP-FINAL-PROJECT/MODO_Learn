package com.modo.a11y.dto;

// 현호작성
// 글자 크기 (a11y_setting.font_size / DB는 check)
public enum FontSize {

	NORMAL("보통", "normal"),
	LARGE("크게", "large"),
	XLARGE("아주 크게", "xlarge");

	private final String label;
	private final String cssName;        // 헤더 JS에서 쓰는 이름

	private FontSize(String label, String cssName) {
		this.label = label;
		this.cssName = cssName;
	}

	public String getLabel() {
		return label;
	}

	public String getCssName() {
		return cssName;
	}

	// JS 이름(large) -> ENUM (없는 값이면 null)
	public static FontSize fromCssName(String cssName) {
		for (FontSize size : values()) {
			if (size.cssName.equals(cssName)) return size;
		}
		return null;
	}

}
