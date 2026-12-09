-- Catálogo público de kayaks y paddleboards.
-- Los ítems del catálogo tienen user_id NULL y no se pueden editar ni borrar
-- desde la app: el usuario los agrega a su lista como copia propia.
ALTER TABLE kayaks ADD COLUMN IF NOT EXISTS is_catalog BOOLEAN NOT NULL DEFAULT FALSE;

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Pelican S.E.E.K. 100X', 'SIT_ON_TOP', 304.8, 76.2, 19.6, 135, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Pelican S.E.E.K. 100X');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Pelican Sentinel 100X', 'SIT_ON_TOP', 304.8, 76.2, 19.5, 136, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Pelican Sentinel 100X');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Pelican Sentinel 120XR Angler', 'FISHING', 365.8, 76.2, 26.3, 158.8, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Pelican Sentinel 120XR Angler');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Pelican Mustang 100X EXO', 'SIT_INSIDE', 304.8, 73.7, 17.7, 136.1, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Pelican Mustang 100X EXO');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Pelican Trailblazer 100 NXT', 'SIT_INSIDE', 304.8, 71.1, 16.3, 124.7, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Pelican Trailblazer 100 NXT');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Ocean Kayak Malibu Two', 'SIT_ON_TOP', 365.8, 86.3, 35.3, 170, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Ocean Kayak Malibu Two');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Sun Dolphin Excursion 10', 'SIT_ON_TOP', 289.6, 73.7, 18.6, 113.4, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Sun Dolphin Excursion 10');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Sun Dolphin Journey 10 SS', 'FISHING', 289.6, 74.9, 20.0, 113.4, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Sun Dolphin Journey 10 SS');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Sun Dolphin Boss 12 SS', 'FISHING', 376.2, 84.5, 35.4, 226.8, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Sun Dolphin Boss 12 SS');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Sun Dolphin Bali 10 SS', 'SIT_ON_TOP', 304.8, 74.9, 20.0, 113.4, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Sun Dolphin Bali 10 SS');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Lifetime Kokanee 106', 'SIT_ON_TOP', 320.0, 91.4, 34.9, 192.7, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Lifetime Kokanee 106');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Perception Carolina 12', 'SIT_INSIDE', 365.8, 66.0, 22.2, 124.7, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Perception Carolina 12');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Perception Pescador Pro 12.0', 'FISHING', 365.8, 82.6, 29.0, 170.1, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Perception Pescador Pro 12.0');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Aqua Marina LAXO 10''6"', 'INFLATABLE', 320, 95, 15, 155, 'INFLATABLE', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Aqua Marina LAXO 10''6"');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Aqua Marina MEMBA 10''10"', 'TOURING', 330, 90, 13.4, 110, 'INFLATABLE', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Aqua Marina MEMBA 10''10"');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Aqua Marina AIR-K 12''4" Tomahawk', 'FISHING', 376.2, 71.1, 16.6, 128, 'INFLATABLE', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Aqua Marina AIR-K 12''4" Tomahawk');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'PAKAYAK Bluefin 14''2"', 'SIT_INSIDE', 431.8, 61, 22.2, 136, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'PAKAYAK Bluefin 14''2"');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Wilderness Systems iA.T.A.K. 110', 'FISHING', 335.3, 96.5, 19.8, 294.8, 'INFLATABLE', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Wilderness Systems iA.T.A.K. 110');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Wilderness Systems Radar 115', 'FISHING', 355.6, 87.6, 38.6, 204.1, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Wilderness Systems Radar 115');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Wilderness Systems Tarpon 105', 'FISHING', 320.0, 81.3, 26.0, 147.4, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Wilderness Systems Tarpon 105');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Wilderness Systems A.T.A.K. 120', 'FISHING', 373.4, 88.9, 39.0, 181.4, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Wilderness Systems A.T.A.K. 120');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Bluefin Cruise 10''4"', 'PADDLEBOARD', 315, 79, 10.4, 140, 'INFLATABLE', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Bluefin Cruise 10''4"');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Bluefin Cruise 10''8"', 'PADDLEBOARD', 325, 82, 10.9, 150, 'INFLATABLE', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Bluefin Cruise 10''8"');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'Bluefin Cruise Carbon 10''8"', 'PADDLEBOARD', 325, 82, 14.3, 150, 'CARBON', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'Bluefin Cruise Carbon 10''8"');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'ISLE Pioneer 3 10''6"', 'PADDLEBOARD', 320, 86.4, 16.3, 129.3, 'INFLATABLE', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'ISLE Pioneer 3 10''6"');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'ISLE Scout 10''6"', 'PADDLEBOARD', 320, 91.4, 9.5, 108.9, 'INFLATABLE', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'ISLE Scout 10''6"');

INSERT INTO kayaks (user_id, name, kaytype, length, width, weight, max_capacity, material, propulsion, is_catalog)
SELECT NULL, 'White Wolf Tilapia SUP', 'PADDLEBOARD', 330.2, 81.3, 14, 127, 'PLASTIC', 'PADDLE', TRUE
WHERE NOT EXISTS (SELECT 1 FROM kayaks WHERE is_catalog AND name = 'White Wolf Tilapia SUP');