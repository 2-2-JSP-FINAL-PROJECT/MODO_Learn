package com.modo.a11y.dto;

import java.time.LocalDate;
import java.time.LocalDateTime;

import com.modo.common.enums.YnType;

// 현호작성
public class A11yGuideDTO {

	private String itemCode;              // 항목 번호 (예 : 5.1.1)
	private Principle principle;          // 4대 원칙
	private String itemName;              // 검사 항목 이름
	private String applyMethod;           // 모두의 강의실 적용 방법
	private String pageIds;               // 주로 해당하는 화면 ID (null 가능)
	private YnType delYn;
	private LocalDateTime regDate;
	private LocalDateTime modDate;

	private int passCount;                // 통과 기록 수 (목록에서만 채움)
	private int failCount;                // 미흡 기록 수
	private int naCount;                  // 해당 없음 기록 수
	private LocalDate lastCheckDay;       // 마지막 점검일 (점검 안 했으면 null)

	public A11yGuideDTO() {
	}

	public String getItemCode() {
		return itemCode;
	}

	public void setItemCode(String itemCode) {
		this.itemCode = itemCode;
	}

	public Principle getPrinciple() {
		return principle;
	}

	public void setPrinciple(Principle principle) {
		this.principle = principle;
	}

	public String getItemName() {
		return itemName;
	}

	public void setItemName(String itemName) {
		this.itemName = itemName;
	}

	public String getApplyMethod() {
		return applyMethod;
	}

	public void setApplyMethod(String applyMethod) {
		this.applyMethod = applyMethod;
	}

	public String getPageIds() {
		return pageIds;
	}

	public void setPageIds(String pageIds) {
		this.pageIds = pageIds;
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

	public int getPassCount() {
		return passCount;
	}

	public void setPassCount(int passCount) {
		this.passCount = passCount;
	}

	public int getFailCount() {
		return failCount;
	}

	public void setFailCount(int failCount) {
		this.failCount = failCount;
	}

	public int getNaCount() {
		return naCount;
	}

	public void setNaCount(int naCount) {
		this.naCount = naCount;
	}

	public LocalDate getLastCheckDay() {
		return lastCheckDay;
	}

	public void setLastCheckDay(LocalDate lastCheckDay) {
		this.lastCheckDay = lastCheckDay;
	}

	// 점검한 적 있는지
	public boolean isChecked() {
		return passCount + failCount + naCount > 0;
	}


	@Override
	public String toString() {
		return "A11yGuideDTO [itemCode=" + itemCode + ", principle=" + principle + ", itemName=" + itemName
				+ ", pass=" + passCount + ", fail=" + failCount + ", na=" + naCount + "]";
	}
}
