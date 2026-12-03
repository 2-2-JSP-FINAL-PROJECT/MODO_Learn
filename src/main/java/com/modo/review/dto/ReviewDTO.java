package com.modo.review.dto;

import java.time.LocalDateTime;

import com.modo.common.enums.YnType;

// 현호작성
public class ReviewDTO {

	private int reviewId;
	private int lecId;
	private String memberId;              // 작성자
	private int rating;                   // 별점 1~5
	private String content;               // 리뷰 내용 (500자)
	private YnType delYn;
	private LocalDateTime regDate;
	private LocalDateTime modDate;

	private String writerName;            // 작성자 이름
	private String lectureTitle;          // 강의명 (내 리뷰 목록용)
	private int likeCount;                // 좋아요 카운트
	private boolean liked;                // 좋아요

	public ReviewDTO() {
	}

	public int getReviewId() {
		return reviewId;
	}

	public void setReviewId(int reviewId) {
		this.reviewId = reviewId;
	}

	public int getLecId() {
		return lecId;
	}

	public void setLecId(int lecId) {
		this.lecId = lecId;
	}

	public String getMemberId() {
		return memberId;
	}

	public void setMemberId(String memberId) {
		this.memberId = memberId;
	}

	public int getRating() {
		return rating;
	}

	public void setRating(int rating) {
		this.rating = rating;
	}

	public String getContent() {
		return content;
	}

	public void setContent(String content) {
		this.content = content;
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

	public String getWriterName() {
		return writerName;
	}

	public void setWriterName(String writerName) {
		this.writerName = writerName;
	}

	public String getLectureTitle() {
		return lectureTitle;
	}

	public void setLectureTitle(String lectureTitle) {
		this.lectureTitle = lectureTitle;
	}

	public int getLikeCount() {
		return likeCount;
	}

	public void setLikeCount(int likeCount) {
		this.likeCount = likeCount;
	}

	public boolean isLiked() {
		return liked;
	}

	public void setLiked(boolean liked) {
		this.liked = liked;
	}

	// 별점 표시용 (예 : ★★★★☆)
	public String getStars() {
		int star = Math.max(0, Math.min(rating, 5));
		return "★".repeat(star) + "☆".repeat(5 - star);
	}


	@Override
	public String toString() {
		return "ReviewDTO [reviewId=" + reviewId + ", lecId=" + lecId + ", memberId=" + memberId
				+ ", rating=" + rating + ", likeCount=" + likeCount + ", delYn=" + delYn
				+ ", regDate=" + regDate + "]";
	}
}
