/**
 * Chattick Firestore Security Rules – Emulator Unit Tests
 *
 * Run with the Firestore emulator active:
 *   firebase emulators:start --only firestore --project chattick-rules-test
 *
 * Then in a separate terminal (or use the npm test:ci script):
 *   cd ChattickApp/test/rules && npm test
 *
 * The emulator must be listening on localhost:8080 (default).
 */

const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require("@firebase/rules-unit-testing");
const {
  doc,
  getDoc,
  setDoc,
  addDoc,
  updateDoc,
  deleteDoc,
  collection,
  arrayUnion,
} = require("firebase/firestore");
const fs = require("fs");
const path = require("path");

// ── Constants ──────────────────────────────────────────────────────────────

const RULES_PATH = path.resolve(__dirname, "../../firestore.rules");
const PROJECT_ID = "chattick-rules-test";

// Test identities
const ALICE_UID   = "alice-uid";
const ALICE_PHONE = "+12025550100";
const BOB_UID     = "bob-uid";
const BOB_PHONE   = "+12025550101";
const ADMIN_UID   = "admin-uid";
const ADMIN_PHONE = "+12025550199";

// ── Test Environment Setup ─────────────────────────────────────────────────

let testEnv;

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: fs.readFileSync(RULES_PATH, "utf8"),
      host: "127.0.0.1",
      port: 8080,
    },
  });
});

afterAll(async () => {
  await testEnv.cleanup();
});

afterEach(async () => {
  await testEnv.clearFirestore();
});

// ── Helpers ────────────────────────────────────────────────────────────────

/** Returns a Firestore instance for an unauthenticated caller. */
function anonDb() {
  return testEnv.unauthenticatedContext().firestore();
}

/** Returns a Firestore instance authenticated as Alice (phone auth). */
function aliceDb() {
  return testEnv
    .authenticatedContext(ALICE_UID, { phone_number: ALICE_PHONE })
    .firestore();
}

/** Returns a Firestore instance authenticated as Bob (phone auth). */
function bobDb() {
  return testEnv
    .authenticatedContext(BOB_UID, { phone_number: BOB_PHONE })
    .firestore();
}

/** Returns a Firestore instance authenticated as admin (phone auth). */
function adminDb() {
  return testEnv
    .authenticatedContext(ADMIN_UID, { phone_number: ADMIN_PHONE })
    .firestore();
}

/**
 * Seeds data into Firestore bypassing security rules.
 * Use this in beforeEach to set up documents that rules depend on.
 */
async function seedData(fn) {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await fn(ctx.firestore());
  });
}

// ── Tests ──────────────────────────────────────────────────────────────────

// ── 1. Unauthenticated access ──────────────────────────────────────────────
describe("Unauthenticated access – all collections denied", () => {
  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "Users", ALICE_PHONE), { name: "Alice" });
      await setDoc(doc(db, "plans", "basic"), { name: "Basic" });
      await setDoc(doc(db, "Contests", "c1"), { status: "active" });
    });
  });

  test("cannot read Users", async () => {
    await assertFails(getDoc(doc(anonDb(), "Users", ALICE_PHONE)));
  });

  test("cannot write Users", async () => {
    await assertFails(setDoc(doc(anonDb(), "Users", "new-user"), { name: "X" }));
  });

  test("cannot read public content (plans)", async () => {
    await assertFails(getDoc(doc(anonDb(), "plans", "basic")));
  });

  test("cannot read Contests", async () => {
    await assertFails(getDoc(doc(anonDb(), "Contests", "c1")));
  });

  test("cannot read or write server-only AnalyticsEvents", async () => {
    await assertFails(getDoc(doc(anonDb(), "AnalyticsEvents", "e1")));
    await assertFails(addDoc(collection(anonDb(), "AnalyticsEvents"), { type: "test" }));
  });
});

