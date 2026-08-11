package com.p2cconnect.features.product;

import com.p2cconnect.common.entity.BaseEntity;
import com.p2cconnect.features.category.CategoryEntity;
import com.p2cconnect.features.user.UserEntity;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDate;

@Entity
@Table(name = "products")
@Getter
@Setter
@NoArgsConstructor
public class ProductEntity extends BaseEntity {

    public enum Unit {
        KG, GRAM, QUINTAL, DOZEN, PIECE, LITRE
    }

    @ManyToOne
    @JoinColumn(name = "farmer_id", nullable = false)
    private UserEntity farmer;

    @ManyToOne
    @JoinColumn(name = "category_id")
    private CategoryEntity category;

    private String name;
    private String description;
    private BigDecimal pricePerUnit;

    @Enumerated(EnumType.STRING)
    private Unit unit;

    private BigDecimal minOrderQty;
    private BigDecimal stockQuantity;

    private boolean isOrganic;
    private LocalDate harvestDate;
    private LocalDate expiryDate;
    private boolean isAvailable = true;
}
