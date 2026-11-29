<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.access.dto.LectureAccessDTO" %>
<%--
	관리자 자막·수어 확인 대기 (현호작성) - /admin/access/list?page= (AdminAccessController)
	컨트롤러가 넘기는 값 : waitList (확인 전 접근성 정보, lectureTitle 포함), count, page, totalPage, error
	처리 결과는 ?done=verify
	영상을 직접 보고 자막·수어가 실제로 있으면 [확인] -> 그때부터 강의에 뱃지가 보인다
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<LectureAccessDTO> waitList = (List<LectureAccessDTO>) request.getAttribute("waitList");
	if (waitList == null) waitList = Collections.emptyList();

	Integer count = (Integer) request.getAttribute("count");
	Integer nowPage = (Integer) request.getAttribute("page");
	Integer totalPage = (Integer) request.getAttribute("totalPage");
	if (count == null) count = waitList.size();
	if (nowPage == null) nowPage = 1;
	if (totalPage == null) totalPage = 1;

	String error = (String) request.getAttribute("error");
	boolean verified = "verify".equals(request.getParameter("done"));

	String adminMenu = "access";
	String accUrl = ctx + "/admin/access";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">자막·수어 확인 대기</h1>
			<p class="my-desc">확인 전 <strong><%= count %></strong>건 · 영상을 직접 보고 확인하면 강의에 뱃지가 보여요. 강의별 등록은 강의 관리 > 자막·수어에서 해요.</p>

<% if (verified) { %>
			<p class="flash flash-ok" role="status">확인했어요. 이제 강의에 뱃지가 보여요.</p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (waitList.isEmpty()) { %>
			<div class="empty-box" style="margin-top: 20px;">
				<p class="empty-title">확인할 정보가 없어요</p>
				<p class="empty-desc">회원 추천을 승인하면 체크된 자막·수어가 여기에 들어와요.</p>
			</div>
<% } else { %>
			<div class="table-wrap">
				<table class="data-table">
					<caption class="sr-only">확인 대기 목록</caption>
					<thead>
						<tr><th scope="col">강의</th><th scope="col">접근성 정보</th><th scope="col">등록일</th><th scope="col">처리</th></tr>
					</thead>
					<tbody>
<%	for (LectureAccessDTO a : waitList) { %>
						<tr>
							<th scope="row"><a class="link-btn" href="<%= accUrl %>/lecture?lecId=<%= a.getLecId() %>"><%= h(a.getLectureTitle()) %></a></th>
							<td><span class="badge badge-acc"><%= a.getAccType().getLabel() %></span> <%= h(a.getDisplayName()) %></td>
							<td class="num"><%= a.getRegDate() == null ? "" : a.getRegDate().toLocalDate() %></td>
							<td>
								<div class="row-actions">
									<form action="<%= accUrl %>/verify" method="post">
										<input type="hidden" name="accId" value="<%= a.getAccId() %>">
										<input type="hidden" name="verifyYn" value="Y">
										<button type="submit" class="btn btn-primary btn-sm">확인<span class="sr-only"> : <%= h(a.getLectureTitle()) %> <%= h(a.getDisplayName()) %></span></button>
									</form>
									<a class="link-btn" href="<%= accUrl %>/lecture?lecId=<%= a.getLecId() %>">고치기·삭제</a>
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
	String pgUrl = accUrl + "/list?page=";
%>
<%@ include file="/WEB-INF/views/common/paging.jspf" %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
