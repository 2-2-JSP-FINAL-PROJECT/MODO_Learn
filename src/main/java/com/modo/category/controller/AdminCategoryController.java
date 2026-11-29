package com.modo.category.controller;

import java.io.IOException;
import java.util.List;

import com.modo.category.dto.CategoryDTO;
import com.modo.category.service.CategoryService;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.exception.ModoException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

//현호작성
//관리자 Category CRUD 분기처리
@WebServlet("/admin/category/*")
public class AdminCategoryController extends HttpServlet{
	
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
			forward(req, resp, "admin/category/form");
			break;
		case "/edit":   
			editForm(req, resp);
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
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// Category List
	private void showList(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		List<CategoryDTO> list;

		try {
			SchoolLevel level = parseSchoolLevel(req.getParameter("schoolLevel"));
			list = (level == null) ? categoryService.getAll() : categoryService.getByLevel(level);
			req.setAttribute("schoolLevel", level == null ? null : level.name());

		} catch (ModoException e) {
			// 잘못된 학교급이면 전체 목록 + 오류 메시지
			if (req.getAttribute("error") == null) req.setAttribute("error", e.getMessage());
			list = categoryService.getAll();
		}

		req.setAttribute("categoryList", list);
		forward(req, resp, "admin/category/list");
	}


	// Category Update View
	private void editForm(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int catId = parseId(req.getParameter("catId"));
			req.setAttribute("category", categoryService.getById(catId));
			forward(req, resp, "admin/category/form");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// Category Create
	private void write(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		CategoryDTO dto = new CategoryDTO();
		dto.setSubjectName(trim(req.getParameter("subjectName")));

		try {
			dto.setSchoolLevel(parseSchoolLevel(req.getParameter("schoolLevel")));
			dto.setGrade(parseGrade(req.getParameter("grade")));

			categoryService.add(dto);
			resp.sendRedirect(req.getContextPath() + "/admin/category/list?done=add");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("category", dto);
			forward(req, resp, "admin/category/form");
		}
	}


	// Category Update
	private void edit(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		CategoryDTO dto = new CategoryDTO();
		dto.setSubjectName(trim(req.getParameter("subjectName")));

		try {
			dto.setCatId(parseId(req.getParameter("catId")));
			dto.setSchoolLevel(parseSchoolLevel(req.getParameter("schoolLevel")));
			dto.setGrade(parseGrade(req.getParameter("grade")));

			categoryService.modify(dto);
			resp.sendRedirect(req.getContextPath() + "/admin/category/list?done=edit");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("category", dto);
			forward(req, resp, "admin/category/form");
		}
	}


	// Category SoftDelete 
	private void delete(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int catId = parseId(req.getParameter("catId"));
			categoryService.remove(catId);
			resp.sendRedirect(req.getContextPath() + "/admin/category/list?done=delete");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}

	// 공백 제거
	private String trim(String value) {
		if (value == null) return null;
		value = value.trim();
		return value.isEmpty() ? null : value;
	}

	// 학교급 문자열 -> ENUM (선택 안 하면 null)
	private SchoolLevel parseSchoolLevel(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return SchoolLevel.valueOf(value);
		} catch (IllegalArgumentException e) {
			throw new ModoException("학교급을 선택해주세요.");
		}
	}

	// 학년 문자열 -> Integer
	private Integer parseGrade(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return Integer.parseInt(value);
		} catch (NumberFormatException e) {
			throw new ModoException("학년 형식이 올바르지 않습니다.");
		}
	}

	// 분류 번호 문자열 -> int
	private int parseId(String value) {
		value = trim(value);
		try {
			return Integer.parseInt(value);
		} catch (NumberFormatException e) {   
			throw new ModoException("잘못된 분류 번호입니다.");
		}
	}


	private void forward(HttpServletRequest req, HttpServletResponse resp, String view)
			throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
	}

	
	
}
