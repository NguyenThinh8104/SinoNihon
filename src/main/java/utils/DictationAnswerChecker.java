package utils;

/**
 * So khớp đáp án dictation: bỏ dấu câu, khoảng trắng thừa; hỗ trợ pinyin / kanji / hán tự.
 */
public final class DictationAnswerChecker {

    private DictationAnswerChecker() {}

    public static String normalize(String text) {
        if (text == null) return "";
        return text.trim()
                .toLowerCase()
                .replaceAll("[\\s　]+", "")
                .replaceAll("[.,!?，。！？、；;：:\"'「」『』（）()\\[\\]【】…—\\-]", "");
    }

    public static boolean isCorrect(String expected, String userInput) {
        String cleanExpected = normalize(expected);
        String cleanUser = normalize(userInput);
        if (cleanUser.isEmpty() || cleanExpected.isEmpty()) {
            return false;
        }
        if (cleanUser.equals(cleanExpected)) {
            return true;
        }
        return similarity(cleanExpected, cleanUser) >= 0.92;
    }

    /** 0.0 – 1.0 */
    public static double similarity(String a, String b) {
        if (a.equals(b)) return 1.0;
        int maxLen = Math.max(a.length(), b.length());
        if (maxLen == 0) return 1.0;
        int dist = levenshtein(a, b);
        return 1.0 - (double) dist / maxLen;
    }

    private static int levenshtein(String a, String b) {
        int[][] dp = new int[a.length() + 1][b.length() + 1];
        for (int i = 0; i <= a.length(); i++) dp[i][0] = i;
        for (int j = 0; j <= b.length(); j++) dp[0][j] = j;
        for (int i = 1; i <= a.length(); i++) {
            for (int j = 1; j <= b.length(); j++) {
                int cost = a.charAt(i - 1) == b.charAt(j - 1) ? 0 : 1;
                dp[i][j] = Math.min(
                        Math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1),
                        dp[i - 1][j - 1] + cost);
            }
        }
        return dp[a.length()][b.length()];
    }
}
