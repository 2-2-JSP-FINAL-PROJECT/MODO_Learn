<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="com.modo.notice.dto.NoticeDTO, com.modo.notice.dto.NoticeType" %>
<%--
	공지사항 상세 (성환작성) - /notice/detail?id= (NoticeController, 조회수 +1)
	컨트롤러가 넘기는 값 : notice, error
--%>
<% request.setAttribute("pageTitle", "공지사항"); request.setAttribute("menu", "notice"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	NoticeDTO notice = (NoticeDTO) request.getAttribute("notice");
	String error = (String) request.getAttribute("error");
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">
<link rel="stylesheet" href="<%= ctx %>/css/board.css">

<div class="inner">

<% if (error != null) { %>
	<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (notice != null) { %>
	<article class="board-article">
		<div class="board-badges">
			<span class="badge<%= notice.getNoticeType() == NoticeType.EVENT ? " badge-hot" : notice.getNoticeType() == NoticeType.INFO ? " badge-new" : " badge-own" %>"><%= notice.getNoticeType().getLabel() %></span>
		</div>
		<h1 class="board-title"><%= h(notice.getTitle()) %></h1>
		<p class="board-meta">
			<span><%= notice.getRegDate().toLocalDate() %></span>
			<span>조회 <%= notice.getViewCount() %></span>
		</p>
		<div class="board-content"><%= h(notice.getContent()) %></div>
	</article>
<% } %>

	<div class="board-bottom">
		<a class="btn" href="<%= ctx %>/notice/list">목록으로</a>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
