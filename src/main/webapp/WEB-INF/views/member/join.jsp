<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="com.modo.member.dto.MemberDTO" %>
<%--
	회원가입 (현호작성) - GET /member/join 화면, POST /member/join 처리 (MemberController)
	컨트롤러가 넘기는 값 (가입 실패했을 때) : error (메시지), member (MemberDTO, 입력했던 값 / 비밀번호는 비어 있음)
	입력 규칙은 MemberService.validateJoin 과 같게 안내한다
--%>
<% request.setAttribute("pageTitle", "회원가입"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	String error = (String) request.getAttribute("error");
	MemberDTO member = (MemberDTO) request.getAttribute("member");
	if (member == null) member = new MemberDTO();

	SchoolLevel pickLevel = member.getSchoolLevel();
	Integer pickGrade = member.getGrade();
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner auth-wrap">
	<div class="auth-card wide">
		<h1 class="auth-title">회원가입</h1>
		<p class="auth-desc">학교급과 학년을 알려 주면 맞는 강의를 먼저 보여 드려요. <span class="req">*</span> 표시는 꼭 입력해 주세요.</p>

<% if (error != null) { %>
		<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

		<form action="<%= ctx %>/member/join" method="post">
			<div class="form-field">
				<label for="join-id">아이디 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
				<input id="join-id" type="text" name="memberId" value="<%= h(member.getMemberId()) %>" required
					minlength="4" maxlength="20" pattern="[a-z0-9]{4,20}" autocomplete="username" autocapitalize="off"
					aria-describedby="join-id-help">
				<p id="join-id-help" class="form-help">영문 소문자와 숫자 4~20자</p>
			</div>

			<div class="form-row">
				<div class="form-field">
					<label for="join-pw">비밀번호 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
					<input id="join-pw" type="password" name="memberPw" required minlength="8" maxlength="20"
						autocomplete="new-password" aria-describedby="join-pw-help">
				</div>
				<div class="form-field">
					<label for="join-pw2">비밀번호 확인 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
					<input id="join-pw2" type="password" name="memberPw2" required minlength="8" maxlength="20" autocomplete="new-password">
				</div>
			</div>
			<p id="join-pw-help" class="form-help">영문과 숫자를 함께 넣어 8~20자</p>

			<div class="form-field">
				<label for="join-name">이름 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
				<input id="join-name" type="text" name="memberName" value="<%= h(member.getMemberName()) %>" required maxlength="30" autocomplete="name">
			</div>

			<div class="form-field">
				<label for="join-email">이메일 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
				<input id="join-email" type="email" name="email" value="<%= h(member.getEmail()) %>" required maxlength="100" autocomplete="email">
			</div>

			<div class="form-row">
				<div class="form-field">
					<label for="join-level">학교급 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
					<select id="join-level" name="schoolLevel" class="js-cs-level" required aria-describedby="join-level-help">
						<option value="" data-max-grade="0">선택해 주세요</option>
<% for (SchoolLevel level : SchoolLevel.values()) { %>
						<option value="<%= level.name() %>" data-max-grade="<%= level.getMaxGrade() %>"<%= level == pickLevel ? " selected" : "" %>><%= level == SchoolLevel.NONE ? "해당 없음 (학부모·교사)" : level.getLabel() %></option>
<% } %>
					</select>
				</div>
				<div class="form-field">
					<label for="join-grade">학년</label>
					<select id="join-grade" name="grade" class="js-cs-grade"<%= pickLevel == null || pickLevel == SchoolLevel.NONE ? " disabled" : "" %>>
						<option value="">학년 선택</option>
<% if (pickLevel != null) {
	for (int g = 1; g <= pickLevel.getMaxGrade(); g++) { %>
						<option value="<%= g %>"<%= pickGrade != null && pickGrade == g ? " selected" : "" %>><%= g %>학년</option>
<%	}
} %>
					</select>
				</div>
			</div>
			<p id="join-level-help" class="form-help">학생은 학년도 골라 주세요. 학부모·교사는 "해당 없음"을 고르면 학년을 고르지 않아요.</p>

			<button type="submit" class="btn btn-primary btn-block">가입하기</button>
		</form>

		<p class="auth-links">
			<span>이미 회원이신가요?</span>
			<a href="<%= ctx %>/member/login">로그인</a>
		</p>
	</div>
</div>

<%-- 학교급을 고르면 학년 목록을 바꾸는 스크립트 (메인 화면 검색과 같은 것) --%>
<script src="<%= ctx %>/js/main.js" defer></script>
<%@ include file="/WEB-INF/views/common/footer.jspf" %>
