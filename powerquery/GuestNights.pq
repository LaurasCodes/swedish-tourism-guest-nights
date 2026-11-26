// Monthly guest nights per region and visitor origin. Reads the cleaned CSV from this repo.
let
    Source = Csv.Document(
        Web.Contents("https://raw.githubusercontent.com/LaurasCodes/swedish-tourism-guest-nights/main/data/guest_nights_county_origin_2015_2025.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(Headers, {
        {"date", type date}, {"county_code", type text}, {"county", type text},
        {"origin_group", type text}, {"guest_nights", Int64.Type}}, "en-US"),
    Renamed = Table.RenameColumns(Typed, {
        {"date", "Month"}, {"county_code", "CountyCode"}, {"county", "County"},
        {"origin_group", "Origin"}, {"guest_nights", "GuestNights"}}),
    AddYear = Table.AddColumn(Renamed, "Year", each Date.Year([Month]), Int64.Type),
    AddMonthNo = Table.AddColumn(AddYear, "MonthNo", each Date.Month([Month]), Int64.Type),
    AddMonthName = Table.AddColumn(AddMonthNo, "MonthName", each Date.ToText([Month], "MMM", "en-US"), type text),   // sorted by MonthNo in the model
    AddMarket = Table.AddColumn(AddMonthName, "Market", each
        if [Origin] = "Sweden" then "Domestic"
        else if [Origin] = "Not stated" then "Not stated"
        else "International", type text)
in
    AddMarket
