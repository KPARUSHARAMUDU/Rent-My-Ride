package com.p2cconnect.features.order.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OrderDto {
    private Long id;
    private String farmerName;
    private String consumerName;
    private BigDecimal totalAmount;
    private String status;
    private LocalDateTime createdAt;
}
