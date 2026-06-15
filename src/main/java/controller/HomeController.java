package controller;

import dao.ServicePackageDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Post;
import model.ServicePackage;
import utils.DocxReaderUtil;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/home")
public class HomeController extends HttpServlet {

    private final ServicePackageDAO servicePackageDAO = new ServicePackageDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            List<ServicePackage> packages = servicePackageDAO.getActivePackages();
            request.setAttribute("servicePackages", packages);
        } catch (Exception e) {
            System.err.println("[SinoNihon] Error loading service packages: " + e.getMessage());
        }

        try {
            // 1. Thay đường dẫn trong ngoặc kép bằng đường dẫn Absolute Path bạn vừa copy
            // Nhớ là phải dùng 2 dấu gạch chéo \\ để Java không báo lỗi nhé!
            String absolutePath = "C:\\Users\\DELL\\Documents\\SinoNihon\\src\\main\\webapp\\WEB-INF\\Data\\posts.docx";

            File docFile = new File(absolutePath);

            if (docFile.exists()) {
                System.out.println("[SinoNihon] Found posts in " + docFile.getAbsolutePath());

                InputStream is = new FileInputStream(docFile);
                List<Post> recentPosts = DocxReaderUtil.readPostsFromDocx(is);

                System.out.println("[SinoNihon]" + recentPosts.size() + " Posts.");

                request.setAttribute("posts", recentPosts);
            } else {
                System.err.println("[SinoNihon] Can not find the post: " + absolutePath);
            }

        } catch (Exception e) {
            System.err.println("[SinoNihon] Error Reading:  " + e.getMessage());
            e.printStackTrace();
        }

        request.getRequestDispatcher("home.jsp").forward(request, response);
    }
}