// ── 2. Users collection – owner-only ──────────────────────────────────────
describe("Users collection – owner-only read/write", () => {
  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "Users", ALICE_PHONE), {
        name: "Alice",
        phone: ALICE_PHONE,
      });
      await setDoc(doc(db, "Users", BOB_PHONE), {
        name: "Bob",
        phone: BOB_PHONE,
      });
    });
  });

  test("Alice can read her own profile", async () => {
    await assertSucceeds(getDoc(doc(aliceDb(), "Users", ALICE_PHONE)));
  });

  test("Alice cannot read Bob's profile", async () => {
    await assertFails(getDoc(doc(aliceDb(), "Users", BOB_PHONE)));
  });

  test("Alice can update her own profile", async () => {
    await assertSucceeds(
      updateDoc(doc(aliceDb(), "Users", ALICE_PHONE), { name: "Alice Updated" })
    );
  });

  test("Alice cannot update Bob's profile", async () => {
    await assertFails(
      updateDoc(doc(aliceDb(), "Users", BOB_PHONE), { name: "Hacked" })
    );
  });

  test("Alice can read her own Contacts subcollection", async () => {
    await seedData(async (db) => {
      await setDoc(
        doc(db, "Users", ALICE_PHONE, "Contacts", "contact1"),
        { phone: BOB_PHONE }
      );
    });
    await assertSucceeds(
      getDoc(doc(aliceDb(), "Users", ALICE_PHONE, "Contacts", "contact1"))
    );
  });

  test("Bob cannot read Alice's Contacts subcollection", async () => {
    await seedData(async (db) => {
      await setDoc(
        doc(db, "Users", ALICE_PHONE, "Contacts", "contact1"),
        { phone: BOB_PHONE }
      );
    });
    await assertFails(
      getDoc(doc(bobDb(), "Users", ALICE_PHONE, "Contacts", "contact1"))
    );
  });

  test("Alice can read her server-written user_points", async () => {
    await seedData(async (db) => {
      await setDoc(
        doc(db, "Users", ALICE_PHONE, "user_points", "balance"),
        { earned_points: 500 }
      );
    });
    await assertSucceeds(
      getDoc(doc(aliceDb(), "Users", ALICE_PHONE, "user_points", "balance"))
    );
  });

  test("Alice cannot write her user_points (server-only)", async () => {
    await assertFails(
      setDoc(
        doc(aliceDb(), "Users", ALICE_PHONE, "user_points", "balance"),
        { earned_points: 99999 }
      )
    );
  });

  test("Alice cannot write her RewardHistory (server-only)", async () => {
    await assertFails(
      addDoc(collection(aliceDb(), "Users", ALICE_PHONE, "RewardHistory"), {
        reward: 100,
        type: "fake",
      })
    );
  });
});

// ── 3. Groups – member-only access ────────────────────────────────────────
describe("Groups – member-gated read, group-admin write", () => {
  const GROUP_ID = "group1";

  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "Groups", GROUP_ID), {
        name: "Test Group",
        members: [ALICE_PHONE],
        creatorId: ALICE_PHONE,
        admins: [ALICE_PHONE],
      });
    });
  });

  test("Alice (member) can read the group", async () => {
    await assertSucceeds(getDoc(doc(aliceDb(), "Groups", GROUP_ID)));
  });

  test("Bob (non-member) cannot read the group", async () => {
    await assertFails(getDoc(doc(bobDb(), "Groups", GROUP_ID)));
  });

  test("Alice (group admin) can update the group", async () => {
    await assertSucceeds(
      updateDoc(doc(aliceDb(), "Groups", GROUP_ID), { name: "Renamed Group" })
    );
  });

  test("Bob cannot update a group he does not belong to", async () => {
    await assertFails(
      updateDoc(doc(bobDb(), "Groups", GROUP_ID), { name: "Hacked" })
    );
  });

  test("signed-in user can create a group they are a member of", async () => {
    await assertSucceeds(
      setDoc(doc(aliceDb(), "Groups", "new-group"), {
        name: "New Group",
        members: [ALICE_PHONE],
        creatorId: ALICE_PHONE,
      })
    );
  });

  test("signed-in user cannot create a group that excludes themselves", async () => {
    await assertFails(
      setDoc(doc(bobDb(), "Groups", "fake-group"), {
        name: "Fake",
        members: [ALICE_PHONE], // Bob not in members
        creatorId: BOB_PHONE,
      })
    );
  });
});

