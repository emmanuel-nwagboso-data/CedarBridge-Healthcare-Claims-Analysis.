-- CedarBridge Health Network.
-- Run CedarBridge_MySQL_setup.sql first, then run these queries one at a time.

USE cedarbridge;

-- ==============================
-- PART 1: DATA QUALITY CHECKS
-- ==============================

-- 1. Count the rows
-- Why: It proves the whole file loaded. If rows are missing, every total after this is wrong.
-- Expected: 2000, 50 and 12.
SELECT COUNT(*) AS claim_rows FROM claims;
SELECT COUNT(*) AS provider_rows FROM providers;
SELECT COUNT(*) AS month_rows FROM monthly_operations;

-- 2. Look for duplicate claims
-- Why: A claim counted twice would inflate the money. GROUP BY puts equal IDs together and HAVING keeps groups with more than one.
-- Expected: No rows.
SELECT Claim_ID, COUNT(*) AS copies
FROM claims
GROUP BY Claim_ID
HAVING COUNT(*) > 1;

-- 3. Look for missing key values
-- Why: A claim without an ID, date, provider, amount or status cannot be analysed. IS NULL means empty.
-- Expected: 0.
SELECT COUNT(*) AS problem_rows
FROM claims
WHERE Claim_ID IS NULL OR Submission_Date IS NULL OR Provider_ID IS NULL
   OR Billed_Amount IS NULL OR Claim_Status IS NULL;

-- 4. Check spelling of categories
-- Why: 'Paid', 'paid ' and 'PAID' could become separate groups. Read the list and make sure each value appears once.
-- Expected: 5 statuses, 3 documentation values, 9 reasons plus one empty (NULL).
SELECT DISTINCT Claim_Status FROM claims;
SELECT DISTINCT Documentation_Status FROM claims;
SELECT DISTINCT Rejection_Reason FROM claims;

-- 5. Find claims with an unknown provider
-- Why: LEFT JOIN keeps every claim. If no provider matches, the provider side is empty.
-- Expected: No rows.
SELECT c.Claim_ID, c.Provider_ID
FROM claims c
LEFT JOIN providers p ON c.Provider_ID = p.Provider_ID
WHERE p.Provider_ID IS NULL;

-- 6. Check the money rules
-- Why: Nobody should be paid more than was approved, or approved for more than was billed.
-- Expected: 0.
SELECT COUNT(*) AS problem_rows
FROM claims
WHERE Billed_Amount <= 0
   OR Approved_Amount > Billed_Amount
   OR Paid_Amount > Approved_Amount;

-- 7. Check that status and reason agree
-- Why: A rejected claim needs a reason and a paid claim must not have one.
-- Expected: 0.
SELECT COUNT(*) AS problem_rows
FROM claims
WHERE (Claim_Status IN ('Rejected','Denied') AND Rejection_Reason IS NULL)
   OR (Claim_Status NOT IN ('Rejected','Denied') AND Rejection_Reason IS NOT NULL);

-- 8. Check the dates
-- Why: DATEDIFF counts the days between two dates. It should equal Processing_Days.
-- Expected: 0.
SELECT COUNT(*) AS problem_rows
FROM claims
WHERE Decision_Date < Submission_Date
   OR DATEDIFF(Decision_Date, Submission_Date) <> Processing_Days;

-- 9. Match the monthly table to the claims
-- Why: The two tables should tell the same story. This lists any month where they disagree.
-- Expected: No rows.
SELECT MONTH(m.Month) AS month_no, m.Claims_Received, COUNT(c.Claim_ID) AS counted
FROM monthly_operations m
JOIN claims c ON MONTH(c.Submission_Date) = MONTH(m.Month)
GROUP BY m.Month, m.Claims_Received
HAVING COUNT(c.Claim_ID) <> m.Claims_Received;

-- ==============================
-- PART 2: ANALYSIS QUERIES
-- ==============================

-- 1. How many claims are in each status?
-- Why: This is the overall picture, and where the money sits.
SELECT Claim_Status, COUNT(*) AS claims,
  ROUND(SUM(Billed_Amount), 2) AS billed,
  ROUND(SUM(Paid_Amount), 2) AS paid
FROM claims
GROUP BY Claim_Status
ORDER BY claims DESC;

-- 2. Why are claims rejected or denied?
-- Why: This is the root cause analysis. Fix the biggest reason first.
SELECT Rejection_Reason, COUNT(*) AS claims,
  ROUND(SUM(Billed_Amount), 2) AS billed
FROM claims
WHERE Claim_Status IN ('Rejected','Denied')
GROUP BY Rejection_Reason
ORDER BY claims DESC;

-- 3. Does paperwork affect the result?
-- Why: We only use decided claims, because open claims have no result yet. AVG of a true/false test gives the share that is true.
SELECT Documentation_Status, COUNT(*) AS decided,
  ROUND(100.0 * AVG(Claim_Status IN ('Rejected','Denied')), 1) AS rejection_rate_pct,
  ROUND(AVG(Processing_Days), 1) AS avg_days
FROM claims
WHERE Claim_Status IN ('Paid','Rejected','Denied')
GROUP BY Documentation_Status;

-- 4. Does network status matter?
-- Why: JOIN brings Network_Status from the providers table onto each claim.
SELECT p.Network_Status, COUNT(*) AS decided,
  ROUND(100.0 * AVG(Claim_Status IN ('Rejected','Denied')), 1) AS rejection_rate_pct
FROM claims c
JOIN providers p ON c.Provider_ID = p.Provider_ID
WHERE Claim_Status IN ('Paid','Rejected','Denied')
GROUP BY p.Network_Status;

-- 5. Which providers need attention?
-- Why: HAVING removes providers with few claims, where one rejection would look huge.
SELECT p.Provider_Name, COUNT(*) AS decided,
  ROUND(100.0 * AVG(Claim_Status IN ('Rejected','Denied')), 1) AS rejection_rate_pct
FROM claims c
JOIN providers p ON c.Provider_ID = p.Provider_ID
WHERE Claim_Status IN ('Paid','Rejected','Denied')
GROUP BY p.Provider_ID, p.Provider_Name
HAVING COUNT(*) >= 20
ORDER BY rejection_rate_pct DESC
LIMIT 5;

-- 6. Where does the money go?
-- Why: This is the financial analysis by type of claim.
SELECT Claim_Type, COUNT(*) AS claims,
  ROUND(SUM(Billed_Amount), 2) AS billed,
  ROUND(SUM(Paid_Amount), 2) AS paid
FROM claims
GROUP BY Claim_Type
ORDER BY paid DESC;

-- 7. How did operations change over the year?
-- Why: It shows whether delays and backlog rose when staff numbers fell.
SELECT MONTH(Month) AS month_no, Staff_Available, Claims_Received,
  Claims_Processed, Average_Processing_Days, Backlog
FROM monthly_operations
ORDER BY Month;

