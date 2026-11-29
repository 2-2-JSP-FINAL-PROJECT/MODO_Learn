<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.category.dto.CategoryDTO" %>
<%--
	관리자 분류 목록 (현호작성) - /admin/category/list?schoolLevel= (AdminCategoryController)
	컨트롤러가 넘기는 값 : categoryList (List<CategoryDTO>), schoolLevel (고른 학교급, 없으면 전체), error
	처리 결과는 ?done= (add / edit / delete)
	학교급·학년·과목이 비어 있으면 "전체" 분류 (예 : 전체 / 전체 수학 / 초등학교 전체 과목)
--%>
<% request.setAttribute("pageTitle", "분류 관리"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<CategoryDTO> categoryList = (List<CategoryDTO>) request.getAttribute("categoryList");
	if (categoryList == null) categoryList = Collections.emptyList();

	String fLevel = (String) request.getAttribute("schoolLevel");
	String error = (String) request.getAttribute("error");
	String done = request.getParameter("done");
	String doneMsg = "add".equals(done) ? "분류를 등록했어요." : "edit".equals(done) ? "분류를 고쳤어요." : "delete".equals(done) ? "분류를 삭제했어요." : null;

	String adminMenu = "category";
	String catUrl = ctx + "/admin/category";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<div class="list-tools" style="margin-top: 0;">
				<div>
					<h1 class="my-title">분류 관리</h1>
					<p class="my-desc">학교급 · 학년 · 과목 분류 <strong><%= categoryList.size() %></strong>개 · 비워 두면 "전체"로 쓰여요.</p>
				</div>
				<a class="btn btn-primary btn-sm" href="<%= catUrl %>/write">분류 등록</a>
			</div>

<% if (doneMsg != null) { %>
			<p class="flash flash-ok" role="status"><%= doneMsg %></p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<nav class="chip-row" aria-label="학교급으로 보기">
				<a class="chip" href="<%= catUrl %>/list"<%= fLevel == null ? " aria-current=\"page\"" : "" %>>전체</a>
<% for (SchoolLevel level : SchoolLevel.values()) {
	if (level == SchoolLevel.NONE) continue; %>
				<a class="chip" href="<%= catUrl %>/list?schoolLevel=<%= level.name() %>"<%= level.name().equals(fLevel) ? " aria-current=\"page\"" : "" %>><%= level.getLabel() %></a>
<% } %>
			</nav>

<% if (categoryList.isEmpty()) { %>
			<div class="empty-box" style="margin-top: 20px;">
				<p class="empty-title">등록된 분류가 없어요</p>
				<p class="empty-desc">강의를 등록하려면 분류가 먼저 있어야 해요.</p>
				<a class="btn btn-sm" href="<%= catUrl %>/write">분류 등록</a>
			</div>
<% } else { %>
			<div class="table-wrap">
				<table class="data-table">
					<caption class="sr-only">분류 목록</caption>
					<thead>
						<tr><th scope="col">분류 이름</th><th scope="col">학교급</th><th scope="col">학년</th><th scope="col">과목</th><th scope="col">관리</th></tr>
					</thead>
					<tbody>
<%	for (CategoryDTO c : categoryList) { %>
						<tr>
							<th scope="row"><%= h(c.getFullName()) %></th>
							<td><%= c.getSchoolLevel() == null ? "전체" : c.getSchoolLevel().getLabel() %></td>
							<td><%= c.getGrade() == null ? "전체" : c.getGrade() + "학년" %></td>
							<td><%= c.getSubjectName() == null ? "전체" : h(c.getSubjectName()) %></td>
							<td>
								<div class="row-actions">
									<a class="link-btn" href="<%= catUrl %>/edit?catId=<%= c.getCatId() %>">수정<span class="sr-only"> : <%= h(c.getFullName()) %></span></a>
									<form action="<%= catUrl %>/delete" method="post" onsubmit="return confirm('분류를 삭제할까요?');">
										<input type="hidden" name="catId" value="<%= c.getCatId() %>">
										<button type="submit" class="link-btn danger">삭제<span class="sr-only"> : <%= h(c.getFullName()) %></span></button>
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