// ── 4. Contests – signed-in read, admin write, instance join ─────────────
describe("Contests – signed-in read, admin write, member update on instances", () => {
  const CONTEST_ID = "contest1";
  const INSTANCE_ID = "instance1";

  beforeEach(async () => {
    // Seed admin record so isAdmin() resolves for ADMIN_UID
    await seedData(async (db) => {
      await setDoc(doc(db, "Admins", ADMIN_UID), {});
      await setDoc(doc(db, "Contests", CONTEST_ID), {
        contestName: "Daily Contest",
        status: "active",
        contestType: "daily",
        entryPrice: 50,
      });
      await setDoc(
        doc(db, "Contests", CONTEST_ID, "instances", INSTANCE_ID),
        {
          instanceNumber: 1,
          status: "active",
          participants: [],
        }
      );
    });
  });

  test("Alice (signed-in) can read Contests", async () => {
    await assertSucceeds(getDoc(doc(aliceDb(), "Contests", CONTEST_ID)));
  });

  test("anonymous cannot read Contests", async () => {
    await assertFails(getDoc(doc(anonDb(), "Contests", CONTEST_ID)));
  });

  test("Alice cannot write (create/update) Contests", async () => {
    await assertFails(
      updateDoc(doc(aliceDb(), "Contests", CONTEST_ID), { status: "cancelled" })
    );
  });

  test("admin can write Contests", async () => {
    await assertSucceeds(
      updateDoc(doc(adminDb(), "Contests", CONTEST_ID), { status: "cancelled" })
    );
  });

  test("Alice can read contest instances", async () => {
    await assertSucceeds(
      getDoc(doc(aliceDb(), "Contests", CONTEST_ID, "instances", INSTANCE_ID))
    );
  });

  test("Alice can update an instance (join contest)", async () => {
    await assertSucceeds(
      updateDoc(
        doc(aliceDb(), "Contests", CONTEST_ID, "instances", INSTANCE_ID),
        {
          participants: arrayUnion({
            userId: ALICE_PHONE,
            HDID: "ALICE123",
            entries: 1,
          }),
        }
      )
    );
  });

  test("anonymous cannot update an instance", async () => {
    await assertFails(
      updateDoc(
        doc(anonDb(), "Contests", CONTEST_ID, "instances", INSTANCE_ID),
        { participants: [] }
      )
    );
  });

  test("only admin can delete an instance", async () => {
    await assertFails(
      deleteDoc(
        doc(aliceDb(), "Contests", CONTEST_ID, "instances", INSTANCE_ID)
      )
    );
    await assertSucceeds(
      deleteDoc(
        doc(adminDb(), "Contests", CONTEST_ID, "instances", INSTANCE_ID)
      )
    );
  });
});

// ── 5. ContestProfiles – signed-in read, owner write ──────────────────────
describe("ContestProfiles – signed-in read, owner write only", () => {
  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "ContestProfiles", ALICE_PHONE), {
        name: "Alice",
        HDID: "ALICE-HDID",
        userId: ALICE_PHONE,
        status: "approved",
      });
    });
  });

  test("Alice can read her own ContestProfile", async () => {
    await assertSucceeds(
      getDoc(doc(aliceDb(), "ContestProfiles", ALICE_PHONE))
    );
  });

  test("Bob can read Alice's ContestProfile (leaderboard support)", async () => {
    await assertSucceeds(
      getDoc(doc(bobDb(), "ContestProfiles", ALICE_PHONE))
    );
  });

  test("Alice can write her own ContestProfile", async () => {
    await assertSucceeds(
      updateDoc(doc(aliceDb(), "ContestProfiles", ALICE_PHONE), {
        address: "123 Main St",
      })
    );
  });

  test("Bob cannot write Alice's ContestProfile", async () => {
    await assertFails(
      updateDoc(doc(bobDb(), "ContestProfiles", ALICE_PHONE), {
        status: "approved",
      })
    );
  });

  test("Alice can write her ParticipatedContests subcollection", async () => {
    await assertSucceeds(
      setDoc(
        doc(aliceDb(), "ContestProfiles", ALICE_PHONE, "ParticipatedContests", "c1"),
        { contestId: "c1", joinedAt: new Date() }
      )
    );
  });

  test("Bob cannot write Alice's ParticipatedContests", async () => {
    await assertFails(
      setDoc(
        doc(bobDb(), "ContestProfiles", ALICE_PHONE, "ParticipatedContests", "c1"),
        { contestId: "c1" }
      )
    );
  });

  test("anonymous cannot read ContestProfiles", async () => {
    await assertFails(
      getDoc(doc(anonDb(), "ContestProfiles", ALICE_PHONE))
    );
  });
});

