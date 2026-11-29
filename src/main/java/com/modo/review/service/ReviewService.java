package com.modo.review.service;

import java.sql.Connection;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.List;

import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.common.util.DBUtil;
import com.modo.lecture.dao.LectureDAO;
import com.modo.lecture.dto.LectureDTO;
import com.modo.review.dao.ReviewDAO;
import com.modo.review.dto.ReviewDTO;

// 현호작성
// R = ALL, CUD = 작성자 본인 (삭제는 관리자도 가능)
public class ReviewService {

	public static final int PAGE_SIZE = 10;          // 한 페이지 리뷰 수

	private final ReviewDAO reviewDAO = new ReviewDAO();
	private final LectureDAO lectureDAO = new LectureDAO();


	// 강의 Review List (loginId = 비회원이면 null, sort = latest / like)
	public List<ReviewDTO> getByLecture(int lecId, String loginId, String sort, int page) {

		try (Connection conn = DBUtil.getConnection()) {
			return reviewDAO.findByLecture(conn, lecId, loginId, sort, offset(page), PAGE_SIZE);

		} catch (SQLException e) {
			throw new ModoException("리뷰 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 강의 Review Count
	public int getCount(int lecId) {

		try (Connection conn = DBUtil.getConnection()) {
			return reviewDAO.countByLecture(conn, lecId);

		} catch (SQLException e) {
			throw new ModoException("리뷰 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 내 Review List (마이페이지)
	public List<ReviewDTO> getMyReviews(String memberId, int page) {

		try (Connection conn = DBUtil.getConnection()) {
			return reviewDAO.findByMember(conn, memberId, offset(page), PAGE_SIZE);

		} catch (SQLException e) {
			throw new ModoException("리뷰 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 내 Review Count
	public int getMyCount(String memberId) {

		try (Connection conn = DBUtil.getConnection()) {
			return reviewDAO.countByMember(conn, memberId);

		} catch (SQLException e) {
			throw new ModoException("리뷰 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 이 강의에 쓴 내 리뷰 (없으면 null -> 화면에서 작성 폼, 있으면 수정 폼)
	public ReviewDTO getMine(int lecId, String memberId) {

		try (Connection conn = DBUtil.getConnection()) {
			ReviewDTO dto = reviewDAO.findByLectureAndMember(conn, lecId, memberId);
			return (dto == null || dto.getDelYn() == YnType.Y) ? null : dto;

		} catch (SQLException e) {
			throw new ModoException("리뷰 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Review Create (1인 1강의 1리뷰)
	public void write(ReviewDTO dto) {
		validate(dto);

		try (Connection conn = DBUtil.getConnection()) {

			checkLecture(conn, dto.getLecId());

			ReviewDTO same = reviewDAO.findByLectureAndMember(conn, dto.getLecId(), dto.getMemberId());

			// 리뷰를 쓴 적 없으면 새로 등록
			if (same == null) {
				reviewDAO.insert(conn, dto);
				return;
			}

			// 이미 쓴 리뷰가 있으면 X
			if (same.getDelYn() == YnType.N) {
				throw new ModoException("이미 이 강의에 리뷰를 작성했습니다. 수정해주세요.");
			}

			// 삭제한 리뷰가 있으면 새 내용으로 되살리기 (uk_review 때문에 INSERT 불가)
			conn.setAutoCommit(false);

			try {
				dto.setReviewId(same.getReviewId());
				reviewDAO.deleteLikesByReview(conn, same.getReviewId());
				reviewDAO.restore(conn, dto);
				conn.commit();

			} catch (SQLException | RuntimeException e) {
				DBUtil.rollback(conn);
				throw e;
			}

		} catch (SQLIntegrityConstraintViolationException e) {
			throw new ModoException("이미 이 강의에 리뷰를 작성했습니다.");
		} catch (SQLException e) {
			throw new ModoException("리뷰 등록 중 오류가 발생했습니다.", e);
		}
	}


	// Review Update (작성자 본인만)
	public void modify(ReviewDTO dto) {
		validate(dto);

		try (Connection conn = DBUtil.getConnection()) {

			ReviewDTO review = checkOwnReview(conn, dto.getReviewId(), dto.getMemberId());
			dto.setLecId(review.getLecId());

			reviewDAO.update(conn, dto);

		} catch (SQLException e) {
			throw new ModoException("리뷰 수정 중 오류가 발생했습니다.", e);
		}
	}


	// Review 소프트삭제 (작성자 본인 또는 관리자)
	public void remove(int reviewId, String memberId, boolean isAdmin) {

		try (Connection conn = DBUtil.getConnection()) {

			ReviewDTO review = reviewDAO.findById(conn, reviewId);
			if (review == null) {
				throw new ModoException("이미 삭제되었거나 존재하지 않는 리뷰입니다.");
			}
			if (!isAdmin && !review.getMemberId().equals(memberId)) {
				throw new ModoException("본인이 작성한 리뷰만 삭제할 수 있습니다.");
			}

			reviewDAO.delete(conn, reviewId);

		} catch (SQLException e) {
			throw new ModoException("리뷰 삭제 중 오류가 발생했습니다.", e);
		}
	}


	// 도움돼요 / 취소 -> 지금 눌린 상태 반환
	public boolean toggleLike(int reviewId, String memberId) {

		try (Connection conn = DBUtil.getConnection()) {

			ReviewDTO review = reviewDAO.findById(conn, reviewId);
			if (review == null) {
				throw new ModoException("존재하지 않는 리뷰입니다.");
			}
			if (review.getMemberId().equals(memberId)) {
				throw new ModoException("내 리뷰에는 도움돼요를 누를 수 없습니다.");
			}

			// 눌려 있으면 취소, 아니면 등록
			if (reviewDAO.deleteLike(conn, reviewId, memberId) > 0) {
				return false;
			}
			reviewDAO.insertLike(conn, reviewId, memberId);
			return true;

		} catch (SQLException e) {
			throw new ModoException("도움돼요 처리 중 오류가 발생했습니다.", e);
		}
	}


	// 총 페이지 수 (리뷰가 없어도 1페이지)
	public static int getTotalPage(int count) {
		return Math.max(1, (count + PAGE_SIZE - 1) / PAGE_SIZE);
	}


	// Validation 
	private void validate(ReviewDTO dto) {
		String content = dto.getContent();

		if (dto.getRating() < 1 || dto.getRating() > 5) {
			throw new ModoException("별점을 1~5점 중에서 선택해주세요.");
		}
		if (content == null || content.isBlank() || content.length() > 500) {
			throw new ModoException("리뷰 내용을 입력해주세요. (500자 이내)");
		}
	}

	// 본인 리뷰인지 확인
	private ReviewDTO checkOwnReview(Connection conn, int reviewId, String memberId) throws SQLException {
		ReviewDTO review = reviewDAO.findById(conn, reviewId);

		if (review == null) {
			throw new ModoException("존재하지 않는 리뷰입니다.");
		}
		if (!review.getMemberId().equals(memberId)) {
			throw new ModoException("본인이 작성한 리뷰만 수정할 수 있습니다.");
		}
		return review;
	}

	// 리뷰를 쓸 수 있는 강의인지 확인 (숨김·삭제 X)
	private void checkLecture(Connection conn, int lecId) throws SQLException {
		LectureDTO lecture = lectureDAO.findById(conn, lecId);

		if (lecture == null || lecture.getHideYn() == YnType.Y) {
			throw new ModoException("존재하지 않거나 볼 수 없는 강의입니다.");
		}
	}

	// 페이지 -> 건너뛸 개수 (1페이지 = 0)
	private int offset(int page) {
		return (Math.max(page, 1) - 1) * PAGE_SIZE;
	}
}
