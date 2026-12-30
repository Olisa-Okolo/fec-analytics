USE ROLE FEC_TRANSFORMER;
USE WAREHOUSE FEC_WH;
USE SCHEMA FEC_ANALYTICS.ANALYTICS;

-- 10.2 Classify the 300 occupations with the most money into industries
CREATE OR REPLACE TABLE OCCUPATION_INDUSTRY AS
WITH top_occupations AS (
    SELECT occupation, SUM(amount) AS total_amount
    FROM FCT_CONTRIBUTIONS
    WHERE occupation IS NOT NULL AND amount > 0
    GROUP BY occupation
    ORDER BY total_amount DESC
    LIMIT 300
)
SELECT
    occupation,
    total_amount,
    AI_CLASSIFY(
        occupation,
        ['Retired', 'Not employed', 'Healthcare', 'Law', 'Finance', 'Technology',
         'Education', 'Government', 'Business owner or executive', 'Real estate', 'Other']
    ):labels[0]::STRING AS industry
FROM top_occupations;

-- Which industries give the most?
SELECT industry, SUM(total_amount) AS amount, COUNT(*) AS occupations
FROM OCCUPATION_INDUSTRY
GROUP BY industry
ORDER BY amount DESC;

-- 10.3 Plain-English fundraising summaries for the top 10 candidates
SELECT
    candidate_name,
    AI_COMPLETE(
        'claude-sonnet-4-5',
        CONCAT(
            'In two sentences for a non-technical reader, summarize this candidate''s fundraising ',
            'from Maryland donors in 2023-2024. Use only these numbers. Candidate: ', candidate_name,
            '; office: ', office, ' ', COALESCE(office_state, ''),
            '; total raised: $', TO_VARCHAR(ROUND(total_raised)),
            '; contributions: ', TO_VARCHAR(contribution_count),
            '; share from donations of $200 or less: ', TO_VARCHAR(ROUND(small_donor_share * 100)), '%.'
        )
    ) AS summary
FROM MART_CANDIDATE_SUMMARY
ORDER BY total_raised DESC
LIMIT 10;
