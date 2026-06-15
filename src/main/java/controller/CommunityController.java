package controller;

import dao.CommunityDAO;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.PostComment;
import model.User;
import java.util.*;
import model.Comment;

import java.io.IOException;

@WebServlet("/community")
public class CommunityController extends HttpServlet {

    CommunityDAO dao = new CommunityDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            String g = request.getParameter("group");
            Integer groupID = null;

            // Xử lý chuỗi rỗng và chuỗi chữ "null"
            if (g != null && !g.trim().isEmpty() && !g.trim().equalsIgnoreCase("null")) {
                try {
                    groupID = Integer.parseInt(g.trim());
                } catch (NumberFormatException e) {
                    System.out.println("Invalid group ID format in doGet: " + g);
                    // Có thể gán groupID = null hoặc giá trị mặc định tùy logic của bạn
                }
            }

            List<PostComment> posts = dao.getPosts(groupID);

            if (posts == null) {
                posts = new ArrayList<>();
            }

            request.setAttribute("posts", posts);
            request.setAttribute("groupID", groupID);

            Map<Integer, List<Comment>> commentMap = new HashMap<>();

            for (PostComment p : posts) {
                List<Comment> comments = dao.getComments(p.getPostID());

                if (comments == null) {
                    comments = new ArrayList<>();
                }

                commentMap.put(p.getPostID(), comments);
            }

            request.setAttribute("commentMap", commentMap);

            request.getRequestDispatcher("/jsp/community.jsp")
                    .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Community Error: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        HttpSession session = request.getSession();
        User u = (User) session.getAttribute("user");

        // (Tùy chọn) Kiểm tra đăng nhập, tránh lỗi NullPointerException khi u == null
        if (u == null) {
            response.sendRedirect("login.jsp"); // hoặc trang báo lỗi tùy hệ thống của bạn
            return;
        }

        try {
            if ("post".equals(action)) {
                String content = request.getParameter("content");
                String g = request.getParameter("groupID");

                Integer groupID = null;

                // Xử lý chuỗi rỗng và chuỗi chữ "null"
                if (g != null && !g.trim().isEmpty() && !g.trim().equalsIgnoreCase("null")) {
                    try {
                        groupID = Integer.parseInt(g.trim());
                    } catch (NumberFormatException e) {
                        System.out.println("Invalid group ID format in doPost: " + g);
                    }
                }

                dao.createPost(u.getUserId(), content, groupID);
            }
            else if ("like".equals(action)) {
                int postID = Integer.parseInt(request.getParameter("postID"));
                dao.likePost(u.getUserId(), postID);
            }
            else if ("comment".equals(action)) {
                int postID = Integer.parseInt(request.getParameter("postID"));
                String content = request.getParameter("content");
                dao.addComment(u.getUserId(), postID, content);
            }
            else if ("reply".equals(action)) {
                int postID = Integer.parseInt(request.getParameter("postID"));
                int parentCommentID = Integer.parseInt(request.getParameter("parentCommentID"));
                String content = request.getParameter("content");
                dao.replyComment(u.getUserId(), postID, parentCommentID, content);
            }
            else if ("likeComment".equals(action)) {
                int commentID = Integer.parseInt(request.getParameter("commentID"));
                dao.likeComment(u.getUserId(), commentID);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        // --- XỬ LÝ REDIRECT ---
        String g = request.getParameter("groupID");

        // Đảm bảo không redirect với ?group=null trên thanh địa chỉ
        if (g != null && !g.trim().isEmpty() && !g.trim().equalsIgnoreCase("null")) {
            response.sendRedirect("community?group=" + g.trim());
        } else {
            response.sendRedirect("community");
        }
    }
}