<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 아이디 중복 확인
 *
 * [취약점] SQL Injection
 * id 파라미터를 문자열 연결로 쿼리에 삽입
 * 페이로드 예시: ' UNION SELECT user_id, user_pw, user_nm, user_phone, user_age, user_auth FROM user_db --
 */

String id = request.getParameter("id");
boolean exists = false;

if (id != null && !id.trim().isEmpty()) {
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        // [취약점] PreparedStatement 미사용 — SQL Injection 실습 포인트 (user_db 조회)
        String sql = "SELECT user_id FROM user_db WHERE user_id='" + id + "'";
        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();
        if (rs.next()) exists = true;
        rs.close(); pstmt.close();

        if (!exists) {
            // 승인 대기 중인 join_db도 확인 — 미체크 시 admin_proc.jsp 승인 단계에서 PK 충돌 발생
            String sql2 = "SELECT join_id FROM join_db WHERE join_id=?";
            pstmt = conn.prepareStatement(sql2);
            pstmt.setString(1, id);
            rs = pstmt.executeQuery();
            if (rs.next()) exists = true;
        }
    } catch (SQLException e) {
        // [취약점] 정보 노출
        out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
    } finally {
        if (rs    != null) try { rs.close();    } catch (SQLException ignore) {}
        if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
        if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
    }
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>아이디 중복 확인</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <% if (exists) { %>
    <p class="error">이미 사용 중인 아이디입니다.</p>
    <% } else { %>
    <p class="success">사용 가능한 아이디입니다.</p>
    <% } %>
    <script>
    if (window.opener) {
        window.opener.document.getElementById('id_msg').innerText
            = '<%= exists ? "이미 사용 중인 아이디입니다." : "사용 가능한 아이디입니다." %>';
        window.close();
    }
    </script>
</div>
</body>
</html>
