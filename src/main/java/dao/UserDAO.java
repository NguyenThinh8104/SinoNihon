package dao;

import model.User;
import java.sql.*;

public class UserDAO {

    public void register(User u) throws Exception {
        String sql = """
            INSERT INTO Users (Username, Password, FullName, Phone, Email, IsVerified)
            VALUES (?, ?, ?, ?, ?, 1)
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, u.getUsername());
            ps.setString(2, u.getPassword());
            ps.setString(3, u.getFullName());
            ps.setString(4, u.getPhone());
            ps.setString(5, u.getEmail());

            ps.executeUpdate();
        }
    }

    public User login(String username, String password) throws Exception {
        String sql = "SELECT * FROM Users WHERE Username=? AND Password=?";

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, username);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                User u = new User();
                u.setUserId(rs.getInt("User_id"));
                u.setUsername(rs.getString("Username"));
                u.setFullName(rs.getString("FullName"));
                u.setPhone(rs.getString("Phone"));
                u.setEmail(rs.getString("Email"));
                u.setRole(rs.getString("Role"));
                u.setAvatar(rs.getString("Avatar"));
                return u;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            // Treat DB errors as authentication failure to avoid exposing internals
            return null;
        }
        return null;
    }

    public boolean UsernameExists(String username) throws Exception {
        String sql = "SELECT 1 FROM Users WHERE Username=?";

            try(Connection con = DBContext.getConnection();
            PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, username);
                ResultSet rs = ps.executeQuery();
                return rs.next();
            }
    }

    public void updateProfile(User u) throws Exception {
        String sql = """
            UPDATE Users
            SET FullName = ?, Phone = ?, Email = ?, Avatar = ?
            WHERE User_id = ?
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, u.getFullName());
            ps.setString(2, u.getPhone());
            ps.setString(3, u.getEmail());
            ps.setString(4, u.getAvatar());
            ps.setInt(5, u.getUserId());

            ps.executeUpdate();
        }
    }

    // ✅ CHECK PASSWORD CŨ
    public boolean checkOldPassword(int userId, String oldPassword) throws Exception {
        String sql = "SELECT 1 FROM Users WHERE User_id=? AND Password=?";

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setString(2, oldPassword);

            ResultSet rs = ps.executeQuery();
            return rs.next();
        }
    }

    // ✅ UPDATE PASSWORD
    public void changePassword(int userId, String newPassword) throws Exception {
        String sql = "UPDATE Users SET Password=? WHERE User_id=?";

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, newPassword);
            ps.setInt(2, userId);
            ps.executeUpdate();
        }
    }

    public User findByEmail(String email) throws Exception {
        String sql = "SELECT * FROM Users WHERE Email = ?";
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapUser(rs);
                }
            }
        }
        return null;
    }

    public void savePasswordResetOtp(int userId, String otp) throws Exception {
        String deleteSql = "DELETE FROM EmailVerification WHERE User_id = ?";
        String insertSql = "INSERT INTO EmailVerification (User_id, OTP, ExpiredAt) VALUES (?, ?, DATEADD(MINUTE, 15, GETDATE()))";

        try (Connection con = DBContext.getConnection()) {
            try (PreparedStatement del = con.prepareStatement(deleteSql)) {
                del.setInt(1, userId);
                del.executeUpdate();
            }
            try (PreparedStatement ins = con.prepareStatement(insertSql)) {
                ins.setInt(1, userId);
                ins.setString(2, otp);
                ins.executeUpdate();
            }
        }
    }

    /** @return userId nếu OTP hợp lệ, -1 nếu không */
    public int verifyPasswordResetOtp(String email, String otp) throws Exception {
        String sql = """
            SELECT ev.User_id FROM EmailVerification ev
            INNER JOIN Users u ON ev.User_id = u.User_id
            WHERE u.Email = ? AND ev.OTP = ? AND ev.ExpiredAt > GETDATE()
            """;
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            ps.setString(2, otp.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("User_id");
                }
            }
        }
        return -1;
    }

    public void clearPasswordResetOtp(int userId) throws Exception {
        String sql = "DELETE FROM EmailVerification WHERE User_id = ?";
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }
    }

    private User mapUser(ResultSet rs) throws SQLException {
        User u = new User();
        u.setUserId(rs.getInt("User_id"));
        u.setUsername(rs.getString("Username"));
        u.setFullName(rs.getString("FullName"));
        u.setPhone(rs.getString("Phone"));
        u.setEmail(rs.getString("Email"));
        u.setRole(rs.getString("Role"));
        u.setAvatar(rs.getString("Avatar"));
        return u;
    }
}
