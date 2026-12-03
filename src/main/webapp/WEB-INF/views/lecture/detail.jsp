<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections,
		com.modo.lecture.dto.LectureDTO, com.modo.common.enums.YnType, com.modo.common.enums.SourceType,
		com.modo.tag.dto.TagDTO, com.modo.access.dto.AccessSummaryDTO, com.modo.access.dto.LectureAccessDTO,
		com.modo.review.dto.ReviewDTO, com.modo.favorite.dto.FavoriteFolderDTO" %>
<%--
	강의 상세 (현호작성) - /lecture/detail?lecId=
	컨트롤러가 넘기는 값 (lecture 말고는 없으면 빈 화면으로 그린다)
		lecture         : LectureDTO               (필수)
		tagList         : List<TagDTO>             태그
		accessSummary   : AccessSummaryDTO         자막·수어·음성해설 뱃지
		accessList      : List<LectureAccessDTO>   자막 언어 등 상세 (관리자가 확인한 것만)
		reviewList      : List<ReviewDTO>          reviewCount, reviewPage, reviewTotalPage : Integer   reviewSort : latest / like
		myReview        : ReviewDTO                로그인 회원이 이 강의에 쓴 리뷰 (없으면 작성 폼)
		favorite        : Boolean                  찜했는지      folderList : List<FavoriteFolderDTO>  찜 폴더 고르기
	세션에 잠깐 담긴 값 : reviewError, reviewContent (리뷰 저장 실패) -> 보여 주고 바로 지운다
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%!
	// 줄바꿈을 살려서 출력 (h() 로 먼저 바꾼 뒤 \n -> <br>)
	private String lines(String value) {
		return h(value).replace("\r\n", "\n").replace("\n", "<br>");
	}

	// 별 5개 중 몇 개 (스크린리더는 "별점 4점" 으로 읽는다)
	private String stars(int rating) {
		return "<span class=\"stars\" aria-hidden=\"true\">" + "★".repeat(rating) + "☆".repeat(5 - rating)
				+ "</span><span class=\"sr-only\">별점 " + rating + "점</span>";
	}
%>
<%
	LectureDTO lec = (LectureDTO) request.getAttribute("lecture");

	@SuppressWarnings("unchecked") List<TagDTO> tagList = (List<TagDTO>) request.getAttribute("tagList");
	@SuppressWarnings("unchecked") List<LectureAccessDTO> accessList = (List<LectureAccessDTO>) request.getAttribute("accessList");
	@SuppressWarnings("unchecked") List<ReviewDTO> reviewList = (List<ReviewDTO>) request.getAttribute("reviewList");
	@SuppressWarnings("unchecked") List<FavoriteFolderDTO> folderList = (List<FavoriteFolderDTO>) request.getAttribute("folderList");
	if (tagList == null) tagList = Collections.emptyList();
	if (accessList == null) accessList = Collections.emptyList();
	if (reviewList == null) reviewList = Collections.emptyList();
	if (folderList == null) folderList = Collections.emptyList();

	AccessSummaryDTO acc = (AccessSummaryDTO) request.getAttribute("accessSummary");
	ReviewDTO myReview = (ReviewDTO) request.getAttribute("myReview");
	boolean favorite = Boolean.TRUE.equals(request.getAttribute("favorite"));

	Integer reviewCount = (Integer) request.getAttribute("reviewCount");
	Integer reviewPage = (Integer) request.getAttribute("reviewPage");
	Integer reviewTotalPage = (Integer) request.getAttribute("reviewTotalPage");
	String reviewSort = (String) request.getAttribute("reviewSort");
	if (reviewCount == null) reviewCount = lec.getReviewCount();
	if (reviewPage == null) reviewPage = 1;
	if (reviewTotalPage == null) reviewTotalPage = 1;
	if (!"like".equals(reviewSort)) reviewSort = "latest";

	// 리뷰 저장 실패 메시지 (한 번 보여 주고 지움)
	String reviewError = (String) session.getAttribute("reviewError");
	String reviewContent = (String) session.getAttribute("reviewContent");
	session.removeAttribute("reviewError");
	session.removeAttribute("reviewContent");

	// 찜 처리 결과 (/mypage/favorite/toggle · add 가 ?fav=on / off / error 로 돌려보냄, 실패 메시지는 세션에 잠깐)
	String fav = request.getParameter("fav");
	String favError = (String) session.getAttribute("favError");
	session.removeAttribute("favError");

	String detailUrl = ctx + "/lecture/detail?lecId=" + lec.getLecId();
	boolean youtube = lec.getSourceType() == SourceType.YOUTUBE && lec.getVideoId() != null;

	// 접근성 설정에서 "자막 자동 켜기" 를 켠 회원 + 자막 있는 강의면 유튜브 자막을 켠 채로 재생
	String embedQs = "?rel=0";
	if (a11y != null && a11y.getCaptionAutoYn() == YnType.Y && acc != null && acc.getCaptionYn() == YnType.Y) {
		embedQs += "&amp;cc_load_policy=1&amp;cc_lang_pref=" + a11y.getCaptionLang().getCode();
	}
