SELECT COUNT(DISTINCT id_tweets)
FROM (
    SELECT
        data->>'id' AS id_tweets
    FROM tweets_jsonb
    WHERE data->'entities'->'hashtags'
        @> '[{"text":"coronavirus"}]'::jsonb

    UNION

    SELECT
        data->>'id' AS id_tweets
    FROM tweets_jsonb
    WHERE data->'extended_tweet'->'entities'->'hashtags'
        @> '[{"text":"coronavirus"}]'::jsonb
) AS matching_tweets;
