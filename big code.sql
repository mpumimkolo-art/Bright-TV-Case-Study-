%sql

--- My Small Code will cover the following: 
---USER PROFILES TABLE
---Check for duplicates
---Do province checks
---Do something with the gender, age, race

---VIEWERSHIP TABLE
---Use the coalesce on the two userid columns
---Do something with the channels
---Do something with the record date eg.check if its in the correct format
---Do something with the duration (USE the SUM aggregate function)


-- USER PROFILES Table : Clean-Up

-- 1. Find duplicate user IDs. Any result needs review before joining.
SELECT UserID, COUNT(*) AS profile_rows
FROM brighlearning.default.`1792560945596_user_profiles`
WHERE UserID IS NOT NULL
GROUP BY UserID
HAVING COUNT(*) > 1
ORDER BY profile_rows DESC, UserID;

-- 2. Check province values against the nine South African provinces.
--    Normalise the workbook spelling "Kwazulu Natal" to "KwaZulu-Natal".
WITH province_values AS (
    SELECT LOWER(LTRIM(RTRIM(Province))) AS province
    FROM brighlearning.default.`1792560945596_user_profiles`
),
checked AS (
    SELECT CASE
        WHEN province IS NULL OR province IN ('', 'none') THEN 'Unknown'
        WHEN province IN ('kwazulu natal', 'kwazulu-natal') THEN 'KwaZulu-Natal'
        WHEN province IN ('eastern cape', 'free state', 'gauteng', 'limpopo',
                          'mpumalanga', 'north west', 'northern cape', 'western cape')
            THEN province
        ELSE CONCAT('Review: ', province)
    END AS province_label
    FROM province_values
)
SELECT province_label, COUNT(*) AS profile_rows
FROM checked
GROUP BY province_label
ORDER BY profile_rows DESC, province_label;

-- 3a. Summarise gender and race separately. Keep "other" as a valid label.
WITH demographics AS (
    SELECT LOWER(LTRIM(RTRIM(Gender))) AS gender,
           LOWER(LTRIM(RTRIM(Race))) AS race
    FROM brighlearning.default.`1792560945596_user_profiles`
),
labels AS (
    SELECT CASE WHEN gender IS NULL OR gender IN ('', 'none') THEN 'Unknown'
                ELSE gender END AS gender_label,
           CASE WHEN race IS NULL OR race IN ('', 'none') THEN 'Unknown'
                WHEN race = 'indian_asian' THEN 'Indian/Asian'
                ELSE race END AS race_label
    FROM demographics
)
SELECT 'Gender' AS demographic, gender_label AS category, COUNT(*) AS profile_rows
FROM labels
GROUP BY gender_label
UNION ALL
SELECT 'Race', race_label, COUNT(*)
FROM labels
GROUP BY race_label
ORDER BY demographic, profile_rows DESC, category;

-- 3b. Group ages. Treat 0 as an assumed unknown, and flag values outside 0–120.
WITH ages AS (
    SELECT TRY_CAST(NULLIF(TRIM(CAST(Age AS STRING)), '') AS INT) AS age
    FROM brighlearning.default.`1792560945596_user_profiles`
),
bands AS (
    SELECT CASE
        WHEN age IS NULL OR age = 0 THEN 'Unknown or unreadable'
        WHEN age < 0 OR age > 120 THEN 'Review age'
        WHEN age < 18 THEN 'Under 18'
        WHEN age < 25 THEN '18-24'
        WHEN age < 35 THEN '25-34'
        WHEN age < 45 THEN '35-44'
        WHEN age < 55 THEN '45-54'
        WHEN age < 65 THEN '55-64'
        ELSE '65+'
    END AS age_group
    FROM ages
)
SELECT age_group, COUNT(*) AS profile_rows
FROM bands
GROUP BY age_group
ORDER BY profile_rows DESC, age_group;

-- VIEWERSHIP

-- 4a. Inspect both IDs and preview the coalesced ID.
--     Assumption: the first column takes priority when both are populated.
SELECT UserID0 AS UserID_Primary,
       userid4 AS UserID_Secondary,
       COALESCE(UserID0, userid4) AS user_id,
       CASE
           WHEN UserID0 IS NULL AND userid4 IS NULL THEN 'Missing both'
           WHEN UserID0 IS NULL THEN 'Secondary only'
           WHEN userid4 IS NULL THEN 'Primary only'
           WHEN UserID0 <> userid4 THEN 'Conflict'
           ELSE 'Match'
       END AS id_status
