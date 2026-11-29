package com.modo.a11y.dto;

import java.time.LocalDate;
import java.time.LocalDateTime;

import com.modo.common.enums.YnType;

// 현호작성
public class A11yCheckDTO {

	private int checkId;
	private String itemCode;              // 점검 항목 (a11y_guide)
	private String pageId;                // 점검한 화면 ID (예 : UI-01)
	private CheckResult checkResult;      // PASS / FAIL / NA
	private String toolName;              // 점검 방법 (NVDA, 내레이터, 키보드, Lighthouse, 눈으로 확인)
	private String memo;                  // 미흡한 내용과 고친 내용 (null 가능, 미흡이면 필수)
	private String checkUser;             // 점검한 사람
	private LocalDate checkDay;           // 점검한 날
	private YnType delYn;
	private LocalDateTime regDate;
	private LocalDateTime modDate;

	private String itemName;              // 검사 항목 이름 (목록용)
	private Principle principle;          // 원칙 (목록용)
	private String checkUserName;         // 점검한 사람 이름 (목록용)

	public A11yCheckDTO() {
	}

	public int getCheckId() {
		return checkId;
	}

	public void setCheckId(int checkId) {
		this.checkId = checkId;
	}

	public String getItemCode() {
		return itemCode;
	}

	public void setItemCode(String itemCode) {
		this.itemCode = itemCode;
	}

	public String getPageId() {
		return pageId;
	}

	public void setPageId(String pageId) {
		this.pageId = pageId;
	}

	public CheckResult getCheckResult() {
		return checkResult;
	}

	public void setCheckResult(CheckResult checkResult) {
		this.checkResult = checkResult;
	}

	public String getToolName() {
		return toolName;
	}

	public void setToolName(String toolName) {
		this.toolName = toolName;
	}

	public String getMemo() {
		return memo;
	}

	public void setMemo(String memo) {
		this.memo = memo;
	}

	public String getCheckUser() {
		return checkUser;
	}

	public void setCheckUser(String checkUser) {
		this.checkUser = checkUser;
	}

	public LocalDate getCheckDay() {
		return checkDay;
	}

	public void setCheckDay(LocalDate checkDay) {
		this.checkDay = checkDay;
	}

	public YnType getDelYn() {
		return delYn;
	}

	public void setDelYn(YnType delYn) {
		this.delYn = delYn;
	}

	public LocalDateTime getRegDate() {
		return regDate;
	}

	public void setRegDate(LocalDateTime regDate) {
		this.regDate = regDate;
	}

	public LocalDateTime getModDate() {
		return modDate;
	}

	public void setModDate(LocalDateTime modDate) {
		this.modDate = modDate;
	}

	public String getItemName() {
		return itemName;
	}

	public void setItemName(String itemName) {
		this.itemName = itemName;
	}

	public Principle getPrinciple() {
		return principle;
	}

	public void setPrinciple(Principle principle) {
		this.principle = principle;
	}

	public String getCheckUserName() {
		return checkUserName;
	}

	public void setCheckUserName(String checkUserName) {
		this.checkUserName = checkUserName;
	}


	@Override
	public String toString() {
		return "A11yCheckDTO [checkId=" + checkId + ", itemCode=" + itemCode + ", pageId=" + pageId
				+ ", checkResult=" + checkResult + ", toolName=" + toolName + ", checkDay=" + checkDay + "]";
	}
}
