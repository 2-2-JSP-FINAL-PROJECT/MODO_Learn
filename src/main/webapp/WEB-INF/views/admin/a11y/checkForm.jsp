<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.a11y.dto.A11yGuideDTO, com.modo.a11y.dto.A11yCheckDTO" %>
<%--
	관리자 점검 기록 수정 (현호작성) - /admin/a11y/check/edit?checkId= (AdminA11yController)
	컨트롤러가 넘기는 값 : check (A11yCheckDTO), guideList (항목 선택 목록), error
	수정이 끝나면 점검 기록 목록(/admin/a11y/checks?done=edit)으로 간다
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	A11yCheckDTO ck = (A11yCheckDTO) request.getAttribute("check");
	if (ck == null) ck = new A11yCheckDTO();
	@SuppressWarnings("unchecked")
	List<A11yGuideDTO> guideList = (List<A11yGuideDTO>) request.getAttribute("guideList");
	if (guideList == null) guideList = Collections.emptyList();
	String error = (String) request.getAttribute("error");

	String adminMenu = "a11y";
	String a11yUrl = ctx + "/admin/a11y";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">점검 기록 수정</h1>
			<p class="my-desc"><a class="link-btn" href="<%= a11yUrl %>/checks">점검 기록 목록으로</a></p>

<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<form class="panel" action="<%= a11yUrl %>/check/edit" method="post">
				<input type="hidden" name="checkId" value="<%= ck.getCheckId() %>">
				<div class="form-field">
					<label for="ck-item">점검 항목 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
					<select id="ck-item" name="itemCode" required>
<% for (A11yGuideDTO g : guideList) { %>
						<option value="<%= h(g.getItemCode()) %>"<%= g.getItemCode().equals(ck.getItemCode()) ? " selected" : "" %>><%= h(g.getItemCode()) %> <%= h(g.getItemName()) %></option>
<% } %>
					</select>
				</div>
<%@ include file="/WEB-INF/views/admin/a11y/checkFields.jspf" %>
				<div class="form-actions">
					<a class="btn" href="<%= a11yUrl %>/checks">목록</a>
					<button type="submit" class="btn btn-primary">수정하기</button>
				</div>
			</form>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
