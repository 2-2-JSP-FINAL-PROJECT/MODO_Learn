package com.modo.common.filter;

import java.io.IOException;

import com.modo.a11y.dto.A11ySettingDTO;
import com.modo.a11y.service.A11ySettingService;
import com.modo.common.exception.ModoException;
import com.modo.member.dto.LoginUser;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

// 현호작성
// 로그인 회원 접근성 설정을 세션에 한 번만 올려서 모든 화면(header.jspf)에 적용
@WebFilter("/*")
public class A11yFilter implements Filter {

	private final A11ySettingService settingService = new A11ySettingService();

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {

		HttpServletRequest req = (HttpServletRequest) request;
		HttpSession session = req.getSession(false);

		if (session != null) {
			LoginUser loginUser = (LoginUser) session.getAttribute("loginUser");
			A11ySettingDTO a11y = (A11ySettingDTO) session.getAttribute("a11y");

			// 로그인했는데 설정이 없거나, 다른 회원 설정이면 다시 읽기
			if (loginUser != null && (a11y == null || !loginUser.getMemberId().equals(a11y.getMemberId()))) {
				try {
					session.setAttribute("a11y", settingService.getSetting(loginUser.getMemberId()));
				} catch (ModoException e) {
					// 설정을 못 읽어도 화면은 보여야 함 -> 기본값 (다음 요청에서 다시 시도)
					session.removeAttribute("a11y");
				}
			}
		}

		chain.doFilter(request, response);
	}
}
