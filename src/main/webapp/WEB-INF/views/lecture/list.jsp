<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, com.modo.lecture.dto.LectureDTO, com.modo.lecture.dto.SearchScope, com.modo.access.dto.AccessSummaryDTO" %>
<%--
	강의 목록 · 검색 결과 · 자체제작 강의 (현호작성)
	/lecture/list (LectureController.showList) 와 /lecture/own (own.jsp 가 이 화면을 include) 이 같이 쓴다

	컨트롤러가 넘기는 값
		lectureList : List<LectureDTO>   count, page, totalPage : Integer
		subjects    : List<String>       과목 선택 목록
		level, subject, q, scope(ALL/TITLE/TAG), sort(latest/popular/rating) : String    grade : Integer
		pageTitle, menu ("own" 이면 자체제작 화면)
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<LectureDTO> lectureList = (List<LectureDTO>) request.getAttribute("lectureList");
	@SuppressWarnings("unchecked")
	List<String> subjects = (List<String>) request.getAttribute("subjects");
	if (lectureList == null) lectureList = java.util.Collections.emptyList();
	if (subjects == null) subjects = java.util.Collections.emptyList();

	Integer count = (Integer) request.getAttribute("count");
	Integer nowPage = (Integer) request.getAttribute("page");
	Integer totalPage = (Integer) request.getAttribute("totalPage");
	if (count == null) count = lectureList.size();
	if (nowPage == null) nowPage = 1;
	if (totalPage == null) totalPage = 1;

	// 지금 고른 검색 조건 (검색창에 그대로 다시 보여 준다)
	String fLevel = (String) request.getAttribute("level");
	Integer fGrade = (Integer) request.getAttribute("grade");
	String fSubject = (String) request.getAttribute("subject");
	String fQ = (String) request.getAttribute("q");
	String fScope = (String) request.getAttribute("scope");
	String fSort = (String) request.getAttribute("sort");
	if (fScope == null) fScope = "ALL";
	if (fSort == null) fSort = "latest";

	SchoolLevel pickLevel = null;
	if (fLevel != null) {
		try { pickLevel = SchoolLevel.valueOf(fLevel); } catch (IllegalArgumentException e) { pickLevel = null; }
	}

	boolean ownPage = "own".equals(menu);
	String listUrl = ctx + (ownPage ? "/lecture/own" : "/lecture/list");

	// 정렬·페이지 링크에 붙일 지금 조건 (HTML 안이라 & 대신 &amp; / 예 : level=ELEM&amp;grade=3&amp;q=분수)
	String filterQs = "level=" + enc(fLevel) + "&amp;grade=" + enc(fGrade) + "&amp;subject=" + enc(fSubject)
			+ "&amp;q=" + enc(fQ) + "&amp;scope=" + enc(fScope.toLowerCase());

	String scopeLabel = "전체";
	try { scopeLabel = SearchScope.valueOf(fScope).getLabel(); } catch (IllegalArgumentException e) { scopeLabel = "전체"; }
%>
<link rel="stylesheet" href="<%= ctx %>/css/main.css">
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">

<div class="inner">

	<%-- ===================== 1. 화면 머리 ===================== --%>
	<div class="page-head">
<% if (ownPage) { %>
		<p class="page-kicker">모두의 강의실이 직접 만든 강의</p>
		<h1 class="page-title">자체제작 강의</h1>
		<p class="page-desc">다른 곳에서 찾기 어려운 단원을 팀이 직접 만들었어요.</p>
<% } else if (fQ != null) { %>
		<p class="page-kicker"><%= h(scopeLabel) %> 검색</p>
		<h1 class="page-title">'<%= h(fQ) %>' 검색 결과</h1>
<% } else { %>
		<p class="page-kicker">학교급 · 학년 · 과목별 무료 강의</p>
		<h1 class="page-title"><%= h(pageTitle == null ? "강의 목록" : pageTitle) %></h1>
<% } %>
	</div>

	<%-- ===================== 2. 검색 조건 ===================== --%>
	<form class="lec-filter" action="<%= listUrl %>" method="get" aria-label="강의 검색 조건">
		<div class="lf-field">
			<label for="lf-level">학교급</label>
			<select id="lf-level" name="level" class="js-cs-level">
				<option value="" data-max-grade="0">전체</option>
<% for (SchoolLevel level : SchoolLevel.values()) {
	if (level == SchoolLevel.NONE) continue; %>
				<option value="<%= level.name() %>" data-max-grade="<%= level.getMaxGrade() %>"<%= level == pickLevel ? " selected" : "" %>><%= level.getLabel() %></option>
<% } %>
			</select>
		</div>

		<div class="lf-field">
			<label for="lf-grade">학년</label>
			<select id="lf-grade" name="grade" class="js-cs-grade"<%= pickLevel == null ? " disabled" : "" %>>
				<option value="">전체</option>