%>
<link rel="stylesheet" href="<%= ctx %>/css/main.css">
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">

<%-- data-recent-* : 오른쪽 바로가기 "최근 본 강의"에 이 강의를 저장 (js/common.js 6번) --%>
<div class="inner" data-recent-id="<%= lec.getLecId() %>" data-recent-title="<%= h(lec.getTitle()) %>">

	<%-- 위치 (홈 > 학교급 > 학년 > 과목) --%>
	<nav aria-label="현재 위치">
		<ol class="breadcrumb">
			<li><a href="<%= ctx %>/main">홈</a></li>
<% if (lec.getSchoolLevel() != null) { %>
			<li><a href="<%= ctx %>/lecture/list?level=<%= lec.getSchoolLevel().name() %>"><%= lec.getSchoolLevel().getLabel() %></a></li>
<%	if (lec.getGrade() != null) { %>
			<li><a href="<%= ctx %>/lecture/list?level=<%= lec.getSchoolLevel().name() %>&amp;grade=<%= lec.getGrade() %>"><%= lec.getGrade() %>학년</a></li>
<%	} %>
<% } else { %>
			<li><a href="<%= ctx %>/lecture/list?level=COMMON">공통 강의</a></li>
<% } %>
<% if (lec.getSubjectName() != null) { %>
			<li><a href="<%= ctx %>/lecture/list?subject=<%= enc(lec.getSubjectName()) %>"><%= h(lec.getSubjectName()) %></a></li>
<% } %>
		</ol>
	</nav>

	<div class="lec-detail">

		<%-- ===================== 왼쪽 : 강의 ===================== --%>
		<div class="ld-main">
			<h1 class="ld-title"><%= h(lec.getTitle()) %></h1>

			<div class="ld-badges">
				<span class="badge"><%= h(lec.getCategoryName()) %></span>
				<span class="badge"><%= lec.getSourceType().getLabel() %></span>
				<span class="badge">난이도 <%= lec.getDifficulty().getLabel() %></span>
<% if (lec.getOwnYn() == YnType.Y) { %>				<span class="badge badge-own">자체제작</span><% } %>
<% if (lec.getHotYn() == YnType.Y) { %>				<span class="badge badge-hot">인기</span><% } %>
<% if (lec.getNewYn() == YnType.Y) { %>				<span class="badge badge-new">NEW</span><% } %>
<% if (acc != null && acc.getCaptionYn() == YnType.Y) { %>				<span class="badge badge-acc">자막</span><% } %>
<% if (acc != null && acc.getHumanCaptionYn() == YnType.Y) { %>				<span class="badge badge-human">사람이 단 자막</span><% } %>
<% if (acc != null && acc.getSignYn() == YnType.Y) { %>				<span class="badge badge-acc">수어</span><% } %>
<% if (acc != null && acc.getAudioDescYn() == YnType.Y) { %>				<span class="badge badge-acc">음성해설</span><% } %>
			</div>

			<p class="ld-meta">
<% if (lec.getTeacher() != null) { %>
				<span>강사 <strong><%= h(lec.getTeacher()) %></strong></span>
<% } %>
				<span>조회 <strong><%= String.format("%,d", lec.getViewCount()) %></strong></span>
				<span>별점 <strong><%= lec.getReviewCount() > 0 ? String.valueOf(lec.getAvgRating()) : "-" %></strong> (리뷰 <%= lec.getReviewCount() %>개)</span>
				<span>등록일 <%= lec.getRegDate() == null ? "" : lec.getRegDate().toLocalDate() %></span>
			</p>

			<%-- 영상 : 유튜브는 사이트 안에서 재생 (자동 재생 X), 나머지는 원본 사이트로 --%>
			<div class="ld-player">
