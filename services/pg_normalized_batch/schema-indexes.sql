CREATE INDEX tweet_tags_tag_id_idx ON tweet_tags (tag, id_tweets);
CREATE INDEX tweet_tags_id_tag_idx ON tweet_tags (id_tweets,tag);
CREATE INDEX tweets_id_tweets_idx ON tweets (id_tweets);
CREATE INDEX tweets_text_search_idx ON tweets using GIN (to_tsvector('english', text));
