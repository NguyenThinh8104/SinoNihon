package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.LinkedHashMap;
import java.util.Map;

public class DashboardDAO {

    public Map<String, Integer> getOverviewStats(int userId) {
        Map<String, Integer> stats = new LinkedHashMap<>();

        stats.put("totalUsers", countSafely("SELECT COUNT(*) FROM Users"));
        stats.put("totalLearners", countSafely("SELECT COUNT(*) FROM Users WHERE ISNULL(Role, 'Learner') NOT IN ('Admin', 'Mentor')"));
        stats.put("totalMentors", countSafely("SELECT COUNT(*) FROM Users WHERE Role = 'Mentor'"));
        stats.put("totalCourses", countSafely("SELECT COUNT(*) FROM Courses"));
        stats.put("totalLessons", countSafely("SELECT COUNT(*) FROM Lessons"));
        stats.put("totalTests", countSafely("SELECT COUNT(*) FROM EntranceTests"));
        stats.put("dictationVideos", countSafely("SELECT COUNT(*) FROM DictationVideos"));
        stats.put("listeningAudios", countSafely("SELECT COUNT(*) FROM ListeningAudios"));
        stats.put("communityPosts", countSafely("SELECT COUNT(*) FROM CommunityPosts"));
        stats.put("completedLessons", countSafely("SELECT COUNT(*) FROM UserLessonProgress WHERE UserID = ?", userId));
        stats.put("completedDictations", countSafely("SELECT COUNT(*) FROM UserDictationProgress WHERE UserID = ? AND IsCompleted = 1", userId));

        return stats;
    }

    public Map<String, Long> getAdminMetrics() {
        Map<String, Long> metrics = new LinkedHashMap<>();

        metrics.put("totalUsers", countLongSafely("SELECT COUNT(*) FROM Users"));
        metrics.put("totalLearners", countLongSafely("SELECT COUNT(*) FROM Users WHERE ISNULL(Role, 'Learner') NOT IN ('Admin', 'Mentor')"));
        metrics.put("totalMentors", countLongSafely("SELECT COUNT(*) FROM Users WHERE Role = 'Mentor'"));
        metrics.put("newUsersThisMonth", countLongSafely("SELECT COUNT(*) FROM Users WHERE CreatedAt >= DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)"));
        metrics.put("totalRevenue", countLongSafely("""
            SELECT ISNULL(SUM(Amount), 0)
            FROM WalletTransactions
            WHERE [Status] = 'SUCCESS' AND [Type] = 'PACKAGE'
        """));
        metrics.put("successfulPackagePayments", countLongSafely("""
            SELECT COUNT(*)
            FROM WalletTransactions
            WHERE [Status] = 'SUCCESS' AND [Type] = 'PACKAGE'
        """));
        metrics.put("courseParticipants", countLongSafely("SELECT COUNT(DISTINCT UserID) FROM UserLessonProgress"));
        metrics.put("completedLessonRecords", countLongSafely("SELECT COUNT(*) FROM UserLessonProgress"));
        metrics.put("activeSubscriptions", countLongSafely("SELECT COUNT(*) FROM UserSubscriptions WHERE [Status] = 'ACTIVE' AND EndDate >= GETDATE()"));
        metrics.put("availablePlans", countLongSafely("SELECT COUNT(*) FROM ServicePackages WHERE IsActive = 1"));

        return metrics;
    }

    private int countSafely(String sql, Object... params) {
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        } catch (Exception e) {
            return 0;
        }
    }

    private long countLongSafely(String sql, Object... params) {
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getLong(1) : 0L;
            }
        } catch (Exception e) {
            return 0L;
        }
    }
}
