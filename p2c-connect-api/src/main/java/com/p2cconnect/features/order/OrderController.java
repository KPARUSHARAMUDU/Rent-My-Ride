package com.p2cconnect.features.order;

import com.p2cconnect.common.dto.ApiResponse;
import com.p2cconnect.common.dto.PagedResponse;
import com.p2cconnect.features.order.dto.CreateOrderRequest;
import com.p2cconnect.features.order.dto.OrderDetailDto;
import com.p2cconnect.features.order.dto.OrderDto;
import com.p2cconnect.features.user.UserEntity;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    @PostMapping
    public ResponseEntity<ApiResponse<OrderDetailDto>> createOrder(@RequestBody CreateOrderRequest request) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        UserEntity user = (UserEntity) auth.getPrincipal();
        
        return ResponseEntity.ok(ApiResponse.success("Order created successfully", orderService.createOrder(user.getId(), request)));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<PagedResponse<OrderDto>>> getConsumerOrders(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        UserEntity user = (UserEntity) auth.getPrincipal();
        
        return ResponseEntity.ok(ApiResponse.success(orderService.getConsumerOrders(user.getId(), page, size)));
    }

    @GetMapping("/farmer")
    public ResponseEntity<ApiResponse<PagedResponse<OrderDto>>> getFarmerOrders(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        UserEntity user = (UserEntity) auth.getPrincipal();
        
        return ResponseEntity.ok(ApiResponse.success(orderService.getFarmerOrders(user.getId(), page, size)));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<OrderDetailDto>> getOrderDetails(@PathVariable Long id) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        UserEntity user = (UserEntity) auth.getPrincipal();
        
        return ResponseEntity.ok(ApiResponse.success(orderService.getOrderDetails(id, user.getId())));
    }

    @PutMapping("/{id}/status")
    public ResponseEntity<ApiResponse<OrderDto>> updateOrderStatus(@PathVariable Long id, @RequestBody Map<String, String> body) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        UserEntity user = (UserEntity) auth.getPrincipal();
        
        String status = body.get("status");
        return ResponseEntity.ok(ApiResponse.success("Status updated", orderService.updateOrderStatus(id, user.getId(), status)));
    }
}
