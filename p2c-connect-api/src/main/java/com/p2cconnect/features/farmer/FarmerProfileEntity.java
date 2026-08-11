package com.p2cconnect.features.farmer;

import com.p2cconnect.common.entity.BaseEntity;
import com.p2cconnect.features.user.UserEntity;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;

@Entity
@Table(name = "farmer_profiles")
@Getter
@Setter
@NoArgsConstructor
public class FarmerProfileEntity extends BaseEntity {

    public enum FarmingType {
        ORGANIC, CONVENTIONAL, MIXED
    }

    @OneToOne
    @JoinColumn(name = "user_id", nullable = false)
    private UserEntity user;

    private String farmName;
    private BigDecimal farmSizeAcres;

    @Enumerated(EnumType.STRING)
    private FarmingType farmingType;

    private String description;
    
    private BigDecimal rating = BigDecimal.ZERO;
    private Integer totalReviews = 0;
}