FROM brighlearning.default.`1792560948992_viewership`
ORDER BY RecordDate2, UserID0, userid4
LIMIT 20;

-- 4b. Count mismatches before using the coalesced ID to join user profiles.
SELECT COUNT(*) AS conflicting_sessions
FROM brighlearning.default.`1792560948992_viewership`
WHERE UserID0 IS NOT NULL
  AND userid4 IS NOT NULL
  AND UserID0 <> userid4;

-- 5. Count sessions by channel after combining known case variants.
--    Keep "Break in transmission" identifiable for later content analysis.
WITH channel_names AS (
    SELECT LTRIM(RTRIM(Channel2)) AS channel
    FROM brighlearning.default.`1792560948992_viewership`
),
cleaned AS (
    SELECT CASE
        WHEN channel IS NULL OR channel = '' THEN 'Unknown'
        WHEN LOWER(channel) = 'supersport live events' THEN 'SuperSport Live Events'
        WHEN LOWER(channel) = 'sawsee' THEN 'SawSee'
        ELSE channel
    END AS channel_name
    FROM channel_names
)
SELECT channel_name, COUNT(*) AS sessions
FROM cleaned
GROUP BY channel_name
ORDER BY sessions DESC, channel_name;

-- 6a. List missing or invalid timestamps. An empty result means all parsed.
--     RecordDate2 is stored as a timestamp, so only NULLs can be invalid.
SELECT RecordDate2
FROM brighlearning.default.`1792560948992_viewership`
WHERE RecordDate2 IS NULL;

-- 6b. Convert valid UTC timestamps to South African time (UTC+02:00).
--     Use the converted timestamp for local days and viewing hours.
SELECT RecordDate2 AS record_date_utc,
       FROM_UTC_TIMESTAMP(RecordDate2, 'Africa/Johannesburg') AS record_date_sa
FROM brighlearning.default.`1792560948992_viewership`
WHERE RecordDate2 IS NOT NULL
ORDER BY record_date_utc DESC
LIMIT 20;

-- 7. Convert each session duration to seconds before using SUM.
--    A zero duration is valid here. Missing or unparseable durations are counted.
WITH durations AS (
    SELECT HOUR(`Duration 2`) * 3600
         + MINUTE(`Duration 2`) * 60
         + SECOND(`Duration 2`) AS watch_seconds
    FROM brighlearning.default.`1792560948992_viewership`
),
seconds_per_session AS (
    SELECT watch_seconds
    FROM durations
)
SELECT COUNT(*) AS sessions,
       COUNT(*) - COUNT(watch_seconds) AS missing_or_invalid_durations,
       SUM(CAST(watch_seconds AS bigint)) AS total_watch_seconds,
       CAST(SUM(CAST(watch_seconds AS bigint)) / 3600.0 AS decimal(18, 2)) AS total_watch_hours
FROM seconds_per_session;


----- 8. Convert each session duration to hours before using SUM.

WITH durations AS (
    SELECT HOUR(`Duration 2`) * 3600
         + MINUTE(`Duration 2`) * 60
         + SECOND(`Duration 2`) AS watch_seconds
    FROM brighlearning.default.`1792560948992_viewership`
),
seconds_per_session AS (
    SELECT watch_seconds
    FROM durations
)
SELECT COUNT(*) AS sessions,
       COUNT(*) - COUNT(watch_seconds) AS missing_or_invalid_durations,
       SUM(CAST(watch_seconds AS bigint)) AS total_watch_seconds,
       CAST(SUM(CAST(watch_seconds AS bigint)) / 60.0 AS decimal(18, 2)) AS total_watch_hours
FROM seconds_per_session;



--This is the start of the "big code"/main code

CREATE OR REPLACE TABLE brighlearning.default.brighttv_combined AS
WITH

