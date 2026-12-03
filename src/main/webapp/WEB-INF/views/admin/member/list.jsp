<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.member.dto.MemberDTO, com.modo.member.dto.MemberRole, com.modo.member.dto.MemberStatus, com.modo.common.enums.SchoolLevel" %>
<%--
	관리자 회원 목록 (현호작성) - /admin/member/list?q=&status=&page= (AdminMemberController)
	컨트롤러가 넘기는 값 : memberList (탈퇴 회원 제외, 최근 가입 먼저), count, page, totalPage, q, status (ACTIVE/BLOCKED, 없으면 전체), error
	처리 결과는 ?done= (block / unblock)
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<MemberDTO> memberList = (List<MemberDTO>) request.getAttribute("memberList");
	if (memberList == null) memberList = Collections.emptyList();

	Integer count = (Integer) request.getAttribute("count");
	Integer nowPage = (Integer) request.getAttribute("page");
	Integer totalPage = (Integer) request.getAttribute("totalPage");
	if (count == null) count = memberList.size();
	if (nowPage == null) nowPage = 1;
	if (totalPage == null) totalPage = 1;

	String fQ = (String) request.getAttribute("q");
	String status = (String) request.getAttribute("status");
	String error = (String) request.getAttribute("error");
	String done = request.getParameter("done");
	String doneMsg = "block".equals(done) ? "이용을 제한했어요. 이 회원은 이제 로그인할 수 없어요."
			: "unblock".equals(done) ? "이용 제한을 풀었어요." : null;

	String adminMenu = "member";
	String memUrl = ctx + "/admin/member";
	String keepQs = "q=" + enc(fQ) + (status == null ? "" : "&amp;status=" + status);   // 상태 칩을 눌러도 검색어 유지
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">회원 관리</h1>
			<p class="my-desc">회원 <strong><%= String.format("%,d", count) %></strong>명 (탈퇴 회원 제외) · 이용을 제한하면 그 회원은 로그인할 수 없어요.</p>

<% if (doneMsg != null) { %>
			<p class="flash flash-ok" role="status"><%= doneMsg %></p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<form class="lec-filter" action="<%= memUrl %>/list" method="get" role="search">
<% if (status != null) { %>
				<input type="hidden" name="status" value="<%= status %>">
<% } %>
				<div class="lf-field lf-keyword">
					<label for="am-q">아이디 · 이름 · 이메일 검색</label>
					<input id="am-q" type="search" name="q" value="<%= h(fQ) %>" maxlength="50">
				</div>
				<button type="submit" class="btn btn-primary">검색</button>
<% if (fQ != null) { %>
				<a class="lf-reset" href="<%= memUrl %>/list<%= status == null ? "" : "?status=" + status %>">검색 지우기</a>
<% } %>
			</form>

			<nav class="chip-row" aria-label="회원 상태로 보기">
				<a class="chip" href="<%= memUrl %>/list?q=<%= enc(fQ) %>"<%= status == null ? " aria-current=\"page\"" : "" %>>전체</a>
<% for (MemberStatus s : MemberStatus.values()) { %>
				<a class="chip" href="<%= memUrl %>/list?q=<%= enc(fQ) %>&amp;status=<%= s.name() %>"<%= s.name().equals(status) ? " aria-current=\"page\"" : "" %>><%= s == MemberStatus.BLOCKED ? "이용 제한" : s.getLabel() %></a>
<% } %>
			</nav>

<% if (memberList.isEmpty()) { %>
			<div class="empty-box" style="margin-top: 20px;">
				<p class="empty-title"><%= fQ != null ? "검색 결과가 없어요" : "회원이 없어요" %></p>
			</div>
<% } else { %>
			<div class="table-wrap">
				<table class="data-table">
					<caption class="sr-only">회원 목록</caption>
					<thead>
						<tr><th scope="col">아이디</th><th scope="col">이름</th><th scope="col">이메일</th><th scope="col">학교급</th><th scope="col">가입일</th><th scope="col">상태</th><th scope="col">관리</th></tr>
					</thead>
					<tbody>
<%	for (MemberDTO m : memberList) {
		boolean admin = m.getMemberRole() == MemberRole.ADMIN;
		boolean blocked = m.getMemberStatus() == MemberStatus.BLOCKED;
		SchoolLevel sl = m.getSchoolLevel();
		String school = (sl == null || sl == SchoolLevel.NONE) ? "학부모·교사"
				: sl.getLabel() + (m.getGrade() == null ? "" : " " + m.getGrade() + "학년"); %>
						<tr>
							<th scope="row"><%= h(m.getMemberId()) %></th>
							<td><%= h(m.getMemberName()) %></td>
							<td><%= h(m.getEmail()) %></td>
							<td><%= school %></td>
							<td class="num"><%= m.getRegDate() == null ? "" : m.getRegDate().toLocalDate() %></td>
							<td>
<%		if (admin) { %>
								<span class="badge badge-acc">관리자</span>
<%		} else { %>
								<span class="badge<%= blocked ? " badge-hot" : " badge-own" %>"><%= blocked ? "이용 제한" : "정상" %></span>
<%		} %>
							</td>
							<td>
<%		if (admin) { %>
								<span aria-hidden="true">-</span><span class="sr-only">관리자 계정은 바꿀 수 없어요</span>
<%		} else { %>
								<div class="row-actions">
									<form action="<%= memUrl %>/status" method="post"<%= blocked ? "" : " onsubmit=\"return confirm('이 회원의 이용을 제한할까요?');\"" %>>
										<input type="hidden" name="memberId" value="<%= h(m.getMemberId()) %>">
										<input type="hidden" name="memberStatus" value="<%= blocked ? "ACTIVE" : "BLOCKED" %>">
										<input type="hidden" name="q" value="<%= h(fQ) %>">
										<input type="hidden" name="status" value="<%= status == null ? "" : status %>">
										<input type="hidden" name="page" value="<%= nowPage %>">
										<button type="submit" class="link-btn<%= blocked ? "" : " danger" %>"><%= blocked ? "제한 풀기" : "이용 제한" %><span class="sr-only"> : <%= h(m.getMemberId()) %></span></button>
									</form>
								</div>
<%		} %>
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
	String pgUrl = memUrl + "/list?" + keepQs + "&amp;page=";
%>
<%@ include file="/WEB-INF/views/common/paging.jspf" %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
