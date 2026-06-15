package model;

public class QuestionReview {
    private int questionNumber;
    private int questionId;
    private String questionText;
    private String optionA;
    private String optionB;
    private String optionC;
    private String optionD;
    private String correctOption;
    private String userAnswer;
    private boolean correct;

    public static QuestionReview from(Question q, String userAnswer, int questionNumber) {
        QuestionReview r = new QuestionReview();
        r.questionNumber = questionNumber;
        r.questionId = q.getQuestionID();
        r.questionText = q.getQuestionText();
        r.optionA = q.getOptionA();
        r.optionB = q.getOptionB();
        r.optionC = q.getOptionC();
        r.optionD = q.getOptionD();
        r.correctOption = q.getCorrectOption();
        r.userAnswer = userAnswer != null ? userAnswer.trim().toUpperCase() : null;
        r.correct = r.userAnswer != null && r.userAnswer.equalsIgnoreCase(q.getCorrectOption());
        return r;
    }

    public String getOptionText(String letter) {
        if (letter == null || letter.isBlank()) return null;
        return switch (letter.trim().toUpperCase()) {
            case "A" -> optionA;
            case "B" -> optionB;
            case "C" -> optionC;
            case "D" -> optionD;
            default -> null;
        };
    }

    public String getUserAnswerLabel() {
        if (userAnswer == null || userAnswer.isBlank()) return "Chưa trả lời";
        String text = getOptionText(userAnswer);
        return text != null ? userAnswer + ". " + text : userAnswer;
    }

    public String getCorrectAnswerLabel() {
        String text = getOptionText(correctOption);
        return text != null ? correctOption + ". " + text : correctOption;
    }

    public int getQuestionNumber() { return questionNumber; }
    public int getQuestionId() { return questionId; }
    public String getQuestionText() { return questionText; }
    public String getOptionA() { return optionA; }
    public String getOptionB() { return optionB; }
    public String getOptionC() { return optionC; }
    public String getOptionD() { return optionD; }
    public String getCorrectOption() { return correctOption; }
    public String getUserAnswer() { return userAnswer; }
    public boolean isCorrect() { return correct; }
}