--Preparing the user profiles data
profiles_prepared AS
(
    SELECT
        UserID,
        Name,
        Surname,
        Email,
        Age,
        Gender,
        Race,
        Province,
        `Social Media Handle`,

--Classifying the age groups
        CASE
            WHEN Age BETWEEN 0 AND 1 THEN 'Infants'
            WHEN Age BETWEEN 2 AND 4 THEN 'Toddlers'
            WHEN Age BETWEEN 5 AND 12 THEN 'Children'
            WHEN Age BETWEEN 13 AND 17 THEN 'Teenagers'
            WHEN Age BETWEEN 18 AND 24 THEN 'Young Adults'
            WHEN Age BETWEEN 25 AND 44 THEN 'Adults'
            WHEN Age BETWEEN 45 AND 64 THEN 'Middle-aged Adults'
            WHEN Age BETWEEN 65 AND 110 THEN 'Geriatrics'
            ELSE 'Unknown'
        END AS age_group,

--Classifying the gender
        CASE
            WHEN Gender IS NULL
                OR LOWER(TRIM(Gender)) IN (
                    'none', 'unknown', '', 'null',
                    'n/a', 'na', 'not specified'
                )
                THEN 'Unknown'

            WHEN LOWER(TRIM(Gender)) IN ('male', 'm', 'man')
                THEN 'Male'

            WHEN LOWER(TRIM(Gender)) IN ('female', 'f', 'woman')
                THEN 'Female'

            ELSE 'Unknown'
        END AS gender_category,

--Classifying the provinces
        CASE
            WHEN Province IS NULL OR TRIM(Province) = ''
                THEN 'None'
            WHEN LOWER(TRIM(Province)) = 'gauteng'
                THEN 'Gauteng'
            WHEN LOWER(TRIM(Province)) = 'limpopo'
                THEN 'Limpopo'
            WHEN LOWER(TRIM(Province)) = 'mpumalanga'
                THEN 'Mpumalanga'
            WHEN LOWER(TRIM(Province)) IN ('north west', 'northwest')
                THEN 'North West'
            WHEN LOWER(TRIM(Province)) IN ('free state', 'freestate')
                THEN 'Free State'
            WHEN LOWER(TRIM(Province)) = 'eastern cape'
                THEN 'Eastern Cape'
            WHEN LOWER(TRIM(Province)) = 'western cape'
                THEN 'Western Cape'
            WHEN LOWER(TRIM(Province)) = 'northern cape'
                THEN 'Northern Cape'
            WHEN LOWER(TRIM(Province)) IN (
                'kwazulu-natal', 'kwazulu natal', 'kzn'
            )
                THEN 'KwaZulu-Natal'
            ELSE 'Unknown'
        END AS province_category

    FROM brighlearning.default.`1792560945596_user_profiles`
),

--Preparing the viewership data
viewership_prepared AS
(
    SELECT
        COALESCE(UserID0, userid4) AS UserID,
        Channel2,
        RecordDate2,

--Converting viewing duration into minutes

        (
            CAST(DATE_FORMAT(`Duration 2`, 'HH') AS INT) * 3600
            +
            CAST(DATE_FORMAT(`Duration 2`, 'mm') AS INT) * 60
            +
            CAST(DATE_FORMAT(`Duration 2`, 'ss') AS INT)
        ) / 60.0 AS duration_minutes,

--Converting UTC timestamp to South African time
        FROM_UTC_TIMESTAMP(
            RecordDate2,
            'Africa/Johannesburg'
        ) AS sa_datetime

    FROM brighlearning.default.`1792560948992_viewership`
),

viewership_time AS
(
    SELECT *,
        TO_DATE(sa_datetime) AS viewing_date,
        HOUR(sa_datetime) AS viewing_hour,
        DATE_FORMAT(sa_datetime, 'EEEE') AS day_of_week,
        DATE_FORMAT(sa_datetime, 'MMMM') AS viewing_month,
        MONTH(sa_datetime) AS month_number,

--Classifying the viewing time
        CASE
            WHEN HOUR(sa_datetime) BETWEEN 0 AND 5
                THEN 'Early Morning'
            WHEN HOUR(sa_datetime) BETWEEN 6 AND 11
                THEN 'Morning'
            WHEN HOUR(sa_datetime) BETWEEN 12 AND 16
                THEN 'Afternoon'
            WHEN HOUR(sa_datetime) BETWEEN 17 AND 20
                THEN 'Evening'
            WHEN HOUR(sa_datetime) BETWEEN 21 AND 23
                THEN 'Late Night'
            ELSE 'Unknown'
        END AS time_period

    FROM viewership_prepared
),

--Classifying viewing duration
viewership_classified AS
(
    SELECT *,
        CASE
            WHEN duration_minutes IS NULL THEN 'Unknown'
            WHEN duration_minutes = 0 THEN 'No Viewing Time'
            WHEN duration_minutes <= 5 THEN 'Very Short'
            WHEN duration_minutes <= 15 THEN 'Short'
            WHEN duration_minutes <= 30 THEN 'Moderate'
            WHEN duration_minutes <= 60 THEN 'Long'
            ELSE 'Extended'
        END AS viewing_duration_category

    FROM viewership_time
)

