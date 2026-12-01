<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, com.modo.notice.dto.NoticeDTO, com.modo.notice.dto.NoticeType, com.modo.notice.dto.NoticeSearchField" %>
<%--
	공지사항 목록 (성환작성) - /notice/list?type=&field=&keyword= (NoticeController)
	컨트롤러가 넘기는 값 : noticeList (고정글 먼저), type (NOTICE/EVENT/INFO, 없으면 전체), error,
	                     field, keyword (검색 안 하면 null)
--%>
<% request.setAttribute("pageTitle", "공지사항"); request.setAttribute("menu", "notice"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<NoticeDTO> noticeList = (List<NoticeDTO>) request.getAttribute("noticeList");
	NoticeType type = (NoticeType) request.getAttribute("type");   // 지금 고른 탭 (전체면 null)
	String error = (String) request.getAttribute("error");

	// 검색 조건 (검색 후에도 입력칸에 그대로 남겨 두려고)
	NoticeSearchField field = (NoticeSearchField) request.getAttribute("field");
	String keyword = (String) request.getAttribute("keyword");
	if (field == null) field = NoticeSearchField.TITLE_CONTENT;
	boolean searching = (keyword != null);   // 검색어가 있으면 "검색 중"

	// 탭을 눌러도 검색어는 유지 (enc() : header.jspf 에 있는 주소용 글자 변환)
	String keepSearch = searching ? "field=" + field.name() + "&amp;keyword=" + enc(keyword) : "";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">
<link rel="stylesheet" href="<%= ctx %>/css/board.css">

<div class="inner">
	<%-- 목록 머리 : 왼쪽 제목 / 오른쪽 검색 (휴대폰에서는 제목 아래로) --%>
	<div class="board-head">
		<div class="page-head">
			<h1 class="page-title">공지사항</h1>
			<p class="page-desc">모두의 강의실 소식과 이벤트, 이용 안내를 알려 드려요.</p>
		</div>

		<%-- 검색 : GET 이라서 결과 주소를 공유·새로고침할 수 있음 (이름에 q, scope 는 쓰지 않음) --%>
		<form class="board-search" role="search" aria-label="공지사항 검색" action="<%= ctx %>/notice/list" method="get">
			<label class="sr-only" for="board-type">분류</label>
			<select id="board-type" name="type">
				<option value="">전체</option>
<%	for (NoticeType t : NoticeType.values()) { %>
				<option value="<%= t.name() %>"<%= t == type ? " selected" : "" %>><%= t.getLabel() %></option>
<%	} %>
			</select>

			<label class="sr-only" for="board-field">검색 대상</label>
			<select id="board-field" name="field">
<%	for (NoticeSearchField f : NoticeSearchField.values()) { %>
				<option value="<%= f.name() %>"<%= f == field ? " selected" : "" %>><%= f.getLabel() %></option>
<%	} %>
			</select>

			<label class="sr-only" for="board-keyword">검색어</label>
			<input id="board-keyword" type="search" name="keyword" value="<%= h(keyword) %>" maxlength="50" placeholder="검색어를 입력하세요">
			<button type="submit" class="board-search-btn">
				<svg viewBox="0 0 24 24" width="20" height="20" aria-hidden="true"><circle cx="11" cy="11" r="7" fill="none" stroke="currentColor" stroke-width="2"/><path d="M20 20l-4-4" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
				<span class="sr-only">검색</span>
			</button>
		</form>
	</div>

	<%-- 탭 : 전체 + NoticeType 값마다 하나씩 (팀 공통 .chip 모양) / 검색 중이면 검색어를 이어서 넘김 --%>
	<nav class="chip-row" aria-label="공지 구분">
		<a class="chip<%= type == null ? " on" : "" %>" href="<%= ctx %>/notice/list<%= searching ? "?" + keepSearch : "" %>"<%= type == null ? " aria-current=\"page\"" : "" %>>전체</a>
<%	for (NoticeType t : NoticeType.values()) { %>
		<a class="chip<%= t == type ? " on" : "" %>" href="<%= ctx %>/notice/list?type=<%= t.name() %><%= searching ? "&amp;" + keepSearch : "" %>"<%= t == type ? " aria-current=\"page\"" : "" %>><%= t.getLabel() %></a>
<%	} %>
	</nav>

<% if (searching && noticeList != null) { %>   <%-- 오류로 목록을 못 가져왔으면 개수도 안 보여 줌 --%>
	<div class="list-tools">
		<p class="form-help">검색 결과 <strong><%= noticeList.size() %></strong>개</p>
	</div>
<% } %>

<% if (error != null) { %>
	<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (noticeList != null && noticeList.isEmpty() && searching) { %>
	<div class="board-empty">
		<p>‘<strong><%= h(keyword) %></strong>’에 대한 검색 결과가 없어요.</p>
		<a class="btn btn-sm" href="<%= ctx %>/notice/list">전체 목록 보기</a>
	</div>
<% } else if (noticeList != null && noticeList.isEmpty()) { %>
	<p class="board-empty">등록된 공지가 없어요.</p>
<% } else if (noticeList != null) { %>
	<div class="table-wrap">
		<table class="data-table board-table">
			<caption class="sr-only">공지사항 목록</caption>
			<thead>
				<tr>
					<th scope="col" class="center">번호</th>
					<th scope="col" class="center">구분</th>
					<th scope="col">제목</th>
					<th scope="col" class="center hide-sm">조회</th>
					<th scope="col" class="center hide-sm">작성일</th>
				</tr>
			</thead>
			<tbody>
<%	for (NoticeDTO n : noticeList) {
		boolean pin = n.getPinYn().isYes(); %>
				<tr<%= pin ? " class=\"is-pin\"" : "" %>>
					<td class="center"><%= pin ? "<span class=\"pin-mark\">📌<span class=\"sr-only\">상단 고정</span></span>" : String.valueOf(n.getNoticeId()) %></td>
					<td class="center"><span class="badge<%= n.getNoticeType() == NoticeType.EVENT ? " badge-hot" : n.getNoticeType() == NoticeType.INFO ? " badge-new" : " badge-own" %>"><%= n.getNoticeType().getLabel() %></span></td>
					<td class="title"><a href="<%= ctx %>/notice/detail?id=<%= n.getNoticeId() %>"><%= h(n.getTitle()) %></a></td>
					<td class="center hide-sm"><%= n.getViewCount() %></td>
					<td class="center hide-sm"><%= n.getRegDate().toLocalDate() %></td>
				</tr>
<%	} %>
			</tbody>
		</table>
	</div>
<% } %>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
