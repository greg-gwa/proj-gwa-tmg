SELECT *
  FROM "TMG"."TSDSS"."ANALYTICS_20260210"
  WHERE ("vb_tsmart_state" = 'NJ' OR "vb_vf_source_state" = 'NJ')
  AND "vb_voterbase_deceased_flag" IS NULL
  ORDER BY RANDOM()
  LIMIT 10000