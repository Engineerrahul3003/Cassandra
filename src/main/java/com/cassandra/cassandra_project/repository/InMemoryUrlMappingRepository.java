package com.cassandra.cassandra_project.repository;

import com.cassandra.cassandra_project.model.UrlMapping;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * In-memory implementation of UrlMappingRepository.
 * This is a temporary implementation that can be replaced with
 * Cassandra-specific implementation when needed.
 */
@Repository
public class InMemoryUrlMappingRepository implements UrlMappingRepository {
    
    private final Map<String, UrlMapping> urlMappings = new ConcurrentHashMap<>();
    
    @Override
    public UrlMapping save(UrlMapping urlMapping) {
        urlMappings.put(urlMapping.getShortCode(), urlMapping);
        return urlMapping;
    }
    
    @Override
    public Optional<UrlMapping> findByShortCode(String shortCode) {
        return Optional.ofNullable(urlMappings.get(shortCode));
    }
    
    @Override
    public List<UrlMapping> findByUserId(String userId) {
        return urlMappings.values().stream()
                .filter(mapping -> userId.equals(mapping.getUserId()))
                .collect(Collectors.toList());
    }
    
    @Override
    public List<UrlMapping> findByOriginalUrl(String originalUrl) {
        return urlMappings.values().stream()
                .filter(mapping -> originalUrl.equals(mapping.getOriginalUrl()))
                .collect(Collectors.toList());
    }
    
    @Override
    public void deleteByShortCode(String shortCode) {
        urlMappings.remove(shortCode);
    }
    
    @Override
    public void incrementClicks(String shortCode) {
        UrlMapping mapping = urlMappings.get(shortCode);
        if (mapping != null) {
            mapping.setClicks(mapping.getClicks() + 1);
            urlMappings.put(shortCode, mapping);
        }
    }
    
    @Override
    public List<UrlMapping> findExpiredUrls() {
        LocalDateTime now = LocalDateTime.now();
        return urlMappings.values().stream()
                .filter(mapping -> mapping.getExpiresAt() != null && 
                                 mapping.getExpiresAt().isBefore(now))
                .collect(Collectors.toList());
    }
    
    @Override
    public long count() {
        return urlMappings.size();
    }
    
    /**
     * Get all URL mappings (for demo purposes)
     */
    public Map<String, UrlMapping> getAllMappings() {
        return new ConcurrentHashMap<>(urlMappings);
    }
} 