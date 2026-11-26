// DimCounty
let Source = Table.Sort(Table.Distinct(Table.SelectColumns(GuestNights, {"County", "CountyCode"})), {{"County", Order.Ascending}}) in Source

// DimYear
let Source = Table.Sort(Table.Distinct(Table.SelectColumns(GuestNights, {"Year"})), {{"Year", Order.Ascending}}) in Source
