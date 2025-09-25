-- 1. Роли
CREATE TABLE "role" (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    display_name VARCHAR(64) NOT NULL
);

-- 2. Пользователи
CREATE TABLE "user" (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(20),
    password VARCHAR(255) NOT NULL
);

-- 3. Связь пользователь-роль
CREATE TABLE user_roles (
    user_id INTEGER NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    role_id INTEGER NOT NULL REFERENCES "role"(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, role_id)
);

-- 4. Компании
CREATE TABLE company (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    inn VARCHAR(12) UNIQUE,
    ogrn VARCHAR(13) UNIQUE,
    address TEXT
);

-- 5. Агенты
CREATE TABLE agent (
    id SERIAL PRIMARY KEY,
    license_number VARCHAR(50),
    agency_name VARCHAR(200)
);

-- 6. Владельцы недвижимости (полиморфные)
CREATE TABLE property_owner (
    id SERIAL PRIMARY KEY,
    owner_type VARCHAR(20) NOT NULL CHECK (owner_type IN ('user', 'company', 'agent', 'external')),
    owner_id INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 7. Типы недвижимости
CREATE TABLE property_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(64) NOT NULL UNIQUE
);

-- 8. Недвижимость
-- Создаём ДО property_field и property_rent_details, так как они на неё ссылаются
CREATE TABLE property (
    property_id SERIAL PRIMARY KEY,
    owner_id INTEGER NOT NULL REFERENCES property_owner(id) ON DELETE RESTRICT,
    property_type_id INTEGER NOT NULL REFERENCES property_type(id) ON DELETE RESTRICT,
    name VARCHAR(127),
    description TEXT
);

-- 9. Поля типов недвижимости
CREATE TABLE property_type_field (
    id SERIAL PRIMARY KEY,
    property_type_id INTEGER NOT NULL REFERENCES property_type(id) ON DELETE CASCADE,
    name VARCHAR(127) NOT NULL,
    display_name VARCHAR(127) NOT NULL
);

-- 10. Значения полей для конкретной недвижимости
CREATE TABLE property_field (
    id SERIAL PRIMARY KEY,
    property_id INTEGER NOT NULL REFERENCES property(property_id) ON DELETE CASCADE,
    field_id INTEGER NOT NULL REFERENCES property_type_field(id) ON DELETE RESTRICT,
    value_text VARCHAR(1000),
    value_int INTEGER,
    value_decimal DECIMAL(12,2),
    value_date DATE,
    value_bool BOOLEAN
);

-- 11. Типы аренды
CREATE TABLE rent_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(127) NOT NULL UNIQUE,
    time_unit VARCHAR(20) NOT NULL CHECK (time_unit IN ('hour', 'day', 'week', 'month', 'year'))
);

-- 12. Детали аренды (цена по типу аренды для объекта)
CREATE TABLE property_rent_details (
    id SERIAL PRIMARY KEY,
    property_id INTEGER NOT NULL REFERENCES property(property_id) ON DELETE CASCADE,
    rent_type_id INTEGER NOT NULL REFERENCES rent_type(id) ON DELETE RESTRICT,
    price_per_time_unit DECIMAL(10,2) NOT NULL CHECK (price_per_time_unit >= 0)
);

-- 13. Арендаторы (полиморфные)
CREATE TABLE tenant (
    id SERIAL PRIMARY KEY,
    tenant_type VARCHAR(20) NOT NULL CHECK (tenant_type IN ('user', 'company')),
    tenant_id INTEGER NOT NULL
);

-- 14. Аренды (договоры)
CREATE TABLE rent (
    id SERIAL PRIMARY KEY,
    tenant_id INTEGER NOT NULL REFERENCES tenant(id) ON DELETE RESTRICT,
    property_id INTEGER NOT NULL REFERENCES property(property_id) ON DELETE RESTRICT,
    rent_type_id INTEGER NOT NULL REFERENCES rent_type(id) ON DELETE RESTRICT,
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP,
    time_units INTEGER NOT NULL CHECK (time_units > 0),
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    state VARCHAR(30) NOT NULL CHECK (state IN ('requested', 'booked', 'paid', 'active', 'finished', 'canceled'))
);

-- 15. Платежи по аренде
CREATE TABLE rent_payment (
    id SERIAL PRIMARY KEY,
    rent_id INTEGER NOT NULL REFERENCES rent(id) ON DELETE RESTRICT,
    receipt_url VARCHAR(255) NOT NULL,
    payment_type VARCHAR(20) NOT NULL CHECK (payment_type IN ('card', 'sbp', 'ukassa', 'crypta'))
);