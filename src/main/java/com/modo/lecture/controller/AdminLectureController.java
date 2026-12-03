package com.modo.lecture.controller;

import java.io.IOException;

import com.modo.category.service.CategoryService;
import com.modo.common.enums.Difficulty;
import com.modo.common.enums.SourceType;
import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.lecture.dto.LectureDTO;
import com.modo.lecture.service.LectureService;
import com.modo.member.dto.LoginUser;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
// Admin CRUD
@WebServlet("/admin/lecture/*")  
public class AdminLectureController extends HttpServlet {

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
		case "/list":   
			showList(req, resp);
			break;
		case "/write":  
			showForm(req, resp);
			break;
		case "/edit":   
			editForm(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	@Override // CRD 처리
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
		case "/hide":   
			hide(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// Lecture List
	private void showList(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String q = trim(req.getParameter("q"));
		int page = parsePage(req.getParameter("page"));
		int count = lectureService.getAdminCount(q);

		req.setAttribute("lectureList", lectureService.getAdminList(q, page));
		req.setAttribute("count", count);
		req.setAttribute("page", page);
		req.setAttribute("totalPage", LectureService.getTotalPage(count));
		req.setAttribute("q", q);
		req.setAttribute("pageTitle", "강의 관리");

		forward(req, resp, "admin/lecture/list");
	}


	// Lecture Create, Update total View
	private void showForm(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		req.setAttribute("categoryList", categoryService.getAll());
		req.setAttribute("pageTitle", "강의 등록·수정");
		forward(req, resp, "admin/lecture/form");
	}


	// Lecture Update View
	private void editForm(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int lecId = parseId(req.getParameter("lecId"));
			req.setAttribute("lecture", lectureService.getById(lecId));
			showForm(req, resp);

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// Lecture Create View
	private void write(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		LectureDTO dto = new LectureDTO();

		try {
			fillLecture(req, dto);

			// 등록한 관리자 아이디
			LoginUser loginUser = (LoginUser) req.getSession().getAttribute("loginUser");
			dto.setRegUser(loginUser.getMemberId());

			lectureService.add(dto);
			resp.sendRedirect(req.getContextPath() + "/admin/lecture/list?done=add");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("lecture", dto);
			showForm(req, resp);
		}
	}


	// Lecture Update
	private void edit(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		LectureDTO dto = new LectureDTO();

		try {
			dto.setLecId(parseId(req.getParameter("lecId")));
			fillLecture(req, dto);

			lectureService.modify(dto);
			resp.sendRedirect(req.getContextPath() + "/admin/lecture/list?done=edit");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("lecture", dto);
			showForm(req, resp);
		}
	}


	// Lecture 소프트삭제
	private void delete(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int lecId = parseId(req.getParameter("lecId"));
			lectureService.remove(lecId);
			resp.sendRedirect(req.getContextPath() + "/admin/lecture/list?done=delete");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// 강의 숨김 처리
	private void hide(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int lecId = parseId(req.getParameter("lecId"));
			YnType hideYn = parseYn(req.getParameter("hideYn"));

			lectureService.changeHide(lecId, hideYn);
			resp.sendRedirect(req.getContextPath() + "/admin/lecture/list?done=hide");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// 폼 입력값 -> LectureDTO 
	private void fillLecture(HttpServletRequest req, LectureDTO dto) {
		dto.setTitle(trim(req.getParameter("title")));
		dto.setTeacher(trim(req.getParameter("teacher")));
		dto.setLecUrl(trim(req.getParameter("lecUrl")));
		dto.setIntro(trim(req.getParameter("intro")));

		String catId = trim(req.getParameter("catId"));
		dto.setCatId(catId == null ? 0 : parseId(catId));

		dto.setSourceType(parseSourceType(req.getParameter("sourceType")));
		dto.setDifficulty(parseDifficulty(req.getParameter("difficulty")));
	}

	private String trim(String value) {
		if (value == null) return null;
		value = value.trim();
		return value.isEmpty() ? null : value;
	}

	// 출처 문자열
	private SourceType parseSourceType(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return SourceType.valueOf(value);
		} catch (IllegalArgumentException e) {
			throw new ModoException("강의 출처를 선택해주세요.");
		}
	}

	// 난이도 문자열
	private Difficulty parseDifficulty(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return Difficulty.valueOf(value);
		} catch (IllegalArgumentException e) {
			throw new ModoException("난이도를 다시 선택해주세요.");
		}
	}

	// Y / N 문자열
	private YnType parseYn(String value) {
		value = trim(value);
		try {
			return YnType.valueOf(value);
		} catch (IllegalArgumentException | NullPointerException e) {   
			throw new ModoException("숨김 여부를 선택해주세요.");
		}
	}

	// 강의·분류 번호 문자열 -> int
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