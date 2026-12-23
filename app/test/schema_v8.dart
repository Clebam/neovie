/// Statements that turn a fresh database back into the v16 schema.
const toV16 = [
  'DROP INDEX history_scheduled_at',
  'ALTER TABLE intakes DROP COLUMN former_times',
];

/// Statements that turn a fresh database back into the v13 schema.
const toV13 = [
  ...toV16,
  'ALTER TABLE intake_drugs DROP COLUMN removed_at',
  'ALTER TABLE intake_drugs DROP COLUMN day_parity',
];

/// Statements that turn a fresh database back into the v12 schema: the rhythm
/// on the intake instead of each drug line.
const toV12 = [
  ...toV13,
  'ALTER TABLE intake_drugs DROP COLUMN weekdays',
  'ALTER TABLE intake_drugs DROP COLUMN every_days',
  'ALTER TABLE intake_drugs DROP COLUMN every_months',
  'ALTER TABLE intake_drugs DROP COLUMN start_on',
  'ALTER TABLE intake_drugs DROP COLUMN end_on',
  'ALTER TABLE intakes ADD COLUMN weekdays INTEGER NOT NULL DEFAULT 127 '
      'CHECK ("weekdays" BETWEEN 1 AND 127)',
  'ALTER TABLE intakes ADD COLUMN every_days INTEGER NULL',
  'ALTER TABLE intakes ADD COLUMN every_months INTEGER NULL',
  'ALTER TABLE intakes ADD COLUMN start_on INTEGER NULL',
  'ALTER TABLE intakes ADD COLUMN end_on INTEGER NULL',
];

/// Statements that turn a fresh database back into the v8 schema.
const toV8 = [
  ...toV12,
  'ALTER TABLE drugs DROP COLUMN cleared',
  'ALTER TABLE intake_drugs DROP COLUMN added_at',
  'DROP TABLE dose_steps',
  'DROP TABLE as_needed_doses',
  'ALTER TABLE drugs DROP COLUMN as_needed',
  'ALTER TABLE drugs DROP COLUMN instruction',
  'ALTER TABLE drug_boxes DROP COLUMN splittable',
  'ALTER TABLE intakes DROP COLUMN every_days',
  'ALTER TABLE intakes DROP COLUMN every_months',
  'ALTER TABLE intakes DROP COLUMN start_on',
  'ALTER TABLE intakes DROP COLUMN end_on',
];
