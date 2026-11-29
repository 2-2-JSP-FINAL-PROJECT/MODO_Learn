package com.modo.a11y.dto;

// 현호작성
// 접근성 점검 결과 (a11y_check.check_result / DB는 check)
public enum CheckResult {

	PASS("통과"),
	FAIL("미흡"),
	NA("해당 없음");

	private final String label;

	private CheckResult(String label) {
		this.label = label;
	}

	public String getLabel() {
		return label;
	}

}
