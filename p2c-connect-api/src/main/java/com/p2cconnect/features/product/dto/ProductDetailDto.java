package com.p2cconnect.features.product.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductDetailDto {
    private Long id;
    private String name;
    private String description;
    private BigDecimal pricePerUnit;
    private String unit;
    private BigDecimal minOrderQty;
    private BigDecimal stockQuantity;
    private boolean isOrganic;
    private LocalDate harvestDate;
    private LocalDate expiryDate;
    private boolean isAvailable;
    private Long farmerId;
    private String farmerName;
    private Long categoryId;
    private List<String> imageUrls;
}
