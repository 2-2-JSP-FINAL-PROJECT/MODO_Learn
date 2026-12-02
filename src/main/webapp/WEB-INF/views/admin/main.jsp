<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.Map, java.util.Collections" %>
<%--
	관리자 대시보드 (현호작성) - /admin (AdminMainController)
	컨트롤러가 넘기는 값 : waitSuggestCount, waitReportCount, todayJoinCount, lectureCount (숨긴 강의 포함),
	                     levelCounts (ELEM, MIDDLE, HIGH, COMMON 순서 -> 강의 수)
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%!
	// 숫자 속성 꺼내기 (없으면 0)
	private int num(Object value) {
		return value instanceof Integer ? (Integer) value : 0;
	}
%>
<%
	int waitSuggest = num(request.getAttribute("waitSuggestCount"));
	int waitReport = num(request.getAttribute("waitReportCount"));
	int todayJoin = num(request.getAttribute("todayJoinCount"));
	int lectureTotal = num(request.getAttribute("lectureCount"));

	@SuppressWarnings("unchecked")
	Map<String, Integer> levelCounts = (Map<String, Integer>) request.getAttribute("levelCounts");
	if (levelCounts == null) levelCounts = Collections.emptyMap();

	// 막대 길이는 가장 많은 학교급을 100% 로
	int levelMax = 1;
	for (int c : levelCounts.values()) levelMax = Math.max(levelMax, c);

	String adminMenu = "main";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">관리자 대시보드</h1>
			<p class="my-desc">처리할 일과 강의 현황을 한눈에 볼 수 있어요.</p>

			<ul class="dash-stats">
				<li>
					<a class="dash-card<%= waitSuggest > 0 ? " is-todo" : "" %>" href="<%= ctx %>/admin/suggest/list?status=WAIT">
						<span class="dash-label">승인 대기 추천</span>
						<strong class="dash-num"><%= String.format("%,d", waitSuggest) %><small>건</small></strong>
						<span class="dash-more">검토하러 가기</span>
					</a>
				</li>
				<li>
					<a class="dash-card<%= waitReport > 0 ? " is-todo" : "" %>" href="<%= ctx %>/admin/report/list?status=WAIT">
						<span class="dash-label">미처리 신고</span>
						<strong class="dash-num"><%= String.format("%,d", waitReport) %><small>건</small></strong>
						<span class="dash-more">처리하러 가기</span>
					</a>
				</li>
				<li>
					<a class="dash-card" href="<%= ctx %>/admin/member/list">
						<span class="dash-label">오늘 신규 회원</span>
						<strong class="dash-num"><%= String.format("%,d", todayJoin) %><small>명</small></strong>
						<span class="dash-more">회원 관리</span>
					</a>
				</li>
				<li>
					<a class="dash-card" href="<%= ctx %>/admin/lecture/list">
						<span class="dash-label">전체 강의</span>
						<strong class="dash-num"><%= String.format("%,d", lectureTotal) %><small>개</small></strong>
						<span class="dash-more">강의 관리</span>
					</a>
				</li>
			</ul>

			<section class="panel" aria-labelledby="dash-level-title">
				<h2 id="dash-level-title">학교급별 강의 현황</h2>
				<p class="my-desc">숨긴 강의도 포함한 개수예요.</p>
				<ul class="dash-bars">
<%	for (Map.Entry<String, Integer> e : levelCounts.entrySet()) {
		String key = e.getKey();
		int cnt = e.getValue();
		String label = "ELEM".equals(key) ? "초등학교" : "MIDDLE".equals(key) ? "중학교"
				: "HIGH".equals(key) ? "고등학교" : "공통";
		int rate = lectureTotal == 0 ? 0 : Math.round(cnt * 100f / lectureTotal); %>
					<li>
						<a class="dash-bar-name" href="<%= ctx %>/lecture/list?level=<%= key %>"><%= label %></a>
						<span class="dash-bar" aria-hidden="true"><span style="width: <%= cnt * 100 / levelMax %>%;"></span></span>
						<span class="dash-bar-num"><%= String.format("%,d", cnt) %>개 <small>(<%= rate %>%)</small></span>
					</li>
<%	} %>
				</ul>
			</section>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
