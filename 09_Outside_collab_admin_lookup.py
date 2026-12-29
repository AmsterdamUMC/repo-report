"""
Outside Collaborator -> Repo Admin Lookup
==========================================
For every outside collaborator, find which repo(s) they have access to,
and who the admin(s) of that repo are.

Input:  data-in/github-snapshot.json
Output: output/outside_collaborator_admins.csv
"""

import json
import os
import pandas as pd


ENTERPRISE_ADMIN_TEAM_ID = 7597519
DEPARTMENT_CONTACTS_TEAM_ID = 8752045

# Add any usernames here to flag them with "@" in the admins column
# (case-insensitive), e.g. SPECIAL_USERS = ["alice", "bob"]
SPECIAL_USERS = ["bavadeve", "tpronk"]


def get_team_logins(teams, team_id):
    """Return the lowercased set of member logins belonging to a given team ID."""
    for team in teams:
        if team.get("id") == team_id:
            return {member["login"].lower() for member in team.get("members", [])}
    return set()


def main():
    with open(os.path.join("data-in", "github-snapshot.json"), "r", encoding="utf-8") as f:
        data = json.load(f)

    outside_logins = {c["login"].lower() for c in data["outside_collaborators"]}

    # Enterprise Admins are exempt/ignored -- they're expected to have
    # admin rights everywhere by design, so they're not useful/meaningful
    # as "the admin to contact" for a given repo.
    ignored_logins = get_team_logins(data["teams"], ENTERPRISE_ADMIN_TEAM_ID)

    # Department Contacts are the "approved" contacts -- admins who are
    # also registered as one get a trailing "*" in the output.
    contact_logins = get_team_logins(data["teams"], DEPARTMENT_CONTACTS_TEAM_ID)

    special_logins = {u.lower() for u in SPECIAL_USERS}

    rows = []
    for repo in data["repos"]:
        repo_name = repo["full_name"]
        collabs = repo.get("collaborators", [])

        # admins on this repo, excluding exempt Enterprise Admins.
        # Admins who are also registered Department Contacts get a "*".
        # Admins who are themselves an outside collaborator get a "^".
        # Admins listed in SPECIAL_USERS get a "@".
        admin_logins = sorted(
            c["login"] for c in collabs
            if c.get("admin", False) and c["login"].lower() not in ignored_logins
        )
        admins = []
        unmarked_admins = []
        for login in admin_logins:
            login_lower = login.lower()
            marker = ""
            if login_lower in contact_logins:
                marker += "*"
            if login_lower in outside_logins:
                marker += "^"
            if login_lower in special_logins:
                marker += "@"
            admins.append(f"{login}{marker}")
            if not marker:
                unmarked_admins.append(login)

        # any outside collaborators present on this repo
        for c in collabs:
            login = c["login"].lower()
            if login in outside_logins:
                rows.append({
                    "outside_collaborator": c["login"],
                    "repo": repo_name,
                    "admins": ", ".join(admins) if admins else "NO ADMIN FOUND",
                    "unmarked_admins": ", ".join(unmarked_admins) if unmarked_admins else "",
                })

        columns = ["outside_collaborator", "repo", "admins", "unmarked_admins"]
    df = pd.DataFrame(rows, columns=columns)
    df = df.sort_values(["outside_collaborator", "repo"], key=lambda s: s.str.lower())

    os.makedirs("output", exist_ok=True)

    # --- CSV export: one row per (collaborator, repo) ---
    csv_path = os.path.join("output", "outside_collaborator_admins.csv")
    df.to_csv(csv_path, index=False)

    # --- Markdown export: one section per collaborator ---
    md_path = os.path.join("output", "outside_collaborator_admins.md")
    with open(md_path, "w", encoding="utf-8") as f:
        f.write("# Outside Collaborator → Repo Admin Report\n\n")
        f.write(f"**Outside collaborators:** {df['outside_collaborator'].nunique()}\n\n")
        f.write("**Legend:** `*` Department Contact | `^` Outside Collaborator | `@` Special User\n\n")

        if df.empty:
            f.write("_No outside collaborators found on any repo._\n")

        for login, group in df.groupby("outside_collaborator", sort=False):
            f.write(f"## {login}\n\n")
            f.write("| Repo | Admins | Unmarked Admins |\n|---|---|---|\n")
            for row in group.itertuples(index=False):
                admins = row.admins.replace("*", "\\*")  # stop * turning into italics
                f.write(f"| {row.repo} | {admins} | {row.unmarked_admins or '—'} |\n")
            f.write("\n")

    print(f"{len(df)} (outside collaborator, repo) rows written to:")
    print(f"  - {csv_path}")
    print(f"  - {md_path}")
    print("\nLegend: * = admin is a Department Contact, ^ = admin is an outside collaborator, @ = admin is in SPECIAL_USERS\n")
    print(df.to_string(index=False))


if __name__ == "__main__":
    main()