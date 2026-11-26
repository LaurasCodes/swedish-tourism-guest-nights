# Swedish Tourism & Guest Nights (2015–2025)

A Power BI dashboard on commercial guest nights in Sweden's 21 regions (län): how big each region is, how much it depends on one season, and how international visitors came back after the pandemic.

![Dashboard](images/dashboard.jpg)

## Why this project

I worked seasons at Romme Alpin and Leksand in Dalarna, where the year has two peaks: ski season and midsummer. I wanted to see how unusual that is, and which regions live off a single summer month.

## Questions it answers

- Which regions host the most guest nights?
- How seasonal is each region, and in which months?
- How deep was the 2020 drop, and has tourism recovered?
- How important are international guests, nationally and by region?

## Key findings

- **2025 was a record year.** 70.7 million guest nights, 5.0% more than 2019. In 2020 nights fell 35.7%.
- **Stockholm is the biggest region**, with 147 million nights over 2015–2025 (21% of the national total), ahead of Västra Götaland (109 M), Skåne (67 M) and Dalarna (54 M).
- **July dominates.** Nationally, 20.3% of all nights fall in July. In Kalmar it is 40.6% and on Gotland 34.7%, so these regions earn most of their year in a few weeks.
- **Dalarna and Jämtland have a winter peak.** January to March holds 43% of Dalarna's nights and 43% of Jämtland's (February is the biggest month in both), with a second, smaller peak in July.
- **Stockholm is the least seasonal.** No month has more than 12% of its nights.
- **International guests are back.** Their share of nights (where origin is known) fell from 25.1% in 2019 to 11.1% in 2020, then rose to 26.3% in 2025, the highest in the series.
- **Kronoberg is the most international region.** 40% of its nights are from guests abroad, most of them from Europe outside the Nordics. In Gävleborg and Västmanland it is under 9%.

## Data source

| Data | Source | Notes |
|---|---|---|
| Guest nights by region (län), visitor origin and month | Tillväxtverket / SCB accommodation statistics (*inkvarteringsstatistik*), "Antal gästnätter", level Län × Landgrupp | Downloaded as Excel on 26 November 2026. Commercial accommodation: hotels, hostels, holiday villages and campsites. |

Period used: January 2015 to December 2025 (11 full years). The source starts in 2008. 2026 was not yet complete at download, so it is left out.

## Data cleaning

Script: [`scripts/clean_guest_nights.py`](scripts/clean_guest_nights.py)

1. **Wide to long.** The source sheet has one column per month (2008-01 onwards) and one row per region × origin group. It was unpivoted to one row per month × region × origin.
2. **Header detection.** Month columns were identified from the `YYYY-MM` header row; title rows and blank separator rows were dropped.
3. **Types and codes.** Guest nights converted to integers; county codes kept as two-digit text (`01` Stockholm, `20` Dalarna).
4. **English labels.** Origin groups translated: *Sverige* → Sweden, *Norden exkl. Sverige* → Nordics excl. Sweden, *Europa exkl. Norden* → Europe excl. Nordics, *Världen exkl. Europa* → Rest of world, *Ej angivet* → Not stated.
5. **Filtering.** Kept January 2015 to December 2025; dropped empty cells (a handful of suppressed region/origin months).
6. **Output.** `data/guest_nights_county_origin_2015_2025.csv`, 13,851 rows: `date, county_code, county, origin_group, guest_nights`.

In Power Query the model adds `Year`, `MonthNo`, `MonthName` (sorted by `MonthNo`) and `Market` (Domestic, International, Not stated).

## Data model

```
DimYear (Year) ─────────────< GuestNights (Month, Year, MonthNo, MonthName,
DimCounty (CountyCode, County) ─<            CountyCode, County, Origin, Market, GuestNights)
```

## Measures

See [`dax/measures.dax`](dax/measures.dax). Highlights:

- **Change vs 2019**: average annual nights in the selection compared with 2019, so it works for one year or several.
- **International Share**: excludes "Not stated" from the denominator.
- **Month Share**: each month's share of a region's nights. This drives the seasonality heatmap.
- **International Share Trend**: ignores the Year slicer so the yearly line keeps its full context.

## Dashboard design

- **Header:** title, LinkedIn link, Year slicer (tiles) and Region dropdown.
- **KPI cards:** guest nights, change vs 2019, international share, summer share (Jun–Aug), winter share (Dec–Mar).
- **Left column:** top 6 regions by nights (bar), and a region × month heatmap.
- **Right column:** line charts with markers. They show the monthly trend by market, the seasonal profile by month, and the yearly international share.
- The Year slicer filters the cards, bar and seasonal profile. The monthly trend, heatmap and yearly share keep the full 2015–2025 view. Clicking a region in the heatmap or bar cross-filters the rest of the page.

## Repository contents

```
├── Swedish_Tourism_Guest_Nights.pbix   Power BI report
├── data/guest_nights_county_origin_2015_2025.csv
├── scripts/clean_guest_nights.py       Excel → tidy CSV
├── powerquery/                         M code (reads the CSV from this repo)
├── dax/measures.dax
└── images/dashboard.jpg
```

## Limitations

- Commercial accommodation only. Private rentals, staying with friends and second homes are not counted.
- Origin is grouped (Sweden, Nordics, Europe, rest of world). Individual countries are not in this extract.
- Some small region/origin/month cells are suppressed in the source, so regional totals can be slightly below published totals.

## Tools

Power BI Desktop · Power Query (M) · DAX · Python (pandas)

---

**Laura Ikwechegh** · BI & Data Analyst · [LinkedIn](https://www.linkedin.com/in/chidinma-laura-ikwechegh-4619a311b/) · [Portfolio](https://laurascodes.github.io/Portfolio)