<% if (youtube) { %>
				<iframe src="https://www.youtube-nocookie.com/embed/<%= h(lec.getVideoId()) %><%= embedQs %>"
					title="<%= h(lec.getTitle()) %> 강의 영상" loading="lazy"
					allow="accelerometer; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe>
<% } else { %>
				<div class="ld-outlink">
					<p><%= lec.getSourceType().getLabel() %> 사이트에서 보는 강의예요.</p>
					<a class="btn btn-primary btn-lg" href="<%= h(lec.getLecUrl()) %>" target="_blank" rel="noopener noreferrer">
						강의 보러 가기<span class="sr-only"> (<%= lec.getSourceType().getLabel() %>, 새 창 열림)</span>
					</a>
				</div>
<% } %>
			</div>

			<%-- 강의 소개 --%>
<% if (lec.getIntro() != null) { %>
			<section class="ld-section" aria-labelledby="ld-intro-title">
				<h2 id="ld-intro-title">강의 소개</h2>
				<p class="ld-intro"><%= lines(lec.getIntro()) %></p>
			</section>
<% } %>

			<%-- 태그 (누르면 그 태그로 검색) --%>
<% if (!tagList.isEmpty()) { %>
			<section class="ld-section" aria-labelledby="ld-tag-title">
				<h2 id="ld-tag-title">태그</h2>
				<ul class="ld-tags">
<%	for (TagDTO tag : tagList) { %>
					<li><a href="<%= ctx %>/lecture/list?scope=tag&amp;q=<%= enc(tag.getTagName()) %>">#<%= h(tag.getTagName()) %><span class="sr-only"> 태그로 검색</span></a></li>
<%	} %>
				</ul>
			</section>
<% } %>

			<%-- 자막·수어·음성해설 (관리자가 확인한 것만) --%>
<% if (!accessList.isEmpty()) { %>
			<section class="ld-section" aria-labelledby="ld-acc-title">
				<h2 id="ld-acc-title">자막 · 수어 · 음성해설</h2>
				<ul class="ld-access">
<%	for (LectureAccessDTO a : accessList) { %>
					<li><span class="badge badge-acc"><%= a.getAccType().getLabel() %></span> <%= h(a.getDisplayName()) %></li>
<%	} %>
				</ul>
			</section>
<% } %>

			<%-- ===================== 리뷰 ===================== --%>
			<section id="review" class="ld-section" aria-labelledby="ld-review-title" tabindex="-1">
				<div class="rv-head">
					<h2 id="ld-review-title">리뷰 <%= reviewCount %>개</h2>
					<ul class="sort-links" aria-label="리뷰 정렬">
						<li><a href="<%= detailUrl %>&amp;rsort=latest#review"<%= "latest".equals(reviewSort) ? " aria-current=\"true\"" : "" %>>최신순</a></li>
						<li><a href="<%= detailUrl %>&amp;rsort=like#review"<%= "like".equals(reviewSort) ? " aria-current=\"true\"" : "" %>>좋아요순</a></li>
					</ul>
				</div>

<% if (reviewError != null) { %>
				<p class="flash flash-error" role="alert"><%= h(reviewError) %></p>
<% } %>

<% if (loginUser == null) { %>
				<p class="rv-login"><a href="<%= ctx %>/member/login">로그인</a>하면 리뷰를 남길 수 있어요.</p>
<% } else {
	// 내 리뷰가 있으면 수정 폼, 없으면 작성 폼
	boolean editMode = myReview != null;
	int checked = editMode ? myReview.getRating() : 0;
	String formContent = reviewContent != null ? reviewContent : (editMode ? myReview.getContent() : "");
%>
				<form class="rv-form" action="<%= ctx %>/mypage/review/<%= editMode ? "edit" : "write" %>" method="post">
					<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
<%	if (editMode) { %>
					<input type="hidden" name="reviewId" value="<%= myReview.getReviewId() %>">
<%	} %>
					<fieldset>
						<legend><%= editMode ? "내 리뷰 수정" : "리뷰 쓰기" %> · 별점 (필수)</legend>
						<div class="rv-stars">
<%	for (int r = 5; r >= 1; r--) { %>
							<label><input type="radio" name="rating" value="<%= r %>"<%= r == checked ? " checked" : "" %> required> <span><span aria-hidden="true">★</span> <%= r %>점</span></label>
<%	} %>
						</div>
					</fieldset>
					<label class="sr-only" for="rv-content">리뷰 내용 (필수, 500자 이내)</label>
					<textarea id="rv-content" name="content" maxlength="500" required placeholder="강의가 어땠는지 알려 주세요. (500자 이내)"><%= h(formContent) %></textarea>
					<div class="rv-actions">
						<button type="submit" class="btn btn-primary btn-sm"><%= editMode ? "수정하기" : "등록하기" %></button>
					</div>
				</form>
<% } %>

