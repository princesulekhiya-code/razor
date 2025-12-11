$base = "C:\Users\USER\razorpay-project\backend"

# Create folders
$dirs = @(
  "src\main\java\com\example\razorpaydemo\controller",
  "src\main\java\com\example\razorpaydemo\service",
  "src\main\java\com\example\razorpaydemo\model",
  "src\main\java\com\example\razorpaydemo\repository",
  "src\main\java\com\example\razorpaydemo\config",
  "src\main\java\com\example\razorpaydemo\util",
  "src\main\resources"
)
foreach ($d in $dirs) {
  New-Item -Path (Join-Path $base $d) -ItemType Directory -Force | Out-Null
}

# pom.xml
@"
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
  <modelVersion>4.0.0</modelVersion>
  <groupId>com.example</groupId>
  <artifactId>razorpaydemo</artifactId>
  <version>0.0.1-SNAPSHOT</version>
  <packaging>jar</packaging>

  <parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>3.1.4</version>
  </parent>

  <properties>
    <java.version>17</java.version>
  </properties>

  <dependencies>
    <dependency>
      <groupId>org.springframework.boot</groupId>
      <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    <dependency>
      <groupId>org.springframework.boot</groupId>
      <artifactId>spring-boot-starter-data-jpa</artifactId>
    </dependency>
    <dependency>
      <groupId>mysql</groupId>
      <artifactId>mysql-connector-j</artifactId>
      <scope>runtime</scope>
    </dependency>
    <dependency>
      <groupId>commons-codec</groupId>
      <artifactId>commons-codec</artifactId>
    </dependency>
  </dependencies>

  <build>
    <plugins>
      <plugin>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-maven-plugin</artifactId>
      </plugin>
    </plugins>
  </build>
</project>
"@ | Set-Content "$base\pom.xml" -Encoding UTF8

# Application class
@"
package com.example.razorpaydemo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class RazorpayDemoApplication {
    public static void main(String[] args) {
        SpringApplication.run(RazorpayDemoApplication.class, args);
    }
}
"@ | Set-Content "$base\src\main\java\com\example\razorpaydemo\RazorpayDemoApplication.java"

# Application.properties
@"
spring.datasource.url=jdbc:mysql://localhost:3306/razorpay_demo?useSSL=false
spring.datasource.username=root
spring.datasource.password=1234
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true

razorpay.key_id=rzp_test_1234567890
razorpay.key_secret=test_secret_123

server.port=8080
"@ | Set-Content "$base\src\main\resources\application.properties"

# RazorpayConfig
@"
package com.example.razorpaydemo.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Component
@ConfigurationProperties(prefix = "razorpay")
public class RazorpayConfig {
    private String keyId;
    private String keySecret;

    public String getKeyId() { return keyId; }
    public void setKeyId(String keyId) { this.keyId = keyId; }

    public String getKeySecret() { return keySecret; }
    public void setKeySecret(String keySecret) { this.keySecret = keySecret; }
}
"@ | Set-Content "$base\src\main\java\com\example\razorpaydemo\config\RazorpayConfig.java"

# OrderEntity
@"
package com.example.razorpaydemo.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "orders")
public class OrderEntity {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String razorpayOrderId;
    private String razorpayPaymentId;
    private String razorpaySignature;
    private Integer amount;
    private String currency;
    private String status;
    private LocalDateTime createdAt = LocalDateTime.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getRazorpayOrderId() { return razorpayOrderId; }
    public void setRazorpayOrderId(String razorpayOrderId) { this.razorpayOrderId = razorpayOrderId; }

    public String getRazorpayPaymentId() { return razorpayPaymentId; }
    public void setRazorpayPaymentId(String razorpayPaymentId) { this.razorpayPaymentId = razorpayPaymentId; }

    public String getRazorpaySignature() { return razorpaySignature; }
    public void setRazorpaySignature(String razorpaySignature) { this.razorpaySignature = razorpaySignature; }

    public Integer getAmount() { return amount; }
    public void setAmount(Integer amount) { this.amount = amount; }

    public String getCurrency() { return currency; }
    public void setCurrency(String currency) { this.currency = currency; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
"@ | Set-Content "$base\src\main\java\com\example\razorpaydemo\model\OrderEntity.java"

# Repository
@"
package com.example.razorpaydemo.repository;

import com.example.razorpaydemo.model.OrderEntity;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface OrderRepository extends JpaRepository<OrderEntity, Long> {
    Optional<OrderEntity> findByRazorpayOrderId(String razorpayOrderId);
}
"@ | Set-Content "$base\src\main\java\com\example\razorpaydemo\repository\OrderRepository.java"

# SignatureUtils
@"
package com.example.razorpaydemo.util;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import org.apache.commons.codec.binary.Hex;

public class SignatureUtils {

    public static String calculateHMAC(String data, String key) throws Exception {
        Mac sha256 = Mac.getInstance("HmacSHA256");
        SecretKeySpec secretKey = new SecretKeySpec(key.getBytes(), "HmacSHA256");
        sha256.init(secretKey);
        return Hex.encodeHexString(sha256.doFinal(data.getBytes()));
    }
}
"@ | Set-Content "$base\src\main\java\com\example\razorpaydemo\util\SignatureUtils.java"

# RazorpayService
@"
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
"@ | Set-Content "$base\src\main\java\com\example\razorpaydemo\service\RazorpayService.java"

# Controller
@"
package com.example.razorpaydemo.controller;

import com.example.razorpaydemo.config.RazorpayConfig;
import com.example.razorpaydemo.model.OrderEntity;
import com.example.razorpaydemo.repository.OrderRepository;
import com.example.razorpaydemo.service.RazorpayService;
import com.example.razorpaydemo.util.SignatureUtils;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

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
        return razorpayService.createOrder(amount, "INR");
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
"@ | Set-Content "$base\src\main\java\com\example\razorpaydemo\controller\PaymentController.java"

