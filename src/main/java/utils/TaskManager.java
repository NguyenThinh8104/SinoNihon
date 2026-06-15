package utils;

import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

public class TaskManager {

    public static class TaskStatus {
        public String status; // pending, done, failed
        public int testId;
        public String message;

        public TaskStatus(String status) {
            this.status = status;
            this.testId = -1;
            this.message = "";
        }
    }

    private static final Map<String, TaskStatus> tasks = new ConcurrentHashMap<>();

    public static String createTask() {
        String id = UUID.randomUUID().toString();
        tasks.put(id, new TaskStatus("pending"));
        return id;
    }

    public static void updateTaskDone(String id, int testId, String message) {
        TaskStatus s = tasks.get(id);
        if (s != null) {
            s.status = "done";
            s.testId = testId;
            s.message = message;
        }
    }

    public static void updateTaskFailed(String id, String message) {
        TaskStatus s = tasks.get(id);
        if (s != null) {
            s.status = "failed";
            s.message = message;
        }
    }

    public static TaskStatus getStatus(String id) {
        return tasks.get(id);
    }
}
