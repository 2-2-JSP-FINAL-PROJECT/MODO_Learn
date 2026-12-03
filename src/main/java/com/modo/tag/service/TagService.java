package com.modo.tag.service;

import java.sql.Connection;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

import com.modo.common.enums.YnType;
import com.modo.common.exception.ModoException;
import com.modo.common.util.DBUtil;
import com.modo.lecture.dao.LectureDAO;
import com.modo.tag.dao.TagDAO;
import com.modo.tag.dto.TagDTO;

// 현호작성
// CUD = 관리자 , R = ALL
public class TagService {

	public static final int MAX_LECTURE_TAGS = 10;    // 강의 1개에 붙일 수 있는 태그 수

	private final TagDAO tagDAO = new TagDAO();
	private final LectureDAO lectureDAO = new LectureDAO();


	// 전체 조회
	public List<TagDTO> getAll() {

		try (Connection conn = DBUtil.getConnection()) {
			return tagDAO.findAll(conn);

		} catch (SQLException e) {
			throw new ModoException("태그 조회 중 오류가 발생했습니다.", e);
		}
	}


	// TagId로 조회
	public TagDTO getById(int tagId) {

		try (Connection conn = DBUtil.getConnection()) {
			TagDTO dto = tagDAO.findById(conn, tagId);

			if (dto == null) {
				throw new ModoException("존재하지 않는 태그입니다.");
			}
			return dto;

		} catch (SQLException e) {
			throw new ModoException("태그 조회 중 오류가 발생했습니다.", e);
		}
	}


	// 강의에 붙은 태그 조회
	public List<TagDTO> getByLecture(int lecId) {

		try (Connection conn = DBUtil.getConnection()) {
			return tagDAO.findByLecture(conn, lecId);

		} catch (SQLException e) {
			throw new ModoException("태그 조회 중 오류가 발생했습니다.", e);
		}
	}


	// Tag 생성 (관리자만 가능)
	public void add(String tagName) {
		tagName = cleanName(tagName);

		try (Connection conn = DBUtil.getConnection()) {

			TagDTO same = tagDAO.findByName(conn, tagName);

			// 같은 태그가 없으면 새로 등록
			if (same == null) {
				tagDAO.insert(conn, tagName);
				return;
			}

			// 이미 사용 중인 태그
			if (same.getDelYn() == YnType.N) {
				throw new ModoException("이미 등록된 태그입니다. (#" + same.getTagName() + ")");
			}

			// 삭제된 같은 Tag가 있으면 되살리기
			tagDAO.restore(conn, same.getTagId());

		} catch (SQLIntegrityConstraintViolationException e) {
			throw new ModoException("이미 등록된 태그입니다.");
		} catch (SQLException e) {
			throw new ModoException("태그 등록 중 오류가 발생했습니다.", e);
		}
	}


	// Tag 이름 수정 (관리자만 가능)
	public void modify(TagDTO dto) {
		dto.setTagName(cleanName(dto.getTagName()));

		try (Connection conn = DBUtil.getConnection()) {

			if (tagDAO.findById(conn, dto.getTagId()) == null) {
				throw new ModoException("존재하지 않는 태그입니다.");
			}

			// 바꾸려는 이름이 다른 번호로 있으면 X (삭제된 것 포함)
			TagDTO same = tagDAO.findByName(conn, dto.getTagName());

			if (same != null && same.getTagId() != dto.getTagId()) {
				if (same.getDelYn() == YnType.Y) {
					throw new ModoException("삭제된 같은 이름의 태그가 있습니다. 새로 등록하면 되살아납니다.");
				}
				throw new ModoException("이미 등록된 태그입니다. (#" + same.getTagName() + ")");
			}

			tagDAO.update(conn, dto);

		} catch (SQLIntegrityConstraintViolationException e) {
			throw new ModoException("이미 등록된 태그입니다.");
		} catch (SQLException e) {
			throw new ModoException("태그 수정 중 오류가 발생했습니다.", e);
		}
	}


