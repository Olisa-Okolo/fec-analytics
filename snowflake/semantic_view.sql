CREATE OR REPLACE SEMANTIC VIEW FEC_ANALYTICS.ANALYTICS.FEC_CONTRIBUTIONS_SV
  TABLES (
    contributions AS FEC_ANALYTICS.ANALYTICS.FCT_CONTRIBUTIONS
      PRIMARY KEY (contribution_id)
      WITH SYNONYMS ('donations', 'gifts')
      COMMENT = 'One row per individual contribution from Maryland donors, 2023-2024',
    candidates AS FEC_ANALYTICS.ANALYTICS.DIM_CANDIDATES
      PRIMARY KEY (candidate_id)
      COMMENT = 'Candidates for House, Senate and President',
    committees AS FEC_ANALYTICS.ANALYTICS.DIM_COMMITTEES
      PRIMARY KEY (committee_id)
      COMMENT = 'Committees that received contributions'
  )
  RELATIONSHIPS (
    contributions_to_candidates AS contributions (candidate_id) REFERENCES candidates,
    contributions_to_committees AS contributions (committee_id) REFERENCES committees
  )
  FACTS (
    contributions.contribution_amount AS amount
      COMMENT = 'Contribution amount in US dollars; negative values are refunds'
  )
  DIMENSIONS (
    contributions.donation_date AS contribution_date COMMENT = 'Date of the contribution',
    contributions.donation_month AS DATE_TRUNC('month', contribution_date) COMMENT = 'Month of the contribution',
    contributions.donation_size AS size_band
      WITH SYNONYMS = ('size band', 'gift size')
      COMMENT = 'refund, small (<= $200), medium ($201-$1,000) or large (> $1,000)',
    contributions.donor_city AS contributor_city COMMENT = 'City of the donor',
    contributions.donor_occupation AS occupation COMMENT = 'Occupation the donor reported',
    candidates.candidate AS candidate_name
      WITH SYNONYMS = ('candidate name', 'politician')
      COMMENT = 'Candidate name as filed with the FEC',
    candidates.party AS party_group COMMENT = 'Democratic, Republican, Libertarian, Green or Other',
    candidates.office_sought AS office COMMENT = 'House, Senate or President',
    candidates.candidate_state AS office_state COMMENT = 'State the candidate is running in',
    committees.committee AS committee_name COMMENT = 'Name of the receiving committee',
    committees.committee_category AS committee_type COMMENT = 'Candidate committee, PAC, Party committee, Super PAC or Other'
  )
  METRICS (
    contributions.total_raised AS SUM(contributions.contribution_amount)
      COMMENT = 'Total dollars contributed',
    contributions.contribution_count AS COUNT(contribution_id)
      COMMENT = 'Number of contributions',
    contributions.donor_count AS COUNT(DISTINCT contributor_key)
      COMMENT = 'Approximate number of unique donors (name + ZIP)',
    contributions.average_contribution AS AVG(contributions.contribution_amount)
      COMMENT = 'Average contribution in US dollars'
  )
  COMMENT = 'FEC 2023-2024 individual contributions from Maryland donors';