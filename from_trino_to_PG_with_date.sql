--КОД ДЛЯ ЗАГРУЗКИ ДАННЫХ ЗА ДЕНЬ (orderdate)
--ВПИШИТЕ ДАТУ ЗАКАЗА СЮДА
@set load_date = 1992-01-06


-- ХАБЫ
insert into postgresql.dds.hub_customer (
	custkey_hk,
	custkey,
	load_dts,
	source
) 
select 
	to_hex(
		sha256(
			to_utf8('CUSTOMER|' || cast(c.custkey as VARCHAR))
		)
	) as custkey_hk,
	c.custkey,
	cast(current_timestamp as TIMESTAMP) as load_dts,
	'tpch.tiny.customer' AS source
FROM tpch.tiny.customer c
LEFT JOIN postgresql.dds.hub_customer h
    ON h.custkey = c.custkey
WHERE h.custkey IS NULL
  AND c.custkey IN (
      SELECT o.custkey
      FROM tpch.tiny.orders o
      WHERE o.orderdate = DATE '${load_date}'
);

insert into postgresql.dds.hub_order (
	orderkey_hk,
	orderkey,
	load_dts,
	source
)
select 
	to_hex(
		sha256(
			to_utf8('ORDER|' || cast(o.orderkey as VARCHAR))
		)
	) as orderkey_hk,
	o.orderkey,
	cast(current_timestamp as TIMESTAMP) as load_dts,
	'tpch.tiny.orders' as source
FROM tpch.tiny.orders o
LEFT JOIN postgresql.dds.hub_order h
    ON h.orderkey = o.orderkey
WHERE h.orderkey IS NULL
	AND o.orderdate = DATE '${load_date}';


insert into postgresql.dds.hub_part (
	partkey_hk,
	partkey,
	load_dts,
	source
) 
select 
	to_hex(
		sha256(
			to_utf8('PART|' || cast(p.partkey as VARCHAR))
		)
	) as partkey_hk,
	p.partkey,
	cast (current_timestamp as TIMESTAMP) as load_dts,
	'tpch.tiny.part' as source
FROM tpch.tiny.part p
LEFT JOIN postgresql.dds.hub_part h
    ON h.partkey = p.partkey
WHERE h.partkey IS null
  AND p.partkey IN (
      SELECT l.partkey
      FROM tpch.tiny.lineitem l
      JOIN tpch.tiny.orders o
          ON o.orderkey = l.orderkey
      WHERE o.orderdate = DATE '${load_date}'
  );


INSERT INTO postgresql.dds.hub_supplier (
    suppkey_hk,
    suppkey,
    load_dts,
    source
)
SELECT
    to_hex(
        sha256(
            to_utf8('SUPPLIER|' || CAST(s.suppkey AS VARCHAR))
        )
    ) AS suppkey_hk,
    s.suppkey,
    CAST(current_timestamp AS TIMESTAMP) AS load_dts,
    'tpch.tiny.supplier' AS source
FROM tpch.tiny.supplier s
LEFT JOIN postgresql.dds.hub_supplier h
    ON h.suppkey = s.suppkey
WHERE h.suppkey IS NULL
  AND s.suppkey IN (
      SELECT l.suppkey
      FROM tpch.tiny.lineitem l
      JOIN tpch.tiny.orders o
          ON o.orderkey = l.orderkey
      WHERE o.orderdate = DATE '${load_date}'
  );

INSERT INTO postgresql.dds.hub_nation (
    nationkey_hk,
    nationkey,
    load_dts,
    source
)
SELECT
    to_hex(
        sha256(
            to_utf8('NATION|' || CAST(n.nationkey AS VARCHAR))
        )
    ) AS nationkey_hk,
    n.nationkey,
    CAST(current_timestamp AS TIMESTAMP) AS load_dts,
    'tpch.tiny.nation' AS source
FROM tpch.tiny.nation n
LEFT JOIN postgresql.dds.hub_nation h
    ON h.nationkey = n.nationkey
WHERE h.nationkey IS NULL;


INSERT INTO postgresql.dds.hub_region (
    regionkey_hk,
    regionkey,
    load_dts,
    source
)
SELECT
    to_hex(
        sha256(
            to_utf8('REGION|' || CAST(r.regionkey AS VARCHAR))
        )
    ) AS regionkey_hk,
    r.regionkey,
    CAST(current_timestamp AS TIMESTAMP) AS load_dts,
    'tpch.tiny.region' AS source
