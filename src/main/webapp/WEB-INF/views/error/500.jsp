<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%--
	500 안내 (현호작성) - 서버에서 오류가 났거나 처리 못 한 예외가 생긴 경우 (WEB-INF/web.xml 의 error-page)
	응답 코드는 500 그대로 두고, 오류 내용은 보여 주지 않는다 (톰캣 기본 화면에 나오는 코드 정보 숨김)
--%>
<%
	request.setAttribute("pageTitle", "잠시 문제가 생겼어요");
%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<section class="error-page" aria-labelledby="error-title">
		<p class="error-code" aria-hidden="true">500</p>
		<h1 id="error-title" class="error-title">잠시 문제가 생겼어요</h1>
		<p class="error-desc">
			서버에서 요청을 처리하다가 오류가 났어요.<br>
			잠시 뒤에 다시 시도해 주세요.
		</p>
		<div class="error-actions">
			<a class="btn btn-primary btn-lg" href="<%= ctx %>/main">메인 화면으로 가기</a>
			<button type="button" class="btn btn-lg" onclick="history.back();">이전 페이지</button>
		</div>
	</section>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
