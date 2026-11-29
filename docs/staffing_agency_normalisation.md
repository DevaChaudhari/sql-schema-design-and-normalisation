# Staffing agency: normalising to 3NF

An agency called Instant Cover supplies part-time and temporary staff to hotels in Scotland. The table below records the hours agency staff worked at various hotels. The National Insurance Number (NiN) is unique for every member of staff.

| NiN  | contractName | hours | eName    | hNum | hLoc          |
|------|--------------|-------|----------|------|---------------|
| 1135 | C1024        | 16    | Smith J  | H25  | East Kilbride |
| 1057 | C1024        | 24    | Hocine D | H25  | East Kilbride |
| 1068 | C1025        | 28    | White T  | H14  | Glasgow       |
| 1135 | C1025        | 15    | Smith J  | H14  | Glasgow       |

## Assumptions

- Every staff member has their own NiN, so knowing the NiN tells us their name (eName).
- One staff member may be engaged in more than one contract, and one contract may have more than one staff member working on it.
- The hours are the hours that one person worked on one contract, so we need both the NiN and the contractName to know this.
- contractName gives us the hNum, since each contract is for one hotel.
- A hotel may have one or many contracts with the agency.
- Since each hotel is in only one place, each hNum tells us the hLoc.

## First Normal Form (1NF)

The table is already in 1NF: it has no repeating groups, and no cell holds more than one value. Neither NiN nor contractName is unique on its own, as 1135 appears twice and C1024 appears twice. The primary key is the combination (NiN, contractName), which is different in every row. The diagram shows the partial dependencies, with eName depending on just NiN, and hNum and hLoc depending on just contractName. hLoc depends on hNum, which is not part of the key, so that one is transitive.

![1NF STAFF_CONTRACT](diagrams/agency_1nf_staff_contract.png)

## Second Normal Form (2NF)

To get to 2NF, I took out the partial dependencies. eName went into a STAFF table with NiN because it doesn't need the whole key, and hNum and hLoc went into a CONTRACT table with contractName. hours needs the whole key, so it stays with NiN and contractName in WORK. CONTRACT is now in 2NF, but it still has the transitive dependency hNum → hLoc, which gets fixed in the next step.

![2NF STAFF](diagrams/agency_2nf_staff.png)

![2NF CONTRACT](diagrams/agency_2nf_contract.png)

![2NF WORK](diagrams/agency_2nf_work.png)

## Third Normal Form (3NF)

I made a new HOTEL table with hNum as the key and hLoc as a value, because hLoc depends on hNum and not on contractName (a transitive dependency). hNum stays in CONTRACT as a foreign key, so each contract is still tied to its hotel. In WORK, NiN is a foreign key to STAFF and contractName is a foreign key to CONTRACT. Every attribute in each table now depends only on that table's key, so all four tables are in 3NF.

![3NF STAFF](diagrams/agency_3nf_staff.png)

![3NF WORK](diagrams/agency_3nf_work.png)

![3NF CONTRACT](diagrams/agency_3nf_contract.png)

![3NF HOTEL](diagrams/agency_3nf_hotel.png)
