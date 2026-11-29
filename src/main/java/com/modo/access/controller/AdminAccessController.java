package com.modo.access.controller;

import java.io.IOException;

import com.modo.access.dto.AccessLang;
import com.modo.access.dto.AccessType;
import com.modo.access.dto.CaptionKind;
import com.modo.access.dto.LectureAccessDTO;
import com.modo.access.service.LectureAccessService;
import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.lecture.service.LectureService;
import com.modo.member.dto.LoginUser;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
@WebServlet("/admin/access/*")
public class AdminAccessController extends HttpServlet {

	private final LectureAccessService accessService = new LectureAccessService();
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
		case "/verify":
			verify(req, resp);
			break;
		case "/delete":
			delete(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// 확인 대기 List (추천 승인으로 들어온 것 등)
	private void showList(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		int page = parsePage(req.getParameter("page"));
		int count = accessService.getWaitCount();

		req.setAttribute("waitList", accessService.getWaitList(page));
		req.setAttribute("count", count);
		req.setAttribute("page", page);
		req.setAttribute("totalPage", LectureAccessService.getTotalPage(count));
		req.setAttribute("pageTitle", "자막·수어 확인 대기");

		forward(req, resp, "admin/access/list");
	}


	// 강의 Access View (등록 폼 + 지금 등록된 정보)
	private void lectureForm(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int lecId = parseId(req.getParameter("lecId"));

			req.setAttribute("lecture", lectureService.getById(lecId));
			req.setAttribute("accessList", accessService.getAdminByLecture(lecId));
			req.setAttribute("pageTitle", "강의 자막·수어 관리");
			forward(req, resp, "admin/access/lecture");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// Access Create (관리자가 등록하면 바로 확인 처리)
	private void write(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		LectureAccessDTO dto = new LectureAccessDTO();

		try {
			dto.setLecId(parseId(req.getParameter("lecId")));
			dto.setAccType(parseType(req.getParameter("accType")));
			dto.setLangCode(AccessLang.fromCode(trim(req.getParameter("langCode"))));
			dto.setCaptionKind(parseKind(req.getParameter("captionKind")));

			accessService.add(dto, loginUser(req).getMemberId());
			redirectLecture(req, resp, dto.getLecId(), "add");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("access", dto);
			lectureForm(req, resp);
		}
	}


	// 확인 / 확인 취소 (verifyYn = Y / N)
	private void verify(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		Integer lecId = parseInt(req.getParameter("lecId"));

		try {
			int accId = parseId(req.getParameter("accId"));
			YnType verifyYn = parseYn(req.getParameter("verifyYn"));

			accessService.changeVerify(accId, verifyYn, loginUser(req).getMemberId());

			// 강의 화면에서 눌렀으면 강의 화면으로, 확인 대기 목록에서 눌렀으면 목록으로
			if (lecId != null) {
				redirectLecture(req, resp, lecId, "verify");
			} else {
				resp.sendRedirect(req.getContextPath() + "/admin/access/list?done=verify");
			}

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			if (lecId != null) lectureForm(req, resp);
			else showList(req, resp);
		}
	}


	// Access 소프트삭제 -> 강의 화면으로
	private void delete(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			int lecId = accessService.remove(parseId(req.getParameter("accId")));
			redirectLecture(req, resp, lecId, "delete");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// 강의 Access 화면으로 (PRG)
	private void redirectLecture(HttpServletRequest req, HttpServletResponse resp, int lecId, String done) throws IOException {
		resp.sendRedirect(req.getContextPath() + "/admin/access/lecture?lecId=" + lecId + "&done=" + done);
	}

	// 로그인 관리자
	private LoginUser loginUser(HttpServletRequest req) {
		return (LoginUser) req.getSession().getAttribute("loginUser");
	}

	// 공백 제거
	private String trim(String value) {
		if (value == null) return null;
		value = value.trim();
		return value.isEmpty() ? null : value;
	}

	// 종류 문자열 (선택 안 하면 null -> Service에서 확인)
	private AccessType parseType(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return AccessType.valueOf(value);
		} catch (IllegalArgumentException e) {
			throw new ModoException("종류를 다시 선택해주세요.");
		}
	}

	// 자막 종류 문자열 (선택 안 하면 null)
	private CaptionKind parseKind(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return CaptionKind.valueOf(value);
		} catch (IllegalArgumentException e) {
			throw new ModoException("자막 종류를 다시 선택해주세요.");
		}
	}

	// Y / N 문자열
	private YnType parseYn(String value) {
		value = trim(value);
		try {
			return YnType.valueOf(value);
		} catch (IllegalArgumentException | NullPointerException e) {
			throw new ModoException("확인 여부를 선택해주세요.");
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

	// 강의·접근성 번호 문자열 -> int
	private int parseId(String value) {
		Integer id = parseInt(value);
		if (id == null) {
			throw new ModoException("잘못된 번호입니다.");
		}
		return id;
	}

	// 페이지 문자열 -> int (없거나 잘못된 값이면 1)
	private int parsePage(String value) {
		Integer page = parseInt(value);
		return (page == null || page < 1) ? 1 : page;
	}


	private void forward(HttpServletRequest req, HttpServletResponse resp, String view)
			throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
	}

}
