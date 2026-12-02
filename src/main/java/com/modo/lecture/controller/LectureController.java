package com.modo.lecture.controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import com.modo.access.dto.AccessType;
import com.modo.access.service.LectureAccessService;
import com.modo.category.service.CategoryService;
import com.modo.common.enums.Difficulty;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.SourceType;
import com.modo.common.exception.ModoException;
import com.modo.favorite.service.FavoriteService;
import com.modo.lecture.dto.LectureDTO;
import com.modo.lecture.dto.SearchScope;
import com.modo.lecture.service.LectureService;
import com.modo.member.dto.LoginUser;
import com.modo.review.service.ReviewService;
import com.modo.tag.service.TagService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// 현호작성
// 사용자 강의 목록·상세 (조회만 가능)
@WebServlet("/lecture/*")  
public class LectureController extends HttpServlet {

	private final LectureService lectureService = new LectureService();
	private final CategoryService categoryService = new CategoryService();
	private final TagService tagService = new TagService();
	private final LectureAccessService accessService = new LectureAccessService();
	private final ReviewService reviewService = new ReviewService();
	private final FavoriteService favoriteService = new FavoriteService();

	@Override // Get요청 R처리
	protected void doGet(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		String path = req.getPathInfo();
		// 잘못된 경로 처리
		if (path == null) path = "/";

		switch (path) {
		case "/":
		case "/list":     // 강의 목록 (학교급·학년·과목·검색어)
			showList(req, resp, false);
			break;
		case "/own":      // 자체제작 강의 목록
			showList(req, resp, true);
			break;
		case "/detail":   // 강의 상세
			detail(req, resp);
			break;
		default:
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
		}
	}


	// Lecture List 
	private void showList(HttpServletRequest req,
			HttpServletResponse resp, boolean ownOnly) throws ServletException, IOException {

		SchoolLevel level = parseSchoolLevel(req.getParameter("level"));
		Integer grade     = parseInt(req.getParameter("grade"));
		String subject    = trim(req.getParameter("subject"));
		String q          = trim(req.getParameter("q"));
		SearchScope scope = parseScope(req.getParameter("scope"));
		String sort       = parseSort(req.getParameter("sort"));
		Integer page      = parseInt(req.getParameter("page"));
		if (page == null || page < 1) page = 1;

		// 자막·수어 필터 (체크하면 Y / 둘 다 고르면 둘 다 있는 강의만)
		boolean caption = "Y".equals(req.getParameter("caption"));
		boolean sign    = "Y".equals(req.getParameter("sign"));
		List<AccessType> accessTypes = new ArrayList<>();
		if (caption) accessTypes.add(AccessType.CAPTION);
		if (sign) accessTypes.add(AccessType.SIGN);

		// 난이도 · 출처 (왼쪽 필터 체크, 여러 개 가능 / 하나도 없으면 전체)
		List<Difficulty> difficulties = parseEnums(Difficulty.class, req.getParameterValues("difficulty"));
		List<SourceType> sources      = parseEnums(SourceType.class, req.getParameterValues("source"));

		int count = lectureService.getCount(level, grade, subject, q, scope, ownOnly, accessTypes, difficulties, sources);

		req.setAttribute("lectureList", lectureService.getList(level, grade, subject, q, scope, ownOnly, accessTypes,
				difficulties, sources, sort, page));
		req.setAttribute("count", count);
		req.setAttribute("page", page);
		req.setAttribute("totalPage", LectureService.getTotalPage(count));
		req.setAttribute("subjects", categoryService.getSubjects()); 

		// 검색창·필터에 입력값 유지위한 코드 (공통 강의는 화면에서 COMMON)
		String levelName = levelName(level);
		req.setAttribute("level", levelName);
		req.setAttribute("grade", grade);
		req.setAttribute("subject", subject);
		req.setAttribute("q", q);
		req.setAttribute("scope", scope.name());
		req.setAttribute("sort", sort);
		req.setAttribute("caption", caption);
		req.setAttribute("sign", sign);
		req.setAttribute("difficulties", names(difficulties));   // 체크 상태 유지용 (예 : [BASIC, NORMAL])
		req.setAttribute("sources", names(sources));

		// 헤더 제목·메뉴 표시
		// 검색어가 있으면 "'수학' 검색 결과"
		if (ownOnly) {
			req.setAttribute("pageTitle", "자체제작 강의");
			req.setAttribute("menu", "own");
		} else if (q != null) {
			req.setAttribute("pageTitle", "'" + q + "' 검색 결과");
			req.setAttribute("menu", levelName);
		} else if (level == SchoolLevel.NONE) {
			req.setAttribute("pageTitle", "공통 강의");
			req.setAttribute("menu", levelName);
		} else {
			req.setAttribute("pageTitle", level == null ? "강의 목록" : level.getLabel() + " 강의");
			req.setAttribute("menu", levelName);
		}

		forward(req, resp, ownOnly ? "lecture/own" : "lecture/list");
	}


