package com.modo.access.dto;

// 현호작성
public enum AccessLang {

	KO("ko", "한국어"),
	EN("en", "영어"),
	VI("vi", "베트남어"),
	ZH("zh", "중국어"),
	JA("ja", "일본어"),
	KSL("ksl", "한국수어");

	private final String code;
	private final String label;

	private AccessLang(String code, String label) {
		this.code = code;
		this.label = label;
	}

	public String getCode() {
		return code;
	}

	public String getLabel() {
		return label;
	}

	// DB 값(ko) -> ENUM (없는 값이면 null)
	public static AccessLang fromCode(String code) {
		for (AccessLang lang : values()) {
			if (lang.code.equals(code)) return lang;
		}
		return null;
	}

}