<% if (reviewList.isEmpty()) { %>
				<p class="rv-login">아직 리뷰가 없어요. 첫 리뷰를 남겨 주세요!</p>
<% } else { %>
<%	// 좋아요 엄지 아이콘 (글자 대신 아이콘 + 개수, 스크린리더는 sr-only "좋아요" 를 읽음)
	String thumb = "<svg class=\"rv-thumb\" viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" aria-hidden=\"true\"><path d=\"M7 10v12\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\"/><path class=\"rv-thumb-hand\" d=\"M15 5.88 14 10h5.83a2 2 0 0 1 1.92 2.56l-2.33 8A2 2 0 0 1 17.5 22H4a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h2.76a2 2 0 0 0 1.79-1.11L12 2a3.13 3.13 0 0 1 3 3.88Z\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linejoin=\"round\"/></svg>"; %>
				<ul class="rv-list">
<%	for (ReviewDTO rv : reviewList) {
		boolean mine = loginUser != null && loginUser.getMemberId().equals(rv.getMemberId()); %>
					<li class="rv-item">
						<div class="rv-item-head">
							<strong><%= h(rv.getWriterName()) %><%= mine ? " (나)" : "" %></strong>
							<%= stars(rv.getRating()) %>
							<span><%= rv.getRegDate() == null ? "" : rv.getRegDate().toLocalDate() %></span>
						</div>
						<p class="rv-content"><%= lines(rv.getContent()) %></p>
						<div class="rv-item-foot">
<%		if (loginUser != null && !mine) { %>
							<form action="<%= ctx %>/mypage/review/like" method="post">
								<input type="hidden" name="reviewId" value="<%= rv.getReviewId() %>">
								<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
								<button type="submit" class="rv-like" aria-pressed="<%= rv.isLiked() %>" title="좋아요"><%= thumb %><span class="sr-only">좋아요</span> <%= rv.getLikeCount() %></button>
							</form>
<%		} else { %>
							<span class="rv-like" title="좋아요"><%= thumb %><span class="sr-only">좋아요</span> <%= rv.getLikeCount() %></span>
<%		} %>
<%		if (mine || (loginUser != null && loginUser.isAdmin())) { %>
							<form action="<%= ctx %>/mypage/review/delete" method="post" onsubmit="return confirm('리뷰를 삭제할까요?');">
								<input type="hidden" name="reviewId" value="<%= rv.getReviewId() %>">
								<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
								<button type="submit" class="rv-del">삭제</button>
							</form>
<%		} %>
						</div>
					</li>
<%	} %>
				</ul>
<% } %>
<%
	int pgNow = reviewPage;
	int pgTotal = reviewTotalPage;
	String pgUrl = detailUrl + "&amp;rsort=" + reviewSort + "&amp;rpage=";
%>
<%@ include file="/WEB-INF/views/common/paging.jspf" %>
			</section>
		</div>

		<%-- ===================== 오른쪽 : 찜 · 원본 링크 · 별점 ===================== --%>
		<aside class="ld-side" aria-label="강의 바로가기">
			<div class="ld-box">
				<h2>찜하기</h2>
<% if ("on".equals(fav)) { %>
				<p class="flash flash-ok" role="status">찜한 강의에 담았어요. <a class="link-btn" href="<%= ctx %>/mypage/favorite/list">찜한 강의 보기</a></p>
<% } else if ("off".equals(fav)) { %>
				<p class="flash flash-ok" role="status">찜을 해제했어요.</p>
<% } else if (favError != null) { %>
				<p class="flash flash-error" role="alert"><%= h(favError) %></p>
<% } %>
<% if (loginUser == null) { %>
				<p>로그인하면 강의를 폴더별로 모아 둘 수 있어요.</p>
				<a class="btn" href="<%= ctx %>/member/login">로그인하고 찜하기</a>
<% } else { %>
				<%-- ♡ : 찜 안 했으면 폴더 고르기 창이 열린다 (스크립트가 꺼져 있으면 기본 폴더에 바로 찜) / ♥ : 찜 해제 --%>
				<form class="js-fav-toggle" data-favorite="<%= favorite %>" action="<%= ctx %>/mypage/favorite/toggle" method="post">
					<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
					<button type="submit" class="btn btn-fav" aria-pressed="<%= favorite %>"<%= favorite ? "" : " aria-haspopup=\"dialog\"" %>>
						<span aria-hidden="true"><%= favorite ? "♥" : "♡" %></span> <%= favorite ? "찜 해제" : "찜하기" %>
					</button>
				</form>
				<p><%= favorite ? "마이페이지 찜한 강의에서 폴더를 옮길 수 있어요." : "누르면 담을 폴더를 고를 수 있어요." %></p>
<% } %>
			</div>

			<div class="ld-box">
				<h2>원본 강의</h2>
				<p><%= lec.getSourceType().getLabel() %>에 올라온 강의예요. 저작권은 제공 기관에 있어요.</p>
				<a class="btn" href="<%= h(lec.getLecUrl()) %>" target="_blank" rel="noopener noreferrer">
					원본 사이트에서 보기<span class="sr-only"> (새 창 열림)</span>
				</a>
			</div>

			<div class="ld-box">
				<h2>별점</h2>
