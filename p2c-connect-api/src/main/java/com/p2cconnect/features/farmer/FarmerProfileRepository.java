package com.p2cconnect.features.farmer;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface FarmerProfileRepository extends JpaRepository<FarmerProfileEntity, Long> {
    Optional<FarmerProfileEntity> findByUserId(Long userId);
}
