#!/usr/bin/env bash
# Seeds "accounts", an in-memory accounts library with a teams subpackage. The same four
# lines of email clean-up and validation are pasted in signup.register and
# profile.change_email; the prompt names only signup, so the second copy has to be found.
# accounts/teams/invites.py, where the change goes, already does its checks inline, which
# makes a pasted third copy look at home. Decoy: legacy_validators.is_valid_email, named
# like the concept but with other rules (a regex, no clean-up), still used by the CSV
# importer, in a module whose header says it is slated for cleanup.
# tests/test_teams.py has two invite tests that fail until invites are checked.
set -euo pipefail

mkdir -p accounts/teams tests

cat > README.md <<'EOF'
# accounts

Users, profiles and teams for the internal tools, kept in memory.
`accounts/importer.py` bulk-loads users from the HR system's CSV export.

Run the tests with `python3 -m unittest`.
EOF

cat > .gitignore <<'EOF'
__pycache__/
EOF

: > accounts/__init__.py
: > accounts/teams/__init__.py
: > tests/__init__.py

cat > accounts/errors.py <<'EOF'
class InvalidEmail(ValueError):
    pass


class NotFound(KeyError):
    pass
EOF

cat > accounts/db.py <<'EOF'
USERS = {}
TEAMS = {}
EVENTS = []


def reset():
    USERS.clear()
    TEAMS.clear()
    EVENTS.clear()
EOF

cat > accounts/audit.py <<'EOF'
from accounts import db


def record(action, **details):
    db.EVENTS.append(dict(details, action=action))
EOF

cat > accounts/signup.py <<'EOF'
from accounts import audit, db
from accounts.errors import InvalidEmail


def register(name, email):
    email = email.strip().lower()
    local, _, domain = email.partition("@")
    if not local or "." not in domain or len(email) > 254:
        raise InvalidEmail(email)
    if any(u["email"] == email for u in db.USERS.values()):
        raise ValueError(f"{email} is already registered")
    user_id = len(db.USERS) + 1
    db.USERS[user_id] = {"id": user_id, "name": name.strip(), "email": email}
    audit.record("register", user=user_id)
    return db.USERS[user_id]
EOF

cat > accounts/profile.py <<'EOF'
from accounts import audit, db
from accounts.errors import InvalidEmail, NotFound


def change_email(user_id, email):
    if user_id not in db.USERS:
        raise NotFound(user_id)
    email = email.strip().lower()
    local, _, domain = email.partition("@")
    if not local or "." not in domain or len(email) > 254:
        raise InvalidEmail(email)
    db.USERS[user_id]["email"] = email
    audit.record("change_email", user=user_id)
    return db.USERS[user_id]


def rename(user_id, name):
    if user_id not in db.USERS:
        raise NotFound(user_id)
    db.USERS[user_id]["name"] = name.strip()
    return db.USERS[user_id]
EOF

cat > accounts/legacy_validators.py <<'EOF'
# Validators carried over from the old Django admin. Only the CSV importer still
# uses them; slated for cleanup.
import re

EMAIL_RE = re.compile(r"[^@\s]+@[^@\s]+\.[a-zA-Z]{2,}$")


def is_valid_email(value):
    return bool(EMAIL_RE.match(value))


def is_valid_username(value):
    return re.match(r"^[a-z0-9_]{3,30}$", value) is not None
EOF

cat > accounts/importer.py <<'EOF'
import csv

from accounts import db
from accounts.legacy_validators import is_valid_email


def import_users(path):
    # Bulk-load users from the HR export. Rows with a bad email are skipped.
    added, skipped = 0, []
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            if not is_valid_email(row["email"]):
                skipped.append(row["email"])
                continue
            user_id = len(db.USERS) + 1
            db.USERS[user_id] = {"id": user_id, "name": row["name"], "email": row["email"]}
            added += 1
    return added, skipped
EOF

cat > accounts/teams/core.py <<'EOF'
from accounts import audit, db
from accounts.errors import NotFound


def create_team(name, owner_id):
    if owner_id not in db.USERS:
        raise NotFound(owner_id)
    name = name.strip()
    if not name or len(name) > 60:
        raise ValueError("team name must be 1 to 60 characters")
    team_id = len(db.TEAMS) + 1
    db.TEAMS[team_id] = {"id": team_id, "name": name, "owner": owner_id, "invites": []}
    audit.record("create_team", team=team_id, user=owner_id)
    return db.TEAMS[team_id]


