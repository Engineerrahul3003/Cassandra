package com.cassandra.cassandra_project.repository;

import com.cassandra.cassandra_project.model.UrlMapping;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Repository interface for URL mapping operations.
 * This interface can be implemented with Cassandra-specific operations
 * when the Cassandra driver dependencies are properly configured.
 */
@Repository
public interface UrlMappingRepository {
    
    /**
     * Save a URL mapping
     */
    UrlMapping save(UrlMapping urlMapping);
    
    /**
     * Find URL mapping by short code
     */
    Optional<UrlMapping> findByShortCode(String shortCode);
    
    /**
     * Find all URL mappings for a user
     */
    List<UrlMapping> findByUserId(String userId);
    
    /**
     * Find URL mapping by original URL
     */
    List<UrlMapping> findByOriginalUrl(String originalUrl);
    
    /**
     * Delete URL mapping by short code
     */
    void deleteByShortCode(String shortCode);
    
    /**
     * Increment click count for a URL
     */
    void incrementClicks(String shortCode);
    
    /**
     * Find expired URLs
     */
    List<UrlMapping> findExpiredUrls();
    
    /**
     * Count total URLs
     */
    long count();
} 