--Combining user profiles and viewership
SELECT
    COALESCE(v.UserID, p.UserID) AS UserID,

--User profile columns
    p.Name,
    p.Surname,
    p.Email,
    p.Age,
    p.age_group,
    p.gender_category,
    p.Race,
    p.province_category,
    p.`Social Media Handle` AS social_media_handle,

--Viewership columns
    v.Channel2,
    v.RecordDate2,
    v.sa_datetime,
    v.viewing_date,
    v.day_of_week,
    v.viewing_month,
    v.time_period,
    v.duration_minutes,
    v.viewing_duration_category

FROM viewership_classified v

LEFT JOIN profiles_prepared p

ON v.UserID = p.UserID;

SELECT * 
FROM brighlearning.default.brighttv_combined;

--End of main code

SELECT *

FROM brighlearning.default.`1792560945596_user_profiles`;

WITH cte1 AS (
    SELECT
        UserID,
        Age,

        CASE
            WHEN Province ILIKE '%none%'
                 OR Province IS NULL
                 OR TRIM(Province) = ''
            THEN 'Uncategorized'
            ELSE Province
        END AS Region,

        CASE
            WHEN Race ILIKE '%other%'
                 OR Race ILIKE '%none%'
                 OR Race IS NULL
                 OR TRIM(Race) = ''
            THEN 'Unknown'
            ELSE Race
        END AS Ethnicity_Group,

        CASE
            WHEN Age BETWEEN 0 AND 12 THEN 'Kids'
            WHEN Age BETWEEN 13 AND 19 THEN 'Teenager'
            WHEN Age BETWEEN 20 AND 34 THEN 'Young Adult'
            WHEN Age BETWEEN 35 AND 49 THEN 'Adult'
            WHEN Age BETWEEN 50 AND 64 THEN 'Middle-Aged'
            ELSE 'Senior'
        END AS Age_Groups,

        CASE
            WHEN Gender ILIKE '%none%'
                 OR Gender IS NULL
                 OR TRIM(Gender) = ''
            THEN 'Unknown'
            ELSE Gender
        END AS Gender_Group,

        CASE
            WHEN Email IS NOT NULL
                 AND TRIM(Email) <> ''
                 AND Email NOT ILIKE '%none%'
            THEN 1
            ELSE 0
        END AS Email_Flag,

        CASE
            WHEN `Social Media Handle` IS NOT NULL
                 AND TRIM(`Social Media Handle`) <> ''
                 AND `Social Media Handle` NOT ILIKE '%none%'
            THEN 1
            ELSE 0
        END AS SM_Flag

    FROM brighlearning.default.`1792560945596_user_profiles`
),