FROM tpch.tiny.region r
LEFT JOIN postgresql.dds.hub_region h
    ON h.regionkey = r.regionkey
WHERE h.regionkey IS NULL;


-- ЛИНКИ

insert into postgresql.dds.link_customer_order (
	customer_order_hk,
	orderkey_hk,
	custkey_hk,
	load_dts,
	source
)
select 
	to_hex(
		sha256(
			to_utf8('CUSTOMER_ORDER|' || cast(o.custkey as VARCHAR) || '|' || cast(o.orderkey as VARCHAR))
		)
	) as customer_order_hk,
	ho.orderkey_hk,
	hc.custkey_hk,
	cast(current_timestamp as TIMESTAMP) as load_dts,
	'tpch.tiny.orders' as source
from tpch.tiny.orders o
join postgresql.dds.hub_customer hc 
on hc.custkey = o.custkey 
join postgresql.dds.hub_order ho
on ho.orderkey = o.orderkey 
left join postgresql.dds.link_customer_order co 
ON co.orderkey_hk = ho.orderkey_hk
AND co.custkey_hk = hc.custkey_hk
WHERE co.customer_order_hk IS null
AND o.orderdate = DATE '${load_date}';


insert into postgresql.dds.link_order_line (
	order_line_hk,
	orderkey_hk,
	partkey_hk,
	suppkey_hk,
	linenumber,
	load_dts,
	source
)
select 
	to_hex(
		sha256(
			to_utf8('LINK_ORDER_LINE|' || 
			cast(l.linenumber as VARCHAR) || '|' || 
			cast(l.orderkey as VARCHAR) || '|' ||
			cast(l.suppkey as VARCHAR) || '|' ||
			cast(l.partkey as VARCHAR))
		)
	) as order_line_hk,
	ho.orderkey_hk as orderkey_hk,
	hp.partkey_hk as partkey_hk,
	hs.suppkey_hk as suppkey_hk,
	l.linenumber as linenumber,
	cast(current_timestamp as TIMESTAMP) as load_dts,
	'tpch.tiny.lineitem' as source
from tpch.tiny.lineitem l
join postgresql.dds.hub_order ho on ho.orderkey = l.orderkey 
join postgresql.dds.hub_supplier hs on hs.suppkey  = l.suppkey 
join postgresql.dds.hub_part hp on hp.partkey  = l.partkey 
JOIN tpch.tiny.orders o ON o.orderkey = l.orderkey
left join postgresql.dds.link_order_line lol 
on lol.orderkey_hk = ho.orderkey_hk 
and lol.partkey_hk = hp.partkey_hk 
and lol.suppkey_hk = hs.suppkey_hk 
and lol.linenumber = l.linenumber 
where lol.orderkey_hk is null
AND o.orderdate = DATE '${load_date}';	


INSERT INTO postgresql.dds.link_part_supplier (
    part_supplier_hk,
    partkey_hk,
    suppkey_hk,
    load_dts,
    source
)
SELECT
    to_hex(
        sha256(
            to_utf8(
                'PART_SUPPLIER|' ||
                CAST(ps.partkey AS VARCHAR) || '|' ||
                CAST(ps.suppkey AS VARCHAR)
            )
        )
    ) AS part_supplier_hk,
    hp.partkey_hk,
    hs.suppkey_hk,
    CAST(current_timestamp AS TIMESTAMP) AS load_dts,
    'tpch.tiny.partsupp' AS source
FROM tpch.tiny.partsupp ps
JOIN postgresql.dds.hub_part hp
    ON hp.partkey = ps.partkey
JOIN postgresql.dds.hub_supplier hs
    ON hs.suppkey = ps.suppkey
LEFT JOIN postgresql.dds.link_part_supplier lps
    ON lps.partkey_hk = hp.partkey_hk
   AND lps.suppkey_hk = hs.suppkey_hk
WHERE lps.part_supplier_hk IS null
AND EXISTS (
    SELECT 1
    FROM tpch.tiny.lineitem l
    JOIN tpch.tiny.orders o
        ON o.orderkey = l.orderkey
    WHERE l.partkey = ps.partkey
      AND l.suppkey = ps.suppkey
      AND o.orderdate = DATE '${load_date}'
);


