package dao;

import model.DictationSentence;
import model.DictationVideo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public class DictationDAO {

    public List<DictationVideo> getAllVideos() throws Exception{
        List<DictationVideo> list = new ArrayList<>();
        String sql = "SELECT * FROM DictationVideos WHERE [Language] IN ('Japanese', 'Chinese') ORDER BY CreatedAt DESC";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()){

            while (rs.next()){
                list.add(new DictationVideo(
                        rs.getInt("VideoID"),
                        rs.getString("YouTubeID"),
                        rs.getString("Title"),
                        rs.getString("Language")
                ));
            }
        }
        return list;
    }

    public DictationVideo getVideoById(int videoId) throws Exception{
        String sql = "SELECT * FROM DictationVideos WHERE VideoID = ? AND [Language] IN ('Japanese', 'Chinese')";

        try (Connection conn = DBContext.getConnection();
        PreparedStatement ps = conn.prepareStatement(sql)){
            ps.setInt(1, videoId);
            try (ResultSet rs = ps.executeQuery()){
                if (rs.next()){
                    return new DictationVideo(
                            rs.getInt("VideoID"),
                            rs.getString("YouTubeID"),
                            rs.getString("Title"),
                            rs.getString("Language")
                    );
                }
            }
        }
        return null;
    }

    public List<DictationSentence> getSentencesByVideo(int videoId) throws Exception{
        List<DictationSentence> list = new ArrayList<>();
        String sql = "SELECT * FROM DictationSentences WHERE VideoID = ? ORDER BY StartTime ASC";

        try (Connection conn = DBContext.getConnection();
        PreparedStatement ps = conn.prepareStatement(sql)){
            ps.setInt(1, videoId);

            try (ResultSet rs = ps.executeQuery()){
                while (rs.next()){
                    list.add( new DictationSentence(
                            rs.getInt("SentenceID"),
                            rs.getInt("VideoID"),
                            rs.getDouble("StartTime"),
                            rs.getDouble("EndTime"),
                            rs.getString("OriginalText"),
                            rs.getString("Meaning")
                    ));
                }
            }
        }
        return list;
    }

    public int createVideo(String youtubeId, String title, String language) throws Exception {
        if (!"Japanese".equalsIgnoreCase(language) && !"Chinese".equalsIgnoreCase(language)) {
            throw new IllegalArgumentException("Dictation chỉ hỗ trợ Tiếng Nhật và Tiếng Trung.");
        }
        String sql = "INSERT INTO DictationVideos (YouTubeID, Title, [Language]) VALUES (?, ?, ?)";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, youtubeId);
            ps.setString(2, title);
            ps.setString(3, language);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
        }
        throw new IllegalStateException("Không tạo được video dictation.");
    }

    public void createSentence(int videoId, double startTime, double endTime,
                               String originalText, String meaning) throws Exception {
        String sql = "INSERT INTO DictationSentences (VideoID, StartTime, EndTime, OriginalText, Meaning) "
                + "VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, videoId);
            ps.setDouble(2, startTime);
            ps.setDouble(3, endTime);
            ps.setString(4, originalText);
            ps.setString(5, meaning);
            ps.executeUpdate();
        }
    }

    public DictationSentence getSentenceById(int sentenceId) throws Exception {
        String sql = "SELECT * FROM DictationSentences WHERE SentenceID = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, sentenceId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new DictationSentence(
                            rs.getInt("SentenceID"),
                            rs.getInt("VideoID"),
                            rs.getDouble("StartTime"),
                            rs.getDouble("EndTime"),
                            rs.getString("OriginalText"),
                            rs.getString("Meaning"));
                }
            }
        }
        return null;
    }

    public Set<Integer> getCompletedSentenceIds(int userId, int videoId) throws Exception {
        Set<Integer> ids = new HashSet<>();
        String sql = "SELECT ds.SentenceID FROM DictationSentences ds "
                + "INNER JOIN UserDictationProgress udp ON ds.SentenceID = udp.SentenceID "
                + "WHERE udp.UserID = ? AND ds.VideoID = ? AND udp.IsCompleted = 1";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, videoId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ids.add(rs.getInt("SentenceID"));
                }
            }
        }
        return ids;
    }

    public void markSentenceCompleted (int userId, int sentenceId) throws Exception{
        String sql = "IF NOT EXISTS (SELECT 1 FROM UserDictationProgress WHERE UserID = ? AND SentenceID = ?)" +
                "INSERT INTO UserDictationProgress (UserID, SentenceID, IsCompleted) VALUES (?, ?, 1)";

        try (Connection conn = DBContext.getConnection();
        PreparedStatement ps = conn.prepareStatement(sql)){
            ps.setInt(1, userId);
            ps.setInt(2, sentenceId);
            ps.setInt(3, userId);
            ps.setInt(4, sentenceId);
            ps.executeUpdate();
        }
    }

    public void deleteVideo(int videoId) throws Exception {
        String sql = "DELETE FROM DictationVideos WHERE VideoID = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, videoId);
            ps.executeUpdate();
        }
    }

    public void deleteAllVideos() throws Exception {
        String sql = "DELETE FROM DictationVideos";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.executeUpdate();
        }
    }
}
