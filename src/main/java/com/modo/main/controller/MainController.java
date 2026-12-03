package com.modo.main.controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import com.modo.category.service.CategoryService;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.YnType;
import com.modo.favorite.dto.FavoriteDTO;
import com.modo.favorite.service.FavoriteService;
import com.modo.lecture.dto.LectureDTO;
import com.modo.lecture.service.LectureService;
import com.modo.main.service.MainService;
import com.modo.member.dto.LoginUser;
import com.modo.member.dto.MemberDTO;
import com.modo.notice.dto.NoticeDTO;
import com.modo.notice.service.NoticeService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
// 메인 
@WebServlet("/main")
public class MainController extends HttpServlet {

	private static final int CARD_SIZE = 8;          // 강의 카드 줄에 보여 줄 개수
	private static final int NOTICE_SIZE = 3;        // 메인에 보여 줄 공지 개수

	private final MainService mainService = new MainService();
	private final LectureService lectureService = new LectureService();
	private final CategoryService categoryService = new CategoryService();
	private final FavoriteService favoriteService = new FavoriteService();
	private final NoticeService noticeService = new NoticeService();

	@Override // Get요청 R처리
	protected void doGet(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		req.setAttribute("subjects", categoryService.getSubjects());
		req.setAttribute("popularList", lectureService.getPopular(CARD_SIZE));

		// 메인 공지 : 관리자가 "메인 배너 표시"를 켠 공지만 (고정 공지 먼저, 최신순으로 최대 3개)
		List<NoticeDTO> bannerList = new ArrayList<>();
		for (NoticeDTO n : noticeService.getList(null)) {
			if (n.getBannerYn() == YnType.Y) bannerList.add(n);
			if (bannerList.size() == NOTICE_SIZE) break;
		}
		req.setAttribute("noticeList", bannerList);

		LoginUser loginUser = (LoginUser) req.getSession().getAttribute("loginUser");

		if (loginUser != null) {
			// 학교급·학년 -> 맞춤형 강의검색 미리 선택 + 내 학년 인기 강의 (학부모·교사는 전체 인기 강의)
			MemberDTO me = mainService.getMember(loginUser.getMemberId());
			SchoolLevel level = (me == null) ? null : me.getSchoolLevel();
			Integer grade = (me == null) ? null : me.getGrade();

			req.setAttribute("mySchoolLevel", level == null ? null : level.name());
			req.setAttribute("myGrade", grade);
			req.setAttribute("gradeList", lectureService.getForMember(level, grade, CARD_SIZE));

			// 최근 찜한 강의 (카드는 강의 정보만 필요)
			List<LectureDTO> favoriteList = new ArrayList<>();
			for (FavoriteDTO f : favoriteService.getRecent(loginUser.getMemberId(), CARD_SIZE)) {
				favoriteList.add(f.getLecture());
			}
			req.setAttribute("favoriteList", favoriteList);
		}

		req.getRequestDispatcher("/WEB-INF/views/main.jsp").forward(req, resp);
	}
}
