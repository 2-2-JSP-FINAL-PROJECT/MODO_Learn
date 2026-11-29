<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.lecture.dto.LectureDTO, com.modo.common.enums.YnType,
		com.modo.access.dto.LectureAccessDTO, com.modo.access.dto.AccessType, com.modo.access.dto.AccessLang, com.modo.access.dto.CaptionKind" %>
<%--
	관리자 강의별 자막·수어·음성해설 (현호작성) - /admin/access/lecture?lecId= (AdminAccessController)
	컨트롤러가 넘기는 값 : lecture (LectureDTO), accessList (확인 전 포함 전체), access (등록 실패했을 때 입력값), error
	처리 결과는 ?done= (add / verify / delete)
	규칙 : 수어는 언어 = 한국수어, 자막은 종류(사람·자동) 필수, 관리자가 등록하면 바로 확인 처리
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	LectureDTO lec = (LectureDTO) request.getAttribute("lecture");
	@SuppressWarnings("unchecked")
	List<LectureAccessDTO> accessList = (List<LectureAccessDTO>) request.getAttribute("accessList");
	if (accessList == null) accessList = Collections.emptyList();

	LectureAccessDTO input = (LectureAccessDTO) request.getAttribute("access");
	String error = (String) request.getAttribute("error");
	String done = request.getParameter("done");
	String doneMsg = "add".equals(done) ? "등록했어요. 관리자가 등록한 정보는 바로 뱃지로 보여요."
			: "verify".equals(done) ? "확인 상태를 바꿨어요." : "delete".equals(done) ? "삭제했어요." : null;

	AccessType pickType = input == null ? AccessType.CAPTION : input.getAccType();
	AccessLang pickLang = input == null ? AccessLang.KO : input.getLangCode();
	CaptionKind pickKind = input == null ? CaptionKind.HUMAN : input.getCaptionKind();

	String adminMenu = "access";
	String accUrl = ctx + "/admin/access";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/admin/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">강의 자막·수어</h1>
<% if (lec != null) { %>
			<p class="my-desc"><a class="link-btn" href="<%= ctx %>/lecture/detail?lecId=<%= lec.getLecId() %>"><%= h(lec.getTitle()) %></a> · <%= h(lec.getCategoryName()) %> · <%= lec.getSourceType().getLabel() %></p>
<% } %>

<% if (doneMsg != null) { %>
			<p class="flash flash-ok" role="status"><%= doneMsg %></p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

<% if (lec != null) { %>
			<div class="panel">
				<h2>등록된 정보</h2>
<%	if (accessList.isEmpty()) { %>
				<p class="form-help">아직 등록된 자막·수어·음성해설이 없어요.</p>
<%	} else { %>
				<div class="table-wrap">
					<table class="data-table">
						<caption class="sr-only">이 강의의 자막·수어·음성해설</caption>
						<thead>
							<tr><th scope="col">정보</th><th scope="col">상태</th><th scope="col">확인한 날</th><th scope="col">관리</th></tr>
						</thead>
						<tbody>
<%		for (LectureAccessDTO a : accessList) {
			boolean ok = a.getVerifyYn() == YnType.Y; %>
							<tr>
								<th scope="row"><span class="badge badge-acc"><%= a.getAccType().getLabel() %></span> <%= h(a.getDisplayName()) %></th>
								<td><span class="badge<%= ok ? " badge-own" : " badge-hot" %>"><%= ok ? "확인 (뱃지 보임)" : "확인 전" %></span></td>
								<td class="num"><%= a.getVerifyDate() == null ? "-" : a.getVerifyDate().toLocalDate() %></td>
								<td>
									<div class="row-actions">
										<form action="<%= accUrl %>/verify" method="post">
											<input type="hidden" name="accId" value="<%= a.getAccId() %>">
											<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
											<input type="hidden" name="verifyYn" value="<%= ok ? "N" : "Y" %>">
											<button type="submit" class="link-btn"><%= ok ? "확인 취소" : "확인" %><span class="sr-only"> : <%= h(a.getDisplayName()) %></span></button>
										</form>
										<form action="<%= accUrl %>/delete" method="post" onsubmit="return confirm('삭제할까요?');">
											<input type="hidden" name="accId" value="<%= a.getAccId() %>">
											<button type="submit" class="link-btn danger">삭제<span class="sr-only"> : <%= h(a.getDisplayName()) %></span></button>
										</form>
									</div>
								</td>
							</tr>
<%		} %>
						</tbody>
					</table>
				</div>
<%	} %>
			</div>

			<form class="panel" action="<%= accUrl %>/write" method="post">
				<h2>새로 등록 (영상을 직접 확인한 것만)</h2>
				<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">

				<fieldset class="form-field">
					<legend>종류</legend>
					<div class="radio-chips">
<%	for (AccessType t : AccessType.values()) { %>
						<label><input type="radio" name="accType" value="<%= t.name() %>"<%= t == pickType ? " checked" : "" %>> <%= t.getLabel() %></label>
<%	} %>
					</div>
				</fieldset>

				<div class="form-row">
					<div class="form-field">
						<label for="ac-lang">언어</label>
						<select id="ac-lang" name="langCode" aria-describedby="ac-lang-help">
<%	for (AccessLang l : AccessLang.values()) {
		if (l == AccessLang.KSL) continue; %>
							<option value="<%= l.getCode() %>"<%= l == pickLang ? " selected" : "" %>><%= l.getLabel() %></option>
<%	} %>
						</select>
						<p id="ac-lang-help" class="form-help">수어는 언어와 상관없이 한국수어로 저장돼요.</p>
					</div>
					<div class="form-field">
						<label for="ac-kind">자막 종류 (자막일 때만)</label>
						<select id="ac-kind" name="captionKind">
<%	for (CaptionKind k : CaptionKind.values()) { %>
							<option value="<%= k.name() %>"<%= k == pickKind ? " selected" : "" %>><%= k.getLabel() %></option>
<%	} %>
						</select>
					</div>
				</div>

				<div class="form-actions">
					<a class="btn" href="<%= ctx %>/admin/lecture/list">강의 목록</a>
					<button type="submit" class="btn btn-primary">등록하기</button>
				</div>
			</form>
<% } %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
