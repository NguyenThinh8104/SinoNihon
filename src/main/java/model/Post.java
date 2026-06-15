package model;

public class Post {
    private String title;
    private String summary;
    private String hashtag;
    private String content;

    public Post(){}

    public Post(String title, String summary, String hashtag, String content) {
        this.title = title;
        this.summary = summary;
        this.hashtag = hashtag;
        this.content = content;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getSummary() {
        return summary;
    }

    public void setSummary(String summary) {
        this.summary = summary;
    }

    public String getHashtag() {
        return hashtag;
    }

    public void setHashtag(String hashtag) {
        this.hashtag = hashtag;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }
}
