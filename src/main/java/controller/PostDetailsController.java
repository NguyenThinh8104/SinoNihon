package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Post;
import utils.DocxReaderUtil;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.List;

@WebServlet("/post")
public class PostDetailsController  extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String idParam = request.getParameter("id");
        if (idParam == null) {
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }

        try {
            int id = Integer.parseInt(idParam);

            String absolutePath = "C:\\Users\\DELL\\Documents\\SinoNihon\\src\\main\\webapp\\WEB-INF\\Data\\posts.docx";
            File docFile = new File(absolutePath);

            if (docFile.exists()) {
                InputStream is = new FileInputStream(docFile);
                List<Post> posts = DocxReaderUtil.readPostsFromDocx(is);

                if (id >= 0 && id < posts.size()) {
                    request.setAttribute("post", posts.get(id));
                    request.getRequestDispatcher("/jsp/post-detail.jsp").forward(request, response);
                    return;
                }
            } else {
                System.err.println("[PostDetail] Không tìm thấy file tại: " + absolutePath);
            }
        } catch (Exception e) {
            System.err.println("[PostDetail] Lỗi: " + e.getMessage());
            e.printStackTrace();
        }

        response.sendRedirect(request.getContextPath() + "/home");
    }
}