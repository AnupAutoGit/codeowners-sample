-- Prisma Migration: add tier column + trial dates to Subscription
-- Date: 2026-06-01

-- AlterTable
ALTER TABLE "Subscription"
  ADD COLUMN "tier"         TEXT NOT NULL DEFAULT 'free',
  ADD COLUMN "trialStartAt" TIMESTAMP(3),
  ADD COLUMN "trialEndAt"   TIMESTAMP(3),
  ADD COLUMN "updatedAt"    TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;

-- CheckConstraint
ALTER TABLE "Subscription"
  ADD CONSTRAINT "Subscription_tier_check"
  CHECK ("tier" IN ('free', 'pro', 'enterprise'));

-- CheckConstraint
ALTER TABLE "Subscription"
  ADD CONSTRAINT "Subscription_trial_dates_check"
  CHECK (("trialStartAt" IS NULL AND "trialEndAt" IS NULL)
      OR ("trialStartAt" IS NOT NULL AND "trialEndAt" IS NOT NULL AND "trialEndAt" > "trialStartAt"));

-- CreateIndex
CREATE INDEX "Subscription_tier_idx" ON "Subscription"("tier");
CREATE INDEX "Subscription_trialEndAt_idx" ON "Subscription"("trialEndAt") WHERE "trialEndAt" IS NOT NULL;

-- DropIndex (replacing with composite version)
DROP INDEX IF EXISTS "Subscription_status_idx";
CREATE INDEX "Subscription_status_tier_idx" ON "Subscription"("status", "tier");
