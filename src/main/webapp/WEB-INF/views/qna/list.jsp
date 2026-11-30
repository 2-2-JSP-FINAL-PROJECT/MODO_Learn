<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, com.modo.qna.dto.QuestionDTO, com.modo.qna.dto.QuestionStatus" %>
<%--
	Q&A 목록 (성환작성) - /qna/list (QnaController)
	컨트롤러가 넘기는 값 : questionList, error
--%>
<% request.setAttribute("pageTitle", "Q&A"); request.setAttribute("menu", "qna"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	String error = (String) request.getAttribute("error");
	@SuppressWarnings("unchecked")
	List<QuestionDTO> list = (List<QuestionDTO>) request.getAttribute("questionList");
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">
<link rel="stylesheet" href="<%= ctx %>/css/board.css">

<div class="inner">
	<div class="page-head">
		<h1 class="page-title">Q&amp;A</h1>
		<p class="page-desc">공부하다 막힌 곳이나 사이트 이용 중 궁금한 점을 물어보세요. 운영자가 답변해 드려요.</p>
	</div>

	<div class="list-tools">
		<p class="form-help">질문 <strong><%= list == null ? 0 : list.size() %></strong>개</p>
		<a class="btn btn-primary btn-sm" href="<%= ctx %>/qna/write">질문하기</a>
	</div>

<% if (error != null) { %>
	<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (list != null && list.isEmpty()) { %>
	<p class="board-empty">아직 등록된 질문이 없어요. 첫 질문을 남겨 보세요.</p>
<% } else if (list != null) { %>
	<div class="table-wrap">
		<table class="data-table board-table">
			<caption class="sr-only">Q&amp;A 질문 목록</caption>
			<thead>
				<tr>
					<th scope="col" class="center hide-sm">번호</th>
					<th scope="col" class="center">구분</th>
					<th scope="col">제목</th>
					<th scope="col" class="center hide-sm">작성자</th>
					<th scope="col" class="center">상태</th>
					<th scope="col" class="center hide-sm">조회</th>
					<th scope="col" class="center hide-sm">작성일</th>
				</tr>
			</thead>
			<tbody>
<%	for (QuestionDTO q : list) { %>
				<tr>
					<td class="center hide-sm"><%= q.getQuestionId() %></td>
					<td class="center"><span class="badge"><%= q.getQuestionType().getLabel() %></span></td>
					<td class="title"><a href="<%= ctx %>/qna/detail?qId=<%= q.getQuestionId() %>"><%= h(q.getTitle()) %></a></td>
					<td class="center hide-sm"><%= h(q.getWriterName()) %></td>
					<td class="center"><span class="badge<%= q.getQuestionStatus() == QuestionStatus.ANSWERED ? " badge-own" : "" %>"><%= q.getQuestionStatus().getLabel() %></span></td>
					<td class="center hide-sm"><%= q.getViewCount() %></td>
					<td class="center hide-sm"><%= q.getRegDate().toLocalDate() %></td>
				</tr>
<%	} %>
			</tbody>
		</table>
	</div>
<% } %>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
