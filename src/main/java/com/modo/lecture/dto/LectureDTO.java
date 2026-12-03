package com.modo.lecture.dto;

import java.time.LocalDateTime;

import com.modo.category.dto.CategoryDTO;
import com.modo.common.enums.Difficulty;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.SourceType;
import com.modo.common.enums.YnType;

//현호작성
public class LectureDTO {

	// lecture 테이블
	private int lecId;                     
	private int catId;                     
	private String title;                  // 강의명
	private String teacher;                // 강사명 (null 가능)
	private SourceType sourceType;         // EBS / YOUTUBE / KMOOC / OWN / ETC
	private String lecUrl;                 // 원본 강의 링크
	private String videoId;                // 유튜브 영상 ID (null 가능)
	private String intro;                  // 강의 소개 (null 가능)
	private Difficulty difficulty;         // BASIC / NORMAL / ADVANCED
	private YnType ownYn;                  // 자체제작 여부
	private YnType hideYn;                 // 숨김 여부 (신고 처리)
	private int viewCount;                 // 조회수
	private String regUser;                // 등록한 회원 (null 가능)
	private YnType delYn;                  
	private LocalDateTime regDate;
	private LocalDateTime modDate;


	private SchoolLevel schoolLevel;       // 분류 학교급 (null = 전체)
	private Integer grade;                 // 분류 학년   (null = 전체)
	private String subjectName;            // 분류 과목   (null = 전체)
	private double avgRating;              // 평균 별점 (리뷰 없으면 0)
	private int reviewCount;               // 리뷰 수
	private YnType hotYn;                  // 인기 뱃지 (조회수 100 이상 + 별점 4.0 이상)
	private YnType newYn;                  // NEW 뱃지 (등록 7일 이내)

	public LectureDTO() {
	}

	public int getLecId() {
		return lecId;
	}

	public void setLecId(int lecId) {
		this.lecId = lecId;
	}

	public int getCatId() {
		return catId;
	}

	public void setCatId(int catId) {
		this.catId = catId;
	}

	public String getTitle() {
		return title;
	}

	public void setTitle(String title) {
		this.title = title;
	}

	public String getTeacher() {
		return teacher;
	}

	public void setTeacher(String teacher) {
		this.teacher = teacher;
	}

	public SourceType getSourceType() {
		return sourceType;
	}

	public void setSourceType(SourceType sourceType) {
		this.sourceType = sourceType;
	}

	public String getLecUrl() {
		return lecUrl;
	}

	public void setLecUrl(String lecUrl) {
		this.lecUrl = lecUrl;
	}

	public String getVideoId() {
		return videoId;
	}

	public void setVideoId(String videoId) {
		this.videoId = videoId;
	}

	public String getIntro() {
		return intro;
	}

	public void setIntro(String intro) {
		this.intro = intro;
	}

	public Difficulty getDifficulty() {
		return difficulty;
	}

	public void setDifficulty(Difficulty difficulty) {
		this.difficulty = difficulty;
	}

	public YnType getOwnYn() {
		return ownYn;
	}

	public void setOwnYn(YnType ownYn) {
		this.ownYn = ownYn;
	}

	public YnType getHideYn() {
		return hideYn;
	}

	public void setHideYn(YnType hideYn) {
		this.hideYn = hideYn;
	}

	public int getViewCount() {
		return viewCount;
	}

	public void setViewCount(int viewCount) {
		this.viewCount = viewCount;
	}

	public String getRegUser() {
		return regUser;
	}

	public void setRegUser(String regUser) {
		this.regUser = regUser;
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

	public double getAvgRating() {
		return avgRating;
	}

	public void setAvgRating(double avgRating) {
		this.avgRating = avgRating;
	}

	public int getReviewCount() {
		return reviewCount;
	}

	public void setReviewCount(int reviewCount) {
		this.reviewCount = reviewCount;
	}

	public YnType getHotYn() {
		return hotYn;
	}

	public void setHotYn(YnType hotYn) {
		this.hotYn = hotYn;
	}

	public YnType getNewYn() {
		return newYn;
	}

	public void setNewYn(YnType newYn) {
		this.newYn = newYn;
	}

	// 표시용
	public String getCategoryName() {
		return CategoryDTO.toFullName(schoolLevel, grade, subjectName);
	}

	// 강의 카드 과목 아이콘 이름 (main.css .ico-이름, 모르는 과목은 책 아이콘)
	public String getSubjectIcon() {
		String s = subjectName;
		if (s == null) return "book";
		if (s.contains("수학")) return "math";
		if (s.contains("국어") || s.contains("문학")) return "kor";
		if (s.contains("영어")) return "eng";
		if (s.contains("과학") || s.contains("물리") || s.contains("화학") || s.contains("생명") || s.contains("지구")) return "sci";
		if (s.contains("역사") || s.contains("한국사")) return "hist";
		if (s.contains("사회") || s.contains("지리")) return "soc";
		if (s.contains("정보") || s.contains("코딩")) return "code";
		if (s.contains("음악")) return "music";
		if (s.contains("미술")) return "art";
		if (s.contains("체육")) return "pe";
		if (s.contains("도덕") || s.contains("윤리")) return "moral";
		return "book";
	}

	// 유튜브 썸네일 주소 (영상 ID 없으면 null -> 화면에서 기본 이미지)
	public String getThumbnailUrl() {
		if (videoId == null) return null;
		return "https://img.youtube.com/vi/" + videoId + "/hqdefault.jpg";
	}


	@Override
	public String toString() {
		return "LectureDTO [lecId=" + lecId + ", catId=" + catId + ", title=" + title
				+ ", sourceType=" + sourceType + ", difficulty=" + difficulty
				+ ", viewCount=" + viewCount + ", avgRating=" + avgRating
				+ ", reviewCount=" + reviewCount + ", delYn=" + delYn + ", regDate=" + regDate + "]";
	}
}