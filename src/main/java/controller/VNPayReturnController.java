package controller;

import dao.WalletDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;
import utils.VNPayUtil;

import java.io.IOException;
import java.util.Map;

@WebServlet("/vnpayresponse")
public class VNPayReturnController extends HttpServlet {

    private final WalletDAO walletDAO = new WalletDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        handleReturn(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        handleReturn(request, response);
    }

    private void handleReturn(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        User user = session != null ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        Map<String, String> params = VNPayUtil.extractVnpParams(request.getParameterMap());
        String txnRef = params.get("vnp_TxnRef");
        String responseCode = params.get("vnp_ResponseCode");
        String transactionNo = params.get("vnp_TransactionNo");
        String amountStr = params.get("vnp_Amount");

        boolean validSignature = VNPayUtil.validateReturn(params);
        boolean paymentSuccess = "00".equals(responseCode);
        String transactionType = null;
        boolean recorded = false;

        try {
            if (txnRef != null && validSignature) {
                model.WalletTransaction transaction = walletDAO.getTransactionByTxnRef(txnRef);
                if (transaction != null) {
                    transactionType = transaction.getType();
                }
                recorded = walletDAO.completeVNPayTransaction(txnRef, transactionNo, paymentSuccess);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        if (!validSignature) {
            session.setAttribute("walletMessage", "Invalid VNPay transaction signature.");
            session.setAttribute("packageError", "Invalid VNPay transaction signature.");
        } else if (!recorded) {
            String failMessage = "Unable to record the VNPay transaction. Please contact an administrator.";
            if ("PACKAGE".equalsIgnoreCase(transactionType)) {
                session.setAttribute("packageError", failMessage);
                response.sendRedirect(request.getContextPath() + "/dashboard?open=packages");
                return;
            }
            session.setAttribute("walletMessage", failMessage);
        } else if (paymentSuccess && "PACKAGE".equalsIgnoreCase(transactionType)) {
            session.setAttribute("packageMessage", "Payment successful! Your service plan has been activated.");
            response.sendRedirect(request.getContextPath() + "/dashboard?open=packages");
            return;
        } else if (paymentSuccess) {
            session.setAttribute("walletMessage", "Nạp tiền thành công!");
            if (amountStr != null) {
                try {
                    long amount = (long) (Double.parseDouble(amountStr) / 100);
                    session.setAttribute("walletMessage", "Nạp tiền thành công " + String.format("%,d", amount) + " VNĐ!");
                } catch (NumberFormatException ignored) {
                }
            }
        } else {
            String failMessage = "Payment failed. Response code: " + (responseCode != null ? responseCode : "N/A");
            if ("PACKAGE".equalsIgnoreCase(transactionType)) {
                session.setAttribute("packageError", failMessage);
                response.sendRedirect(request.getContextPath() + "/dashboard?open=packages");
                return;
            }
            session.setAttribute("walletMessage", failMessage);
        }

        response.sendRedirect(request.getContextPath() + "/dashboard?open=wallet");
    }
}
