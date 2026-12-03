<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.suggestion.dto.SuggestionDTO, com.modo.suggestion.dto.SuggestionStatus" %>
<%--
	관리자 강의 추천 목록 (현호작성) - /admin/suggest/list?status=&page= (AdminSuggestionController)
	컨트롤러가 넘기는 값 : suggestionList (검토 대기 먼저), count, page, totalPage, status (WAIT/APPROVED/REJECTED, 없으면 전체), error
	처리 결과는 ?done=approve&lecId= / ?done=reject
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<SuggestionDTO> suggestionList = (List<SuggestionDTO>) request.getAttribute("suggestionList");
	if (suggestionList == null) suggestionList = Collections.emptyList();

	Integer count = (Integer) request.getAttribute("count");
	Integer nowPage = (Integer) request.getAttribute("page");
	Integer totalPage = (Integer) request.getAttribute("totalPage");
	if (count == null) count = suggestionList.size();
	if (nowPage == null) nowPage = 1;
	if (totalPage == null) totalPage = 1;

	String status = (String) request.getAttribute("status");
	String error = (String) request.getAttribute("error");
	String done = request.getParameter("done");
	String newLecId = request.getParameter("lecId");

	String adminMenu = "suggest";
	String sugUrl = ctx + "/admin/suggest";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">강의 추천 검토</h1>
			<p class="my-desc">회원이 추천한 강의 <strong><%= count %></strong>개 · 승인하면 강의·태그·자막 정보가 한 번에 등록돼요.</p>

<% if ("approve".equals(done)) { %>
			<p class="flash flash-ok" role="status">승인해서 강의로 등록했어요.
<%	if (newLecId != null && newLecId.matches("\\d+")) { %>
				<a class="link-btn" href="<%= ctx %>/lecture/detail?lecId=<%= newLecId %>">등록된 강의 보기</a>
<%	} %>
			</p>
<% } else if ("reject".equals(done)) { %>
			<p class="flash flash-ok" role="status">반려했어요. 회원이 내 강의 추천에서 반려 사유를 볼 수 있어요.</p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<nav class="chip-row" aria-label="처리 상태로 보기">
				<a class="chip" href="<%= sugUrl %>/list"<%= status == null ? " aria-current=\"page\"" : "" %>>전체</a>
<% for (SuggestionStatus s : SuggestionStatus.values()) { %>
				<a class="chip" href="<%= sugUrl %>/list?status=<%= s.name() %>"<%= s.name().equals(status) ? " aria-current=\"page\"" : "" %>><%= s.getLabel() %></a>
<% } %>
			</nav>

<% if (suggestionList.isEmpty()) { %>
			<div class="empty-box" style="margin-top: 20px;">
				<p class="empty-title">추천이 없어요</p>
			</div>
<% } else { %>
			<div class="table-wrap">
				<table class="data-table">
					<caption class="sr-only">강의 추천 목록</caption>
					<thead>
						<tr><th scope="col">번호</th><th scope="col">강의명</th><th scope="col">분류</th><th scope="col">추천한 회원</th><th scope="col">상태</th><th scope="col">추천일</th><th scope="col">검토</th></tr>
					</thead>
					<tbody>
<%	for (SuggestionDTO s : suggestionList) { %>
						<tr>
							<td class="num"><%= s.getSugId() %></td>
							<th scope="row"><%= h(s.getTitle()) %></th>
							<td><%= h(s.getCategoryName()) %></td>
							<td><%= h(s.getWriterName()) %></td>
							<td><span class="badge<%= s.getSugStatus() == SuggestionStatus.APPROVED ? " badge-own" : s.getSugStatus() == SuggestionStatus.REJECTED ? " badge-hot" : " badge-new" %>"><%= s.getSugStatus().getLabel() %></span></td>
							<td class="num"><%= s.getRegDate() == null ? "" : s.getRegDate().toLocalDate() %></td>
							<td><a class="link-btn" href="<%= sugUrl %>/detail?sugId=<%= s.getSugId() %>"><%= s.isWaiting() ? "검토하기" : "보기" %><span class="sr-only"> : <%= h(s.getTitle()) %></span></a></td>
						</tr>
<%	} %>
					</tbody>
				</table>
			</div>
<% } %>

<%
	int pgNow = nowPage;
	int pgTotal = totalPage;
	String pgUrl = sugUrl + "/list?status=" + enc(status) + "&amp;page=";
%>
<%@ include file="/WEB-INF/views/common/paging.jspf" %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
