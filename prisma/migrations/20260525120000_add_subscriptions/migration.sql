-- Prisma Migration: add subscriptions

CREATE TABLE "Subscription" (
    "id"          TEXT NOT NULL,
    "userId"      TEXT NOT NULL,
    "plan"        TEXT NOT NULL,
    "status"      TEXT NOT NULL DEFAULT 'active',
    "renewsAt"    TIMESTAMP(3) NOT NULL,
    "canceledAt"  TIMESTAMP(3),
    "createdAt"   TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Subscription_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "Subscription_userId_plan_key" ON "Subscription"("userId", "plan");
CREATE INDEX "Subscription_status_idx" ON "Subscription"("status");

ALTER TABLE "Subscription" ADD CONSTRAINT "Subscription_userId_fkey"
    FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
