package com.modo.favorite.controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import com.modo.common.exception.ModoException;
import com.modo.favorite.dto.FavoriteFolderDTO;
import com.modo.favorite.service.FavoriteService;
import com.modo.member.dto.LoginUser;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
@WebServlet("/mypage/favorite/*")
public class FavoriteController extends HttpServlet {

	private final FavoriteService favoriteService = new FavoriteService();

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
		case "/toggle":
			toggle(req, resp);
			break;
		case "/add":
			add(req, resp);
			break;
		case "/remove":
			remove(req, resp);
			break;
		case "/move":
			move(req, resp);
			break;
		case "/folder/write":
			writeFolder(req, resp);
			break;
		case "/folder/edit":
			editFolder(req, resp);
			break;
		case "/folder/delete":
			deleteFolder(req, resp);
			break;
		case "/folder/clear":
			clearFolder(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// Favorite List (왼쪽 폴더 목록 + 고른 폴더의 찜, folderId 없으면 기본 폴더)
	private void showList(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String memberId = memberId(req);
		FavoriteFolderDTO folder;

		try {
			folder = favoriteService.getFolder(memberId, parseInt(req.getParameter("folderId")));

		} catch (ModoException e) {
			// 없는 폴더·남의 폴더면 기본 폴더 + 오류 메시지
			if (req.getAttribute("error") == null) req.setAttribute("error", e.getMessage());
			folder = favoriteService.getFolder(memberId, null);
		}

		req.setAttribute("folderList", favoriteService.getFolders(memberId));
		req.setAttribute("folder", folder);
		req.setAttribute("favoriteList", favoriteService.getFavorites(memberId, folder.getFolderId()));
		req.setAttribute("pageTitle", "찜한 강의");

		forward(req, resp, "mypage/favorite");
	}


	// 찜 / 찜 해제 (강의 상세 하트) -> 강의 상세로
	private void toggle(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int lecId = parseId(req.getParameter("lecId"));
			boolean on = favoriteService.toggle(memberId(req), lecId);
			resp.sendRedirect(req.getContextPath() + "/lecture/detail?lecId=" + lecId
					+ "&fav=" + (on ? "on" : "off"));

		} catch (ModoException e) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, e.getMessage());
		}
	}


	// Favorite Create (강의 상세의 폴더 선택 창에서 찜) -> 강의 상세로
	// folderName 이 있으면 새 폴더를 만들고 그 폴더에 찜 (선택 창의 "새 폴더 만들기")
	private void add(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		Integer lecId = parseInt(req.getParameter("lecId"));
		if (lecId == null) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
			return;
		}

		try {
			String memberId = memberId(req);
			String newFolderName = trim(req.getParameter("folderName"));
			Integer folderId = (newFolderName != null)
					? Integer.valueOf(favoriteService.addFolder(memberId, newFolderName))
					: parseInt(req.getParameter("folderId"));

			favoriteService.add(memberId, lecId, folderId);
			resp.sendRedirect(req.getContextPath() + "/lecture/detail?lecId=" + lecId + "&fav=on");

		} catch (ModoException e) {
			// 실패 메시지를 세션에 잠깐 담고 강의 상세로 (상세 JSP에서 꺼내고 지움)
			req.getSession().setAttribute("favError", e.getMessage());
			resp.sendRedirect(req.getContextPath() + "/lecture/detail?lecId=" + lecId + "&fav=error");
		}
	}


	// Favorite 소프트삭제 (마이페이지에서 찜 해제)
	private void remove(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			favoriteService.remove(memberId(req), parseId(req.getParameter("lecId")));
			redirectList(req, resp, "remove");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// 선택한 찜 다른 폴더로 이동 (lecId 여러 개 + targetFolderId)
	private void move(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			List<Integer> lecIds = parseIds(req.getParameterValues("lecId"));
			int targetId = parseId(req.getParameter("targetFolderId"));

			favoriteService.move(memberId(req), lecIds, targetId);
			redirectList(req, resp, "move");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// Folder Create -> 새 폴더로
	private void writeFolder(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int folderId = favoriteService.addFolder(memberId(req), req.getParameter("folderName"));
			resp.sendRedirect(req.getContextPath() + "/mypage/favorite/list?folderId=" + folderId + "&done=folder");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("folderName", trim(req.getParameter("folderName")));
			showList(req, resp);
		}
	}


	// Folder Update
	private void editFolder(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			favoriteService.renameFolder(memberId(req), parseId(req.getParameter("folderId")),
					req.getParameter("folderName"));
			redirectList(req, resp, "rename");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// Folder 소프트삭제 -> 기본 폴더로
	private void deleteFolder(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			favoriteService.removeFolder(memberId(req), parseId(req.getParameter("folderId")));
			resp.sendRedirect(req.getContextPath() + "/mypage/favorite/list?done=delete");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// 폴더 비우기
	private void clearFolder(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			favoriteService.clearFolder(memberId(req), parseId(req.getParameter("folderId")));
			redirectList(req, resp, "clear");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// 보던 폴더 목록으로 (PRG)
	private void redirectList(HttpServletRequest req, HttpServletResponse resp, String done) throws IOException {
		Integer folderId = parseInt(req.getParameter("folderId"));
		resp.sendRedirect(req.getContextPath() + "/mypage/favorite/list?done=" + done
				+ (folderId == null ? "" : "&folderId=" + folderId));
	}

	// 로그인 회원 아이디
	private String memberId(HttpServletRequest req) {
		LoginUser loginUser = (LoginUser) req.getSession().getAttribute("loginUser");
		return loginUser.getMemberId();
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

	// 강의·폴더 번호 문자열 -> int
	private int parseId(String value) {
		Integer id = parseInt(value);
		if (id == null) {
			throw new ModoException("잘못된 번호입니다.");
		}
		return id;
	}

	// 체크한 강의 번호들 -> List
	private List<Integer> parseIds(String[] values) {
		List<Integer> list = new ArrayList<>();
		if (values == null) return list;

		for (String value : values) {
			int id = parseId(value);
			if (!list.contains(id)) list.add(id);
		}
		return list;
	}


	private void forward(HttpServletRequest req, HttpServletResponse resp, String view)
			throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
	}

}
