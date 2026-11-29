package com.modo.category.dto;

import java.time.LocalDateTime;

import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.YnType;

// 현호작성
// 학교,학년,과목 분류
public class CategoryDTO {
	
	private int catId;                        
	private SchoolLevel schoolLevel;          
	private Integer grade;
	private String subjectName;               // 과목명
	private YnType delYn;                     
	private LocalDateTime regDate;            
	private LocalDateTime modDate;            

	public CategoryDTO() {
	}

	public int getCatId() {
		return catId;
	}

	public void setCatId(int catId) {
		this.catId = catId;
	}

	public SchoolLevel getSchoolLevel() {
		return schoolLevel;
	}

	public void setSchoolLevel(SchoolLevel schoolLevel) {
		this.schoolLevel = schoolLevel;
	}

	public Integer getGrade() {
		return grade;
	}

	public void setGrade(Integer grade) {
		this.grade = grade;
	}

	public String getSubjectName() {
		return subjectName;
	}

	public void setSubjectName(String subjectName) {
		this.subjectName = subjectName;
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

	// View 표시용
	public String getFullName() {
		return toFullName(schoolLevel, grade, subjectName);
	}

	// 분류 이름 만드는 규칙 (LectureDTO, SuggestionDTO도 같이 사용)
	// 예 : 전체 / 전체 수학 / 초등학교 전체 과목 / 초등학교 3학년 수학
	public static String toFullName(SchoolLevel schoolLevel, Integer grade, String subjectName) {
		if (schoolLevel == null && subjectName == null) return "전체";

		String level   = (schoolLevel == null) ? "전체" : schoolLevel.getLabel();
		String g       = (grade == null) ? "" : " " + grade + "학년";
		String subject = (subjectName == null) ? " 전체 과목" : " " + subjectName;
		return level + g + subject;
	}


	@Override
	public String toString() {
		return "CategoryDTO [catId=" + catId + ", schoolLevel=" + schoolLevel
				+ ", grade=" + grade + ", subjectName=" + subjectName
				+ ", delYn=" + delYn + ", regDate=" + regDate + "]";
	}


}
