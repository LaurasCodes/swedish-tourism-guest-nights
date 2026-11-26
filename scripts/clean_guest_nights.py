import pandas as pd, sys
src, out = sys.argv[1], sys.argv[2]
d = pd.read_excel(src, header=None)
hdr = d.iloc[2]
months = {c: hdr[c] for c in d.columns if isinstance(hdr[c], str) and len(hdr[c]) == 7 and hdr[c][4] == '-'}
rows = d.iloc[5:]
rows = rows[rows[1].notna() & rows[3].notna()]
long = rows.melt(id_vars=[1, 2, 3], value_vars=list(months), var_name='col', value_name='guest_nights')
long['month'] = long['col'].map(months)
long = long.rename(columns={1: 'county_code', 2: 'county', 3: 'origin_group'}).drop(columns='col')
long['guest_nights'] = pd.to_numeric(long['guest_nights'], errors='coerce')
long['county_code'] = long['county_code'].astype(str).str.zfill(2)
long['county'] = long['county'].str.strip()
en = {'Sverige': 'Sweden', 'Norden exkl. Sverige': 'Nordics excl. Sweden', 'Europa exkl. Norden': 'Europe excl. Nordics', 'Världen exkl. Europa': 'Rest of world', 'Ej angivet': 'Not stated'}
long['origin_group'] = long['origin_group'].map(en).fillna(long['origin_group'])
long = long[long['month'] >= '2015-01'].dropna(subset=['guest_nights'])
long['date'] = long['month'] + '-01'
long = long[['date', 'county_code', 'county', 'origin_group', 'guest_nights']].sort_values(['county_code', 'date', 'origin_group'])
long['guest_nights'] = long['guest_nights'].astype(int)
long.to_csv(out, index=False)
print(long.shape, long.date.min(), long.date.max(), long.county.nunique(), long.origin_group.unique())
