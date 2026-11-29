package com.modo.review.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import com.modo.common.enums.YnType;
import com.modo.review.dto.ReviewDTO;

// 현호작성
// review + review_like
public class ReviewDAO {

	// 리뷰 목록 공통 SELECT (첫 번째 ? = 로그인 회원 아이디, 비회원이면 null)
	private static final String REVIEW_SELECT =
			"SELECT R.*, M.MEMBER_NAME AS WRITER_NAME, L.TITLE AS LECTURE_TITLE,"
			+ " (SELECT COUNT(*) FROM REVIEW_LIKE RL"
			+ "   WHERE RL.REVIEW_ID = R.REVIEW_ID AND RL.DEL_YN = 'N') AS LIKE_COUNT,"
			+ " EXISTS (SELECT 1 FROM REVIEW_LIKE RL"
			+ "   WHERE RL.REVIEW_ID = R.REVIEW_ID AND RL.MEMBER_ID = ? AND RL.DEL_YN = 'N') AS LIKED"
			+ " FROM REVIEW R"
			+ " JOIN MEMBER M ON M.MEMBER_ID = R.MEMBER_ID"
			+ " JOIN LECTURE L ON L.LEC_ID = R.LEC_ID";


	// 강의 Review List
	public List<ReviewDTO> findByLecture(Connection conn, int lecId, String loginId,
			String sort, int offset, int size) throws SQLException {

		String sql = REVIEW_SELECT
				+ " WHERE R.LEC_ID = ? AND R.DEL_YN = 'N'"
				+ orderBy(sort)
				+ " LIMIT ? OFFSET ?";
		List<ReviewDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, loginId);
			ps.setInt(2, lecId);
			ps.setInt(3, size);
			ps.setInt(4, offset);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(reviewDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// 강의 Review Count
	public int countByLecture(Connection conn, int lecId) throws SQLException {

		String sql = "SELECT COUNT(*) FROM REVIEW WHERE LEC_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, lecId);
			try (ResultSet rs = ps.executeQuery()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// 내 Review List (마이페이지, 삭제된 강의 리뷰 제외)
	public List<ReviewDTO> findByMember(Connection conn, String memberId, int offset, int size) throws SQLException {

		String sql = REVIEW_SELECT
				+ " WHERE R.MEMBER_ID = ? AND R.DEL_YN = 'N' AND L.DEL_YN = 'N'"
				+ " ORDER BY R.REG_DATE DESC, R.REVIEW_ID DESC"
				+ " LIMIT ? OFFSET ?";
		List<ReviewDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			ps.setString(2, memberId);
			ps.setInt(3, size);
			ps.setInt(4, offset);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(reviewDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// 내 Review Count
	public int countByMember(Connection conn, String memberId) throws SQLException {

		String sql = "SELECT COUNT(*) FROM REVIEW R JOIN LECTURE L ON L.LEC_ID = R.LEC_ID"
				+ " WHERE R.MEMBER_ID = ? AND R.DEL_YN = 'N' AND L.DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			try (ResultSet rs = ps.executeQuery()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// ReviewId 조회
	public ReviewDTO findById(Connection conn, int reviewId) throws SQLException {

		String sql = REVIEW_SELECT + " WHERE R.REVIEW_ID = ? AND R.DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, null);
			ps.setInt(2, reviewId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return reviewDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// 강의 + 회원으로 Review 조회 (1인 1리뷰 확인용, 삭제된 것 포함)
	public ReviewDTO findByLectureAndMember(Connection conn, int lecId, String memberId) throws SQLException {

		String sql = REVIEW_SELECT + " WHERE R.LEC_ID = ? AND R.MEMBER_ID = ?";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			ps.setInt(2, lecId);
			ps.setString(3, memberId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return reviewDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// Review 등록 -> 새 리뷰 번호 반환
	public int insert(Connection conn, ReviewDTO dto) throws SQLException {

		String sql = "INSERT INTO REVIEW (LEC_ID, MEMBER_ID, RATING, CONTENT) VALUES (?, ?, ?, ?)";

		try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setInt(1, dto.getLecId());
			ps.setString(2, dto.getMemberId());
			ps.setInt(3, dto.getRating());
			ps.setString(4, dto.getContent());
			ps.executeUpdate();

			try (ResultSet rs = ps.getGeneratedKeys()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// Review Update
	public int update(Connection conn, ReviewDTO dto) throws SQLException {

		String sql = "UPDATE REVIEW SET RATING = ?, CONTENT = ? WHERE REVIEW_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, dto.getRating());
			ps.setString(2, dto.getContent());
			ps.setInt(3, dto.getReviewId());
			return ps.executeUpdate();
		}
	}


	// Review 소프트삭제 -> 새 내용으로 활성화 (같은 강의에 다시 작성)
	public int restore(Connection conn, ReviewDTO dto) throws SQLException {

		String sql = "UPDATE REVIEW SET RATING = ?, CONTENT = ?, DEL_YN = 'N', REG_DATE = NOW()"
				+ " WHERE REVIEW_ID = ? AND DEL_YN = 'Y'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, dto.getRating());
			ps.setString(2, dto.getContent());
			ps.setInt(3, dto.getReviewId());
			return ps.executeUpdate();
		}
	}


	// Review 소프트삭제
	public int delete(Connection conn, int reviewId) throws SQLException {

		String sql = "UPDATE REVIEW SET DEL_YN = 'Y' WHERE REVIEW_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, reviewId);
			return ps.executeUpdate();
		}
	}


	// 도움돼요 등록 (예전에 취소했으면 다시 살리기)
	public int insertLike(Connection conn, int reviewId, String memberId) throws SQLException {

		String sql = "INSERT INTO REVIEW_LIKE (REVIEW_ID, MEMBER_ID) VALUES (?, ?)"
				+ " ON DUPLICATE KEY UPDATE DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, reviewId);
			ps.setString(2, memberId);
			return ps.executeUpdate();
		}
	}


	// 도움돼요 취소
	public int deleteLike(Connection conn, int reviewId, String memberId) throws SQLException {

		String sql = "UPDATE REVIEW_LIKE SET DEL_YN = 'Y' WHERE REVIEW_ID = ? AND MEMBER_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, reviewId);
			ps.setString(2, memberId);
			return ps.executeUpdate();
		}
	}


	// 리뷰의 도움돼요 전부 취소 (삭제한 리뷰를 새로 쓸 때)
	public int deleteLikesByReview(Connection conn, int reviewId) throws SQLException {

		String sql = "UPDATE REVIEW_LIKE SET DEL_YN = 'Y' WHERE REVIEW_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, reviewId);
			return ps.executeUpdate();
		}
	}


	// 정렬
	private String orderBy(String sort) {
		if ("like".equals(sort)) {
			return " ORDER BY LIKE_COUNT DESC, R.REG_DATE DESC, R.REVIEW_ID DESC";
		}
		return " ORDER BY R.REG_DATE DESC, R.REVIEW_ID DESC";
	}


	// ReviewDTO 변환 매퍼 (REVIEW_SELECT 기준)
	private ReviewDTO reviewDtoMapper(ResultSet rs) throws SQLException {

		ReviewDTO dto = new ReviewDTO();

		dto.setReviewId(rs.getInt("REVIEW_ID"));
		dto.setLecId(rs.getInt("LEC_ID"));
		dto.setMemberId(rs.getString("MEMBER_ID"));
		dto.setRating(rs.getInt("RATING"));
		dto.setContent(rs.getString("CONTENT"));

		dto.setWriterName(rs.getString("WRITER_NAME"));
		dto.setLectureTitle(rs.getString("LECTURE_TITLE"));
		dto.setLikeCount(rs.getInt("LIKE_COUNT"));
		dto.setLiked(rs.getBoolean("LIKED"));

		// 문자열 -> ENUM값으로 변환
		dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));

		// DATETIME -> LocalDateTime으로 변환
		dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));

		return dto;
	}
}
