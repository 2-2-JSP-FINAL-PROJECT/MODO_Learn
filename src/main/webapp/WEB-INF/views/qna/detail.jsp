<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, com.modo.qna.dto.QuestionDTO, com.modo.qna.dto.AnswerDTO, com.modo.qna.dto.QuestionStatus, com.modo.qna.dto.QuestionType" %>
<%--
	Q&A 상세 (성환작성) - /qna/detail?qId= (QnaController)
	컨트롤러가 넘기는 값 : question, answerList, isWriter, isAdmin, error
--%>
<% request.setAttribute("pageTitle", "Q&A"); request.setAttribute("menu", "qna"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	QuestionDTO question = (QuestionDTO) request.getAttribute("question");
	@SuppressWarnings("unchecked")
	List<AnswerDTO> answerList = (List<AnswerDTO>) request.getAttribute("answerList");
	Boolean isWriter = (Boolean) request.getAttribute("isWriter");
	Boolean isAdmin = (Boolean) request.getAttribute("isAdmin");
	String error = (String) request.getAttribute("error");
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">
<link rel="stylesheet" href="<%= ctx %>/css/board.css">

<div class="inner">

<% if (error != null) { %>
	<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (question != null) { %>   <%-- 없는 글·삭제된 글이면 question 없이 error만 옴 --%>
	<article class="board-article">
		<%-- 구분 · 상태 (enum -> getLabel()로 한글) --%>
		<div class="board-badges">
			<%-- 구분 색 : 학습 질문 = 보라(badge-acc), 이용 문의 = 주황(badge-human) (목록과 같게) --%>
			<span class="badge<%= question.getQuestionType() == QuestionType.STUDY ? " badge-acc" : " badge-human" %>"><%= question.getQuestionType().getLabel() %></span>
			<span class="badge<%= question.getQuestionStatus() == QuestionStatus.ANSWERED ? " badge-own" : "" %>"><%= question.getQuestionStatus().getLabel() %></span>
<%	if (question.getSchoolLevel() != null) { %>
			<%-- 학년 · 과목 : 이용 문의(SITE)는 분류가 없어서 null -> 있을 때만 보여 줌 --%>
			<span class="badge badge-new">
				<%= question.getSchoolLevel().getLabel() %>
				<%= question.getGrade() == null ? "" : question.getGrade() + "학년" %>
				<%= question.getSubjectName() == null ? "" : h(question.getSubjectName()) %>
			</span>
<%	} %>
		</div>

		<h1 class="board-title"><%= h(question.getTitle()) %></h1>

		<%-- 작성자 · 작성일 · 조회수 --%>
		<p class="board-meta">
			<span><%= h(question.getWriterName()) %></span>
			<span><%= question.getRegDate().toLocalDate() %></span>
			<span>조회 <%= question.getViewCount() %></span>
		</p>

		<div class="board-content"><%= h(question.getContent()) %></div>

<%	if (isWriter || isAdmin) { %>   <%-- 버튼이 하나도 없으면 빈 줄도 만들지 않음 --%>
		<%-- 수정·삭제 : 카드 오른쪽 아래에 가로로 --%>
		<div class="board-actions">
<%		if (isWriter && question.getQuestionStatus() == QuestionStatus.WAIT) { %>
			<a class="btn btn-sm" href="<%= ctx %>/qna/edit?qId=<%= question.getQuestionId() %>">수정</a>
<%		} %>
<%		if (isWriter || isAdmin) { %>
			<form action="<%= ctx %>/qna/delete" method="post" onsubmit="return confirm('정말 삭제할까요?');">
				<input type="hidden" name="qId" value="<%= question.getQuestionId() %>">
				<button type="submit" class="btn btn-sm btn-danger">삭제</button>
			</form>
<%		} %>
		</div>
<%	} %>
	</article>

	<%-- 답변 영역 --%>
	<section class="answer-section" aria-labelledby="answer-title">
		<h2 id="answer-title" class="board-section-title">답변 <small><%= answerList == null ? 0 : answerList.size() %></small></h2>
<%	if (answerList != null) {
		for (AnswerDTO a : answerList) { %>
		<div class="answer-item">
			<div class="answer-head">
				<p class="board-meta">
					<span><span class="badge badge-own">답변</span> <strong><%= h(a.getWriterName()) %></strong></span>
					<span><%= a.getRegDate().toLocalDate() %></span>
				</p>
<%			if (isAdmin) { %>
				<%-- 답변 삭제 : 관리자만 (POST /qna/answer/delete, 넘길 값 aId) --%>
				<form action="<%= ctx %>/qna/answer/delete" method="post" onsubmit="return confirm('이 답변을 삭제할까요?');">
					<input type="hidden" name="aId" value="<%= a.getAnswerId() %>">
					<button type="submit" class="link-btn danger">답변 삭제</button>
				</form>
<%			} %>
			</div>
			<div class="board-content"><%= h(a.getContent()) %></div>
		</div>
<%		}
	}
	if (answerList == null || answerList.isEmpty()) { %>
		<p class="answer-empty">아직 답변이 없어요. 운영자가 확인하고 답변해 드릴게요.</p>
<%	} %>

<%	if (isAdmin) { %>
		<%-- 답변 작성 : 관리자만 (POST /qna/answer/write, 넘길 값 qId, content) --%>
		<form class="panel answer-form" action="<%= ctx %>/qna/answer/write" method="post">
			<input type="hidden" name="qId" value="<%= question.getQuestionId() %>">
			<div class="form-field">
				<label for="answer-content">답변 작성</label>
				<textarea id="answer-content" name="content" rows="6" maxlength="4000" required placeholder="답변 내용을 입력하세요."></textarea>
			</div>
			<div class="form-actions">
				<button type="submit" class="btn btn-primary">답변 등록</button>
			</div>
		</form>
<%	} %>
	</section>
<% } %>

	<div class="board-bottom">
		<a class="btn" href="<%= ctx %>/qna/list">목록으로</a>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
