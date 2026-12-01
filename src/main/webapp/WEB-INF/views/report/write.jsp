<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="com.modo.report.dto.ReasonType, com.modo.report.dto.ReportDTO" %>
<%--
	강의 신고 화면 (성환작성) - GET /report/write?lecId= (ReportController)
	컨트롤러가 넘기는 값 : lecId (강의 번호, 이상한 값이면 null), reasonTypes (신고 사유 목록), error,
	                     report (신고 실패로 돌아왔을 때 입력했던 값, 처음 들어오면 null)
	보내기 : POST /report/write (lecId, reasonType, content)
--%>
<% request.setAttribute("pageTitle", "강의 신고"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	// 컨트롤러가 request 에 담아 준 값 꺼내기 (담은 이름 그대로)
	Integer lecId = (Integer) request.getAttribute("lecId");
	ReasonType[] reasonTypes = (ReasonType[]) request.getAttribute("reasonTypes");
	String error = (String) request.getAttribute("error");
	ReportDTO report = (ReportDTO) request.getAttribute("report");

	// 실패해서 돌아왔으면 고른 사유·쓴 내용을 다시 채움 (처음이면 빈 값)
	ReasonType selectedReason = (report == null) ? null : report.getReasonType();
	String content = (report == null || report.getContent() == null) ? "" : report.getContent();
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">
<link rel="stylesheet" href="<%= ctx %>/css/board.css">

<div class="inner">
	<div class="page-head">
		<h1 class="page-title">강의 신고</h1>
		<p class="page-desc">영상이 안 나오거나 링크가 깨졌다면 알려 주세요. 확인한 뒤 조치할게요.</p>
	</div>

<% if (error != null) { %>
	<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (lecId != null) { %>   <%-- 강의 번호가 올바를 때만 폼을 보여 줌 --%>
	<form class="panel" action="<%= ctx %>/report/write" method="post">
		<%-- 어떤 강의를 신고하는지 같이 보냄 (화면에는 안 보임) --%>
		<input type="hidden" name="lecId" value="<%= lecId %>">

		<div class="form-field">
			<label for="reasonType">신고 사유 <span class="req">*</span></label>
			<select id="reasonType" name="reasonType" required>
				<option value="">선택하세요</option>
<%	for (ReasonType r : reasonTypes) { %>
				<option value="<%= r.name() %>"<%= r == selectedReason ? " selected" : "" %>><%= r.getLabel() %></option>
<%	} %>
			</select>
		</div>

		<div class="form-field">
			<label for="content">상세 내용</label>
			<textarea id="content" name="content" rows="5" maxlength="300" placeholder="어떤 문제가 있는지 적어 주세요."><%= h(content) %></textarea>
			<p class="form-help">"기타"를 골랐으면 꼭 써 주세요. 300자까지 쓸 수 있어요.</p>
		</div>

		<div class="form-actions">
			<a class="btn" href="<%= ctx %>/lecture/detail?lecId=<%= lecId %>">취소</a>
			<button type="submit" class="btn btn-primary">신고하기</button>
		</div>
	</form>
<% } else { %>
	<div class="board-bottom">
		<a class="btn" href="<%= ctx %>/main">메인으로</a>
	</div>
<% } %>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
