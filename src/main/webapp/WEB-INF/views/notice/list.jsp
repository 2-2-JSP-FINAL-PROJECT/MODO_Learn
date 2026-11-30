<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, com.modo.notice.dto.NoticeDTO, com.modo.notice.dto.NoticeType" %>
<%--
	공지사항 목록 (성환작성) - /notice/list?type= (NoticeController)
	컨트롤러가 넘기는 값 : noticeList (고정글 먼저), type (NOTICE/EVENT/INFO, 없으면 전체), error
--%>
<% request.setAttribute("pageTitle", "공지사항"); request.setAttribute("menu", "notice"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<NoticeDTO> noticeList = (List<NoticeDTO>) request.getAttribute("noticeList");
	NoticeType type = (NoticeType) request.getAttribute("type");   // 지금 고른 탭 (전체면 null)
	String error = (String) request.getAttribute("error");
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">
<link rel="stylesheet" href="<%= ctx %>/css/board.css">

<div class="inner">
	<div class="page-head">
		<h1 class="page-title">공지사항</h1>
		<p class="page-desc">모두의 강의실 소식과 이벤트, 이용 안내를 알려 드려요.</p>
	</div>

	<%-- 탭 : 전체 + NoticeType 값마다 하나씩 (팀 공통 .chip 모양) --%>
	<nav class="chip-row" aria-label="공지 구분">
		<a class="chip<%= type == null ? " on" : "" %>" href="<%= ctx %>/notice/list"<%= type == null ? " aria-current=\"page\"" : "" %>>전체</a>
<%	for (NoticeType t : NoticeType.values()) { %>
		<a class="chip<%= t == type ? " on" : "" %>" href="<%= ctx %>/notice/list?type=<%= t.name() %>"<%= t == type ? " aria-current=\"page\"" : "" %>><%= t.getLabel() %></a>
<%	} %>
	</nav>

<% if (error != null) { %>
	<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (noticeList != null && noticeList.isEmpty()) { %>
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
