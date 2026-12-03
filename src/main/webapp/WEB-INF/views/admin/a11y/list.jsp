<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.a11y.dto.A11yGuideDTO, com.modo.a11y.dto.PrincipleStatDTO, com.modo.a11y.dto.Principle" %>
<%--
	관리자 접근성 점검 (현호작성) - /admin/a11y/list?principle= (AdminA11yController)
	컨트롤러가 넘기는 값
		statList  : List<PrincipleStatDTO>  원칙별 통과율 (통과 / (통과 + 미흡), 해당 없음 빼고)
		guideList : List<A11yGuideDTO>      KWCAG 2.2 검사 항목 (항목별 통과·미흡 수, 마지막 점검일)
		principle : 고른 원칙 (없으면 전체), error
	항목은 MODO_Learn_a11y_guide_data.sql 로 33개를 넣어야 보인다
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<PrincipleStatDTO> statList = (List<PrincipleStatDTO>) request.getAttribute("statList");
	@SuppressWarnings("unchecked")
	List<A11yGuideDTO> guideList = (List<A11yGuideDTO>) request.getAttribute("guideList");
	if (statList == null) statList = Collections.emptyList();
	if (guideList == null) guideList = Collections.emptyList();

	String fPrinciple = (String) request.getAttribute("principle");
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
			<div class="list-tools" style="margin-top: 0;">
				<div>
					<h1 class="my-title">접근성 점검 (KWCAG 2.2)</h1>
					<p class="my-desc">한국형 웹 콘텐츠 접근성 지침 33개 항목을 화면별로 점검하고 기록해요.</p>
				</div>
				<a class="btn btn-sm" href="<%= a11yUrl %>/checks">점검 기록 전체 보기</a>
			</div>

<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<%-- 원칙별 통과율 --%>
			<div class="table-wrap">
				<table class="data-table">
					<caption>원칙별 통과율 (통과 ÷ (통과 + 미흡), 해당 없음은 빼고 계산)</caption>
					<thead>
						<tr><th scope="col">원칙</th><th scope="col">점검한 항목</th><th scope="col">통과</th><th scope="col">미흡</th><th scope="col">해당 없음</th><th scope="col">통과율</th></tr>
					</thead>
					<tbody>
<% for (PrincipleStatDTO st : statList) { %>
						<tr>
							<th scope="row"><%= st.getPrinciple() == null ? "" : st.getPrinciple().getLabel() %></th>
							<td class="num"><%= st.getCheckedItemCount() %> / <%= st.getItemCount() %></td>
							<td class="num"><%= st.getPassCount() %></td>
							<td class="num"><%= st.getFailCount() %></td>
							<td class="num"><%= st.getNaCount() %></td>
							<td class="num"><strong><%= st.getPassCount() + st.getFailCount() == 0 ? "-" : st.getPassRate() + "%" %></strong></td>
						</tr>
<% } %>
<% if (statList.isEmpty()) { %>
						<tr><td colspan="6">점검 항목이 아직 없어요. 기본 데이터(33개)를 먼저 넣어 주세요.</td></tr>
<% } %>
					</tbody>
				</table>
			</div>

			<nav class="chip-row" aria-label="원칙으로 보기">
				<a class="chip" href="<%= a11yUrl %>/list"<%= fPrinciple == null ? " aria-current=\"page\"" : "" %>>전체</a>
<% for (Principle p : Principle.values()) { %>
				<a class="chip" href="<%= a11yUrl %>/list?principle=<%= p.name() %>"<%= p.name().equals(fPrinciple) ? " aria-current=\"page\"" : "" %>><%= p.getLabel() %></a>
<% } %>
			</nav>

<% if (!guideList.isEmpty()) { %>
			<div class="table-wrap">
				<table class="data-table">
					<caption class="sr-only">검사 항목 목록</caption>
					<thead>
						<tr><th scope="col">번호</th><th scope="col">검사 항목</th><th scope="col">원칙</th><th scope="col">통과</th><th scope="col">미흡</th><th scope="col">마지막 점검</th><th scope="col">점검</th></tr>
					</thead>
					<tbody>
<%	for (A11yGuideDTO g : guideList) { %>
						<tr>
							<td class="num"><%= h(g.getItemCode()) %></td>
							<th scope="row"><%= h(g.getItemName()) %></th>
							<td><%= g.getPrinciple() == null ? "" : g.getPrinciple().getLabel() %></td>
							<td class="num"><%= g.getPassCount() %></td>
							<td class="num"><%= g.getFailCount() > 0 ? "<strong>" + g.getFailCount() + "</strong>" : "0" %></td>
							<td class="num"><%= g.getLastCheckDay() == null ? "점검 전" : g.getLastCheckDay().toString() %></td>
							<td><a class="link-btn" href="<%= a11yUrl %>/guide?itemCode=<%= enc(g.getItemCode()) %>">점검하기<span class="sr-only"> : <%= h(g.getItemCode()) %> <%= h(g.getItemName()) %></span></a></td>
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