cte2 AS (
    SELECT

        COALESCE(UserID0, userid4, 0) AS userid,
DAYOFWEEK(TO_DATE(recorddate2)) AS day_of_week,
DATE_FORMAT(TO_DATE(recorddate2), 'MMMM') AS month_name,
        TO_DATE(recorddate2) AS watch_date,

        DATE_FORMAT(TO_DATE(recorddate2), 'yyyyMM') AS month_id,

        DATE_FORMAT(recorddate2, 'EEEE') AS day_name,

        CASE
    WHEN DATE_FORMAT(recorddate2, 'EEE') IN ('Sat', 'Sun')
    THEN 'Weekend'
    ELSE 'Weekday'
END AS day_classification,

        DATE_FORMAT(recorddate2, 'HH:mm:ss') AS watch_time,
        DATE_FORMAT(RecordDate2, 'HH:mm') AS watch_time_2,

        HOUR(recorddate2) AS hour_of_day,

---CASE
---WHEN DATE_FORMAT(recorddate2, 'HH:mm:ss') BETWEEN 0 AND 5 THEN 'Midnight (00:00–05:59)'
---WHEN DATE_FORMAT(recorddate2, 'HH:mm:ss') BETWEEN 6 AND 11 THEN 'Morning (06:00–11:59)'
---WHEN DATE_FORMAT(recorddate2, 'HH:mm:ss') BETWEEN 12 AND 16 THEN 'Afternoon (12:00–16:59)'
---WHEN DATE_FORMAT(recorddate2, 'HH:mm:ss') BETWEEN 17 AND 23 THEN 'Evening (17:00–23:59)'
---END AS time_bucket_v2,

       
     CASE
    WHEN HOUR(RecordDate2) BETWEEN 0 AND 5 THEN 'Midnight (00:00–05:59)'
    WHEN HOUR(RecordDate2) BETWEEN 6 AND 11 THEN 'Morning (06:00–11:59)'
    WHEN HOUR(RecordDate2) BETWEEN 12 AND 16 THEN 'Afternoon (12:00–16:59)'
    WHEN HOUR(RecordDate2) BETWEEN 17 AND 23 THEN 'Evening (17:00–23:59)'
END AS time_bucket,

        `Duration 2` AS duration,

        CASE
        WHEN `Duration 2` IS NULL THEN 0
        ELSE (HOUR(`Duration 2`) + MINUTE(`Duration 2`) / 60.0 + SECOND(`Duration 2`) / 3600.0)
    END AS Watch_Hours,
 CASE
        WHEN `Duration 2` IS NULL THEN 0
        ELSE (
            HOUR(`Duration 2`) * 60
            + MINUTE(`Duration 2`)
            + SECOND(`Duration 2`) / 60.0
        ) END AS Watch_Minutes,

       CASE
WHEN DATE_FORMAT(`Duration 2`, 'HH:mm:ss') BETWEEN '00:05:00' AND '00:30:00' THEN '01.LOW USAGE'
WHEN DATE_FORMAT(`Duration 2`, 'HH:mm:ss') BETWEEN '00:30:01' AND '00:59:59' THEN '02.MED USAGE'
WHEN DATE_FORMAT(`Duration 2`, 'HH:mm:ss') > '00:59:59' THEN '03.HIGH USAGE:> 60 min'
WHEN DATE_FORMAT(`Duration 2`, 'HH:mm:ss') <= '00:04:00' THEN 'no usage'
END AS SCREEN_TIME_BUCKET,

--CASE
--WHEN duration ='00:00:00' THEN 'non user'
----else 'active user'
---end as user_flag,

        CASE
            WHEN UPPER(TRIM(Channel2)) = 'SAWSEE' THEN 'SawSee'
            WHEN UPPER(TRIM(Channel2)) IN (
                'SUPERSPORT LIVE EVENTS',
                'LIVE ON SUPERSPORT',
                'DSTV EVENTS 1'
            ) THEN 'Live Events'
            ELSE TRIM(Channel2)
        END AS TV_Channel,

CASE
    WHEN DATE_FORMAT(RecordDate2, 'HH:mm') BETWEEN '00:01' AND '05:00'THEN 'Early Morning'
    WHEN DATE_FORMAT(RecordDate2, 'HH:mm') BETWEEN '05:01' AND '09:00'THEN 'Morning'
    WHEN DATE_FORMAT(RecordDate2, 'HH:mm') BETWEEN '09:01' AND '12:00'THEN 'Late Morning'
    WHEN DATE_FORMAT(RecordDate2, 'HH:mm') BETWEEN '12:01' AND '14:00'THEN 'Lunch Time'
    WHEN DATE_FORMAT(RecordDate2, 'HH:mm') BETWEEN '14:01' AND '17:00'THEN 'Afternoon'
    WHEN DATE_FORMAT(RecordDate2, 'HH:mm') BETWEEN '17:01' AND '20:00'THEN 'Evening'
    WHEN DATE_FORMAT(RecordDate2, 'HH:mm') BETWEEN '20:01' AND '23:59'THEN 'Night'
    WHEN DATE_FORMAT(RecordDate2, 'HH:mm') = '00:00' THEN 'Night'
    ELSE 'Unclassified'
END AS Viewing_Time_Bucket

    FROM brighlearning.default.`1792560948992_viewership`
)

SELECT DISTINCT
       COALESCE(A.userid, B.UserID) AS Sub_ID,
       Age,
       Region,
       Ethnicity_Group,
       Age_Groups,          
    ---   gender,
       Gender_Group,
       Email_Flag,
       SM_Flag,
       month_id,
       watch_date,
       day_of_week,
       day_name,
       watch_Minutes,
       day_classification,
       month_name,
       tv_channel,
       watch_time,
       Watch_Hours,
       hour_of_day,
       duration,
       time_bucket,
       Viewing_Time_Bucket
FROM cte2 A
LEFT JOIN cte1 B
    ON A.userid = B.UserID;
