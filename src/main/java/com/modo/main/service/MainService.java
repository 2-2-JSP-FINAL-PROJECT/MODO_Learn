package com.modo.main.service;

import java.sql.Connection;
import java.sql.SQLException;

import com.modo.common.exception.ModoException;
import com.modo.common.util.DBUtil;
import com.modo.member.dao.MemberDAO;
import com.modo.member.dto.MemberDTO;

// 현호작성
// 메인 화면용 조회 (로그인 회원의 학교급·학년 -> 맞춤형 강의검색 미리 선택, 내 학년 인기 강의)
public class MainService {

	private final MemberDAO memberDAO = new MemberDAO();


	// 로그인 회원 정보 (학교급·학년만 쓴다, 없으면 null)
	public MemberDTO getMember(String memberId) {

		try (Connection conn = DBUtil.getConnection()) {
			return memberDAO.findById(conn, memberId);

		} catch (SQLException e) {
			throw new ModoException("회원 정보 조회 중 오류가 발생했습니다.", e);
		}
	}
}