INSERT INTO postgresql.dds.link_customer_nation (
    customer_nation_hk,
    custkey_hk,
    nationkey_hk,
    load_dts,
    source
)
SELECT
    to_hex(
        sha256(
            to_utf8(
                'CUSTOMER_NATION|' ||
                CAST(c.custkey AS VARCHAR) || '|' ||
                CAST(c.nationkey AS VARCHAR)
            )
        )
    ) AS customer_nation_hk,
    hc.custkey_hk,
    hn.nationkey_hk,
    CAST(current_timestamp AS TIMESTAMP) AS load_dts,
    'tpch.tiny.customer' AS source
FROM tpch.tiny.customer c
JOIN postgresql.dds.hub_customer hc
    ON hc.custkey = c.custkey
JOIN postgresql.dds.hub_nation hn
    ON hn.nationkey = c.nationkey
LEFT JOIN postgresql.dds.link_customer_nation lcn
    ON lcn.custkey_hk = hc.custkey_hk
   AND lcn.nationkey_hk = hn.nationkey_hk
WHERE lcn.customer_nation_hk IS null
AND EXISTS (
    SELECT 1
    FROM tpch.tiny.orders o
    WHERE o.custkey = c.custkey
      AND o.orderdate = DATE '${load_date}'
);


INSERT INTO postgresql.dds.link_supplier_nation (
    supplier_nation_hk,
    suppkey_hk,
    nationkey_hk,
    load_dts,
    source
)
SELECT
    to_hex(
        sha256(
            to_utf8(
                'SUPPLIER_NATION|' ||
                CAST(s.suppkey AS VARCHAR) || '|' ||
                CAST(s.nationkey AS VARCHAR)
            )
        )
    ) AS supplier_nation_hk,
    hs.suppkey_hk,
    hn.nationkey_hk,
    CAST(current_timestamp AS TIMESTAMP) AS load_dts,
    'tpch.tiny.supplier' AS source
FROM tpch.tiny.supplier s
JOIN postgresql.dds.hub_supplier hs
    ON hs.suppkey = s.suppkey
JOIN postgresql.dds.hub_nation hn
    ON hn.nationkey = s.nationkey
LEFT JOIN postgresql.dds.link_supplier_nation lsn
    ON lsn.suppkey_hk = hs.suppkey_hk
   AND lsn.nationkey_hk = hn.nationkey_hk
WHERE lsn.supplier_nation_hk IS null
AND EXISTS (
    SELECT 1
    FROM tpch.tiny.lineitem l
    JOIN tpch.tiny.orders o
        ON o.orderkey = l.orderkey
    WHERE l.suppkey = s.suppkey
      AND o.orderdate = DATE '${load_date}'
);


INSERT INTO postgresql.dds.link_nation_region (
    nation_region_hk,
    nationkey_hk,
    regionkey_hk,
    load_dts,
    source
)
SELECT
    to_hex(
        sha256(
            to_utf8(
                'NATION_REGION|' ||
                CAST(n.nationkey AS VARCHAR) || '|' ||
                CAST(n.regionkey AS VARCHAR)
            )
        )
    ) AS nation_region_hk,
    hn.nationkey_hk,
    hr.regionkey_hk,
    CAST(current_timestamp AS TIMESTAMP) AS load_dts,
    'tpch.tiny.nation' AS source
FROM tpch.tiny.nation n
JOIN postgresql.dds.hub_nation hn
    ON hn.nationkey = n.nationkey
JOIN postgresql.dds.hub_region hr
    ON hr.regionkey = n.regionkey
LEFT JOIN postgresql.dds.link_nation_region lnr
    ON lnr.nationkey_hk = hn.nationkey_hk
   AND lnr.regionkey_hk = hr.regionkey_hk
WHERE lnr.nation_region_hk IS NULL;


