package dao;

import model.ServicePackage;
import model.UserSubscription;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class ServicePackageDAO {

    public List<ServicePackage> getActivePackages() throws Exception {
        String sql = """
            SELECT PackageID, Code, [Name], [Description], Price, DurationDays, IsActive
            FROM ServicePackages
            WHERE IsActive = 1
            ORDER BY Price ASC
        """;

        List<ServicePackage> packages = new ArrayList<>();
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                packages.add(mapPackage(rs));
            }
        }
        return packages;
    }

    public ServicePackage getPackageByCode(String code) throws Exception {
        String sql = """
            SELECT PackageID, Code, [Name], [Description], Price, DurationDays, IsActive
            FROM ServicePackages
            WHERE Code = ? AND IsActive = 1
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, code);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapPackage(rs);
                }
            }
        }
        return null;
    }

    public UserSubscription getActiveSubscription(int userId) throws Exception {
        String sql = """
            SELECT TOP 1 us.SubscriptionID, us.UserID, us.PackageID, sp.[Name] AS PackageName,
                   us.StartDate, us.EndDate, us.[Status]
            FROM UserSubscriptions us
            INNER JOIN ServicePackages sp ON us.PackageID = sp.PackageID
            WHERE us.UserID = ? AND us.[Status] = 'ACTIVE' AND us.EndDate >= GETDATE()
            ORDER BY us.EndDate DESC
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapSubscription(rs);
                }
            }
        }
        return null;
    }

    public void activateSubscription(Connection con, int userId, String packageCode) throws Exception {
        ServicePackage servicePackage = getPackageByCode(con, packageCode);
        if (servicePackage == null) {
            throw new IllegalArgumentException("Service package not found: " + packageCode);
        }

        String expireSql = """
            UPDATE UserSubscriptions
            SET [Status] = 'EXPIRED'
            WHERE UserID = ? AND [Status] = 'ACTIVE' AND EndDate < GETDATE()
        """;
        try (PreparedStatement ps = con.prepareStatement(expireSql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }

        String insertSql = """
            INSERT INTO UserSubscriptions (UserID, PackageID, StartDate, EndDate, [Status])
            SELECT ?, ?, GETDATE(),
                   DATEADD(DAY, ?, CASE
                       WHEN MAX(EndDate) IS NOT NULL AND MAX(EndDate) > GETDATE() THEN MAX(EndDate)
                       ELSE GETDATE()
                   END),
                   'ACTIVE'
            FROM UserSubscriptions
            WHERE UserID = ? AND [Status] = 'ACTIVE'
        """;
        try (PreparedStatement ps = con.prepareStatement(insertSql)) {
            ps.setInt(1, userId);
            ps.setInt(2, servicePackage.getPackageId());
            ps.setInt(3, servicePackage.getDurationDays());
            ps.setInt(4, userId);
            ps.executeUpdate();
        }
    }

    public ServicePackage getPackageByCode(Connection con, String code) throws Exception {
        String sql = """
            SELECT PackageID, Code, [Name], [Description], Price, DurationDays, IsActive
            FROM ServicePackages
            WHERE Code = ? AND IsActive = 1
        """;
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, code);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapPackage(rs);
                }
            }
        }
        return null;
    }

    private ServicePackage mapPackage(ResultSet rs) throws Exception {
        ServicePackage servicePackage = new ServicePackage();
        servicePackage.setPackageId(rs.getInt("PackageID"));
        servicePackage.setCode(rs.getString("Code"));
        servicePackage.setName(rs.getString("Name"));
        servicePackage.setDescription(rs.getString("Description"));
        servicePackage.setPrice(rs.getLong("Price"));
        servicePackage.setDurationDays(rs.getInt("DurationDays"));
        servicePackage.setActive(rs.getBoolean("IsActive"));
        return servicePackage;
    }

    private UserSubscription mapSubscription(ResultSet rs) throws Exception {
        UserSubscription subscription = new UserSubscription();
        subscription.setSubscriptionId(rs.getInt("SubscriptionID"));
        subscription.setUserId(rs.getInt("UserID"));
        subscription.setPackageId(rs.getInt("PackageID"));
        subscription.setPackageName(rs.getString("PackageName"));
        Timestamp startDate = rs.getTimestamp("StartDate");
        if (startDate != null) {
            subscription.setStartDate(startDate.toLocalDateTime());
        }
        Timestamp endDate = rs.getTimestamp("EndDate");
        if (endDate != null) {
            subscription.setEndDate(endDate.toLocalDateTime());
        }
        subscription.setStatus(rs.getString("Status"));
        return subscription;
    }
}
