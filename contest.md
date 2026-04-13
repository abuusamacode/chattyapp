
## Where Admin Adds New Fields

### **Contest Document (Parent) - Admin Configuration**

These fields are set **once** when creating a contest:

| Field | Type | Purpose | Where Set | Example |
|-------|------|---------|-----------|---------|
| `entryPrice` | int | Cost per entry in points | Contest creation | 50 |
| **`contestFeePercentage`** | double (optional) | Fee % deducted from prize pool | Contest creation | 10.0 (= 10%) |
| **`entryWinnerCoefficient`** | double (optional) | Winner ratio coefficient | Contest creation | 0.015 (= 1 winner per ~67 entries) |
| `totalWinner` | int | Used for legacy system only | Contest creation | 3 |

**Legacy fields (deprecated but still supported):**

- `entryLimitThreshold` - Old system only
- `increasePercentage` - Old system only
- `useDynamicPricing` - Old system only

---

### **Instance Document (Subcollection) - Auto-Calculated**

These fields are **automatically calculated** by Cloud Function after each entry:

| Field | Calculated By | When Updated | Formula |
|-------|---------------|--------------|---------|
| **`numberOfWinners`** | Cloud Function | After each entry | `max(1, floor(totalEntries × entryWinnerCoefficient))` |
| **`displayPrizePool`** | Cloud Function | After each entry | `totalEntries × entryPrice` |
| **`actualPrizePool`** | Cloud Function | After each entry | `floor(displayPrizePool - (displayPrizePool × fee%/100))` |
| **`actualWinningPrize`** | Cloud Function | After each entry | `floor(actualPrizePool / numberOfWinners)` |

---

### **Example Workflow**

**Admin creates contest with:**

```
Contest:
├─ entryPrice: 50 points
├─ contestFeePercentage: 10% ← Admin sets this
├─ entryWinnerCoefficient: 0.015 ← Admin sets this
└─ totalWinner: 3 (legacy, not used in new system)
```

**After user joins (120 entries), Cloud Function calculates Instance:**

```
Instance (auto-calculated):
├─ displayPrizePool: 120 × 50 = 6000 points
├─ numberOfWinners: max(1, floor(120 × 0.015)) = 2 winners
├─ actualPrizePool: floor(6000 - (6000 × 10/100)) = 5400 points
└─ actualWinningPrize: floor(5400 / 2) = 2700 points per winner
```

---

### **Admin UI for New Fields**

When creating a contest in the app, admin should have input fields for:

1. **Entry Price** (existing) - e.g., 50
2. **Contest Fee Percentage** (NEW) - e.g., 10.0 (leave blank if no fee)
3. **Entry Winner Coefficient** (NEW) - e.g., 0.015 (defaults to 0.015 if not set)

**Testing in CreateTestContestDialog:**

- ✅ "New System" mode sets both new fields
- ✅ "Legacy System" mode sets old fields (for backward compatibility)
- ✅ "Quick Test" mode uses: fee=10%, coefficient=0.015

---

### **Summary**

| Where | Fields | Added By |
|-------|--------|----------|
| **Contest Document** | `entryPrice`, `contestFeePercentage`, `entryWinnerCoefficient` | Admin (at creation) |
| **Instance Document** | `numberOfWinners`, `displayPrizePool`, `actualPrizePool`, `actualWinningPrize` | Cloud Function (auto-calculated) |