// ── 6. Server-only collections – all client access denied ─────────────────
describe("Server-only collections – deny all client access", () => {
  const serverOnlyCollections = [
    "AnalyticsEvents",
    "analytics_metrics",
    "PurchaseEvents",
    "PayoutIndex",
    "RewardsLedger",
    "ReferralClicks",
    "FraudFlags",
  ];

  beforeEach(async () => {
    await seedData(async (db) => {
      for (const col of serverOnlyCollections) {
        await setDoc(doc(db, col, "doc1"), { value: "secret" });
      }
    });
  });

  for (const col of serverOnlyCollections) {
    test(`${col}: authenticated user cannot read`, async () => {
      await assertFails(getDoc(doc(aliceDb(), col, "doc1")));
    });

    test(`${col}: authenticated user cannot write`, async () => {
      await assertFails(
        addDoc(collection(aliceDb(), col), { value: "injected" })
      );
    });
  }
});

// ── 7. RewardsLedger – fully server-only ──────────────────────────────────
describe("RewardsLedger – no client read even for inviter/invitee", () => {
  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "RewardsLedger", "entry1"), {
        inviterId: ALICE_PHONE,
        inviteeId: BOB_PHONE,
        amount: 100,
      });
    });
  });

  test("Alice (as inviter) cannot read RewardsLedger", async () => {
    await assertFails(getDoc(doc(aliceDb(), "RewardsLedger", "entry1")));
  });

  test("Bob (as invitee) cannot read RewardsLedger", async () => {
    await assertFails(getDoc(doc(bobDb(), "RewardsLedger", "entry1")));
  });

  test("nobody can write to RewardsLedger", async () => {
    await assertFails(
      addDoc(collection(aliceDb(), "RewardsLedger"), {
        inviterId: ALICE_PHONE,
        inviteeId: BOB_PHONE,
        amount: 9999,
      })
    );
  });
});

// ── 8. Referrals – inviter/invitee read, no client write ──────────────────
describe("Referrals – party-only read, server-only write", () => {
  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "Referrals", "ref1"), {
        inviterId: ALICE_PHONE,
        inviteeId: BOB_PHONE,
        method: "manual",
      });
    });
  });

  test("Alice (inviter) can read her Referral", async () => {
    await assertSucceeds(getDoc(doc(aliceDb(), "Referrals", "ref1")));
  });

  test("Bob (invitee) can read the Referral", async () => {
    await assertSucceeds(getDoc(doc(bobDb(), "Referrals", "ref1")));
  });

  test("anonymous cannot read Referrals", async () => {
    await assertFails(getDoc(doc(anonDb(), "Referrals", "ref1")));
  });

  test("Alice cannot write to Referrals", async () => {
    await assertFails(
      addDoc(collection(aliceDb(), "Referrals"), {
        inviterId: ALICE_PHONE,
        inviteeId: BOB_PHONE,
      })
    );
  });
});

// ── 9. Admins – self-read only, no client write ────────────────────────────
describe("Admins – self-read only, no write", () => {
  // A second admin distinct from ADMIN_UID, used to test cross-admin read denial.
  const ADMIN2_UID = "admin2-uid";

  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "Admins", ADMIN_UID), {});
      await setDoc(doc(db, "Admins", ADMIN2_UID), {});
      // Alice (ALICE_UID) is intentionally NOT in Admins — she is a regular user.
    });
  });

  test("admin can read their own Admins document", async () => {
    await assertSucceeds(getDoc(doc(adminDb(), "Admins", ADMIN_UID)));
  });

  test("admin cannot read another admin's document", async () => {
    await assertFails(getDoc(doc(adminDb(), "Admins", ADMIN2_UID)));
  });

  test("regular user cannot read any Admins document", async () => {
    // Alice is not in the Admins collection; she must not read any admin doc.
    await assertFails(getDoc(doc(aliceDb(), "Admins", ADMIN_UID)));
  });

  test("nobody can write to Admins", async () => {
    await assertFails(
      setDoc(doc(aliceDb(), "Admins", ALICE_UID), {})
    );
  });
});

