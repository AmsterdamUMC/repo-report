awk -F '\t' '
BEGIN {
    OFS = "\t"
}

# Convert Unix milliseconds to readable date
function human_date(timestamp) {
    return strftime("%Y-%m-%d %H:%M:%S", int(timestamp / 1000))
}

# Repository transfers
$4 == "repo.transfer" {
    repo[++r] = human_date($2) OFS $4 OFS $5 OFS $13 OFS $16
}

# Public key creations
$4 == "public_key.create" {
    key[++k] = human_date($2) OFS $4 OFS $5 OFS $13 
}

# Team member additions
$4 == "team.add_member" {
    team[++t] = human_date($2) OFS $4 OFS $5 OFS $31
}

# Org member additions
$4 == "org.add_member" {
    org[++o] = human_date($2) OFS $4 OFS $5 OFS $31 
}


END {
    print "\n========== REPOSITORY TRANSFERS =========="
    print "Action", "Actor", "Repository", "Target"
    print "------------------------------------------------------"
    for (i = 1; i <= r; i++) print repo[i]

    print "\n========== PUBLIC KEY CREATIONS =========="
    print "Timestamp", "User", "Operation", "Key ID"
    print "------------------------------------------------------"
    for (i = 1; i <= k; i++) print key[i]

    print "\n========== TEAM MEMBER ADDITIONS =========="
    print "Timestamp", "Actor", "Operation", "Team"
    print "------------------------------------------------------"
    for (i = 1; i <= t; i++) print team[i]

    print "\n========== org MEMBER ADDITIONS =========="
    print "Timestamp", "Actor", "Operation", "Team"
    print "------------------------------------------------------"
    for (i = 1; i <= o; i++) print org[i]

    print "\n========== SUMMARY =========="
    printf "Repository transfers : %d\n", r
    printf "Public key creations  : %d\n", k
    printf "Team member additions : %d\n", t
    printf "Org member additions : %d\n", o
}' data/audit-log.tsv