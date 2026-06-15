package dao;

import model.Message;
import java.sql.*;
import java.util.*;

public class MessageDAO {

    // gửi tin nhắn
    public void sendMessage(Message m) throws Exception {

        String sql = "INSERT INTO Messages(senderID,receiverID,messageText) VALUES (?,?,?)";

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, m.getSenderID());
            ps.setInt(2, m.getReceiverID());
            ps.setString(3, m.getMessageText());

            ps.executeUpdate();
        }
    }

    // lấy lịch sử chat
    public List<Message> getChat(int user1, int user2) throws Exception {

        List<Message> list = new ArrayList<>();

        String sql =
                "SELECT * FROM Messages " +
                        "WHERE (senderID=? AND receiverID=?) " +
                        "OR (senderID=? AND receiverID=?) " +
                        "ORDER BY sentAt";

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, user1);
            ps.setInt(2, user2);
            ps.setInt(3, user2);
            ps.setInt(4, user1);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                Message m = new Message();

                m.setMessageID(rs.getInt("messageID"));
                m.setSenderID(rs.getInt("senderID"));
                m.setReceiverID(rs.getInt("receiverID"));
                m.setMessageText(rs.getString("messageText"));
                m.setSentAt(rs.getTimestamp("sentAt"));

                list.add(m);
            }
        }

        return list;
    }
}