package dao;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBContext {

    private static final String URL = getConfig(
            "DB_URL",
            "jdbc:sqlserver://localhost:1433;databaseName=SinoNihon3;encrypt=false"
    );
    private static final String USER = getConfig("DB_USER", "sa");
    private static final String PASSWORD = getConfig("DB_PASSWORD", "123");

    public static Connection getConnection() throws Exception {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    private static String getConfig(String key, String defaultValue) {
        String value = System.getenv(key);
        return value == null || value.isBlank() ? defaultValue : value;
    }
}
