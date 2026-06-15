package dao;

import model.Post;
import model.PostComment;
import model.Comment;

import java.sql.*;
import java.util.*;

public class CommunityDAO {

    public void createPost(int userID, String content, Integer groupID) throws Exception {

        String sql = "INSERT INTO CommunityPosts(UserID, Content, GroupID) VALUES (?,?,?)";

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userID);
            ps.setString(2, content);

            if (groupID == null) {
                ps.setNull(3, Types.INTEGER);
            } else {
                ps.setInt(3, groupID);
            }

            ps.executeUpdate();
        }
    }

    public List<PostComment> getPosts(Integer groupID) throws Exception {

        List<PostComment> list = new ArrayList<>();

        String sql;

        if (groupID == null) {

            sql = """
                    SELECT p.*, u.Username,
                    (SELECT COUNT(*) FROM PostLikes pl WHERE pl.PostID=p.PostID) as LikeCount
                    FROM CommunityPosts p
                    JOIN Users u ON p.UserID=u.User_id
                    WHERE p.GroupID IS NULL
                    ORDER BY p.CreatedAt DESC
                    """;

        } else {

            sql = """
                    SELECT p.*, u.Username,
                    (SELECT COUNT(*) FROM PostLikes pl WHERE pl.PostID=p.PostID) as LikeCount
                    FROM CommunityPosts p
                    JOIN Users u ON p.UserID=u.User_id
                    WHERE p.GroupID=?
                    ORDER BY p.CreatedAt DESC
                    """;
        }

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            if (groupID != null) {
                ps.setInt(1, groupID);
            }

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                PostComment p = new PostComment();

                p.setPostID(rs.getInt("PostID"));
                p.setUserID(rs.getInt("UserID"));
                p.setUsername(rs.getString("Username"));
                p.setContent(rs.getString("Content"));
                p.setCreatedAt(rs.getTimestamp("CreatedAt"));
                p.setLikeCount(rs.getInt("LikeCount"));

                list.add(p);
            }
        }

        return list;
    }

    public void likePost(int userID, int postID) throws Exception {

        String sql = """
                IF NOT EXISTS(
                SELECT * FROM PostLikes WHERE UserID=? AND PostID=?
                )
                INSERT INTO PostLikes(UserID,PostID) VALUES(?,?)
                """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userID);
            ps.setInt(2, postID);
            ps.setInt(3, userID);
            ps.setInt(4, postID);

            ps.executeUpdate();
        }
    }

    public void addComment(int userID, int postID, String content) throws Exception {

        String sql = "INSERT INTO Comments(PostID,UserID,Content) VALUES(?,?,?)";

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, postID);
            ps.setInt(2, userID);
            ps.setString(3, content);

            ps.executeUpdate();
        }
    }

    public void replyComment(int userID, int postID, int parentCommentID, String content) throws Exception {

        String sql = "INSERT INTO Comments(PostID,UserID,Content,ParentCommentID) VALUES(?,?,?,?)";

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, postID);
            ps.setInt(2, userID);
            ps.setString(3, content);
            ps.setInt(4, parentCommentID);

            ps.executeUpdate();
        }
    }

    public List<Comment> getComments(int postID) throws Exception {

        List<Comment> list = new ArrayList<>();

        String sql = """
                SELECT c.*,u.Username
                FROM Comments c
                JOIN Users u ON c.UserID=u.User_id
                WHERE PostID=?
                ORDER BY CreatedAt
                """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, postID);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                Comment c = new Comment();

                c.setCommentID(rs.getInt("CommentID"));
                c.setPostID(rs.getInt("PostID"));
                c.setUserID(rs.getInt("UserID"));
                c.setUsername(rs.getString("Username"));
                c.setContent(rs.getString("Content"));
                c.setCreatedAt(rs.getTimestamp("CreatedAt"));
                c.setParentCommentID((Integer) rs.getObject("ParentCommentID"));

                list.add(c);
            }
        }

        return list;
    }

    public void likeComment(int userID, int commentID) throws Exception {

        String sql = """
                IF NOT EXISTS(
                SELECT * FROM CommentLikes WHERE UserID=? AND CommentID=?
                )
                INSERT INTO CommentLikes(UserID,CommentID) VALUES(?,?)
                """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userID);
            ps.setInt(2, commentID);
            ps.setInt(3, userID);
            ps.setInt(4, commentID);

            ps.executeUpdate();
        }
    }

    public int countCommentLike(int commentID) throws Exception {

        String sql = "SELECT COUNT(*) FROM CommentLikes WHERE CommentID=?";

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, commentID);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }
        }

        return 0;
    }
}