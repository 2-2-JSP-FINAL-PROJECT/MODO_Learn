package com.modo.lecture.controller;

import java.io.IOException;

import com.modo.category.service.CategoryService;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.exception.ModoException;
import com.modo.lecture.dto.LectureDTO;
import com.modo.lecture.dto.SearchScope;
import com.modo.lecture.service.LectureService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
// 사용자 강의 목록·상세 (조회만 가능)
@WebServlet("/lecture/*")  
public class LectureController extends HttpServlet {

	private final LectureService lectureService = new LectureService();
	private final CategoryService categoryService = new CategoryService();

	@Override // Get요청 R처리
	protected void doGet(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String path = req.getPathInfo();
		// 잘못된 경로 처리
		if (path == null) path = "/";

		switch (path) {
		case "/":
		case "/list":     // 강의 목록 (학교급·학년·과목·검색어)
			showList(req, resp, false);
			break;
		case "/own":      // 자체제작 강의 목록
			showList(req, resp, true);
			break;
		case "/detail":   // 강의 상세
			detail(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// Lecture List 
	private void showList(HttpServletRequest req,
			HttpServletResponse resp, boolean ownOnly) throws ServletException, IOException {

		SchoolLevel level = parseSchoolLevel(req.getParameter("level"));
		Integer grade     = parseInt(req.getParameter("grade"));
		String subject    = trim(req.getParameter("subject"));
		String q          = trim(req.getParameter("q"));
		SearchScope scope = parseScope(req.getParameter("scope"));
		String sort       = parseSort(req.getParameter("sort"));
		Integer page      = parseInt(req.getParameter("page"));
		if (page == null || page < 1) page = 1;

		int count = lectureService.getCount(level, grade, subject, q, scope, ownOnly);

		req.setAttribute("lectureList", lectureService.getList(level, grade, subject, q, scope, ownOnly, sort, page));
		req.setAttribute("count", count);
		req.setAttribute("page", page);
		req.setAttribute("totalPage", LectureService.getTotalPage(count));
		req.setAttribute("subjects", categoryService.getSubjects()); 

		// 검색창·필터에 입력값 유지위한 코드
		req.setAttribute("level", level == null ? null : level.name());
		req.setAttribute("grade", grade);
		req.setAttribute("subject", subject);
		req.setAttribute("q", q);
		req.setAttribute("scope", scope.name());
		req.setAttribute("sort", sort);

		// 헤더 제목·메뉴 표시
		// 검색어가 있으면 "'수학' 검색 결과"
		if (ownOnly) {
			req.setAttribute("pageTitle", "자체제작 강의");
			req.setAttribute("menu", "own");
		} else if (q != null) {
			req.setAttribute("pageTitle", "'" + q + "' 검색 결과");
			req.setAttribute("menu", level == null ? null : level.name());
		} else {
			req.setAttribute("pageTitle", level == null ? "강의 목록" : level.getLabel() + " 강의");
			req.setAttribute("menu", level == null ? null : level.name());
		}

		forward(req, resp, ownOnly ? "lecture/own" : "lecture/list");
	}


	// Lecture Detail
	private void detail(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		Integer lecId = parseInt(req.getParameter("lecId"));
		if (lecId == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
			return;
		}

		try {
			LectureDTO lecture = lectureService.getDetail(lecId);

			req.setAttribute("lecture", lecture);
			req.setAttribute("pageTitle", lecture.getTitle());
			req.setAttribute("menu", lecture.getSchoolLevel() == null ? null : lecture.getSchoolLevel().name());
			forward(req, resp, "lecture/detail");

		} catch (ModoException e) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, e.getMessage());
		}
	}


	private String trim(String value) {
		if (value == null) return null;
		value = value.trim();
		return value.isEmpty() ? null : value;
	}

	// 학교급 문자열 -> ENUM (없거나 잘못된 값이면 null = 전체)
	private SchoolLevel parseSchoolLevel(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return SchoolLevel.valueOf(value);
		} catch (IllegalArgumentException e) {
			return null;
		}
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

	// 검색 범위 문자열 (all / title / tag, 대소문자 상관없음 / 없거나 잘못된 값이면 전체)
	private SearchScope parseScope(String value) {
		value = trim(value);
		if (value == null) return SearchScope.ALL;
		try {
			return SearchScope.valueOf(value.toUpperCase());
		} catch (IllegalArgumentException e) {
			return SearchScope.ALL;
		}
	}

	// 정렬 (latest / popular / rating 외에는 최신순)
	private String parseSort(String value) {
		if ("popular".equals(value) || "rating".equals(value)) return value;
		return "latest";
	}


	private void forward(HttpServletRequest req, HttpServletResponse resp, String view)
			throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
	}

}