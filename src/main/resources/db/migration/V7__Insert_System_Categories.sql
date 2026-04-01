-- V7: Seed system categories (available to all users)

-- System Income Categories
INSERT INTO categories (name, type, icon, color, is_system) VALUES
('Salary',       'INCOME', '💼', '#10B981', true),
('Freelance',    'INCOME', '💻', '#059669', true),
('Investment',   'INCOME', '📈', '#34D399', true),
('Gift',         'INCOME', '🎁', '#6EE7B7', true),
('Other Income', 'INCOME', '💰', '#A7F3D0', true);

-- System Expense Categories
INSERT INTO categories (name, type, icon, color, is_system) VALUES
('Food & Dining',     'EXPENSE', '🍔', '#EF4444', true),
('Transportation',    'EXPENSE', '🚗', '#F97316', true),
('Shopping',          'EXPENSE', '🛍️', '#F59E0B', true),
('Entertainment',     'EXPENSE', '🎬', '#8B5CF6', true),
('Bills & Utilities', 'EXPENSE', '📱', '#3B82F6', true),
('Healthcare',        'EXPENSE', '🏥', '#EC4899', true),
('Education',         'EXPENSE', '📚', '#06B6D4', true),
('Other Expense',     'EXPENSE', '💸', '#6B7280', true);
