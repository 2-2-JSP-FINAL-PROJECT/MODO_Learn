<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.lecture.dto.LectureDTO, com.modo.common.enums.YnType" %>
<%--
	관리자 강의 목록 (현호작성) - /admin/lecture/list?q=&page= (AdminLectureController)
	컨트롤러가 넘기는 값 : lectureList (숨김 강의 포함), count, page, totalPage, q, error
	처리 결과는 ?done= (add / edit / delete / hide)
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<LectureDTO> lectureList = (List<LectureDTO>) request.getAttribute("lectureList");
	if (lectureList == null) lectureList = Collections.emptyList();

	Integer count = (Integer) request.getAttribute("count");
	Integer nowPage = (Integer) request.getAttribute("page");
	Integer totalPage = (Integer) request.getAttribute("totalPage");
	if (count == null) count = lectureList.size();
	if (nowPage == null) nowPage = 1;
	if (totalPage == null) totalPage = 1;

	String fQ = (String) request.getAttribute("q");
	String error = (String) request.getAttribute("error");
	String done = request.getParameter("done");
	String doneMsg = "add".equals(done) ? "강의를 등록했어요. 태그와 자막·수어 정보도 붙여 보세요."
			: "edit".equals(done) ? "강의를 고쳤어요."
			: "delete".equals(done) ? "강의를 삭제했어요."
			: "hide".equals(done) ? "숨김 상태를 바꿨어요." : null;

	String adminMenu = "lecture";
	String lecUrl = ctx + "/admin/lecture";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<div class="list-tools" style="margin-top: 0;">
				<div>
					<h1 class="my-title">강의 관리</h1>
					<p class="my-desc">강의 <strong><%= String.format("%,d", count) %></strong>개 (숨긴 강의 포함)</p>
				</div>
				<a class="btn btn-primary btn-sm" href="<%= lecUrl %>/write">강의 등록</a>
			</div>

<% if (doneMsg != null) { %>
			<p class="flash flash-ok" role="status"><%= doneMsg %></p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<form class="lec-filter" action="<%= lecUrl %>/list" method="get" role="search">
				<div class="lf-field lf-keyword">
					<label for="al-q">강의명 검색</label>
					<input id="al-q" type="search" name="q" value="<%= h(fQ) %>" maxlength="50">
				</div>
				<button type="submit" class="btn btn-primary">검색</button>
<% if (fQ != null) { %>
				<a class="lf-reset" href="<%= lecUrl %>/list">검색 지우기</a>
<% } %>
			</form>

<% if (lectureList.isEmpty()) { %>
			<div class="empty-box" style="margin-top: 20px;">
				<p class="empty-title"><%= fQ != null ? "검색 결과가 없어요" : "등록된 강의가 없어요" %></p>
				<a class="btn btn-sm" href="<%= lecUrl %>/write">강의 등록</a>
			</div>
<% } else { %>
			<div class="table-wrap">
				<table class="data-table">
					<caption class="sr-only">강의 목록</caption>
					<thead>
						<tr><th scope="col">번호</th><th scope="col">강의명</th><th scope="col">분류</th><th scope="col">출처</th><th scope="col">조회</th><th scope="col">상태</th><th scope="col">관리</th></tr>
					</thead>
					<tbody>
<%	for (LectureDTO lec : lectureList) {
		boolean hidden = lec.getHideYn() == YnType.Y; %>
						<tr>
							<td class="num"><%= lec.getLecId() %></td>
							<th scope="row"><a class="link-btn" href="<%= ctx %>/lecture/detail?lecId=<%= lec.getLecId() %>"><%= h(lec.getTitle()) %></a></th>
							<td><%= h(lec.getCategoryName()) %></td>
							<td><%= lec.getSourceType().getLabel() %></td>
							<td class="num"><%= String.format("%,d", lec.getViewCount()) %></td>
							<td><span class="badge<%= hidden ? " badge-hot" : " badge-own" %>"><%= hidden ? "숨김" : "공개" %></span></td>
							<td>
								<div class="row-actions">
									<a class="link-btn" href="<%= lecUrl %>/edit?lecId=<%= lec.getLecId() %>">수정</a>
									<a class="link-btn" href="<%= ctx %>/admin/tag/lecture?lecId=<%= lec.getLecId() %>">태그</a>
									<a class="link-btn" href="<%= ctx %>/admin/access/lecture?lecId=<%= lec.getLecId() %>">자막·수어</a>
									<form action="<%= lecUrl %>/hide" method="post">
										<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
										<input type="hidden" name="hideYn" value="<%= hidden ? "N" : "Y" %>">
										<button type="submit" class="link-btn"><%= hidden ? "공개하기" : "숨기기" %></button>
									</form>
									<form action="<%= lecUrl %>/delete" method="post" onsubmit="return confirm('강의를 삭제할까요?');">
										<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
										<button type="submit" class="link-btn danger">삭제</button>
									</form>
								</div>
							</td>
						</tr>
<%	} %>
					</tbody>
				</table>
			</div>
<% } %>

<%
	int pgNow = nowPage;
	int pgTotal = totalPage;
	String pgUrl = lecUrl + "/list?q=" + enc(fQ) + "&amp;page=";
%>
<%@ include file="/WEB-INF/views/common/paging.jspf" %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
