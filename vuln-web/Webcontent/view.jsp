<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 게시글 상세 조회
 *
 * [취약점] HTTP Response Splitting (헤더 인젝션)
 * test 파라미터를 검증 없이 HTTP 응답 헤더에 삽입
 * 페이로드: test=Injected%0d%0aSet-Cookie:%20sessionid=hacked
 *
 * ※ 재현 주의: Tomcat 8.5 이상은 헤더값의 CR/LF 문자를 자체 차단하여
 *   IllegalArgumentException 또는 무시로 처리한다.
 *   재현 방법:
 *   1) Tomcat 7.x 이하 사용 (내장 필터 미적용)
 *   2) 또는 Burp Suite 등 HTTP 프록시로 응답 패킷을 직접 조작
 *   Tomcat 8.5/9 환경에서는 코드 레벨 취약점은 존재하나 런타임에서 차단될 수 있음.
 *
 * [취약점] SQL Injection — no 파라미터 기반 조회수 업데이트 쿼리
 *
 * [취약점] XSS (Stored) — 게시글 내용을 HTML 인코딩 없이 출력
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String no   = request.getParameter("no");
String test = request.getParameter("test");

// [취약점] HTTP Response Splitting — test 파라미터를 헤더에 직접 삽입
if (test != null && !test.isEmpty()) {
    response.setHeader("test", test);
}

PreparedStatement pstmt = null;
ResultSet rs = null;
String title = "", user = "", regDate = "", content = "", file = "";
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>게시글 상세</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
<%
try {
    // [취약점] SQL Injection — no 파라미터 직접 삽입 (조회수 업데이트)
    String updateSql = "UPDATE board SET count = count + 1 WHERE no=" + no;
    pstmt = conn.prepareStatement(updateSql);
    pstmt.executeUpdate();
    pstmt.close();

    String selectSql = "SELECT * FROM board WHERE no=" + no;
    pstmt = conn.prepareStatement(selectSql);
    rs = pstmt.executeQuery();
    if (rs.next()) {
        title   = rs.getString("title");
        user    = rs.getString("user");
        regDate = rs.getString("regDate");
        content = rs.getString("content");
        file    = rs.getString("file") != null ? rs.getString("file") : "";
    }
} catch (SQLException e) {
    // [취약점] 정보 노출
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (rs    != null) try { rs.close();    } catch (SQLException ignore) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
    <h2>게시글 상세</h2>
    <table class="view-table">
        <tr><th>제목</th><td><%= title %></td></tr>
        <tr><th>작성자</th><td><%= user %></td></tr>
        <tr><th>날짜</th><td><%= regDate %></td></tr>
        <tr>
            <th>내용</th>
            <!-- [취약점] XSS (Stored) — content를 HTML 인코딩 없이 출력 -->
            <td><%= content %></td>
        </tr>
        <% if (!file.isEmpty()) { %>
        <tr>
            <th>첨부파일</th>
            <td><a href="download.jsp?file=<%= file %>"><%= file %></a></td>
        </tr>
        <% } %>
    </table>
    <div class="btn-area">
        <a href="edit.jsp?no=<%= no %>"><button>수정</button></a>
        <a href="delete_ok.jsp?no=<%= no %>" onclick="return confirm('삭제하시겠습니까?')"><button>삭제</button></a>
        <a href="list.jsp"><button>목록</button></a>
    </div>
</div>
</body>
</html>
