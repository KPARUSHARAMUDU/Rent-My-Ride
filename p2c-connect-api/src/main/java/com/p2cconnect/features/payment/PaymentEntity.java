package com.p2cconnect.features.payment;

import com.p2cconnect.common.entity.BaseEntity;
import com.p2cconnect.features.order.OrderEntity;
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
@Table(name = "payments")
@Getter
@Setter
@NoArgsConstructor
public class PaymentEntity extends BaseEntity {

    public enum Status {
        PENDING, SUCCESS, FAILED
    }

    @OneToOne
    @JoinColumn(name = "order_id", nullable = false)
    private OrderEntity order;

    private BigDecimal amount;
    private String paymentMethod;
    private String transactionId; // e.g., from Razorpay

    @Enumerated(EnumType.STRING)
    private Status status = Status.PENDING;
}
