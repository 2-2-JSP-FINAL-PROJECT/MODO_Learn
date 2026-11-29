<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="com.modo.tag.dto.TagDTO" %>
<%--
	관리자 태그 이름 바꾸기 (현호작성) - /admin/tag/edit?tagId= (AdminTagController)
	컨트롤러가 넘기는 값 : tag (TagDTO), error
	태그 등록은 목록 화면에서 한다
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	TagDTO tag = (TagDTO) request.getAttribute("tag");
	if (tag == null) tag = new TagDTO();
	String error = (String) request.getAttribute("error");

	String adminMenu = "tag";
	String tagUrl = ctx + "/admin/tag";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">태그 이름 바꾸기</h1>
			<p class="my-desc">이름을 바꾸면 이 태그가 붙은 강의에도 새 이름으로 보여요.</p>

<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<form class="panel" action="<%= tagUrl %>/edit" method="post">
				<input type="hidden" name="tagId" value="<%= tag.getTagId() %>">
				<div class="form-field">
					<label for="tag-name">태그 이름 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
					<input id="tag-name" type="text" name="tagName" value="<%= h(tag.getTagName()) %>" maxlength="20" required
						aria-describedby="tag-name-help">
					<p id="tag-name-help" class="form-help"># 없이 20자 이내, 띄어쓰기·쉼표는 쓸 수 없어요.</p>
				</div>
				<div class="form-actions">
					<a class="btn" href="<%= tagUrl %>/list">목록</a>
					<button type="submit" class="btn btn-primary">바꾸기</button>
				</div>
			</form>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
