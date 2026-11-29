package com.modo.suggestion.controller;

import java.io.IOException;

import com.modo.category.service.CategoryService;
import com.modo.common.enums.Difficulty;
import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.member.dto.LoginUser;
import com.modo.suggestion.dto.SuggestionDTO;
import com.modo.suggestion.service.SuggestionService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// 현호작성
@WebServlet("/suggest/*")
public class SuggestionController extends HttpServlet {

	private final SuggestionService suggestionService = new SuggestionService();
	private final CategoryService categoryService = new CategoryService();

	@Override // Get요청 R처리
	protected void doGet(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		if (!checkLogin(req, resp)) return;

		String path = req.getPathInfo();
		// 잘못된 경로 처리
		if (path == null) path = "/";

		switch (path) {
		case "/":
		case "/write":
			showForm(req, resp);
			break;
		case "/list":
			showList(req, resp);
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

		if (!checkLogin(req, resp)) return;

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


	// Suggestion Create, Update total View
	private void showForm(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		req.setAttribute("categoryList", categoryService.getAll());
		req.setAttribute("pageTitle", "강의 추천");
		req.setAttribute("menu", "suggest");
		forward(req, resp, "suggest/form");
	}


	// 내 Suggestion List
	private void showList(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String memberId = loginUser(req).getMemberId();
		int page = parsePage(req.getParameter("page"));
		int count = suggestionService.getMyCount(memberId);

		req.setAttribute("suggestionList", suggestionService.getMyList(memberId, page));
		req.setAttribute("count", count);
		req.setAttribute("page", page);
		req.setAttribute("totalPage", SuggestionService.getTotalPage(count));
		req.setAttribute("pageTitle", "내 강의 추천");
		req.setAttribute("menu", "suggest");

		forward(req, resp, "suggest/list");
	}


	// Suggestion Update View
	private void editForm(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int sugId = parseId(req.getParameter("sugId"));
			req.setAttribute("suggestion", suggestionService.getMine(sugId, loginUser(req).getMemberId()));
			showForm(req, resp);

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// Suggestion Create
	private void write(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		SuggestionDTO dto = new SuggestionDTO();

		try {
			fillSuggestion(req, dto);
			suggestionService.write(dto);
			resp.sendRedirect(req.getContextPath() + "/suggest/list?done=add");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("suggestion", dto);
			showForm(req, resp);
		}
	}


	// Suggestion Update
	private void edit(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		SuggestionDTO dto = new SuggestionDTO();

		try {
			dto.setSugId(parseId(req.getParameter("sugId")));
			fillSuggestion(req, dto);

			suggestionService.modify(dto);
			resp.sendRedirect(req.getContextPath() + "/suggest/list?done=edit");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("suggestion", dto);
			showForm(req, resp);
		}
	}


	// Suggestion 소프트삭제
	private void delete(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			suggestionService.remove(parseId(req.getParameter("sugId")), loginUser(req).getMemberId());
			resp.sendRedirect(req.getContextPath() + "/suggest/list?done=delete");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// 폼 입력값 -> SuggestionDTO (값 확인은 Service에서)
	private void fillSuggestion(HttpServletRequest req, SuggestionDTO dto) {
		dto.setMemberId(loginUser(req).getMemberId());
		dto.setTitle(trim(req.getParameter("title")));
		dto.setSugUrl(trim(req.getParameter("sugUrl")));
		dto.setTags(trim(req.getParameter("tags")));
		dto.setReason(trim(req.getParameter("reason")));

		// 체크박스는 체크했을 때만 값이 넘어옴
		dto.setCaptionYn(req.getParameter("captionYn") != null ? YnType.Y : YnType.N);
		dto.setSignYn(req.getParameter("signYn") != null ? YnType.Y : YnType.N);
		dto.setAudioDescYn(req.getParameter("audioDescYn") != null ? YnType.Y : YnType.N);

		// 분류는 선택 안 하면 0 -> Service에서 "분류를 선택해주세요."
		String catId = trim(req.getParameter("catId"));
		dto.setCatId(catId == null ? 0 : parseId(catId));

		dto.setDifficulty(parseDifficulty(req.getParameter("difficulty")));
	}

	// 로그인 안 했으면 로그인 화면으로
	private boolean checkLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		HttpSession session = req.getSession(false);
		if (session == null || session.getAttribute("loginUser") == null) {
			resp.sendRedirect(req.getContextPath() + "/member/login");
			return false;
		}
		return true;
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

	// 추천·분류 번호 문자열 -> int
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
