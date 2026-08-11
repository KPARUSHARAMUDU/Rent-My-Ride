package com.p2cconnect.features.product;

import com.p2cconnect.common.entity.BaseEntity;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "product_images")
@Getter
@Setter
@NoArgsConstructor
public class ProductImageEntity extends BaseEntity {

    private Long productId;
    private String imageUrl;
    private boolean isPrimary;
    private Integer sortOrder;
}
