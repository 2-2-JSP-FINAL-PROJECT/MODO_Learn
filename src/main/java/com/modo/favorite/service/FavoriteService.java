package com.modo.favorite.service;

import java.sql.Connection;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.List;

import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.common.util.DBUtil;
import com.modo.favorite.dao.FavoriteDAO;
import com.modo.favorite.dto.FavoriteDTO;
import com.modo.favorite.dto.FavoriteFolderDTO;
import com.modo.lecture.dao.LectureDAO;
import com.modo.lecture.dto.LectureDTO;

// 현호작성
// 로그인 회원 본인 찜·폴더만 CRUD
public class FavoriteService {

	public static final String DEFAULT_FOLDER_NAME = "기본 폴더";
	public static final int MAX_FOLDERS = 20;           // 회원 1명이 만들 수 있는 폴더 수 (기본 폴더 포함)

	private final FavoriteDAO favoriteDAO = new FavoriteDAO();
	private final LectureDAO lectureDAO = new LectureDAO();


	// Folder List (기본 폴더 없으면 만들고 조회)
	public List<FavoriteFolderDTO> getFolders(String memberId) {

		try (Connection conn = DBUtil.getConnection()) {
			ensureDefaultFolder(conn, memberId);
			return favoriteDAO.findFolders(conn, memberId);

		} catch (SQLException e) {
			throw new ModoException("찜 폴더 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Folder 1개 조회 (folderId 없으면 기본 폴더)
	public FavoriteFolderDTO getFolder(String memberId, Integer folderId) {

		try (Connection conn = DBUtil.getConnection()) {

			if (folderId == null) {
				return favoriteDAO.findFolderById(conn, ensureDefaultFolder(conn, memberId));
			}
			return checkOwnFolder(conn, memberId, folderId);

		} catch (SQLException e) {
			throw new ModoException("찜 폴더 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 폴더 안 Favorite List
	public List<FavoriteDTO> getFavorites(String memberId, int folderId) {

		try (Connection conn = DBUtil.getConnection()) {
			checkOwnFolder(conn, memberId, folderId);
			return favoriteDAO.findByFolder(conn, memberId, folderId);

		} catch (SQLException e) {
			throw new ModoException("찜 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 최근 찜한 강의 (메인 화면)
	public List<FavoriteDTO> getRecent(String memberId, int size) {

		try (Connection conn = DBUtil.getConnection()) {
			return favoriteDAO.findRecent(conn, memberId, size);

		} catch (SQLException e) {
			throw new ModoException("찜 목록 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 찜 여부 (강의 상세 하트 표시)
	public boolean isFavorite(String memberId, int lecId) {

		try (Connection conn = DBUtil.getConnection()) {
			FavoriteDTO dto = favoriteDAO.findFavorite(conn, memberId, lecId);
			return dto != null && dto.getDelYn() == YnType.N;

		} catch (SQLException e) {
			throw new ModoException("찜 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Favorite Create (folderId 없으면 기본 폴더에)
	public void add(String memberId, int lecId, Integer folderId) {

		try (Connection conn = DBUtil.getConnection()) {

			checkLecture(conn, lecId);

			FavoriteDTO same = favoriteDAO.findFavorite(conn, memberId, lecId);
			if (same != null && same.getDelYn() == YnType.N) {
				throw new ModoException("이미 찜한 강의입니다.");
			}

			int targetId = (folderId == null)
					? ensureDefaultFolder(conn, memberId)
					: checkOwnFolder(conn, memberId, folderId).getFolderId();

			favoriteDAO.insert(conn, memberId, lecId, targetId);

		} catch (SQLException e) {
			throw new ModoException("찜 등록 중 오류가 발생했습니다.", e);
		}
	}


	// 찜 / 찜 해제 (강의 상세 하트) -> 지금 찜 상태 반환
	public boolean toggle(String memberId, int lecId) {

		try (Connection conn = DBUtil.getConnection()) {

			// 찜한 강의면 해제
			if (favoriteDAO.delete(conn, memberId, lecId) > 0) {
				return false;
			}

			// 안 찜한 강의면 기본 폴더에 찜
			checkLecture(conn, lecId);
			favoriteDAO.insert(conn, memberId, lecId, ensureDefaultFolder(conn, memberId));
			return true;

		} catch (SQLException e) {
			throw new ModoException("찜 처리 중 오류가 발생했습니다.", e);
		}
	}


	// Favorite 소프트삭제 (찜 해제)
	public void remove(String memberId, int lecId) {

		try (Connection conn = DBUtil.getConnection()) {

			if (favoriteDAO.delete(conn, memberId, lecId) == 0) {
				throw new ModoException("찜한 강의가 아닙니다.");
			}

		} catch (SQLException e) {
			throw new ModoException("찜 해제 중 오류가 발생했습니다.", e);
		}
	}


	// 찜 여러 개 다른 폴더로 이동 (하나라도 잘못되면 전부 취소)
	public void move(String memberId, List<Integer> lecIds, int folderId) {

		if (lecIds == null || lecIds.isEmpty()) {
			throw new ModoException("이동할 강의를 선택해주세요.");
		}

		try (Connection conn = DBUtil.getConnection()) {

			checkOwnFolder(conn, memberId, folderId);
			conn.setAutoCommit(false);

			try {
				if (favoriteDAO.move(conn, memberId, lecIds, folderId) != lecIds.size()) {
					throw new ModoException("이동할 강의 중 잘못된 요청이 있습니다.");
				}
				conn.commit();

			} catch (SQLException | RuntimeException e) {
				DBUtil.rollback(conn);
				throw e;
			}

		} catch (SQLException e) {
			throw new ModoException("찜 이동 중 오류가 발생했습니다.", e);
		}
	}


	// Folder Create -> 새 폴더 번호 반환
	public int addFolder(String memberId, String folderName) {
		folderName = cleanFolderName(folderName);

		try (Connection conn = DBUtil.getConnection()) {

			ensureDefaultFolder(conn, memberId);

			FavoriteFolderDTO same = favoriteDAO.findFolderByName(conn, memberId, folderName);

			// 이미 사용 중인 폴더명
			if (same != null && same.getDelYn() == YnType.N) {
				throw new ModoException("이미 있는 폴더명입니다.");
			}

			if (favoriteDAO.countFolders(conn, memberId) >= MAX_FOLDERS) {
				throw new ModoException("폴더는 " + MAX_FOLDERS + "개까지 만들 수 있습니다.");
			}

			// 삭제된 같은 Folder가 있으면 되살리기 (안의 찜은 비어 있음)
			if (same != null) {
				favoriteDAO.restoreFolder(conn, same.getFolderId());
				return same.getFolderId();
			}
			return favoriteDAO.insertFolder(conn, memberId, folderName, YnType.N);

		} catch (SQLIntegrityConstraintViolationException e) {
			throw new ModoException("이미 있는 폴더명입니다.");
		} catch (SQLException e) {
			throw new ModoException("폴더 생성 중 오류가 발생했습니다.", e);
		}
	}


	// Folder Update (기본 폴더 X)
	public void renameFolder(String memberId, int folderId, String folderName) {
		folderName = cleanFolderName(folderName);

		try (Connection conn = DBUtil.getConnection()) {

			FavoriteFolderDTO folder = checkOwnFolder(conn, memberId, folderId);
			if (folder.isDefaultFolder()) {
				throw new ModoException("기본 폴더는 이름을 바꿀 수 없습니다.");
			}

			// 바꾸려는 이름이 다른 폴더로 있으면 X (삭제된 것 포함)
			FavoriteFolderDTO same = favoriteDAO.findFolderByName(conn, memberId, folderName);
			if (same != null && same.getFolderId() != folderId) {
				if (same.getDelYn() == YnType.Y) {
					throw new ModoException("삭제한 폴더와 같은 이름입니다. 새 폴더로 만들면 되살아납니다.");
				}
				throw new ModoException("이미 있는 폴더명입니다.");
			}

			favoriteDAO.updateFolderName(conn, folderId, folderName);

		} catch (SQLIntegrityConstraintViolationException e) {
			throw new ModoException("이미 있는 폴더명입니다.");
		} catch (SQLException e) {
			throw new ModoException("폴더 이름 변경 중 오류가 발생했습니다.", e);
		}
	}


	// Folder 소프트삭제 (기본 폴더 X, 안의 찜도 같이 해제)
	public void removeFolder(String memberId, int folderId) {

		try (Connection conn = DBUtil.getConnection()) {

			FavoriteFolderDTO folder = checkOwnFolder(conn, memberId, folderId);
			if (folder.isDefaultFolder()) {
				throw new ModoException("기본 폴더는 삭제할 수 없습니다.");
			}

			conn.setAutoCommit(false);

			try {
				favoriteDAO.deleteByFolder(conn, memberId, folderId);
				favoriteDAO.deleteFolder(conn, folderId);
				conn.commit();

			} catch (SQLException | RuntimeException e) {
				DBUtil.rollback(conn);
				throw e;
			}

		} catch (SQLException e) {
			throw new ModoException("폴더 삭제 중 오류가 발생했습니다.", e);
		}
	}


	// 폴더 비우기 (폴더 안 찜 전부 해제, 폴더는 남김)
	public void clearFolder(String memberId, int folderId) {

		try (Connection conn = DBUtil.getConnection()) {
			checkOwnFolder(conn, memberId, folderId);
			favoriteDAO.deleteByFolder(conn, memberId, folderId);

		} catch (SQLException e) {
			throw new ModoException("폴더 비우기 중 오류가 발생했습니다.", e);
		}
	}


	// 기본 폴더 번호 (없으면 만들기)
	private int ensureDefaultFolder(Connection conn, String memberId) throws SQLException {
		FavoriteFolderDTO folder = favoriteDAO.findDefaultFolder(conn, memberId);
		if (folder != null) return folder.getFolderId();

		try {
			return favoriteDAO.insertFolder(conn, memberId, DEFAULT_FOLDER_NAME, YnType.Y);

		} catch (SQLIntegrityConstraintViolationException e) {
			// 동시에 다른 요청이 먼저 만든 경우 (uk_favorite_folder_name)
			return favoriteDAO.findDefaultFolder(conn, memberId).getFolderId();
		}
	}

	// 본인 폴더인지 확인 (남의 폴더는 없는 폴더로 처리)
	private FavoriteFolderDTO checkOwnFolder(Connection conn, String memberId, int folderId) throws SQLException {
		FavoriteFolderDTO folder = favoriteDAO.findFolderById(conn, folderId);

		if (folder == null || !folder.getMemberId().equals(memberId)) {
			throw new ModoException("존재하지 않는 폴더입니다.");
		}
		return folder;
	}

	// 찜할 수 있는 강의인지 확인 (숨김·삭제 X)
	private void checkLecture(Connection conn, int lecId) throws SQLException {
		LectureDTO lecture = lectureDAO.findById(conn, lecId);

		if (lecture == null || lecture.getHideYn() == YnType.Y) {
			throw new ModoException("존재하지 않거나 볼 수 없는 강의입니다.");
		}
	}

	// 폴더명 확인 (DB 컬럼 30자, 기본 폴더 이름은 사용 X)
	private String cleanFolderName(String folderName) {
		if (folderName != null) folderName = folderName.trim();

		if (folderName == null || folderName.isEmpty() || folderName.length() > 30) {
			throw new ModoException("폴더명을 입력해주세요. (30자 이내)");
		}
		if (folderName.equals(DEFAULT_FOLDER_NAME)) {
			throw new ModoException("'" + DEFAULT_FOLDER_NAME + "'는 사용할 수 없는 이름입니다.");
		}
		return folderName;
	}
}