-- САТТЕЛИТЫ
INSERT INTO postgresql.dds.sat_customer (
    custkey_hk,
    load_dts,
    source,
    hashdiff,
    name,
    address,
    phone,
    acctbal,
    mktsegment,
    comment
)
WITH source_data AS (
    SELECT
        hc.custkey_hk,
        CAST(current_timestamp AS TIMESTAMP) AS load_dts,
        'tpch.tiny.customer' AS source,

        to_hex(
            sha256(
                to_utf8(
                    coalesce(c.name, '<NULL>') || '|' ||
                    coalesce(c.address, '<NULL>') || '|' ||
                    coalesce(c.phone, '<NULL>') || '|' ||
                    coalesce(CAST(c.acctbal AS VARCHAR), '<NULL>') || '|' ||
                    coalesce(c.mktsegment, '<NULL>') || '|' ||
                    coalesce(c.comment, '<NULL>')
                )
            )
        ) AS hashdiff,
        c.name,
        c.address,
        c.phone,
        c.acctbal,
        c.mktsegment,
        c.comment
    FROM tpch.tiny.customer c
    JOIN postgresql.dds.hub_customer hc
        ON c.custkey = hc.custkey
    WHERE EXISTS (
    SELECT 1
    FROM tpch.tiny.orders o
    WHERE o.custkey = c.custkey
      AND o.orderdate = DATE '${load_date}'
)
),
latest_sat AS (
    SELECT
        custkey_hk,
        hashdiff,
        ROW_NUMBER() OVER (
            PARTITION BY custkey_hk
            ORDER BY load_dts DESC
        ) AS rn
    FROM postgresql.dds.sat_customer
)
SELECT
    s.custkey_hk,
    s.load_dts,
    s.source,
    s.hashdiff,
    s.name,
    s.address,
    s.phone,
    s.acctbal,
    s.mktsegment,
    s.comment
FROM source_data s
LEFT JOIN latest_sat ls
    ON ls.custkey_hk = s.custkey_hk
   AND ls.rn = 1
WHERE ls.custkey_hk IS NULL
   OR ls.hashdiff <> s.hashdiff;

        
        
        
INSERT INTO postgresql.dds.sat_order (
    orderkey_hk,
    load_dts,
    source,
    hashdiff,
    orderstatus,
    totalprice,
    orderdate,
    orderpriority,
    clerk,
    shippriority,
    comment
)
WITH source_data AS (
    SELECT
        ho.orderkey_hk,
        CAST(current_timestamp AS TIMESTAMP) AS load_dts,
        'tpch.tiny.orders' AS source,

        to_hex(sha256(to_utf8(
            coalesce(o.orderstatus, '<NULL>') || '|' ||
            coalesce(CAST(o.totalprice AS VARCHAR), '<NULL>') || '|' ||
            coalesce(CAST(o.orderdate AS VARCHAR), '<NULL>') || '|' ||
            coalesce(o.orderpriority, '<NULL>') || '|' ||
            coalesce(o.clerk, '<NULL>') || '|' ||
            coalesce(CAST(o.shippriority AS VARCHAR), '<NULL>') || '|' ||
            coalesce(o.comment, '<NULL>')
        ))) AS hashdiff,

        o.orderstatus,
        o.totalprice,
        o.orderdate,
        o.orderpriority,
        o.clerk,
        o.shippriority,
        o.comment
    FROM tpch.tiny.orders o
    JOIN postgresql.dds.hub_order ho
        ON ho.orderkey = o.orderkey
    WHERE o.orderdate = DATE '${load_date}'
),
latest_sat AS (
    SELECT
        orderkey_hk,
        hashdiff,
        ROW_NUMBER() OVER (
            PARTITION BY orderkey_hk
            ORDER BY load_dts DESC
        ) AS rn
    FROM postgresql.dds.sat_order
)
SELECT
    s.orderkey_hk,
    s.load_dts,
    s.source,
    s.hashdiff,
    s.orderstatus,
    s.totalprice,
    s.orderdate,
    s.orderpriority,
    s.clerk,
    s.shippriority,
    s.comment
FROM source_data s
LEFT JOIN latest_sat ls
    ON ls.orderkey_hk = s.orderkey_hk
   AND ls.rn = 1
WHERE ls.orderkey_hk IS NULL
   OR ls.hashdiff <> s.hashdiff;
        
        
