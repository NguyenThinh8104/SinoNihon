package model;

public class DictationSentence {
    private int sentenceId;
    private int videoId;
    private double startTime;
    private double endTime;
    private String originalText;
    private String meaning;

    public DictationSentence() {
    }

    public DictationSentence(int sentenceId, int videoId, double startTime, double endTime, String originalText, String meaning) {
        this.sentenceId = sentenceId;
        this.videoId = videoId;
        this.startTime = startTime;
        this.endTime = endTime;
        this.originalText = originalText;
        this.meaning = meaning;
    }

    public int getSentenceId() {
        return sentenceId;
    }

    public void setSentenceId(int sentenceId) {
        this.sentenceId = sentenceId;
    }

    public int getVideoId() {
        return videoId;
    }

    public void setVideoId(int videoId) {
        this.videoId = videoId;
    }

    public double getStartTime() {
        return startTime;
    }

    public void setStartTime(double startTime) {
        this.startTime = startTime;
    }

    public double getEndTime() {
        return endTime;
    }

    public void setEndTime(double endTime) {
        this.endTime = endTime;
    }

    public String getOriginalText() {
        return originalText;
    }

    public void setOriginalText(String originalText) {
        this.originalText = originalText;
    }

    public String getMeaning() {
        return meaning;
    }

    public void setMeaning(String meaning) {
        this.meaning = meaning;
    }
}
