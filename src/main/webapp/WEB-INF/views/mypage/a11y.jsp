<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="com.modo.a11y.dto.FontSize, com.modo.access.dto.AccessLang, com.modo.common.enums.YnType" %>
<%--
	접근성 설정 (현호작성) - GET /mypage/a11y, POST /mypage/a11y/save · /reset (A11ySettingController)
	컨트롤러가 넘기는 값 : setting (A11ySettingDTO, 설정한 적 없으면 기본값), error
	처리 결과는 ?done=save / reset
	(변수 이름 a11y 는 header.jspf 가 세션 값으로 이미 쓰고 있어서 여기서는 setting 으로 쓴다)
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	A11ySettingDTO setting = (A11ySettingDTO) request.getAttribute("setting");
	if (setting == null) setting = A11ySettingDTO.defaults(loginUser == null ? null : loginUser.getMemberId());

	String error = (String) request.getAttribute("error");
	String done = request.getParameter("done");

	double[] rates = { 0.5, 0.8, 1.0, 1.2, 1.5, 2.0 };
	String myMenu = "a11y";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/mypage/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">접근성 설정</h1>
			<p class="my-desc">저장하면 이 계정으로 로그인한 모든 기기·화면에 바로 적용돼요.</p>

<% if ("save".equals(done)) { %>
			<p class="flash flash-ok" role="status">접근성 설정을 저장했어요.</p>
<% } else if ("reset".equals(done)) { %>
			<p class="flash flash-ok" role="status">기본 설정으로 되돌렸어요.</p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<form action="<%= ctx %>/mypage/a11y/save" method="post">

				<%-- 보기 --%>
				<div class="panel">
					<h2>보기</h2>
					<fieldset class="form-field">
						<legend>글자 크기</legend>
						<div class="radio-chips">
<% for (FontSize size : FontSize.values()) { %>
							<label><input type="radio" name="fontSize" value="<%= size.name() %>"<%= size == setting.getFontSize() ? " checked" : "" %>> <%= size.getLabel() %></label>
<% } %>
						</div>
					</fieldset>
					<div class="form-field">
						<span class="form-label">화면</span>
						<div class="check-list">
							<label><input type="checkbox" name="contrastYn" value="Y"<%= setting.getContrastYn() == YnType.Y ? " checked" : "" %>> 고대비 (검은 바탕 · 밝은 글자)</label>
							<label><input type="checkbox" name="stopMotionYn" value="Y"<%= setting.getStopMotionYn() == YnType.Y ? " checked" : "" %>> 움직이는 효과 끄기</label>
						</div>
					</div>
				</div>

				<%-- 듣기 --%>
				<div class="panel">
					<h2>듣기 (읽어주기)</h2>
					<div class="form-field">
						<div class="check-list">
							<label><input type="checkbox" name="ttsYn" value="Y"<%= setting.getTtsYn() == YnType.Y ? " checked" : "" %>> 읽어주기 버튼 보이기</label>
						</div>
					</div>
					<div class="form-field">
						<label for="tts-rate">읽기 속도</label>
						<select id="tts-rate" name="ttsRate">
<% for (double r : rates) { %>
							<option value="<%= r %>"<%= Math.abs(r - setting.getTtsRate()) < 0.01 ? " selected" : "" %>><%= r %>배<%= r == 1.0 ? " (보통)" : "" %></option>
<% } %>
						</select>
					</div>
				</div>

				<%-- 자막 --%>
				<div class="panel">
					<h2>자막</h2>
					<div class="form-field">
						<div class="check-list">
							<label><input type="checkbox" name="captionAutoYn" value="Y"<%= setting.getCaptionAutoYn() == YnType.Y ? " checked" : "" %>> 자막이 있는 강의는 자막을 켠 채로 재생</label>
						</div>
					</div>
					<div class="form-field">
						<label for="caption-lang">먼저 켤 자막 언어</label>
						<select id="caption-lang" name="captionLang">
<% for (AccessLang lang : AccessLang.values()) {
	if (lang == AccessLang.KSL) continue; %>
							<option value="<%= lang.getCode() %>"<%= lang == setting.getCaptionLang() ? " selected" : "" %>><%= lang.getLabel() %></option>
<% } %>
						</select>
					</div>
				</div>

				<div class="form-actions">
					<button type="submit" class="btn btn-primary">저장하기</button>
				</div>
			</form>

			<form class="form-actions" action="<%= ctx %>/mypage/a11y/reset" method="post" onsubmit="return confirm('기본 설정으로 되돌릴까요?');">
				<button type="submit" class="btn">기본 설정으로 되돌리기</button>
			</form>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
