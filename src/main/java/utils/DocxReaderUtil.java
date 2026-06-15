package utils;

import jakarta.servlet.http.HttpServletRequest;
import model.Post;
import org.apache.poi.xwpf.usermodel.XWPFDocument;
import org.apache.poi.xwpf.usermodel.XWPFParagraph;

import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;

public class DocxReaderUtil {

    public static List<Post> readPostsFromDocx(InputStream is) {
        List<Post> posts = new ArrayList<>();

        try(XWPFDocument doc = new XWPFDocument(is)){
            List<XWPFParagraph> paragraphs = doc.getParagraphs();
            Post currPost = null;
            StringBuilder contentBuilder = new StringBuilder(); // Lưu toàn bộ nội dung
            boolean isTItleNext = false;

            for (XWPFParagraph p : paragraphs){
                String text = p.getText().trim();
                if (text.isEmpty()) continue;

                if (text.toLowerCase().startsWith("bài đăng")){
                    if (currPost != null){
                        currPost.setContent(contentBuilder.toString().trim());
                        currPost.setSummary(limitSummary(contentBuilder.toString()));
                        posts.add(currPost);
                    }
                    currPost = new Post();
                    contentBuilder = new StringBuilder();
                    isTItleNext = true;
                }
                else if (isTItleNext && currPost != null){
                    currPost.setTitle(text);
                    isTItleNext = false;
                }
                else if (text.startsWith("#") && currPost != null){
                    currPost.setHashtag(text);
                }
                else if (currPost != null){
                    // Dùng thẻ <br><br> để tạo khoảng cách đoạn văn đẹp mắt trên web
                    contentBuilder.append(text).append("<br><br>");
                }
            }

            if (currPost != null){
                currPost.setContent(contentBuilder.toString().trim());
                currPost.setSummary(limitSummary(contentBuilder.toString()));
                posts.add(currPost);
            }
        }
        catch (Exception e){
            System.err.println("Lỗi khi đọc file Word: " + e.getMessage());
            e.printStackTrace();
        }
        return posts;
    }

    private static String limitSummary(String text){
        // Bỏ các thẻ <br> đi khi làm đoạn tóm tắt ngoài Home
        String cleanText = text.replace("<br>", " ").trim();
        if (cleanText.length() > 200){
            cleanText = cleanText.substring(0, 200) + "...";
        }
        return cleanText;
    }
}
