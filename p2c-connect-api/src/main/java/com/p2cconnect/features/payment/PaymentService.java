package com.p2cconnect.features.payment;

import com.p2cconnect.exception.BadRequestException;
import com.p2cconnect.exception.ResourceNotFoundException;
import com.p2cconnect.features.order.OrderEntity;
import com.p2cconnect.features.order.OrderRepository;
import com.p2cconnect.features.payment.dto.CreatePaymentRequest;
import com.p2cconnect.features.payment.dto.PaymentDto;
import com.p2cconnect.features.payment.dto.VerifyPaymentRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class PaymentService {

    private final PaymentRepository paymentRepository;
    private final OrderRepository orderRepository;

    @Transactional
    public PaymentDto createPayment(CreatePaymentRequest request) {
        OrderEntity order = orderRepository.findById(request.getOrderId())
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        if (paymentRepository.findByOrderId(order.getId()).isPresent()) {
            throw new BadRequestException("Payment already initiated for this order");
        }

        PaymentEntity payment = new PaymentEntity();
        payment.setOrder(order);
        payment.setAmount(order.getTotalAmount());
        payment.setPaymentMethod(request.getPaymentMethod());
        payment.setStatus(PaymentEntity.Status.PENDING);
        
        // Integration with Razorpay will generate an order ID to save as transactionId here.
        // For now, it is a placeholder.

        payment = paymentRepository.save(payment);
        return mapToDto(payment);
    }

    @Transactional
    public PaymentDto verifyPayment(VerifyPaymentRequest request) {
        PaymentEntity payment = paymentRepository.findById(request.getPaymentId())
                .orElseThrow(() -> new ResourceNotFoundException("Payment not found"));

        // Placeholder for signature verification (Razorpay logic goes here)
        boolean isSignatureValid = true; // Replace with actual verification

        if (isSignatureValid) {
            payment.setStatus(PaymentEntity.Status.SUCCESS);
            payment.setTransactionId(request.getProviderTransactionId());
            paymentRepository.save(payment);

            OrderEntity order = payment.getOrder();
            order.setStatus(OrderEntity.Status.CONFIRMED);
            orderRepository.save(order);

            return mapToDto(payment);
        } else {
            payment.setStatus(PaymentEntity.Status.FAILED);
            paymentRepository.save(payment);
            throw new BadRequestException("Payment verification failed");
        }
    }

    private PaymentDto mapToDto(PaymentEntity payment) {
        return PaymentDto.builder()
                .id(payment.getId())
                .orderId(payment.getOrder().getId())
                .amount(payment.getAmount())
                .paymentMethod(payment.getPaymentMethod())
                .transactionId(payment.getTransactionId())
                .status(payment.getStatus().name())
                .createdAt(payment.getCreatedAt())
                .build();
    }
}
