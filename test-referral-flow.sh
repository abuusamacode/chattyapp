#!/bin/bash

# Test script for complete referral flow verification
# This tests: RevenueCat webhook → PurchaseEvents → processReferralReward → Points update

echo "================================"
echo "Referral Flow Test Script"
echo "================================"
echo ""

# Configuration
WEBHOOK_URL="https://us-central1-chattick-llc.cloudfunctions.net/handleRevenueCatWebhook"
TEST_USER_ID="test_user_$(date +%s)"
TIMESTAMP_MS=$(($(date +%s) * 1000))

echo "Test Configuration:"
echo "  Webhook URL: $WEBHOOK_URL"
echo "  Test User ID: $TEST_USER_ID"
echo "  Timestamp: $TIMESTAMP_MS"
echo ""

# Test 1: INITIAL_PURCHASE Event
echo "================================"
echo "Test 1: INITIAL_PURCHASE Event"
echo "================================"
echo ""

INITIAL_PURCHASE_PAYLOAD=$(cat <<EOF
{
  "api_version": "1.0",
  "event": {
    "type": "INITIAL_PURCHASE",
    "app_user_id": "$TEST_USER_ID",
    "product_id": "com.chattick.monthly",
    "entitlement_ids": ["premium"],
    "price": 9.99,
    "currency": "USD",
    "store": "app_store",
    "environment": "sandbox",
    "purchased_at_ms": $TIMESTAMP_MS,
    "period_type": "normal"
  }
}
EOF
)

echo "Sending INITIAL_PURCHASE webhook..."
echo ""

RESPONSE=$(curl -s -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d "$INITIAL_PURCHASE_PAYLOAD")

echo "Response: $RESPONSE"
echo ""
echo "✓ Check Firebase Console → Firestore:"
echo "  - PurchaseEvents collection should have new document"
echo "  - Check eventType: 'INITIAL_PURCHASE'"
echo "  - Check userId: '$TEST_USER_ID'"
echo "  - Check amount: 9.99"
echo ""
echo "✓ Check Firebase Console → Functions → Logs:"
echo "  - handleRevenueCatWebhook: 'Created PurchaseEvent for referral processing'"
echo "  - processReferralReward: should trigger if user has referredBy field"
echo ""

read -p "Press Enter to continue to Test 2..."
echo ""

# Test 2: RENEWAL Event
echo "================================"
echo "Test 2: RENEWAL Event"
echo "================================"
echo ""

RENEWAL_TIMESTAMP_MS=$(($(date +%s) * 1000))

RENEWAL_PAYLOAD=$(cat <<EOF
{
  "api_version": "1.0",
  "event": {
    "type": "RENEWAL",
    "app_user_id": "$TEST_USER_ID",
    "product_id": "com.chattick.monthly",
    "entitlement_ids": ["premium"],
    "price": 9.99,
    "currency": "USD",
    "store": "app_store",
    "environment": "sandbox",
    "purchased_at_ms": $RENEWAL_TIMESTAMP_MS,
    "expiration_at_ms": $((RENEWAL_TIMESTAMP_MS + 2592000000)),
    "period_type": "normal"
  }
}
EOF
)

echo "Sending RENEWAL webhook..."
echo ""

RESPONSE=$(curl -s -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d "$RENEWAL_PAYLOAD")

echo "Response: $RESPONSE"
echo ""
echo "✓ Check Firebase Console → Firestore:"
echo "  - PurchaseEvents collection should have another new document"
echo "  - Check eventType: 'RENEWAL'"
echo "  - Check userId: '$TEST_USER_ID'"
echo "  - Check amount: 9.99"
echo ""

read -p "Press Enter to see verification checklist..."
echo ""

# Verification Checklist
echo "================================"
echo "Complete Verification Checklist"
echo "================================"
echo ""

echo "1. WEBHOOK HANDLER (handleRevenueCatWebhook)"
echo "   ✓ Accepts POST requests without errors"
echo "   ✓ Creates AnalyticsEvents (subscription_started/renewed)"
echo "   ✓ Creates PurchaseEvents documents (NEW FIX)"
echo "   ✓ Logs: 'Created PurchaseEvent for referral processing'"
echo ""

echo "2. PURCHASEEVENTS COLLECTION"
echo "   ✓ Documents created with structure:"
echo "     - userId: '$TEST_USER_ID'"
echo "     - amount: 9.99"
echo "     - currency: 'USD'"
echo "     - productId: 'com.chattick.monthly'"
echo "     - platform: 'app_store'"
echo "     - timestamp: (Firestore Timestamp)"
echo "     - eventType: 'INITIAL_PURCHASE' or 'RENEWAL'"
echo ""

echo "3. REFERRAL TRIGGER (processReferralReward)"
echo "   ✓ Triggers on PurchaseEvents document creation"
echo "   ✓ Queries user by UID to get phone number"
echo "   ✓ Checks referredBy field on user document"
echo "   ✓ Calculates reward (5% for basic, 10% for premium)"
echo ""

echo "4. POINTS UPDATE (NEW FIX)"
echo "   ✓ Updates totalReferralEarnings field on Users/{phone}"
echo "   ✓ Updates user_points/balance subcollection (NEW)"
echo "   ✓ Subcollection should have:"
echo "     - earned: (incremented amount)"
echo "     - lastUpdated: (timestamp)"
echo "     - source: 'referral_reward'"
echo ""

echo "5. REWARDS LEDGER"
echo "   ✓ Creates immutable audit entry"
echo "   ✓ Contains inviterId, inviteeId, amount, currency"
echo "   ✓ Includes prevHash and entryHash for verification"
echo ""

echo "================================"
echo "Firebase Console Locations"
echo "================================"
echo ""

echo "Firestore Collections to Check:"
echo "  → PurchaseEvents"
echo "     Filter by userId == '$TEST_USER_ID'"
echo ""
echo "  → Users/{phone}/user_points/balance"
echo "     Check 'earned' field incremented"
echo ""
echo "  → Users/{phone}"
echo "     Check 'totalReferralEarnings' field incremented"
echo ""
echo "  → RewardsLedger"
echo "     Check for new entry with current timestamp"
echo ""

echo "Functions Logs:"
echo "  → handleRevenueCatWebhook"
echo "     Look for: 'Created PurchaseEvent for referral processing'"
echo ""
echo "  → processReferralReward"
echo "     Look for: 'Referral reward processed'"
echo ""

echo "================================"
echo "Test Complete!"
echo "================================"
echo ""
echo "Summary of Fixes Applied:"
echo "  1. ✅ Added PurchaseEvents creation to handleInitialPurchase"
echo "  2. ✅ Added PurchaseEvents creation to handleRenewal"
echo "  3. ✅ Added user_points/balance update to processReferralReward"
echo "  4. ✅ Deployed both functions successfully"
echo ""
echo "Next Steps:"
echo "  1. Check Firestore for PurchaseEvents documents"
echo "  2. Verify processReferralReward logs show execution"
echo "  3. Confirm points appear in user_points/balance subcollection"
echo "  4. Test with real user who has referredBy field set"
echo ""
