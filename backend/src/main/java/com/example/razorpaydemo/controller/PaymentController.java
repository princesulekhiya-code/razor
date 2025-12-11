package com.example.razorpaydemo.controller;

import java.util.HashMap;
import java.util.Map;

import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.example.razorpaydemo.config.RazorpayConfig;
import com.example.razorpaydemo.repository.OrderRepository;
import com.example.razorpaydemo.service.RazorpayService;
import com.example.razorpaydemo.util.SignatureUtils;

@RestController
@RequestMapping("/api/payments")
public class PaymentController {

    private final RazorpayService razorpayService;
    private final OrderRepository orderRepo;
    private final RazorpayConfig config;

    public PaymentController(RazorpayService razorpayService, OrderRepository orderRepo, RazorpayConfig config) {
        this.razorpayService = razorpayService;
        this.orderRepo = orderRepo;
        this.config = config;
    }

    @PostMapping("/create-order")
    public Map<String,Object> createOrder(@RequestBody Map<String,Object> request) throws Exception {
        int amount = (int) request.get("amount");
        Map<String, Object> order = new HashMap<>(razorpayService.createOrder(amount, "INR"));
        order.put("key", config.getKeyId());
        order.put("orderId", order.get("id"));
        return order;
    }

    @PostMapping("/verify")
    public Map<String,String> verify(@RequestBody Map<String,String> body) throws Exception {
        String data = body.get("razorpay_order_id") + "|" + body.get("razorpay_payment_id");

        String expected = SignatureUtils.calculateHMAC(data, config.getKeySecret());

        if (expected.equals(body.get("razorpay_signature"))) {
            return Map.of("status", "ok");
        }
        return Map.of("status", "failed");
    }
}
