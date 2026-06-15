package utils;

import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Scanner;

public class PromptReader {

    private static final java.util.concurrent.ConcurrentMap<String, String> cache = new java.util.concurrent.ConcurrentHashMap<>();

    public static String readPrompt(String filePath) {
        // Return cached prompt when available to avoid repeated file I/O
        if (cache.containsKey(filePath)) return cache.get(filePath);

        // Đọc file từ resources
        try (InputStream is = Thread.currentThread().getContextClassLoader().getResourceAsStream(filePath)) {
            if (is == null) {
                System.err.println("❌ Lỗi: Không tìm thấy file tại " + filePath);
                return "";
            }

            // Đọc toàn bộ nội dung với định dạng UTF-8 để không lỗi font Tiếng Việt
            try (Scanner scanner = new Scanner(is, StandardCharsets.UTF_8.name())) {
                String content = scanner.useDelimiter("\\A").hasNext() ? scanner.next() : "";
                cache.put(filePath, content);
                return content;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return "";
        }
    }
}