INSERT INTO postgresql.dds.sat_part (
    partkey_hk,
    load_dts,
    source,
    hashdiff,
    name,
    mfgr,
    brand,
    type,
    size,
    container,
    retailprice,
    comment
)
WITH source_data AS (
    SELECT
        hp.partkey_hk,
        CAST(current_timestamp AS TIMESTAMP) AS load_dts,
        'tpch.tiny.part' AS source,

        to_hex(sha256(to_utf8(
            coalesce(p.name, '<NULL>') || '|' ||
            coalesce(p.mfgr, '<NULL>') || '|' ||
            coalesce(p.brand, '<NULL>') || '|' ||
            coalesce(p.type, '<NULL>') || '|' ||
            coalesce(CAST(p.size AS VARCHAR), '<NULL>') || '|' ||
            coalesce(p.container, '<NULL>') || '|' ||
            coalesce(CAST(p.retailprice AS VARCHAR), '<NULL>') || '|' ||
            coalesce(p.comment, '<NULL>')
        ))) AS hashdiff,

        p.name,
        p.mfgr,
        p.brand,
        p.type,
        p.size,
        p.container,
        p.retailprice,
        p.comment
    FROM tpch.tiny.part p
    JOIN postgresql.dds.hub_part hp
        ON hp.partkey = p.partkey
    WHERE EXISTS (
    SELECT 1
    FROM tpch.tiny.lineitem l
    JOIN tpch.tiny.orders o
        ON o.orderkey = l.orderkey
    WHERE l.partkey = p.partkey
      AND o.orderdate = DATE '${load_date}'
)
),
latest_sat AS (
    SELECT
        partkey_hk,
        hashdiff,
        ROW_NUMBER() OVER (
            PARTITION BY partkey_hk
            ORDER BY load_dts DESC
        ) AS rn
    FROM postgresql.dds.sat_part
)
SELECT
    s.partkey_hk,
    s.load_dts,
    s.source,
    s.hashdiff,
    s.name,
    s.mfgr,
    s.brand,
    s.type,
    s.size,
    s.container,
    s.retailprice,
    s.comment
FROM source_data s
LEFT JOIN latest_sat ls
    ON ls.partkey_hk = s.partkey_hk
   AND ls.rn = 1
WHERE ls.partkey_hk IS NULL
   OR ls.hashdiff <> s.hashdiff;

        
        
        
INSERT INTO postgresql.dds.sat_supplier (
    suppkey_hk,
    load_dts,
    source,
    hashdiff,
    name,
    address,
    phone,
    acctbal,
    comment
)
WITH source_data AS (
    SELECT
        hs.suppkey_hk,
        CAST(current_timestamp AS TIMESTAMP) AS load_dts,
        'tpch.tiny.supplier' AS source,

        to_hex(sha256(to_utf8(
            coalesce(s.name, '<NULL>') || '|' ||
            coalesce(s.address, '<NULL>') || '|' ||
            coalesce(s.phone, '<NULL>') || '|' ||
            coalesce(CAST(s.acctbal AS VARCHAR), '<NULL>') || '|' ||
            coalesce(s.comment, '<NULL>')
        ))) AS hashdiff,

        s.name,
        s.address,
        s.phone,
        s.acctbal,
        s.comment
    FROM tpch.tiny.supplier s
    JOIN postgresql.dds.hub_supplier hs
        ON hs.suppkey = s.suppkey
   	WHERE EXISTS (
    SELECT 1
    FROM tpch.tiny.lineitem l
    JOIN tpch.tiny.orders o
        ON o.orderkey = l.orderkey
    WHERE l.suppkey = s.suppkey
      AND o.orderdate = DATE '${load_date}'
)
),
latest_sat AS (
    SELECT
        suppkey_hk,
        hashdiff,
        ROW_NUMBER() OVER (
            PARTITION BY suppkey_hk
            ORDER BY load_dts DESC
        ) AS rn
    FROM postgresql.dds.sat_supplier
)
SELECT
    s.suppkey_hk,
    s.load_dts,
    s.source,
    s.hashdiff,
    s.name,
    s.address,
    s.phone,
    s.acctbal,
    s.comment
FROM source_data s
LEFT JOIN latest_sat ls
    ON ls.suppkey_hk = s.suppkey_hk
   AND ls.rn = 1
WHERE ls.suppkey_hk IS NULL
   OR ls.hashdiff <> s.hashdiff;
        
        
