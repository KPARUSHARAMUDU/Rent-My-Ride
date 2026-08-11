package com.p2cconnect.features.order;

import com.p2cconnect.common.dto.PagedResponse;
import com.p2cconnect.exception.BadRequestException;
import com.p2cconnect.exception.ResourceNotFoundException;
import com.p2cconnect.features.order.dto.CreateOrderRequest;
import com.p2cconnect.features.order.dto.OrderDetailDto;
import com.p2cconnect.features.order.dto.OrderDto;
import com.p2cconnect.features.order.dto.OrderItemRequest;
import com.p2cconnect.features.product.ProductEntity;
import com.p2cconnect.features.product.ProductRepository;
import com.p2cconnect.features.user.UserEntity;
import com.p2cconnect.features.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository orderRepository;
    private final OrderItemRepository orderItemRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;

    @Transactional
    public OrderDetailDto createOrder(Long consumerId, CreateOrderRequest request) {
        UserEntity consumer = userRepository.findById(consumerId)
                .orElseThrow(() -> new ResourceNotFoundException("Consumer not found"));

        if (request.getItems().isEmpty()) {
            throw new BadRequestException("Order must contain at least one item");
        }

        // Group items by farmer ID to validate all items belong to same farmer
        List<ProductEntity> products = new ArrayList<>();
        Long farmerId = null;
        BigDecimal totalAmount = BigDecimal.ZERO;

        for (OrderItemRequest itemReq : request.getItems()) {
            ProductEntity product = productRepository.findById(itemReq.getProductId())
                    .orElseThrow(() -> new ResourceNotFoundException("Product not found: " + itemReq.getProductId()));
            
            if (farmerId == null) {
                farmerId = product.getFarmer().getId();
            } else if (!farmerId.equals(product.getFarmer().getId())) {
                throw new BadRequestException("All items in an order must be from the same farmer");
            }
            
            if (product.getStockQuantity().compareTo(itemReq.getQuantity()) < 0) {
                throw new BadRequestException("Insufficient stock for product: " + product.getName());
            }
            
            products.add(product);
            totalAmount = totalAmount.add(product.getPricePerUnit().multiply(itemReq.getQuantity()));
        }

        UserEntity farmer = userRepository.findById(farmerId)
                .orElseThrow(() -> new ResourceNotFoundException("Farmer not found"));

        OrderEntity order = new OrderEntity();
        order.setConsumer(consumer);
        order.setFarmer(farmer);
        order.setTotalAmount(totalAmount);
        order.setShippingAddress(request.getShippingAddress());
        order.setContactPhone(request.getContactPhone());
        order = orderRepository.save(order);

        List<OrderItemEntity> savedItems = new ArrayList<>();
        for (int i = 0; i < request.getItems().size(); i++) {
            OrderItemRequest itemReq = request.getItems().get(i);
            ProductEntity product = products.get(i);
            
            // Deduct stock
            product.setStockQuantity(product.getStockQuantity().subtract(itemReq.getQuantity()));
            productRepository.save(product);

            OrderItemEntity orderItem = new OrderItemEntity();
            orderItem.setOrder(order);
            orderItem.setProduct(product);
            orderItem.setQuantity(itemReq.getQuantity());
            orderItem.setPricePerUnit(product.getPricePerUnit());
            orderItem.setTotalPrice(product.getPricePerUnit().multiply(itemReq.getQuantity()));
            
            savedItems.add(orderItemRepository.save(orderItem));
        }

        return mapToDetailDto(order, savedItems);
    }

    public PagedResponse<OrderDto> getConsumerOrders(Long consumerId, int page, int size) {
        Pageable pageable = PageRequest.of(page, size);
        Page<OrderEntity> orders = orderRepository.findByConsumerId(consumerId, pageable);
        return mapToPagedResponse(orders);
    }

    public PagedResponse<OrderDto> getFarmerOrders(Long farmerId, int page, int size) {
        Pageable pageable = PageRequest.of(page, size);
        Page<OrderEntity> orders = orderRepository.findByFarmerId(farmerId, pageable);
        return mapToPagedResponse(orders);
    }

    public OrderDetailDto getOrderDetails(Long orderId, Long userId) {
        OrderEntity order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));
                
        if (!order.getConsumer().getId().equals(userId) && !order.getFarmer().getId().equals(userId)) {
            throw new RuntimeException("Unauthorized to view this order");
        }

        List<OrderItemEntity> items = orderItemRepository.findByOrderId(orderId);
        return mapToDetailDto(order, items);
    }

    @Transactional
    public OrderDto updateOrderStatus(Long orderId, Long farmerId, String status) {
        OrderEntity order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        if (!order.getFarmer().getId().equals(farmerId)) {
            throw new RuntimeException("Unauthorized to update this order");
        }

        try {
            order.setStatus(OrderEntity.Status.valueOf(status.toUpperCase()));
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("Invalid status");
        }

        order = orderRepository.save(order);
        return mapToDto(order);
    }

    private OrderDto mapToDto(OrderEntity order) {
        return OrderDto.builder()
                .id(order.getId())
                .farmerName(order.getFarmer().getFullName())
                .consumerName(order.getConsumer().getFullName())
                .totalAmount(order.getTotalAmount())
                .status(order.getStatus().name())
                .createdAt(order.getCreatedAt())
                .build();
    }

    private OrderDetailDto mapToDetailDto(OrderEntity order, List<OrderItemEntity> items) {
        List<OrderDetailDto.OrderItemDto> itemDtos = items.stream().map(item -> 
            OrderDetailDto.OrderItemDto.builder()
                .productId(item.getProduct().getId())
                .productName(item.getProduct().getName())
                .quantity(item.getQuantity())
                .pricePerUnit(item.getPricePerUnit())
                .totalPrice(item.getTotalPrice())
                .build()
        ).collect(Collectors.toList());

        return OrderDetailDto.builder()
                .id(order.getId())
                .farmerId(order.getFarmer().getId())
                .farmerName(order.getFarmer().getFullName())
                .consumerId(order.getConsumer().getId())
                .consumerName(order.getConsumer().getFullName())
                .totalAmount(order.getTotalAmount())
                .status(order.getStatus().name())
                .shippingAddress(order.getShippingAddress())
                .contactPhone(order.getContactPhone())
                .createdAt(order.getCreatedAt())
                .items(itemDtos)
                .build();
    }

    private PagedResponse<OrderDto> mapToPagedResponse(Page<OrderEntity> page) {
        List<OrderDto> content = page.getContent().stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
        
        return PagedResponse.<OrderDto>builder()
                .content(content)
                .page(page.getNumber())
                .size(page.getSize())
                .totalElements(page.getTotalElements())
                .totalPages(page.getTotalPages())
                .last(page.isLast())
                .build();
    }
}
