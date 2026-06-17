package com.lab.controller;

import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/api/create-payment")
public class PaymentServlet extends HttpServlet {

    // Replace with your own ToyyibPay sandbox credentials
    private static final String TOYYIBPAY_SECRET   = "8l5qjnzl-vlne-b8ys-ada8-zq84j4lmbppo";
    private static final String TOYYIBPAY_CATEGORY = "hvko0g5e";
    private static final String TOYYIBPAY_URL      = "https://dev.toyyibpay.com/index.php/api/createBill";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/payment.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Read orderId and totalSen from plain form parameters
        String orderId        = request.getParameter("orderId");
        String totalAmountSen = request.getParameter("totalSen");

        // Fallback defaults if parameters are missing
        if (orderId == null || orderId.isEmpty())        orderId        = "ORD-00000";
        if (totalAmountSen == null || totalAmountSen.isEmpty()) totalAmountSen = "10000"; // RM 100

        String returnUrl = request.getScheme() + "://" + request.getServerName()
                + ":" + request.getServerPort()
                + request.getContextPath() + "/receipt.jsp";

        String callbackUrl = request.getScheme() + "://" + request.getServerName()
                + ":" + request.getServerPort()
                + request.getContextPath() + "/api/callback";

        String formData = "userSecretKey="    + TOYYIBPAY_SECRET
                + "&categoryCode="             + TOYYIBPAY_CATEGORY
                + "&billName="                 + URLEncoder.encode("Raia Hotel Room Booking", "UTF-8")
                + "&billDescription="          + URLEncoder.encode("Payment for " + orderId, "UTF-8")
                + "&billPriceSetting=1"
                + "&billPayorInfo=1"
                + "&billAmount="               + totalAmountSen
                + "&billReturnUrl="            + URLEncoder.encode(returnUrl, "UTF-8")
                + "&billCallbackUrl="          + URLEncoder.encode(callbackUrl, "UTF-8")
                + "&billExternalReferenceNo="  + URLEncoder.encode(orderId, "UTF-8")
                + "&billTo="                   + URLEncoder.encode("Valued Guest", "UTF-8")
                + "&billEmail=guest@raiahotel.com"
                + "&billPhone=0123456789";

        HttpClient client = HttpClient.newHttpClient();
        HttpRequest toyyibRequest = HttpRequest.newBuilder()
                .uri(URI.create(TOYYIBPAY_URL))
                .header("Content-Type", "application/x-www-form-urlencoded")
                .POST(HttpRequest.BodyPublishers.ofString(formData))
                .build();

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        try {
            HttpResponse<String> toyyibResponse = client.send(toyyibRequest,
                    HttpResponse.BodyHandlers.ofString());
            String responseBody = toyyibResponse.body();

            if (responseBody != null && responseBody.contains("BillCode")) {
                String billCode   = responseBody.split("\"BillCode\":\"")[1].split("\"")[0];
                String paymentUrl = "https://dev.toyyibpay.com/" + billCode;
                response.getWriter().write("{\"paymentUrl\": \"" + paymentUrl + "\"}");
            } else {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"error\": \"ToyyibPay rejected the request. Check your credentials.\"}");
            }
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"error\": \"Server interrupted: " + e.getMessage() + "\"}");
        }
    }

    @Override
    public String getServletInfo() {
        return "Payment Servlet - creates a ToyyibPay bill and returns the payment URL";
    }
}