	// Lecture Detail
	private void detail(HttpServletRequest req,
			HttpServletResponse resp) throws ServletException, IOException {

		Integer lecId = parseInt(req.getParameter("lecId"));
		if (lecId == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
			return;
		}

		LectureDTO lecture;
		try {
			lecture = lectureService.getDetail(lecId);
		} catch (ModoException e) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, e.getMessage());
			return;
		}

		// 리뷰 정렬 (latest / like) · 리뷰 페이지
		String reviewSort = "like".equals(req.getParameter("rsort")) ? "like" : "latest";
		Integer reviewPage = parseInt(req.getParameter("rpage"));
		if (reviewPage == null || reviewPage < 1) reviewPage = 1;

		LoginUser loginUser = (LoginUser) req.getSession().getAttribute("loginUser");
		String loginId = (loginUser == null) ? null : loginUser.getMemberId();
		int reviewCount = reviewService.getCount(lecId);

		req.setAttribute("lecture", lecture);
		req.setAttribute("tagList", tagService.getByLecture(lecId));
		req.setAttribute("accessSummary", accessService.getSummary(lecId));
		req.setAttribute("accessList", accessService.getByLecture(lecId));

		req.setAttribute("reviewList", reviewService.getByLecture(lecId, loginId, reviewSort, reviewPage));
		req.setAttribute("reviewCount", reviewCount);
		req.setAttribute("reviewPage", reviewPage);
		req.setAttribute("reviewTotalPage", ReviewService.getTotalPage(reviewCount));
		req.setAttribute("reviewSort", reviewSort);

		// 로그인했으면 내 리뷰(있으면 수정 폼) · 찜 여부 · 찜 폴더
		if (loginId != null) {
			req.setAttribute("myReview", reviewService.getMine(lecId, loginId));
			req.setAttribute("favorite", favoriteService.isFavorite(loginId, lecId));
			req.setAttribute("folderList", favoriteService.getFolders(loginId));
		}

		req.setAttribute("pageTitle", lecture.getTitle());
		req.setAttribute("menu", lecture.getSchoolLevel() == null ? "COMMON" : lecture.getSchoolLevel().name());
		forward(req, resp, "lecture/detail");
	}


	private String trim(String value) {
		if (value == null) return null;
		value = value.trim();
		return value.isEmpty() ? null : value;
	}

	// 학교급 문자열 -> ENUM (없거나 잘못된 값이면 null = 전체)
	// COMMON = 공통 강의 (학교급 없는 강의) -> 검색에서는 NONE 으로 넘긴다
	private SchoolLevel parseSchoolLevel(String value) {
		value = trim(value);
		if (value == null) return null;
		if ("COMMON".equals(value)) return SchoolLevel.NONE;
		try {
			return SchoolLevel.valueOf(value);
		} catch (IllegalArgumentException e) {
			return null;
		}
	}

	// 같은 이름으로 여러 개 넘어온 문자열 -> ENUM 목록 (난이도·출처 / 잘못된 값·중복은 뺀다)
	private <E extends Enum<E>> List<E> parseEnums(Class<E> type, String[] values) {
		List<E> list = new ArrayList<>();
		if (values == null) return list;
		for (String value : values) {
			value = trim(value);
			if (value == null) continue;
			try {
				E e = Enum.valueOf(type, value);
				if (!list.contains(e)) list.add(e);
			} catch (IllegalArgumentException ignore) {
			}
		}
		return list;
	}

	// ENUM 목록 -> 이름 목록 (화면에서 체크 여부 확인용)
	private List<String> names(List<? extends Enum<?>> list) {
		List<String> names = new ArrayList<>();
		for (Enum<?> e : list) names.add(e.name());
		return names;
	}

	// ENUM -> 화면·링크에 쓸 학교급 값 (NONE 은 COMMON)
	private String levelName(SchoolLevel level) {
		if (level == null) return null;
		return level == SchoolLevel.NONE ? "COMMON" : level.name();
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

	// 검색 범위 문자열 (all / title / tag, 대소문자 상관없음 / 없거나 잘못된 값이면 전체)
	private SearchScope parseScope(String value) {
		value = trim(value);
		if (value == null) return SearchScope.ALL;
		try {
			return SearchScope.valueOf(value.toUpperCase());
		} catch (IllegalArgumentException e) {
			return SearchScope.ALL;
		}
	}

	// 정렬 (latest / popular / rating 외에는 최신순)
	private String parseSort(String value) {
		if ("popular".equals(value) || "rating".equals(value)) return value;
		return "latest";
	}


	private void forward(HttpServletRequest req, HttpServletResponse resp, String view)
			throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
	}

}