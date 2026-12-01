<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, com.modo.notice.dto.NoticeDTO, com.modo.notice.dto.NoticeType" %>
<%--
	공지사항 관리 (성환작성) - /admin/notice/list (AdminNoticeController)
	컨트롤러가 넘기는 값 : noticeList (전체 구분, 고정글 먼저), error
	수정 : /admin/notice/edit?id=   삭제 : POST /admin/notice/delete (noticeId)
--%>
<% request.setAttribute("pageTitle", "공지사항 관리"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<NoticeDTO> noticeList = (List<NoticeDTO>) request.getAttribute("noticeList");
	String error = (String) request.getAttribute("error");

	String adminMenu = "notice";   // 왼쪽 관리자 메뉴에서 "공지사항 관리"를 강조
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">
<link rel="stylesheet" href="<%= ctx %>/css/board.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<div class="list-tools" style="margin-top: 0;">
				<div>
					<h1 class="my-title">공지사항 관리</h1>
					<p class="my-desc">공지 <strong><%= noticeList == null ? 0 : noticeList.size() %></strong>개 · 상단 고정한 공지는 목록 맨 위에 보여요.</p>
				</div>
				<a class="btn btn-primary btn-sm" href="<%= ctx %>/admin/notice/write">공지 등록</a>
			</div>

<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (noticeList != null && noticeList.isEmpty()) { %>
			<p class="board-empty">등록된 공지가 없어요.</p>
<% } else if (noticeList != null) { %>
			<div class="table-wrap">
				<table class="data-table board-table">
					<caption class="sr-only">공지사항 관리 목록</caption>
					<thead>
						<tr>
							<th scope="col" class="center">번호</th>
							<th scope="col" class="center">구분</th>
							<th scope="col">제목</th>
							<th scope="col" class="center">고정</th>
							<th scope="col" class="center">배너</th>
							<th scope="col" class="center hide-sm">조회</th>
							<th scope="col" class="center hide-sm">작성일</th>
							<th scope="col">관리</th>
						</tr>
					</thead>
					<tbody>
<%	for (NoticeDTO n : noticeList) { %>
						<tr>
							<td class="center"><%= n.getNoticeId() %></td>
							<td class="center"><span class="badge<%= n.getNoticeType() == NoticeType.EVENT ? " badge-hot" : n.getNoticeType() == NoticeType.INFO ? " badge-new" : " badge-own" %>"><%= n.getNoticeType().getLabel() %></span></td>
							<td class="title"><a href="<%= ctx %>/notice/detail?id=<%= n.getNoticeId() %>"><%= h(n.getTitle()) %></a></td>
							<td class="center"><%= n.getPinYn().isYes() ? "<span class=\"pin-mark\">📌<span class=\"sr-only\">고정</span></span>" : "-" %></td>
							<td class="center"><%= n.getBannerYn().isYes() ? "<span class=\"pin-mark\">✔<span class=\"sr-only\">배너</span></span>" : "-" %></td>
							<td class="center hide-sm"><%= n.getViewCount() %></td>
							<td class="center hide-sm"><%= n.getRegDate().toLocalDate() %></td>
							<td>
								<div class="row-actions">
									<a class="link-btn" href="<%= ctx %>/admin/notice/edit?id=<%= n.getNoticeId() %>">수정<span class="sr-only"> : <%= h(n.getTitle()) %></span></a>
									<form action="<%= ctx %>/admin/notice/delete" method="post" onsubmit="return confirm('이 공지를 삭제할까요?');">
										<input type="hidden" name="noticeId" value="<%= n.getNoticeId() %>">
										<button type="submit" class="link-btn danger">삭제<span class="sr-only"> : <%= h(n.getTitle()) %></span></button>
									</form>
								</div>
							</td>
						</tr>
<%	} %>
					</tbody>
				</table>
			</div>
<% } %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