INSERT INTO postgresql.dds.sat_nation (
    nationkey_hk,
    load_dts,
    source,
    hashdiff,
    name,
    comment
)
WITH source_data AS (
    SELECT
        hn.nationkey_hk,
        CAST(current_timestamp AS TIMESTAMP) AS load_dts,
        'tpch.tiny.nation' AS source,

        to_hex(sha256(to_utf8(
            coalesce(n.name, '<NULL>') || '|' ||
            coalesce(n.comment, '<NULL>')
        ))) AS hashdiff,

        n.name,
        n.comment
    FROM tpch.tiny.nation n
    JOIN postgresql.dds.hub_nation hn
        ON hn.nationkey = n.nationkey
),
latest_sat AS (
    SELECT
        nationkey_hk,
        hashdiff,
        ROW_NUMBER() OVER (
            PARTITION BY nationkey_hk
            ORDER BY load_dts DESC
        ) AS rn
    FROM postgresql.dds.sat_nation
)
SELECT
    s.nationkey_hk,
    s.load_dts,
    s.source,
    s.hashdiff,
    s.name,
    s.comment
FROM source_data s
LEFT JOIN latest_sat ls
    ON ls.nationkey_hk = s.nationkey_hk
   AND ls.rn = 1
WHERE ls.nationkey_hk IS NULL
   OR ls.hashdiff <> s.hashdiff;
        
        
INSERT INTO postgresql.dds.sat_region (
    regionkey_hk,
    load_dts,
    source,
    hashdiff,
    name,
    comment
)
WITH source_data AS (
    SELECT
        hr.regionkey_hk,
        CAST(current_timestamp AS TIMESTAMP) AS load_dts,
        'tpch.tiny.region' AS source,

        to_hex(sha256(to_utf8(
            coalesce(r.name, '<NULL>') || '|' ||
            coalesce(r.comment, '<NULL>')
        ))) AS hashdiff,

        r.name,
        r.comment
    FROM tpch.tiny.region r
    JOIN postgresql.dds.hub_region hr
        ON hr.regionkey = r.regionkey
),
latest_sat AS (
    SELECT
        regionkey_hk,
        hashdiff,
        ROW_NUMBER() OVER (
            PARTITION BY regionkey_hk
            ORDER BY load_dts DESC
        ) AS rn
    FROM postgresql.dds.sat_region
)
SELECT
    s.regionkey_hk,
    s.load_dts,
    s.source,
    s.hashdiff,
    s.name,
    s.comment
FROM source_data s
LEFT JOIN latest_sat ls
    ON ls.regionkey_hk = s.regionkey_hk
   AND ls.rn = 1
WHERE ls.regionkey_hk IS NULL
   OR ls.hashdiff <> s.hashdiff;
        
        
        
INSERT INTO postgresql.dds.sat_part_supplier (
    part_supplier_hk,
    load_dts,
    source,
    hashdiff,
    availqty,
    supplycost,
    comment
)
WITH source_data AS (
    SELECT
        lps.part_supplier_hk,
        CAST(current_timestamp AS TIMESTAMP) AS load_dts,
        'tpch.tiny.partsupp' AS source,
        to_hex(sha256(to_utf8(
            coalesce(CAST(ps.availqty AS VARCHAR), '<NULL>') || '|' ||
            coalesce(CAST(ps.supplycost AS VARCHAR), '<NULL>') || '|' ||
            coalesce(ps.comment, '<NULL>')
        ))) AS hashdiff,
        ps.availqty,
        ps.supplycost,
        ps.comment
    FROM tpch.tiny.partsupp ps
    JOIN postgresql.dds.hub_part hp
        ON hp.partkey = ps.partkey
    JOIN postgresql.dds.hub_supplier hs
        ON hs.suppkey = ps.suppkey
    JOIN postgresql.dds.link_part_supplier lps
        ON lps.partkey_hk = hp.partkey_hk
       AND lps.suppkey_hk = hs.suppkey_hk
    WHERE EXISTS (
    SELECT 1
    FROM tpch.tiny.lineitem l
    JOIN tpch.tiny.orders o
        ON o.orderkey = l.orderkey
    WHERE l.partkey = ps.partkey
      AND l.suppkey = ps.suppkey
      AND o.orderdate = DATE '${load_date}'
)
),
latest_sat AS (
    SELECT
        part_supplier_hk,
        hashdiff,
        ROW_NUMBER() OVER (
            PARTITION BY part_supplier_hk
            ORDER BY load_dts DESC
        ) AS rn
    FROM postgresql.dds.sat_part_supplier
)
SELECT
    s.part_supplier_hk,
    s.load_dts,
    s.source,
    s.hashdiff,
    s.availqty,
    s.supplycost,
    s.comment