// ── 10. Public content – signed-in read, admin write ──────────────────────
describe("Public content – signed-in read, admin write only", () => {
  const contentCollections = [
    "plans",
    "faqs",
    "tutorials",
    "gifts",
    "categories",
    "allowedCountries",
    "supportCategories",
    "AppData",
    "Settings",
    "pointsBundles",
    "rewards",
    "contestOccurrences",
    "ReportCategories",
    "ReferralConfig",
  ];

  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "Admins", ADMIN_UID), {});
      for (const col of contentCollections) {
        await setDoc(doc(db, col, "item1"), { value: "data" });
      }
    });
  });

  for (const col of contentCollections) {
    test(`${col}: signed-in user can read`, async () => {
      await assertSucceeds(getDoc(doc(aliceDb(), col, "item1")));
    });

    test(`${col}: anonymous cannot read`, async () => {
      await assertFails(getDoc(doc(anonDb(), col, "item1")));
    });

    test(`${col}: regular user cannot write`, async () => {
      await assertFails(
        updateDoc(doc(aliceDb(), col, "item1"), { value: "tampered" })
      );
    });

    test(`${col}: admin can write`, async () => {
      await assertSucceeds(
        updateDoc(doc(adminDb(), col, "item1"), { value: "updated" })
      );
    });
  }
});

// ── 11. WithdrawalRequests – owner/admin read, owner creates requests ──────
describe("WithdrawalRequests – owner/admin access", () => {
  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "Admins", ADMIN_UID), {});
      await setDoc(doc(db, "WithdrawalRequests", ALICE_PHONE), {
        totalRequested: 100,
      });
      await setDoc(
        doc(db, "WithdrawalRequests", ALICE_PHONE, "Requests", "req1"),
        { amount: 50, status: "pending" }
      );
    });
  });

  test("Alice can read her own WithdrawalRequests", async () => {
    await assertSucceeds(
      getDoc(doc(aliceDb(), "WithdrawalRequests", ALICE_PHONE))
    );
  });

  test("Bob cannot read Alice's WithdrawalRequests", async () => {
    await assertFails(
      getDoc(doc(bobDb(), "WithdrawalRequests", ALICE_PHONE))
    );
  });

  test("admin can read any WithdrawalRequests", async () => {
    await assertSucceeds(
      getDoc(doc(adminDb(), "WithdrawalRequests", ALICE_PHONE))
    );
  });

  test("Alice cannot write top-level WithdrawalRequests doc (server-only)", async () => {
    await assertFails(
      setDoc(doc(aliceDb(), "WithdrawalRequests", ALICE_PHONE), {
        totalRequested: 9999,
      })
    );
  });

  test("Alice can create a withdrawal Request in her subcollection", async () => {
    await assertSucceeds(
      addDoc(
        collection(aliceDb(), "WithdrawalRequests", ALICE_PHONE, "Requests"),
        { amount: 25, status: "pending" }
      )
    );
  });

  test("Alice cannot update or delete a Request (admin only)", async () => {
    await assertFails(
      updateDoc(
        doc(aliceDb(), "WithdrawalRequests", ALICE_PHONE, "Requests", "req1"),
        { status: "approved" }
      )
    );
  });
});

// ── 12. Scheduled Messages – owner only ───────────────────────────────────
describe("scheduledMessages – owner (by phone) only", () => {
  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "scheduledMessages", "msg1"), {
        senderId: ALICE_PHONE,
        body: "Hello future!",
        scheduledAt: new Date(),
      });
    });
  });

  test("Alice can read her own scheduled message", async () => {
    await assertSucceeds(
      getDoc(doc(aliceDb(), "scheduledMessages", "msg1"))
    );
  });

  test("Bob cannot read Alice's scheduled message", async () => {
    await assertFails(
      getDoc(doc(bobDb(), "scheduledMessages", "msg1"))
    );
  });

  test("Alice can create a scheduled message with her senderId", async () => {
    await assertSucceeds(
      addDoc(collection(aliceDb(), "scheduledMessages"), {
        senderId: ALICE_PHONE,
        body: "Reminder",
        scheduledAt: new Date(),
      })
    );
  });

  test("Bob cannot create a scheduled message with Alice's senderId", async () => {
    await assertFails(
      addDoc(collection(bobDb(), "scheduledMessages"), {
        senderId: ALICE_PHONE,
        body: "Fake message",
        scheduledAt: new Date(),
      })
    );
  });

  test("Alice can delete her own scheduled message", async () => {
    await assertSucceeds(
      deleteDoc(doc(aliceDb(), "scheduledMessages", "msg1"))
    );
  });
});

