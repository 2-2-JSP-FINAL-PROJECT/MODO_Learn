<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="com.modo.category.dto.CategoryDTO" %>
<%--
	관리자 분류 등록 · 수정 (현호작성) - /admin/category/write, /admin/category/edit?catId= (AdminCategoryController)
	컨트롤러가 넘기는 값 : category (CategoryDTO, 수정할 때 · 저장 실패했을 때 / catId 가 0 이면 등록), error
	규칙 : 학교급이 없으면 학년도 없음(전체), 과목은 비워도 됨(전체 과목)
--%>
<% request.setAttribute("pageTitle", "분류 등록·수정"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	CategoryDTO cat = (CategoryDTO) request.getAttribute("category");
	if (cat == null) cat = new CategoryDTO();
	boolean editMode = cat.getCatId() > 0;
	String error = (String) request.getAttribute("error");

	SchoolLevel pickLevel = cat.getSchoolLevel();
	Integer pickGrade = cat.getGrade();

	String adminMenu = "category";
	String catUrl = ctx + "/admin/category";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title"><%= editMode ? "분류 수정" : "분류 등록" %></h1>
			<p class="my-desc">학교급을 비우면 학년도 "전체"가 돼요. 과목을 비우면 "전체 과목"이에요.</p>

<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<form class="panel" action="<%= catUrl %>/<%= editMode ? "edit" : "write" %>" method="post">
<% if (editMode) { %>
				<input type="hidden" name="catId" value="<%= cat.getCatId() %>">
<% } %>
				<div class="form-row" style="margin-top: 0;">
					<div class="form-field">
						<label for="cat-level">학교급</label>
						<select id="cat-level" name="schoolLevel" class="js-cs-level">
							<option value="" data-max-grade="0">전체 (학교급 없음)</option>
<% for (SchoolLevel level : SchoolLevel.values()) {
	if (level == SchoolLevel.NONE) continue; %>
							<option value="<%= level.name() %>" data-max-grade="<%= level.getMaxGrade() %>"<%= level == pickLevel ? " selected" : "" %>><%= level.getLabel() %></option>
<% } %>
						</select>
					</div>
					<div class="form-field">
						<label for="cat-grade">학년</label>
						<select id="cat-grade" name="grade" class="js-cs-grade"<%= pickLevel == null ? " disabled" : "" %>>
							<option value="">전체 학년</option>
<% if (pickLevel != null) {
	for (int g = 1; g <= pickLevel.getMaxGrade(); g++) { %>
							<option value="<%= g %>"<%= pickGrade != null && pickGrade == g ? " selected" : "" %>><%= g %>학년</option>
<%	}
} %>
						</select>
					</div>
				</div>

				<div class="form-field">
					<label for="cat-subject">과목</label>
					<input id="cat-subject" type="text" name="subjectName" value="<%= h(cat.getSubjectName()) %>" maxlength="20"
						placeholder="예 : 수학 (비우면 전체 과목)">
				</div>

				<div class="form-actions">
					<a class="btn" href="<%= catUrl %>/list">목록</a>
					<button type="submit" class="btn btn-primary"><%= editMode ? "수정하기" : "등록하기" %></button>
				</div>
			</form>
		</div>
	</div>
</div>

<script src="<%= ctx %>/js/main.js" defer></script>
<%@ include file="/WEB-INF/views/common/footer.jspf" %>
