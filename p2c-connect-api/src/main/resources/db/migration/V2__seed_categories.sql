-- ============================================================
-- P2C Connect - Seed Categories
-- Indian crop and agricultural product categories
-- ============================================================

INSERT INTO categories (name, description, image_url, parent_id, is_active) VALUES
('Vegetables', 'Fresh vegetables directly from farms', NULL, NULL, TRUE),
('Fruits', 'Seasonal and tropical fruits from local farms', NULL, NULL, TRUE),
('Grains & Cereals', 'Rice, wheat, millet, and other staple grains', NULL, NULL, TRUE),
('Pulses & Lentils', 'Dals, lentils, chickpeas, and other pulses', NULL, NULL, TRUE),
('Spices', 'Aromatic spices and masalas from Indian farms', NULL, NULL, TRUE),
('Dairy Products', 'Fresh milk, curd, paneer, ghee, and other dairy', NULL, NULL, TRUE),
('Flowers', 'Fresh flowers for pooja, decoration, and events', NULL, NULL, TRUE),
('Dry Fruits', 'Almonds, cashews, raisins, and other dry fruits', NULL, NULL, TRUE),
('Organic Products', 'Certified organic produce and products', NULL, NULL, TRUE),
('Herbs', 'Fresh and dried herbs for cooking and wellness', NULL, NULL, TRUE);

-- Sub-categories for Vegetables
INSERT INTO categories (name, description, image_url, parent_id, is_active)
SELECT 'Leafy Greens', 'Spinach, methi, palak, and other leafy vegetables', NULL, id, TRUE FROM categories WHERE name = 'Vegetables';

INSERT INTO categories (name, description, image_url, parent_id, is_active)
SELECT 'Root Vegetables', 'Potatoes, onions, carrots, beetroot, and more', NULL, id, TRUE FROM categories WHERE name = 'Vegetables';

INSERT INTO categories (name, description, image_url, parent_id, is_active)
SELECT 'Gourds & Squash', 'Bottle gourd, bitter gourd, pumpkin, and more', NULL, id, TRUE FROM categories WHERE name = 'Vegetables';

-- Sub-categories for Fruits
INSERT INTO categories (name, description, image_url, parent_id, is_active)
SELECT 'Tropical Fruits', 'Mango, papaya, banana, and other tropical fruits', NULL, id, TRUE FROM categories WHERE name = 'Fruits';

INSERT INTO categories (name, description, image_url, parent_id, is_active)
SELECT 'Citrus Fruits', 'Oranges, lemons, sweet lime, and more', NULL, id, TRUE FROM categories WHERE name = 'Fruits';

-- Sub-categories for Grains & Cereals
INSERT INTO categories (name, description, image_url, parent_id, is_active)
SELECT 'Rice Varieties', 'Basmati, Sona Masoori, and other rice varieties', NULL, id, TRUE FROM categories WHERE name = 'Grains & Cereals';

INSERT INTO categories (name, description, image_url, parent_id, is_active)
SELECT 'Millets', 'Ragi, jowar, bajra, and other nutritious millets', NULL, id, TRUE FROM categories WHERE name = 'Grains & Cereals';

-- Sub-categories for Spices
INSERT INTO categories (name, description, image_url, parent_id, is_active)
SELECT 'Whole Spices', 'Cardamom, cloves, cinnamon, and whole spices', NULL, id, TRUE FROM categories WHERE name = 'Spices';

INSERT INTO categories (name, description, image_url, parent_id, is_active)
SELECT 'Ground Spices', 'Turmeric powder, chili powder, and ground spices', NULL, id, TRUE FROM categories WHERE name = 'Spices';
