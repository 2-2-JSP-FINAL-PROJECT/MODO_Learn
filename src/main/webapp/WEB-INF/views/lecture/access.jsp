<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.lecture.dto.LectureDTO,
		com.modo.access.dto.AccessSummaryDTO, com.modo.access.dto.AccessType" %>
<%--
	자막 · 수어 강의 (현호작성) - /lecture/access?type=CAPTION·SIGN·AUDIO_DESC
	관리자가 확인한(verify_yn = Y) 자막·수어·음성해설이 하나라도 있는 강의만 보여 준다

	컨트롤러(AccessController)가 넘기는 값
		accessList : List<AccessSummaryDTO>  (안의 lecture 가 강의 정보)
		count, page, totalPage : Integer      type : String (없으면 전체)
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<AccessSummaryDTO> accessList = (List<AccessSummaryDTO>) request.getAttribute("accessList");
	if (accessList == null) accessList = Collections.emptyList();

	Integer count = (Integer) request.getAttribute("count");
	Integer nowPage = (Integer) request.getAttribute("page");
	Integer totalPage = (Integer) request.getAttribute("totalPage");
	String type = (String) request.getAttribute("type");
	if (count == null) count = accessList.size();
	if (nowPage == null) nowPage = 1;
	if (totalPage == null) totalPage = 1;

	String accessUrl = ctx + "/lecture/access";
%>
<link rel="stylesheet" href="<%= ctx %>/css/main.css">
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">

<div class="inner">

	<div class="page-head">
		<p class="page-kicker">듣기 어려워도, 보기 어려워도 함께 배워요</p>
		<h1 class="page-title">자막 · 수어 강의</h1>
		<p class="page-desc">자막·수어·음성해설이 있는 강의만 모았어요. 운영자가 실제로 확인한 강의에만 뱃지를 달아요.</p>
	</div>

	<%-- 종류 고르기 (링크라서 누르면 화면이 바뀐다) --%>
	<nav class="chip-row" aria-label="접근성 종류">
		<a class="chip" href="<%= accessUrl %>"<%= type == null ? " aria-current=\"page\"" : "" %>>전체</a>
<% for (AccessType t : AccessType.values()) { %>
		<a class="chip" href="<%= accessUrl %>?type=<%= t.name() %>"<%= t.name().equals(type) ? " aria-current=\"page\"" : "" %>><%= t.getLabel() %></a>
<% } %>
	</nav>

	<div class="list-tools">
		<p class="list-count" role="status">강의 <strong><%= String.format("%,d", count) %></strong>개</p>
<% if (loginUser != null) { %>
		<a class="sec-link" href="<%= ctx %>/mypage/a11y">자막 자동 켜기 설정
			<svg viewBox="0 0 24 24" width="12" height="12" aria-hidden="true"><path d="M9 5l7 7-7 7" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></svg>
		</a>
<% } %>
	</div>

<% if (accessList.isEmpty()) { %>
	<div class="empty-box">
		<span class="empty-icon" aria-hidden="true">
			<svg viewBox="0 0 24 24" width="34" height="34"><rect x="3" y="6" width="18" height="12" rx="2" fill="none" stroke="currentColor" stroke-width="1.6"/><path d="M7 13h4M13 13h4M7 10h10" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>
		</span>
		<p class="empty-title">아직 확인된 강의가 없어요</p>
		<p class="empty-desc">자막·수어가 있는 강의를 알고 있다면 강의 추천에서 체크해 알려 주세요.</p>
		<a class="btn btn-sm" href="<%= ctx %>/suggest">강의 추천하기</a>
	</div>
<% } else { %>
	<ul class="lec-grid">
<%	for (AccessSummaryDTO acc : accessList) {
		LectureDTO lec = acc.getLecture(); %>
<%@ include file="/WEB-INF/views/lecture/card.jspf" %>
<%	} %>
	</ul>
<% } %>

<%
	int pgNow = nowPage;
	int pgTotal = totalPage;
	String pgUrl = accessUrl + "?type=" + enc(type) + "&amp;page=";
%>
<%@ include file="/WEB-INF/views/common/paging.jspf" %>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
