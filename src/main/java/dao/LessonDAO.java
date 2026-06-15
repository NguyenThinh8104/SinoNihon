package dao;

import model.Lesson;
import model.Vocabulary;

import java.sql.*;
import java.util.*;

public class LessonDAO {

    private static void closeQuietly(AutoCloseable c) {
        if (c != null) {
            try {
                c.close();
            } catch (Exception ignored) {
            }
        }
    }

    public List<Lesson> getLessonsByCourse(int courseID) throws Exception {
        List<Lesson> list = new ArrayList<>();
        String sql = "SELECT * FROM Lessons WHERE CourseID=? ORDER BY LessonID ASC";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, courseID);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new Lesson(
                            rs.getInt("LessonID"),
                            rs.getInt("CourseID"),
                            rs.getString("Title")
                    ));
                }
            }
        }
        return list;
    }

    public Lesson findLessonById(int lessonID) throws Exception {
        Connection conn = DBContext.getConnection();
        String sql = "SELECT * FROM Lessons WHERE LessonID=?";

        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, lessonID);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            return new Lesson(
                    rs.getInt("LessonID"),
                    rs.getInt("CourseID"),
                    rs.getString("Title")
            );
        }
        return null;
    }

    public boolean isLessonCompleted(int userID, int lessonID) throws Exception {
        Connection conn = DBContext.getConnection();
        String sql = "SELECT COUNT(*) FROM UserLessonProgress WHERE UserID=? AND LessonID=?";

        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, userID);
        ps.setInt(2, lessonID);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            return rs.getInt(1) > 0;
        }
        return false;
    }

    public List<Vocabulary> getVocabularyByLesson(int lessonID) throws Exception {
        List<Vocabulary> list = new ArrayList<>();
        Connection conn = DBContext.getConnection();

        String sql = "SELECT * FROM Vocabulary WHERE LessonID=?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, lessonID);

        ResultSet rs = ps.executeQuery();

        while (rs.next()) {
            list.add(new Vocabulary(
                    rs.getInt("VocabID"),
                    rs.getString("Word"),
                    rs.getString("Meaning"),
                    rs.getString("Pronunciation")
            ));
        }
        return list;
    }

    // ===== SAVE LESSON PROGRESS =====
    public void markLessonDone(int userID, int lessonID) throws Exception {
        if (isLessonCompleted(userID, lessonID)) {
            return;
        }

        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBContext.getConnection();
            String sql = "INSERT INTO UserLessonProgress (UserID, LessonID) VALUES (?, ?)";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userID);
            ps.setInt(2, lessonID);
            ps.executeUpdate();
        } finally {
            closeQuietly(ps);
            closeQuietly(conn);
        }
    }

    /** Các LessonID đã hoàn thành trong một khóa (một truy vấn, tránh lỗi làm trống cả trang). */
    public Set<Integer> getCompletedLessonIdsForCourse(int userID, int courseID) throws Exception {
        Set<Integer> ids = new HashSet<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBContext.getConnection();
            String sql =
                    "SELECT ul.LessonID FROM UserLessonProgress ul " +
                    "INNER JOIN Lessons l ON ul.LessonID = l.LessonID " +
                    "WHERE ul.UserID = ? AND l.CourseID = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userID);
            ps.setInt(2, courseID);
            rs = ps.executeQuery();
            while (rs.next()) {
                ids.add(rs.getInt("LessonID"));
            }
        } finally {
            closeQuietly(rs);
            closeQuietly(ps);
            closeQuietly(conn);
        }
        return ids;
    }

    // ===== COUNT COMPLETED LESSON =====
    public int countCompleted(int userID, int courseID) throws Exception {

        Connection conn = DBContext.getConnection();

        String sql =
                "SELECT COUNT(*) FROM UserLessonProgress ul " +
                        "JOIN Lessons l ON ul.LessonID = l.LessonID " +
                        "WHERE ul.UserID=? AND l.CourseID=?";

        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, userID);
        ps.setInt(2, courseID);

        ResultSet rs = ps.executeQuery();
        if (rs.next()) return rs.getInt(1);

        return 0;
    }

    // ===== TOTAL LESSON =====
    public int totalLesson(int courseID) throws Exception {

        Connection conn = DBContext.getConnection();

        String sql = "SELECT COUNT(*) FROM Lessons WHERE CourseID=?";

        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, courseID);

        ResultSet rs = ps.executeQuery();
        if (rs.next()) return rs.getInt(1);

        return 0;
    }

    /** Tổng số bài học đã hoàn thành của người dùng (mọi khóa). */
    public int countUserCompletedLessons(int userID) throws Exception {

        Connection conn = DBContext.getConnection();
        String sql = "SELECT COUNT(*) FROM UserLessonProgress WHERE UserID=?";

        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, userID);

        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            return rs.getInt(1);
        }
        return 0;
    }

    /** Tổng số bài học trong hệ thống (để tính % tổng quan trên dashboard). */
    public int countAllLessons() throws Exception {

        Connection conn = DBContext.getConnection();
        String sql = "SELECT COUNT(*) FROM Lessons";

        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            return rs.getInt(1);
        }
        return 0;
    }

    public int createLesson(int courseID, String title) throws Exception {
        String sql = """
            INSERT INTO Lessons (CourseID, Title)
            VALUES (?, ?)
        """;

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, courseID);
            ps.setString(2, title);
            ps.executeUpdate();

            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
        }
        return 0;
    }

    public void addVocabularyItems(int lessonID, List<Vocabulary> items) throws Exception {
        if (items == null || items.isEmpty()) {
            return;
        }

        String sql = """
            INSERT INTO Vocabulary (LessonID, Word, Meaning, Pronunciation)
            VALUES (?, ?, ?, ?)
        """;

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (Vocabulary item : items) {
                ps.setInt(1, lessonID);
                ps.setString(2, item.getWord());
                ps.setString(3, item.getMeaning());
                ps.setString(4, item.getPronunciation());
                ps.addBatch();
            }
            ps.executeBatch();
        }
    }
}
