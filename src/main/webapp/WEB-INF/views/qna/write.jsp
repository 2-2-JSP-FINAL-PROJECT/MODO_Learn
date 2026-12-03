<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="com.modo.qna.dto.QuestionDTO, com.modo.qna.dto.QuestionType" %>
<%--
	Q&A 질문 작성·수정 (성환작성) - /qna/write, /qna/edit?qId= (QnaController)
	컨트롤러가 넘기는 값 : question (수정이거나 입력 오류로 돌아왔을 때), error
--%>
<% request.setAttribute("pageTitle", "Q&A"); request.setAttribute("menu", "qna"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	QuestionDTO question = (QuestionDTO) request.getAttribute("question");   // 새 글이면 null
	String error = (String) request.getAttribute("error");

	// 질문 번호가 있으면 수정, 없으면 새 글
	boolean isEdit = question != null && question.getQuestionId() > 0;

	// 입력칸에 미리 채울 값 (새 글이면 빈 값)
	String title = (question == null || question.getTitle() == null) ? "" : question.getTitle();
	String content = (question == null || question.getContent() == null) ? "" : question.getContent();
	QuestionType selectedType = (question == null) ? null : question.getQuestionType();
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">
<link rel="stylesheet" href="<%= ctx %>/css/board.css">

<div class="inner">
	<div class="page-head">
		<h1 class="page-title"><%= isEdit ? "질문 수정" : "질문하기" %></h1>
		<p class="page-desc">답변이 달리기 전까지만 수정할 수 있어요.</p>
	</div>

<% if (error != null) { %>
	<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

	<form class="panel" action="<%= ctx %>/qna/<%= isEdit ? "edit" : "write" %>" method="post">
<%	if (isEdit) { %>
		<input type="hidden" name="qId" value="<%= question.getQuestionId() %>">
<%	} %>

		<div class="form-field">
			<label for="questionType">구분 <span class="req">*</span></label>
			<select id="questionType" name="questionType" required>
				<option value="">선택하세요</option>
<%	for (QuestionType t : QuestionType.values()) { %>
				<option value="<%= t.name() %>"<%= t == selectedType ? " selected" : "" %>><%= t.getLabel() %></option>
<%	} %>
			</select>
		</div>

		<div class="form-field">
			<label for="title">제목 <span class="req">*</span></label>
			<input type="text" id="title" name="title" maxlength="200" required value="<%= h(title) %>">
		</div>

		<div class="form-field">
			<label for="content">내용 <span class="req">*</span></label>
			<textarea id="content" name="content" rows="10" maxlength="4000" required><%= h(content) %></textarea>
			<p class="form-help">4000자까지 쓸 수 있어요.</p>
		</div>

		<div class="form-actions">
			<a class="btn" href="<%= ctx %>/qna/list">취소</a>
			<button type="submit" class="btn btn-primary"><%= isEdit ? "수정" : "등록" %></button>
		</div>
	</form>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
