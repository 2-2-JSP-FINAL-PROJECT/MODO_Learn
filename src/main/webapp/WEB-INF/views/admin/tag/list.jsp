<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.tag.dto.TagDTO" %>
<%--
	관리자 태그 목록 (현호작성) - /admin/tag/list (AdminTagController)
	컨트롤러가 넘기는 값 : tagList (List<TagDTO>, 태그별 강의 수 포함), tagName (등록 실패한 이름), error
	처리 결과는 ?done= (add / edit / delete)
	강의에 태그 붙이기는 강의 관리 > 태그 (/admin/tag/lecture?lecId=) 에서 한다
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<TagDTO> tagList = (List<TagDTO>) request.getAttribute("tagList");
	if (tagList == null) tagList = Collections.emptyList();

	String newTagName = (String) request.getAttribute("tagName");
	String error = (String) request.getAttribute("error");
	String done = request.getParameter("done");
	String doneMsg = "add".equals(done) ? "태그를 등록했어요." : "edit".equals(done) ? "태그 이름을 바꿨어요."
			: "delete".equals(done) ? "태그를 삭제했어요. 강의에 붙어 있던 것도 함께 떨어졌어요." : null;

	String adminMenu = "tag";
	String tagUrl = ctx + "/admin/tag";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">태그 관리</h1>
			<p class="my-desc">태그 <strong><%= tagList.size() %></strong>개 · 강의에 태그를 붙이면 헤더 검색에서 "태그"로 찾을 수 있어요.</p>

<% if (doneMsg != null) { %>
			<p class="flash flash-ok" role="status"><%= doneMsg %></p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<form class="lec-filter" action="<%= tagUrl %>/write" method="post">
				<div class="lf-field lf-keyword">
					<label for="tag-new">새 태그</label>
					<input id="tag-new" type="text" name="tagName" value="<%= h(newTagName) %>" maxlength="20" required
						placeholder="예 : 개념 (# 없이, 띄어쓰기 없이)">
				</div>
				<button type="submit" class="btn btn-primary">등록</button>
			</form>

<% if (tagList.isEmpty()) { %>
			<div class="empty-box" style="margin-top: 20px;">
				<p class="empty-title">등록된 태그가 없어요</p>
				<p class="empty-desc">강의에 태그를 붙이면 없는 태그는 자동으로 만들어져요.</p>
			</div>
<% } else { %>
			<div class="table-wrap">
				<table class="data-table">
					<caption class="sr-only">태그 목록</caption>
					<thead>
						<tr><th scope="col">태그</th><th scope="col">붙은 강의</th><th scope="col">등록일</th><th scope="col">관리</th></tr>
					</thead>
					<tbody>
<%	for (TagDTO t : tagList) { %>
						<tr>
							<th scope="row"><a class="link-btn" href="<%= ctx %>/lecture/list?scope=tag&amp;q=<%= enc(t.getTagName()) %>">#<%= h(t.getTagName()) %></a></th>
							<td class="num"><%= t.getLectureCount() %>개</td>
							<td class="num"><%= t.getRegDate() == null ? "" : t.getRegDate().toLocalDate() %></td>
							<td>
								<div class="row-actions">
									<a class="link-btn" href="<%= tagUrl %>/edit?tagId=<%= t.getTagId() %>">이름 바꾸기<span class="sr-only"> : #<%= h(t.getTagName()) %></span></a>
									<form action="<%= tagUrl %>/delete" method="post" onsubmit="return confirm('태그를 삭제하면 강의에 붙은 것도 함께 떨어져요. 삭제할까요?');">
										<input type="hidden" name="tagId" value="<%= t.getTagId() %>">
										<button type="submit" class="link-btn danger">삭제<span class="sr-only"> : #<%= h(t.getTagName()) %></span></button>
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
