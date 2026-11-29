<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="com.modo.suggestion.dto.SuggestionDTO, com.modo.suggestion.dto.SuggestionStatus,
		com.modo.common.enums.SourceType, com.modo.common.enums.YnType" %>
<%--
	관리자 강의 추천 검토 (현호작성) - /admin/suggest/detail?sugId= (AdminSuggestionController)
	컨트롤러가 넘기는 값 : suggestion (SuggestionDTO), rejectReason (반려 실패했을 때 입력값), error
	승인 : POST /admin/suggest/approve (sugId, sourceType - 비우면 링크로 판단)
	반려 : POST /admin/suggest/reject (sugId, rejectReason - 필수)
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	SuggestionDTO s = (SuggestionDTO) request.getAttribute("suggestion");
	String rejectReason = (String) request.getAttribute("rejectReason");
	String error = (String) request.getAttribute("error");

	String adminMenu = "suggest";
	String sugUrl = ctx + "/admin/suggest";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">강의 추천 검토</h1>
			<p class="my-desc"><a class="link-btn" href="<%= sugUrl %>/list">추천 목록으로</a></p>

<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (s != null) { %>
			<div class="panel">
				<h2><%= h(s.getTitle()) %> <span class="badge<%= s.getSugStatus() == SuggestionStatus.APPROVED ? " badge-own" : s.getSugStatus() == SuggestionStatus.REJECTED ? " badge-hot" : " badge-new" %>"><%= s.getSugStatus().getLabel() %></span></h2>
				<div class="table-wrap">
					<table class="data-table">
						<caption class="sr-only">추천 내용</caption>
						<tbody>
							<tr><th scope="row">강의 링크</th><td><a class="link-btn" href="<%= h(s.getSugUrl()) %>" target="_blank" rel="noopener noreferrer"><%= h(s.getSugUrl()) %><span class="sr-only"> (새 창 열림)</span></a></td></tr>
							<tr><th scope="row">분류</th><td><%= h(s.getCategoryName()) %></td></tr>
							<tr><th scope="row">난이도</th><td><%= s.getDifficulty().getLabel() %></td></tr>
							<tr><th scope="row">태그</th><td><%= s.getTags() == null ? "-" : h("#" + s.getTags().replace(",", " #")) %></td></tr>
							<tr><th scope="row">추천 이유</th><td><%= h(s.getReason()).replace("\n", "<br>") %></td></tr>
							<tr><th scope="row">있다고 체크한 것</th><td>
								<%= s.getCaptionYn() == YnType.Y ? "<span class=\"badge badge-acc\">자막</span> " : "" %>
								<%= s.getSignYn() == YnType.Y ? "<span class=\"badge badge-acc\">수어</span> " : "" %>
								<%= s.getAudioDescYn() == YnType.Y ? "<span class=\"badge badge-acc\">음성해설</span>" : "" %>
								<%= s.getCaptionYn() != YnType.Y && s.getSignYn() != YnType.Y && s.getAudioDescYn() != YnType.Y ? "-" : "" %>
							</td></tr>
							<tr><th scope="row">추천한 회원</th><td><%= h(s.getWriterName()) %> (<%= h(s.getMemberId()) %>)</td></tr>
							<tr><th scope="row">추천일</th><td><%= s.getRegDate() == null ? "" : s.getRegDate().toLocalDate() %></td></tr>
<%	if (!s.isWaiting()) { %>
							<tr><th scope="row">처리일</th><td><%= s.getProcDate() == null ? "" : s.getProcDate().toLocalDate() %></td></tr>
<%	} %>
<%	if (s.getRejectReason() != null) { %>
							<tr><th scope="row">반려 사유</th><td><%= h(s.getRejectReason()) %></td></tr>
<%	} %>
<%	if (s.getLecId() != null) { %>
							<tr><th scope="row">등록된 강의</th><td><a class="link-btn" href="<%= ctx %>/lecture/detail?lecId=<%= s.getLecId() %>">강의 보기</a></td></tr>
<%	} %>
						</tbody>
					</table>
				</div>
			</div>

<%	if (s.isWaiting()) { %>
			<%-- 승인 --%>
			<form class="panel" action="<%= sugUrl %>/approve" method="post">
				<h2>승인하고 강의로 등록</h2>
				<input type="hidden" name="sugId" value="<%= s.getSugId() %>">
				<div class="form-field">
					<label for="ap-source">출처</label>
					<select id="ap-source" name="sourceType" aria-describedby="ap-source-help">
						<option value="">링크 주소로 자동 판단</option>
<%		for (SourceType st : SourceType.values()) {
			if (st == SourceType.OWN) continue; %>
						<option value="<%= st.name() %>"><%= st.getLabel() %></option>
<%		} %>
					</select>
					<p id="ap-source-help" class="form-help">youtube → 유튜브, ebs·ebsi → EBS, kmooc → K-MOOC, 그 밖은 기타 · 체크된 자막·수어는 "확인 전"으로 들어가요.</p>
				</div>
				<div class="form-actions">
					<button type="submit" class="btn btn-primary">승인하기</button>
				</div>
			</form>

			<%-- 반려 --%>
			<form class="panel" action="<%= sugUrl %>/reject" method="post">
				<h2>반려</h2>
				<input type="hidden" name="sugId" value="<%= s.getSugId() %>">
				<div class="form-field">
					<label for="rj-reason">반려 사유 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
					<textarea id="rj-reason" name="rejectReason" maxlength="300" required placeholder="회원이 볼 수 있는 사유를 적어 주세요. (300자 이내)"><%= h(rejectReason) %></textarea>
				</div>
				<div class="form-actions">
					<button type="submit" class="btn">반려하기</button>
				</div>
			</form>
<%	} %>
<% } %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
