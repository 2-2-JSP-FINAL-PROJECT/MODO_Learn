package com.modo.suggestion.service;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.List;

import com.modo.category.dao.CategoryDAO;
import com.modo.common.enums.Difficulty;
import com.modo.common.enums.SourceType;
import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.common.util.DBUtil;
import com.modo.common.util.YoutubeUtil;
import com.modo.lecture.dao.LectureDAO;
import com.modo.lecture.dto.LectureDTO;
import com.modo.suggestion.dao.SuggestionDAO;
import com.modo.suggestion.dto.SuggestionDTO;
import com.modo.suggestion.dto.SuggestionStatus;
import com.modo.tag.service.TagService;
import com.modo.access.service.LectureAccessService;

// 현호작성
// 추천 작성·수정·삭제 = 회원 본인 (검토 대기일 때만), 승인·반려 = 관리자
public class SuggestionService {

	public static final int PAGE_SIZE = 10;          // 한 페이지 추천 수

	private final SuggestionDAO suggestionDAO = new SuggestionDAO();
	private final CategoryDAO categoryDAO = new CategoryDAO();
	private final LectureDAO lectureDAO = new LectureDAO();
	private final TagService tagService = new TagService();
	private final LectureAccessService accessService = new LectureAccessService();


	// 내 Suggestion List
	public List<SuggestionDTO> getMyList(String memberId, int page) {

		try (Connection conn = DBUtil.getConnection()) {
			return suggestionDAO.findByMember(conn, memberId, offset(page), PAGE_SIZE);

		} catch (SQLException e) {
			throw new ModoException("추천 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 내 Suggestion Count
	public int getMyCount(String memberId) {

		try (Connection conn = DBUtil.getConnection()) {
			return suggestionDAO.countByMember(conn, memberId);

		} catch (SQLException e) {
			throw new ModoException("추천 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 관리자 Suggestion List (status = null 이면 전체)
	public List<SuggestionDTO> getAdminList(SuggestionStatus status, int page) {

		try (Connection conn = DBUtil.getConnection()) {
			return suggestionDAO.findAdminList(conn, status, offset(page), PAGE_SIZE);

		} catch (SQLException e) {
			throw new ModoException("추천 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 관리자 Suggestion Count
	public int getAdminCount(SuggestionStatus status) {

		try (Connection conn = DBUtil.getConnection()) {
			return suggestionDAO.countAdmin(conn, status);

		} catch (SQLException e) {
			throw new ModoException("추천 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// SugId로 조회 (관리자 상세)
	public SuggestionDTO getById(int sugId) {

		try (Connection conn = DBUtil.getConnection()) {
			SuggestionDTO dto = suggestionDAO.findById(conn, sugId);

			if (dto == null) {
				throw new ModoException("존재하지 않는 추천입니다.");
			}
			return dto;

		} catch (SQLException e) {
			throw new ModoException("추천 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 내 추천 1개 조회 (수정 화면)
	public SuggestionDTO getMine(int sugId, String memberId) {

		try (Connection conn = DBUtil.getConnection()) {
			return checkOwnWaiting(conn, sugId, memberId);

		} catch (SQLException e) {
			throw new ModoException("추천 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Suggestion Create -> 새 추천 번호 반환
	public int write(SuggestionDTO dto) {
		prepare(dto);

		try (Connection conn = DBUtil.getConnection()) {

			checkCategory(conn, dto.getCatId());
			checkUrl(conn, dto.getSugUrl(), 0);
			return suggestionDAO.insert(conn, dto);

		} catch (SQLException e) {
			throw new ModoException("추천 등록 중 오류가 발생했습니다.", e);
		}
	}


	// Suggestion Update (본인 + 검토 대기만)
	public void modify(SuggestionDTO dto) {
		prepare(dto);

		try (Connection conn = DBUtil.getConnection()) {

			checkOwnWaiting(conn, dto.getSugId(), dto.getMemberId());
			checkCategory(conn, dto.getCatId());
			checkUrl(conn, dto.getSugUrl(), dto.getSugId());

			suggestionDAO.update(conn, dto);

		} catch (SQLException e) {
			throw new ModoException("추천 수정 중 오류가 발생했습니다.", e);
		}
	}


	// Suggestion 소프트삭제 (본인 + 검토 대기만)
	public void remove(int sugId, String memberId) {

		try (Connection conn = DBUtil.getConnection()) {

			checkOwnWaiting(conn, sugId, memberId);
			suggestionDAO.delete(conn, sugId);

		} catch (SQLException e) {
			throw new ModoException("추천 삭제 중 오류가 발생했습니다.", e);
		}
	}


	// Suggestion 승인 (관리자) -> 새 강의 번호 반환
	// 강의 등록 + 태그 연결 + 접근성 정보 + 추천 상태 변경을 한 번에 (하나라도 실패하면 전부 취소)
	// sourceType = null 이면 링크 주소로 출처 판단
	public int approve(int sugId, SourceType sourceType) {

		try (Connection conn = DBUtil.getConnection()) {
			conn.setAutoCommit(false);

			try {
				SuggestionDTO sug = checkWaiting(conn, sugId);

				checkCategory(conn, sug.getCatId());
				if (lectureDAO.existsUrl(conn, sug.getSugUrl(), 0)) {
					throw new ModoException("이미 같은 링크의 강의가 있습니다. 반려해주세요.");
				}

				// 추천 -> 강의
				LectureDTO lecture = new LectureDTO();
				lecture.setCatId(sug.getCatId());
				lecture.setTitle(sug.getTitle());
				lecture.setLecUrl(sug.getSugUrl());
				lecture.setIntro(sug.getReason());               // 추천 사유를 강의 소개로
				lecture.setDifficulty(sug.getDifficulty());
				lecture.setOwnYn(YnType.N);                      // 추천은 외부 강의
				lecture.setRegUser(sug.getMemberId());           // 등록한 회원 = 추천한 회원
				lecture.setSourceType(sourceType == null ? findSource(sug.getSugUrl()) : sourceType);

				if (lecture.getSourceType() == SourceType.OWN) {
					throw new ModoException("추천 강의는 자체제작으로 등록할 수 없습니다.");
				}
				lecture.setVideoId(findVideoId(lecture.getSourceType(), sug.getSugUrl()));

				int lecId = lectureDAO.insert(conn, lecture);

				// 태그 연결 (없는 태그는 새로 만들고, 삭제된 태그는 되살리기)
				// TagService.saveLectureTags에 같은 conn 넘겨서 한 트랜잭션으로
				if (sug.getTags() != null) {
					tagService.saveLectureTags(conn, lecId, Arrays.asList(sug.getTags().split(",")));
				}

				// 자막·수어·음성해설 체크값 -> lecture_access (확인 전 N, 관리자가 확인해야 뱃지 표시)
				accessService.saveFromSuggestion(conn, lecId,
						sug.getCaptionYn(), sug.getSignYn(), sug.getAudioDescYn());

				// 그 사이 다른 관리자가 먼저 처리했으면 0건 -> 전부 취소
				if (suggestionDAO.approve(conn, sugId, lecId) == 0) {
					throw new ModoException("이미 처리된 추천입니다.");
				}
				conn.commit();
				return lecId;

			} catch (SQLException | RuntimeException e) {
				DBUtil.rollback(conn);
				throw e;
			}

		} catch (SQLException e) {
			throw new ModoException("추천 승인 중 오류가 발생했습니다.", e);
		}
	}


	// Suggestion 반려 (관리자, 반려 사유 필수)
	public void reject(int sugId, String rejectReason) {

		if (rejectReason == null || rejectReason.isBlank() || rejectReason.length() > 300) {
			throw new ModoException("반려 사유를 입력해주세요. (300자 이내)");
		}

		try (Connection conn = DBUtil.getConnection()) {

			checkWaiting(conn, sugId);
			suggestionDAO.reject(conn, sugId, rejectReason.trim());

		} catch (SQLException e) {
			throw new ModoException("추천 반려 중 오류가 발생했습니다.", e);
		}
	}


	// 총 페이지 수 (추천이 없어도 1페이지)
	public static int getTotalPage(int count) {
		return Math.max(1, (count + PAGE_SIZE - 1) / PAGE_SIZE);
	}


	// 작성·수정 값 확인 + 기본값 채우기 (DB check, 컬럼 길이와 같은 규칙)
	private void prepare(SuggestionDTO dto) {
		String title  = dto.getTitle();
		String url    = dto.getSugUrl();
		String reason = dto.getReason();

		if (dto.getCatId() <= 0) {
			throw new ModoException("분류를 선택해주세요.");
		}
		if (title == null || title.isBlank() || title.length() > 200) {
			throw new ModoException("강의명을 입력해주세요. (200자 이내)");
		}
		if (url == null || url.length() > 500 || !url.matches("https?://.+")) {
			throw new ModoException("강의 링크를 http:// 또는 https:// 로 시작하게 입력해주세요. (500자 이내)");
		}
		if (reason == null || reason.isBlank() || reason.length() > 500) {
			throw new ModoException("추천 사유를 입력해주세요. (500자 이내)");
		}

		// 난이도 선택 X -> default 기초
		if (dto.getDifficulty() == null) dto.setDifficulty(Difficulty.BASIC);

		// 체크 안 하면 N
		if (dto.getCaptionYn() == null) dto.setCaptionYn(YnType.N);
		if (dto.getSignYn() == null) dto.setSignYn(YnType.N);
		if (dto.getAudioDescYn() == null) dto.setAudioDescYn(YnType.N);

		// 태그 "#개념 #내신" -> "개념,내신"
		dto.setTags(cleanTags(dto.getTags()));
	}

	// 태그 글자 정리 (DB 컬럼 100자)
	// 나누기·20자·10개 규칙은 TagService.parseTags 사용
	private String cleanTags(String tagText) {
		List<String> names = tagService.parseTags(tagText);
		if (names.isEmpty()) return null;

		String tags = String.join(",", names);
		if (tags.length() > 100) {
			throw new ModoException("태그가 너무 깁니다. (전체 100자 이내)");
		}
		return tags;
	}

	// 추천할 수 있는 링크인지 (이미 강의로 있거나, 같은 링크가 검토 대기 중이면 X)
	private void checkUrl(Connection conn, String url, int exceptSugId) throws SQLException {
		if (lectureDAO.existsUrl(conn, url, 0)) {
			throw new ModoException("이미 사이트에 등록된 강의입니다.");
		}
		if (suggestionDAO.existsWaitUrl(conn, url, exceptSugId)) {
			throw new ModoException("같은 링크의 추천이 이미 검토 중입니다.");
		}
	}

	// 분류가 있는지 확인 (삭제된 분류 X)
	private void checkCategory(Connection conn, int catId) throws SQLException {
		if (categoryDAO.findById(conn, catId) == null) {
			throw new ModoException("존재하지 않는 분류입니다.");
		}
	}

	// 검토 대기 중인 추천인지 확인
	private SuggestionDTO checkWaiting(Connection conn, int sugId) throws SQLException {
		SuggestionDTO sug = suggestionDAO.findById(conn, sugId);

		if (sug == null) {
			throw new ModoException("존재하지 않는 추천입니다.");
		}
		if (!sug.isWaiting()) {
			throw new ModoException("이미 처리된 추천입니다. (" + sug.getSugStatus().getLabel() + ")");
		}
		return sug;
	}

	// 본인 추천 + 검토 대기인지 확인
	private SuggestionDTO checkOwnWaiting(Connection conn, int sugId, String memberId) throws SQLException {
		SuggestionDTO sug = suggestionDAO.findById(conn, sugId);

		if (sug == null || !sug.getMemberId().equals(memberId)) {
			throw new ModoException("존재하지 않는 추천입니다.");
		}
		if (!sug.isWaiting()) {
			throw new ModoException("검토가 끝난 추천은 수정·삭제할 수 없습니다.");
		}
		return sug;
	}

	// 링크 주소로 출처 판단
	private SourceType findSource(String url) {
		String u = url.toLowerCase();

		if (u.contains("youtube.com") || u.contains("youtu.be")) return SourceType.YOUTUBE;
		if (u.contains("ebs.co.kr") || u.contains("ebsi.co.kr")) return SourceType.EBS;
		if (u.contains("kmooc.kr")) return SourceType.KMOOC;
		return SourceType.ETC;
	}

	// 유튜브 강의면 영상 ID (없으면 X)
	private String findVideoId(SourceType sourceType, String url) {
		if (sourceType != SourceType.YOUTUBE) return null;

		String videoId = YoutubeUtil.findVideoId(url);
		if (videoId == null) {
			throw new ModoException("유튜브 영상 링크가 올바르지 않습니다. 출처를 다시 선택해주세요.");
		}
		return videoId;
	}

	// 페이지 -> 건너뛸 개수 (1페이지 = 0)
	private int offset(int page) {
		return (Math.max(page, 1) - 1) * PAGE_SIZE;
	}
}
