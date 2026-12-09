-- Cinema 3: ticket-only at P550, food (popcorn + water) is a P50 per-ticket add-on.
-- Run once on production BEFORE deploying the code.

-- 1. Food count per order (C4 orders always include food; this tracks C3 add-ons)
ALTER TABLE reservations ADD COLUMN IF NOT EXISTS food_qty INTEGER NOT NULL DEFAULT 0;

-- 2. Existing C3 orders were bought at P600 with food: mark them as food included
UPDATE reservations r
SET food_qty = r.quantity
FROM event_cinemas ec
WHERE ec.event_id = r.event_id
  AND ec.code = r.cinema_code
  AND ec.layout = 'C3'
  AND r.unit_price >= 600
  AND r.food_qty = 0;

-- 3. New C3 ticket price for the active event
UPDATE event_cinemas
SET unit_price = 550
WHERE layout = 'C3'
  AND event_id = (SELECT id FROM screening_events WHERE status = 'active' ORDER BY id DESC LIMIT 1);

-- Check
SELECT code, label, showtime, unit_price FROM event_cinemas
WHERE event_id = (SELECT id FROM screening_events WHERE status = 'active' ORDER BY id DESC LIMIT 1)
ORDER BY sort_order NULLS LAST, id;
