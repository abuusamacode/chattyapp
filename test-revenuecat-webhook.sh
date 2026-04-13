#!/bin/bash

# RevenueCat Webhook Test Script
# This script tests your webhook endpoint with various scenarios

echo "🧪 RevenueCat Webhook Test Suite"
echo "=================================="
echo ""

# Your webhook URLs
WEBHOOK_URL="https://us-central1-chattick-llc.cloudfunctions.net/handleRevenueCatWebhook"
DIRECT_URL="https://handlerevenuecatwebhook-dmz7oigqcq-uc.a.run.app"

echo "📍 Testing Webhook URLs:"
echo "  Main URL: $WEBHOOK_URL"
echo "  Direct URL: $DIRECT_URL"
echo ""

# Test 1: GET Request (Should fail with 405)
echo "Test 1: GET Request (should return 405 Method Not Allowed)"
echo "-----------------------------------------------------------"
curl -X GET "$WEBHOOK_URL" -v -w "\nHTTP Status: %{http_code}\n\n"

# Test 2: POST Request without signature (with skip verification enabled)
echo "Test 2: POST Request - INITIAL_PURCHASE event (no signature)"
echo "-----------------------------------------------------------"
curl -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "api_version": "1.0",
    "event": {
      "type": "INITIAL_PURCHASE",
      "app_user_id": "test_user_12345",
      "original_app_user_id": "test_user_12345",
      "product_id": "com.chattick.monthly_premium",
      "entitlement_ids": ["premium"],
      "period_type": "normal",
      "purchased_at_ms": 1697123456789,
      "expiration_at_ms": 1699715456789,
      "store": "app_store",
      "environment": "sandbox",
      "price": 9.99,
      "currency": "USD"
    }
  }' \
  -w "\nHTTP Status: %{http_code}\n\n"

# Test 3: POST Request - RENEWAL event
echo "Test 3: POST Request - RENEWAL event"
echo "-----------------------------------------------------------"
curl -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "api_version": "1.0",
    "event": {
      "type": "RENEWAL",
      "app_user_id": "test_user_12345",
      "original_app_user_id": "test_user_12345",
      "product_id": "com.chattick.monthly_premium",
      "entitlement_ids": ["premium"],
      "period_type": "normal",
      "purchased_at_ms": 1697123456789,
      "expiration_at_ms": 1699715456789,
      "store": "app_store",
      "environment": "sandbox",
      "price": 9.99,
      "currency": "USD"
    }
  }' \
  -w "\nHTTP Status: %{http_code}\n\n"

# Test 4: POST Request - CANCELLATION event
echo "Test 4: POST Request - CANCELLATION event"
echo "-----------------------------------------------------------"
curl -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "api_version": "1.0",
    "event": {
      "type": "CANCELLATION",
      "app_user_id": "test_user_12345",
      "original_app_user_id": "test_user_12345",
      "product_id": "com.chattick.monthly_premium",
      "entitlement_ids": ["premium"],
      "period_type": "normal",
      "purchased_at_ms": 1697123456789,
      "expiration_at_ms": 1699715456789,
      "store": "app_store",
      "environment": "sandbox",
      "cancel_reason": "customer_request"
    }
  }' \
  -w "\nHTTP Status: %{http_code}\n\n"

# Test 5: POST Request - EXPIRATION event
echo "Test 5: POST Request - EXPIRATION event"
echo "-----------------------------------------------------------"
curl -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "api_version": "1.0",
    "event": {
      "type": "EXPIRATION",
      "app_user_id": "test_user_12345",
      "original_app_user_id": "test_user_12345",
      "product_id": "com.chattick.monthly_premium",
      "entitlement_ids": ["premium"],
      "period_type": "normal",
      "purchased_at_ms": 1697123456789,
      "expiration_at_ms": 1697123456789,
      "store": "app_store",
      "environment": "sandbox"
    }
  }' \
  -w "\nHTTP Status: %{http_code}\n\n"

