package dao;

import model.ListeningAudio;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class ListeningAudioDAO {

    public void insert(ListeningAudio audio) throws Exception {
        String sql = """
            INSERT INTO ListeningAudios (UserID, Title, FilePath, ExpectedText, Language)
            VALUES (?, ?, ?, ?, ?)
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, audio.getUserId());
            ps.setString(2, audio.getTitle());
            ps.setString(3, audio.getFilePath());
            ps.setString(4, audio.getExpectedText());
            ps.setString(5, audio.getLanguage());
            ps.executeUpdate();
        }
    }

    public List<ListeningAudio> getAllAudios() throws Exception {
        String sql = """
            SELECT la.AudioID, la.UserID, la.Title, la.FilePath, la.ExpectedText,
                   la.Language, la.CreatedAt, u.FullName
            FROM ListeningAudios la
            JOIN Users u ON la.UserID = u.User_id
            WHERE la.Language IN ('Japanese', 'Chinese')
            ORDER BY la.CreatedAt DESC
        """;

        List<ListeningAudio> list = new ArrayList<>();
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapAudio(rs));
            }
        }
        return list;
    }

    public ListeningAudio getById(int audioId) throws Exception {
        String sql = """
            SELECT la.AudioID, la.UserID, la.Title, la.FilePath, la.ExpectedText,
                   la.Language, la.CreatedAt, u.FullName
            FROM ListeningAudios la
            JOIN Users u ON la.UserID = u.User_id
            WHERE la.AudioID = ? AND la.Language IN ('Japanese', 'Chinese')
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, audioId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapAudio(rs);
            }
        }
        return null;
    }

    public void deleteById(int audioId) throws Exception {
        String sql = "DELETE FROM ListeningAudios WHERE AudioID = ?";
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, audioId);
            ps.executeUpdate();
        }
    }

    public void deleteAll() throws Exception {
        String sql = "DELETE FROM ListeningAudios";
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.executeUpdate();
        }
    }

    private ListeningAudio mapAudio(ResultSet rs) throws Exception {
        ListeningAudio audio = new ListeningAudio();
        audio.setAudioId(rs.getInt("AudioID"));
        audio.setUserId(rs.getInt("UserID"));
        audio.setTitle(rs.getString("Title"));
        audio.setFilePath(rs.getString("FilePath"));
        audio.setExpectedText(rs.getString("ExpectedText"));
        audio.setLanguage(rs.getString("Language"));
        audio.setUploaderName(rs.getString("FullName"));
        Timestamp createdAt = rs.getTimestamp("CreatedAt");
        if (createdAt != null) {
            audio.setCreatedAt(createdAt.toLocalDateTime());
        }
        return audio;
    }
}
