package com.modo.member.controller;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

import com.modo.common.exception.ModoException;
import com.modo.member.dto.MemberStatus;
import com.modo.member.service.MemberService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
// 관리자 회원 관리 (검색 · 이용 제한·해제)
@WebServlet("/admin/member/*")
public class AdminMemberController extends HttpServlet {

	private final MemberService memberService = new MemberService();

	@Override // Get요청 R처리
	protected void doGet(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String path = req.getPathInfo();
		// 잘못된 경로 처리
		if (path == null) path = "/";

		switch (path) {
		case "/":
		case "/list":     // 회원 목록 (검색어·상태)
			showList(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	@Override // U 처리
	protected void doPost(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String path = req.getPathInfo();
		// 잘못된 경로 처리
		if (path == null) path = "/";

		switch (path) {
		case "/status":   // 이용 제한·해제
			changeStatus(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// Member List
	private void showList(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String q = trim(req.getParameter("q"));
		MemberStatus status = parseStatus(req.getParameter("status"));
		int page = parsePage(req.getParameter("page"));
		int count = memberService.getAdminCount(q, status);

		req.setAttribute("memberList", memberService.getAdminList(q, status, page));
		req.setAttribute("count", count);
		req.setAttribute("page", page);
		req.setAttribute("totalPage", MemberService.getAdminTotalPage(count));
		req.setAttribute("q", q);
		req.setAttribute("status", status == null ? null : status.name());
		req.setAttribute("pageTitle", "회원 관리");

		forward(req, resp, "admin/member/list");
	}


	// 이용 제한(BLOCKED)·해제(ACTIVE) 후 보던 목록으로
	private void changeStatus(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		MemberStatus status = parseStatus(req.getParameter("memberStatus"));

		try {
			memberService.changeStatus(req.getParameter("memberId"), status);

			String done = status == MemberStatus.BLOCKED ? "block" : "unblock";
			resp.sendRedirect(req.getContextPath() + "/admin/member/list?done=" + done + backQuery(req));

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}

	// 처리 뒤에 보던 검색어·상태·페이지 그대로 (폼의 hidden 값)
	private String backQuery(HttpServletRequest req) {
		String query = "";
		String q = trim(req.getParameter("q"));
		MemberStatus status = parseStatus(req.getParameter("status"));
		if (q != null) query += "&q=" + URLEncoder.encode(q, StandardCharsets.UTF_8);
		if (status != null) query += "&status=" + status.name();
		query += "&page=" + parsePage(req.getParameter("page"));
		return query;
	}


	private String trim(String value) {
		if (value == null) return null;
		value = value.trim();
		return value.isEmpty() ? null : value;
	}

	// 상태 문자열 (ACTIVE / BLOCKED, 없거나 잘못된 값이면 null = 전체)
	private MemberStatus parseStatus(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return MemberStatus.valueOf(value);
		} catch (IllegalArgumentException e) {
			return null;
		}
	}

	// 페이지 문자열 -> int (없거나 잘못된 값이면 1)
	private int parsePage(String value) {
		value = trim(value);
		if (value == null) return 1;
		try {
			return Math.max(Integer.parseInt(value), 1);
		} catch (NumberFormatException e) {
			return 1;
		}
	}


	private void forward(HttpServletRequest req, HttpServletResponse resp, String view)
			throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
	}

}
