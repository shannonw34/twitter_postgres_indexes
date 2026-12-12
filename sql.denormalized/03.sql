SELECT
    lang,
    COUNT(DISTINCT id_tweets) AS count
FROM (
    SELECT
        data->>'id' AS id_tweets,
        data->>'lang' AS lang
    FROM tweets_jsonb
    WHERE data->'entities'->'hashtags'
        @> '[{"text":"coronavirus"}]'::jsonb

    UNION

    SELECT
        data->>'id' AS id_tweets,
        data->>'lang' AS lang
    FROM tweets_jsonb
    WHERE data->'extended_tweet'->'entities'->'hashtags'
        @> '[{"text":"coronavirus"}]'::jsonb
) AS matching_tweets
GROUP BY lang
ORDER BY count DESC, lang;
