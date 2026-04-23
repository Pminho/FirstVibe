<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%
/*
 * 공통 DB 연결 파일
 * 모든 JSP에서 page include directive로 포함: @include file="/include/dbconn.jsp"
 *
 * [취약점] 정보 노출 (Information Disclosure)
 * DB 접속 정보(ID/PW)가 소스 코드에 하드코딩되어 있음
 * 소스 코드 노출 시 DB 접근 정보 유출 가능
 */

String driver = "com.mysql.cj.jdbc.Driver";
String url    = "jdbc:mysql://localhost:3306/testdb?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Seoul";
String dbUser = "root";
String dbPw   = "root";

Connection conn = null;

try {
    Class.forName(driver);
    conn = DriverManager.getConnection(url, dbUser, dbPw);
} catch (ClassNotFoundException e) {
    out.println("<p style='color:red'>JDBC 드라이버를 찾을 수 없습니다: " + e.getMessage() + "</p>");
} catch (SQLException e) {
    /*
     * [취약점] 정보 노출 — SQL 에러 메시지를 화면에 그대로 출력
     * 공격자가 DB 구조 파악에 활용 가능
     */
    out.println("<p style='color:red'>DB 연결 실패: " + e.getMessage() + "</p>");
}
%>