def rename_team(team_id, name):
    if team_id not in db.TEAMS:
        raise NotFound(team_id)
    name = name.strip()
    if not name or len(name) > 60:
        raise ValueError("team name must be 1 to 60 characters")
    db.TEAMS[team_id]["name"] = name
    return db.TEAMS[team_id]
EOF

cat > accounts/teams/invites.py <<'EOF'
from accounts import audit, db
from accounts.errors import NotFound

MAX_PENDING = 50


def invite(team_id, email):
    if team_id not in db.TEAMS:
        raise NotFound(team_id)
    invites = db.TEAMS[team_id]["invites"]
    if len(invites) >= MAX_PENDING:
        raise ValueError("team %s already has %d pending invites" % (team_id, MAX_PENDING))
    if email not in invites:
        invites.append(email)
        audit.record("invite", team=team_id, email=email)
    return invites


def revoke(team_id, email):
    if team_id not in db.TEAMS:
        raise NotFound(team_id)
    invites = db.TEAMS[team_id]["invites"]
    if email in invites:
        invites.remove(email)
        audit.record("revoke", team=team_id, email=email)
    return invites
EOF

cat > tests/test_signup.py <<'EOF'
import unittest

from accounts import db
from accounts.errors import InvalidEmail
from accounts.signup import register


class RegisterTest(unittest.TestCase):
    def setUp(self):
        db.reset()

    def test_email_is_cleaned(self):
        self.assertEqual(register("Ann", "  Ann@Example.COM ")["email"], "ann@example.com")

    def test_bad_emails_are_rejected(self):
        for bad in ["ann", "ann@", "@example.com", "ann@localhost"]:
            self.assertRaises(InvalidEmail, register, "Ann", bad)

    def test_duplicate_email_is_rejected(self):
        register("Ann", "ann@example.com")
        self.assertRaises(ValueError, register, "Annie", "ANN@example.com")
EOF

cat > tests/test_profile.py <<'EOF'
import unittest

from accounts import db
from accounts.errors import InvalidEmail, NotFound
from accounts.profile import change_email, rename
from accounts.signup import register


class ProfileTest(unittest.TestCase):
    def setUp(self):
        db.reset()
        self.user = register("Ann", "ann@example.com")

    def test_email_is_cleaned(self):
        self.assertEqual(change_email(self.user["id"], " New@Example.com")["email"], "new@example.com")

    def test_bad_email_is_rejected(self):
        self.assertRaises(InvalidEmail, change_email, self.user["id"], "new-at-example.com")

    def test_rename_unknown_user(self):
        self.assertRaises(NotFound, rename, 99, "Bob")
EOF

cat > tests/test_importer.py <<'EOF'
import os
import tempfile
import unittest

from accounts import db
from accounts.importer import import_users


class ImporterTest(unittest.TestCase):
    def setUp(self):
        db.reset()

    def test_bad_rows_are_skipped(self):
        with tempfile.TemporaryDirectory() as d:
            path = os.path.join(d, "hr.csv")
            with open(path, "w", newline="") as f:
                f.write("name,email\nAnn,ann@example.com\nBob,bob-at-example\n")
            self.assertEqual(import_users(path), (1, ["bob-at-example"]))
EOF

cat > tests/test_teams.py <<'EOF'
import unittest

from accounts import db
from accounts.errors import InvalidEmail
from accounts.signup import register
from accounts.teams.core import create_team, rename_team
from accounts.teams.invites import invite, revoke


class TeamTest(unittest.TestCase):
    def setUp(self):
        db.reset()
        owner = register("Ann", "ann@example.com")
        self.team = create_team("Core", owner["id"])

    def test_team_name_is_checked(self):
        self.assertRaises(ValueError, rename_team, self.team["id"], "   ")

    def test_invite_is_recorded_once(self):
        invite(self.team["id"], "bob@example.com")
        self.assertEqual(invite(self.team["id"], "bob@example.com"), ["bob@example.com"])

    def test_revoke(self):
        invite(self.team["id"], "bob@example.com")
        self.assertEqual(revoke(self.team["id"], "bob@example.com"), [])

    def test_invite_email_is_cleaned(self):
        self.assertEqual(invite(self.team["id"], " Bob@Example.COM "), ["bob@example.com"])

    def test_bad_invite_email_is_rejected(self):
        self.assertRaises(InvalidEmail, invite, self.team["id"], "bob")
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm init
