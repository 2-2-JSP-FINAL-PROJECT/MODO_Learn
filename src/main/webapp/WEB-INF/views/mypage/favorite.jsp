<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.favorite.dto.FavoriteDTO, com.modo.favorite.dto.FavoriteFolderDTO, com.modo.lecture.dto.LectureDTO" %>
<%--
	찜한 강의 (현호작성) - /mypage/favorite/list?folderId= (FavoriteController)
	화면 구성은 GooDee 관심상품 그룹 관리 방식 : 왼쪽 = 고른 폴더의 강의 카드, 오른쪽 = 폴더 목록(⋮ 메뉴)
		폴더 이동 : [폴더 이동] -> 카드에 체크칸이 나옴 -> [선택한 강의 이동] -> 옮길 폴더 고르기 창
		전체 삭제 · 폴더 추가 · 이름 바꾸기 · 폴더 삭제는 모두 확인 창에서 한다 (js/favorite.js)
	컨트롤러가 넘기는 값
		folderList   : List<FavoriteFolderDTO>  내 폴더 (기본 폴더 먼저, 폴더별 강의 수 포함)
		folder       : FavoriteFolderDTO        지금 보고 있는 폴더
		favoriteList : List<FavoriteDTO>        이 폴더의 찜 (안의 lecture 가 강의 정보)
		error : 실패 메시지    folderName : 만들다 실패한 폴더 이름
	처리 결과는 ?done= (remove / move / folder / rename / delete / clear)
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<FavoriteFolderDTO> folderList = (List<FavoriteFolderDTO>) request.getAttribute("folderList");
	@SuppressWarnings("unchecked")
	List<FavoriteDTO> favoriteList = (List<FavoriteDTO>) request.getAttribute("favoriteList");
	if (folderList == null) folderList = Collections.emptyList();
	if (favoriteList == null) favoriteList = Collections.emptyList();

	FavoriteFolderDTO folder = (FavoriteFolderDTO) request.getAttribute("folder");
	String error = (String) request.getAttribute("error");
	String newFolderName = (String) request.getAttribute("folderName");

	String done = request.getParameter("done");
	String doneMsg = null;
	if ("remove".equals(done)) doneMsg = "찜을 해제했어요.";
	else if ("move".equals(done)) doneMsg = "선택한 강의를 옮겼어요.";
	else if ("folder".equals(done)) doneMsg = "새 폴더를 만들었어요.";
	else if ("rename".equals(done)) doneMsg = "폴더 이름을 바꿨어요.";
	else if ("delete".equals(done)) doneMsg = "폴더를 삭제했어요. 안에 있던 찜도 함께 해제됐어요.";
	else if ("clear".equals(done)) doneMsg = "폴더를 비웠어요.";

	String myMenu = "favorite";
	String favUrl = ctx + "/mypage/favorite";
	int nowFolderId = folder == null ? 0 : folder.getFolderId();
%>
<link rel="stylesheet" href="<%= ctx %>/css/main.css">
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/mypage/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">찜한 강의</h1>
			<p class="my-desc">폴더별로 강의를 나눠 두고 다시 보고 싶을 때 바로 찾아보세요.</p>

<% if (doneMsg != null) { %>
			<p class="flash flash-ok" role="status"><%= doneMsg %></p>
<% } %>
<% if (error != null) { %>
			<p class="flash flash-error" role="alert"><%= h(error) %></p>
<% } %>

			<div class="fav-layout">

				<%-- ===================== 고른 폴더의 강의 ===================== --%>
				<section class="fav-panel" id="fav-panel" aria-labelledby="fav-folder-title">
					<header class="fav-panel-head">
						<div>
							<h2 class="fav-panel-title" id="fav-folder-title"><%= folder == null ? "폴더" : h(folder.getFolderName()) %></h2>
							<p class="fav-panel-meta">총 <strong><%= favoriteList.size() %></strong>개</p>
						</div>

						<%-- 평소 버튼 --%>
						<div class="fav-actions" id="fav-actions-normal">
							<button type="button" class="btn btn-sm" id="fav-select-start"<%= favoriteList.isEmpty() || folderList.size() < 2 ? " disabled" : "" %>>폴더 이동</button>
							<button type="button" class="btn btn-sm btn-danger" data-modal-open="fav-clear-modal"<%= favoriteList.isEmpty() ? " disabled" : "" %>>전체 삭제</button>
						</div>
						<%-- 폴더 이동 (선택 모드) 버튼 --%>
						<div class="fav-actions" id="fav-actions-select" hidden>
							<p class="fav-select-count" role="status">선택 <strong id="fav-select-count">0</strong>개</p>
							<button type="button" class="btn btn-sm" id="fav-select-cancel">선택 취소</button>
							<button type="button" class="btn btn-sm btn-primary" id="fav-move-open" data-modal-open="fav-move-modal" disabled>선택한 강의 이동</button>
						</div>
					</header>
