<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="com.modo.notice.dto.NoticeDTO, com.modo.notice.dto.NoticeType" %>
<%--
	공지 등록·수정 (성환작성) - /admin/notice/write, /admin/notice/edit?id= (AdminNoticeController)
	컨트롤러가 넘기는 값 : notice (수정이거나 입력 오류로 돌아왔을 때), error
	※ edit.jsp 와 내용이 같다 (고칠 때 두 파일 다 고치기)
--%>
<% request.setAttribute("pageTitle", "공지사항 관리"); %>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	NoticeDTO notice = (NoticeDTO) request.getAttribute("notice");   // 새 글이면 null
	String error = (String) request.getAttribute("error");

	// 공지 번호가 있으면 수정, 없으면 새 글
	boolean isEdit = notice != null && notice.getNoticeId() > 0;

	// 입력칸에 미리 채울 값
	String title = (notice == null || notice.getTitle() == null) ? "" : notice.getTitle();
	String content = (notice == null || notice.getContent() == null) ? "" : notice.getContent();
	NoticeType selectedType = (notice == null) ? null : notice.getNoticeType();
	boolean pin = notice != null && notice.getPinYn() != null && notice.getPinYn().isYes();
	boolean banner = notice != null && notice.getBannerYn() != null && notice.getBannerYn().isYes();

	String adminMenu = "notice";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">
<link rel="stylesheet" href="<%= ctx %>/css/board.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title"><%= isEdit ? "공지 수정" : "공지 등록" %></h1>
			<p class="my-desc">상단 고정을 켜면 공지 목록 맨 위에 📌로 보여요.</p>

<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<form class="panel" action="<%= ctx %>/admin/notice/<%= isEdit ? "edit" : "write" %>" method="post">
<%	if (isEdit) { %>
				<input type="hidden" name="noticeId" value="<%= notice.getNoticeId() %>">
<%	} %>

				<div class="form-field">
					<label for="noticeType">구분 <span class="req">*</span></label>
					<select id="noticeType" name="noticeType" required>
						<option value="">선택하세요</option>
<%	for (NoticeType t : NoticeType.values()) { %>
						<option value="<%= t.name() %>"<%= t == selectedType ? " selected" : "" %>><%= t.getLabel() %></option>
<%	} %>
					</select>
				</div>

				<div class="form-field">
					<label for="title">제목 <span class="req">*</span></label>
					<input type="text" id="title" name="title" maxlength="200" required value="<%= h(title) %>">
				</div>

				<div class="form-field">
					<label for="content">내용 <span class="req">*</span></label>
					<textarea id="content" name="content" rows="12" maxlength="4000" required><%= h(content) %></textarea>
				</div>

				<fieldset class="form-field">
					<legend>노출 설정</legend>
					<div class="check-list">
						<label><input type="checkbox" name="pinYn" value="Y"<%= pin ? " checked" : "" %>> 상단 고정</label>
						<label><input type="checkbox" name="bannerYn" value="Y"<%= banner ? " checked" : "" %>> 메인 배너</label>
					</div>
				</fieldset>

				<div class="form-actions">
					<a class="btn" href="<%= ctx %>/admin/notice/list">취소</a>
					<button type="submit" class="btn btn-primary"><%= isEdit ? "수정" : "등록" %></button>
				</div>
			</form>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
