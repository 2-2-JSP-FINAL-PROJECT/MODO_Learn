<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
	import="java.util.List, java.util.Collections, com.modo.review.dto.ReviewDTO" %>
<%--
	내 리뷰 (현호작성) - /mypage/review/list?page= (ReviewController)
	컨트롤러가 넘기는 값 : reviewList (List<ReviewDTO>, lectureTitle 포함), count, page, totalPage
	리뷰 수정은 강의 상세 화면에서 한다 (여기서는 보기 · 삭제)
	세션에 잠깐 담긴 값 : reviewError (삭제 실패) -> 보여 주고 바로 지운다
--%>
<%@ include file="/WEB-INF/views/common/header.jspf" %>
<%
	@SuppressWarnings("unchecked")
	List<ReviewDTO> reviewList = (List<ReviewDTO>) request.getAttribute("reviewList");
	if (reviewList == null) reviewList = Collections.emptyList();

	Integer count = (Integer) request.getAttribute("count");
	Integer nowPage = (Integer) request.getAttribute("page");
	Integer totalPage = (Integer) request.getAttribute("totalPage");
	if (count == null) count = reviewList.size();
	if (nowPage == null) nowPage = 1;
	if (totalPage == null) totalPage = 1;

	String reviewError = (String) session.getAttribute("reviewError");
	session.removeAttribute("reviewError");
	session.removeAttribute("reviewContent");

	String myMenu = "review";
%>
<link rel="stylesheet" href="<%= ctx %>/css/lecture.css">
<link rel="stylesheet" href="<%= ctx %>/css/page.css">

<div class="inner">
	<div class="my-layout">
<%@ include file="/WEB-INF/views/mypage/nav.jspf" %>

		<div class="my-content">
			<h1 class="my-title">내 리뷰</h1>
			<p class="my-desc">내가 남긴 리뷰 <strong><%= count %></strong>개 · 수정은 강의 화면에서 할 수 있어요.</p>

<% if (reviewError != null) { %>
			<p class="flash flash-error" role="alert"><%= h(reviewError) %></p>
<% } %>

<% if (reviewList.isEmpty()) { %>
			<div class="empty-box" style="margin-top: 20px;">
				<p class="empty-title">아직 남긴 리뷰가 없어요</p>
				<p class="empty-desc">강의를 보고 별점과 리뷰를 남겨 주세요. 다른 친구들에게 큰 도움이 돼요.</p>
				<a class="btn btn-sm" href="<%= ctx %>/lecture/list">강의 둘러보기</a>
			</div>
<% } else { %>
<%	// 좋아요 엄지 아이콘 (강의 상세 리뷰와 같은 모양)
	String thumb = "<svg class=\"rv-thumb\" viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" aria-hidden=\"true\"><path d=\"M7 10v12\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\"/><path class=\"rv-thumb-hand\" d=\"M15 5.88 14 10h5.83a2 2 0 0 1 1.92 2.56l-2.33 8A2 2 0 0 1 17.5 22H4a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h2.76a2 2 0 0 0 1.79-1.11L12 2a3.13 3.13 0 0 1 3 3.88Z\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linejoin=\"round\"/></svg>"; %>
			<ul class="rv-list">
<%	for (ReviewDTO rv : reviewList) { %>
				<li class="rv-item">
					<div class="rv-item-head">
						<strong><a href="<%= ctx %>/lecture/detail?lecId=<%= rv.getLecId() %>#review"><%= h(rv.getLectureTitle()) %></a></strong>
						<span class="stars" aria-hidden="true"><%= rv.getStars() %></span><span class="sr-only">별점 <%= rv.getRating() %>점</span>
						<span><%= rv.getRegDate() == null ? "" : rv.getRegDate().toLocalDate() %></span>
						<span class="rv-like-count" title="좋아요"><%= thumb %><span class="sr-only">좋아요</span> <%= rv.getLikeCount() %></span>
					</div>
					<p class="rv-content"><%= h(rv.getContent()).replace("\n", "<br>") %></p>
					<div class="rv-item-foot">
						<a class="link-btn" href="<%= ctx %>/lecture/detail?lecId=<%= rv.getLecId() %>#review">수정하러 가기<span class="sr-only"> : <%= h(rv.getLectureTitle()) %></span></a>
						<form action="<%= ctx %>/mypage/review/delete" method="post" onsubmit="return confirm('리뷰를 삭제할까요?');">
							<input type="hidden" name="reviewId" value="<%= rv.getReviewId() %>">
							<button type="submit" class="link-btn danger">삭제<span class="sr-only"> : <%= h(rv.getLectureTitle()) %> 리뷰</span></button>
						</form>
					</div>
				</li>
<%	} %>
			</ul>
<% } %>

<%
	int pgNow = nowPage;
	int pgTotal = totalPage;
	String pgUrl = ctx + "/mypage/review/list?page=";
%>
<%@ include file="/WEB-INF/views/common/paging.jspf" %>
		</div>
	</div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jspf" %>
