package model;

public class Course {
    private int courseID;
    private String title;
    private String language;
    private String description;
    private boolean freeAccess;

    public Course(int courseID, String title, String language, String description) {
        this(courseID, title, language, description, false);
    }

    public Course(int courseID, String title, String language, String description, boolean freeAccess) {
        this.courseID = courseID;
        this.title = title;
        this.language = language;
        this.description = description;
        this.freeAccess = freeAccess;
    }

    public int getCourseID() { return courseID; }
    public String getTitle() { return title; }
    public String getLanguage() { return language; }
    public String getDescription() { return description; }
    public boolean isFreeAccess() { return freeAccess; }
}
