awk -F '\t' '
BEGIN {
    OFS = "\t"
}

# Convert Unix milliseconds to readable date
function human_date(timestamp) {
    return strftime("%Y-%m-%d %H:%M:%S", int(timestamp / 1000))
}

#8811	1792768480963	Kauvg5_eghDEVmw2RuJP_A	repo.transfer	florisw	10585096.0	False	1792768480963.0	transfer	AmsterdamUMC	56566395	False	AmsterdamUMC/canvastools	1363883004.0		private		
# Repository transfers
$4 == "repo.transfer" {
    repo[++r] = human_date($2) OFS $4 OFS $5 OFS $13 OFS $16
}

#4362	1760431771861	yWe5bbc7opbn7u8hE6oEKw	public_key.create	Oscarvdm	46488258.0	False	1760431771861.0	create	AmsterdamUMC	56566395	False	AmsterdamUMC/CHARP-deploy	1075261899.0										28B7:2D8D1F:2A04347:22DFB58:68EE0E98				Mozilla/5.0 (X11; Linux x86_64; rv:143.0) Gecko/20100101 Firefox/143.0	NL																																																SHA256:jxzg5PUVI/vmB1zBHC7f0/bbH4zTTXdr99fw/k9Je9Y	ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDIWHRI2B8epkls6nvkeA9/pKMqaGcrwA2ai8ofYDqxcrTnRBKD72jmWVcUw+KWZorRTmUzmlWSCHvONpR1bSJS08HfwwY0X+abIBryYbmihyCjHtVWLMseDPgjX60rQ0TQwbwP4wRGUdoEMtcj7wtV1foCtlXE3X6w0XmztFgtOH65gqPU5DCQOy8HXI/s4qUlwR4wM2ys+jsxMMcURMEQa68H9iR9heSIPohP3FxZu1ktXTqGKMceZgVU7U55WWepqRdzW1JBM9rR72/AUcCbYNpksIXXszoowgPbcw3YR+virZX7x5Sr4bKzSfrT80if5AoTkGjrWYPIL7LZzZGwSYgxuPPRhgR8iuC2WfRjNlY9g29yApV1Z2bCbFd4CZLYeEx1rWNOgzNVmZJcQTb00emqusSGvYphD+TZdh4B1RaL10vFjNhw++o7Vifn+fnirjCBZ8lqhgvJJJ6SnETPq8KkXGTMIP4TJ8evl+SOT/zC01A2qG6fzDlnbDJ8Jtm6A9k6GsE7/PHDd9wqhwXYElaiIrb7zVBLAj35Rebh6URjmvvIcmvinS+hGi6z92xpe5bOgRujNrQg/fCcWfa5TMLdwPFIVj0Uz3tR51WDzzGq7CVSW9iRnteyJyhgF22M+pj2pflP+8sXtiVwPf2hppSHYRGgYdzLStlTLHiKKQ==	true	Selene																																																																																																					
# Public key creations
$4 == "public_key.create" {
    key[++k] = human_date($2) OFS $4 OFS $5 OFS $13 
}

#5078	1755504253315	OchXLa-cmyaXytEv5U5d_Q	team.add_member	tpronk1	147409846.0	False	1755504253315.0	create	AmsterdamUMC	56566395													F026:37B3A6:28C4F00:23C4577:68A2DE62				Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/139.0.0.0 Safari/537.36 Edg/139.0.0.0	NL		SjoerdManger	24298218.0																																						AmsterdamUMC/owners																																																																																																															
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