package com.p2cconnect.features.product.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductDto {
    private Long id;
    private String name;
    private BigDecimal pricePerUnit;
    private String unit;
    private String primaryImageUrl;
    private String farmerName;
    private boolean isAvailable;
}
