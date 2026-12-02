





CREATE TABLE oe.customer_mapping (
 customer_id SERIAL PRIMARY KEY,
 location_id INTEGER,
 country_id CHAR(2)
   

 
)


--mengisi kolom dari tabel customer id,location id, country id  ke customer mapping
INSERT INTO oe.customer_mapping (
    customer_id,
    location_id,
    country_id
)
SELECT
    customer_id,
    nextval(pg_get_serial_sequence(
        'hr.locations', 'location_id'
    )),
    country_id
FROM oe.customers c
ORDER BY c.customer_id




-- Tambahkan negara yang kurang (hasil cek: hanya 'ID' / Indonesia).


INSERT INTO hr.countries (
    country_id,
    country_name,
    region_id
)
VALUES ('ID', 'Indonesia', 3)
ON CONFLICT (country_id) DO NOTHING;


--mengisi kolom dari tabel customer ke tabel location

INSERT INTO hr.locations (
    location_id,
    street_address,
    postal_code,
    city,
    state_province,
    country_id
)
SELECT
    m.location_id,
    c.cust_street_address,
    c.cust_postal_code,
    c.cust_city,
    c.cust_state_province,
    m.country_id
FROM oe.customers c
JOIN oe.customer_mapping m
    ON m.customer_id = c.customer_id;


--tambahkan kolom location_id ke tabel customers
ALTER TABLE oe.customers
ADD COLUMN location_id INTEGER;



--membuat foreign key di tabel customer untuk menghubungkan dengan tabel location
ALTER TABLE oe.customers
ADD CONSTRAINT fk_customer_location
FOREIGN KEY (location_id)
REFERENCES hr.locations(location_id);

-- sesuaikan data di tabel cust mapping ke tabel customer 

UPDATE oe.customers c
SET location_id = m.location_id
FROM oe.customer_mapping m
WHERE c.customer_id = m.customer_id;



--menghapus kolom street_address,postal_code,city ,state_province dari tabel customer
ALTER TABLE oe.customers
DROP COLUMN cust_street_address,
DROP COLUMN cust_postal_code,
DROP COLUMN cust_city,
DROP COLUMN cust_state_province,
DROP COLUMN country_id


-- menghapus tabel cust mapping setelah semua hasil dicek dan benar.
drop table oe.customer_mapping;

-----------------------
SELECT * FROM oe.customers
SELECT * FROM oe.customer_mapping
SELECT * FROM hr.countries;
SELECT * FROM hr.locations;


