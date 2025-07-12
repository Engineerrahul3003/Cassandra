#!/usr/bin/env python3
"""
Script to generate CQL INSERT statements for testing Cassandra data distribution
"""

import random
import string

def generate_random_string(length=6):
    """Generate a random alphanumeric string"""
    return ''.join(random.choices(string.ascii_lowercase + string.digits, k=length))

def generate_urls(num_entries=100000):
    """Generate CQL INSERT statements for URLs"""
    
    print("-- Generated CQL statements for", num_entries, "URL entries")
    print("USE url_shortener;")
    print()
    
    # Clear existing data
    print("-- Clear existing data")
    print("TRUNCATE url_mappings;")
    print("TRUNCATE url_clicks;")
    print()
    
    # Generate URLs in batches
    batch_size = 1000
    users = ['user1', 'user2', 'user3', 'user4', 'user5']
    
    for batch_start in range(0, num_entries, batch_size):
        batch_end = min(batch_start + batch_size, num_entries)
        print(f"-- Batch {batch_start//batch_size + 1}: entries {batch_start + 1} to {batch_end}")
        
        for i in range(batch_start, batch_end):
            short_code = f"url{i+1:06d}"  # url000001, url000002, etc.
            original_url = f"https://example{i+1}.com/very/long/url/path/{generate_random_string(10)}"
            user_id = random.choice(users)
            
            print(f"INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('{short_code}', '{original_url}', toTimestamp(now()), '{user_id}');")
        
        print()

if __name__ == "__main__":
    # Generate 100,000 entries for distribution test
    generate_urls(100000) 