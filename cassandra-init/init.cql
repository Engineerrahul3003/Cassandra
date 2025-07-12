-- Create keyspace for URL shortener service
CREATE KEYSPACE IF NOT EXISTS url_shortener 
WITH replication = {
    'class': 'SimpleStrategy',
    'replication_factor': 3
};

-- Use the keyspace
USE url_shortener;

-- Create table for storing URL mappings (without counter column)
CREATE TABLE IF NOT EXISTS url_mappings (
    short_code text PRIMARY KEY,
    original_url text,
    created_at timestamp,
    expires_at timestamp,
    user_id text
);

-- Create separate table for click counters
CREATE TABLE IF NOT EXISTS url_clicks (
    short_code text PRIMARY KEY,
    clicks counter
);

-- Create table for storing user information
CREATE TABLE IF NOT EXISTS users (
    user_id text PRIMARY KEY,
    username text,
    email text,
    created_at timestamp
);

-- Create table for storing click analytics
CREATE TABLE IF NOT EXISTS click_analytics (
    short_code text,
    click_time timestamp,
    ip_address text,
    user_agent text,
    referrer text,
    PRIMARY KEY (short_code, click_time)
);

-- Create secondary index for original_url lookups
CREATE INDEX IF NOT EXISTS ON url_mappings (original_url);

-- Create secondary index for user_id lookups
CREATE INDEX IF NOT EXISTS ON url_mappings (user_id);

-- Insert some sample data
INSERT INTO url_mappings (short_code, original_url, created_at, user_id) 
VALUES ('abc123', 'https://www.google.com', toTimestamp(now()), 'user1');

INSERT INTO url_mappings (short_code, original_url, created_at, user_id) 
VALUES ('def456', 'https://www.github.com', toTimestamp(now()), 'user1');

INSERT INTO url_mappings (short_code, original_url, created_at, user_id) 
VALUES ('ghi789', 'https://www.stackoverflow.com', toTimestamp(now()), 'user2');

-- Initialize click counters (counters start at 0 by default, so we don't need to set them)
-- The counters will be created automatically when first accessed

-- Insert sample user
INSERT INTO users (user_id, username, email, created_at) 
VALUES ('user1', 'john_doe', 'john@example.com', toTimestamp(now()));

INSERT INTO users (user_id, username, email, created_at) 
VALUES ('user2', 'jane_smith', 'jane@example.com', toTimestamp(now())); 