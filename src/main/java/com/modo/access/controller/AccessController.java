package com.modo.access.controller;

import java.io.IOException;

import com.modo.access.dto.AccessType;
import com.modo.access.service.LectureAccessService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
@WebServlet("/lecture/access")
public class AccessController extends HttpServlet {

	private final LectureAccessService accessService = new LectureAccessService();

	@Override // Get요청 R처리
	protected void doGet(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		AccessType type = parseType(req.getParameter("type"));
		int page = parsePage(req.getParameter("page"));
		int count = accessService.getAccessCount(type);

		req.setAttribute("accessList", accessService.getAccessLectures(type, page));
		req.setAttribute("count", count);
		req.setAttribute("page", page);
		req.setAttribute("totalPage", LectureAccessService.getTotalPage(count));
		req.setAttribute("type", type == null ? null : type.name());
		req.setAttribute("pageTitle", "자막·수어 강의");

		forward(req, resp, "lecture/access");
	}


	// 종류 문자열 (없거나 잘못된 값이면 null = 전체)
	private AccessType parseType(String value) {
		if (value == null || value.isBlank()) return null;
		try {
			return AccessType.valueOf(value.trim());
		} catch (IllegalArgumentException e) {
			return null;
		}
	}

	// 페이지 문자열 -> int (없거나 잘못된 값이면 1)
	private int parsePage(String value) {
		if (value == null || value.isBlank()) return 1;
		try {
			return Math.max(Integer.parseInt(value.trim()), 1);
		} catch (NumberFormatException e) {
			return 1;
		}
	}


	private void forward(HttpServletRequest req, HttpServletResponse resp, String view)
			throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
	}

}