<% if (!favoriteList.isEmpty() && folderList.size() < 2) { %>
					<p class="form-help">다른 폴더로 옮기려면 오른쪽에서 폴더를 하나 더 만들어 주세요.</p>
<% } %>

<% if (favoriteList.isEmpty()) { %>
					<div class="empty-box fav-empty">
						<span class="empty-icon" aria-hidden="true">
							<svg viewBox="0 0 24 24" width="34" height="34"><path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10z" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
						</span>
						<p class="empty-title">이 폴더에 찜한 강의가 없어요</p>
						<p class="empty-desc">다른 폴더를 고르거나, 강의 화면에서 ♡ 찜하기를 눌러 담아 보세요.</p>
						<a class="btn btn-sm" href="<%= ctx %>/lecture/list">강의 둘러보기</a>
					</div>
<% } else { %>
					<ul class="fav-grid">
<%	for (FavoriteDTO fv : favoriteList) {
		LectureDTO lec = fv.getLecture(); %>
						<li class="fav-card lec-card lv-<%= lec.getSchoolLevel() == null ? "ALL" : lec.getSchoolLevel().name() %>">
							<a class="fav-card-link" href="<%= ctx %>/lecture/detail?lecId=<%= lec.getLecId() %>">
								<div class="lec-thumb<%= lec.getThumbnailUrl() != null ? " has-img" : "" %>">
<%		if (lec.getThumbnailUrl() != null) { %>
									<img src="<%= lec.getThumbnailUrl() %>" alt="" loading="lazy">
<%		} %>
									<span class="lec-subject"><%= h(lec.getSubjectName() == null ? "전체 과목" : lec.getSubjectName()) %></span>
									<strong class="lec-thumb-title" aria-hidden="true"><%= h(lec.getTitle()) %></strong>
									<span class="lec-ico ico-<%= lec.getSubjectIcon() %>" aria-hidden="true"></span>
								</div>
								<div class="lec-body">
									<p class="lec-kicker"><%= h(lec.getCategoryName()) %></p>
									<p class="lec-title"><%= h(lec.getTitle()) %></p>
									<p class="lec-meta"><span><%= lec.getSourceType().getLabel() %></span><span>찜한 날 <%= fv.getRegDate() == null ? "" : fv.getRegDate().toLocalDate() %></span></p>
								</div>
							</a>

							<%-- ♥ 누르면 찜 해제 --%>
							<form class="fav-heart-form" action="<%= favUrl %>/remove" method="post">
								<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
								<input type="hidden" name="folderId" value="<%= nowFolderId %>">
								<button type="submit" class="fav-heart" aria-label="찜 해제 : <%= h(lec.getTitle()) %>"><span aria-hidden="true">♥</span></button>
							</form>

							<%-- 폴더 이동할 때만 보이는 체크칸 (이동 창의 폼으로 보냄) --%>
							<label class="fav-check" hidden>
								<input type="checkbox" name="lecId" value="<%= lec.getLecId() %>" form="fav-move-form">
								<span>선택<span class="sr-only"> : <%= h(lec.getTitle()) %></span></span>
							</label>
						</li>
<%	} %>
					</ul>
<% } %>
				</section>

				<%-- ===================== 폴더 목록 ===================== --%>
				<aside class="folder-panel" aria-labelledby="folder-panel-title">
					<div class="folder-panel-head">
						<h2 id="folder-panel-title">폴더</h2>
						<button type="button" class="link-btn" data-modal-open="fav-create-modal">+ 폴더 추가</button>
					</div>
					<ul class="folder-rows">
