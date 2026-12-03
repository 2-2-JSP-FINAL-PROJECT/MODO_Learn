<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, com.modo.lecture.dto.LectureDTO, com.modo.lecture.dto.SearchScope, com.modo.access.dto.AccessSummaryDTO,
		com.modo.common.enums.Difficulty, com.modo.common.enums.SourceType" %>
<%--
	강의 목록 · 검색 결과 · 자체제작 강의 (현호작성)
	/lecture/list (LectureController.showList) 와 /lecture/own (own.jsp 가 이 화면을 include) 이 같이 쓴다

	컨트롤러가 넘기는 값
		lectureList : List<LectureDTO>   count, page, totalPage : Integer
		subjects    : List<String>       과목 선택 목록
		level, subject, q, scope(ALL/TITLE/TAG), sort(latest/popular/rating) : String    grade : Integer
		difficulties, sources : List<String> (왼쪽 필터)    caption, sign : Boolean (자막·수어)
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
	boolean fCaption = Boolean.TRUE.equals(request.getAttribute("caption"));   // 자막 있는 강의만
	boolean fSign = Boolean.TRUE.equals(request.getAttribute("sign"));         // 수어 있는 강의만
	// 왼쪽 필터에서 체크한 난이도 · 출처 (여러 개, 예 : [BASIC, NORMAL])
	@SuppressWarnings("unchecked")
	List<String> fDifficulties = (List<String>) request.getAttribute("difficulties");
	@SuppressWarnings("unchecked")
	List<String> fSources = (List<String>) request.getAttribute("sources");
	if (fDifficulties == null) fDifficulties = java.util.Collections.emptyList();
	if (fSources == null) fSources = java.util.Collections.emptyList();

	// COMMON = 공통 강의 (학교급 없는 강의만, 학년 선택 없음)
	boolean commonPage = "COMMON".equals(fLevel);
	SchoolLevel pickLevel = null;
	if (fLevel != null && !commonPage) {
		try { pickLevel = SchoolLevel.valueOf(fLevel); } catch (IllegalArgumentException e) { pickLevel = null; }
	}
	// 학년 없는 강의 칩 이름 (예 : 초등 공통)
	String pickShort = pickLevel == SchoolLevel.ELEM ? "초등" : pickLevel == SchoolLevel.MIDDLE ? "중등" : "고등";

	boolean ownPage = "own".equals(menu);
	String listUrl = ctx + (ownPage ? "/lecture/own" : "/lecture/list");

	// 초기화 : 지금 보고 있는 탭의 처음 화면으로 (예 : 초등학교 탭이면 level=ELEM 만 남긴다)
	String resetUrl = (ownPage || fLevel == null) ? listUrl : listUrl + "?level=" + enc(fLevel);

	// 정렬·페이지 링크에 붙일 지금 조건 (HTML 안이라 & 대신 &amp; / 예 : level=ELEM&amp;grade=3&amp;q=분수)
	String filterQs = "level=" + enc(fLevel) + "&amp;grade=" + enc(fGrade) + "&amp;subject=" + enc(fSubject)
			+ "&amp;q=" + enc(fQ) + "&amp;scope=" + enc(fScope.toLowerCase())
			+ (fCaption ? "&amp;caption=Y" : "") + (fSign ? "&amp;sign=Y" : "");
	for (String d : fDifficulties) filterQs += "&amp;difficulty=" + enc(d);
	for (String s : fSources) filterQs += "&amp;source=" + enc(s);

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
		<p class="page-kicker"><%= commonPage ? "학교급 · 학년 구분 없이 누구나 듣는 강의" : "학교급 · 학년 · 과목별 무료 강의" %></p>
		<h1 class="page-title"><%= h(pageTitle == null ? "강의 목록" : pageTitle) %></h1>
<% } %>
	</div>

	<%-- ===================== 2. 검색 조건 ===================== --%>
	<form id="lec-search" class="lec-filter" action="<%= listUrl %>" method="get" aria-label="강의 검색 조건">
		<div class="lf-field">
			<label for="lf-level">학교급</label>
			<select id="lf-level" name="level" class="js-cs-level">
				<option value="" data-max-grade="0">전체</option>
<% for (SchoolLevel level : SchoolLevel.values()) {
	if (level == SchoolLevel.NONE) continue; %>
				<option value="<%= level.name() %>" data-max-grade="<%= level.getMaxGrade() %>" data-common-label="<%= level == SchoolLevel.ELEM ? "초등" : level == SchoolLevel.MIDDLE ? "중등" : "고등" %> 공통"<%= level == pickLevel ? " selected" : "" %>><%= level.getLabel() %></option>
<% } %>
				<option value="COMMON" data-max-grade="0"<%= commonPage ? " selected" : "" %>>공통 강의</option>
			</select>
		</div>

		<div class="lf-field">
			<label for="lf-grade">학년</label>
			<select id="lf-grade" name="grade" class="js-cs-grade"<%= pickLevel == null ? " disabled" : "" %>>
				<option value="">전체</option>
