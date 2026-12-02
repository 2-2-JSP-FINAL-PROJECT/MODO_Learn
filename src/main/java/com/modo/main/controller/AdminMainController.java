package com.modo.main.controller;

import java.io.IOException;

import com.modo.lecture.service.LectureService;
import com.modo.member.dto.LoginUser;
import com.modo.member.service.MemberService;
import com.modo.report.dto.ReportStatus;
import com.modo.report.service.ReportService;
import com.modo.suggestion.dto.SuggestionStatus;
import com.modo.suggestion.service.SuggestionService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
// 관리자 대시보드 : 승인 대기 추천 수, 미처리 신고 수, 오늘 신규 회원 수, 전체 강의 수, 학교급별 강의 수
// (로그인·관리자 확인은 LoginFilter)
@WebServlet("/admin")
public class AdminMainController extends HttpServlet {

	private final SuggestionService suggestionService = new SuggestionService();
	private final ReportService reportService = new ReportService();
	private final MemberService memberService = new MemberService();
	private final LectureService lectureService = new LectureService();

	@Override // Get요청 R처리
	protected void doGet(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		LoginUser loginUser = (LoginUser) req.getSession().getAttribute("loginUser");

		req.setAttribute("waitSuggestCount", suggestionService.getAdminCount(SuggestionStatus.WAIT));
		req.setAttribute("waitReportCount", reportService.getList(loginUser, ReportStatus.WAIT).size());   // 성환 목록 메서드 그대로 사용
		req.setAttribute("todayJoinCount", memberService.getTodayJoinCount());
		req.setAttribute("lectureCount", lectureService.getAdminCount(null));
		req.setAttribute("levelCounts", lectureService.getLevelCounts());
		req.setAttribute("pageTitle", "관리자 대시보드");

		req.getRequestDispatcher("/WEB-INF/views/admin/main.jsp").forward(req, resp);
	}

}
