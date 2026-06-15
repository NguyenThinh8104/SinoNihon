package controller;

import dao.ServicePackageDAO;
import dao.WalletDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.ServicePackage;
import model.User;
import model.Wallet;
import utils.VNPayUtil;

import java.io.IOException;
import java.util.List;

@WebServlet("/service-packages")
public class ServicePackageController extends HttpServlet {

    private final ServicePackageDAO servicePackageDAO = new ServicePackageDAO();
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
            Object message = session.getAttribute("packageMessage");
            if (message != null) {
                request.setAttribute("success", message);
                session.removeAttribute("packageMessage");
            }
            Object error = session.getAttribute("packageError");
            if (error != null) {
                request.setAttribute("error", error);
                session.removeAttribute("packageError");
            }
        }

        try {
            walletDAO.failPendingTransactionsForUser(user.getUserId());
            request.setAttribute("packages", servicePackageDAO.getActivePackages());
            request.setAttribute("activeSubscription", servicePackageDAO.getActiveSubscription(user.getUserId()));
            request.setAttribute("wallet", walletDAO.getOrCreateWallet(user.getUserId()));
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Unable to load service plans. Please check the database.");
        }

        request.getRequestDispatcher("/jsp/service-packages.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = getLoggedInUser(request, response);
        if (user == null) {
            return;
        }

        String packageCode = request.getParameter("packageCode");
        try {
            ServicePackage servicePackage = servicePackageDAO.getPackageByCode(packageCode);
            if (servicePackage == null) {
                request.setAttribute("error", "This service plan does not exist or is no longer available.");
                forwardPackagePage(request, response, user);
                return;
            }

            String description = "Buy service package: " + servicePackage.getName();
            Wallet wallet = walletDAO.getOrCreateWallet(user.getUserId());
            if (wallet.getBalance() >= servicePackage.getPrice()) {
                String walletTxnRef = generateUniqueTxnRef();
                boolean purchased = walletDAO.purchaseServicePackageWithWallet(
                        user.getUserId(),
                        servicePackage.getCode(),
                        servicePackage.getPrice(),
                        walletTxnRef,
                        description
                );
                if (purchased) {
                    HttpSession session = request.getSession();
                    session.setAttribute("packageMessage", "Mua gói thành công bằng số dư ví. Gói dịch vụ đã được kích hoạt.");
                    response.sendRedirect(request.getContextPath() + "/dashboard?open=packages");
                    return;
                }
            }

            walletDAO.createFailedServicePackagePayment(
                    user.getUserId(),
                    servicePackage.getPrice(),
                    generateUniqueTxnRef(),
                    description,
                    servicePackage.getCode()
            );
            request.setAttribute("error",
                    "Số dư ví không đủ để mua gói này. Vui lòng nạp thêm tiền vào ví rồi thử lại.");
            forwardPackagePage(request, response, user);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không thể mua gói dịch vụ. Vui lòng thử lại.");
            forwardPackagePage(request, response, user);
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

    private void forwardPackagePage(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        try {
            walletDAO.failPendingTransactionsForUser(user.getUserId());
            List<ServicePackage> packages = servicePackageDAO.getActivePackages();
            request.setAttribute("packages", packages);
            request.setAttribute("activeSubscription", servicePackageDAO.getActiveSubscription(user.getUserId()));
            request.setAttribute("wallet", walletDAO.getOrCreateWallet(user.getUserId()));
        } catch (Exception ignored) {
        }
        request.getRequestDispatcher("/jsp/service-packages.jsp").forward(request, response);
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