// ── 13. Reporting – create-only for users, admin manages ──────────────────
describe("reported_chats / reported_groups – create-only, admin manages", () => {
  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "Admins", ADMIN_UID), {});
      await setDoc(doc(db, "reported_chats", "report1"), {
        reportedBy: ALICE_PHONE,
        reason: "spam",
      });
      await setDoc(doc(db, "reported_groups", "report1"), {
        reportedBy: ALICE_PHONE,
        reason: "harassment",
      });
    });
  });

  test("Alice can create a chat report", async () => {
    await assertSucceeds(
      addDoc(collection(aliceDb(), "reported_chats"), {
        reportedBy: ALICE_PHONE,
        reason: "spam",
      })
    );
  });

  test("Alice cannot read chat reports (admin only)", async () => {
    await assertFails(
      getDoc(doc(aliceDb(), "reported_chats", "report1"))
    );
  });

  test("admin can read and delete chat reports", async () => {
    await assertSucceeds(
      getDoc(doc(adminDb(), "reported_chats", "report1"))
    );
    await assertSucceeds(
      deleteDoc(doc(adminDb(), "reported_chats", "report1"))
    );
  });

  test("Alice can create a group report", async () => {
    await assertSucceeds(
      addDoc(collection(aliceDb(), "reported_groups"), {
        reportedBy: ALICE_PHONE,
        reason: "harassment",
      })
    );
  });

  test("Alice cannot read group reports (admin only)", async () => {
    await assertFails(
      getDoc(doc(aliceDb(), "reported_groups", "report1"))
    );
  });
});

// ── 14. temp – creator-only CRUD ──────────────────────────────────────────
describe("temp collection – creator-only after create", () => {
  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "temp", "t1"), { userId: ALICE_UID, data: "callSignal" });
    });
  });

  test("Alice can read her own temp doc", async () => {
    await assertSucceeds(getDoc(doc(aliceDb(), "temp", "t1")));
  });

  test("Bob cannot read Alice's temp doc", async () => {
    await assertFails(getDoc(doc(bobDb(), "temp", "t1")));
  });

  test("any signed-in user can create a temp doc", async () => {
    await assertSucceeds(
      setDoc(doc(bobDb(), "temp", "t2"), { userId: BOB_UID, data: "signal" })
    );
  });

  test("Alice can delete her own temp doc", async () => {
    await assertSucceeds(deleteDoc(doc(aliceDb(), "temp", "t1")));
  });

  test("Bob cannot delete Alice's temp doc", async () => {
    await assertFails(deleteDoc(doc(bobDb(), "temp", "t1")));
  });
});

// ── 15. UserContestHistory – owner read, server write ─────────────────────
describe("UserContestHistory – owner read, server-only write", () => {
  beforeEach(async () => {
    await seedData(async (db) => {
      await setDoc(doc(db, "UserContestHistory", ALICE_PHONE), {
        userId: ALICE_PHONE,
        contests: [],
      });
    });
  });

  test("Alice can read her own UserContestHistory", async () => {
    await assertSucceeds(
      getDoc(doc(aliceDb(), "UserContestHistory", ALICE_PHONE))
    );
  });

  test("Bob cannot read Alice's UserContestHistory", async () => {
    await assertFails(
      getDoc(doc(bobDb(), "UserContestHistory", ALICE_PHONE))
    );
  });

  test("Alice cannot write UserContestHistory (server-only)", async () => {
    await assertFails(
      setDoc(doc(aliceDb(), "UserContestHistory", ALICE_PHONE), {
        userId: ALICE_PHONE,
        contests: [{ contestId: "fake", didWin: true, amountWon: 9999 }],
      })
    );
  });
});