<% if (lec.getReviewCount() > 0) { %>
				<p class="ld-rating"><strong><%= lec.getAvgRating() %></strong> <%= stars((int) Math.round(lec.getAvgRating())) %></p>
				<p>리뷰 <%= lec.getReviewCount() %>개의 평균이에요.</p>
<% } else { %>
				<p>아직 별점이 없어요.</p>
<% } %>
				<a class="btn btn-sm" href="#review">리뷰 보러 가기</a>
			</div>
			<%-- 강의 신고 (성환 추가) : 버튼을 누르면 신고 화면(/report/write)으로 이동, 로그인 확인은 Controller가 함 --%>
			<div class="ld-box">
				<h2>강의 신고</h2>
<% if ("ok".equals(request.getParameter("report"))) { %>   <%-- 신고 성공 후 돌아왔을 때 (?report=ok) --%>
				<p class="flash flash-ok" role="status">신고가 접수됐어요. 확인한 뒤 조치할게요.</p>
<% } %>
				<p>영상이 안 나오거나 링크가 깨졌나요?</p>
				<a class="btn" href="<%= ctx %>/report/write?lecId=<%= lec.getLecId() %>">
					<span aria-hidden="true">🚨</span> 신고하기
				</a>
			</div>
		</aside>
		
	</div>
</div>

<%-- ===================== 찜 폴더 고르기 창 (♡ 누르면 열림, GooDee 관심상품 그룹 선택 방식) ===================== --%>
<% if (loginUser != null && !favorite) { %>
<div class="modal" id="fav-modal" hidden>
	<button type="button" class="modal-backdrop" data-modal-close tabindex="-1" aria-label="창 닫기"></button>
	<section class="modal-dialog" role="dialog" aria-modal="true" aria-labelledby="fav-modal-title">
		<header class="modal-head">
			<h2 class="modal-title" id="fav-modal-title">어느 폴더에 담을까요?</h2>
			<button type="button" class="modal-close" data-modal-close aria-label="창 닫기"><span aria-hidden="true">×</span></button>
		</header>
		<div class="modal-body">
			<p class="modal-desc"><%= h(lec.getTitle()) %></p>

			<%-- 폴더를 누르면 바로 그 폴더에 찜 --%>
			<form action="<%= ctx %>/mypage/favorite/add" method="post">
				<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
				<div class="folder-pick">
<%	for (FavoriteFolderDTO f : folderList) { %>
					<button type="submit" name="folderId" value="<%= f.getFolderId() %>">
						<span><%= h(f.getFolderName()) %></span>
						<span class="count"><%= f.getLectureCount() %>개</span>
					</button>
<%	} %>
				</div>
			</form>

			<%-- 새 폴더를 만들고 그 폴더에 찜 --%>
			<button type="button" class="folder-new-toggle" aria-expanded="false" aria-controls="fav-new-form">
				<span aria-hidden="true">+</span> 새 폴더 만들어서 담기
			</button>
			<form class="folder-new-form" id="fav-new-form" action="<%= ctx %>/mypage/favorite/add" method="post" hidden>
				<input type="hidden" name="lecId" value="<%= lec.getLecId() %>">
				<label class="sr-only" for="fav-new-name">새 폴더 이름</label>
				<input id="fav-new-name" type="text" name="folderName" maxlength="30" required placeholder="새 폴더 이름">
				<button type="submit" class="btn btn-primary btn-sm">만들고 담기</button>
			</form>
		</div>
	</section>
</div>
<% } %>

<script src="<%= ctx %>/js/favorite.js" defer></script>
<%@ include file="/WEB-INF/views/common/footer.jspf" %>