FROM source_data s
LEFT JOIN latest_sat ls
    ON ls.part_supplier_hk = s.part_supplier_hk
   AND ls.rn = 1
WHERE ls.part_supplier_hk IS NULL
   OR ls.hashdiff <> s.hashdiff;
        

INSERT INTO postgresql.dds.sat_order_line (
    order_line_hk,
    load_dts,
    source,
    hashdiff,
    quantity,
    extendedprice,
    discount,
    tax,
    returnflag,
    linestatus,
    shipdate,
    commitdate,
    receiptdate,
    shipinstruct,
    shipmode,
    comment
)
WITH source_data AS (
    SELECT
        lol.order_line_hk,
        CAST(current_timestamp AS TIMESTAMP) AS load_dts,
        'tpch.tiny.lineitem' AS source,

        to_hex(sha256(to_utf8(
            coalesce(CAST(l.quantity AS VARCHAR), '<NULL>') || '|' ||
            coalesce(CAST(l.extendedprice AS VARCHAR), '<NULL>') || '|' ||
            coalesce(CAST(l.discount AS VARCHAR), '<NULL>') || '|' ||
            coalesce(CAST(l.tax AS VARCHAR), '<NULL>') || '|' ||
            coalesce(l.returnflag, '<NULL>') || '|' ||
            coalesce(l.linestatus, '<NULL>') || '|' ||
            coalesce(CAST(l.shipdate AS VARCHAR), '<NULL>') || '|' ||
            coalesce(CAST(l.commitdate AS VARCHAR), '<NULL>') || '|' ||
            coalesce(CAST(l.receiptdate AS VARCHAR), '<NULL>') || '|' ||
            coalesce(l.shipinstruct, '<NULL>') || '|' ||
            coalesce(l.shipmode, '<NULL>') || '|' ||
            coalesce(l.comment, '<NULL>')
        ))) AS hashdiff,
        l.quantity,
        l.extendedprice,
        l.discount,
        l.tax,
        l.returnflag,
        l.linestatus,
        l.shipdate,
        l.commitdate,
        l.receiptdate,
        l.shipinstruct,
        l.shipmode,
        l.comment
    FROM tpch.tiny.lineitem l
    JOIN postgresql.dds.hub_order ho
        ON ho.orderkey = l.orderkey
    JOIN postgresql.dds.hub_part hp
        ON hp.partkey = l.partkey
    JOIN postgresql.dds.hub_supplier hs
        ON hs.suppkey = l.suppkey
    JOIN postgresql.dds.link_order_line lol
        ON lol.orderkey_hk = ho.orderkey_hk
       AND lol.partkey_hk = hp.partkey_hk
       AND lol.suppkey_hk = hs.suppkey_hk
       AND lol.linenumber = l.linenumber
    JOIN tpch.tiny.orders o
    ON o.orderkey = l.orderkey
    WHERE o.orderdate = DATE '${load_date}'
),
latest_sat AS (
    SELECT
        order_line_hk,
        hashdiff,
        ROW_NUMBER() OVER (
            PARTITION BY order_line_hk
            ORDER BY load_dts DESC
        ) AS rn
    FROM postgresql.dds.sat_order_line
)
SELECT
    s.order_line_hk,
    s.load_dts,
    s.source,
    s.hashdiff,
    s.quantity,
    s.extendedprice,
    s.discount,
    s.tax,
    s.returnflag,
    s.linestatus,
    s.shipdate,
    s.commitdate,
    s.receiptdate,
    s.shipinstruct,
    s.shipmode,
    s.comment
FROM source_data s
LEFT JOIN latest_sat ls
    ON ls.order_line_hk = s.order_line_hk
   AND ls.rn = 1
WHERE ls.order_line_hk IS NULL
   OR ls.hashdiff <> s.hashdiff;
        
        
        
        
        
        
        
        
        
        
     