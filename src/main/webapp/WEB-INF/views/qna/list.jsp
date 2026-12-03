<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, com.modo.qna.dto.QuestionDTO, com.modo.qna.dto.QuestionStatus, com.modo.qna.dto.QuestionType, com.modo.qna.dto.QnaSearchField" %>
<%--
	Q&A 목록 (성환작성) - /qna/list?type=&field=&keyword= (QnaController)
	컨트롤러가 넘기는 값 : questionList, error, type (전체면 null), field, keyword (검색 안 하면 null)
--%>
<% request.setAttribute("pageTitle", "Q&A"); request.setAttribute("menu", "qna"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	String error = (String) request.getAttribute("error");
	@SuppressWarnings("unchecked")
	List<QuestionDTO> list = (List<QuestionDTO>) request.getAttribute("questionList");

	// 검색 조건 (검색 후에도 입력칸에 그대로 남겨 두려고)
	QuestionType type = (QuestionType) request.getAttribute("type");
	QnaSearchField field = (QnaSearchField) request.getAttribute("field");
	String keyword = (String) request.getAttribute("keyword");
	if (field == null) field = QnaSearchField.TITLE_CONTENT;
	boolean searching = (keyword != null);   // 검색어가 있으면 "검색 중"
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">
<link rel="stylesheet" href="<%= ctx %>/css/board.css">

<div class="inner">
	<%-- 목록 머리 : 왼쪽 제목 / 오른쪽 검색 (휴대폰에서는 제목 아래로) --%>
	<div class="board-head">
		<div class="page-head">
			<h1 class="page-title">Q&amp;A</h1>
			<p class="page-desc">공부하다 막힌 곳이나 사이트 이용 중 궁금한 점을 물어보세요. 운영자가 답변해 드려요.</p>
		</div>

		<%-- 검색 : GET 이라서 결과 주소를 공유·새로고침할 수 있음 (이름에 q, scope 는 쓰지 않음) --%>
		<form class="board-search" role="search" aria-label="Q&amp;A 검색" action="<%= ctx %>/qna/list" method="get">
			<label class="sr-only" for="board-type">분류</label>
			<select id="board-type" name="type">
				<option value="">전체</option>
<%	for (QuestionType t : QuestionType.values()) { %>
				<option value="<%= t.name() %>"<%= t == type ? " selected" : "" %>><%= t.getLabel() %></option>
<%	} %>
			</select>

			<label class="sr-only" for="board-field">검색 대상</label>
			<select id="board-field" name="field">
<%	for (QnaSearchField f : QnaSearchField.values()) { %>
				<option value="<%= f.name() %>"<%= f == field ? " selected" : "" %>><%= f.getLabel() %></option>
<%	} %>
			</select>

			<label class="sr-only" for="board-keyword">검색어</label>
			<input id="board-keyword" type="search" name="keyword" value="<%= h(keyword) %>" maxlength="50" placeholder="검색어를 입력하세요">
			<button type="submit" class="board-search-btn">
				<svg viewBox="0 0 24 24" width="20" height="20" aria-hidden="true"><circle cx="11" cy="11" r="7" fill="none" stroke="currentColor" stroke-width="2"/><path d="M20 20l-4-4" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
				<span class="sr-only">검색</span>
			</button>
		</form>
	</div>

	<div class="list-tools">
<% if (list != null) { %>   <%-- 오류로 목록을 못 가져왔으면 개수도 안 보여 줌 --%>
		<p class="form-help"><%= searching ? "검색 결과" : "질문" %> <strong><%= list.size() %></strong>개</p>
<% } %>
		<a class="btn btn-primary btn-sm" href="<%= ctx %>/qna/write">질문하기</a>
	</div>

<% if (error != null) { %>
	<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (list != null && list.isEmpty() && searching) { %>
	<div class="board-empty">
		<p>‘<strong><%= h(keyword) %></strong>’에 대한 검색 결과가 없어요.</p>
		<a class="btn btn-sm" href="<%= ctx %>/qna/list">전체 목록 보기</a>
	</div>
<% } else if (list != null && list.isEmpty()) { %>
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
					<%-- 구분 색 : 학습 질문 = 보라(badge-acc), 이용 문의 = 주황(badge-human) --%>
					<td class="center"><span class="badge<%= q.getQuestionType() == QuestionType.STUDY ? " badge-acc" : " badge-human" %>"><%= q.getQuestionType().getLabel() %></span></td>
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
