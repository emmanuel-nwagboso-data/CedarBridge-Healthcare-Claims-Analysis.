# Data Dictionary

CedarBridge Health Network is a fictional US organisation. The data is invented for portfolio practice. It is not Molina Healthcare data or any real organisation's data.

Period: 1 Jan to 31 Dec 2025. Money is in US dollars.

## Claims.csv (2,000 rows, one per claim)

|Column|Meaning|
|-|-|
|Claim\_ID|Unique claim number|
|Submission\_Date|Day the claim was received|
|Decision\_Date|Day it was finalised (blank if still open)|
|Provider\_ID|Links to Providers.csv|
|Claim\_Type|Institutional, Professional, Dental or Pharmacy|
|Service\_Category|Kind of service, such as Radiology|
|Billed\_Amount|Amount the provider asked for|
|Approved\_Amount|Amount accepted (0 if rejected or denied, blank if open)|
|Paid\_Amount|Amount paid (never more than approved)|
|Claim\_Status|Paid, Rejected, Denied, Pending or Under Review|
|Processing\_Days|Days from submission to decision (blank if open)|
|Rejection\_Reason|Filled only for Rejected and Denied claims|
|Documentation\_Status|Complete, Incomplete or Missing|
|Data\_Label|Marks the row as fictional|

Rejected = sent back for an error. Denied = assessed and refused. Pending = waiting to be worked. Under Review = open and being checked.

## Providers.csv (50 rows, one per provider)

Provider\_ID, Provider\_Name (invented), Provider\_Type, Region, Network\_Status (In-Network or Out-of-Network), Data\_Label.

## Monthly\_Operations.csv (12 rows, one per month)

Month, Claims\_Received, Claims\_Processed, Pending\_Claims (open at month end), Average\_Processing\_Days, Staff\_Available, Backlog (open over 30 days at month end), Data\_Label.

The monthly counts are calculated from Claims.csv. Only 2025 submissions exist, so January starts with no carried-over work.

