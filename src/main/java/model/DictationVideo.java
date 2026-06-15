package model;

public class DictationVideo {
    private int videoId;
    private String youtubeId;
    private String title;
    private String language;

    public DictationVideo() {
    }

    public DictationVideo(int videoId, String youtubeId, String title, String language) {
        this.videoId = videoId;
        this.youtubeId = youtubeId;
        this.title = title;
        this.language = language;
    }

    public int getVideoId() {
        return videoId;
    }

    public void setVideoId(int videoId) {
        this.videoId = videoId;
    }

    public String getYoutubeId() {
        return youtubeId;
    }

    public void setYoutubeId(String youtubeId) {
        this.youtubeId = youtubeId;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getLanguage() {
        return language;
    }

    public void setLanguage(String language) {
        this.language = language;
    }
}