	// Tag 소프트삭제 (관리자만가능, 강의 연결도 같이 해제)
	public void remove(int tagId) {

		try (Connection conn = DBUtil.getConnection()) {
			conn.setAutoCommit(false);

			try {
				if (tagDAO.delete(conn, tagId) == 0) {
					throw new ModoException("이미 삭제되었거나 존재하지 않는 태그입니다.");
				}
				tagDAO.deleteLinksByTag(conn, tagId);

				conn.commit();

			} catch (SQLException | RuntimeException e) {
				DBUtil.rollback(conn);
				throw e;
			}

		} catch (SQLException e) {
			throw new ModoException("태그 삭제 중 오류가 발생했습니다.", e);
		}
	}


	// 강의 태그 저장 (관리자, 예 : "#수학 #기초" / "수학, 기초")
	// 기존 연결 전부 해제 -> 입력한 태그로 다시 연결, 없는 태그는 새로 만듦
	public void setLectureTags(int lecId, String tagText) {
		List<String> names = parseTags(tagText);

		try (Connection conn = DBUtil.getConnection()) {

			if (lectureDAO.findById(conn, lecId) == null) {
				throw new ModoException("존재하지 않는 강의입니다.");
			}

			conn.setAutoCommit(false);

			try {
				saveLectureTags(conn, lecId, names);
				conn.commit();

			} catch (SQLException | RuntimeException e) {
				DBUtil.rollback(conn);
				throw e;
			}

		} catch (SQLException e) {
			throw new ModoException("강의 태그 저장 중 오류가 발생했습니다.", e);
		}
	}


	// 다른 Service의 트랜잭션 안에서 강의 태그 저장 (추천 승인 등)
	// 커밋·롤백은 conn을 넘긴 쪽에서 / names는 parseTags로 정리한 값
	public void saveLectureTags(Connection conn, int lecId, List<String> names) throws SQLException {
		tagDAO.deleteLinksByLecture(conn, lecId);

		for (String name : names) {
			tagDAO.insertLink(conn, lecId, findOrCreate(conn, name));
		}
	}


	// 태그 번호 찾기 (없으면 만들고, 삭제된 태그면 되살리기)
	private int findOrCreate(Connection conn, String tagName) throws SQLException {
		TagDTO same = tagDAO.findByName(conn, tagName);

		if (same == null) {
			return tagDAO.insert(conn, tagName);
		}
		if (same.getDelYn() == YnType.Y) {
			tagDAO.restore(conn, same.getTagId());
		}
		return same.getTagId();
	}

	// 입력 글자 -> 태그명 목록 (#, 쉼표, 공백으로 구분 / 중복 제거)
	public List<String> parseTags(String tagText) {
		Set<String> names = new LinkedHashSet<>();

		if (tagText != null) {
			for (String word : tagText.split("[#,\\s]+")) {
				if (!word.isEmpty()) {
					names.add(cleanName(word));
				}
			}
		}

		if (names.size() > MAX_LECTURE_TAGS) {
			throw new ModoException("태그는 강의 1개에 " + MAX_LECTURE_TAGS + "개까지 붙일 수 있습니다.");
		}
		return new ArrayList<>(names);
	}

	// 태그명 확인 (앞의 # 빼고 저장, DB 컬럼 20자)
	private String cleanName(String tagName) {
		if (tagName != null) {
			tagName = tagName.trim();
			while (tagName.startsWith("#")) tagName = tagName.substring(1).trim();
		}

		if (tagName == null || tagName.isEmpty() || tagName.length() > 20) {
			throw new ModoException("태그명을 입력해주세요. (20자 이내)");
		}
		if (!tagName.matches("[^#,\\s]+")) {
			throw new ModoException("태그명에는 공백, 쉼표, #을 넣을 수 없습니다. (#" + tagName + ")");
		}
		return tagName;
	}
}
