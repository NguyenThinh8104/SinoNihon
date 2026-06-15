package controller;

import dao.WalletDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;
import model.Wallet;
import model.WalletTransaction;
import utils.VNPayUtil;

import java.io.IOException;
import java.util.List;

@WebServlet("/wallet")
public class WalletController extends HttpServlet {

    private static final long MIN_AMOUNT = 10_000L;
    private static final long MAX_AMOUNT = 50_000_000L;

    private final WalletDAO walletDAO = new WalletDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = getLoggedInUser(request, response);
        if (user == null) {
            return;
        }

        HttpSession session = request.getSession(false);
        if (session != null) {
            Object message = session.getAttribute("walletMessage");
            if (message != null) {
                request.setAttribute("success", message);
                session.removeAttribute("walletMessage");
                session.removeAttribute("walletMessageType");
            }
        }

        try {
            walletDAO.failPendingTransactionsForUser(user.getUserId());
            Wallet wallet = walletDAO.getOrCreateWallet(user.getUserId());
            List<WalletTransaction> transactions = walletDAO.getRecentTransactions(user.getUserId(), 10);

            request.setAttribute("wallet", wallet);
            request.setAttribute("transactions", transactions);
            request.getRequestDispatcher("/jsp/wallet.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không thể tải thông tin ví. Vui lòng thử lại.");
            request.getRequestDispatcher("/jsp/wallet.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = getLoggedInUser(request, response);
        if (user == null) {
            return;
        }

        String action = request.getParameter("action");
        if (!"deposit".equalsIgnoreCase(action)) {
            response.sendRedirect(request.getContextPath() + "/wallet");
            return;
        }

        try {
            String amountStr = request.getParameter("amount");
            long amount = Long.parseLong(amountStr);
            if (amount < MIN_AMOUNT || amount > MAX_AMOUNT) {
                request.setAttribute("error", "Số tiền nạp phải từ 10.000 đến 50.000.000 VNĐ.");
                forwardWalletPage(request, response, user);
                return;
            }

            String vnpTxnRef = generateUniqueTxnRef();
            String orderInfo = "Deposit into wallet: " + amountStr;
            walletDAO.createPendingDeposit(user.getUserId(), amount, vnpTxnRef, orderInfo);

            String paymentUrl = VNPayUtil.buildPaymentUrl(request, amountStr, vnpTxnRef, orderInfo);
            response.sendRedirect(paymentUrl);
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Vui lòng nhập số tiền hợp lệ.");
            forwardWalletPage(request, response, user);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không thể tạo giao dịch nạp tiền. Vui lòng thử lại.");
            forwardWalletPage(request, response, user);
        }
    }

    private String generateUniqueTxnRef() throws Exception {
        for (int i = 0; i < 10; i++) {
            String txnRef = VNPayUtil.getRandomNumber(8);
            if (walletDAO.getTransactionByTxnRef(txnRef) == null) {
                return txnRef;
            }
        }
        throw new Exception("Cannot generate unique transaction reference");
    }

    private void forwardWalletPage(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        try {
            walletDAO.failPendingTransactionsForUser(user.getUserId());
            Wallet wallet = walletDAO.getOrCreateWallet(user.getUserId());
            List<WalletTransaction> transactions = walletDAO.getRecentTransactions(user.getUserId(), 10);
            request.setAttribute("wallet", wallet);
            request.setAttribute("transactions", transactions);
        } catch (Exception ignored) {
        }
        request.getRequestDispatcher("/jsp/wallet.jsp").forward(request, response);
    }

    private User getLoggedInUser(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return null;
        }
        return (User) session.getAttribute("user");
    }
}
