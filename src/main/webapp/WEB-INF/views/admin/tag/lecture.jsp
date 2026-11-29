<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.tag.dto.TagDTO, com.modo.lecture.dto.LectureDTO" %>
<%--
	관리자 강의 태그 붙이기 (현호작성) - /admin/tag/lecture?lecId= (AdminTagController)
	컨트롤러가 넘기는 값 : lecture (LectureDTO), tagList (지금 붙은 태그), tagText ("#수학 #기초", 저장 실패하면 입력값), error
	저장하면 기존 태그를 모두 떼고 입력한 태그로 다시 붙인다 (없는 태그는 새로 만들어짐) / 처리 결과는 ?done=save
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	LectureDTO lec = (LectureDTO) request.getAttribute("lecture");
	@SuppressWarnings("unchecked")
	List<TagDTO> tagList = (List<TagDTO>) request.getAttribute("tagList");
	if (tagList == null) tagList = Collections.emptyList();

	String tagText = (String) request.getAttribute("tagText");
	String error = (String) request.getAttribute("error");
	boolean saved = "save".equals(request.getParameter("done"));

	String adminMenu = "lecture";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">강의 태그</h1>
<% if (lec != null) { %>
			<p class="my-desc"><a class="link-btn" href="<%= ctx %>/lecture/detail?lecId=<%= lec.getLecId() %>"><%= h(lec.getTitle()) %></a> · <%= h(lec.getCategoryName()) %></p>
<% } %>

<% if (saved) { %>
			<p class="flash flash-ok" role="status">태그를 저장했어요.</p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (lec != null) { %>
			<div class="panel">
				<h2>지금 붙은 태그</h2>
<%	if (tagList.isEmpty()) { %>
				<p class="form-help">아직 붙은 태그가 없어요.</p>
<%	} else { %>
				<ul class="ld-tags">
<%		for (TagDTO t : tagList) { %>
					<li><a href="<%= ctx %>/lecture/list?scope=tag&amp;q=<%= enc(t.getTagName()) %>">#<%= h(t.getTagName()) %></a></li>
<%		} %>
				</ul>
<%	} %>
			</div>

			<form class="panel" action="<%= ctx %>/admin/tag/lecture" method="post">
				<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
				<div class="form-field">
					<label for="lec-tags">태그 (한 번에 저장)</label>
					<input id="lec-tags" type="text" name="tags" value="<%= h(tagText) %>" maxlength="250"
						placeholder="#개념 #내신 #기초" aria-describedby="lec-tags-help">
					<p id="lec-tags-help" class="form-help">#, 쉼표, 띄어쓰기로 나눠서 10개까지 · 모두 지우고 저장하면 태그가 전부 떨어져요.</p>
				</div>
				<div class="form-actions">
					<a class="btn" href="<%= ctx %>/admin/lecture/list">강의 목록</a>
					<button type="submit" class="btn btn-primary">태그 저장</button>
				</div>
			</form>
<% } %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
