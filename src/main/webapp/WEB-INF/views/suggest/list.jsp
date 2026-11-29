<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.suggestion.dto.SuggestionDTO, com.modo.suggestion.dto.SuggestionStatus" %>
<%--
	내 강의 추천 (현호작성) - /suggest/list?page= (SuggestionController)
	컨트롤러가 넘기는 값 : suggestionList (List<SuggestionDTO>), count, page, totalPage, error
	처리 결과는 ?done= (add / edit / delete)
	검토 대기(WAIT) 일 때만 고치기·삭제할 수 있다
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

	String error = (String) request.getAttribute("error");
	String done = request.getParameter("done");
	String doneMsg = null;
	if ("add".equals(done)) doneMsg = "추천을 보냈어요. 운영자가 확인하면 결과를 알려 드려요.";
	else if ("edit".equals(done)) doneMsg = "추천을 고쳤어요.";
	else if ("delete".equals(done)) doneMsg = "추천을 취소했어요.";

	String myMenu = "suggest";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/mypage/nav.jspf" %>

		<div class="my-content">
			<div class="list-tools" style="margin-top: 0;">
				<div>
					<h1 class="my-title">내 강의 추천</h1>
					<p class="my-desc">추천한 강의 <strong><%= count %></strong>개 · 검토 대기일 때만 고치거나 취소할 수 있어요.</p>
				</div>
				<a class="btn btn-primary btn-sm" href="<%= ctx %>/suggest/write">새 강의 추천하기</a>
			</div>

<% if (doneMsg != null) { %>
			<p class="flash flash-ok" role="status"><%= doneMsg %></p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (suggestionList.isEmpty()) { %>
			<div class="empty-box" style="margin-top: 20px;">
				<p class="empty-title">아직 추천한 강의가 없어요</p>
				<p class="empty-desc">좋은 무료 강의를 알고 있다면 알려 주세요. 승인되면 모두가 볼 수 있어요.</p>
				<a class="btn btn-sm" href="<%= ctx %>/suggest/write">강의 추천하기</a>
			</div>
<% } else { %>
			<div class="table-wrap">
				<table class="data-table">
					<caption class="sr-only">내 강의 추천 목록</caption>
					<thead>
						<tr><th scope="col">강의명</th><th scope="col">분류</th><th scope="col">상태</th><th scope="col">추천일</th><th scope="col">관리</th></tr>
					</thead>
					<tbody>
<%	for (SuggestionDTO s : suggestionList) { %>
						<tr>
							<td>
								<a class="link-btn" href="<%= h(s.getSugUrl()) %>" target="_blank" rel="noopener noreferrer"><%= h(s.getTitle()) %><span class="sr-only"> (새 창 열림)</span></a>
<%		if (s.getSugStatus() == SuggestionStatus.REJECTED && s.getRejectReason() != null) { %>
								<p class="form-help">반려 사유 : <%= h(s.getRejectReason()) %></p>
<%		} %>
							</td>
							<td><%= h(s.getCategoryName()) %></td>
							<td><span class="badge<%= s.getSugStatus() == SuggestionStatus.APPROVED ? " badge-own" : s.getSugStatus() == SuggestionStatus.REJECTED ? " badge-hot" : "" %>"><%= s.getSugStatus().getLabel() %></span></td>
							<td class="num"><%= s.getRegDate() == null ? "" : s.getRegDate().toLocalDate() %></td>
							<td>
								<div class="row-actions">
<%		if (s.isWaiting()) { %>
									<a class="link-btn" href="<%= ctx %>/suggest/edit?sugId=<%= s.getSugId() %>">고치기<span class="sr-only"> : <%= h(s.getTitle()) %></span></a>
									<form action="<%= ctx %>/suggest/delete" method="post" onsubmit="return confirm('추천을 취소할까요?');">
										<input type="hidden" name="sugId" value="<%= s.getSugId() %>">
										<button type="submit" class="link-btn danger">취소<span class="sr-only"> : <%= h(s.getTitle()) %></span></button>
									</form>
<%		} else if (s.getLecId() != null) { %>
									<a class="link-btn" href="<%= ctx %>/lecture/detail?lecId=<%= s.getLecId() %>">강의 보기<span class="sr-only"> : <%= h(s.getTitle()) %></span></a>
<%		} else { %>
									<span class="form-help">-</span>
<%		} %>
								</div>
							</td>
						</tr>
<%	} %>
					</tbody>
				</table>
			</div>
<% } %>

<%
	int pgNow = nowPage;
	int pgTotal = totalPage;
	String pgUrl = ctx + "/suggest/list?page=";
%>
<%@ include file="/WEB-INF/views/common/paging.jspf" %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
