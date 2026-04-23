<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 로그인 처리
 *
 * [취약점] SQL Injection — 인증 우회
 * 사용자 입력값을 PreparedStatement 없이 문자열로 직접 연결
 * 페이로드 예시: id = ' OR '1'='1' --
 * 결과: WHERE 조건이 항상 참이 되어 인증 없이 로그인 가능
 */

String id = request.getParameter("id");
String pw = request.getParameter("pw");

if (id == null || id.trim().isEmpty() || pw == null || pw.trim().isEmpty()) {
    response.sendRedirect("login.jsp?msg=fail");
    return;
}

PreparedStatement pstmt = null;
ResultSet rs = null;

try {
    // [취약점] 아래 쿼리는 의도적으로 PreparedStatement를 사용하지 않음
    // 문자열 연결 방식으로 SQL Injection 실습 가능
    String sql = "SELECT * FROM user_db WHERE user_id='" + id + "' AND user_pw='" + pw + "'";
    pstmt = conn.prepareStatement(sql);
    rs = pstmt.executeQuery();

    if (rs.next()) {
        session.setAttribute("user_id",   rs.getString("user_id"));
        session.setAttribute("user_nm",   rs.getString("user_nm"));
        session.setAttribute("user_auth", rs.getString("user_auth"));
        response.sendRedirect("home.jsp");
    } else {
        response.sendRedirect("login.jsp?msg=fail");
    }
} catch (SQLException e) {
    // [취약점] 정보 노출 — SQL 에러 메시지 그대로 출력
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (rs    != null) try { rs.close();    } catch (SQLException ignore) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
