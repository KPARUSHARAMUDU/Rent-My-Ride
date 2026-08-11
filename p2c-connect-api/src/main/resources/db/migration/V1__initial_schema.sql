-- ============================================================
-- P2C Connect - Initial Database Schema
-- ============================================================

-- -----------------------------------------------------------
-- 1. USERS TABLE
-- -----------------------------------------------------------
CREATE TABLE users (
    id              BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name       VARCHAR(100)        NOT NULL,
    email           VARCHAR(150)        NOT NULL,
    phone           VARCHAR(15)         NOT NULL,
    password_hash   VARCHAR(255)        NOT NULL,
    role            ENUM('FARMER', 'CONSUMER', 'ADMIN') NOT NULL DEFAULT 'CONSUMER',
    profile_image   VARCHAR(500)        NULL,
    address_line1   VARCHAR(255)        NULL,
    address_line2   VARCHAR(255)        NULL,
    city            VARCHAR(100)        NULL,
    state           VARCHAR(100)        NULL,
    pincode         VARCHAR(10)         NULL,
    latitude        DECIMAL(10, 8)      NULL,
    longitude       DECIMAL(11, 8)      NULL,
    is_verified     BOOLEAN             NOT NULL DEFAULT FALSE,
    is_active       BOOLEAN             NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uk_users_email UNIQUE (email),
    CONSTRAINT uk_users_phone UNIQUE (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_city ON users(city);
CREATE INDEX idx_users_is_active ON users(is_active);

-- -----------------------------------------------------------
-- 2. FARMER PROFILES TABLE
-- -----------------------------------------------------------
CREATE TABLE farmer_profiles (
    id              BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id         BIGINT UNSIGNED     NOT NULL,
    farm_name       VARCHAR(200)        NOT NULL,
    farm_size_acres DECIMAL(10, 2)      NULL,
    farming_type    ENUM('ORGANIC', 'CONVENTIONAL', 'HYDROPONIC', 'MIXED') NOT NULL DEFAULT 'CONVENTIONAL',
    description     TEXT                NULL,
    rating          DECIMAL(3, 2)       NOT NULL DEFAULT 0.00,
    total_reviews   INT UNSIGNED        NOT NULL DEFAULT 0,
    created_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_farmer_profiles_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uk_farmer_profiles_user UNIQUE (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------
-- 3. CATEGORIES TABLE
-- -----------------------------------------------------------
CREATE TABLE categories (
    id              BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(100)        NOT NULL,
    description     VARCHAR(500)        NULL,
    image_url       VARCHAR(500)        NULL,
    parent_id       BIGINT UNSIGNED     NULL,
    is_active       BOOLEAN             NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_categories_parent FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_categories_parent ON categories(parent_id);
CREATE INDEX idx_categories_is_active ON categories(is_active);

-- -----------------------------------------------------------
-- 4. PRODUCTS TABLE
-- -----------------------------------------------------------
CREATE TABLE products (
    id              BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    farmer_id       BIGINT UNSIGNED     NOT NULL,
    category_id     BIGINT UNSIGNED     NOT NULL,
    name            VARCHAR(200)        NOT NULL,
    description     TEXT                NULL,
    price_per_unit  DECIMAL(10, 2)      NOT NULL,
    unit            ENUM('KG', 'GRAM', 'LITRE', 'ML', 'PIECE', 'DOZEN', 'QUINTAL', 'TON') NOT NULL DEFAULT 'KG',
    min_order_qty   DECIMAL(10, 2)      NOT NULL DEFAULT 1.00,
    stock_quantity  DECIMAL(10, 2)      NOT NULL DEFAULT 0.00,
    is_organic      BOOLEAN             NOT NULL DEFAULT FALSE,
    harvest_date    DATE                NULL,
    expiry_date     DATE                NULL,
    is_available    BOOLEAN             NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_products_farmer FOREIGN KEY (farmer_id) REFERENCES farmer_profiles(id) ON DELETE CASCADE,
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT,

    FULLTEXT INDEX ft_products_name_desc (name, description)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_products_farmer ON products(farmer_id);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_is_available ON products(is_available);
CREATE INDEX idx_products_is_organic ON products(is_organic);
CREATE INDEX idx_products_price ON products(price_per_unit);
CREATE INDEX idx_products_farmer_available ON products(farmer_id, is_available);
CREATE INDEX idx_products_category_available ON products(category_id, is_available);

-- -----------------------------------------------------------
-- 5. PRODUCT IMAGES TABLE
-- -----------------------------------------------------------
CREATE TABLE product_images (
    id              BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id      BIGINT UNSIGNED     NOT NULL,
    image_url       VARCHAR(500)        NOT NULL,
    is_primary      BOOLEAN             NOT NULL DEFAULT FALSE,
    sort_order      INT                 NOT NULL DEFAULT 0,
    created_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_product_images_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_product_images_product ON product_images(product_id);
CREATE INDEX idx_product_images_primary ON product_images(product_id, is_primary);

-- -----------------------------------------------------------
-- 6. ORDERS TABLE
-- -----------------------------------------------------------
CREATE TABLE orders (
    id                  BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_number        VARCHAR(30)         NOT NULL,
    consumer_id         BIGINT UNSIGNED     NOT NULL,
    farmer_id           BIGINT UNSIGNED     NOT NULL,
    subtotal            DECIMAL(12, 2)      NOT NULL DEFAULT 0.00,
    delivery_fee        DECIMAL(10, 2)      NOT NULL DEFAULT 0.00,
    tax_amount          DECIMAL(10, 2)      NOT NULL DEFAULT 0.00,
    total_amount        DECIMAL(12, 2)      NOT NULL DEFAULT 0.00,
    status              ENUM('PENDING', 'CONFIRMED', 'PROCESSING', 'SHIPPED', 'OUT_FOR_DELIVERY', 'DELIVERED', 'CANCELLED', 'REFUNDED') NOT NULL DEFAULT 'PENDING',
    delivery_address    VARCHAR(500)        NOT NULL,
    delivery_city       VARCHAR(100)        NULL,
    delivery_state      VARCHAR(100)        NULL,
    delivery_pincode    VARCHAR(10)         NULL,
    delivery_latitude   DECIMAL(10, 8)      NULL,
    delivery_longitude  DECIMAL(11, 8)      NULL,
    notes               TEXT                NULL,
    ordered_at          TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    confirmed_at        TIMESTAMP           NULL,
    delivered_at        TIMESTAMP           NULL,
    cancelled_at        TIMESTAMP           NULL,
    created_at          TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uk_orders_order_number UNIQUE (order_number),
    CONSTRAINT fk_orders_consumer FOREIGN KEY (consumer_id) REFERENCES users(id) ON DELETE RESTRICT,
    CONSTRAINT fk_orders_farmer FOREIGN KEY (farmer_id) REFERENCES farmer_profiles(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_orders_consumer ON orders(consumer_id);
CREATE INDEX idx_orders_farmer ON orders(farmer_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_ordered_at ON orders(ordered_at);
CREATE INDEX idx_orders_consumer_status ON orders(consumer_id, status);
CREATE INDEX idx_orders_farmer_status ON orders(farmer_id, status);

-- -----------------------------------------------------------
-- 7. ORDER ITEMS TABLE
-- -----------------------------------------------------------
CREATE TABLE order_items (
    id                  BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id            BIGINT UNSIGNED     NOT NULL,
    product_id          BIGINT UNSIGNED     NOT NULL,
    product_name        VARCHAR(200)        NOT NULL,
    quantity            DECIMAL(10, 2)      NOT NULL,
    unit                ENUM('KG', 'GRAM', 'LITRE', 'ML', 'PIECE', 'DOZEN', 'QUINTAL', 'TON') NOT NULL DEFAULT 'KG',
    price_at_purchase   DECIMAL(10, 2)      NOT NULL,
    total_price         DECIMAL(12, 2)      NOT NULL,
    created_at          TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);

-- -----------------------------------------------------------
-- 8. PAYMENTS TABLE
-- -----------------------------------------------------------
CREATE TABLE payments (
    id                      BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id                BIGINT UNSIGNED     NOT NULL,
    razorpay_order_id       VARCHAR(100)        NULL,
    razorpay_payment_id     VARCHAR(100)        NULL,
    razorpay_signature      VARCHAR(255)        NULL,
    amount                  DECIMAL(12, 2)      NOT NULL,
    currency                VARCHAR(3)          NOT NULL DEFAULT 'INR',
    method                  ENUM('UPI', 'CARD', 'NETBANKING', 'WALLET', 'COD') NULL,
    status                  ENUM('CREATED', 'AUTHORIZED', 'CAPTURED', 'FAILED', 'REFUNDED') NOT NULL DEFAULT 'CREATED',
    paid_at                 TIMESTAMP           NULL,
    created_at              TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_payments_order ON payments(order_id);
CREATE INDEX idx_payments_status ON payments(status);
CREATE INDEX idx_payments_razorpay_order ON payments(razorpay_order_id);
CREATE INDEX idx_payments_razorpay_payment ON payments(razorpay_payment_id);

-- -----------------------------------------------------------
-- 9. DELIVERY TRACKING TABLE
-- -----------------------------------------------------------
CREATE TABLE delivery_tracking (
    id              BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id        BIGINT UNSIGNED     NOT NULL,
    status          ENUM('ORDER_PLACED', 'PICKED_UP', 'IN_TRANSIT', 'OUT_FOR_DELIVERY', 'DELIVERED', 'FAILED_DELIVERY') NOT NULL,
    location        VARCHAR(255)        NULL,
    latitude        DECIMAL(10, 8)      NULL,
    longitude       DECIMAL(11, 8)      NULL,
    notes           VARCHAR(500)        NULL,
    tracked_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_delivery_tracking_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_delivery_tracking_order ON delivery_tracking(order_id);
CREATE INDEX idx_delivery_tracking_status ON delivery_tracking(status);

-- -----------------------------------------------------------
-- 10. REVIEWS TABLE
-- -----------------------------------------------------------
CREATE TABLE reviews (
    id              BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id        BIGINT UNSIGNED     NOT NULL,
    consumer_id     BIGINT UNSIGNED     NOT NULL,
    farmer_id       BIGINT UNSIGNED     NOT NULL,
    rating          TINYINT UNSIGNED    NOT NULL,
    comment         TEXT                NULL,
    created_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uk_reviews_order UNIQUE (order_id),
    CONSTRAINT fk_reviews_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    CONSTRAINT fk_reviews_consumer FOREIGN KEY (consumer_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_reviews_farmer FOREIGN KEY (farmer_id) REFERENCES farmer_profiles(id) ON DELETE CASCADE,
    CONSTRAINT chk_reviews_rating CHECK (rating >= 1 AND rating <= 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_reviews_consumer ON reviews(consumer_id);
CREATE INDEX idx_reviews_farmer ON reviews(farmer_id);
CREATE INDEX idx_reviews_rating ON reviews(rating);
