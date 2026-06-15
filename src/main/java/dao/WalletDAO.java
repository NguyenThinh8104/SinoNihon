package dao;

import model.Wallet;
import model.WalletTransaction;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class WalletDAO {
    private static final String PACKAGE_DESCRIPTION_PREFIX = "PACKAGE:";

    public Wallet getOrCreateWallet(int userId) throws Exception {
        Wallet wallet = getWalletByUserId(userId);
        if (wallet != null) {
            return wallet;
        }

        String insertSql = """
            INSERT INTO Wallets (UserID, Balance)
            VALUES (?, 0)
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(insertSql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }

        return getWalletByUserId(userId);
    }

    public Wallet getWalletByUserId(int userId) throws Exception {
        String sql = "SELECT WalletID, UserID, Balance, UpdatedAt FROM Wallets WHERE UserID = ?";

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Wallet wallet = new Wallet();
                wallet.setWalletId(rs.getInt("WalletID"));
                wallet.setUserId(rs.getInt("UserID"));
                wallet.setBalance(rs.getLong("Balance"));
                Timestamp updatedAt = rs.getTimestamp("UpdatedAt");
                if (updatedAt != null) {
                    wallet.setUpdatedAt(updatedAt.toLocalDateTime());
                }
                return wallet;
            }
        }
        return null;
    }

    public void createPendingDeposit(int userId, long amount, String vnpTxnRef, String description) throws Exception {
        String sql = """
            INSERT INTO WalletTransactions (UserID, Amount, [Type], [Status], VnpTxnRef, [Description])
            VALUES (?, ?, 'DEPOSIT', 'PENDING', ?, ?)
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setLong(2, amount);
            ps.setString(3, vnpTxnRef);
            ps.setString(4, description);
            ps.executeUpdate();
        }
    }

    public void createPendingServicePackagePayment(int userId, long amount, String vnpTxnRef, String description, String packageCode) throws Exception {
        String sql = """
            INSERT INTO WalletTransactions (UserID, Amount, [Type], [Status], VnpTxnRef, [Description])
            VALUES (?, ?, 'PACKAGE', 'PENDING', ?, ?)
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setLong(2, amount);
            ps.setString(3, vnpTxnRef);
            ps.setString(4, PACKAGE_DESCRIPTION_PREFIX + packageCode + " | " + description);
            ps.executeUpdate();
        }
    }

    public void createFailedServicePackagePayment(int userId, long amount, String walletTxnRef, String description, String packageCode) throws Exception {
        String sql = """
            INSERT INTO WalletTransactions (UserID, Amount, [Type], [Status], VnpTxnRef, [Description], CompletedAt)
            VALUES (?, ?, 'PACKAGE', 'FAILED', ?, ?, GETDATE())
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setLong(2, amount);
            ps.setString(3, walletTxnRef);
            ps.setString(4, PACKAGE_DESCRIPTION_PREFIX + packageCode + " | " + description + " (insufficient wallet balance)");
            ps.executeUpdate();
        }
    }

    public boolean purchaseServicePackageWithWallet(int userId, String packageCode, long amount, String walletTxnRef, String description) throws Exception {
        Connection con = null;
        try {
            con = DBContext.getConnection();
            con.setAutoCommit(false);

            String deductWalletSql = """
                UPDATE Wallets
                SET Balance = Balance - ?, UpdatedAt = GETDATE()
                WHERE UserID = ? AND Balance >= ?
            """;
            try (PreparedStatement ps = con.prepareStatement(deductWalletSql)) {
                ps.setLong(1, amount);
                ps.setInt(2, userId);
                ps.setLong(3, amount);
                int updated = ps.executeUpdate();
                if (updated == 0) {
                    con.rollback();
                    return false;
                }
            }

            String insertTransactionSql = """
                INSERT INTO WalletTransactions (UserID, Amount, [Type], [Status], VnpTxnRef, [Description], CompletedAt)
                VALUES (?, ?, 'PACKAGE', 'SUCCESS', ?, ?, GETDATE())
            """;
            try (PreparedStatement ps = con.prepareStatement(insertTransactionSql)) {
                ps.setInt(1, userId);
                ps.setLong(2, amount);
                ps.setString(3, walletTxnRef);
                ps.setString(4, PACKAGE_DESCRIPTION_PREFIX + packageCode + " | " + description + " (paid by wallet)");
                ps.executeUpdate();
            }

            ServicePackageDAO servicePackageDAO = new ServicePackageDAO();
            servicePackageDAO.activateSubscription(con, userId, packageCode);

            con.commit();
            return true;
        } catch (Exception e) {
            if (con != null) {
                con.rollback();
            }
            throw e;
        } finally {
            if (con != null) {
                con.setAutoCommit(true);
                con.close();
            }
        }
    }

    public WalletTransaction getTransactionByTxnRef(String vnpTxnRef) throws Exception {
        String sql = """
            SELECT TransactionID, UserID, Amount, [Type], [Status], VnpTxnRef,
                   VnpTransactionNo, [Description], CreatedAt, CompletedAt
            FROM WalletTransactions
            WHERE VnpTxnRef = ?
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, vnpTxnRef);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapTransaction(rs);
            }
        }
        return null;
    }

    public boolean completeDeposit(String vnpTxnRef, String vnpTransactionNo, boolean success) throws Exception {
        return completeVNPayTransaction(vnpTxnRef, vnpTransactionNo, success);
    }

    public boolean completeVNPayTransaction(String vnpTxnRef, String vnpTransactionNo, boolean success) throws Exception {
        Connection con = null;
        try {
            con = DBContext.getConnection();
            con.setAutoCommit(false);

            WalletTransaction txn = getTransactionByTxnRefWithConnection(con, vnpTxnRef);
            if (txn == null) {
                con.rollback();
                return false;
            }

            if ("SUCCESS".equalsIgnoreCase(txn.getStatus())) {
                con.commit();
                return true;
            }

            if (!"PENDING".equalsIgnoreCase(txn.getStatus())) {
                con.rollback();
                return false;
            }

            String newStatus = success ? "SUCCESS" : "FAILED";
            String updateTxnSql = """
                UPDATE WalletTransactions
                SET [Status] = ?, VnpTransactionNo = ?, CompletedAt = GETDATE()
                WHERE VnpTxnRef = ? AND [Status] = 'PENDING'
            """;

            try (PreparedStatement ps = con.prepareStatement(updateTxnSql)) {
                ps.setString(1, newStatus);
                ps.setString(2, vnpTransactionNo);
                ps.setString(3, vnpTxnRef);
                int updated = ps.executeUpdate();
                if (updated == 0) {
                    con.rollback();
                    return false;
                }
            }

            if (success && "DEPOSIT".equalsIgnoreCase(txn.getType())) {
                String updateWalletSql = """
                    UPDATE Wallets
                    SET Balance = Balance + ?, UpdatedAt = GETDATE()
                    WHERE UserID = ?
                """;
                try (PreparedStatement ps = con.prepareStatement(updateWalletSql)) {
                    ps.setLong(1, txn.getAmount());
                    ps.setInt(2, txn.getUserId());
                    ps.executeUpdate();
                }
            } else if (success && "PACKAGE".equalsIgnoreCase(txn.getType())) {
                String packageCode = extractPackageCode(txn.getDescription());
                if (packageCode == null) {
                    con.rollback();
                    return false;
                }
                ServicePackageDAO servicePackageDAO = new ServicePackageDAO();
                servicePackageDAO.activateSubscription(con, txn.getUserId(), packageCode);
            }

            con.commit();
            return true;
        } catch (Exception e) {
            if (con != null) {
                con.rollback();
            }
            throw e;
        } finally {
            if (con != null) {
                con.setAutoCommit(true);
                con.close();
            }
        }
    }

    public List<WalletTransaction> getRecentTransactions(int userId, int limit) throws Exception {
        String sql = """
            SELECT TOP (?) TransactionID, UserID, Amount, [Type], [Status], VnpTxnRef,
                   VnpTransactionNo, [Description], CreatedAt, CompletedAt
            FROM WalletTransactions
            WHERE UserID = ?
            ORDER BY CreatedAt DESC, TransactionID DESC
        """;

        List<WalletTransaction> list = new ArrayList<>();
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limit);
            ps.setInt(2, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapTransaction(rs));
            }
        }
        return list;
    }

    public int failPendingTransactionsForUser(int userId) throws Exception {
        String sql = """
            UPDATE WalletTransactions
            SET [Status] = 'FAILED', CompletedAt = GETDATE()
            WHERE UserID = ? AND [Status] = 'PENDING'
        """;

        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate();
        }
    }

    private WalletTransaction getTransactionByTxnRefWithConnection(Connection con, String vnpTxnRef) throws Exception {
        String sql = """
            SELECT TransactionID, UserID, Amount, [Type], [Status], VnpTxnRef,
                   VnpTransactionNo, [Description], CreatedAt, CompletedAt
            FROM WalletTransactions
            WHERE VnpTxnRef = ?
        """;
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, vnpTxnRef);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapTransaction(rs);
            }
        }
        return null;
    }

    private String extractPackageCode(String description) {
        if (description == null || !description.startsWith(PACKAGE_DESCRIPTION_PREFIX)) {
            return null;
        }
        String value = description.substring(PACKAGE_DESCRIPTION_PREFIX.length());
        int separatorIndex = value.indexOf('|');
        if (separatorIndex >= 0) {
            value = value.substring(0, separatorIndex);
        }
        value = value.trim();
        return value.isEmpty() ? null : value;
    }

    private WalletTransaction mapTransaction(ResultSet rs) throws Exception {
        WalletTransaction txn = new WalletTransaction();
        txn.setTransactionId(rs.getInt("TransactionID"));
        txn.setUserId(rs.getInt("UserID"));
        txn.setAmount(rs.getLong("Amount"));
        txn.setType(rs.getString("Type"));
        txn.setStatus(rs.getString("Status"));
        txn.setVnpTxnRef(rs.getString("VnpTxnRef"));
        txn.setVnpTransactionNo(rs.getString("VnpTransactionNo"));
        txn.setDescription(rs.getString("Description"));
        Timestamp createdAt = rs.getTimestamp("CreatedAt");
        if (createdAt != null) {
            txn.setCreatedAt(createdAt.toLocalDateTime());
        }
        Timestamp completedAt = rs.getTimestamp("CompletedAt");
        if (completedAt != null) {
            txn.setCompletedAt(completedAt.toLocalDateTime());
        }
        return txn;
    }
}
