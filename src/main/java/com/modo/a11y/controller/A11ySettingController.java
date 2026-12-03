package com.modo.a11y.controller;

import java.io.IOException;

import com.modo.a11y.dto.A11ySettingDTO;
import com.modo.a11y.dto.FontSize;
import com.modo.a11y.service.A11ySettingService;
import com.modo.access.dto.AccessLang;
import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.member.dto.LoginUser;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
@WebServlet("/mypage/a11y/*")
public class A11ySettingController extends HttpServlet {

	private final A11ySettingService settingService = new A11ySettingService();

	@Override // Get요청 R처리
	protected void doGet(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String path = req.getPathInfo();
		// 잘못된 경로 처리
		if (path == null) path = "/";

		switch (path) {
		case "/":
			showForm(req, resp);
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
		case "/save":
			save(req, resp);
			break;
		case "/reset":
			reset(req, resp);
			break;
		case "/quick":
			quick(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// Setting View
	private void showForm(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		if (req.getAttribute("setting") == null) {
			req.setAttribute("setting", settingService.getSetting(memberId(req)));
		}
		req.setAttribute("pageTitle", "접근성 설정");
		forward(req, resp, "mypage/a11y");
	}


	// Setting 저장 -> 세션 값도 바꿔서 바로 모든 화면에 적용
	private void save(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		A11ySettingDTO dto = new A11ySettingDTO();
		dto.setMemberId(memberId(req));

		try {
			dto.setFontSize(parseFontSize(req.getParameter("fontSize")));
			dto.setTtsRate(parseRate(req.getParameter("ttsRate")));
			dto.setCaptionLang(AccessLang.fromCode(req.getParameter("captionLang")));

			// 체크박스는 체크했을 때만 값이 넘어옴
			dto.setContrastYn(checked(req, "contrastYn"));
			dto.setTtsYn(checked(req, "ttsYn"));
			dto.setStopMotionYn(checked(req, "stopMotionYn"));
			dto.setCaptionAutoYn(checked(req, "captionAutoYn"));

			req.getSession().setAttribute("a11y", settingService.save(dto));
			resp.sendRedirect(req.getContextPath() + "/mypage/a11y?done=save");

		} catch (ModoException e) {
			req.setAttribute("error", e.getMessage());
			req.setAttribute("setting", dto);
			showForm(req, resp);
		}
	}


	// Setting 초기화 (기본값으로)
	private void reset(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		req.getSession().setAttribute("a11y", settingService.reset(memberId(req)));
		resp.sendRedirect(req.getContextPath() + "/mypage/a11y?done=reset");
	}


	// 헤더 버튼(글자 크기·고대비) 누를 때 JS(fetch)가 호출 -> 화면 이동 없이 204 응답
	// fontSize = normal / large / xlarge (JS 이름), contrastYn = Y / N
	private void quick(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		FontSize fontSize = FontSize.fromCssName(req.getParameter("fontSize"));
		YnType contrastYn = "Y".equals(req.getParameter("contrastYn")) ? YnType.Y
				: "N".equals(req.getParameter("contrastYn")) ? YnType.N : null;

		req.getSession().setAttribute("a11y", settingService.saveQuick(memberId(req), fontSize, contrastYn));
		resp.setStatus(HttpServletResponse.SC_NO_CONTENT);
	}


	// 로그인 회원 아이디 (/mypage/* 라서 LoginFilter가 로그인 확인)
	private String memberId(HttpServletRequest req) {
		return ((LoginUser) req.getSession().getAttribute("loginUser")).getMemberId();
	}

	// 체크박스 -> Y / N
	private YnType checked(HttpServletRequest req, String name) {
		return req.getParameter(name) != null ? YnType.Y : YnType.N;
	}

	// 글자 크기 문자열 (선택 안 하면 null -> Service에서 기본값)
	private FontSize parseFontSize(String value) {
		if (value == null || value.isBlank()) return null;
		try {
			return FontSize.valueOf(value.trim());
		} catch (IllegalArgumentException e) {
			throw new ModoException("글자 크기를 다시 선택해주세요.");
		}
	}

	// 읽기 속도 문자열 -> double (선택 안 하면 1.0배)
	private double parseRate(String value) {
		if (value == null || value.isBlank()) return 1.0;
		try {
			return Double.parseDouble(value.trim());
		} catch (NumberFormatException e) {
			throw new ModoException("읽기 속도를 다시 선택해주세요.");
		}
	}


	private void forward(HttpServletRequest req, HttpServletResponse resp, String view)
			throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
	}

}
