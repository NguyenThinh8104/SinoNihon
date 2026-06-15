package utils;

public final class VNPayConfig {
    public static String vnp_PayUrl = "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html";
    public static String vnp_TmnCode = "CGXZLS0Z";
    public static String secretKey = "XNBCJFAKAZQSGTARRLGCHVZWCIOIGSHN";
    public static String vnp_ApiUrl = "https://sandbox.vnpayment.vn/merchant_webapi/api/transaction";

    public static final String VERSION = "2.1.0";
    public static final String COMMAND = "pay";
    public static final String ORDER_TYPE = "other";
    public static final String CURR_CODE = "VND";
    public static final String LOCALE = "vn";
    public static final String BANK_CODE = "VNBANK";

    private VNPayConfig() {
    }
}
