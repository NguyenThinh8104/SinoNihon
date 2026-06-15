package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;

public class MentorBookingDAO {

    public void createBooking(int userId, int mentorId, String goal, String preferredTime, String note) throws Exception {
        ensureTable();
        String sql = """
            INSERT INTO MentorBookings (UserID, MentorID, Goal, PreferredTime, Note, [Status])
            VALUES (?, ?, ?, ?, ?, 'PENDING')
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, mentorId);
            ps.setString(3, goal);
            ps.setString(4, preferredTime);
            ps.setString(5, note);
            ps.executeUpdate();
        }
    }

    private void ensureTable() throws Exception {
        String sql = """
            IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'MentorBookings')
            BEGIN
                CREATE TABLE MentorBookings (
                    BookingID INT IDENTITY(1,1) PRIMARY KEY,
                    UserID INT NOT NULL,
                    MentorID INT NOT NULL,
                    Goal NVARCHAR(500),
                    PreferredTime NVARCHAR(100),
                    Note NVARCHAR(MAX),
                    [Status] NVARCHAR(30) NOT NULL DEFAULT 'PENDING',
                    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
                    FOREIGN KEY (UserID) REFERENCES Users(User_id),
                    FOREIGN KEY (MentorID) REFERENCES Users(User_id)
                )
            END
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.executeUpdate();
        }
    }
}
