package com.modo.a11y.dto;

// 현호작성
// 원칙별 점검 통계 (관리자 화면, 발표 자료 근거)
public class PrincipleStatDTO {

	private Principle principle;
	private int itemCount;                // 원칙에 속한 검사 항목 수
	private int checkedItemCount;         // 한 번이라도 점검한 항목 수
	private int passCount;                // 통과 기록 수
	private int failCount;                // 미흡 기록 수
	private int naCount;                  // 해당 없음 기록 수

	public PrincipleStatDTO() {
	}

	public Principle getPrinciple() {
		return principle;
	}

	public void setPrinciple(Principle principle) {
		this.principle = principle;
	}

	public int getItemCount() {
		return itemCount;
	}

	public void setItemCount(int itemCount) {
		this.itemCount = itemCount;
	}

	public int getCheckedItemCount() {
		return checkedItemCount;
	}

	public void setCheckedItemCount(int checkedItemCount) {
		this.checkedItemCount = checkedItemCount;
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

	// 통과율 % (통과 / (통과 + 미흡), 해당 없음은 빼고 계산 / 점검 기록 없으면 0)
	public int getPassRate() {
		int total = passCount + failCount;
		return total == 0 ? 0 : (int) Math.round(passCount * 100.0 / total);
	}


	@Override
	public String toString() {
		return "PrincipleStatDTO [principle=" + principle + ", itemCount=" + itemCount + ", checked=" + checkedItemCount
				+ ", pass=" + passCount + ", fail=" + failCount + ", na=" + naCount + ", passRate=" + getPassRate() + "]";
	}
}