<% if (pickLevel != null) {
	for (int g = 1; g <= pickLevel.getMaxGrade(); g++) { %>
				<option value="<%= g %>"<%= fGrade != null && fGrade == g ? " selected" : "" %>><%= g %>학년</option>
<%	}
} %>
			</select>
		</div>

		<div class="lf-field">
			<label for="lf-subject">과목</label>
			<select id="lf-subject" name="subject">
				<option value="">전체</option>
<% for (String subject : subjects) { %>
				<option value="<%= h(subject) %>"<%= subject.equals(fSubject) ? " selected" : "" %>><%= h(subject) %></option>
<% } %>
			</select>
		</div>

		<div class="lf-field lf-keyword">
			<label for="lf-q">검색어</label>
			<div class="lf-row">
				<label class="sr-only" for="lf-scope">검색 범위</label>
				<select id="lf-scope" name="scope">
<% for (SearchScope s : SearchScope.values()) { %>
					<option value="<%= s.name().toLowerCase() %>"<%= s.name().equals(fScope) ? " selected" : "" %>><%= s.getLabel() %></option>
<% } %>
				</select>
				<input id="lf-q" type="search" name="q" value="<%= h(fQ) %>" maxlength="50" placeholder="강의명이나 태그">
			</div>
		</div>

		<input type="hidden" name="sort" value="<%= h(fSort) %>">
		<button type="submit" class="btn btn-primary">검색</button>
		<a class="lf-reset" href="<%= listUrl %>">조건 지우기</a>
	</form>

	<%-- 학교급을 골랐으면 학년 바로가기 --%>
<% if (pickLevel != null) { %>
	<nav class="chip-row" aria-label="<%= pickLevel.getLabel() %> 학년 바로가기">
		<a class="chip" href="<%= listUrl %>?level=<%= pickLevel.name() %>"<%= fGrade == null ? " aria-current=\"page\"" : "" %>><%= pickLevel.getLabel() %> 전체</a>
<%	for (int g = 1; g <= pickLevel.getMaxGrade(); g++) { %>
		<a class="chip" href="<%= listUrl %>?level=<%= pickLevel.name() %>&amp;grade=<%= g %>"<%= fGrade != null && fGrade == g ? " aria-current=\"page\"" : "" %>><%= g %>학년</a>
<%	} %>
	</nav>
<% } %>

	<%-- ===================== 3. 개수 · 정렬 ===================== --%>
	<div class="list-tools">
		<p class="list-count" role="status">강의 <strong><%= String.format("%,d", count) %></strong>개</p>
		<ul class="sort-links" aria-label="정렬">
			<li><a href="<%= listUrl %>?<%= filterQs %>&amp;sort=latest"<%= "latest".equals(fSort) ? " aria-current=\"true\"" : "" %>>최신순</a></li>
			<li><a href="<%= listUrl %>?<%= filterQs %>&amp;sort=popular"<%= "popular".equals(fSort) ? " aria-current=\"true\"" : "" %>>인기순</a></li>
			<li><a href="<%= listUrl %>?<%= filterQs %>&amp;sort=rating"<%= "rating".equals(fSort) ? " aria-current=\"true\"" : "" %>>별점순</a></li>
		</ul>
	</div>

	<%-- ===================== 4. 강의 카드 ===================== --%>
<% if (lectureList.isEmpty()) { %>
	<div class="empty-box">
		<span class="empty-icon" aria-hidden="true">
			<svg viewBox="0 0 24 24" width="34" height="34"><circle cx="11" cy="11" r="6.5" fill="none" stroke="currentColor" stroke-width="1.6"/><path d="M20 20l-4-4" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>
		</span>
		<p class="empty-title"><%= fQ != null ? "검색 결과가 없어요" : "아직 등록된 강의가 없어요" %></p>
		<p class="empty-desc"><%= fQ != null ? "다른 검색어나 검색 범위로 다시 찾아보세요." : "좋은 무료 강의를 알고 있다면 추천해 주세요." %></p>
		<a class="btn btn-sm" href="<%= fQ != null ? listUrl : ctx + "/suggest" %>"><%= fQ != null ? "전체 강의 보기" : "강의 추천하기" %></a>
	</div>
<% } else { %>
	<ul class="lec-grid">
<%	for (LectureDTO lec : lectureList) {
		AccessSummaryDTO acc = null; %>
<%@ include file="/WEB-INF/views/lecture/card.jspf" %>
<%	} %>
	</ul>
<% } %>

	<%-- ===================== 5. 페이지 번호 ===================== --%>
<%
	int pgNow = nowPage;
	int pgTotal = totalPage;
	String pgUrl = listUrl + "?" + filterQs + "&amp;sort=" + enc(fSort) + "&amp;page=";
%>
<%@ include file="/WEB-INF/views/common/paging.jspf" %>
</div>

<script src="<%= ctx %>/js/main.js" defer></script>
<%@ include file="/WEB-INF/views/common/footer.jspf" %>
