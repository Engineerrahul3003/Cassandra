package com.cassandra.cassandra_project.service;

import com.cassandra.cassandra_project.model.CreateUrlRequest;
import com.cassandra.cassandra_project.model.CreateUrlResponse;
import com.cassandra.cassandra_project.model.UrlMapping;
import com.cassandra.cassandra_project.repository.UrlMappingRepository;
import org.apache.commons.lang3.RandomStringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class UrlShortenerService {

    @Autowired
    private UrlMappingRepository urlMappingRepository;

    public CreateUrlResponse createShortUrl(CreateUrlRequest request) {
        // Generate a unique short code
        String shortCode = generateShortCode();
        
        // Create URL mapping
        UrlMapping mapping = new UrlMapping(shortCode, request.getOriginalUrl(), request.getUserId());
        
        // Set expiration if provided
        if (request.getExpirationDays() != null) {
            mapping.setExpiresAt(LocalDateTime.now().plusDays(request.getExpirationDays()));
        }
        
        // Store the mapping
        urlMappingRepository.save(mapping);
        
        // Create short URL
        String shortUrl = "http://localhost:8080/api/urls/redirect/" + shortCode;
        
        return new CreateUrlResponse(shortCode, shortUrl, request.getOriginalUrl());
    }

    public String getOriginalUrl(String shortCode) {
        UrlMapping mapping = urlMappingRepository.findByShortCode(shortCode)
                .orElseThrow(() -> new RuntimeException("Short URL not found: " + shortCode));
        
        // Check if URL has expired
        if (mapping.getExpiresAt() != null && LocalDateTime.now().isAfter(mapping.getExpiresAt())) {
            throw new RuntimeException("Short URL has expired: " + shortCode);
        }
        
        // Increment click count
        urlMappingRepository.incrementClicks(shortCode);
        
        return mapping.getOriginalUrl();
    }

    public UrlMapping getUrlMapping(String shortCode) {
        return urlMappingRepository.findByShortCode(shortCode)
                .orElseThrow(() -> new RuntimeException("Short URL not found: " + shortCode));
    }

    public void deleteUrl(String shortCode) {
        if (!urlMappingRepository.findByShortCode(shortCode).isPresent()) {
            throw new RuntimeException("Short URL not found: " + shortCode);
        }
        
        urlMappingRepository.deleteByShortCode(shortCode);
    }

    private String generateShortCode() {
        String shortCode;
        do {
            // Generate a 6-character alphanumeric code
            shortCode = RandomStringUtils.randomAlphanumeric(6).toLowerCase();
        } while (urlMappingRepository.findByShortCode(shortCode).isPresent());
        
        return shortCode;
    }

    // Method to get all URLs for a user (for demo purposes)
    public Map<String, UrlMapping> getAllUrls() {
        // This is a temporary implementation for the demo
        // In a real Cassandra implementation, you would need to handle this differently
        // since Cassandra doesn't support SELECT * without a partition key
        if (urlMappingRepository instanceof com.cassandra.cassandra_project.repository.InMemoryUrlMappingRepository) {
            return ((com.cassandra.cassandra_project.repository.InMemoryUrlMappingRepository) urlMappingRepository).getAllMappings();
        }
        return new ConcurrentHashMap<>();
    }
} 