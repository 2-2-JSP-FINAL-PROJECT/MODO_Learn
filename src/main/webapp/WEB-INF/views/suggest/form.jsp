<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.category.dto.CategoryDTO, com.modo.suggestion.dto.SuggestionDTO,
		com.modo.common.enums.Difficulty, com.modo.common.enums.YnType" %>
<%--
	강의 추천 쓰기 · 고치기 (현호작성) - /suggest, /suggest/write, /suggest/edit?sugId= (SuggestionController)
	컨트롤러가 넘기는 값
		categoryList : List<CategoryDTO>   분류 선택 목록
		suggestion   : SuggestionDTO       고칠 때 · 저장 실패했을 때 입력값 (sugId 가 0 이면 새로 쓰기)
		error        : 실패 메시지
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<CategoryDTO> categoryList = (List<CategoryDTO>) request.getAttribute("categoryList");
	if (categoryList == null) categoryList = Collections.emptyList();

	SuggestionDTO sug = (SuggestionDTO) request.getAttribute("suggestion");
	if (sug == null) sug = new SuggestionDTO();
	boolean editMode = sug.getSugId() > 0;
	String error = (String) request.getAttribute("error");
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner auth-wrap">
	<div class="auth-card wide">
		<h1 class="auth-title"><%= editMode ? "강의 추천 고치기" : "좋은 강의를 추천해 주세요" %></h1>
		<p class="auth-desc">운영자가 확인하고 승인하면 모두의 강의실에 강의로 올라가요. 결과는 <a class="link-btn" href="<%= ctx %>/suggest/list">내 강의 추천</a>에서 볼 수 있어요.</p>

<% if (error != null) { %>
		<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

		<form action="<%= ctx %>/suggest/<%= editMode ? "edit" : "write" %>" method="post">
<% if (editMode) { %>
			<input type="hidden" name="sugId" value="<%= sug.getSugId() %>">
<% } %>
			<div class="form-field">
				<label for="sg-title">강의명 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
				<input id="sg-title" type="text" name="title" value="<%= h(sug.getTitle()) %>" required maxlength="200">
			</div>

			<div class="form-field">
				<label for="sg-url">강의 링크 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
				<input id="sg-url" type="url" name="sugUrl" value="<%= h(sug.getSugUrl()) %>" required maxlength="500"
					placeholder="https://" aria-describedby="sg-url-help">
				<p id="sg-url-help" class="form-help">유튜브·EBS·K-MOOC 등 무료로 볼 수 있는 강의 주소</p>
			</div>

			<div class="form-field">
				<label for="sg-cat">분류 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
				<select id="sg-cat" name="catId" required>
					<option value="">학교급 · 학년 · 과목 선택</option>
<% for (CategoryDTO c : categoryList) { %>
					<option value="<%= c.getCatId() %>"<%= c.getCatId() == sug.getCatId() ? " selected" : "" %>><%= h(c.getFullName()) %></option>
<% } %>
				</select>
			</div>

			<fieldset class="form-field">
				<legend>난이도</legend>
				<div class="radio-chips">
<% for (Difficulty d : Difficulty.values()) {
	boolean checked = sug.getDifficulty() == null ? d == Difficulty.BASIC : d == sug.getDifficulty(); %>
					<label><input type="radio" name="difficulty" value="<%= d.name() %>"<%= checked ? " checked" : "" %>> <%= d.getLabel() %></label>
<% } %>
				</div>
			</fieldset>

			<div class="form-field">
				<label for="sg-tags">태그</label>
				<input id="sg-tags" type="text" name="tags" value="<%= h(sug.getTags()) %>" maxlength="100"
					placeholder="#개념 #내신" aria-describedby="sg-tags-help">
				<p id="sg-tags-help" class="form-help">#, 쉼표, 띄어쓰기로 나눠서 10개까지 (태그 하나는 20자 이내)</p>
			</div>

			<div class="form-field">
				<label for="sg-reason">추천 이유 <span class="req" aria-hidden="true">*</span><span class="sr-only">(필수)</span></label>
				<textarea id="sg-reason" name="reason" required maxlength="500" placeholder="어떤 점이 좋았는지 알려 주세요. (500자 이내)"><%= h(sug.getReason()) %></textarea>
			</div>

			<div class="form-field">
				<span class="form-label">이 강의에 있는 것</span>
				<div class="check-list">
					<label><input type="checkbox" name="captionYn" value="Y"<%= sug.getCaptionYn() == YnType.Y ? " checked" : "" %>> 자막</label>
					<label><input type="checkbox" name="signYn" value="Y"<%= sug.getSignYn() == YnType.Y ? " checked" : "" %>> 수어</label>
					<label><input type="checkbox" name="audioDescYn" value="Y"<%= sug.getAudioDescYn() == YnType.Y ? " checked" : "" %>> 음성해설</label>
				</div>
				<p class="form-help">체크한 항목은 운영자가 직접 확인한 뒤 뱃지로 보여 드려요.</p>
			</div>

			<div class="form-actions">
				<a class="btn" href="<%= ctx %>/suggest/list">내 추천 목록</a>
				<button type="submit" class="btn btn-primary"><%= editMode ? "고치기" : "추천하기" %></button>
			</div>
		</form>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
