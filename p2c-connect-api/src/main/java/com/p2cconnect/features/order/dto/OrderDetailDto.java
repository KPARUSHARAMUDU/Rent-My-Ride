package com.p2cconnect.features.order.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OrderDetailDto {
    private Long id;
    private Long farmerId;
    private String farmerName;
    private Long consumerId;
    private String consumerName;
    private BigDecimal totalAmount;
    private String status;
    private String shippingAddress;
    private String contactPhone;
    private LocalDateTime createdAt;
    private List<OrderItemDto> items;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class OrderItemDto {
        private Long productId;
        private String productName;
        private BigDecimal quantity;
        private BigDecimal pricePerUnit;
        private BigDecimal totalPrice;
    }
}
