---
id: pg-ex-jsonb
title: Query JSONB documents
kind: write
difficulty: intermediate
runtime: postgres
lesson: pg-json
skills: pg-json
ordered: true
---
## Description
The starter creates a `devices` table with a `specs` JSONB column. Write a query returning `name`, `vendor` (text from `specs`) and `battery_hours` (the nested `battery.hours` as an integer) for devices that are **wireless** and have a battery, ordered by `battery_hours` descending.

Keep the `CREATE TABLE` and `INSERT` statements at the top of your script.

## Objective
Use `@>`, `?`, `->>` and `#>>` with casts.

## Starter
```sql
CREATE TABLE devices (id int PRIMARY KEY, name text NOT NULL, specs jsonb NOT NULL);
INSERT INTO devices VALUES
  (1, 'Keyboard K3', '{"vendor": "Keychron", "wireless": true, "battery": {"hours": 240}}'),
  (2, 'Monitor U27', '{"vendor": "Dell", "size": 27, "ports": ["HDMI", "USB-C"]}'),
  (3, 'Mouse MX', '{"vendor": "Logitech", "wireless": true, "battery": {"hours": 70}}'),
  (4, 'Headset H1', '{"vendor": "Sony", "wireless": false, "battery": {"hours": 30}}'),
  (5, 'Speaker S', '{"vendor": "JBL", "wireless": true}');

SELECT name, specs FROM devices;
```

## Solution
```sql
CREATE TABLE devices (id int PRIMARY KEY, name text NOT NULL, specs jsonb NOT NULL);
INSERT INTO devices VALUES
  (1, 'Keyboard K3', '{"vendor": "Keychron", "wireless": true, "battery": {"hours": 240}}'),
  (2, 'Monitor U27', '{"vendor": "Dell", "size": 27, "ports": ["HDMI", "USB-C"]}'),
  (3, 'Mouse MX', '{"vendor": "Logitech", "wireless": true, "battery": {"hours": 70}}'),
  (4, 'Headset H1', '{"vendor": "Sony", "wireless": false, "battery": {"hours": 30}}'),
  (5, 'Speaker S', '{"vendor": "JBL", "wireless": true}');

SELECT name,
       specs ->> 'vendor' AS vendor,
       (specs #>> '{battery,hours}')::int AS battery_hours
FROM devices
WHERE specs @> '{"wireless": true}' AND specs ? 'battery'
ORDER BY battery_hours DESC;
```

## Explanation
`@>` keeps wireless devices, `? 'battery'` requires the key, `->>` extracts text and `#>>` follows a path; the cast makes the hours sortable as numbers.

## Hints
1. Filter with `specs @> '{"wireless": true}'` and `specs ? 'battery'`.
2. `specs ->> 'vendor'` for the vendor.
3. `(specs #>> '{battery,hours}')::int` for the hours.

## Tests
```test name="Wireless devices with battery"
```
