--КОД ДЛЯ СОЗДАНИЯ СХЕМЫ И ТАБЛИЦ В POSTGRESQL
create schema if not exists dds;

--хабы 

-- 1. HUB CUSTOMER
CREATE TABLE IF NOT EXISTS  dds.hub_customer (
    custkey_hk VARCHAR(64) PRIMARY KEY,
    custkey BIGINT NOT NULL UNIQUE,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL
);

-- 2. HUB ORDER
CREATE TABLE IF NOT EXISTS  dds.hub_order (
    orderkey_hk VARCHAR(64) PRIMARY KEY,
    orderkey BIGINT NOT NULL UNIQUE,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL
);

-- 3. HUB PART
CREATE TABLE IF NOT EXISTS dds.hub_part (
    partkey_hk VARCHAR(64) PRIMARY KEY,
    partkey BIGINT NOT NULL UNIQUE,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL
);

-- 4. HUB SUPPLIER
CREATE TABLE IF NOT EXISTS  dds.hub_supplier (
    suppkey_hk VARCHAR(64) PRIMARY KEY,
    suppkey BIGINT NOT NULL UNIQUE,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL
);

-- 5. HUB NATION
CREATE TABLE IF NOT EXISTS  dds.hub_nation (
    nationkey_hk VARCHAR(64) PRIMARY KEY,
    nationkey BIGINT NOT NULL UNIQUE,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL
);

-- 6. HUB REGION
CREATE TABLE IF NOT EXISTS  dds.hub_region (
    regionkey_hk VARCHAR(64) PRIMARY KEY,
    regionkey BIGINT NOT NULL UNIQUE,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL
);

--линки

create table if not exists dds.link_customer_order (
	customer_order_hk VARCHAR(64) primary key,
	orderkey_hk VARCHAR(64) not null,
	custkey_hk VARCHAR(64) not null,
	load_dts TIMESTAMP not null,
	source VARCHAR(100) not null,
	
	constraint fk_order foreign key (orderkey_hk)
	references dds.hub_order(orderkey_hk),
	
	constraint fk_customerkey foreign key (custkey_hk)
	references dds.hub_customer(custkey_hk),
	
	constraint uniq_customer_order
	unique (orderkey_hk, custkey_hk)
);

CREATE TABLE IF NOT EXISTS dds.link_order_line (
    order_line_hk VARCHAR(64) PRIMARY KEY,
    orderkey_hk VARCHAR(64) NOT NULL,
    partkey_hk VARCHAR(64) NOT NULL,
    suppkey_hk VARCHAR(64) NOT NULL,
    linenumber INTEGER NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,

    CONSTRAINT fk_order_line_order
        FOREIGN KEY (orderkey_hk)
        REFERENCES dds.hub_order(orderkey_hk),

    CONSTRAINT fk_order_line_part
        FOREIGN KEY (partkey_hk)
        REFERENCES dds.hub_part(partkey_hk),

    CONSTRAINT fk_order_line_supplier
        FOREIGN KEY (suppkey_hk)
        REFERENCES dds.hub_supplier(suppkey_hk),

    CONSTRAINT uq_order_line
        UNIQUE (orderkey_hk, partkey_hk, suppkey_hk, linenumber)
);

CREATE TABLE IF NOT EXISTS dds.link_part_supplier (
    part_supplier_hk VARCHAR(64) PRIMARY KEY,
    partkey_hk VARCHAR(64) NOT NULL,
    suppkey_hk VARCHAR(64) NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,

    CONSTRAINT fk_part_supplier_part
        FOREIGN KEY (partkey_hk)
        REFERENCES dds.hub_part(partkey_hk),

    CONSTRAINT fk_part_supplier_supplier
        FOREIGN KEY (suppkey_hk)
        REFERENCES dds.hub_supplier(suppkey_hk),

    CONSTRAINT uq_part_supplier
        UNIQUE (partkey_hk, suppkey_hk)
);

CREATE TABLE IF NOT EXISTS dds.link_customer_nation (
    customer_nation_hk VARCHAR(64) PRIMARY KEY,
    custkey_hk VARCHAR(64) NOT NULL,
    nationkey_hk VARCHAR(64) NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,

    CONSTRAINT fk_customer_nation_customer
        FOREIGN KEY (custkey_hk)
        REFERENCES dds.hub_customer(custkey_hk),

    CONSTRAINT fk_customer_nation_nation
        FOREIGN KEY (nationkey_hk)
        REFERENCES dds.hub_nation(nationkey_hk),

    CONSTRAINT uq_customer_nation
        UNIQUE (custkey_hk, nationkey_hk)
);

CREATE TABLE IF NOT EXISTS dds.link_supplier_nation (
    supplier_nation_hk VARCHAR(64) PRIMARY KEY,
    suppkey_hk VARCHAR(64) NOT NULL,
    nationkey_hk VARCHAR(64) NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,

    CONSTRAINT fk_supplier_nation_supplier
        FOREIGN KEY (suppkey_hk)
        REFERENCES dds.hub_supplier(suppkey_hk),

    CONSTRAINT fk_supplier_nation_nation
        FOREIGN KEY (nationkey_hk)
        REFERENCES dds.hub_nation(nationkey_hk),

    CONSTRAINT uq_supplier_nation
        UNIQUE (suppkey_hk, nationkey_hk)
);

