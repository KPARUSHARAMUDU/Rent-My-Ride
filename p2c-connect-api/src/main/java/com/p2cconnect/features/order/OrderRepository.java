package com.p2cconnect.features.order;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface OrderRepository extends JpaRepository<OrderEntity, Long> {
    Page<OrderEntity> findByConsumerId(Long consumerId, Pageable pageable);
    Page<OrderEntity> findByFarmerId(Long farmerId, Pageable pageable);
}
