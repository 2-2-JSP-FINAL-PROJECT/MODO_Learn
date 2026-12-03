<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, com.modo.report.dto.ReportDTO, com.modo.report.dto.ReportStatus, com.modo.report.dto.ReportResult, com.modo.report.dto.ReasonType" %>
<%--
	신고 처리 (성환작성) - /admin/report/list?status= (AdminReportController)
	컨트롤러가 넘기는 값 : reportList (처리 대기 먼저), status (WAIT/DONE, 없으면 전체), error
	처리 : POST /admin/report/process (reportId, result) - "강의 숨김"이면 강의도 숨김 처리됨
	(현호작성) 신고 사유 조건 ?reason= (DELETED / PRIVATE / WRONG_CATEGORY / ETC, 없으면 전체) - 컨트롤러가 reason 도 넘김
	           처리 뒤에는 ?done=처리결과 로 돌아와서 안내 문구를 보여 주고, 보던 상태·사유 조건은 그대로 유지
--%>
<% request.setAttribute("pageTitle", "신고 처리"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<ReportDTO> reportList = (List<ReportDTO>) request.getAttribute("reportList");
	ReportStatus status = (ReportStatus) request.getAttribute("status");   // 지금 고른 탭 (전체면 null)
	String error = (String) request.getAttribute("error");

	// 현호작성 : 신고 사유 조건 · 처리 결과 안내
	ReasonType reason = (ReasonType) request.getAttribute("reason");          // 지금 고른 사유 (전체면 null)
	String reasonQs = reason == null ? "" : "reason=" + reason.name();        // 상태 탭을 눌러도 사유 조건 유지
	String done = request.getParameter("done");
	String doneMsg = "FIXED".equals(done) ? "'링크 수정'으로 처리했어요."
			: "HIDDEN".equals(done) ? "'강의 숨김'으로 처리했어요. 그 강의는 이제 사이트에 보이지 않아요. (강의 관리에서 다시 공개할 수 있어요)"
			: "NO_PROBLEM".equals(done) ? "'문제 없음'으로 처리했어요." : null;
	String rpUrl = ctx + "/admin/report/list";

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

			<%-- 현호작성 : 왼쪽 상태 탭 + 오른쪽 신고 사유 셀렉트 (셀렉트는 [적용]을 눌러야 바뀜) --%>
			<div class="rp-tools">
			<%-- 탭 : 전체 / 처리 대기 / 처리 완료 (팀 공통 .chip 모양) --%>
			<nav class="chip-row" aria-label="처리 상태">
				<a class="chip<%= status == null ? " on" : "" %>" href="<%= rpUrl %><%= reason == null ? "" : "?" + reasonQs %>"<%= status == null ? " aria-current=\"page\"" : "" %>>전체</a>
<%	for (ReportStatus s : ReportStatus.values()) { %>
				<a class="chip<%= s == status ? " on" : "" %>" href="<%= rpUrl %>?status=<%= s.name() %><%= reason == null ? "" : "&amp;" + reasonQs %>"<%= s == status ? " aria-current=\"page\"" : "" %>><%= s.getLabel() %></a>
<%	} %>
			</nav>

				<form class="rp-filter" action="<%= rpUrl %>" method="get">
<%	if (status != null) { %>
					<input type="hidden" name="status" value="<%= status.name() %>">
<%	} %>
					<label for="rp-reason">신고 사유</label>
					<select id="rp-reason" name="reason">
						<option value="">전체</option>
<%	for (ReasonType rt : ReasonType.values()) { %>
						<option value="<%= rt.name() %>"<%= rt == reason ? " selected" : "" %>><%= rt.getLabel() %></option>
<%	} %>
					</select>
					<button type="submit" class="btn btn-sm">적용</button>
				</form>
			</div>

<% if (doneMsg != null) { %>
			<p class="flash flash-ok" role="status"><%= doneMsg %></p>
<% } %>

<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (reportList != null && reportList.isEmpty()) { %>
<%	if (status != null || reason != null) {   // 현호작성 : 조건이 있으면 조건 지우기 안내 %>
			<p class="board-empty">조건에 맞는 신고가 없어요. <a class="link-btn" href="<%= rpUrl %>">조건 지우기</a></p>
<%	} else { %>
			<p class="board-empty">신고가 없어요.</p>
<%	} %>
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
								<%-- 현호작성 : 보던 조건 유지 + '강의 숨김'은 강의가 사이트에서 사라지니 한 번 더 확인 --%>
								<form class="report-process" action="<%= ctx %>/admin/report/process" method="post"
									onsubmit="return this.result.value !== 'HIDDEN' || confirm('강의를 숨기면 사이트에서 보이지 않아요. 숨김으로 처리할까요?');">
									<input type="hidden" name="reportId" value="<%= r.getReportId() %>">
									<input type="hidden" name="status" value="<%= status == null ? "" : status.name() %>">
									<input type="hidden" name="reason" value="<%= reason == null ? "" : reason.name() %>">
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
<%			// 현호작성 : 처리 결과마다 배지 색 (링크 수정 = 파랑, 강의 숨김 = 빨강, 문제 없음 = 회색)
			String rpBadge = r.getResult() == ReportResult.FIXED ? "rp-fixed"
					: r.getResult() == ReportResult.HIDDEN ? "rp-hidden" : "rp-ok"; %>
									<span class="badge <%= rpBadge %>"><%= r.getResult().getLabel() %></span>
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
