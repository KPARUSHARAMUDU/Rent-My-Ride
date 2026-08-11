package com.p2cconnect.features.payment.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VerifyPaymentRequest {
    private Long paymentId;
    private String providerOrderId;
    private String providerTransactionId;
    private String signature;
}
