package utils;

import jakarta.mail.*;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.Properties;

public final class MailService {

    private static final String CHARSET = "UTF-8";
    private static final Properties CONFIG = loadConfig();

    private MailService() {}

    private static Properties loadConfig() {
        Properties p = new Properties();
        try (InputStream in = MailService.class.getClassLoader().getResourceAsStream("mail.properties")) {
            if (in != null) {
                p.load(new InputStreamReader(in, StandardCharsets.UTF_8));
            }
        } catch (Exception e) {
            System.err.println("Không đọc được mail.properties: " + e.getMessage());
        }
        return p;
    }

    public static boolean isConfigured() {
        String host = CONFIG.getProperty("mail.smtp.host", "").trim();
        String user = CONFIG.getProperty("mail.smtp.user", "").trim();
        return !host.isEmpty() && !user.isEmpty();
    }

    /** @return true nếu gửi email thành công */
    public static boolean sendOtpEmail(String toEmail, String fullName, String otp) {
        if (!isConfigured()) {
            return false;
        }

        String host = CONFIG.getProperty("mail.smtp.host");
        String port = CONFIG.getProperty("mail.smtp.port", "587");
        String user = CONFIG.getProperty("mail.smtp.user");
        String password = CONFIG.getProperty("mail.smtp.password");
        String from = CONFIG.getProperty("mail.from", user);

        Properties props = new Properties();
        props.put("mail.smtp.host", host);
        props.put("mail.smtp.port", port);
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", CONFIG.getProperty("mail.smtp.starttls.enable", "true"));
        props.put("mail.smtp.connectiontimeout", "10000");
        props.put("mail.smtp.timeout", "10000");
        props.put("mail.smtp.writetimeout", "10000");
        props.put("mail.mime.charset", CHARSET);
        props.put("mail.mime.encodeparameters", "true");

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(user, password);
            }
        });

        try {
            String displayName = fullName != null && !fullName.isBlank() ? fullName.trim() : "bạn";
            String body = "Xin chào " + displayName + ",\n\n"
                    + "Mã OTP đặt lại mật khẩu của bạn là: " + otp + "\n"
                    + "Mã có hiệu lực trong 15 phút.\n\n"
                    + "Nếu bạn không yêu cầu đặt lại mật khẩu, hãy bỏ qua email này.\n\n"
                    + "— SinoNihon";

            MimeMessage message = new MimeMessage(session);
            message.setFrom(new InternetAddress(from, "SinoNihon", CHARSET));
            message.setRecipient(Message.RecipientType.TO, new InternetAddress(toEmail));
            message.setSubject("Mã đặt lại mật khẩu SinoNihon", CHARSET);
            message.setText(body, CHARSET, "plain");
            message.saveChanges();

            Transport.send(message);
            return true;
        } catch (Exception e) {
            System.err.println("Gửi email thất bại: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
}
