SELECT
    tag,
    COUNT(*) AS count
FROM (
    SELECT DISTINCT
        matching_tweets.id_tweets,
        '$' || (symbol->>'text') AS tag
    FROM (
        SELECT
            data->>'id' AS id_tweets,
            data
        FROM tweets_jsonb
        WHERE to_tsvector(
            'english',
            COALESCE(
                data->'extended_tweet'->>'full_text',
                data->>'text'
            )
        ) @@ to_tsquery('english', 'coronavirus')
        AND data->>'lang' = 'en'
    ) AS matching_tweets
    CROSS JOIN LATERAL jsonb_array_elements(
        COALESCE(matching_tweets.data->'entities'->'symbols', '[]'::jsonb)
        ||
        COALESCE(matching_tweets.data->'extended_tweet'->'entities'->'symbols', '[]'::jsonb)
    ) AS symbol

    UNION

    SELECT DISTINCT
        matching_tweets.id_tweets,
        '#' || (hashtag->>'text') AS tag
    FROM (
        SELECT
            data->>'id' AS id_tweets,
            data
        FROM tweets_jsonb
        WHERE to_tsvector(
            'english',
            COALESCE(
                data->'extended_tweet'->>'full_text',
                data->>'text'
            )
        ) @@ to_tsquery('english', 'coronavirus')
        AND data->>'lang' = 'en'
    ) AS matching_tweets
    CROSS JOIN LATERAL jsonb_array_elements(
        COALESCE(matching_tweets.data->'entities'->'hashtags', '[]'::jsonb)
        ||
        COALESCE(matching_tweets.data->'extended_tweet'->'entities'->'hashtags', '[]'::jsonb)
    ) AS hashtag
) AS t
GROUP BY tag
ORDER BY count DESC, tag
LIMIT 1000;
