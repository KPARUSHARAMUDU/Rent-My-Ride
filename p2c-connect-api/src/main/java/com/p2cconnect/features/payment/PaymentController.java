package com.p2cconnect.features.payment;

import com.p2cconnect.common.dto.ApiResponse;
import com.p2cconnect.features.payment.dto.CreatePaymentRequest;
import com.p2cconnect.features.payment.dto.PaymentDto;
import com.p2cconnect.features.payment.dto.VerifyPaymentRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/payments")
@RequiredArgsConstructor
public class PaymentController {

    private final PaymentService paymentService;

    @PostMapping("/create")
    public ResponseEntity<ApiResponse<PaymentDto>> createPayment(@RequestBody CreatePaymentRequest request) {
        return ResponseEntity.ok(ApiResponse.success("Payment initiated", paymentService.createPayment(request)));
    }

    @PostMapping("/verify")
    public ResponseEntity<ApiResponse<PaymentDto>> verifyPayment(@RequestBody VerifyPaymentRequest request) {
        return ResponseEntity.ok(ApiResponse.success("Payment verified", paymentService.verifyPayment(request)));
    }
}
