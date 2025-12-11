package com.example.razorpaydemo.service;

import com.example.razorpaydemo.config.RazorpayConfig;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.stereotype.Service;

import java.net.URI;
import java.net.http.*;
import java.util.Base64;
import java.util.Map;

@Service
public class RazorpayService {

    private final RazorpayConfig config;
    private final ObjectMapper mapper = new ObjectMapper();

    public RazorpayService(RazorpayConfig config) {
        this.config = config;
    }

    public Map<String,Object> createOrder(int amount, String currency) throws Exception {

        String auth = config.getKeyId() + ":" + config.getKeySecret();
        String encoded = Base64.getEncoder().encodeToString(auth.getBytes());

        HttpClient client = HttpClient.newHttpClient();

        Map<String,Object> body = Map.of(
                "amount", amount,
                "currency", currency,
                "payment_capture", 1
        );

        HttpRequest request = HttpRequest.newBuilder()
                .uri(new URI("https://api.razorpay.com/v1/orders"))
                .header("Authorization", "Basic " + encoded)
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(mapper.writeValueAsString(body)))
                .build();

        HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());

        return mapper.readValue(response.body(), Map.class);
    }
}
