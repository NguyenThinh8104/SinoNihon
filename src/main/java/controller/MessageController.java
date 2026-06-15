package controller;

import dao.MessageDAO;
import model.Message;
import model.User; // Import model User của bạn

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/message")
public class MessageController extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        HttpSession session = request.getSession();

        // FIX LỖI SESSION: Lấy ID từ Object User (Đồng bộ với Dashboard của bạn)
        Integer senderID = null;
        User user = (User) session.getAttribute("user");
        if (user != null) {
            senderID = user.getUserId();
        } else if (session.getAttribute("userID") != null) {
            senderID = (Integer) session.getAttribute("userID");
        }

        // Nếu chưa đăng nhập, trả về mảng rỗng [] thay vì return; để tránh lỗi JSON parse ở Fontend
        if (senderID == null) {
            out.print("[]");
            return;
        }

        try {
            int receiverID = Integer.parseInt(request.getParameter("receiverID"));
            MessageDAO dao = new MessageDAO();
            List<Message> list = dao.getChat(senderID, receiverID);

            out.print("[");
            for (int i = 0; i < list.size(); i++) {
                Message m = list.get(i);
                out.print("{");
                out.print("\"senderID\":" + m.getSenderID() + ",");
                out.print("\"receiverID\":" + m.getReceiverID() + ",");

                // FIX LỖI XUỐNG DÒNG VÀ NGOẶC KÉP KHI CHAT
                String safeText = m.getMessageText()
                        .replace("\\", "\\\\")
                        .replace("\"", "\\\"")
                        .replace("\n", "\\n")
                        .replace("\r", "");

                out.print("\"text\":\"" + safeText + "\"");
                out.print("}");

                if (i < list.size() - 1) out.print(",");
            }
            out.print("]");

        } catch (Exception e) {
            e.printStackTrace();
            out.print("[]"); // Lỗi gì cũng trả về [] cho an toàn
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        // FIX LỖI SESSION TƯƠNG TỰ BÊN DOGET
        Integer senderID = null;
        User user = (User) session.getAttribute("user");
        if (user != null) {
            senderID = user.getUserId();
        } else if (session.getAttribute("userID") != null) {
            senderID = (Integer) session.getAttribute("userID");
        }

        if (senderID == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        try {
            int receiverID = Integer.parseInt(request.getParameter("receiverID"));
            String messageText = request.getParameter("message");

            if(messageText != null && !messageText.trim().isEmpty()) {
                MessageDAO dao = new MessageDAO();
                Message m = new Message();
                m.setSenderID(senderID);
                m.setReceiverID(receiverID);
                m.setMessageText(messageText);

                dao.sendMessage(m);
            }
            response.setStatus(HttpServletResponse.SC_OK);
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}