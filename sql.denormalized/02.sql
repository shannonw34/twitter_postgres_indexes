select tag, count(*) as count
from (
    select distinct
        matching_tweets.id_tweets,
        '#' || (hashtag ->> 'text') AS tag
from (
    select distinct data ->> 'id' as id_tweets, data
    from tweets_jsonb
    where data -> 'entities' -> 'hashtags'
      @>'[{"text":"coronavirus"}]'::jsonb

    union

    select distinct data ->> 'id' as id_tweets, data
    from tweets_jsonb
    where data -> 'extended_tweet' -> 'entities' -> 'hashtags'
      @> '[{"text":"coronavirus"}]'::jsonb
) as matching_tweets
cross join lateral jsonb_array_elements(
    coalesce(matching_tweets.data-> 'entities' ->'hashtags', '[]'::jsonb)
    ||
    coalesce(matching_tweets.data-> 'extended_tweet' -> 'entities' -> 'hashtags', '[]'::jsonb)
    ) as hashtag
    where '#' || (hashtag ->> 'text') like '#%'
) as t
group by tag
order by count desc, tag
limit 1000;
