package com.modo.a11y.controller;

import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;

import com.modo.a11y.dto.A11yCheckDTO;
import com.modo.a11y.dto.A11yGuideDTO;
import com.modo.a11y.dto.CheckResult;
import com.modo.a11y.dto.Principle;
import com.modo.a11y.service.A11yCheckService;
import com.modo.common.exception.ModoException;
import com.modo.member.dto.LoginUser;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
// Admin 접근성 점검 (KWCAG 2.2 항목 + 화면별 점검 기록 + 원칙별 통과율)
@WebServlet("/admin/a11y/*")
public class AdminA11yController extends HttpServlet {

	private final A11yCheckService checkService = new A11yCheckService();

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
		case "/guide":
			guide(req, resp);
			break;
		case "/checks":
			checks(req, resp);
			break;
		case "/check/edit":
			editCheckForm(req, resp);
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
		case "/guide/edit":
			editGuide(req, resp);
			break;
		case "/check/write":
			writeCheck(req, resp);
			break;
		case "/check/edit":
			editCheck(req, resp);
			break;
		case "/check/delete":
			deleteCheck(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// 원칙별 통과율 + Guide List (principle 고르면 그 원칙만)
	private void showList(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		Principle principle = parsePrinciple(req.getParameter("principle"));

		req.setAttribute("statList", checkService.getStats());
		req.setAttribute("guideList", checkService.getGuides(principle));
		req.setAttribute("principle", principle == null ? null : principle.name());
		req.setAttribute("pageTitle", "접근성 점검");

		forward(req, resp, "admin/a11y/list");
	}


	// Guide 1개 View (적용 방법 수정 폼 + 이 항목 점검 기록 + 점검 등록 폼)
	private void guide(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			String itemCode = trim(req.getParameter("itemCode"));

			req.setAttribute("guide", checkService.getGuide(itemCode));
			req.setAttribute("checkList", checkService.getChecks(itemCode, null, null, 1));
			req.setAttribute("pageTitle", "접근성 점검 항목");
			forward(req, resp, "admin/a11y/guide");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			showList(req, resp);
		}
	}


	// Check List (항목·화면·결과로 찾기)
	private void checks(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String itemCode = trim(req.getParameter("itemCode"));
		String pageId = trim(req.getParameter("pageId"));
		CheckResult result = parseResult(req.getParameter("result"), false);
		int page = parsePage(req.getParameter("page"));
		int count = checkService.getCheckCount(itemCode, pageId, result);

		req.setAttribute("checkList", checkService.getChecks(itemCode, pageId, result, page));
		req.setAttribute("count", count);
		req.setAttribute("page", page);
		req.setAttribute("totalPage", A11yCheckService.getTotalPage(count));
		req.setAttribute("itemCode", itemCode);
		req.setAttribute("pageId", pageId);
		req.setAttribute("result", result == null ? null : result.name());
		req.setAttribute("pageTitle", "접근성 점검 기록");

		forward(req, resp, "admin/a11y/checks");
	}


	// Check Update View
	private void editCheckForm(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		try {
			if (req.getAttribute("check") == null) {
				req.setAttribute("check", checkService.getCheck(parseId(req.getParameter("checkId"))));
			}
			req.setAttribute("guideList", checkService.getGuides(null));
			req.setAttribute("pageTitle", "점검 기록 수정");
			forward(req, resp, "admin/a11y/checkForm");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			checks(req, resp);
		}
	}


	// Guide Update (적용 방법, 해당 화면)
	private void editGuide(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		A11yGuideDTO dto = new A11yGuideDTO();
		dto.setItemCode(trim(req.getParameter("itemCode")));
		dto.setApplyMethod(trim(req.getParameter("applyMethod")));
		dto.setPageIds(trim(req.getParameter("pageIds")));

		try {
			checkService.modifyGuide(dto);
			redirectGuide(req, resp, dto.getItemCode(), "guide");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			guide(req, resp);
		}
	}


	// Check Create -> 항목 화면으로
	private void writeCheck(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		A11yCheckDTO dto = new A11yCheckDTO();

		try {
			fillCheck(req, dto);
			dto.setCheckUser(((LoginUser) req.getSession().getAttribute("loginUser")).getMemberId());

			checkService.addCheck(dto);
			redirectGuide(req, resp, dto.getItemCode(), "add");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("check", dto);
			guide(req, resp);
		}
	}


	// Check Update -> 점검 기록 목록으로
	private void editCheck(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		A11yCheckDTO dto = new A11yCheckDTO();

		try {
			dto.setCheckId(parseId(req.getParameter("checkId")));
			fillCheck(req, dto);

			checkService.modifyCheck(dto);
			resp.sendRedirect(req.getContextPath() + "/admin/a11y/checks?done=edit");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("check", dto);
			editCheckForm(req, resp);
		}
	}


	// Check 소프트삭제 (itemCode 있으면 항목 화면, 없으면 점검 기록 목록으로)
	private void deleteCheck(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String itemCode = trim(req.getParameter("itemCode"));

		try {
			checkService.removeCheck(parseId(req.getParameter("checkId")));

			if (itemCode != null) {
				redirectGuide(req, resp, itemCode, "delete");
			} else {
				resp.sendRedirect(req.getContextPath() + "/admin/a11y/checks?done=delete");
			}

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			checks(req, resp);
		}
	}


	// 폼 입력값 -> A11yCheckDTO (값 확인은 Service에서)
	private void fillCheck(HttpServletRequest req, A11yCheckDTO dto) {
		dto.setItemCode(trim(req.getParameter("itemCode")));
		dto.setPageId(trim(req.getParameter("pageId")));
		dto.setToolName(trim(req.getParameter("toolName")));
		dto.setMemo(trim(req.getParameter("memo")));
		dto.setCheckResult(parseResult(req.getParameter("checkResult"), true));
		dto.setCheckDay(parseDay(req.getParameter("checkDay")));
	}

	// 항목 화면으로 (PRG)
	private void redirectGuide(HttpServletRequest req, HttpServletResponse resp, String itemCode, String done) throws IOException {
		resp.sendRedirect(req.getContextPath() + "/admin/a11y/guide?itemCode=" + itemCode + "&done=" + done);
	}

	// 공백 제거
	private String trim(String value) {
		if (value == null) return null;
		value = value.trim();
		return value.isEmpty() ? null : value;
	}

	// 원칙 문자열 (없거나 잘못된 값이면 null = 전체)
	private Principle parsePrinciple(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return Principle.valueOf(value);
		} catch (IllegalArgumentException e) {
			return null;
		}
	}

	// 결과 문자열 (strict = true 이면 잘못된 값 오류, false 이면 null = 전체)
	private CheckResult parseResult(String value, boolean strict) {
		value = trim(value);
		if (value == null) return null;
		try {
			return CheckResult.valueOf(value);
		} catch (IllegalArgumentException e) {
			if (strict) throw new ModoException("점검 결과를 다시 선택해주세요.");
			return null;
		}
	}

	// 날짜 문자열 yyyy-MM-dd (선택 안 하면 null -> 오늘)
	private LocalDate parseDay(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return LocalDate.parse(value);
		} catch (DateTimeParseException e) {
			throw new ModoException("점검일 형식이 올바르지 않습니다.");
		}
	}

	// 점검 번호 문자열 -> int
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