<% for (FavoriteFolderDTO f : folderList) {
	boolean now = f.getFolderId() == nowFolderId; %>
						<li class="folder-row">
							<a class="folder-item" href="<%= favUrl %>/list?folderId=<%= f.getFolderId() %>"<%= now ? " aria-current=\"page\"" : "" %>>
								<span class="folder-name"><%= h(f.getFolderName()) %><%= f.isDefaultFolder() ? "<span class=\"sr-only\"> (기본 폴더)</span>" : "" %></span>
								<span class="folder-count"><%= f.getLectureCount() %><span class="sr-only">개</span></span>
							</a>
<%	if (!f.isDefaultFolder()) { %>
							<button type="button" class="folder-more js-folder-menu" aria-expanded="false" aria-controls="folder-menu-<%= f.getFolderId() %>"
								aria-label="<%= h(f.getFolderName()) %> 폴더 메뉴"><span aria-hidden="true">⋮</span></button>
							<div class="folder-menu" id="folder-menu-<%= f.getFolderId() %>" hidden>
								<button type="button" data-modal-open="fav-rename-modal" data-folder-id="<%= f.getFolderId() %>" data-folder-name="<%= h(f.getFolderName()) %>">이름 바꾸기</button>
								<button type="button" class="danger" data-modal-open="fav-delete-modal" data-folder-id="<%= f.getFolderId() %>" data-folder-name="<%= h(f.getFolderName()) %>">폴더 삭제</button>
							</div>
<%	} %>
						</li>
<% } %>
					</ul>
					<p class="form-help">기본 폴더는 이름을 바꾸거나 삭제할 수 없어요.</p>
				</aside>
			</div>
		</div>
	</div>
</div>

<%-- ===================== 확인 창들 ===================== --%>

<%-- 선택한 강의 이동 --%>
<div class="modal" id="fav-move-modal" hidden>
	<button type="button" class="modal-backdrop" data-modal-close tabindex="-1" aria-label="창 닫기"></button>
	<section class="modal-dialog" role="dialog" aria-modal="true" aria-labelledby="fav-move-title">
		<form id="fav-move-form" action="<%= favUrl %>/move" method="post">
			<input type="hidden" name="folderId" value="<%= nowFolderId %>">
			<header class="modal-head">
				<h2 class="modal-title" id="fav-move-title">폴더 이동</h2>
				<button type="button" class="modal-close" data-modal-close aria-label="창 닫기"><span aria-hidden="true">×</span></button>
			</header>
			<div class="modal-body">
				<p class="modal-desc">선택한 강의 <strong id="fav-move-count">0</strong>개를 옮길 폴더를 골라 주세요.</p>
				<fieldset class="folder-pick" style="border: 0; padding: 0; margin: 12px 0 0;">
					<legend class="sr-only">옮길 폴더</legend>
<% for (FavoriteFolderDTO f : folderList) {
	if (f.getFolderId() == nowFolderId) continue; %>
					<label><span><input type="radio" name="targetFolderId" value="<%= f.getFolderId() %>"> <%= h(f.getFolderName()) %></span><span class="count"><%= f.getLectureCount() %>개</span></label>
<% } %>
				</fieldset>
			</div>
			<footer class="modal-foot">
				<button type="button" class="btn btn-sm" data-modal-close>취소</button>
				<button type="submit" class="btn btn-sm btn-primary" disabled>이동</button>
			</footer>
		</form>
	</section>
</div>

<%-- 전체 삭제 (폴더 비우기) --%>
<div class="modal" id="fav-clear-modal" hidden>
	<button type="button" class="modal-backdrop" data-modal-close tabindex="-1" aria-label="창 닫기"></button>
	<section class="modal-dialog" role="dialog" aria-modal="true" aria-labelledby="fav-clear-title">
		<header class="modal-head">
			<h2 class="modal-title" id="fav-clear-title">전체 삭제</h2>
			<button type="button" class="modal-close" data-modal-close aria-label="창 닫기"><span aria-hidden="true">×</span></button>
		</header>
		<div class="modal-body">
			<p class="modal-desc">'<%= folder == null ? "" : h(folder.getFolderName()) %>' 폴더의 찜 <%= favoriteList.size() %>개를 모두 해제할까요? 폴더는 남아 있어요.</p>
		</div>
		<footer class="modal-foot">
			<button type="button" class="btn btn-sm" data-modal-close>취소</button>
			<form action="<%= favUrl %>/folder/clear" method="post">
				<input type="hidden" name="folderId" value="<%= nowFolderId %>">
				<button type="submit" class="btn btn-sm btn-danger">전체 삭제</button>
			</form>
		</footer>
	</section>
