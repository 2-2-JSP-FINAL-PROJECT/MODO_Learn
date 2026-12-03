package com.modo.member.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import com.modo.common.enums.SchoolLevel;
import com.modo.common.enums.YnType;
import com.modo.member.dto.MemberDTO;
import com.modo.member.dto.MemberRole;
import com.modo.member.dto.MemberStatus;

//재관작성
public class MemberDAO {

	// Id로 회원 조회
	public MemberDTO findById(Connection conn, String memberId) throws SQLException {

		String sql = "SELECT * FROM MEMBER WHERE MEMBER_ID = ?";


		try (PreparedStatement ps = conn.prepareStatement(sql)){

			ps.setString(1, memberId);
			try (ResultSet rs = ps.executeQuery()){
				if (rs.next()) {
					return memberDtoMapper(rs);
				}
				return null;

			}
		}


	}

	// 회원 생성 (ROLE, STATUS, DEL_YN, REG_DATE는 DB 기본값)
	public int insert(Connection conn, MemberDTO dto) throws SQLException {
		String sql = "INSERT INTO MEMBER (MEMBER_ID, MEMBER_PW, MEMBER_NAME, EMAIL, SCHOOL_LEVEL, GRADE) VALUES (?, ?, ?, ?, ?, ?)";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, dto.getMemberId());
			ps.setString(2, dto.getMemberPw());
			ps.setString(3, dto.getMemberName());
			ps.setString(4, dto.getEmail());
			ps.setString(5, dto.getSchoolLevel().name());   // ENUM -> 문자열

			// 학교급 NONE이면 학년 null
			if (dto.getGrade() == null) {
				ps.setNull(6, Types.INTEGER);
			} else {
				ps.setInt(6, dto.getGrade());
			}

			return ps.executeUpdate();

		}
	}


	// email 중복확인
	public boolean existsEmail(Connection conn, String email) throws SQLException{
		String sql = "SELECT COUNT(*) FROM MEMBER WHERE EMAIL = ?";

		try (PreparedStatement ps = conn.prepareStatement(sql)){
			ps.setString(1, email);
			try (ResultSet rs = ps.executeQuery()){
				rs.next();
				return rs.getInt(1) > 0;


			}
		}
	}

	// ===== 관리자 회원 관리 (현호작성) =====

	// 관리자 회원 목록 (탈퇴 회원 제외 / 검색어 = 아이디·이름·이메일, status가 null이면 전체)
	public List<MemberDTO> findAdminList(Connection conn, String keyword, MemberStatus status,
			int offset, int size) throws SQLException {	//현호작성

		String sql = "SELECT * FROM MEMBER" + adminWhere(keyword, status)
				+ " ORDER BY REG_DATE DESC, MEMBER_ID LIMIT ? OFFSET ?";
		List<MemberDTO> list = new ArrayList<>();

		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			int idx = setAdminWhere(ps, keyword, status);
			ps.setInt(idx++, size);
			ps.setInt(idx, offset);

			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(memberDtoMapper(rs));
				}
			}
		}
		return list;
	}

	// 관리자 회원 수 (목록과 같은 조건)
	public int countAdmin(Connection conn, String keyword, MemberStatus status) throws SQLException {	//현호작성

		String sql = "SELECT COUNT(*) FROM MEMBER" + adminWhere(keyword, status);

		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			setAdminWhere(ps, keyword, status);
			try (ResultSet rs = ps.executeQuery()) {
				rs.next();
				return rs.getInt(1);
			}
		}
	}

	// 이용 제한·해제 (일반 회원만 바꿀 수 있음 -> 관리자 계정이면 0 반환)
	public int updateStatus(Connection conn, String memberId, MemberStatus status) throws SQLException {	//현호작성

		String sql = "UPDATE MEMBER SET MEMBER_STATUS = ?"
				+ " WHERE MEMBER_ID = ? AND MEMBER_ROLE = 'USER' AND DEL_YN = 'N'";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, status.name());
			ps.setString(2, memberId);
			return ps.executeUpdate();
		}
	}

	// 오늘 가입한 회원 수 (관리자 대시보드)
	public int countToday(Connection conn) throws SQLException {	//현호작성

		String sql = "SELECT COUNT(*) FROM MEMBER WHERE DEL_YN = 'N' AND REG_DATE >= CURDATE()";

		try (PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {
			rs.next();
			return rs.getInt(1);
		}
	}

	// 관리자 목록·개수 공통 WHERE
	private String adminWhere(String keyword, MemberStatus status) {	//현호작성
		String where = " WHERE DEL_YN = 'N'";
		if (keyword != null) where += " AND (MEMBER_ID LIKE ? OR MEMBER_NAME LIKE ? OR EMAIL LIKE ?)";
		if (status != null) where += " AND MEMBER_STATUS = ?";
		return where;
	}

	// WHERE ? 채우기 (다음에 쓸 번호 반환)
	private int setAdminWhere(PreparedStatement ps, String keyword, MemberStatus status) throws SQLException {	//현호작성
		int idx = 1;
		if (keyword != null) {
			String like = "%" + keyword + "%";
			ps.setString(idx++, like);
			ps.setString(idx++, like);
			ps.setString(idx++, like);
		}
		if (status != null) ps.setString(idx++, status.name());
		return idx;
	}

	// MemberDTO로 변환
	private MemberDTO memberDtoMapper(ResultSet rs) throws SQLException{

		MemberDTO dto = new MemberDTO();

		dto.setMemberId(rs.getString("MEMBER_ID"));
		dto.setMemberPw(rs.getString("MEMBER_PW"));
		dto.setMemberName(rs.getString("MEMBER_NAME"));
		dto.setEmail(rs.getString("EMAIL"));

		// GRADE가 null일 수 있어서 Integer로 받기
		dto.setGrade(rs.getObject("GRADE", Integer.class));

		// 문자열 -> ENUM값으로 변환
		dto.setSchoolLevel(SchoolLevel.valueOf(rs.getString("SCHOOL_LEVEL")));
		dto.setMemberRole(MemberRole.valueOf(rs.getString("MEMBER_ROLE")));
		dto.setMemberStatus(MemberStatus.valueOf(rs.getString("MEMBER_STATUS")));
		dto.setDelYn(YnType.valueOf(rs.getString("DEL_YN")));

		// DATETIME -> LocalDateTime으로 변환
		dto.setRegDate(rs.getObject("REG_DATE", LocalDateTime.class));
		dto.setModDate(rs.getObject("MOD_DATE", LocalDateTime.class));


		return dto;
	}
}
