<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%--
	404 안내 (현호작성) - 없는 주소이거나 컨트롤러가 sendError(404) 를 보낸 경우 (WEB-INF/web.xml 의 error-page)
	응답 코드는 404 그대로 두고, 메인 화면으로 갈 수 있는 버튼을 보여 준다
--%>
<%
	request.setAttribute("pageTitle", "페이지를 찾을 수 없어요");
%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<section class="error-page" aria-labelledby="error-title">
		<p class="error-code" aria-hidden="true">404</p>
		<h1 id="error-title" class="error-title">페이지를 찾을 수 없어요</h1>
		<p class="error-desc">
			주소가 바뀌었거나 없어진 페이지예요.<br>
			입력한 주소가 맞는지 한 번 더 확인해 주세요.
		</p>
		<div class="error-actions">
			<a class="btn btn-primary btn-lg" href="<%= ctx %>/main">메인 화면으로 가기</a>
			<button type="button" class="btn btn-lg" onclick="history.back();">이전 페이지</button>
		</div>
	</section>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
