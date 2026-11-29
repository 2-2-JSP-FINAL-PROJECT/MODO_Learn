package com.modo.favorite.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import com.modo.common.enums.Difficulty;
import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.SourceType;
import com.modo.common.enums.YnType;
import com.modo.favorite.dto.FavoriteDTO;
import com.modo.favorite.dto.FavoriteFolderDTO;
import com.modo.lecture.dto.LectureDTO;

// 현호작성
// favorite_folder + favorite
public class FavoriteDAO {

	// 찜 목록 공통 SELECT (숨김·삭제 강의 제외)
	private static final String FAVORITE_SELECT =
			"SELECT F.MEMBER_ID, F.FOLDER_ID, F.DEL_YN AS FAV_DEL_YN,"
			+ " F.REG_DATE AS FAV_REG_DATE, F.MOD_DATE AS FAV_MOD_DATE, L.*"
			+ " FROM FAVORITE F JOIN LECTURE_SUMMARY L ON L.LEC_ID = F.LEC_ID AND L.HIDE_YN = 'N'";


	// Folder List (폴더별 강의 수 포함, 기본 폴더 먼저)
	public List<FavoriteFolderDTO> findFolders(Connection conn, String memberId) throws SQLException {

		String sql = "SELECT FF.*, COUNT(L.LEC_ID) AS LECTURE_COUNT FROM FAVORITE_FOLDER FF"
				+ " LEFT JOIN FAVORITE F ON F.FOLDER_ID = FF.FOLDER_ID AND F.DEL_YN = 'N'"
				+ " LEFT JOIN LECTURE L ON L.LEC_ID = F.LEC_ID AND L.DEL_YN = 'N' AND L.HIDE_YN = 'N'"
				+ " WHERE FF.MEMBER_ID = ? AND FF.DEL_YN = 'N'"
				+ " GROUP BY FF.FOLDER_ID ORDER BY FF.DEFAULT_YN DESC, FF.FOLDER_ID";
		List<FavoriteFolderDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					FavoriteFolderDTO dto = folderDtoMapper(rs);
					dto.setLectureCount(rs.getInt("LECTURE_COUNT"));
					list.add(dto);
				}
			}
		}
		return list;
	}


	// FolderId 조회 
	public FavoriteFolderDTO findFolderById(Connection conn, int folderId) throws SQLException {

		String sql = "SELECT * FROM FAVORITE_FOLDER WHERE FOLDER_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, folderId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return folderDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// 기본 폴더 조회
	public FavoriteFolderDTO findDefaultFolder(Connection conn, String memberId) throws SQLException {

		String sql = "SELECT * FROM FAVORITE_FOLDER WHERE MEMBER_ID = ? AND DEFAULT_YN = 'Y' AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return folderDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// Folder 조회 (중복확인용, 삭제된 것 포함)
	public FavoriteFolderDTO findFolderByName(Connection conn, String memberId, String folderName) throws SQLException {

		String sql = "SELECT * FROM FAVORITE_FOLDER WHERE MEMBER_ID = ? AND FOLDER_NAME = ?";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			ps.setString(2, folderName);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return folderDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// 회원 폴더 개수
	public int countFolders(Connection conn, String memberId) throws SQLException {

		String sql = "SELECT COUNT(*) FROM FAVORITE_FOLDER WHERE MEMBER_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			try (ResultSet rs = ps.executeQuery()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// Folder 등록 -> 새 폴더 번호 반환
	public int insertFolder(Connection conn, String memberId, String folderName, YnType defaultYn) throws SQLException {

		String sql = "INSERT INTO FAVORITE_FOLDER (MEMBER_ID, FOLDER_NAME, DEFAULT_YN) VALUES (?, ?, ?)";

		try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setString(1, memberId);
			ps.setString(2, folderName);
			ps.setString(3, defaultYn.name());
			ps.executeUpdate();

			try (ResultSet rs = ps.getGeneratedKeys()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// Folder Update (기본 폴더는 X)
	public int updateFolderName(Connection conn, int folderId, String folderName) throws SQLException {

		String sql = "UPDATE FAVORITE_FOLDER SET FOLDER_NAME = ?"
				+ " WHERE FOLDER_ID = ? AND DEFAULT_YN = 'N' AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, folderName);
			ps.setInt(2, folderId);
			return ps.executeUpdate();
		}
	}


	// Folder 소프트삭제 (기본 폴더는 X)
	public int deleteFolder(Connection conn, int folderId) throws SQLException {

		String sql = "UPDATE FAVORITE_FOLDER SET DEL_YN = 'Y'"
				+ " WHERE FOLDER_ID = ? AND DEFAULT_YN = 'N' AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, folderId);
			return ps.executeUpdate();
		}
	}


	// Folder 소프트삭제 -> 활성화
	public int restoreFolder(Connection conn, int folderId) throws SQLException {

		String sql = "UPDATE FAVORITE_FOLDER SET DEL_YN = 'N' WHERE FOLDER_ID = ? AND DEL_YN = 'Y'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, folderId);
			return ps.executeUpdate();
		}
	}


	// 찜 1개 조회 (찜 여부 확인용, 해제된 것 포함)
	public FavoriteDTO findFavorite(Connection conn, String memberId, int lecId) throws SQLException {

		String sql = "SELECT * FROM FAVORITE WHERE MEMBER_ID = ? AND LEC_ID = ?";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			ps.setInt(2, lecId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					FavoriteDTO dto = new FavoriteDTO();
					dto.setMemberId(rs.getString("MEMBER_ID"));
					dto.setLecId(rs.getInt("LEC_ID"));
					dto.setFolderId(rs.getInt("FOLDER_ID"));
					dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));
					dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
					dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));
					return dto;
				}
				return null;
			}
		}
	}


	// 폴더 안 Favorite List (최근 찜한 순)
	public List<FavoriteDTO> findByFolder(Connection conn, String memberId, int folderId) throws SQLException {

		String sql = FAVORITE_SELECT
				+ " WHERE F.MEMBER_ID = ? AND F.FOLDER_ID = ? AND F.DEL_YN = 'N'"
				+ " ORDER BY F.REG_DATE DESC, F.LEC_ID DESC";
		List<FavoriteDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			ps.setInt(2, folderId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(favoriteDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// 최근 찜한 강의 (메인 화면, 폴더 상관없이)
	public List<FavoriteDTO> findRecent(Connection conn, String memberId, int size) throws SQLException {

		String sql = FAVORITE_SELECT
				+ " WHERE F.MEMBER_ID = ? AND F.DEL_YN = 'N'"
				+ " ORDER BY F.REG_DATE DESC, F.LEC_ID DESC LIMIT ?";
		List<FavoriteDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			ps.setInt(2, size);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(favoriteDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// Favorite 등록 (예전에 해제한 찜이면 폴더 바꿔서 다시 살리기)
	public int insert(Connection conn, String memberId, int lecId, int folderId) throws SQLException {

		String sql = "INSERT INTO FAVORITE (MEMBER_ID, LEC_ID, FOLDER_ID) VALUES (?, ?, ?)"
				+ " ON DUPLICATE KEY UPDATE FOLDER_ID = ?, DEL_YN = 'N', REG_DATE = NOW()";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			ps.setInt(2, lecId);
			ps.setInt(3, folderId);
			ps.setInt(4, folderId);
			return ps.executeUpdate();
		}
	}


	// Favorite 소프트삭제 (찜 해제)
	public int delete(Connection conn, String memberId, int lecId) throws SQLException {

		String sql = "UPDATE FAVORITE SET DEL_YN = 'Y' WHERE MEMBER_ID = ? AND LEC_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			ps.setInt(2, lecId);
			return ps.executeUpdate();
		}
	}


	// 폴더 안 찜 전부 해제
	public int deleteByFolder(Connection conn, String memberId, int folderId) throws SQLException {

		String sql = "UPDATE FAVORITE SET DEL_YN = 'Y' WHERE MEMBER_ID = ? AND FOLDER_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, memberId);
			ps.setInt(2, folderId);
			return ps.executeUpdate();
		}
	}


	// 찜 여러 개 다른 폴더로 이동 -> 이동한 개수 반환
	public int move(Connection conn, String memberId, List<Integer> lecIds, int folderId) throws SQLException {

		// 강의 수만큼 ? 만들기 (예 : ?, ?, ?)
		String marks = String.join(", ", Collections.nCopies(lecIds.size(), "?"));
		String sql = "UPDATE FAVORITE SET FOLDER_ID = ?"
				+ " WHERE MEMBER_ID = ? AND DEL_YN = 'N' AND LEC_ID IN (" + marks + ")";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, folderId);
			ps.setString(2, memberId);
			for (int i = 0; i < lecIds.size(); i++) {
				ps.setInt(i + 3, lecIds.get(i));
			}
			return ps.executeUpdate();
		}
	}


	// FavoriteFolderDTO 변환 매퍼
	private FavoriteFolderDTO folderDtoMapper(ResultSet rs) throws SQLException {

		FavoriteFolderDTO dto = new FavoriteFolderDTO();

		dto.setFolderId(rs.getInt("FOLDER_ID"));
		dto.setMemberId(rs.getString("MEMBER_ID"));
		dto.setFolderName(rs.getString("FOLDER_NAME"));

		// 문자열 -> ENUM값으로 변환
		dto.setDefaultYn(YnType.valueOf(rs.getString("DEFAULT_YN")));
		dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));

		// DATETIME -> LocalDateTime으로 변환
		dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));

		return dto;
	}


	// FavoriteDTO 변환 매퍼 (FAVORITE_SELECT 기준, 강의 카드에 쓸 값만)
	private FavoriteDTO favoriteDtoMapper(ResultSet rs) throws SQLException {

		FavoriteDTO dto = new FavoriteDTO();

		dto.setMemberId(rs.getString("MEMBER_ID"));
		dto.setLecId(rs.getInt("LEC_ID"));
		dto.setFolderId(rs.getInt("FOLDER_ID"));
		dto.setDelYn(YnType.valueOf(rs.getString("FAV_DEL_YN")));
		dto.setRegDate(rs.getObject("FAV_REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("FAV_MOD_DATE", LocalDateTime.class));

		LectureDTO lec = new LectureDTO();
		lec.setLecId(rs.getInt("LEC_ID"));
		lec.setCatId(rs.getInt("CAT_ID"));
		lec.setTitle(rs.getString("TITLE"));
		lec.setTeacher(rs.getString("TEACHER"));
		lec.setLecUrl(rs.getString("LEC_URL"));
		lec.setVideoId(rs.getString("VIDEO_ID"));
		lec.setViewCount(rs.getInt("VIEW_COUNT"));

		// 문자열 -> ENUM값으로 변환
		lec.setSourceType(SourceType.valueOf(rs.getString("SOURCE_TYPE")));
		lec.setDifficulty(Difficulty.valueOf(rs.getString("DIFFICULTY")));
		lec.setOwnYn(YnType.valueOf(rs.getString("OWN_YN")));
		lec.setHotYn(YnType.valueOf(rs.getString("HOT_YN")));
		lec.setNewYn(YnType.valueOf(rs.getString("NEW_YN")));

		// 분류 (null = 전체)
		String level = rs.getString("SCHOOL_LEVEL");
		lec.setSchoolLevel(level == null ? null : SchoolLevel.valueOf(level));
		lec.setGrade(rs.getObject("GRADE", Integer.class));
		lec.setSubjectName(rs.getString("SUBJECT_NAME"));

		lec.setAvgRating(rs.getDouble("AVG_RATING"));
		lec.setReviewCount(rs.getInt("REVIEW_COUNT"));

		dto.setLecture(lec);
		return dto;
	}
}
