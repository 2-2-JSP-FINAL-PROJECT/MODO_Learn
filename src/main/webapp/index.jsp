<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%-- 첫 주소(/MODO_Learn/)로 들어오면 메인 화면(MainController, /main)으로 보낸다 (현호작성) --%>
<% response.sendRedirect(request.getContextPath() + "/main"); %>
