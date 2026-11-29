package com.modo.suggestion.controller;

import java.io.IOException;

import com.modo.common.enums.SourceType;
import com.modo.common.exception.ModoException;
import com.modo.suggestion.dto.SuggestionStatus;
import com.modo.suggestion.service.SuggestionService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
// Admin 추천 승인·반려
@WebServlet("/admin/suggest/*")
public class AdminSuggestionController extends HttpServlet {

	private final SuggestionService suggestionService = new SuggestionService();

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
		case "/detail":
			detail(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	@Override // U처리
	protected void doPost(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String path = req.getPathInfo();
		// 잘못된 경로 처리
		if (path == null) path = "/";

		switch (path) {
		case "/approve":
			approve(req, resp);
			break;
		case "/reject":
			reject(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// Suggestion List (status 없으면 전체, 검토 대기 먼저)
	private void showList(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		SuggestionStatus status = parseStatus(req.getParameter("status"));
		int page = parsePage(req.getParameter("page"));
		int count = suggestionService.getAdminCount(status);

		req.setAttribute("suggestionList", suggestionService.getAdminList(status, page));
		req.setAttribute("count", count);
		req.setAttribute("page", page);
		req.setAttribute("totalPage", SuggestionService.getTotalPage(count));
		req.setAttribute("status", status == null ? null : status.name());
		req.setAttribute("pageTitle", "강의 추천 관리");

		forward(req, resp, "admin/suggest/list");
	}


	// Suggestion Detail (승인·반려 폼)
	private void detail(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int sugId = parseId(req.getParameter("sugId"));
			req.setAttribute("suggestion", suggestionService.getById(sugId));
			req.setAttribute("pageTitle", "강의 추천 검토");
			forward(req, resp, "admin/suggest/detail");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// Suggestion 승인 -> 강의 등록 (출처 선택 안 하면 링크로 판단)
	private void approve(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int sugId = parseId(req.getParameter("sugId"));
			int lecId = suggestionService.approve(sugId, parseSourceType(req.getParameter("sourceType")));
			resp.sendRedirect(req.getContextPath() + "/admin/suggest/list?done=approve&lecId=" + lecId);

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			detail(req, resp);
		}
	}


	// Suggestion 반려
	private void reject(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int sugId = parseId(req.getParameter("sugId"));
			suggestionService.reject(sugId, req.getParameter("rejectReason"));
			resp.sendRedirect(req.getContextPath() + "/admin/suggest/list?done=reject");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("rejectReason", req.getParameter("rejectReason"));
			detail(req, resp);
		}
	}


	// 공백 제거
	private String trim(String value) {
		if (value == null) return null;
		value = value.trim();
		return value.isEmpty() ? null : value;
	}

	// 상태 문자열 (없거나 잘못된 값이면 null = 전체)
	private SuggestionStatus parseStatus(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return SuggestionStatus.valueOf(value);
		} catch (IllegalArgumentException e) {
			return null;
		}
	}

	// 출처 문자열 (선택 안 하면 null -> Service에서 링크로 판단)
	private SourceType parseSourceType(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return SourceType.valueOf(value);
		} catch (IllegalArgumentException e) {
			throw new ModoException("강의 출처를 다시 선택해주세요.");
		}
	}

	// 추천 번호 문자열 -> int
	private int parseId(String value) {
		value = trim(value);
		try {
			return Integer.parseInt(value);
		} catch (NumberFormatException e) {
			throw new ModoException("잘못된 번호입니다.");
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
