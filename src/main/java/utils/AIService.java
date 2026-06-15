package utils;

import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import io.github.cdimascio.dotenv.Dotenv;
import model.ChatHistory;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.List;

public class AIService {

    /** Model mac dinh — Gemini 2.5 Flash (theo API key cua ban). */
    public static final String DEFAULT_GEMINI_MODEL = "gemini-2.5-flash";

    private static final Dotenv dotenv = Dotenv.configure().ignoreIfMissing().load();
    private static final String GEMINI_KEY;
    private static final String[] GEMINI_MODELS;

    static {
        GEMINI_KEY = getEnv("GEMINI_API_KEY");
        GEMINI_MODELS = resolveModels();
    }

    private static String getEnv(String name) {
        String val = dotenv.get(name);
        if (val == null || val.isEmpty()) {
            val = System.getenv(name);
        }
        return val;
    }

    private static String[] resolveModels() {
        String custom = getEnv("GEMINI_MODEL");
        if (custom != null && !custom.isBlank()) {
            return new String[]{custom.trim()};
        }
        // Chi dung Gemini 2.5 Flash (va alias preview neu API tra 404 cho ten ngan)
        return new String[]{
                DEFAULT_GEMINI_MODEL,
                "gemini-2.5-flash-preview-05-20"
        };
    }

    private static final HttpClient CLIENT = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(20))
            .build();

    /** true nếu chuỗi là thông báo lỗi từ AIService, không phải nội dung đề. */
    public static boolean isErrorResponse(String text) {
        if (text == null || text.isBlank()) {
            return true;
        }
        String t = text.trim();
        String lower = t.toLowerCase();
        return lower.contains("http 4")
                || lower.contains("http 5")
                || lower.contains("may chu ai")
                || lower.contains("máy chủ ai")
                || lower.contains("ket noi gemini")
                || lower.contains("kết nối gemini")
                || lower.contains("khong ket noi")
                || lower.contains("không kết nối")
                || lower.contains("connect timed out")
                || lower.contains("connection timed out")
                || lower.contains("timeout")
                || lower.startsWith("loi")
                || lower.startsWith("lỗi")
                || lower.startsWith("mat ket noi")
                || lower.startsWith("mất kết nối")
                || lower.startsWith("mat cau hinh")
                || lower.startsWith("mất cấu hình");
    }

    /** Loại bỏ markdown / rác quanh nội dung AI. */
    public static String cleanModelText(String text) {
        if (text == null) {
            return "";
        }
        String s = text.trim();
        if (s.startsWith("```")) {
            int firstLine = s.indexOf('\n');
            if (firstLine > 0) {
                s = s.substring(firstLine + 1);
            }
            int endFence = s.lastIndexOf("```");
            if (endFence >= 0) {
                s = s.substring(0, endFence);
            }
        }
        return s.trim();
    }

    public static String getAIResponse(String systemPrompt, List<ChatHistory> chatHistories) {
        if (GEMINI_KEY == null || GEMINI_KEY.isBlank()) {
            return "Mất cấu hình GEMINI_API_KEY trong file .env";
        }

        String lastError = null;
        for (String model : GEMINI_MODELS) {
            String result = callGemini(model, systemPrompt, chatHistories);
            if (!isErrorResponse(result)) {
                return cleanModelText(result);
            }
            lastError = result;
            System.err.println("[AIService] Model " + model + " failed: " + result);
        }
        return lastError != null ? lastError : "Khong ket noi duoc toi Gemini AI.";
    }

    private static String callGemini(String model, String systemPrompt, List<ChatHistory> chatHistories) {
        String apiUrl = "https://generativelanguage.googleapis.com/v1beta/models/"
                + model + ":generateContent?key=" + GEMINI_KEY;
        try {
            JsonObject requestObj = new JsonObject();

            if (systemPrompt != null && !systemPrompt.isBlank()) {
                JsonObject systemInstructionObj = new JsonObject();
                JsonArray systemParts = new JsonArray();
                JsonObject systemTextPart = new JsonObject();
                systemTextPart.addProperty("text", systemPrompt);
                systemParts.add(systemTextPart);
                systemInstructionObj.add("parts", systemParts);
                requestObj.add("system_instruction", systemInstructionObj);
            }

            JsonArray contentsArray = new JsonArray();
            if (chatHistories != null) {
                for (ChatHistory chat : chatHistories) {
                    JsonObject contentObj = new JsonObject();
                    String role = "USER".equalsIgnoreCase(chat.getSenderType()) ? "user" : "model";
                    contentObj.addProperty("role", role);
                    JsonArray partsArray = new JsonArray();
                    JsonObject textPart = new JsonObject();
                    textPart.addProperty("text", chat.getMessage() != null ? chat.getMessage() : "");
                    partsArray.add(textPart);
                    contentObj.add("parts", partsArray);
                    contentsArray.add(contentObj);
                }
            }
            if (contentsArray.isEmpty()) {
                JsonObject contentObj = new JsonObject();
                contentObj.addProperty("role", "user");
                JsonArray partsArray = new JsonArray();
                JsonObject textPart = new JsonObject();
                textPart.addProperty("text", "Xin chao");
                partsArray.add(textPart);
                contentObj.add("parts", partsArray);
                contentsArray.add(contentObj);
            }
            requestObj.add("contents", contentsArray);

            JsonObject genConfig = new JsonObject();
            genConfig.addProperty("temperature", 0.7);
            genConfig.addProperty("maxOutputTokens", 8192);
            requestObj.add("generationConfig", genConfig);

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(apiUrl))
                    .header("Content-Type", "application/json; charset=UTF-8")
                    .timeout(Duration.ofSeconds(120))
                    .POST(HttpRequest.BodyPublishers.ofString(requestObj.toString()))
                    .build();

            HttpResponse<String> response = CLIENT.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() != 200) {
                return "Loi may chu AI (model " + model + ", HTTP " + response.statusCode() + ")";
            }

            JsonObject jsonResponse = JsonParser.parseString(response.body()).getAsJsonObject();
            if (!jsonResponse.has("candidates") || jsonResponse.getAsJsonArray("candidates").isEmpty()) {
                return "Loi: khong co candidates (model " + model + ")";
            }

            JsonObject candidate = jsonResponse.getAsJsonArray("candidates").get(0).getAsJsonObject();
            if (!candidate.has("content")) {
                return "Loi: phan hoi rong (model " + model + ")";
            }

            JsonArray parts = candidate.getAsJsonObject("content").getAsJsonArray("parts");
            if (parts == null || parts.isEmpty()) {
                return "Loi: khong co text (model " + model + ")";
            }

            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < parts.size(); i++) {
                if (parts.get(i).getAsJsonObject().has("text")) {
                    sb.append(parts.get(i).getAsJsonObject().get("text").getAsString());
                }
            }
            return sb.toString().replace("**", "");
        } catch (Exception e) {
            System.err.println("[AIService] Cannot connect to Gemini model " + model + ": " + e.getMessage());
            return "Mat ket noi Gemini (model " + model + "): " + e.getMessage();
        }
    }
}
