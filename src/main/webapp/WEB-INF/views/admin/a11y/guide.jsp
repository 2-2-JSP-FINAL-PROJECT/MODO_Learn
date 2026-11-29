<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.a11y.dto.A11yGuideDTO, com.modo.a11y.dto.A11yCheckDTO, com.modo.a11y.dto.CheckResult" %>
<%--
	관리자 접근성 점검 항목 1개 (현호작성) - /admin/a11y/guide?itemCode= (AdminA11yController)
	컨트롤러가 넘기는 값 : guide (A11yGuideDTO), checkList (이 항목의 점검 기록), check (등록 실패했을 때 입력값), error
	처리 결과는 ?done= (guide / add / delete)
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	A11yGuideDTO guide = (A11yGuideDTO) request.getAttribute("guide");
	@SuppressWarnings("unchecked")
	List<A11yCheckDTO> checkList = (List<A11yCheckDTO>) request.getAttribute("checkList");
	if (checkList == null) checkList = Collections.emptyList();

	A11yCheckDTO ck = (A11yCheckDTO) request.getAttribute("check");
	if (ck == null) ck = new A11yCheckDTO();
	String error = (String) request.getAttribute("error");
	String done = request.getParameter("done");
	String doneMsg = "guide".equals(done) ? "적용 방법을 고쳤어요." : "add".equals(done) ? "점검 기록을 남겼어요."
			: "delete".equals(done) ? "점검 기록을 삭제했어요." : null;

	String adminMenu = "a11y";
	String a11yUrl = ctx + "/admin/a11y";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
<% if (guide != null) { %>
			<p class="page-kicker"><%= guide.getPrinciple() == null ? "" : guide.getPrinciple().getLabel() %> · <%= h(guide.getItemCode()) %></p>
			<h1 class="my-title"><%= h(guide.getItemName()) %></h1>
			<p class="my-desc"><a class="link-btn" href="<%= a11yUrl %>/list">점검 항목 목록으로</a></p>
<% } %>

<% if (doneMsg != null) { %>
			<p class="flash flash-ok" role="status"><%= doneMsg %></p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (guide != null) { %>
			<%-- 적용 방법 (항목 번호·이름·원칙은 지침 그대로라 못 고침) --%>
			<form class="panel" action="<%= a11yUrl %>/guide/edit" method="post">
				<h2>모두의 강의실 적용 방법</h2>
				<input type="hidden" name="itemCode" value="<%= h(guide.getItemCode()) %>">
				<div class="form-field">
					<label for="gd-method">적용 방법 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
					<textarea id="gd-method" name="applyMethod" required maxlength="500"><%= h(guide.getApplyMethod()) %></textarea>
				</div>
				<div class="form-field">
					<label for="gd-pages">주로 해당하는 화면 ID</label>
					<input id="gd-pages" type="text" name="pageIds" value="<%= h(guide.getPageIds()) %>" maxlength="100" placeholder="예 : UI-01,UI-02">
				</div>
				<div class="form-actions">
					<button type="submit" class="btn btn-sm">적용 방법 저장</button>
				</div>
			</form>

			<%-- 점검 기록 남기기 --%>
			<form class="panel" action="<%= a11yUrl %>/check/write" method="post">
				<h2>점검 기록 남기기</h2>
				<input type="hidden" name="itemCode" value="<%= h(guide.getItemCode()) %>">
<%@ include file="/WEB-INF/views/admin/a11y/checkFields.jspf" %>
				<div class="form-actions">
					<button type="submit" class="btn btn-primary">기록하기</button>
				</div>
			</form>

			<%-- 이 항목 점검 기록 --%>
			<div class="panel">
				<h2>이 항목 점검 기록 (최근 <%= checkList.size() %>건)</h2>
<%	if (checkList.isEmpty()) { %>
				<p class="form-help">아직 점검 기록이 없어요.</p>
<%	} else { %>
				<div class="table-wrap">
					<table class="data-table">
						<caption class="sr-only"><%= h(guide.getItemCode()) %> 점검 기록</caption>
						<thead>
							<tr><th scope="col">점검일</th><th scope="col">화면</th><th scope="col">결과</th><th scope="col">방법</th><th scope="col">메모</th><th scope="col">점검자</th><th scope="col">관리</th></tr>
						</thead>
						<tbody>
<%		for (A11yCheckDTO c : checkList) { %>
							<tr>
								<td class="num"><%= c.getCheckDay() %></td>
								<td><%= h(c.getPageId()) %></td>
								<td><span class="badge<%= c.getCheckResult() == CheckResult.PASS ? " badge-own" : c.getCheckResult() == CheckResult.FAIL ? " badge-hot" : "" %>"><%= c.getCheckResult().getLabel() %></span></td>
								<td><%= h(c.getToolName()) %></td>
								<td><%= c.getMemo() == null ? "-" : h(c.getMemo()) %></td>
								<td><%= h(c.getCheckUserName()) %></td>
								<td>
									<div class="row-actions">
										<a class="link-btn" href="<%= a11yUrl %>/check/edit?checkId=<%= c.getCheckId() %>">수정</a>
										<form action="<%= a11yUrl %>/check/delete" method="post" onsubmit="return confirm('점검 기록을 삭제할까요?');">
											<input type="hidden" name="checkId" value="<%= c.getCheckId() %>">
											<input type="hidden" name="itemCode" value="<%= h(guide.getItemCode()) %>">
											<button type="submit" class="link-btn danger">삭제</button>
										</form>
									</div>
								</td>
							</tr>
<%		} %>
						</tbody>
					</table>
				</div>
<%	} %>
			</div>
<% } %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
