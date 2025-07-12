-- Script to insert 1 million URL entries
-- This will help us see how data is distributed with RF=3

USE url_shortener;

-- Clear existing data first
TRUNCATE url_mappings;
TRUNCATE url_clicks;

-- Insert 1 million entries
-- Using a loop-like approach with multiple INSERT statements
-- We'll use a simple pattern: url_000001, url_000002, etc.

-- Insert in batches of 1000 for better performance
-- This is a simplified version - in practice you'd use a proper data generator

-- Batch 1: 1-1000
INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('url000001', 'https://example.com/1', toTimestamp(now()), 'user1');
INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('url000002', 'https://example.com/2', toTimestamp(now()), 'user1');
INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('url000003', 'https://example.com/3', toTimestamp(now()), 'user1');
INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('url000004', 'https://example.com/4', toTimestamp(now()), 'user1');
INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('url000005', 'https://example.com/5', toTimestamp(now()), 'user1');
INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('url000006', 'https://example.com/6', toTimestamp(now()), 'user1');
INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('url000007', 'https://example.com/7', toTimestamp(now()), 'user1');
INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('url000008', 'https://example.com/8', toTimestamp(now()), 'user1');
INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('url000009', 'https://example.com/9', toTimestamp(now()), 'user1');
INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('url000010', 'https://example.com/10', toTimestamp(now()), 'user1');

-- Note: For 1 million entries, we'd need a proper data generation script
-- This is just a sample to demonstrate the concept 