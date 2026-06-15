package dao;

import model.Course;
import java.sql.*;
import java.util.*;

public class CourseDAO {

    public List<Course> getAllCourses() throws Exception {
        ensureFreeAccessColumn();
        List<Course> list = new ArrayList<>();
        String sql = "SELECT * FROM Courses ORDER BY CourseID DESC";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Course(
                        rs.getInt("CourseID"),
                        rs.getString("Title"),
                        rs.getString("Language"),
                        rs.getString("Description"),
                        rs.getBoolean("FreeAccess")
                ));
            }
        }
        return list;
    }

    public Course findById(int courseId) throws Exception {
        ensureFreeAccessColumn();
        String sql = "SELECT * FROM Courses WHERE CourseID=?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, courseId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return new Course(
                        rs.getInt("CourseID"),
                        rs.getString("Title"),
                        rs.getString("Language"),
                        rs.getString("Description"),
                        rs.getBoolean("FreeAccess")
                );
            }
        }
        return null;
    }

    public int createCourse(String title, String language, String description) throws Exception {
        return createCourse(title, language, description, false);
    }

    public int createCourse(String title, String language, String description, boolean freeAccess) throws Exception {
        ensureFreeAccessColumn();
        String sql = """
            INSERT INTO Courses (Title, Language, Description, FreeAccess)
            VALUES (?, ?, ?, ?)
        """;

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, title);
            ps.setString(2, language);
            ps.setString(3, description);
            ps.setBoolean(4, freeAccess);
            ps.executeUpdate();

            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
        }
        return 0;
    }

    private void ensureFreeAccessColumn() throws Exception {
        String sql = """
            IF COL_LENGTH('Courses', 'FreeAccess') IS NULL
            BEGIN
                ALTER TABLE Courses ADD FreeAccess BIT NOT NULL CONSTRAINT DF_Courses_FreeAccess DEFAULT 0
            END
            IF NOT EXISTS (SELECT 1 FROM Courses WHERE FreeAccess = 1)
            BEGIN
                UPDATE Courses
                SET FreeAccess = 1
                WHERE CourseID IN (SELECT TOP 1 CourseID FROM Courses ORDER BY CourseID DESC)
            END
        """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.executeUpdate();
        }
    }
}
