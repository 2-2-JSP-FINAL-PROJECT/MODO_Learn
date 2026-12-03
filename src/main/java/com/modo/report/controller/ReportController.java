package com.modo.report.controller;

import java.io.IOException;

import com.modo.common.exception.ModoException;
import com.modo.member.dto.LoginUser;
import com.modo.report.dto.ReasonType;
import com.modo.report.dto.ReportDTO;
import com.modo.report.service.ReportService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// 성환작성
// 링크 오류 신고 접수 (강의 상세의 🚨 신고하기 버튼 -> 신고 화면 -> 접수)
//  GET  /report/write?lecId=3   신고 화면 (로그인 필요 -> 안 했으면 로그인 화면으로)
//  POST /report/write           신고 접수 (파라미터 : lecId, reasonType, content)
//       성공 -> 강의 상세로 redirect (?lecId=3&report=ok)
//       실패 -> 오류 문구와 입력값을 들고 신고 화면으로 forward
@WebServlet("/report/*")  // report 시작 경로 다 받은 다음 -> switch로 분기처리
public class ReportController extends HttpServlet {

	private final ReportService reportService = new ReportService();

	@Override //Get요청 : 신고 화면 보여 주기
	protected void doGet(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String path = req.getPathInfo();
		// 잘못된 경로 처리
		if (path == null) path = "/";

		switch (path) {
		case "/write":   // 신고 화면
			// 로그인 안 했으면 로그인 화면으로 (JSP에서 if로 막지 않아도 됨)
			if (redirectIfNotLogin(req, resp)) return;

			try {
				// 주소의 ?lecId=3 -> 숫자 3 -> request에 담기 (JSP가 꺼내 씀)
				int lecId = parseLecId(req.getParameter("lecId"));
				req.setAttribute("lecId", lecId);
			} catch (ModoException e) {
				// ?lecId=abc 처럼 이상한 값이면 오류 문구를 담음
				req.setAttribute("error", e.getMessage());
			}

			req.setAttribute("reasonTypes", ReasonType.values());   // 신고 사유 select 용
			forward(req, resp, "report/write");
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}

	@Override //Create 요청 처리
	protected void doPost(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String path = req.getPathInfo();
		// 잘못된 경로 처리
		if (path == null) path = "/";

		switch (path) {
		case "/write":   // 신고 접수
			write(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// 신고 접수 처리
	private void write(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		// 로그인 안 했으면 로그인 화면으로
		if (redirectIfNotLogin(req, resp)) return;
		LoginUser loginUser = getLoginUser(req);   // 누가 신고했는지 (Service에 넘김)

		ReportDTO dto = new ReportDTO();
		dto.setContent(trim(req.getParameter("content")));   // 빈 값이면 null -> DB에 NULL

		try {
			dto.setLecId(parseLecId(req.getParameter("lecId")));
			dto.setReasonType(parseReasonType(req.getParameter("reasonType")));

			reportService.write(loginUser, dto);

			// 성공 -> 강의 상세로 이동 (report=ok : 강의 화면에서 "접수됐어요" 문구를 띄우는 표시)
			// redirect라서 새로고침해도 신고가 두 번 들어가지 않음
			resp.sendRedirect(req.getContextPath() + "/lecture/detail?lecId=" + dto.getLecId() + "&report=ok");

		} catch (ModoException e) {
			// 실패 -> 오류 문구를 들고 신고 화면으로 다시 (forward라서 고른 사유·쓴 내용이 남음)
			req.setAttribute("error", e.getMessage());
			if (dto.getLecId() > 0) {
				req.setAttribute("lecId", dto.getLecId());   // 강의 번호가 이상했으면 0 -> 담지 않음 (폼 대신 "메인으로")
			}
			req.setAttribute("reasonTypes", ReasonType.values());
			req.setAttribute("report", dto);   // 입력했던 값 (JSP가 다시 채움)
			forward(req, resp, "report/write");
		}
	}

	// 세션에서 로그인 정보 꺼내기 (없으면 null)
	private LoginUser getLoginUser(HttpServletRequest req) {
		HttpSession session = req.getSession(false);
		return (session == null) ? null : (LoginUser) session.getAttribute("loginUser");
	}

	private String trim(String value) {
		if (value == null) return null;
		value = value.trim();
		return value.isEmpty() ? null : value;
	}

	// 강의 번호 문자열 -> int
	private int parseLecId(String value) {
		value = trim(value);
		try {
			return Integer.parseInt(value);
		} catch (NumberFormatException e) {   // null도 여기로 옴
			throw new ModoException("강의 번호가 올바르지 않습니다.");
		}
	}

	// 신고 사유 문자열 -> ENUM (선택 안 하면 null -> Service에서 안내)
	private ReasonType parseReasonType(String value) {
		value = trim(value);
		if (value == null) return null;
		try {
			return ReasonType.valueOf(value);
		} catch (IllegalArgumentException e) {
			throw new ModoException("신고 사유를 선택해주세요.");
		}
	}

	// 로그인 안 했으면 로그인 화면으로 보내고 true (QnaController와 같은 방식)
	private boolean redirectIfNotLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		if (getLoginUser(req) == null) {
			resp.sendRedirect(req.getContextPath() + "/member/login");
			return true;
		}
		return false;
	}

	// JSP 화면으로 넘기기 ("report/write" -> /WEB-INF/views/report/write.jsp)
	private void forward(HttpServletRequest req, HttpServletResponse resp, String view)
			throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
	}

}
