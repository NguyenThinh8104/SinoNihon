package utils;

import dao.ServicePackageDAO;
import model.User;

public final class AccessControl {
    public static final int FREE_COURSE_LIMIT = 1;
    public static final int FREE_TEST_LIMIT = 1;
    public static final int FREE_DICTATION_LIMIT = 1;
    public static final int FREE_LISTENING_LIMIT = 1;

    private AccessControl() {
    }

    public static boolean isStaff(User user) {
        return user != null
                && ("Admin".equalsIgnoreCase(user.getRole()) || "Mentor".equalsIgnoreCase(user.getRole()));
    }

    public static boolean hasPaidAccess(User user) throws Exception {
        if (isStaff(user)) {
            return true;
        }
        return user != null && new ServicePackageDAO().getActiveSubscription(user.getUserId()) != null;
    }

    public static boolean canAccessIndex(User user, int index, int freeLimit) throws Exception {
        return hasPaidAccess(user) || index >= 0 && index < freeLimit;
    }

    public static boolean isCourseFree(Object course) {
        if (course == null) {
            return false;
        }
        try {
            Object value = course.getClass().getMethod("isFreeAccess").invoke(course);
            return Boolean.TRUE.equals(value);
        } catch (Exception ignored) {
            return false;
        }
    }
}
