package com.modo.tag.controller;

import java.io.IOException;
import java.util.List;

import com.modo.common.exception.ModoException;
import com.modo.lecture.service.LectureService;
import com.modo.tag.dto.TagDTO;
import com.modo.tag.service.TagService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
// Admin CRUD + 강의 태그 연결
@WebServlet("/admin/tag/*")
public class AdminTagController extends HttpServlet {

	private final TagService tagService = new TagService();
	private final LectureService lectureService = new LectureService();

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
		case "/edit":
			editForm(req, resp);
			break;
		case "/lecture":
			lectureForm(req, resp);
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
		case "/lecture":
			saveLectureTags(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// Tag List (등록 폼도 목록 화면에 같이)
	private void showList(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		req.setAttribute("tagList", tagService.getAll());
		req.setAttribute("pageTitle", "태그 관리");
		forward(req, resp, "admin/tag/list");
	}


	// Tag Update View
	private void editForm(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int tagId = parseId(req.getParameter("tagId"));
			req.setAttribute("tag", tagService.getById(tagId));
			req.setAttribute("pageTitle", "태그 수정");
			forward(req, resp, "admin/tag/form");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// 강의 태그 View (지금 붙은 태그를 "#수학 #기초"로 채워서 보여주기)
	private void lectureForm(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int lecId = parseId(req.getParameter("lecId"));
			List<TagDTO> tags = tagService.getByLecture(lecId);

			req.setAttribute("lecture", lectureService.getById(lecId));
			req.setAttribute("tagList", tags);

			// 다시 입력한 값이 있으면(저장 실패) 그대로, 없으면 지금 태그로
			if (req.getAttribute("tagText") == null) {
				req.setAttribute("tagText", toTagText(tags));
			}
			req.setAttribute("pageTitle", "강의 태그");
			forward(req, resp, "admin/tag/lecture");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// Tag Create
	private void write(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String tagName = trim(req.getParameter("tagName"));

		try {
			tagService.add(tagName);
			resp.sendRedirect(req.getContextPath() + "/admin/tag/list?done=add");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("tagName", tagName);
			showList(req, resp);
		}
	}


	// Tag Update
	private void edit(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		TagDTO dto = new TagDTO();
		dto.setTagName(trim(req.getParameter("tagName")));

		try {
			dto.setTagId(parseId(req.getParameter("tagId")));

			tagService.modify(dto);
			resp.sendRedirect(req.getContextPath() + "/admin/tag/list?done=edit");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("tag", dto);
			req.setAttribute("pageTitle", "태그 수정");
			forward(req, resp, "admin/tag/form");
		}
	}


	// Tag 소프트삭제
	private void delete(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int tagId = parseId(req.getParameter("tagId"));
			tagService.remove(tagId);
			resp.sendRedirect(req.getContextPath() + "/admin/tag/list?done=delete");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// 강의 태그 저장
	private void saveLectureTags(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String tagText = req.getParameter("tags");

		try {
			int lecId = parseId(req.getParameter("lecId"));
			tagService.setLectureTags(lecId, tagText);
			resp.sendRedirect(req.getContextPath() + "/admin/tag/lecture?lecId=" + lecId + "&done=save");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("tagText", tagText);
			lectureForm(req, resp);
		}
	}


	// 태그 목록 -> "#수학 #기초"
	private String toTagText(List<TagDTO> tags) {
		StringBuilder sb = new StringBuilder();
		for (TagDTO tag : tags) {
			if (sb.length() > 0) sb.append(" ");
			sb.append("#").append(tag.getTagName());
		}
		return sb.toString();
	}

	// 공백 제거
	private String trim(String value) {
		if (value == null) return null;
		value = value.trim();
		return value.isEmpty() ? null : value;
	}

	// 태그·강의 번호 문자열 -> int
	private int parseId(String value) {
		value = trim(value);
		try {
			return Integer.parseInt(value);
		} catch (NumberFormatException e) {
			throw new ModoException("잘못된 번호입니다.");
		}
	}


	private void forward(HttpServletRequest req, HttpServletResponse resp, String view)
			throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
	}

}
