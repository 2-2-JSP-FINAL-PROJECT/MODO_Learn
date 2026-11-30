<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, com.modo.report.dto.ReportDTO, com.modo.report.dto.ReportStatus, com.modo.report.dto.ReportResult" %>
<%--
	신고 처리 (성환작성) - /admin/report/list?status= (AdminReportController)
	컨트롤러가 넘기는 값 : reportList (처리 대기 먼저), status (WAIT/DONE, 없으면 전체), error
	처리 : POST /admin/report/process (reportId, result) - "강의 숨김"이면 강의도 숨김 처리됨
--%>
<% request.setAttribute("pageTitle", "신고 처리"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<ReportDTO> reportList = (List<ReportDTO>) request.getAttribute("reportList");
	ReportStatus status = (ReportStatus) request.getAttribute("status");   // 지금 고른 탭 (전체면 null)
	String error = (String) request.getAttribute("error");

	String adminMenu = "report";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">
<link rel="stylesheet" href="<%= ctx %>/css/board.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">신고 처리</h1>
			<p class="my-desc">회원이 보낸 링크 오류 신고예요. "강의 숨김"으로 처리하면 그 강의가 사이트에서 숨겨져요.</p>

			<%-- 탭 : 전체 / 처리 대기 / 처리 완료 (팀 공통 .chip 모양) --%>
			<nav class="chip-row" aria-label="처리 상태">
				<a class="chip<%= status == null ? " on" : "" %>" href="<%= ctx %>/admin/report/list"<%= status == null ? " aria-current=\"page\"" : "" %>>전체</a>
<%	for (ReportStatus s : ReportStatus.values()) { %>
				<a class="chip<%= s == status ? " on" : "" %>" href="<%= ctx %>/admin/report/list?status=<%= s.name() %>"<%= s == status ? " aria-current=\"page\"" : "" %>><%= s.getLabel() %></a>
<%	} %>
			</nav>

<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (reportList != null && reportList.isEmpty()) { %>
			<p class="board-empty">신고가 없어요.</p>
<% } else if (reportList != null) { %>
			<div class="table-wrap">
				<table class="data-table board-table">
					<caption class="sr-only">링크 오류 신고 목록</caption>
					<thead>
						<tr>
							<th scope="col" class="center hide-sm">번호</th>
							<th scope="col">강의</th>
							<th scope="col" class="center hide-sm">신고자</th>
							<th scope="col">사유</th>
							<th scope="col" class="center hide-sm">신고일</th>
							<th scope="col">처리</th>
						</tr>
					</thead>
					<tbody>
<%	for (ReportDTO r : reportList) { %>
						<tr>
							<td class="center hide-sm"><%= r.getReportId() %></td>
							<td class="title"><a href="<%= ctx %>/lecture/detail?lecId=<%= r.getLecId() %>"><%= h(r.getLecTitle()) %></a></td>
							<td class="center hide-sm"><%= h(r.getMemberName()) %></td>
							<td>
								<span class="badge"><%= r.getReasonType().getLabel() %></span>
<%		if (r.getContent() != null) { %>
								<p class="form-help"><%= h(r.getContent()) %></p>
<%		} %>
							</td>
							<td class="center hide-sm"><%= r.getRegDate().toLocalDate() %></td>
							<td>
<%		if (r.getReportStatus() == ReportStatus.WAIT) { %>
								<%-- 처리 대기 : 결과 고르고 처리 --%>
								<form class="report-process" action="<%= ctx %>/admin/report/process" method="post">
									<input type="hidden" name="reportId" value="<%= r.getReportId() %>">
									<label class="sr-only" for="result-<%= r.getReportId() %>">처리 결과</label>
									<select id="result-<%= r.getReportId() %>" name="result" required>
										<option value="">결과 선택</option>
<%			for (ReportResult res : ReportResult.values()) { %>
										<option value="<%= res.name() %>"><%= res.getLabel() %></option>
<%			} %>
									</select>
									<button type="submit" class="btn btn-primary btn-sm">처리</button>
								</form>
<%		} else { %>
								<%-- 처리 완료 : 결과와 처리일 --%>
								<p class="report-done">
									<span class="badge badge-own"><%= r.getResult().getLabel() %></span>
									<small><%= r.getProcDate().toLocalDate() %> 처리</small>
								</p>
<%		} %>
							</td>
						</tr>
<%	} %>
					</tbody>
				</table>
			</div>
<% } %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
