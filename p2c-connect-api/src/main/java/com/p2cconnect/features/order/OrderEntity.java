package com.p2cconnect.features.order;

import com.p2cconnect.common.entity.BaseEntity;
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

@Entity
@Table(name = "orders")
@Getter
@Setter
@NoArgsConstructor
public class OrderEntity extends BaseEntity {

    public enum Status {
        PENDING, CONFIRMED, SHIPPED, DELIVERED, CANCELLED
    }

    @ManyToOne
    @JoinColumn(name = "consumer_id", nullable = false)
    private UserEntity consumer;

    @ManyToOne
    @JoinColumn(name = "farmer_id", nullable = false)
    private UserEntity farmer;

    private BigDecimal totalAmount;
    
    @Enumerated(EnumType.STRING)
    private Status status = Status.PENDING;

    private String shippingAddress;
    private String contactPhone;
}
