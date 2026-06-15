package controller;

import dao.WalletDAO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import utils.VNPayUtil;

import java.io.IOException;
import java.util.Map;

@WebServlet("/vnpay-ipn")
public class VNPayIpnController extends HttpServlet {

    private final WalletDAO walletDAO = new WalletDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        handleIpn(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        handleIpn(request, response);
    }

    private void handleIpn(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");

        Map<String, String> params = VNPayUtil.extractVnpParams(request.getParameterMap());
        String txnRef = params.get("vnp_TxnRef");
        String responseCode = params.get("vnp_ResponseCode");
        String transactionNo = params.get("vnp_TransactionNo");

        if (!VNPayUtil.validateReturn(params) || txnRef == null) {
            response.getWriter().write("{\"RspCode\":\"97\",\"Message\":\"Invalid signature\"}");
            return;
        }

        try {
            boolean paymentSuccess = "00".equals(responseCode);
            boolean updated = walletDAO.completeVNPayTransaction(txnRef, transactionNo, paymentSuccess);
            if (updated) {
                response.getWriter().write("{\"RspCode\":\"00\",\"Message\":\"Confirm Success\"}");
            } else {
                response.getWriter().write("{\"RspCode\":\"02\",\"Message\":\"Order already confirmed\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"RspCode\":\"99\",\"Message\":\"Unknown error\"}");
        }
    }
}
