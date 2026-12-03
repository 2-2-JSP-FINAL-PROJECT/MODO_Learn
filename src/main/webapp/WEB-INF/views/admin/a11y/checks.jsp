<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.a11y.dto.A11yCheckDTO, com.modo.a11y.dto.CheckResult" %>
<%--
	관리자 접근성 점검 기록 전체 (현호작성) - /admin/a11y/checks?itemCode=&pageId=&result=&page= (AdminA11yController)
	컨트롤러가 넘기는 값 : checkList, count, page, totalPage, itemCode, pageId, result (PASS/FAIL/NA), error
	처리 결과는 ?done= (edit / delete)
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<A11yCheckDTO> checkList = (List<A11yCheckDTO>) request.getAttribute("checkList");
	if (checkList == null) checkList = Collections.emptyList();

	Integer count = (Integer) request.getAttribute("count");
	Integer nowPage = (Integer) request.getAttribute("page");
	Integer totalPage = (Integer) request.getAttribute("totalPage");
	if (count == null) count = checkList.size();
	if (nowPage == null) nowPage = 1;
	if (totalPage == null) totalPage = 1;

	String fItem = (String) request.getAttribute("itemCode");
	String fPage = (String) request.getAttribute("pageId");
	String fResult = (String) request.getAttribute("result");
	String error = (String) request.getAttribute("error");
	String done = request.getParameter("done");
	String doneMsg = "edit".equals(done) ? "점검 기록을 고쳤어요." : "delete".equals(done) ? "점검 기록을 삭제했어요." : null;

	String adminMenu = "a11y";
	String a11yUrl = ctx + "/admin/a11y";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">접근성 점검 기록</h1>
			<p class="my-desc">기록 <strong><%= count %></strong>건 · <a class="link-btn" href="<%= a11yUrl %>/list">원칙별 통과율 보기</a></p>

<% if (doneMsg != null) { %>
			<p class="flash flash-ok" role="status"><%= doneMsg %></p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<form class="lec-filter" action="<%= a11yUrl %>/checks" method="get" aria-label="점검 기록 찾기">
				<div class="lf-field">
					<label for="ck-f-item">항목 번호</label>
					<input id="ck-f-item" type="text" name="itemCode" value="<%= h(fItem) %>" maxlength="10" placeholder="예 : 5.1.1">
				</div>
				<div class="lf-field">
					<label for="ck-f-page">화면 ID</label>
					<input id="ck-f-page" type="text" name="pageId" value="<%= h(fPage) %>" maxlength="10" placeholder="예 : UI-01">
				</div>
				<div class="lf-field">
					<label for="ck-f-result">결과</label>
					<select id="ck-f-result" name="result">
						<option value="">전체</option>
<% for (CheckResult r : CheckResult.values()) { %>
						<option value="<%= r.name() %>"<%= r.name().equals(fResult) ? " selected" : "" %>><%= r.getLabel() %></option>
<% } %>
					</select>
				</div>
				<button type="submit" class="btn btn-primary">찾기</button>
				<a class="lf-reset" href="<%= a11yUrl %>/checks">조건 지우기</a>
			</form>

<% if (checkList.isEmpty()) { %>
			<div class="empty-box" style="margin-top: 20px;">
				<p class="empty-title">점검 기록이 없어요</p>
				<p class="empty-desc">점검 항목 화면에서 기록을 남겨 주세요.</p>
				<a class="btn btn-sm" href="<%= a11yUrl %>/list">점검 항목 보기</a>
			</div>
<% } else { %>
			<div class="table-wrap">
				<table class="data-table">
					<caption class="sr-only">점검 기록 목록</caption>
					<thead>
						<tr><th scope="col">점검일</th><th scope="col">항목</th><th scope="col">화면</th><th scope="col">결과</th><th scope="col">방법</th><th scope="col">메모</th><th scope="col">관리</th></tr>
					</thead>
					<tbody>
<%	for (A11yCheckDTO c : checkList) { %>
						<tr>
							<td class="num"><%= c.getCheckDay() %></td>
							<th scope="row"><a class="link-btn" href="<%= a11yUrl %>/guide?itemCode=<%= enc(c.getItemCode()) %>"><%= h(c.getItemCode()) %> <%= h(c.getItemName()) %></a></th>
							<td><%= h(c.getPageId()) %></td>
							<td><span class="badge<%= c.getCheckResult() == CheckResult.PASS ? " badge-own" : c.getCheckResult() == CheckResult.FAIL ? " badge-hot" : "" %>"><%= c.getCheckResult().getLabel() %></span></td>
							<td><%= h(c.getToolName()) %></td>
							<td><%= c.getMemo() == null ? "-" : h(c.getMemo()) %></td>
							<td>
								<div class="row-actions">
									<a class="link-btn" href="<%= a11yUrl %>/check/edit?checkId=<%= c.getCheckId() %>">수정</a>
									<form action="<%= a11yUrl %>/check/delete" method="post" onsubmit="return confirm('점검 기록을 삭제할까요?');">
										<input type="hidden" name="checkId" value="<%= c.getCheckId() %>">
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
	String pgUrl = a11yUrl + "/checks?itemCode=" + enc(fItem) + "&amp;pageId=" + enc(fPage) + "&amp;result=" + enc(fResult) + "&amp;page=";
%>
<%@ include file="/WEB-INF/views/common/paging.jspf" %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
