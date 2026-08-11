package com.p2cconnect.features.product;

import com.p2cconnect.common.dto.PagedResponse;
import com.p2cconnect.exception.ResourceNotFoundException;
import com.p2cconnect.features.category.CategoryEntity;
import com.p2cconnect.features.category.CategoryRepository;
import com.p2cconnect.features.product.dto.CreateProductRequest;
import com.p2cconnect.features.product.dto.ProductDetailDto;
import com.p2cconnect.features.product.dto.ProductDto;
import com.p2cconnect.features.product.dto.UpdateProductRequest;
import com.p2cconnect.features.user.UserEntity;
import com.p2cconnect.features.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ProductService {

    private final ProductRepository productRepository;
    private final ProductImageRepository productImageRepository;
    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;

    @Transactional
    public ProductDetailDto createProduct(Long farmerId, CreateProductRequest request) {
        UserEntity farmer = userRepository.findById(farmerId)
                .orElseThrow(() -> new ResourceNotFoundException("Farmer not found"));

        CategoryEntity category = null;
        if (request.getCategoryId() != null) {
            category = categoryRepository.findById(request.getCategoryId())
                    .orElseThrow(() -> new ResourceNotFoundException("Category not found"));
        }

        ProductEntity product = new ProductEntity();
        product.setFarmer(farmer);
        product.setCategory(category);
        product.setName(request.getName());
        product.setDescription(request.getDescription());
        product.setPricePerUnit(request.getPricePerUnit());
        product.setUnit(ProductEntity.Unit.valueOf(request.getUnit().toUpperCase()));
        product.setMinOrderQty(request.getMinOrderQty());
        product.setStockQuantity(request.getStockQuantity());
        product.setOrganic(request.isOrganic());
        product.setHarvestDate(request.getHarvestDate());
        product.setExpiryDate(request.getExpiryDate());

        product = productRepository.save(product);

        if (request.getImageUrls() != null && !request.getImageUrls().isEmpty()) {
            int order = 0;
            for (String url : request.getImageUrls()) {
                ProductImageEntity image = new ProductImageEntity();
                image.setProductId(product.getId());
                image.setImageUrl(url);
                image.setPrimary(order == 0);
                image.setSortOrder(order++);
                productImageRepository.save(image);
            }
        }

        return getProductDetails(product.getId());
    }

    public PagedResponse<ProductDto> getAvailableProducts(int page, int size) {
        Pageable pageable = PageRequest.of(page, size);
        Page<ProductEntity> products = productRepository.findByIsAvailableTrue(pageable);
        return mapToPagedResponse(products);
    }

    public ProductDetailDto getProductDetails(Long productId) {
        ProductEntity product = productRepository.findById(productId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));
        List<ProductImageEntity> images = productImageRepository.findByProductId(productId);
        
        return mapToDetailDto(product, images);
    }

    @Transactional
    public ProductDetailDto updateProduct(Long productId, Long farmerId, UpdateProductRequest request) {
        ProductEntity product = productRepository.findById(productId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));

        if (!product.getFarmer().getId().equals(farmerId)) {
            throw new RuntimeException("Unauthorized to update this product");
        }

        if (request.getName() != null) product.setName(request.getName());
        if (request.getDescription() != null) product.setDescription(request.getDescription());
        if (request.getPricePerUnit() != null) product.setPricePerUnit(request.getPricePerUnit());
        if (request.getStockQuantity() != null) product.setStockQuantity(request.getStockQuantity());
        if (request.getIsAvailable() != null) product.setAvailable(request.getIsAvailable());

        productRepository.save(product);
        return getProductDetails(productId);
    }

    @Transactional
    public void deleteProduct(Long productId, Long farmerId) {
        ProductEntity product = productRepository.findById(productId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));

        if (!product.getFarmer().getId().equals(farmerId)) {
            throw new RuntimeException("Unauthorized to delete this product");
        }

        productImageRepository.deleteByProductId(productId);
        productRepository.delete(product);
    }

    public PagedResponse<ProductDto> searchProducts(String keyword, int page, int size) {
        Pageable pageable = PageRequest.of(page, size);
        Page<ProductEntity> products = productRepository.searchProducts(keyword, pageable);
        return mapToPagedResponse(products);
    }

    public PagedResponse<ProductDto> getProductsByFarmer(Long farmerId, int page, int size) {
        Pageable pageable = PageRequest.of(page, size);
        Page<ProductEntity> products = productRepository.findByFarmerId(farmerId, pageable);
        return mapToPagedResponse(products);
    }

    private ProductDto mapToDto(ProductEntity product) {
        List<ProductImageEntity> images = productImageRepository.findByProductId(product.getId());
        String primaryImageUrl = images.stream()
                .filter(ProductImageEntity::isPrimary)
                .map(ProductImageEntity::getImageUrl)
                .findFirst()
                .orElse(images.isEmpty() ? null : images.get(0).getImageUrl());

        return ProductDto.builder()
                .id(product.getId())
                .name(product.getName())
                .pricePerUnit(product.getPricePerUnit())
                .unit(product.getUnit().name())
                .primaryImageUrl(primaryImageUrl)
                .farmerName(product.getFarmer().getFullName())
                .isAvailable(product.isAvailable())
                .build();
    }

    private ProductDetailDto mapToDetailDto(ProductEntity product, List<ProductImageEntity> images) {
        List<String> imageUrls = images.stream().map(ProductImageEntity::getImageUrl).collect(Collectors.toList());
        return ProductDetailDto.builder()
                .id(product.getId())
                .name(product.getName())
                .description(product.getDescription())
                .pricePerUnit(product.getPricePerUnit())
                .unit(product.getUnit().name())
                .minOrderQty(product.getMinOrderQty())
                .stockQuantity(product.getStockQuantity())
                .isOrganic(product.isOrganic())
                .harvestDate(product.getHarvestDate())
                .expiryDate(product.getExpiryDate())
                .isAvailable(product.isAvailable())
                .farmerId(product.getFarmer().getId())
                .farmerName(product.getFarmer().getFullName())
                .categoryId(product.getCategory() != null ? product.getCategory().getId() : null)
                .imageUrls(imageUrls)
                .build();
    }

    private PagedResponse<ProductDto> mapToPagedResponse(Page<ProductEntity> page) {
        List<ProductDto> content = page.getContent().stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
        
        return PagedResponse.<ProductDto>builder()
                .content(content)
                .page(page.getNumber())
                .size(page.getSize())
                .totalElements(page.getTotalElements())
                .totalPages(page.getTotalPages())
                .last(page.isLast())
                .build();
    }
}
