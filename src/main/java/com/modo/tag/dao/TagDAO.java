package com.modo.tag.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import com.modo.common.enums.YnType;
import com.modo.tag.dto.TagDTO;

// 현호작성
// tag + lecture_tag
public class TagDAO {

	// Tag List 
	public List<TagDTO> findAll(Connection conn) throws SQLException {

		String sql = "SELECT T.*, COUNT(L.LEC_ID) AS LECTURE_COUNT FROM TAG T"
				+ " LEFT JOIN LECTURE_TAG LT ON LT.TAG_ID = T.TAG_ID AND LT.DEL_YN = 'N'"
				+ " LEFT JOIN LECTURE L ON L.LEC_ID = LT.LEC_ID AND L.DEL_YN = 'N'"
				+ " WHERE T.DEL_YN = 'N'"
				+ " GROUP BY T.TAG_ID ORDER BY T.TAG_NAME";
		List<TagDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {

			while (rs.next()) {
				TagDTO dto = tagDtoMapper(rs);
				dto.setLectureCount(rs.getInt("LECTURE_COUNT"));
				list.add(dto);
			}
		}
		return list;
	}


	// TagId 조회
	public TagDTO findById(Connection conn, int tagId) throws SQLException {

		String sql = "SELECT * FROM TAG WHERE TAG_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, tagId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return tagDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// Tag 조회 (중복확인용, 삭제된 것 포함)
	public TagDTO findByName(Connection conn, String tagName) throws SQLException {

		String sql = "SELECT * FROM TAG WHERE TAG_NAME = ?";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, tagName);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return tagDtoMapper(rs);
				}
				return null;
			}
		}
	}


	// 강의에 붙은 Tag List
	public List<TagDTO> findByLecture(Connection conn, int lecId) throws SQLException {

		String sql = "SELECT T.* FROM LECTURE_TAG LT JOIN TAG T ON T.TAG_ID = LT.TAG_ID"
				+ " WHERE LT.LEC_ID = ? AND LT.DEL_YN = 'N' AND T.DEL_YN = 'N'"
				+ " ORDER BY T.TAG_NAME";
		List<TagDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, lecId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(tagDtoMapper(rs));
				}
			}
		}
		return list;
	}


	// Tag 등록 -> 새 태그 번호 반환
	public int insert(Connection conn, String tagName) throws SQLException {

		String sql = "INSERT INTO TAG (TAG_NAME) VALUES (?)";

		try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setString(1, tagName);
			ps.executeUpdate();

			try (ResultSet rs = ps.getGeneratedKeys()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}


	// Tag Update
	public int update(Connection conn, TagDTO dto) throws SQLException {

		String sql = "UPDATE TAG SET TAG_NAME = ? WHERE TAG_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, dto.getTagName());
			ps.setInt(2, dto.getTagId());
			return ps.executeUpdate();
		}
	}


	// Tag 소프트삭제
	public int delete(Connection conn, int tagId) throws SQLException {

		String sql = "UPDATE TAG SET DEL_YN = 'Y' WHERE TAG_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, tagId);
			return ps.executeUpdate();
		}
	}


	// Tag 소프트삭제 -> 활성화
	public int restore(Connection conn, int tagId) throws SQLException {

		String sql = "UPDATE TAG SET DEL_YN = 'N' WHERE TAG_ID = ? AND DEL_YN = 'Y'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, tagId);
			return ps.executeUpdate();
		}
	}


	// 강의-태그 연결 (예전에 해제된 연결이면 다시 살리기)
	public int insertLink(Connection conn, int lecId, int tagId) throws SQLException {

		String sql = "INSERT INTO LECTURE_TAG (LEC_ID, TAG_ID) VALUES (?, ?)"
				+ " ON DUPLICATE KEY UPDATE DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, lecId);
			ps.setInt(2, tagId);
			return ps.executeUpdate();
		}
	}


	// 강의의 태그 연결 전부 해제
	public int deleteLinksByLecture(Connection conn, int lecId) throws SQLException {

		String sql = "UPDATE LECTURE_TAG SET DEL_YN = 'Y' WHERE LEC_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, lecId);
			return ps.executeUpdate();
		}
	}


	// 태그의 강의 연결 전부 해제 (태그 삭제할 때)
	public int deleteLinksByTag(Connection conn, int tagId) throws SQLException {

		String sql = "UPDATE LECTURE_TAG SET DEL_YN = 'Y' WHERE TAG_ID = ? AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, tagId);
			return ps.executeUpdate();
		}
	}


	// TagDTO 변환 매퍼
	private TagDTO tagDtoMapper(ResultSet rs) throws SQLException {

		TagDTO dto = new TagDTO();

		dto.setTagId(rs.getInt("TAG_ID"));
		dto.setTagName(rs.getString("TAG_NAME"));

		// 문자열 -> ENUM값으로 변환
		dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));

		// DATETIME -> LocalDateTime으로 변환
		dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));

		return dto;
	}
}
