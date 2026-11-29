package com.modo.access.service;

import java.sql.Connection;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.List;

import com.modo.access.dao.LectureAccessDAO;
import com.modo.access.dto.AccessLang;
import com.modo.access.dto.AccessSummaryDTO;
import com.modo.access.dto.AccessType;
import com.modo.access.dto.CaptionKind;
import com.modo.access.dto.LectureAccessDTO;
import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.common.util.DBUtil;
import com.modo.lecture.dao.LectureDAO;

// 현호작성
// R = ALL (확인된 것만), CUD·확인 = 관리자
public class LectureAccessService {

	public static final int PAGE_SIZE = 12;          // 한 페이지 강의 수

	private final LectureAccessDAO accessDAO = new LectureAccessDAO();
	private final LectureDAO lectureDAO = new LectureDAO();


	// 자막·수어 강의 List (type = null 이면 전체)
	public List<AccessSummaryDTO> getAccessLectures(AccessType type, int page) {

		try (Connection conn = DBUtil.getConnection()) {
			return accessDAO.findAccessLectures(conn, type, offset(page), PAGE_SIZE);

		} catch (SQLException e) {
			throw new ModoException("자막·수어 강의 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 자막·수어 강의 Count
	public int getAccessCount(AccessType type) {

		try (Connection conn = DBUtil.getConnection()) {
			return accessDAO.countAccessLectures(conn, type);

		} catch (SQLException e) {
			throw new ModoException("자막·수어 강의 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 강의 1개 뱃지 (강의 상세)
	public AccessSummaryDTO getSummary(int lecId) {

		try (Connection conn = DBUtil.getConnection()) {
			return accessDAO.findSummary(conn, lecId);

		} catch (SQLException e) {
			throw new ModoException("강의 접근성 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 강의 Access List (강의 상세, 관리자가 확인한 것만)
	public List<LectureAccessDTO> getByLecture(int lecId) {

		try (Connection conn = DBUtil.getConnection()) {
			return accessDAO.findByLecture(conn, lecId, true);

		} catch (SQLException e) {
			throw new ModoException("강의 접근성 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 강의 Access List (관리자, 확인 전 것도)
	public List<LectureAccessDTO> getAdminByLecture(int lecId) {

		try (Connection conn = DBUtil.getConnection()) {
			return accessDAO.findByLecture(conn, lecId, false);

		} catch (SQLException e) {
			throw new ModoException("강의 접근성 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 관리자 확인 대기 List
	public List<LectureAccessDTO> getWaitList(int page) {

		try (Connection conn = DBUtil.getConnection()) {
			return accessDAO.findWaitList(conn, offset(page), PAGE_SIZE);

		} catch (SQLException e) {
			throw new ModoException("확인 대기 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 관리자 확인 대기 Count
	public int getWaitCount() {

		try (Connection conn = DBUtil.getConnection()) {
			return accessDAO.countWait(conn);

		} catch (SQLException e) {
			throw new ModoException("확인 대기 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Access Create (관리자가 직접 확인하고 등록 -> 바로 확인(Y))
	public void add(LectureAccessDTO dto, String adminId) {
		validate(dto);
		dto.setVerifyYn(YnType.Y);
		dto.setVerifyUser(adminId);

		try (Connection conn = DBUtil.getConnection()) {

			if (lectureDAO.findById(conn, dto.getLecId()) == null) {
				throw new ModoException("존재하지 않는 강의입니다.");
			}

			LectureAccessDTO same = accessDAO.findByKey(conn, dto.getLecId(), dto.getAccType(), dto.getLangCode());

			// 같은 정보가 없으면 새로 등록
			if (same == null) {
				accessDAO.insert(conn, dto);
				return;
			}

			// 이미 등록된 정보
			if (same.getDelYn() == YnType.N) {
				throw new ModoException("이미 등록된 정보입니다. (" + same.getDisplayName() + ")");
			}

			// 삭제된 같은 Access가 있으면 새 값으로 되살리기
			dto.setAccId(same.getAccId());
			accessDAO.restore(conn, dto);

		} catch (SQLIntegrityConstraintViolationException e) {
			throw new ModoException("이미 등록된 정보입니다.");
		} catch (SQLException e) {
			throw new ModoException("강의 접근성 등록 중 오류가 발생했습니다.", e);
		}
	}


	// 관리자 확인 / 확인 취소
	public void changeVerify(int accId, YnType verifyYn, String adminId) {

		if (verifyYn == null) {
			throw new ModoException("확인 여부를 선택해주세요.");
		}

		try (Connection conn = DBUtil.getConnection()) {

			if (accessDAO.updateVerify(conn, accId, verifyYn, adminId) == 0) {
				throw new ModoException("존재하지 않는 정보입니다.");
			}

		} catch (SQLException e) {
			throw new ModoException("강의 접근성 확인 처리 중 오류가 발생했습니다.", e);
		}
	}


	// Access 소프트삭제 -> 강의 번호 반환 (관리자 화면 되돌아가기용)
	public int remove(int accId) {

		try (Connection conn = DBUtil.getConnection()) {

			LectureAccessDTO access = accessDAO.findById(conn, accId);
			if (access == null) {
				throw new ModoException("이미 삭제되었거나 존재하지 않는 정보입니다.");
			}

			accessDAO.delete(conn, accId);
			return access.getLecId();

		} catch (SQLException e) {
			throw new ModoException("강의 접근성 삭제 중 오류가 발생했습니다.", e);
		}
	}


	// 다른 Service의 트랜잭션 안에서 추천 체크값 저장 
	// 회원이 체크한 값이라 확인 전 N으로 넣고, 관리자가 실제로 보고 확인해야 뱃지가 보임
	// 커밋·롤백은 conn을 넘긴 쪽에서
	public void saveFromSuggestion(Connection conn, int lecId,
			YnType captionYn, YnType signYn, YnType audioDescYn) throws SQLException {

		// 추천에는 언어·종류가 없어서 기본값 : 자막 = 한국어 자동 생성, 음성해설 = 한국어
		if (captionYn == YnType.Y) {
			accessDAO.insert(conn, newWait(lecId, AccessType.CAPTION, AccessLang.KO, CaptionKind.AUTO));
		}
		if (signYn == YnType.Y) {
			accessDAO.insert(conn, newWait(lecId, AccessType.SIGN, AccessLang.KSL, null));
		}
		if (audioDescYn == YnType.Y) {
			accessDAO.insert(conn, newWait(lecId, AccessType.AUDIO_DESC, AccessLang.KO, null));
		}
	}


	// 총 페이지 수 (강의가 없어도 1페이지)
	public static int getTotalPage(int count) {
		return Math.max(1, (count + PAGE_SIZE - 1) / PAGE_SIZE);
	}


	// Validation 
	private void validate(LectureAccessDTO dto) {

		if (dto.getLecId() <= 0) {
			throw new ModoException("강의를 선택해주세요.");
		}
		if (dto.getAccType() == null) {
			throw new ModoException("종류(자막·수어·음성해설)를 선택해주세요.");
		}

		// 수어는 언어 = 한국수어, 자막 종류 없음
		if (dto.getAccType() == AccessType.SIGN) {
			dto.setLangCode(AccessLang.KSL);
			dto.setCaptionKind(null);
			return;
		}

		if (dto.getLangCode() == null) {
			throw new ModoException("언어를 선택해주세요.");
		}
		if (dto.getLangCode() == AccessLang.KSL) {
			throw new ModoException("한국수어는 수어에서만 선택할 수 있습니다.");
		}

		// 자막은 종류 필수, 음성해설은 종류 없음
		if (dto.getAccType() == AccessType.CAPTION) {
			if (dto.getCaptionKind() == null) {
				throw new ModoException("자막 종류(사람이 단 자막·자동 생성)를 선택해주세요.");
			}
		} else {
			dto.setCaptionKind(null);
		}
	}

	// 확인 전(N) 접근성 정보 만들기
	private LectureAccessDTO newWait(int lecId, AccessType type, AccessLang lang, CaptionKind kind) {
		LectureAccessDTO dto = new LectureAccessDTO();
		dto.setLecId(lecId);
		dto.setAccType(type);
		dto.setLangCode(lang);
		dto.setCaptionKind(kind);
		dto.setVerifyYn(YnType.N);
		return dto;
	}

	// 페이지 -> 건너뛸 개수 (1페이지 = 0)
	private int offset(int page) {
		return (Math.max(page, 1) - 1) * PAGE_SIZE;
	}
}
