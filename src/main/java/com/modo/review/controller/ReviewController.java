package com.modo.review.controller;

import java.io.IOException;

import com.modo.common.exception.ModoException;
import com.modo.member.dto.LoginUser;
import com.modo.review.dto.ReviewDTO;
import com.modo.review.service.ReviewService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
@WebServlet("/mypage/review/*")
public class ReviewController extends HttpServlet {

	private final ReviewService reviewService = new ReviewService();

	@Override // Get요청 R처리
	protected void doGet(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String path = req.getPathInfo();
		// 잘못된 경로 처리
		if (path == null) path = "/";

		switch (path) {
		case "/":
		case "/list":
			showList(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	@Override // CUD 처리
	protected void doPost(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String path = req.getPathInfo();
		// 잘못된 경로 처리
		if (path == null) path = "/";

		switch (path) {
		case "/write":
			write(req, resp);
			break;
		case "/edit":
			edit(req, resp);
			break;
		case "/delete":
			delete(req, resp);
			break;
		case "/like":
			like(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// 내 Review List
	private void showList(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String memberId = loginUser(req).getMemberId();
		Integer page = parseInt(req.getParameter("page"));
		if (page == null || page < 1) page = 1;

		int count = reviewService.getMyCount(memberId);

		req.setAttribute("reviewList", reviewService.getMyReviews(memberId, page));
		req.setAttribute("count", count);
		req.setAttribute("page", page);
		req.setAttribute("totalPage", ReviewService.getTotalPage(count));
		req.setAttribute("pageTitle", "내 리뷰");

		forward(req, resp, "mypage/review");
	}


	// Review Create -> 강의 상세 리뷰 영역으로
	private void write(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		Integer lecId = parseInt(req.getParameter("lecId"));
		if (lecId == null) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
			return;
		}

		ReviewDTO dto = fillReview(req);
		dto.setLecId(lecId);

		try {
			reviewService.write(dto);

		} catch (ModoException e) {
			flashError(req, e.getMessage(), dto.getContent());
		}
		redirectDetail(req, resp, lecId);
	}


	// Review Update -> 강의 상세 리뷰 영역으로
	private void edit(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		Integer lecId = parseInt(req.getParameter("lecId"));
		ReviewDTO dto = fillReview(req);

		try {
			dto.setReviewId(parseId(req.getParameter("reviewId")));
			reviewService.modify(dto);

		} catch (ModoException e) {
			flashError(req, e.getMessage(), dto.getContent());
		}
		redirectBack(req, resp, lecId);
	}


	// Review 소프트삭제 (강의 상세 또는 내 리뷰 목록에서)
	private void delete(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		Integer lecId = parseInt(req.getParameter("lecId"));
		LoginUser loginUser = loginUser(req);

		try {
			reviewService.remove(parseId(req.getParameter("reviewId")),
					loginUser.getMemberId(), loginUser.isAdmin());

		} catch (ModoException e) {
			flashError(req, e.getMessage(), null);
		}
		redirectBack(req, resp, lecId);
	}


	// 도움돼요 / 취소 -> 강의 상세 리뷰 영역으로
	private void like(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		Integer lecId = parseInt(req.getParameter("lecId"));

		try {
			reviewService.toggleLike(parseId(req.getParameter("reviewId")), loginUser(req).getMemberId());

		} catch (ModoException e) {
			flashError(req, e.getMessage(), null);
		}
		redirectBack(req, resp, lecId);
	}


	// 폼 입력값 -> ReviewDTO (값 확인은 Service에서)
	private ReviewDTO fillReview(HttpServletRequest req) {
		ReviewDTO dto = new ReviewDTO();

		dto.setMemberId(loginUser(req).getMemberId());
		dto.setContent(trim(req.getParameter("content")));

		// 별점 선택 안 하면 0 -> Service에서 "별점을 선택해주세요"
		Integer rating = parseInt(req.getParameter("rating"));
		dto.setRating(rating == null ? 0 : rating);
		return dto;
	}

	// 실패 메시지를 세션에 잠깐 담기 (redirect 후 강의 상세 JSP에서 꺼내고 지움)
	private void flashError(HttpServletRequest req, String message, String content) {
		req.getSession().setAttribute("reviewError", message);
		if (content != null) req.getSession().setAttribute("reviewContent", content);
	}

	// lecId 있으면 강의 상세, 없으면 내 리뷰 목록으로 (PRG)
	private void redirectBack(HttpServletRequest req, HttpServletResponse resp, Integer lecId) throws IOException {
		if (lecId != null) {
			redirectDetail(req, resp, lecId);
		} else {
			resp.sendRedirect(req.getContextPath() + "/mypage/review/list");
		}
	}

	// 강의 상세 리뷰 영역으로
	private void redirectDetail(HttpServletRequest req, HttpServletResponse resp, int lecId) throws IOException {
		resp.sendRedirect(req.getContextPath() + "/lecture/detail?lecId=" + lecId + "#review");
	}

	// 로그인 회원
	private LoginUser loginUser(HttpServletRequest req) {
		return (LoginUser) req.getSession().getAttribute("loginUser");
	}

	// 공백 제거
	private String trim(String value) {
		if (value == null) return null;
		value = value.trim();
		return value.isEmpty() ? null : value;
	}

	// 숫자 문자열 -> Integer (없거나 잘못된 값이면 null)
	private Integer parseInt(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return Integer.parseInt(value);
		} catch (NumberFormatException e) {
			return null;
		}
	}

	// 리뷰 번호 문자열 -> int
	private int parseId(String value) {
		Integer id = parseInt(value);
		if (id == null) {
			throw new ModoException("잘못된 번호입니다.");
		}
		return id;
	}


	private void forward(HttpServletRequest req, HttpServletResponse resp, String view)
			throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
	}

}