<% if (pickLevel != null) {
	for (int g = 1; g <= pickLevel.getMaxGrade(); g++) { %>
				<option value="<%= g %>"<%= fGrade != null && fGrade == g ? " selected" : "" %>><%= g %>학년</option>
<%	} %>
				<option value="0"<%= fGrade != null && fGrade == 0 ? " selected" : "" %>><%= pickShort %> 공통</option>
<% } %>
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

		<%-- 고른 조건을 태그로 보여 준다 (main.js 가 그림 / X 를 누르면 그 조건만 비움) --%>
		<div class="lf-tags">
			<span class="lf-tags-title">선택한 조건</span>
			<ul class="lf-tag-list js-lf-tags" aria-label="선택한 검색 조건"></ul>
			<p class="lf-tags-empty js-lf-empty">선택한 조건이 없어요</p>
			<a class="lf-reset" href="<%= resetUrl %>">
				<svg viewBox="0 0 24 24" width="15" height="15" aria-hidden="true"><path d="M4 12a8 8 0 1 0 2.4-5.7M4 4v4.5h4.5" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
				초기화
			</a>
		</div>
	</form>

	<%-- 학교급을 골랐으면 학년 바로가기 --%>
<% if (pickLevel != null) { %>
	<nav class="chip-row" aria-label="<%= pickLevel.getLabel() %> 학년 바로가기">
		<a class="chip" href="<%= listUrl %>?level=<%= pickLevel.name() %>"<%= fGrade == null ? " aria-current=\"page\"" : "" %>><%= pickLevel.getLabel() %> 전체</a>
<%	for (int g = 1; g <= pickLevel.getMaxGrade(); g++) { %>
		<a class="chip" href="<%= listUrl %>?level=<%= pickLevel.name() %>&amp;grade=<%= g %>"<%= fGrade != null && fGrade == g ? " aria-current=\"page\"" : "" %>><%= g %>학년</a>
<%	} %>
		<%-- 학년 없는 강의 (전체를 누르거나 이걸 눌러야만 나온다) --%>
		<a class="chip" href="<%= listUrl %>?level=<%= pickLevel.name() %>&amp;grade=0"<%= fGrade != null && fGrade == 0 ? " aria-current=\"page\"" : "" %>><%= pickShort %> 공통</a>
	</nav>
<% } %>

	<div class="lec-layout">

	<%-- ===================== 3-1. 왼쪽 필터 (난이도 · 출처 · 자막/수어) : 강의 개수 줄 높이부터 목록 옆에 =====================
		체크박스는 오른쪽 검색 form 에 속한다 (form="lec-search") -> 필터 적용 또는 검색 버튼으로 같이 보낸다
		data-tag : 조건 태그에 보일 글자 (main.js 5번) --%>
	<aside class="lec-side" aria-labelledby="side-title">
		<h2 id="side-title" class="side-title">필터</h2>

		<fieldset class="side-group">
			<legend>난이도</legend>
<% for (Difficulty d : Difficulty.values()) { %>
			<label class="side-check"><input type="checkbox" form="lec-search" name="difficulty" value="<%= d.name() %>" data-tag="난이도 <%= d.getLabel() %>"<%= fDifficulties.contains(d.name()) ? " checked" : "" %>> <%= d.getLabel() %></label>
<% } %>
		</fieldset>

		<fieldset class="side-group">
			<legend>출처</legend>
<% for (SourceType s : SourceType.values()) { %>
			<label class="side-check"><input type="checkbox" form="lec-search" name="source" value="<%= s.name() %>" data-tag="출처 <%= s.getLabel() %>"<%= fSources.contains(s.name()) ? " checked" : "" %>> <%= s.getLabel() %></label>
<% } %>
		</fieldset>

		<%-- 관리자가 확인한 것만 (둘 다 고르면 둘 다 있는 강의) --%>
		<fieldset class="side-group">
			<legend>자막 · 수어</legend>
			<label class="side-check"><input id="lf-caption" type="checkbox" form="lec-search" name="caption" value="Y" data-tag="자막 있음"<%= fCaption ? " checked" : "" %>> 자막 있음</label>
			<label class="side-check"><input id="lf-sign" type="checkbox" form="lec-search" name="sign" value="Y" data-tag="수어 있음"<%= fSign ? " checked" : "" %>> 수어 있음</label>
		</fieldset>

		<button type="submit" form="lec-search" class="btn btn-primary side-apply">필터 적용</button>
	</aside>

	<div class="lec-main">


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

	</div><%-- /.lec-main --%>
	</div><%-- /.lec-layout --%>
</div>

<script src="<%= ctx %>/js/main.js" defer></script>
<%@ include file="/WEB-INF/views/common/footer.jspf" %>