CREATE TABLE IF NOT EXISTS dds.link_nation_region (
    nation_region_hk VARCHAR(64) PRIMARY KEY,
    nationkey_hk VARCHAR(64) NOT NULL,
    regionkey_hk VARCHAR(64) NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,

    CONSTRAINT fk_nation_region_nation
        FOREIGN KEY (nationkey_hk)
        REFERENCES dds.hub_nation(nationkey_hk),

    CONSTRAINT fk_nation_region_region
        FOREIGN KEY (regionkey_hk)
        REFERENCES dds.hub_region(regionkey_hk),

    CONSTRAINT uq_nation_region
        UNIQUE (nationkey_hk, regionkey_hk)
);


--сателиты

create table if not exists dds.sat_customer (
	custkey_hk VARCHAR(64) not null,
	load_dts TIMESTAMP not null,
	source VARCHAR(100) not null,
	hashdiff VARCHAR(64) not null,
	name VARCHAR(32),
	address VARCHAR(100),
	phone VARCHAR(16),
	acctbal NUMERIC(15, 2), 
	mktsegment VARCHAR(32),
	comment TEXT,
	
    CONSTRAINT pk_sat_customer
        PRIMARY KEY (custkey_hk, load_dts),

    CONSTRAINT fk_sat_customer
        FOREIGN KEY (custkey_hk)
        REFERENCES dds.hub_customer(custkey_hk)

);

CREATE TABLE IF NOT EXISTS dds.sat_order (
    orderkey_hk VARCHAR(64) NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,
    hashdiff VARCHAR(64) NOT NULL,

    orderstatus VARCHAR(1),
    totalprice NUMERIC(15, 2),
    orderdate DATE,
    orderpriority VARCHAR(15),
    clerk VARCHAR(15),
    shippriority INTEGER,
    comment TEXT,

    CONSTRAINT pk_sat_order
        PRIMARY KEY (orderkey_hk, load_dts),

    CONSTRAINT fk_sat_order
        FOREIGN KEY (orderkey_hk)
        REFERENCES dds.hub_order(orderkey_hk)
);

CREATE TABLE IF NOT EXISTS dds.sat_part (
    partkey_hk VARCHAR(64) NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,
    hashdiff VARCHAR(64) NOT NULL,

    name VARCHAR(55),
    mfgr VARCHAR(25),
    brand VARCHAR(10),
    type VARCHAR(25),
    size INTEGER,
    container VARCHAR(10),
    retailprice NUMERIC(15, 2),
    comment TEXT,

    CONSTRAINT pk_sat_part
        PRIMARY KEY (partkey_hk, load_dts),

    CONSTRAINT fk_sat_part
        FOREIGN KEY (partkey_hk)
        REFERENCES dds.hub_part(partkey_hk)
);

CREATE TABLE IF NOT EXISTS dds.sat_supplier (
    suppkey_hk VARCHAR(64) NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,
    hashdiff VARCHAR(64) NOT NULL,

    name VARCHAR(25),
    address VARCHAR(100),
    phone VARCHAR(16),
    acctbal NUMERIC(15, 2),
    comment TEXT,

    CONSTRAINT pk_sat_supplier
        PRIMARY KEY (suppkey_hk, load_dts),

    CONSTRAINT fk_sat_supplier
        FOREIGN KEY (suppkey_hk)
        REFERENCES dds.hub_supplier(suppkey_hk)
);

CREATE TABLE IF NOT EXISTS dds.sat_nation (
    nationkey_hk VARCHAR(64) NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,
    hashdiff VARCHAR(64) NOT NULL,

    name VARCHAR(25),
    comment TEXT,

    CONSTRAINT pk_sat_nation
        PRIMARY KEY (nationkey_hk, load_dts),

    CONSTRAINT fk_sat_nation
        FOREIGN KEY (nationkey_hk)
        REFERENCES dds.hub_nation(nationkey_hk)
);

CREATE TABLE IF NOT EXISTS dds.sat_region (
    regionkey_hk VARCHAR(64) NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,
    hashdiff VARCHAR(64) NOT NULL,

    name VARCHAR(25),
    comment TEXT,

    CONSTRAINT pk_sat_region
        PRIMARY KEY (regionkey_hk, load_dts),

    CONSTRAINT fk_sat_region
        FOREIGN KEY (regionkey_hk)
        REFERENCES dds.hub_region(regionkey_hk)
);

CREATE TABLE IF NOT EXISTS dds.sat_part_supplier (
    part_supplier_hk VARCHAR(64) NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,
    hashdiff VARCHAR(64) NOT NULL,

    availqty INTEGER,
    supplycost NUMERIC(15, 2),
    comment TEXT,

    CONSTRAINT pk_sat_part_supplier
        PRIMARY KEY (part_supplier_hk, load_dts),

    CONSTRAINT fk_sat_part_supplier
        FOREIGN KEY (part_supplier_hk)
        REFERENCES dds.link_part_supplier(part_supplier_hk)
);

CREATE TABLE IF NOT EXISTS dds.sat_order_line (
    order_line_hk VARCHAR(64) NOT NULL,
    load_dts TIMESTAMP NOT NULL,
    source VARCHAR(100) NOT NULL,
    hashdiff VARCHAR(64) NOT NULL,

    quantity NUMERIC(15, 2),
    extendedprice NUMERIC(15, 2),
    discount NUMERIC(5, 4),
    tax NUMERIC(5, 4),
    returnflag VARCHAR(1),
    linestatus VARCHAR(1),
    shipdate DATE,
    commitdate DATE,
    receiptdate DATE,
    shipinstruct VARCHAR(25),
    shipmode VARCHAR(10),
    comment TEXT,

    CONSTRAINT pk_sat_order_line
        PRIMARY KEY (order_line_hk, load_dts),

    CONSTRAINT fk_sat_order_line
        FOREIGN KEY (order_line_hk)
        REFERENCES dds.link_order_line(order_line_hk)
);








