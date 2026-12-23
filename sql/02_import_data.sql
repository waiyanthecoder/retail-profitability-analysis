\copy people FROM 'data/processed/people.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')

\copy orders FROM 'data/processed/orders.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')

\copy returns FROM 'data/processed/returns.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')