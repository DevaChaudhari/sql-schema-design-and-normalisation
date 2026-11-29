# Parking Lot: EER model to relational schema

Mapping an EER model of a staff parking system to a relational schema. The model has staff, parking lots, parking spaces split into covered and uncovered subtypes, and visitor bookings that can only be made for covered spaces.

```text
STAFF (staffNo, fName, lName, extensionTelNo)
PRIMARY KEY staffNo

PARKINGLOT (parkingLotNumber, parkingLotName, location, capacity, noOfFloor)
PRIMARY KEY parkingLotNumber

SPACE (spaceNo, parkingLotNumber, staffNo, parkType)
PRIMARY KEY spaceNo
UNIQUE staffNo
FOREIGN KEY parkingLotNumber REFERENCES PARKINGLOT
FOREIGN KEY staffNo REFERENCES STAFF

COVERED (spaceNo, monthlyRate, staffNo)
PRIMARY KEY spaceNo
FOREIGN KEY spaceNo REFERENCES SPACE
FOREIGN KEY staffNo REFERENCES STAFF

UNCOVERED (spaceNo)
PRIMARY KEY spaceNo
FOREIGN KEY spaceNo REFERENCES SPACE

BOOKING (staffNo, spaceNo, dateRequired, visitorVLicenseNo)
PRIMARY KEY (staffNo, spaceNo, dateRequired)
FOREIGN KEY staffNo REFERENCES STAFF
FOREIGN KEY spaceNo REFERENCES COVERED
```

Notes on the mapping:

- The SPACE supertype holds the shared attributes, and each subtype (COVERED, UNCOVERED) uses `spaceNo` as both its primary key and a foreign key back to SPACE.
- `UNIQUE staffNo` on SPACE enforces the 1:1 between a staff member and their allocated space.
- BOOKING references COVERED rather than SPACE, so a visitor booking can only point at a covered space.