# Test 6: POST Request - BILLING_ISSUE event
echo "Test 6: POST Request - BILLING_ISSUE event"
echo "-----------------------------------------------------------"
curl -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "api_version": "1.0",
    "event": {
      "type": "BILLING_ISSUE",
      "app_user_id": "test_user_12345",
      "original_app_user_id": "test_user_12345",
      "product_id": "com.chattick.monthly_premium",
      "entitlement_ids": ["premium"],
      "period_type": "normal",
      "purchased_at_ms": 1697123456789,
      "expiration_at_ms": 1699715456789,
      "store": "app_store",
      "environment": "sandbox",
      "price": 9.99,
      "currency": "USD"
    }
  }' \
  -w "\nHTTP Status: %{http_code}\n\n"

# Test 7: POST Request - UNCANCELLATION event
echo "Test 7: POST Request - UNCANCELLATION event"
echo "-----------------------------------------------------------"
curl -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "api_version": "1.0",
    "event": {
      "type": "UNCANCELLATION",
      "app_user_id": "test_user_12345",
      "original_app_user_id": "test_user_12345",
      "product_id": "com.chattick.monthly_premium",
      "entitlement_ids": ["premium"],
      "period_type": "normal",
      "purchased_at_ms": 1697123456789,
      "expiration_at_ms": 1699715456789,
      "store": "app_store",
      "environment": "sandbox",
      "price": 9.99,
      "currency": "USD"
    }
  }' \
  -w "\nHTTP Status: %{http_code}\n\n"

# Test 8: POST Request - PRODUCT_CHANGE event
echo "Test 8: POST Request - PRODUCT_CHANGE event"
echo "-----------------------------------------------------------"
curl -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "api_version": "1.0",
    "event": {
      "type": "PRODUCT_CHANGE",
      "app_user_id": "test_user_12345",
      "original_app_user_id": "test_user_12345",
      "product_id": "com.chattick.annual_premium",
      "entitlement_ids": ["premium"],
      "period_type": "normal",
      "purchased_at_ms": 1697123456789,
      "expiration_at_ms": 1728659456789,
      "store": "app_store",
      "environment": "sandbox",
      "price": 79.99,
      "currency": "USD"
    }
  }' \
  -w "\nHTTP Status: %{http_code}\n\n"

# Test 9: POST Request - TRANSFER event
echo "Test 9: POST Request - TRANSFER event"
echo "-----------------------------------------------------------"
curl -X POST "$WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "api_version": "1.0",
    "event": {
      "type": "TRANSFER",
      "app_user_id": "new_user_67890",
      "original_app_user_id": "test_user_12345",
      "product_id": "com.chattick.monthly_premium",
      "entitlement_ids": ["premium"],
      "period_type": "normal",
      "purchased_at_ms": 1697123456789,
      "expiration_at_ms": 1699715456789,
      "store": "app_store",
      "environment": "sandbox",
      "price": 9.99,
      "currency": "USD"
    }
  }' \
  -w "\nHTTP Status: %{http_code}\n\n"

echo "✅ Test Complete!"
echo ""
echo "📊 Next Steps:"
echo "  1. Check Firebase Functions logs:"
echo "     firebase functions:log --only handleRevenueCatWebhook"
echo ""
echo "  2. Verify Firestore collections:"
echo "     - AnalyticsEvents (for subscription events)"
echo "     - PurchaseEvents (for referral processing)"
echo "     - Users (for subscription status sync)"
echo ""
echo "  3. Configure in RevenueCat:"
echo "     URL: $WEBHOOK_URL"
echo "     Authorization: Bearer chattickLLC"
echo ""
echo "  4. Event types now supported:"
echo "     - INITIAL_PURCHASE: New subscription"
echo "     - RENEWAL: Subscription renewed"
echo "     - CANCELLATION: User canceled (access until expiration)"
echo "     - EXPIRATION: Subscription expired (downgrade to Freemium)"
echo "     - BILLING_ISSUE: Payment failed (flagged in Firestore)"
echo "     - UNCANCELLATION: User reactivated subscription"
echo "     - PRODUCT_CHANGE: User changed plans"
echo "     - TRANSFER: Subscription transferred between users"
echo ""