</div>

<%-- 폴더 추가 --%>
<div class="modal<%= newFolderName == null ? "" : " is-open" %>" id="fav-create-modal"<%= newFolderName == null ? " hidden" : "" %>>
	<button type="button" class="modal-backdrop" data-modal-close tabindex="-1" aria-label="창 닫기"></button>
	<section class="modal-dialog" role="dialog" aria-modal="true" aria-labelledby="fav-create-title">
		<form action="<%= favUrl %>/folder/write" method="post">
			<header class="modal-head">
				<h2 class="modal-title" id="fav-create-title">새 폴더 만들기</h2>
				<button type="button" class="modal-close" data-modal-close aria-label="창 닫기"><span aria-hidden="true">×</span></button>
			</header>
			<div class="modal-body">
				<label for="fav-create-name" class="modal-desc">폴더 이름 (30자 이내)</label>
				<input id="fav-create-name" class="modal-input" type="text" name="folderName" value="<%= h(newFolderName) %>" maxlength="30" required autofocus>
<% if (newFolderName != null && error != null) { %>
				<p class="modal-error" role="alert"><%= h(error) %></p>
<% } %>
			</div>
			<footer class="modal-foot">
				<button type="button" class="btn btn-sm" data-modal-close>취소</button>
				<button type="submit" class="btn btn-sm btn-primary">만들기</button>
			</footer>
		</form>
	</section>
</div>

<%-- 폴더 이름 바꾸기 (연 버튼의 폴더 번호·이름이 채워짐) --%>
<div class="modal" id="fav-rename-modal" hidden>
	<button type="button" class="modal-backdrop" data-modal-close tabindex="-1" aria-label="창 닫기"></button>
	<section class="modal-dialog" role="dialog" aria-modal="true" aria-labelledby="fav-rename-title">
		<form action="<%= favUrl %>/folder/edit" method="post">
			<input type="hidden" name="folderId" data-fill="folder-id">
			<header class="modal-head">
				<h2 class="modal-title" id="fav-rename-title">폴더 이름 바꾸기</h2>
				<button type="button" class="modal-close" data-modal-close aria-label="창 닫기"><span aria-hidden="true">×</span></button>
			</header>
			<div class="modal-body">
				<label for="fav-rename-name" class="modal-desc">새 이름 (30자 이내)</label>
				<input id="fav-rename-name" class="modal-input" type="text" name="folderName" data-fill="folder-name" maxlength="30" required autofocus>
			</div>
			<footer class="modal-foot">
				<button type="button" class="btn btn-sm" data-modal-close>취소</button>
				<button type="submit" class="btn btn-sm btn-primary">바꾸기</button>
			</footer>
		</form>
	</section>
</div>

<%-- 폴더 삭제 --%>
<div class="modal" id="fav-delete-modal" hidden>
	<button type="button" class="modal-backdrop" data-modal-close tabindex="-1" aria-label="창 닫기"></button>
	<section class="modal-dialog" role="dialog" aria-modal="true" aria-labelledby="fav-delete-title">
		<header class="modal-head">
			<h2 class="modal-title" id="fav-delete-title">폴더 삭제</h2>
			<button type="button" class="modal-close" data-modal-close aria-label="창 닫기"><span aria-hidden="true">×</span></button>
		</header>
		<div class="modal-body">
			<p class="modal-desc">'<strong data-fill="folder-name"></strong>' 폴더를 삭제할까요? 안에 있는 찜도 함께 해제돼요.</p>
		</div>
		<footer class="modal-foot">
			<button type="button" class="btn btn-sm" data-modal-close>취소</button>
			<form action="<%= favUrl %>/folder/delete" method="post">
				<input type="hidden" name="folderId" data-fill="folder-id">
				<button type="submit" class="btn btn-sm btn-danger">삭제</button>
			</form>
		</footer>
	</section>
</div>

<script src="<%= ctx %>/js/favorite.js" defer></script>
<%@ include file="/WEB-INF/views/common/footer.jspf" %>
