package dao;

import model.User;
import java.sql.*;
import java.util.*;

public class MentorDAO {

    // ===== LIST MENTOR =====
    public List<User> getAllMentors() throws Exception {

        List<User> list = new ArrayList<>();

        String sql = """
            SELECT User_id, FullName, Avatar
            FROM Users
            WHERE Role = 'Mentor'
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                User u = new User();
                u.setUserId(rs.getInt("User_id"));
                u.setFullName(rs.getString("FullName"));
                u.setAvatar(rs.getString("Avatar"));

                list.add(u);
            }
        }

        return list;
    }

    // ===== DETAIL + PROFILE =====
    public User getMentorByID(int id) throws Exception {

        String sql = """
        SELECT u.*, mp.Bio, mp.Experience, mp.Education, mp.Skills, mp.Languages
        FROM Users u
        LEFT JOIN MentorProfile mp ON u.User_id = mp.MentorID
        WHERE u.User_id = ? AND u.Role = 'Mentor'
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                User u = new User();

                u.setUserId(rs.getInt("User_id"));
                u.setFullName(rs.getString("FullName"));
                u.setEmail(rs.getString("Email"));
                u.setPhone(rs.getString("Phone"));
                u.setAvatar(rs.getString("Avatar"));

                // profile
                u.setBio(rs.getString("Bio"));
                u.setExperience(rs.getString("Experience"));
                u.setEducation(rs.getString("Education"));
                u.setSkills(rs.getString("Skills"));
                u.setLanguages(rs.getString("Languages"));

                return u;
            }
        }

        return null;
    }
}