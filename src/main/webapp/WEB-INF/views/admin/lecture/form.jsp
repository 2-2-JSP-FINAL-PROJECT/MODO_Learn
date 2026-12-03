<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.category.dto.CategoryDTO, com.modo.lecture.dto.LectureDTO,
		com.modo.common.enums.SourceType, com.modo.common.enums.Difficulty" %>
<%--
	관리자 강의 등록 · 수정 (현호작성) - /admin/lecture/write, /admin/lecture/edit?lecId= (AdminLectureController)
	컨트롤러가 넘기는 값 : categoryList (List<CategoryDTO>), lecture (LectureDTO, lecId 가 0 이면 등록), error
	유튜브 영상 ID · 자체제작 여부는 출처와 링크를 보고 Service 가 채운다
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<CategoryDTO> categoryList = (List<CategoryDTO>) request.getAttribute("categoryList");
	if (categoryList == null) categoryList = Collections.emptyList();

	LectureDTO lec = (LectureDTO) request.getAttribute("lecture");
	if (lec == null) lec = new LectureDTO();
	boolean editMode = lec.getLecId() > 0;
	String error = (String) request.getAttribute("error");

	String adminMenu = "lecture";
	String lecUrl = ctx + "/admin/lecture";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title"><%= editMode ? "강의 수정" : "강의 등록" %></h1>
			<p class="my-desc">유튜브 강의는 링크에서 영상 ID를 꺼내 사이트 안에서 재생하고, 출처가 자체제작이면 자체제작 강의로 보여요.</p>

<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<form class="panel" action="<%= lecUrl %>/<%= editMode ? "edit" : "write" %>" method="post">
<% if (editMode) { %>
				<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
<% } %>
				<div class="form-field">
					<label for="lf-title">강의명 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
					<input id="lf-title" type="text" name="title" value="<%= h(lec.getTitle()) %>" required maxlength="200">
				</div>

				<div class="form-row">
					<div class="form-field">
						<label for="lf-cat">분류 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
						<select id="lf-cat" name="catId" required>
							<option value="">분류 선택</option>
<% for (CategoryDTO c : categoryList) { %>
							<option value="<%= c.getCatId() %>"<%= c.getCatId() == lec.getCatId() ? " selected" : "" %>><%= h(c.getFullName()) %></option>
<% } %>
						</select>
					</div>
					<div class="form-field">
						<label for="lf-teacher">강사명</label>
						<input id="lf-teacher" type="text" name="teacher" value="<%= h(lec.getTeacher()) %>" maxlength="50">
					</div>
				</div>

				<div class="form-row">
					<div class="form-field">
						<label for="lf-source">출처 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
						<select id="lf-source" name="sourceType" required>
							<option value="">출처 선택</option>
<% for (SourceType s : SourceType.values()) { %>
							<option value="<%= s.name() %>"<%= s == lec.getSourceType() ? " selected" : "" %>><%= s.getLabel() %></option>
<% } %>
						</select>
					</div>
					<fieldset class="form-field" style="margin-top: 0;">
						<legend>난이도</legend>
						<div class="radio-chips">
<% for (Difficulty d : Difficulty.values()) {
	boolean checked = lec.getDifficulty() == null ? d == Difficulty.BASIC : d == lec.getDifficulty(); %>
							<label><input type="radio" name="difficulty" value="<%= d.name() %>"<%= checked ? " checked" : "" %>> <%= d.getLabel() %></label>
<% } %>
						</div>
					</fieldset>
				</div>

				<div class="form-field">
					<label for="lf-url">강의 링크 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
					<input id="lf-url" type="url" name="lecUrl" value="<%= h(lec.getLecUrl()) %>" required maxlength="500"
						placeholder="https://" aria-describedby="lf-url-help">
					<p id="lf-url-help" class="form-help">유튜브는 watch?v= · youtu.be/ · shorts/ 주소 모두 돼요.</p>
				</div>

				<div class="form-field">
					<label for="lf-intro">강의 소개</label>
					<textarea id="lf-intro" name="intro" maxlength="4000"><%= h(lec.getIntro()) %></textarea>
				</div>

				<div class="form-actions">
					<a class="btn" href="<%= lecUrl %>/list">목록</a>
					<button type="submit" class="btn btn-primary"><%= editMode ? "수정하기" : "등록하기" %></button>
				</div>
			</form>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
